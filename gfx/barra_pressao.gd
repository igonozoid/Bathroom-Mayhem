extends Control
## Topo da tela: a barra de pressão (grossa, listrada, que treme e pisca quando
## aperta) e, embaixo, o mapa de avanço da praia até o WC, com a marca do recorde.

const FONTE := preload("res://fontes/NotoSerifDisplay-Black.ttf")
const ESTAGIOS := [[0.0, "CALMA", Color("4fd1a5")], [30.0, "PRESSÃO", Color("f6c445")],
	[50.0, "URGENTE", Color("f6913a")], [72.0, "PÂNICO", Color("f0503c")], [90.0, "CODE BROWN", Color("7a3d12")]]

var luana
var gerente
var inicio_x := 0.0
var recorde_m := 0
var t := 0.0
var _estagio := -1
var pulo := 0.0   # "pop" quando muda de estágio


func _process(delta: float) -> void:
	t += delta
	pulo = maxf(0.0, pulo - delta * 3.0)
	queue_redraw()


func estagio_atual() -> int:
	var p: float = luana.pressure if luana else 0.0
	var e := 0
	for i in ESTAGIOS.size():
		if p >= float(ESTAGIOS[i][0]):
			e = i
	return e


func _draw() -> void:
	if luana == null:
		return
	var p: float = clampf(luana.pressure / 100.0, 0.0, 1.0)
	var e := estagio_atual()
	if e != _estagio:
		if _estagio >= 0 and e > _estagio:
			pulo = 1.0
		_estagio = e
	var cor: Color = ESTAGIOS[e][2]
	var tremor := Vector2.ZERO
	if p > 0.7:
		var f := (p - 0.7) / 0.3
		tremor = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (1.0 + 2.5 * f)
	var x0 := 40.0
	var w := size.x - x0 - 4.0
	var y0 := 4.0
	var h := 24.0 + pulo * 6.0
	var o := tremor + Vector2(0, -pulo * 3.0)
	# Brilho pulsante em volta quando aperta.
	if p > 0.5:
		var a := (0.25 + 0.25 * sin(t * (6.0 + p * 10.0))) * (p - 0.5) * 2.0
		_pilula(Rect2(Vector2(x0 - 5, y0 - 5) + o, Vector2(w + 10, h + 10)), Color(cor, a))
	# Moldura, fundo e preenchimento listrado que corre.
	_pilula(Rect2(Vector2(x0 - 3, y0 - 3) + o, Vector2(w + 6, h + 6)), Color("1a0d1e"))
	_pilula(Rect2(Vector2(x0, y0) + o, Vector2(w, h)), Color("3a2638"))
	var cheio := maxf(h, w * p)
	_pilula(Rect2(Vector2(x0, y0) + o, Vector2(cheio, h)), cor)
	var passo := 12.0
	var desl := fmod(t * (30.0 + 90.0 * p), passo * 2.0)
	var x := x0 - passo * 2.0 + desl
	while x < x0 + cheio:
		var a1 := maxf(x, x0 + h * 0.3)
		var a2 := minf(x + passo, x0 + cheio - h * 0.3)
		if a2 > a1:
			draw_colored_polygon(PackedVector2Array([Vector2(a1, y0 + h) + o, Vector2(a1 + 8, y0) + o, Vector2(a2 + 8, y0) + o, Vector2(a2, y0 + h) + o]), Color(1, 1, 1, 0.16))
		x += passo * 2.0
	_pilula(Rect2(Vector2(x0 + 6, y0 + 3) + o, Vector2(maxf(0.0, cheio - 12.0), 4)), Color(1, 1, 1, 0.35))
	# Ícone: barriga roncando (emoji-like, desenhado).
	_icone_barriga(Vector2(18, y0 + h * 0.5) + o, p)
	# Nome do estágio dentro da barra.
	var nome: String = ESTAGIOS[e][1]
	var tam := 16 + int(pulo * 6.0)
	var larg := FONTE.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var pos := Vector2(x0 + w * 0.5 - larg * 0.5, y0 + h * 0.5 + tam * 0.36) + o
	draw_string_outline(FONTE, pos, nome, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 6, Color("1a0d1e"))
	draw_string(FONTE, pos, nome, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color.WHITE)
	_mapa(Vector2(0, y0 + h + 14))


func _pilula(r: Rect2, c: Color) -> void:
	var raio := r.size.y * 0.5
	if r.size.x <= r.size.y:
		draw_circle(r.position + Vector2(raio, raio), raio, c)
		return
	draw_rect(Rect2(r.position + Vector2(raio, 0), Vector2(r.size.x - raio * 2.0, r.size.y)), c)
	draw_circle(r.position + Vector2(raio, raio), raio, c)
	draw_circle(r.position + Vector2(r.size.x - raio, raio), raio, c)


func _icone_barriga(c: Vector2, p: float) -> void:
	var r := 15.0 + sin(t * (4.0 + p * 14.0)) * (1.0 + p * 2.0)
	draw_circle(c, r + 2.5, Color("1a0d1e"))
	draw_circle(c, r, Color("f2c6a8").lerp(Color("b7d36a"), smoothstep(0.6, 1.0, p)))
	draw_circle(c + Vector2(-3, -3), r * 0.4, Color(1, 1, 1, 0.3))
	# Rostinho aflito
	var olho := 2.0 + p * 1.5
	draw_circle(c + Vector2(-5, -3), olho, Color("1a0d1e"))
	draw_circle(c + Vector2(5, -3), olho, Color("1a0d1e"))
	draw_line(c + Vector2(-8, -8 - p * 2.0), c + Vector2(-3, -7), Color("1a0d1e"), 1.6)
	draw_line(c + Vector2(8, -8 - p * 2.0), c + Vector2(3, -7), Color("1a0d1e"), 1.6)
	var boca := 2.0 + p * 4.0
	draw_arc(c + Vector2(0, 7), boca, PI * 1.1, PI * 1.9, 10, Color("1a0d1e"), 1.8)
	if p > 0.55:
		var k := fmod(t * 1.5, 1.0)
		draw_circle(c + Vector2(r + 2.0, -r * 0.5 + k * 10.0), 2.0, Color(0.7, 0.9, 1.0, 1.0 - k))


## Mapa de avanço: a praia em linha, Luana andando, a marca do recorde e o WC.
func _mapa(base: Vector2) -> void:
	var x0 := 40.0
	var x1 := size.x - 22.0
	var y := base.y + 8.0
	var total: float = gerente.META_X - inicio_x if gerente else 1.0
	var feito := clampf((luana.global_position.x - inicio_x) / total, 0.0, 1.0)
	draw_line(Vector2(x0, y), Vector2(x1, y), Color("1a0d1e"), 7.0)
	draw_line(Vector2(x0, y), Vector2(x1, y), Color("f3e6c8"), 3.0)
	draw_line(Vector2(x0, y), Vector2(lerpf(x0, x1, feito), y), Color("4fd1a5"), 3.0)
	for i in 9:
		var xi := lerpf(x0, x1, (i + 1) / 10.0)
		draw_line(Vector2(xi, y - 3), Vector2(xi, y + 3), Color(0.1, 0.05, 0.12, 0.6), 1.0)
	# Recorde: bandeirinha
	if recorde_m > 0:
		var xr := lerpf(x0, x1, clampf(recorde_m * 50.0 / total, 0.0, 1.0))
		draw_line(Vector2(xr, y), Vector2(xr, y - 13), Color("1a0d1e"), 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(xr, y - 13), Vector2(xr + 9, y - 10), Vector2(xr, y - 7)]), Color("f6c445"))
	# WC no fim
	var wc := Vector2(x1 + 10, y)
	draw_rect(Rect2(wc + Vector2(-8, -11), Vector2(16, 20)), Color("1a0d1e"))
	draw_rect(Rect2(wc + Vector2(-6, -9), Vector2(12, 16)), Color("2c8f92"))
	draw_rect(Rect2(wc + Vector2(-3, -5), Vector2(6, 12)), Color("fff2c4"))
	# Luana: cabecinha correndo
	var lx := lerpf(x0, x1, feito)
	var pulinho := absf(sin(t * 10.0)) * 2.0
	draw_circle(Vector2(lx, y - 3 - pulinho), 7.5, Color("1a0d1e"))
	draw_circle(Vector2(lx, y - 3 - pulinho), 6.0, Color("f2b896"))
	draw_arc(Vector2(lx, y - 3 - pulinho), 6.3, PI * 0.95, PI * 2.15, 12, Color("0d0f1a"), 3.0)
	draw_line(Vector2(lx - 5, y - 6 - pulinho), Vector2(lx - 13, y - 4 - pulinho + sin(t * 12.0) * 2.0), Color("1470ff"), 2.5)
	var restam: int = maxi(0, int((gerente.META_X - luana.global_position.x) / 50.0)) if gerente else 0
	var txt := "WC em %d m" % restam
	var tl := get_theme_default_font().get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string_outline(get_theme_default_font(), Vector2(x1 - tl, y + 19), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, Color("1a0d1e"))
	draw_string(get_theme_default_font(), Vector2(x1 - tl, y + 19), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("ffe9c8"))
