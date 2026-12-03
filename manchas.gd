extends Node2D
## Gotas que voam, caem na areia e viram manchas que ficam (ideia do IronVeil).
## Também respingam nos banhistas.

const CHAO := 805.0
const MAX_GOTAS := 700
const MAX_MANCHAS := 600

var gotas: Array[Dictionary] = []
var manchas: Array[Dictionary] = []
var camada: Node2D
var _proxima := 0

@onready var gerente = get_node_or_null("../GerenciadorPraia")


func _ready() -> void:
	z_index = 12
	camada = Node2D.new()
	camada.z_as_relative = false
	camada.z_index = -2
	camada.draw.connect(_desenha_manchas)
	add_child(camada)


func gota(pos: Vector2, vel: Vector2, raio: float, cor: Color, vida: float = 3.0) -> void:
	if gotas.size() >= MAX_GOTAS:
		return
	gotas.append({"pos": pos, "vel": vel, "r": raio, "cor": cor, "vida": vida,
		"chao": CHAO + randf_range(-6.0, 34.0)})


func _physics_process(delta: float) -> void:
	var nova := false
	for i in range(gotas.size() - 1, -1, -1):
		var g := gotas[i]
		g["vida"] -= delta
		g["vel"].y += 1180.0 * delta
		g["pos"] += g["vel"] * delta
		var some: bool = g["vida"] <= 0.0
		if not some and gerente and gerente.respinga(g["pos"], g["r"], g["cor"]):
			some = true
		elif not some and g["vel"].y > 0.0 and g["pos"].y >= g["chao"]:
			_mancha(g)
			nova = true
			some = true
		if some:
			gotas[i] = gotas[gotas.size() - 1]
			gotas.pop_back()
	if nova:
		camada.queue_redraw()
	queue_redraw()


func _mancha(g: Dictionary) -> void:
	var m := {"pos": Vector2(g["pos"].x, g["chao"]), "r": g["r"] * randf_range(0.9, 1.7),
		"cor": Color(g["cor"].darkened(0.15), 0.92)}
	if manchas.size() < MAX_MANCHAS:
		manchas.append(m)
	else:
		manchas[_proxima] = m
		_proxima = (_proxima + 1) % MAX_MANCHAS


func _desenha_manchas() -> void:
	for m in manchas:
		var r: float = m["r"]
		var p: Vector2 = m["pos"]
		camada.draw_rect(Rect2(p.x - r * 1.5, p.y - r * 0.4, r * 3.0, r * 0.8), m["cor"])
		camada.draw_rect(Rect2(p.x - r, p.y - r * 0.65, r * 2.0, r * 1.3), m["cor"])


func _draw() -> void:
	for g in gotas:
		var p: Vector2 = g["pos"]
		draw_line(p - g["vel"] * 0.014, p, g["cor"], g["r"] * 1.3)
		draw_circle(p, g["r"], g["cor"])
