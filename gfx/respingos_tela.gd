extends CanvasLayer
## Respingos "na lente", adaptados de IRONVEIL (screen_blood.gd): quando Luana
## se caga perto da câmera, manchas marrons grudam na tela, escorrem e somem.
## Desligado junto com os "Efeitos de tela" nas configurações.

const MAX := 18
const SEGURA := 2.8
const SOME := 2.2

var manchas: Array = []
var tela: Node2D


func _ready() -> void:
	layer = 7
	tela = Node2D.new()
	add_child(tela)
	tela.draw.connect(_pinta)


## `pos` em coordenadas de tela (0..360, 0..640); `k` = intensidade.
func respinga(pos: Vector2, k: float, cor: Color = Color(0.4, 0.22, 0.07)) -> void:
	if not Config.efeitos_tela:
		return
	for i in 1 + int(k * 2.5):
		var p := (pos + Vector2(randf_range(-120, 120), randf_range(-160, 160)) * (0.4 + k * 0.4)).clamp(Vector2(-8, -8), Vector2(368, 648))
		_nova(p, randf_range(6.0, 13.0) * clampf(k, 0.6, 1.5), cor)


func _nova(p: Vector2, tam: float, cor: Color) -> void:
	if manchas.size() >= MAX:
		manchas.remove_at(0)
	var m := {"pos": p, "t": 0.0, "partes": [], "escorridos": [], "cor": Color(cor.darkened(randf_range(0.0, 0.25)), 0.9)}
	m["partes"].append([Vector2.ZERO, tam])
	for i in randi_range(4, 9):
		m["partes"].append([Vector2.from_angle(randf() * TAU) * randf_range(tam * 0.5, tam * 1.9), tam * randf_range(0.12, 0.45)])
	for i in randi_range(1, 3):
		m["escorridos"].append([Vector2(randf_range(-tam * 0.6, tam * 0.6), tam * 0.4), 0.0, randf_range(tam * 1.5, tam * 5.0), randf_range(6.0, 16.0), randf_range(1.2, tam * 0.35)])
	manchas.append(m)


func limpa() -> void:
	manchas.clear()
	tela.queue_redraw()


func _process(delta: float) -> void:
	if manchas.is_empty():
		return
	for i in range(manchas.size() - 1, -1, -1):
		var m: Dictionary = manchas[i]
		m["t"] += delta
		for d in m["escorridos"]:
			d[1] = minf(float(d[1]) + float(d[3]) * delta, float(d[2]))
		if m["t"] > SEGURA + SOME:
			manchas.remove_at(i)
	tela.queue_redraw()


func _pinta() -> void:
	for m in manchas:
		var a := 1.0 if m["t"] < SEGURA else maxf(0.0, 1.0 - (m["t"] - SEGURA) / SOME)
		var cor: Color = m["cor"]
		cor.a *= a
		for p in m["partes"]:
			tela.draw_circle(m["pos"] + p[0], p[1], cor)
		for d in m["escorridos"]:
			var o: Vector2 = m["pos"] + d[0]
			tela.draw_line(o, o + Vector2(0, float(d[1])), cor, d[4])
			tela.draw_circle(o + Vector2(0, float(d[1])), float(d[4]) * 0.7, cor)
		var principal: Array = m["partes"][0]
		tela.draw_circle(m["pos"] + Vector2(-0.3, -0.3) * float(principal[1]), float(principal[1]) * 0.3, Color(1.0, 0.85, 0.6, 0.2 * a))
