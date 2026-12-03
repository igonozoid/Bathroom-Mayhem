extends Node2D
## Emblema do jogo, desenhado por código: um medalhão com moldura de azulejo
## verde-água (a cabine do banheiro), rebites de latão e, dentro, a praia ao
## entardecer com Luana correndo para o WC. Usado no menu e na arte do itch.io.

@export var raio := 100.0
@export var animado := true
var t := 0.0


func _process(delta: float) -> void:
	if animado:
		t += delta
		queue_redraw()


func _draw() -> void:
	desenha(self, Vector2.ZERO, raio, t)


## Faixa horizontal recortada pelo círculo (y em unidades do raio, -1 a 1).
static func _faixa(ci: CanvasItem, c: Vector2, r: float, y0: float, y1: float, cor: Color) -> void:
	y0 = clampf(y0, -1.0, 1.0)
	y1 = clampf(y1, -1.0, 1.0)
	if y1 <= y0:
		return
	var pts := PackedVector2Array()
	var n := 10
	for i in n + 1:
		var y := lerpf(y0, y1, float(i) / n)
		pts.append(c + Vector2(-sqrt(maxf(0.0, 1.0 - y * y)), y) * r)
	for i in n + 1:
		var y := lerpf(y1, y0, float(i) / n)
		pts.append(c + Vector2(sqrt(maxf(0.0, 1.0 - y * y)), y) * r)
	ci.draw_colored_polygon(pts, cor)


static func desenha(ci: CanvasItem, c: Vector2, R: float, t: float = 0.0) -> void:
	# Brilho atrás
	for i in 6:
		ci.draw_circle(c, R * (1.32 - i * 0.05), Color(1.0, 0.55, 0.3, 0.05))
	# Moldura: azulejo verde-água com juntas
	ci.draw_circle(c, R * 1.08, Color("0f3a40"))
	ci.draw_circle(c, R * 1.04, Color("2c8f92"))
	for i in 24:
		var a := TAU * i / 24.0
		ci.draw_line(c + Vector2(cos(a), sin(a)) * R * 0.86, c + Vector2(cos(a), sin(a)) * R * 1.04, Color("1d666f"), maxf(1.0, R * 0.018))
	ci.draw_arc(c, R * 1.0, PI * 1.05, PI * 1.6, 24, Color(0.7, 1.0, 0.95, 0.5), maxf(1.0, R * 0.03))
	for i in 8:
		var a := TAU * i / 8.0 + PI / 8.0
		var p := c + Vector2(cos(a), sin(a)) * R * 0.955
		ci.draw_circle(p, R * 0.045, Color("6e4a2c"))
		ci.draw_circle(p, R * 0.034, Color("e0b860"))
		ci.draw_circle(p - Vector2(R, R) * 0.01, R * 0.013, Color("fff0c0"))
	ci.draw_circle(c, R * 0.86, Color("f4e2c8"))
	var r := R * 0.82
	# Céu do entardecer
	var ceu := [Color("1b1740"), Color("3b2059"), Color("5b2a5e"), Color("8e3a57"), Color("c2513f"), Color("e9813f"), Color("f6a04c")]
	for i in ceu.size():
		_faixa(ci, c, r, -1.0 + i * 0.16, -1.0 + (i + 1) * 0.16 + 0.01, ceu[i])
	for s in [Vector2(-0.5, -0.7), Vector2(-0.2, -0.82), Vector2(0.35, -0.75), Vector2(0.6, -0.55), Vector2(-0.68, -0.45)]:
		ci.draw_rect(Rect2(c + s * r, Vector2.ONE * maxf(1.0, r * 0.018)), Color(1, 0.95, 0.85, 0.8))
	# Sol se pondo
	var sol := c + Vector2(-0.12, 0.13) * r
	ci.draw_circle(sol, r * 0.34, Color(1.0, 0.7, 0.4, 0.25))
	ci.draw_circle(sol, r * 0.26, Color("ffd27a"))
	ci.draw_circle(sol, r * 0.21, Color("ffe7a8"))
	# Montanha
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0.2, 0.13) * r, c + Vector2(0.55, -0.14) * r, c + Vector2(0.75, 0.0) * r, c + Vector2(1.0, -0.05) * r, c + Vector2(1.0, 0.13) * r]), Color("5e2f55"))
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-1.0, 0.13) * r, c + Vector2(-1.0, 0.0) * r, c + Vector2(-0.72, -0.1) * r, c + Vector2(-0.5, 0.13) * r]), Color("54294f"))
	# Mar com reflexo
	_faixa(ci, c, r, 0.13, 0.36, Color("33305e"))
	_faixa(ci, c, r, 0.13, 0.2, Color("a8503f"))
	for i in 4:
		var w := (0.36 - i * 0.05 + sin(t * 2.0 + i) * 0.03) * r
		ci.draw_rect(Rect2(sol.x - w * 0.5, c.y + (0.17 + i * 0.045) * r, w, maxf(1.0, r * 0.022)), Color(1.0, 0.76, 0.42, 0.8 - i * 0.15))
	# Areia
	_faixa(ci, c, r, 0.36, 1.0, Color("a87a5c"))
	_faixa(ci, c, r, 0.36, 0.4, Color("7a5a5a"))
	_faixa(ci, c, r, 0.62, 1.0, Color("8a5e4e"))
	# Cabine do WC, iluminada
	var wc := c + Vector2(0.48, 0.58) * r
	ci.draw_circle(wc + Vector2(0, -0.2 * r), r * 0.34, Color(0.7, 1.0, 0.9, 0.12))
	ci.draw_rect(Rect2(wc + Vector2(-0.15, -0.56) * r, Vector2(0.3, 0.56) * r), Color("2c8f92"))
	ci.draw_colored_polygon(PackedVector2Array([wc + Vector2(-0.2, -0.55) * r, wc + Vector2(-0.14, -0.66) * r, wc + Vector2(0.14, -0.66) * r, wc + Vector2(0.2, -0.55) * r]), Color("b4553a"))
	ci.draw_rect(Rect2(wc + Vector2(-0.09, -0.44) * r, Vector2(0.17, 0.44) * r), Color("fff2c4"))
	ci.draw_rect(Rect2(wc + Vector2(-0.12, -0.53) * r, Vector2(0.24, 0.07) * r), Color("fff2d8"))
	# Luana em silhueta, correndo para o WC, com o rabo de cavalo ao vento
	var p := c + Vector2(-0.34, 0.66) * r
	var k := r * 0.0105
	var sombra := Color("1a1024")
	var balanco := sin(t * 9.0)
	var corpo := PackedVector2Array([p + Vector2(-6, -36) * k, p + Vector2(6, -38) * k, p + Vector2(9, -22) * k, p + Vector2(4, -14) * k, p + Vector2(-6, -14) * k, p + Vector2(-9, -25) * k])
	ci.draw_colored_polygon(corpo, sombra)
	ci.draw_circle(p + Vector2(7, -46) * k, 8.0 * k, sombra)
	ci.draw_line(p + Vector2(0, -46) * k, p + Vector2(-16, -44 + balanco * 3) * k, sombra, 6.0 * k)
	ci.draw_line(p + Vector2(-15, -44 + balanco * 3) * k, p + Vector2(-28, -39 + balanco * 5) * k, sombra, 4.0 * k)
	ci.draw_line(p + Vector2(-14, -45 + balanco * 3) * k, p + Vector2(-26, -42 + balanco * 5) * k, Color("1470ff"), 1.6 * k)
	ci.draw_line(p + Vector2(-2, -16) * k, p + Vector2(14, -6) * k, sombra, 6.5 * k)
	ci.draw_line(p + Vector2(14, -6) * k, p + Vector2(18, 4) * k, sombra, 5.0 * k)
	ci.draw_line(p + Vector2(-3, -16) * k, p + Vector2(-12, -4) * k, sombra, 6.5 * k)
	ci.draw_line(p + Vector2(-12, -4) * k, p + Vector2(-24, -8) * k, sombra, 5.0 * k)
	ci.draw_line(p + Vector2(4, -34) * k, p + Vector2(15, -26) * k, sombra, 4.5 * k)
	ci.draw_line(p + Vector2(15, -26) * k, p + Vector2(22, -33) * k, sombra, 4.0 * k)
	ci.draw_line(p + Vector2(-3, -34) * k, p + Vector2(-12, -24) * k, sombra, 4.5 * k)
	for i in 3:
		var y := (-38.0 + i * 9.0) * k
		ci.draw_line(p + Vector2(-34 - i * 4, 0) * k + Vector2(0, y), p + Vector2(-48 - i * 6, 0) * k + Vector2(0, y), Color(1, 0.9, 0.7, 0.7), 1.6 * k)
	# Gotas de suor
	for i in 2:
		var g := fmod(t * 1.3 + i * 0.5, 1.0)
		ci.draw_circle(p + Vector2(16 + g * 10, -56 - g * 6 + g * g * 18) * k, 2.2 * k, Color(0.75, 0.92, 1.0, 1.0 - g))
	# Vidro: reflexo diagonal
	ci.draw_arc(c, r * 0.94, PI * 1.12, PI * 1.45, 20, Color(1, 1, 1, 0.12), r * 0.06)
