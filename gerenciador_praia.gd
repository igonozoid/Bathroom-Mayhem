extends Node2D

@onready var luana = get_parent().get_node("Luana")
@onready var manchas = get_parent().get_node("Manchas")

var obstacles: Array[Dictionary] = []
var npcs: Array[Dictionary] = []
var seagulls: Array[Dictionary] = []
const ESCALA_NPC := 1.85

## 340 m de praia até o banheiro (50 px = 1 m).
const META_X := 150.0 + 17000.0
const CHAO := 805.0
## Altura da gaivota: só passa deslizando ou num pulo alto.
const VOO := 688.0
## A gaivota começa alta, contra o céu, e mergulha quando Luana se aproxima.
const ALTO := 420.0
const VERMELHO := Color("ff4a3a")
const Luz := preload("res://gfx/luz.gd")
const Fx := preload("res://gfx/fx.gd")

signal evento(texto: String, cor: Color)

var itens: Array[Dictionary] = []
var next_spawn_x: float = 900.0
var vez := 0

func _ready() -> void:
	if luana:
		luana.disaster_happened.connect(_on_luana_disaster)
		luana.relieved.connect(_on_luana_relieved)
	Luz.make(self, Vector2(META_X + 60, 640), Color(0.7, 1.0, 0.95), 260.0, 0.45, 0.05)

func _process(delta: float) -> void:
	if not luana:
		return

	while next_spawn_x < luana.global_position.x + 900.0 and next_spawn_x < META_X - 450.0:
		_spawn_beach_elements(next_spawn_x)
		next_spawn_x += randf_range(400.0, 580.0)

	_update_seagulls(delta)
	_update_npcs(delta)
	_apresenta()
	_descarta()
	if luana.current_state == luana.State.RUNNING:
		_update_obstacles()
		_update_itens()
		if luana.global_position.x >= META_X:
			luana.win()
	queue_redraw()

## Item a cada três vagas; nas outras, um obstáculo. Banhistas só assistem.
func _spawn_beach_elements(x_pos: float) -> void:
	vez += 1
	if vez % 3 == 0:
		var tipo: String = ["paper", "water", "paper", "water", "coffee"][randi() % 5]
		itens.append({"pos": Vector2(x_pos, 695.0), "type": tipo})
	elif randf() < 0.3:
		seagulls.append({"pos": Vector2(x_pos + 90.0, ALTO), "wing_phase": randf() * 6.0, "panicked": false, "grasnou": false})
	else:
		obstacles.append({"pos": Vector2(x_pos, CHAO), "type": ["castle", "dog", "tourist"][randi() % 3],
			"cor": Color.from_hsv(randf(), 0.6, 0.8)})
	if randf() < 0.5:
		npcs.append({
			"pos": Vector2(x_pos + randf_range(150.0, 250.0), CHAO - 14.0),
			"state": "idle",
			"vel": Vector2.ZERO,
			"timer": randf() * 3.0,
			"skin": Color(0.85, 0.62, 0.48).lerp(Color(0.55, 0.35, 0.25), randf()),
			"shorts": Color.from_hsv(randf(), 0.65, 0.8),
			"hair": [Color("2a1a18"), Color("6b3a1e"), Color("c08a3e"), Color("8a8480")][randi() % 4],
			"sex": randi() % 2,
			"emit": 0.0,
			"splats": []
		})

## Cada um se anuncia quando entra na tela: au-au, ronco, "yep!"...
func _apresenta() -> void:
	if luana.current_state != luana.State.RUNNING:
		return
	var x: float = luana.global_position.x
	for obs in obstacles:
		if not obs.get("visto", false) and obs["pos"].x - x < 440.0:
			obs["visto"] = true
			match obs["type"]:
				"dog": Som.tocar("latido", -4.0, randf_range(0.9, 1.15))
				"tourist": Som.tocar("ronco_sono", -6.0)
				"castle": Som.tocar("crianca", -9.0, randf_range(0.9, 1.2))
	for npc in npcs:
		if not npc.get("visto", false) and npc["pos"].x - x < 400.0:
			npc["visto"] = true
			var tom := 1.25 if npc["sex"] == 1 else 0.9
			Som.tocar(["yep", "opa"][randi() % 2], -7.0, tom * randf_range(0.92, 1.08))


## O que ficou bem para trás sai da memória.
func _descarta() -> void:
	var limite: float = luana.global_position.x - 700.0
	for lista in [obstacles, npcs, seagulls, itens]:
		for i in range(lista.size() - 1, -1, -1):
			if lista[i]["pos"].x < limite or lista[i]["pos"].y < -400.0:
				lista.remove_at(i)

func _update_obstacles() -> void:
	var x: float = luana.global_position.x
	var pes: float = luana.global_position.y + 52.0 * luana.scale.y
	for obs in obstacles:
		var meia := 36.0 if obs["type"] == "tourist" else 28.0
		if absf(x - obs["pos"].x) < meia and pes > obs["pos"].y - 36.0:
			match obs["type"]:
				"dog":
					luana.trigger_fail("O CARAMELO PASSOU!", "cachorro")
					Som.tocar("latido")
				"tourist":
					luana.trigger_fail("VOOU SOBRE O BANHISTA!", "banhista")
				_:
					luana.trigger_fail("TROPEÇOU NO CASTELO!", "tropeco")
			return
	for g in seagulls:
		if g["panicked"] or luana.slide_k > 0.5:
			continue
		if absf(x - g["pos"].x) < 34.0 and pes > g["pos"].y - 12.0:
			luana.trigger_fail("A GAIVOTA TE PEGOU!", "gaivota")
			g["panicked"] = true
			return

func _update_itens() -> void:
	var x: float = luana.global_position.x
	var pes: float = luana.global_position.y + 52.0 * luana.scale.y
	var topo := pes - (84.0 if luana.slide_k > 0.5 else 180.0)
	for i in range(itens.size() - 1, -1, -1):
		var it := itens[i]
		if absf(x - it["pos"].x) > 46.0 or it["pos"].y - 18.0 > pes or it["pos"].y + 18.0 < topo:
			continue
		itens.remove_at(i)
		Fx.brilho(self, it["pos"], Color("ff6a4a") if it["type"] == "coffee" else Color("ffe27a"))
		match it["type"]:
			"paper":
				Som.tocar("papel")
				luana.paper += 1
				luana.pressure = maxf(0.0, luana.pressure - 4.0)
				evento.emit("PAPEL +1", Color("fff4a3"))
			"water":
				Som.tocar("agua")
				luana.pressure = maxf(0.0, luana.pressure - 12.0)
				evento.emit("ÁGUA DE COCO  -12", Color("a5f5ff"))
			"coffee":
				Som.tocar("cafe")
				luana.pressure = minf(100.0, luana.pressure + 14.0)
				evento.emit("CAFÉ! PÉSSIMA IDEIA", Color("ffb871"))

func _update_seagulls(delta: float) -> void:
	for g in seagulls:
		g["wing_phase"] += delta * (22.0 if g["panicked"] else 12.0)
		if g["panicked"]:
			g["pos"] += Vector2(180.0, -260.0) * delta
		else:
			g["pos"].x -= 40.0 * delta
			# Desce em curva conforme Luana chega; nivela na altura da cabeça.
			var dx: float = g["pos"].x - luana.global_position.x
			g["pos"].y = lerpf(ALTO, VOO, smoothstep(380.0, 170.0, dx))
			if not g["grasnou"] and dx < 400.0 and luana.current_state == luana.State.RUNNING:
				g["grasnou"] = true
				Som.tocar("gaivota", -4.0)

## O alívio espanta quem está perto: cada um conta como caos.
func _on_luana_relieved(origem: Vector2) -> void:
	for npc in npcs:
		if npc["state"] == "idle" and absf(npc["pos"].x - origem.x) < 330.0:
			npc["state"] = "run"
			npc["vel"].x = 430.0 if npc["pos"].x >= origem.x else -320.0
			luana.mayhem += 1
	for g in seagulls:
		if absf(g["pos"].x - origem.x) < 330.0 and not g["panicked"]:
			g["panicked"] = true
			luana.mayhem += 1
	evento.emit("PRRRRRT!  -24 de pressão", Color("b7e36a"))

func _on_luana_disaster(origin_pos: Vector2) -> void:
	for g in seagulls:
		if g["pos"].distance_to(origin_pos) < 450.0:
			g["panicked"] = true

	for npc in npcs:
		if npc["pos"].distance_to(origin_pos) < 420.0:
			var reaction = randi() % 3
			var tom := 1.25 if npc["sex"] == 1 else 0.9
			var atraso := randf_range(0.1, 0.6)
			if reaction == 0:
				npc["state"] = "run"
				npc["vel"].x = 320.0 if npc["pos"].x >= origin_pos.x else -320.0
				get_tree().create_timer(atraso).timeout.connect(Som.tocar.bind("grito_npc", -3.0, tom * randf_range(0.9, 1.1)))
			elif reaction == 1:
				npc["state"] = "vomit"
				get_tree().create_timer(atraso + 0.3).timeout.connect(Som.tocar.bind("vomito", -1.0, tom * randf_range(0.85, 1.05)))
			else:
				npc["state"] = "cry"
				get_tree().create_timer(atraso).timeout.connect(Som.tocar.bind("choro", -4.0, tom * randf_range(0.9, 1.1)))

func _update_npcs(delta: float) -> void:
	for npc in npcs:
		npc["timer"] += delta
		if npc["state"] == "run":
			npc["pos"] += npc["vel"] * delta
		elif npc["state"] == "vomit":
			npc["emit"] += delta * 24.0
			while npc["emit"] >= 1.0:
				npc["emit"] -= 1.0
				manchas.gota(npc["pos"] + Vector2(-30, -38) * ESCALA_NPC, Vector2(randf_range(-130, -40), randf_range(-20, 60)), randf_range(2.5, 4.5), Color(0.45, 0.72, 0.2).lerp(Color(0.72, 0.74, 0.3), randf()), 2.0)

## Uma gota bateu num banhista? Guarda o respingo no corpo dele.
func respinga(p: Vector2, r: float, cor: Color) -> bool:
	for npc in npcs:
		if npc["state"] == "vomit":
			continue
		var d: Vector2 = (p - npc["pos"]) / ESCALA_NPC
		if absf(d.x) < 10.0 and d.y > -82.0 and d.y < -6.0:
			if npc["splats"].size() < 30 and randf() < 0.35:
				npc["splats"].append([d, r / ESCALA_NPC, cor])
				return true
	return false

func _draw() -> void:
	var cam_x = luana.global_position.x + 158.0 if luana else 0.0
	if absf(META_X - cam_x) < 600.0:
		_draw_banheiro(Vector2(META_X + 60, CHAO))
	var lx: float = luana.global_position.x if luana else 0.0
	var ativo: bool = luana != null and luana.current_state == luana.State.RUNNING
	for obs in obstacles:
		if absf(obs["pos"].x - cam_x) < 420.0:
			if ativo:
				_perigo(obs["pos"], obs["pos"].y - (74.0 if obs["type"] == "castle" else 58.0), obs["pos"].x - lx, 46.0)
			match obs["type"]:
				"castle": _draw_castle(obs["pos"])
				"dog": _draw_dog(obs["pos"])
				"tourist": _draw_tourist(obs["pos"], obs["cor"])
	for npc in npcs:
		if absf(npc["pos"].x - cam_x) < 420.0:
			_draw_npc(npc)
	for g in seagulls:
		if absf(g["pos"].x - cam_x) < 420.0:
			if not g["panicked"]:
				_sombra_gaivota(g)
				if ativo:
					_perigo(Vector2(g["pos"].x, CHAO), g["pos"].y - 44.0, g["pos"].x - lx, 40.0)
			_draw_gull(g)
	for it in itens:
		if absf(it["pos"].x - cam_x) < 420.0:
			if ativo and it["type"] == "coffee":
				_perigo(Vector2(it["pos"].x, it["pos"].y + 28.0), it["pos"].y - 44.0, it["pos"].x - lx, 0.0)
			_draw_item(it)


## Destaque dos perigos à frente: anel vermelho pulsando no chão e uma placa
## de "!" que balança. Some depois que Luana passa.
func _perigo(chao: Vector2, topo: float, dx: float, largura: float) -> void:
	if dx < -30.0 or dx > 560.0:
		return
	var t := Time.get_ticks_msec() * 0.001
	var pulso := 0.5 + 0.5 * sin(t * 9.0)
	if largura > 0.0:
		draw_set_transform(chao + Vector2(0, 2), 0.0, Vector2(1.0, 0.22))
		draw_arc(Vector2.ZERO, largura + pulso * 6.0, 0.0, TAU, 32, Color(VERMELHO, 0.35 + 0.4 * pulso), 5.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var c := Vector2(chao.x, topo - 14.0 + sin(t * 6.0) * 3.0)
	var tri := PackedVector2Array([c + Vector2(0, -13), c + Vector2(12, 8), c + Vector2(-12, 8)])
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -17), c + Vector2(16, 11), c + Vector2(-16, 11)]), Color("2a0a10"))
	draw_colored_polygon(tri, VERMELHO.lerp(Color("ffb02a"), pulso * 0.5))
	draw_rect(Rect2(c.x - 1.5, c.y - 7, 3, 9), Color.WHITE)
	draw_rect(Rect2(c.x - 1.5, c.y + 4, 3, 3), Color.WHITE)


## Sombra no chão: mostra onde a gaivota vai passar, mesmo quando ela está alta.
func _sombra_gaivota(g: Dictionary) -> void:
	var k := clampf((g["pos"].y - ALTO) / (VOO - ALTO), 0.0, 1.0)
	draw_set_transform(Vector2(g["pos"].x, CHAO + 4.0), 0.0, Vector2(1.0, 0.2))
	draw_circle(Vector2.ZERO, 18.0 + 14.0 * k, Color(0.08, 0.02, 0.1, 0.25 + 0.3 * k))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_castle(p: Vector2) -> void:
	var areia = Color("d9a56c")
	var sombra = Color("8f5f48")
	draw_rect(Rect2(p.x - 34, p.y - 2, 70, 7), Color(0.1, 0.04, 0.12, 0.35))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-32, 3), p + Vector2(-24, -14), p + Vector2(24, -14), p + Vector2(32, 3)]), areia.darkened(0.12))
	for t in [[-18.0, 30.0, 13.0], [18.0, 30.0, 13.0], [0.0, 42.0, 18.0]]:
		var r = Rect2(p.x + t[0] - t[2] * 0.5, p.y - t[1], t[2], t[1])
		draw_rect(r, areia)
		draw_rect(Rect2(r.position, Vector2(r.size.x * 0.35, r.size.y)), sombra)
		draw_rect(Rect2(r.end.x - 2, r.position.y, 2, r.size.y), Color(1.0, 0.82, 0.55))
		for i in 3:
			draw_rect(Rect2(r.position.x + i * (t[2] - 4) * 0.5, r.position.y - 4, 4, 5), areia)
	draw_rect(Rect2(p.x - 4, p.y - 13, 8, 15), Color("4c2c30"))
	draw_line(p + Vector2(0, -44), p + Vector2(0, -66), Color("f0dcc0"), 2.0)
	var v = sin(Time.get_ticks_msec() * 0.008 + p.x) * 3.0
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -66), p + Vector2(18, -60 + v), p + Vector2(0, -53)]), Color("e8452f"))

func _draw_dog(p: Vector2) -> void:
	var t = Time.get_ticks_msec() * 0.001
	var pelo = Color("c8843e")
	var esc = Color("8a5228")
	draw_rect(Rect2(p.x - 32, p.y - 2, 64, 6), Color(0.1, 0.04, 0.12, 0.35))
	for x in [-18.0, -10.0, 12.0, 19.0]:
		draw_line(p + Vector2(x, -18), p + Vector2(x, 0), esc if x in [-10.0, 19.0] else pelo, 5.0)
	draw_line(p + Vector2(-20, -23), p + Vector2(17, -24), esc, 17.0)
	draw_line(p + Vector2(-20, -25), p + Vector2(17, -26), pelo, 14.0)
	draw_line(p + Vector2(-21, -27), p + Vector2(-33, -39 + sin(t * 14.0) * 5.0), pelo, 4.5)
	draw_circle(p + Vector2(22, -36), 10.0, pelo)
	draw_line(p + Vector2(26, -33), p + Vector2(35, -31), pelo, 8.0)
	draw_circle(p + Vector2(37, -33), 2.6, Color("1a1020"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(14, -44), p + Vector2(19, -41), p + Vector2(15, -27)]), esc)
	draw_circle(p + Vector2(25, -38), 1.9, Color("141624"))
	draw_line(p + Vector2(30, -27), p + Vector2(31, -21 + sin(t * 9.0)), Color("e8707a"), 3.0)
	draw_line(p + Vector2(12, -33), p + Vector2(19, -24), Color("2f938c"), 3.0)

func _draw_tourist(p: Vector2, cor: Color) -> void:
	var r = sin(Time.get_ticks_msec() * 0.003 + p.x) * 1.5
	draw_rect(Rect2(p.x - 62, p.y - 5, 124, 9), cor)
	for i in 4:
		draw_rect(Rect2(p.x - 50 + i * 30, p.y - 5, 12, 9), Color("f4e2c8"))
	var pele = Color("e89a78")
	draw_line(p + Vector2(10, -13), p + Vector2(34, -26), pele.darkened(0.2), 10.0)
	draw_line(p + Vector2(34, -26), p + Vector2(48, -8), pele.darkened(0.2), 8.0)
	draw_line(p + Vector2(8, -12), p + Vector2(54, -8), pele, 11.0)
	draw_line(p + Vector2(-28, -14), p + Vector2(8, -14 - r), pele, 22.0 + r)
	draw_line(p + Vector2(4, -13), p + Vector2(18, -12), cor.darkened(0.2), 20.0)
	draw_circle(p + Vector2(-42, -15), 11.0, pele)
	draw_line(p + Vector2(-49, -18), p + Vector2(-35, -23), Color("141624"), 4.0)
	draw_line(p + Vector2(-52, -10), p + Vector2(-50, -22), Color("3b2630"), 5.0)

func _draw_item(it: Dictionary) -> void:
	var p: Vector2 = it["pos"] + Vector2(0, sin(Time.get_ticks_msec() * 0.005 + it["pos"].x) * 5.0)
	var halo := Color(1.0, 0.25, 0.2, 0.16) if it["type"] == "coffee" else Color(1.0, 0.9, 0.6, 0.1)
	for i in 3:
		draw_circle(p, 30.0 - i * 7.0, halo)
	match it["type"]:
		"paper":
			draw_rect(Rect2(p.x - 14, p.y - 13, 28, 26), Color("fff8ea"))
			draw_rect(Rect2(p.x - 14, p.y - 13, 7, 26), Color("cfc2c8"))
			draw_rect(Rect2(p.x + 8, p.y + 10, 8, 14), Color("fff8ea"))
			draw_circle(p + Vector2(0, -13), 8.0, Color("e8dccf"))
			draw_circle(p + Vector2(0, -13), 3.5, Color("8a5a40"))
		"water":
			draw_circle(p, 16.0, Color("4f8a3c"))
			draw_circle(p + Vector2(3, -3), 11.0, Color("7fbf55"))
			draw_rect(Rect2(p.x - 9, p.y - 17, 18, 5), Color("f2f7e6"))
			draw_line(p + Vector2(3, -15), p + Vector2(10, -32), Color("f0524a"), 3.0)
		"coffee":
			draw_rect(Rect2(p.x - 12, p.y - 12, 24, 26), Color("8a4a2c"))
			draw_rect(Rect2(p.x - 14, p.y - 16, 28, 6), Color("f4e8dc"))
			draw_rect(Rect2(p.x - 12, p.y - 3, 24, 9), Color("e0b07a"))
			for i in 2:
				draw_line(p + Vector2(-5 + i * 9, -20), p + Vector2(-2 + i * 9, -31), Color(1, 1, 1, 0.5), 2.5)

func _draw_banheiro(p: Vector2) -> void:
	draw_rect(Rect2(p.x - 92, p.y - 3, 190, 9), Color(0.1, 0.04, 0.12, 0.4))
	draw_rect(Rect2(p.x - 84, p.y - 226, 168, 228), Color("2c8f92"))
	for i in 8:
		draw_rect(Rect2(p.x - 84 + i * 21, p.y - 226, 2, 228), Color("1d666f"))
	draw_rect(Rect2(p.x + 64, p.y - 226, 20, 228), Color("1d666f"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-104, -222), p + Vector2(-76, -262), p + Vector2(76, -262), p + Vector2(104, -222)]), Color("b4553a"))
	draw_rect(Rect2(p.x - 104, p.y - 226, 208, 6), Color("7a3428"))
	# Porta aberta com luz
	draw_rect(Rect2(p.x - 50, p.y - 178, 88, 180), Color("143c48"))
	draw_rect(Rect2(p.x - 44, p.y - 172, 76, 174), Color("b98f62"))
	draw_rect(Rect2(p.x - 16, p.y - 66, 34, 24), Color("ffffff"))
	draw_rect(Rect2(p.x - 20, p.y - 44, 42, 12), Color("d8e8f0"))
	draw_rect(Rect2(p.x - 8, p.y - 32, 20, 32), Color("eaf4fa"))
	draw_rect(Rect2(p.x - 46, p.y - 216, 80, 30), Color("fff2d8"))
	draw_string(ThemeDB.fallback_font, p + Vector2(-24, -192), "WC", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("1d4a58"))

func _draw_gull(g: Dictionary) -> void:
	draw_set_transform(g["pos"], 0.0, Vector2(1.9, 1.9))
	var p = Vector2.ZERO
	var flap = sin(g["wing_phase"]) * 11.0
	var dir = 1.0 if g["panicked"] else -1.0
	# Contorno escuro: separa a gaivota do céu claro e das luzes.
	var tinta := Color("1a0d1e")
	draw_colored_polygon(PackedVector2Array([p + Vector2(-16 * dir, 0), p + Vector2(-2, -8), p + Vector2(14 * dir, -6), p + Vector2(12 * dir, 7), p + Vector2(-3, 8)]), tinta)
	draw_circle(p + Vector2(12 * dir, -3), 6.0, tinta)
	for s in [-1.0, 1.0]:
		var q0 = p + Vector2(s * 4.0 - 3.0 * dir, -4)
		draw_line(q0, q0 + Vector2(s * 12, -flap * 0.8), tinta, 8.0)
		draw_line(q0 + Vector2(s * 12, -flap * 0.8), q0 + Vector2(s * 25, -flap * 0.2), tinta, 6.0)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-13 * dir, 0), p + Vector2(-2, -5), p + Vector2(11 * dir, -3), p + Vector2(9 * dir, 4), p + Vector2(-3, 5)]), Color("f6e6dc"))
	draw_circle(p + Vector2(12 * dir, -3), 4.0, Color("fff3e8"))
	draw_line(p + Vector2(15 * dir, -2), p + Vector2(20 * dir, 0), Color("f0a030"), 2.5)
	draw_rect(Rect2(p.x + 12 * dir - 1, p.y - 5, 2, 2), Color("141624"))
	for s in [-1.0, 1.0]:
		var q = p + Vector2(s * 4.0 - 3.0 * dir, -4)
		draw_line(q, q + Vector2(s * 12, -flap * 0.8), Color("d8c4c4"), 5.0)
		draw_line(q + Vector2(s * 12, -flap * 0.8), q + Vector2(s * 25, -flap * 0.2), Color("6a5a70"), 3.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _npc_leg(a: Vector2, k: Vector2, f: Vector2, col: Color) -> void:
	draw_line(a, k, col, 7.5)
	draw_circle(k, 3.2, col)
	draw_line(k, f, col, 5.5)
	draw_line(f, f + Vector2(5, 0), col.darkened(0.15), 4.0)

func _npc_head(c: Vector2, npc: Dictionary, olho: float, boca: String) -> void:
	var skin = npc["skin"]
	draw_circle(c + Vector2(-1.2, -1.2), 9.4, npc["hair"])
	if npc["sex"] == 1:
		draw_line(c + Vector2(-6, 0), c + Vector2(-9, 14), npc["hair"], 6.0)
	draw_circle(c + Vector2(1.2, 0.8), 7.6, skin)
	draw_line(c + Vector2(-6, -4), c + Vector2(6, -6), npc["hair"], 3.6)
	for x in [2.0, 6.0]:
		draw_circle(c + Vector2(x, -0.4), olho, Color.WHITE)
		draw_circle(c + Vector2(x + 0.4, -0.2), olho * 0.5, Color("141624"))
	if boca == "o":
		draw_circle(c + Vector2(4.4, 5.0), 2.2, Color("3a1220"))
	elif boca == "triste":
		draw_line(c + Vector2(2, 5.6), c + Vector2(4.2, 4.2), Color("5a1c28"), 1.2)
		draw_line(c + Vector2(4.2, 4.2), c + Vector2(6.4, 5.6), Color("5a1c28"), 1.2)
	else:
		draw_line(c + Vector2(2, 4.4), c + Vector2(6, 4.4), Color("5a1c28"), 1.2)

func _npc_body(p0: Vector2, p1: Vector2, npc: Dictionary) -> void:
	var skin = npc["skin"]
	var u = (p1 - p0).normalized()
	var n = Vector2(-u.y, u.x)
	draw_colored_polygon(PackedVector2Array([p0 - n * 9, p0.lerp(p1, 0.5) - n * 8, p1 - n * 9, p1 + n * 8, p0.lerp(p1, 0.45) + n * 11, p0 + n * 9]), skin)
	draw_line(p0 - n * 7, p1 - n * 7, skin.darkened(0.25), 3.5)
	draw_colored_polygon(PackedVector2Array([p0 - n * 9.6 - u * 4, p0 - n * 9.2 + u * 7, p0 + n * 10.6 + u * 6, p0 + n * 9.6 - u * 4]), npc["shorts"])
	if npc["sex"] == 1:
		draw_line(p0.lerp(p1, 0.72) - n * 8.4, p0.lerp(p1, 0.72) + n * 8.8, npc["shorts"], 8.0)
	draw_line(p0 + n * 9, p1 + n * 8, Color(1.0, 0.75, 0.45, 0.5), 1.2)

func _draw_npc(npc: Dictionary) -> void:
	var st = npc["state"]
	var skin = npc["skin"]
	var esc = skin.darkened(0.22)
	var t = npc["timer"]
	var vira = -1.0 if st == "run" and npc["vel"].x < 0.0 else 1.0
	draw_set_transform(npc["pos"], 0.0, Vector2(ESCALA_NPC, ESCALA_NPC * 0.17))
	draw_circle(Vector2.ZERO, 17.0, Color(0.08, 0.03, 0.12, 0.4))
	draw_set_transform(npc["pos"], 0.0, Vector2(ESCALA_NPC * vira, ESCALA_NPC))
	if st == "idle":
		var b = sin(t * 2.2) * 0.8
		_npc_leg(Vector2(-4, -34), Vector2(-4, -18), Vector2(-5, -1), esc)
		_npc_leg(Vector2(4, -34), Vector2(5, -18), Vector2(4, -1), skin)
		draw_line(Vector2(-7, -62 + b), Vector2(-13, -38), esc, 5.0)
		_npc_body(Vector2(0, -36), Vector2(0, -66 + b), npc)
		draw_line(Vector2(6, -62 + b), Vector2(12, -50), skin, 5.0)
		draw_line(Vector2(12, -50), Vector2(16, -60 + b), skin, 4.2)
		draw_rect(Rect2(14, -67 + b, 5, 9), Color("f0c040"))
		_npc_head(Vector2(0, -77 + b), npc, 1.5, "")
	elif st == "run":
		var s = sin(t * 22.0)
		_npc_leg(Vector2(0, -34), Vector2(-s * 9 + 3, -19), Vector2(-s * 15 - 3, -2 - maxf(0.0, s) * 9), esc)
		_npc_leg(Vector2(0, -34), Vector2(s * 9 + 3, -19), Vector2(s * 15 - 3, -2 - maxf(0.0, -s) * 9), skin)
		draw_line(Vector2(0, -62), Vector2(-8, -78 - s * 3), esc, 5.0)
		_npc_body(Vector2(0, -36), Vector2(6, -65), npc)
		draw_line(Vector2(8, -62), Vector2(17, -78 + s * 3), skin, 5.0)
		_npc_head(Vector2(9, -76), npc, 2.4, "o")
	elif st == "vomit":
		var e = sin(t * 14.0) * 1.2
		_npc_leg(Vector2(0, -32), Vector2(4, -17), Vector2(-3, -1), esc)
		_npc_leg(Vector2(0, -32), Vector2(7, -17), Vector2(5, -1), skin)
		_npc_body(Vector2(0, -34), Vector2(-20, -46 + e), npc)
		draw_line(Vector2(-16, -44), Vector2(-4, -26), skin, 5.0)
		draw_set_transform(npc["pos"], 0.0, Vector2(-ESCALA_NPC, ESCALA_NPC))
		var verde = npc.duplicate()
		verde["skin"] = skin.lerp(Color(0.55, 0.72, 0.35), 0.45)
		_npc_head(Vector2(27, -44 + e), verde, 1.2, "o")
	elif st == "cry":
		var c = sin(t * 18.0) * 1.6
		_npc_leg(Vector2(-3, -12), Vector2(10, -20), Vector2(14, -1), esc)
		_npc_leg(Vector2(-3, -10), Vector2(12, -17), Vector2(19, -1), skin)
		_npc_body(Vector2(-3, -10), Vector2(-1, -36 + c), npc)
		_npc_head(Vector2(1, -46 + c), npc, 1.0, "triste")
		draw_line(Vector2(4, -32), Vector2(11, -42 + c), skin, 5.0)
		for i in 3:
			var k = fmod(t * 1.8 + i * 0.33, 1.0)
			draw_circle(Vector2(8 + k * 9, -46 + k * k * 22), 1.4, Color(0.7, 0.9, 1.0, 1.0 - k))
	if st != "vomit":
		draw_set_transform(npc["pos"], 0.0, Vector2(ESCALA_NPC, ESCALA_NPC))
		for s in npc["splats"]:
			var d: Vector2 = s[0]
			if st == "cry":
				d.y *= 0.62
			draw_rect(Rect2(d.x - s[1], d.y - s[1] * 0.7, s[1] * 2.0, s[1] * 1.4), s[2])
			draw_rect(Rect2(d.x - 0.5, d.y, 1.2, s[1] * 2.0), s[2])
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
