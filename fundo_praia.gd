extends Node2D
## Praia ao entardecer, desenhada por código em camadas.
## Céu, nuvens, ilhas e mar ficam numa tela própria (fora da luz 2D).
## Areia, postes, quiosques e palmeiras são trechos iluminados, desenhados uma
## vez só e descartados quando ficam para trás.

const Luz := preload("res://gfx/luz.gd")
const HORIZONTE := 600.0
const AREIA := 690.0
const TRECHO := 840.0
## Igual ao offset da câmera: Luana fica no terço esquerdo da tela.
const AVANCO := 158.0

var camadas: Array = []   # [nó, velocidade, largura]
var mar: Node2D
var trechos := {}
var t := 0.0

@onready var luana = get_node_or_null("../Luana")


func _ready() -> void:
	var longe := CanvasLayer.new()
	longe.layer = -10
	longe.follow_viewport_enabled = true
	add_child(longe)
	_camada(longe, 0.0, 1.0, _ceu)
	_camada(longe, 0.04, 1200.0, _nuvens)
	_camada(longe, 0.12, 1000.0, _ilhas)
	mar = _camada(longe, 0.22, 900.0, _mar)
	var perto := CanvasLayer.new()
	perto.layer = 2
	perto.follow_viewport_enabled = true
	add_child(perto)
	_camada(perto, 1.35, 900.0, _capim)
	_atualiza()


func _camada(pai: Node, vel: float, largura: float, desenho: Callable) -> Node2D:
	var n := Node2D.new()
	n.draw.connect(func(): desenho.call(n))
	pai.add_child(n)
	camadas.append([n, vel, largura])
	return n


func _process(delta: float) -> void:
	t += delta
	_atualiza()
	mar.queue_redraw()


func _atualiza() -> void:
	var cx: float = luana.global_position.x + AVANCO if luana else 0.0
	for c in camadas:
		c[0].position.x = cx - fposmod(cx * c[1], c[2])
	var k := floori(cx / TRECHO)
	for i in range(k - 1, k + 2):
		if not trechos.has(i):
			var n := Node2D.new()
			n.position.x = i * TRECHO
			var rng := RandomNumberGenerator.new()
			rng.seed = hash(i * 7919 + 13)
			var semente := rng.seed
			n.draw.connect(func(): _trecho(n, semente))
			add_child(n)
			_luzes(n, semente)
			trechos[i] = n
	for i in trechos.keys():
		if absi(i - k) > 1:
			trechos[i].queue_free()
			trechos.erase(i)


# ---------------------------------------------------------------- longe

func _faixa(n: Node2D, y0: float, y1: float, a: Color, b: Color, passos: int) -> void:
	var h := (y1 - y0) / passos
	for i in passos:
		n.draw_rect(Rect2(-900, y0 + i * h, 3000, h + 1.0), a.lerp(b, float(i) / maxi(passos - 1, 1)))


func _ceu(n: Node2D) -> void:
	_faixa(n, -500, 60, Color("0d0f2b"), Color("1b1740"), 8)
	_faixa(n, 60, 330, Color("1b1740"), Color("5b2a5e"), 20)
	_faixa(n, 330, 500, Color("5b2a5e"), Color("c2513f"), 18)
	_faixa(n, 500, HORIZONTE, Color("c2513f"), Color("f6a04c"), 14)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 90:
		var y := rng.randf_range(-260, 330)
		n.draw_rect(Rect2(rng.randf_range(-420, 420), y, 2, 2), Color(1, 0.95, 0.85, rng.randf_range(0.15, 0.7) * (1.0 - clampf(y / 360.0, 0.0, 0.9))))
	var sol := Vector2(95, HORIZONTE - 22)
	for i in 8:
		n.draw_circle(sol, 190.0 - i * 18.0, Color(1.0, 0.62, 0.3, 0.035))
	n.draw_circle(sol, 50, Color("ffd27a"))
	n.draw_circle(sol, 43, Color("ffe7a8"))
	for i in 4:
		n.draw_rect(Rect2(sol.x - 55, sol.y + 2 + i * 8, 110, 2 + i), Color("f09a4c"))


func _nuvens(n: Node2D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 11:
		var p := Vector2(rng.randf_range(0, 1200), rng.randf_range(150, 520))
		var w := rng.randf_range(60, 170)
		var k := clampf((p.y - 150.0) / 370.0, 0.0, 1.0)
		var cor := Color("47285e").lerp(Color("d9674a"), k)
		for rep in [-1, 0, 1]:
			var q := p + Vector2(rep * 1200.0, 0)
			n.draw_rect(Rect2(q.x - w * 0.5, q.y, w, 7), Color(cor, 0.75))
			n.draw_rect(Rect2(q.x - w * 0.3, q.y - 6, w * 0.55, 7), Color(cor, 0.75))
			n.draw_rect(Rect2(q.x - w * 0.75, q.y + 6, w * 1.2, 4), Color(cor, 0.5))
			n.draw_rect(Rect2(q.x - w * 0.5, q.y + 6, w, 2), Color(1.0, 0.72, 0.45, 0.28 + 0.4 * k))


func _ilhas(n: Node2D) -> void:
	for rep in [-1, 0, 1]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 21
		var o: float = rep * 1000.0
		for m in [[150.0, 190.0, 92.0, "5e2f55"], [560.0, 240.0, 64.0, "6d3653"], [850.0, 130.0, 110.0, "54294f"]]:
			var pts := PackedVector2Array()
			for i in 17:
				var k := i / 16.0
				pts.append(Vector2(o + m[0] + (k - 0.5) * 2.0 * m[1], HORIZONTE - sin(k * PI) * m[2] * rng.randf_range(0.82, 1.0)))
			n.draw_colored_polygon(pts, Color(m[3]))
		# Cidadezinha com janelas acesas
		var x := 330.0
		while x < 470.0:
			var w := rng.randf_range(10, 20)
			var h := rng.randf_range(18, 58)
			n.draw_rect(Rect2(o + x, HORIZONTE - h, w, h), Color("3e2146"))
			for j in 3:
				n.draw_rect(Rect2(o + x + rng.randf_range(2, w - 4), HORIZONTE - rng.randf_range(5, h - 4), 2, 2), Color(1, 0.8, 0.4, 0.85))
			x += w + rng.randf_range(-1, 4)


func _mar(n: Node2D) -> void:
	_faixa(n, HORIZONTE, AREIA + 6, Color("a8503f"), Color("1e2c56"), 12)
	# Reflexo do sol acompanha a câmera, não a camada.
	var cx: float = luana.global_position.x + AVANCO if luana else 0.0
	var sx := cx + 95.0 - n.position.x
	for i in 13:
		var k := i / 13.0
		var w := 34.0 + k * 34.0 + sin(t * 2.2 + i * 1.7) * 12.0
		n.draw_rect(Rect2(sx - w * 0.5 + sin(t * 1.4 + i * 2.1) * 5.0, HORIZONTE + 3 + i * 6.4, w, 3), Color(1.0, 0.76, 0.42, 0.72 - k * 0.45))
	for i in 54:
		var y := HORIZONTE + 6 + fposmod(i * 37.0, 78.0)
		var x := fposmod(i * 173.0 + sin(t * 0.8 + i) * 8.0, 900.0)
		var a := 0.12 + 0.14 * sin(t * 1.8 + i * 1.3)
		for rep in [-900.0, 0.0, 900.0]:
			n.draw_rect(Rect2(x + rep, y, 12 + (y - HORIZONTE) * 0.3, 2), Color(1.0, 0.72, 0.6, maxf(a, 0.0)))
	for rep in [-900.0, 0.0, 900.0]:
		var b := Vector2(rep + 620.0, HORIZONTE + 16.0 + sin(t * 1.1) * 1.5)
		n.draw_colored_polygon(PackedVector2Array([b + Vector2(-20, 0), b + Vector2(20, 0), b + Vector2(13, 8), b + Vector2(-14, 8)]), Color("25162f"))
		n.draw_colored_polygon(PackedVector2Array([b + Vector2(-2, -38), b + Vector2(-2, -3), b + Vector2(16, -3)]), Color("e9a273"))
	# Espuma na beira
	for i in 100:
		var x := -900.0 + i * 30.0
		n.draw_rect(Rect2(x, AREIA - 7 + sin(t * 1.3 + i * 0.9) * 3.0, 31, 4), Color(1.0, 0.87, 0.8, 0.6))


# ---------------------------------------------------------------- areia

## Sorteio único do trecho: desenho e luzes leem a mesma lista.
func _itens(semente: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	return {
		"quiosque": rng.randf_range(230, 420) if rng.randf() < 0.6 else -1.0,
		"palmas": [Vector2(rng.randf_range(20, 90), rng.randf_range(210, 270)), Vector2(rng.randf_range(690, 800), rng.randf_range(230, 300))],
		"sois": [Vector2(rng.randf_range(560, 640), rng.randi() % 3)],
	}


func _luzes(n: Node2D, semente: int) -> void:
	for x in [150.0, 570.0]:
		Luz.make(n, Vector2(x + 18, 582), Color(1.0, 0.82, 0.56), 270.0, 0.75, 0.08)
	var it := _itens(semente)
	if it["quiosque"] > 0.0:
		Luz.make(n, Vector2(it["quiosque"], 690), Color(1.0, 0.6, 0.3), 150.0, 0.8, 0.18)


func _trecho(n: Node2D, semente: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente + 1
	for i in 26:
		var k := i / 25.0
		n.draw_rect(Rect2(0, AREIA + i * 16.0, TRECHO, 17), Color("b98a68").lerp(Color("6f4a48"), k))
	n.draw_rect(Rect2(0, AREIA, TRECHO, 9), Color("7a5a5a"))
	for i in 120:
		var y := rng.randf_range(AREIA + 12, 1090)
		var claro := rng.randf() < 0.5
		n.draw_rect(Rect2(rng.randf_range(0, TRECHO - 22), y, rng.randf_range(4, 20), 2), Color("e3b58a" if claro else "553640", 0.35))
	for i in 9:
		var p := Vector2(rng.randf_range(10, TRECHO - 10), rng.randf_range(825, 960))
		n.draw_rect(Rect2(p, Vector2(5, 3)), Color("ffd9c0"))
		n.draw_rect(Rect2(p + Vector2(1, 3), Vector2(3, 2)), Color("c98a80"))
	# Faixa de areia batida onde Luana corre
	n.draw_rect(Rect2(0, 797, TRECHO, 26), Color(0.95, 0.75, 0.55, 0.16))
	var it := _itens(semente)
	for p in it["palmas"]:
		_palmeira(n, p.x, p.y, rng)
	if it["quiosque"] > 0.0:
		_quiosque(n, it["quiosque"], rng)
	for s in it["sois"]:
		_guarda_sol(n, s.x, int(s.y))
	for x in [150.0, 570.0]:
		_poste(n, x)
	# Varal de lâmpadas entre os postes
	for par in [[150.0, 570.0], [570.0, 990.0], [-270.0, 150.0]]:
		var ant := Vector2(par[0], 590)
		for i in range(1, 15):
			var k := i / 14.0
			var q := Vector2(lerpf(par[0], par[1], k), 590.0 + sin(k * PI) * 46.0)
			n.draw_line(ant, q, Color("2a1c2c"), 2.0)
			if q.x >= 0.0 and q.x <= TRECHO and i < 14:
				n.draw_rect(Rect2(q.x - 2, q.y, 5, 6), Color("fff0b0").lerp(Color("ffb070"), float(i % 3) / 2.0) * 1.6)
			ant = q


func _poste(n: Node2D, x: float) -> void:
	for i in 6:
		n.draw_circle(Vector2(x + 18, 582), 66.0 - i * 10.0, Color(1.0, 0.75, 0.4, 0.06))
	n.draw_rect(Rect2(x - 3, 576, 6, 176), Color("3a2a3a"))
	n.draw_rect(Rect2(x - 3, 576, 2, 176), Color("8a5a50"))
	n.draw_rect(Rect2(x - 7, 744, 14, 9), Color("2c1f2e"))
	n.draw_rect(Rect2(x, 572, 22, 4), Color("3a2a3a"))
	n.draw_rect(Rect2(x + 12, 576, 13, 11), Color(2.0, 1.75, 1.1))


func _quiosque(n: Node2D, x: float, rng: RandomNumberGenerator) -> void:
	n.draw_rect(Rect2(x - 62, 672, 124, 82), Color("4b2f35"))
	n.draw_rect(Rect2(x - 54, 676, 108, 34), Color(1.7, 1.1, 0.6))
	for i in 9:
		n.draw_rect(Rect2(x - 48 + i * 11, 695 - rng.randf_range(0, 6), 5, 15), [Color("2f7f78"), Color("b8452f"), Color("d9a441")][i % 3])
	n.draw_rect(Rect2(x - 68, 709, 136, 7), Color("9a6442"))
	for i in 8:
		n.draw_rect(Rect2(x - 60 + i * 15.5, 719, 2, 34), Color("35222a"))
	for i in 5:
		n.draw_colored_polygon(PackedVector2Array([Vector2(x - 82 + i * 6, 676 - i * 9), Vector2(x + 82 - i * 6, 676 - i * 9), Vector2(x + 72 - i * 6, 664 - i * 9), Vector2(x - 72 + i * 6, 664 - i * 9)]), Color("a5733f").darkened(0.08 * (i % 2)))


func _palmeira(n: Node2D, x: float, alt: float, rng: RandomNumberGenerator) -> void:
	var base := Vector2(x, 752)
	var curva := rng.randf_range(-40, 40)
	var ant := base
	var topo := base + Vector2(curva, -alt)
	for i in range(1, 13):
		var k := i / 12.0
		var q := base.lerp(topo, k) + Vector2(sin(k * PI) * -curva * 0.35, 0)
		n.draw_line(ant, q, Color("4a3034"), lerpf(15, 8, k))
		n.draw_line(ant + Vector2(4, 0), q + Vector2(3, 0), Color("8a5848"), 2.0)
		ant = q
	for i in 9:
		var ang := -PI + i * PI / 8.0 + rng.randf_range(-0.12, 0.12)
		var ponta := ant
		var dir := Vector2(cos(ang), sin(ang) * 0.7)
		for j in 10:
			var prox := ponta + dir * 9.0
			dir = (dir + Vector2(0, 0.14)).normalized()
			var lat := Vector2(-dir.y, dir.x)
			n.draw_line(ponta, prox, Color("2c4a3c"), 5.0 - j * 0.35)
			n.draw_line(prox, prox + lat * (14.0 - j) + dir * 5.0, Color("24402f"), 5.0)
			n.draw_line(prox, prox - lat * (14.0 - j) + dir * 5.0, Color("3f6a4a"), 5.0)
			ponta = prox
	for d in [Vector2(-5, 4), Vector2(5, 5), Vector2(0, 8)]:
		n.draw_circle(ant + d, 5, Color("3b2630"))


func _guarda_sol(n: Node2D, x: float, v: int) -> void:
	var cor: Color = [Color("c9503e"), Color("2f938c"), Color("d79a3c")][v]
	n.draw_line(Vector2(x, 757), Vector2(x - 7, 660), Color("d8c0a0"), 3.0)
	for i in 6:
		var a0 := PI + i * PI / 6.0
		var a1 := PI + (i + 1) * PI / 6.0
		var c := Vector2(x - 7, 676)
		n.draw_colored_polygon(PackedVector2Array([c, c + Vector2(cos(a0) * 56, sin(a0) * 30), c + Vector2(cos(a1) * 56, sin(a1) * 30)]), cor if i % 2 == 0 else Color("f0dcc0"))
	n.draw_rect(Rect2(x + 14, 752, 58, 6), Color("e8d0b0"))
	n.draw_rect(Rect2(x + 14, 754, 58, 2), cor)


func _capim(n: Node2D) -> void:
	for rep in [-900.0, 0.0, 900.0]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 99
		for tufo in 4:
			var x: float = rep + 110.0 + tufo * 225.0 + rng.randf_range(-40, 40)
			for i in 12:
				var b := Vector2(x + rng.randf_range(-34, 34), 1000)
				n.draw_line(b, b + Vector2(rng.randf_range(-26, 26), -rng.randf_range(34, 88)), Color("1a1024"), 4.0)
