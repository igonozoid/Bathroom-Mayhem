extends Node
## Gera as imagens-base da página do itch.io a partir do próprio jogo:
## emblema 1024 transparente, fundos em paisagem, telas em retrato e quadros
## para os GIFs. Rodar com janela (o modo headless não desenha):
##   godot --path . --fixed-fps 60 res://tools/itch/captura.tscn
## Depois: python3 docs/itch/make_itch_art.py

const FASE := preload("res://fase_praia.tscn")
const Menu := preload("res://menu.gd")
const Emblema := preload("res://gfx/emblema.gd")
const SAIDA := "res://docs/itch/quadros/"

var fase: Node
var n := 0
var etapa := 0
var fotos := {}
var t_solta := -1
var t_arrasta := -1
var t_cima := -1
var gif := ""
var gif_n := 0


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	seed(4)
	_nova_fase(false)


func _nova_fase(pular_menu: bool) -> void:
	if fase:
		fase.queue_free()
	Menu.pular = pular_menu
	fase = FASE.instantiate()
	add_child(fase)
	n = 0


func _foto(nome: String, vp: Viewport = null) -> void:
	if fotos.has(nome):
		return
	fotos[nome] = true
	await RenderingServer.frame_post_draw
	var img := (vp if vp else get_viewport()).get_texture().get_image()
	img.save_png(SAIDA + nome + ".png")


func _toque(b: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0
	e.pressed = b
	e.position = Vector2(270, 400)
	Input.parse_input_event(e)


func _arrasta(y: float = 600.0) -> void:
	var e := InputEventScreenDrag.new()
	e.index = 0
	e.position = Vector2(270, y)
	Input.parse_input_event(e)


## Robô simples: pula obstáculos, desliza sob gaivotas e usa o alívio.
func _robo(l, g) -> void:
	if n == t_solta:
		_toque(false)
	if n == t_arrasta:
		_arrasta()
	if n == t_cima:
		_arrasta(300.0)
	if l.current_state != 0 or not l.grounded or l.touch_id >= 0 or l.slide_time > 0.0:
		return
	var x: float = l.global_position.x
	var v: float = l.velocity.x
	for o in g.obstacles:
		var d: float = o["pos"].x - x
		if d > 0 and d < v * 0.42:
			_toque(true)
			t_cima = n + 1
			t_solta = n + 20
			return
	for o in g.seagulls:
		var d: float = o["pos"].x - x
		if not o["panicked"] and d > 0 and d < v * 0.36:
			_toque(true)
			t_arrasta = n + 1
			t_solta = n + 4
			return
	if l.pressure > 70 and l.relief_cooldown <= 0.0:
		l.relief()


func _process(_d: float) -> void:
	n += 1
	if gif != "":
		if n % 3 == 0:
			_foto("%s_%03d" % [gif, gif_n])
			gif_n += 1
	match etapa:
		0:  # menu e tutorial
			if n == 100:
				_foto("tela_1_menu")
			if n == 110:
				fase.get_node("Menu")._mostra_tutorial(false)
			if n == 130:
				_foto("tela_2_tutorial")
			if n == 140:
				etapa = 1
				_nova_fase(true)
		1:  # corrida até o banheiro
			var l = fase.get_node("Luana")
			var g = fase.get_node("GerenciadorPraia")
			_robo(l, g)
			if n == 30:
				gif = "gif_corrida"
				gif_n = 0
			if gif == "gif_corrida" and gif_n >= 70:
				gif = ""
			if l.current_state == 0:
				var x: float = l.global_position.x
				if l.slide_k > 0.95:
					_foto("tela_4_deslize")
				if l.relief_cooldown > 2.75 and l.relief_cooldown < 2.85 and x > 3000.0:
					_foto("tela_5_alivio")
				for o in g.obstacles:
					if o["type"] == "dog" and o["pos"].x - x > 120 and o["pos"].x - x < 200 and x > 1500.0:
						_foto("tela_3_corrida")
				if g.META_X - x < 230.0:
					_foto("tela_6_banheiro")
			elif l.current_state == 2 and fotos.has("tela_6_banheiro") and not fotos.has("_vitoria"):
				fotos["_vitoria"] = n + 130
			if fotos.has("_vitoria") and n == int(fotos["_vitoria"]):
				_foto("tela_8_vitoria")
			if fotos.has("_vitoria") and n == int(fotos["_vitoria"]) + 5:
				etapa = 2
				seed(9)
				_nova_fase(true)
			if n > 5000:
				push_error("o robô não chegou ao banheiro")
				etapa = 2
				_nova_fase(true)
		2:  # desastre no meio dos banhistas
			var l = fase.get_node("Luana")
			var g = fase.get_node("GerenciadorPraia")
			if n == 200:
				g.obstacles.clear()
				for i in 3:
					g.npcs.append({"pos": Vector2(l.global_position.x + [-150.0, 190.0, 330.0][i], 791.0), "state": "idle",
						"vel": Vector2.ZERO, "timer": 0.0, "skin": Color(0.82, 0.6, 0.46).lerp(Color(0.5, 0.32, 0.22), i * 0.4),
						"shorts": [Color("d0505a"), Color("4a8ad0"), Color("e0b040")][i], "hair": [Color("2a1a18"), Color("c08a3e"), Color("6b3a1e")][i],
						"sex": i % 2, "emit": 0.0, "splats": []})
			if n < 230:
				g.obstacles.clear()
				g.seagulls.clear()
			if n == 230:
				gif = "gif_desastre"
				gif_n = 0
				l.trigger_fail("VOOU SOBRE O BANHISTA!", "banhista")
			if gif == "gif_desastre" and gif_n >= 60:
				gif = ""
			if n == 330:
				_foto("tela_7_desastre")
			if n == 400:
				etapa = 3
				_paisagem()
		3:
			pass


## Fundos em paisagem: a mesma fase num SubViewport 640 × 360.
func _paisagem() -> void:
	gif = ""
	fase.queue_free()
	fase = null
	var vpc := SubViewportContainer.new()
	add_child(vpc)
	var vp := SubViewport.new()
	vp.size = Vector2i(640, 360)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vpc.add_child(vp)
	Menu.pular = true
	var f := FASE.instantiate()
	vp.add_child(f)
	await get_tree().process_frame
	f.get_node("Placar").visible = false
	var cam: Camera2D = f.get_node("Luana/Camera2D")
	cam.offset = Vector2(150, -90)
	var l = f.get_node("Luana")
	var g = f.get_node("GerenciadorPraia")
	for i in 150:
		g.obstacles.clear()
		g.seagulls.clear()
		await get_tree().process_frame
	await _foto("fundo_paisagem_1", vp)
	l.global_position.x = g.META_X - 420.0
	for i in 70:
		g.obstacles.clear()
		g.seagulls.clear()
		await get_tree().process_frame
	await _foto("fundo_paisagem_wc", vp)
	vpc.queue_free()
	await _fundo_limpo("fundo_capa", Vector2i(315, 250), Vector2(120, -150), 0.0)
	await _fundo_limpo("fundo_banner", Vector2i(480, 150), Vector2(140, -95), 4200.0)
	_emblema()


## Cenário sem personagens, na escala do jogo (ampliado 2x depois).
func _fundo_limpo(nome: String, tamanho: Vector2i, deslocamento: Vector2, x: float) -> void:
	var vpc := SubViewportContainer.new()
	add_child(vpc)
	var vp := SubViewport.new()
	vp.size = tamanho
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vpc.add_child(vp)
	Menu.pular = true
	var f := FASE.instantiate()
	vp.add_child(f)
	await get_tree().process_frame
	f.get_node("Placar").visible = false
	var l = f.get_node("Luana")
	var g = f.get_node("GerenciadorPraia")
	l.global_position.x = 600.0 + x
	(f.get_node("Luana/Camera2D") as Camera2D).offset = deslocamento
	for i in 90:
		l.velocity.x = 0.0
		l.modulate.a = 0.0
		g.obstacles.clear()
		g.seagulls.clear()
		g.npcs.clear()
		g.itens.clear()
		await get_tree().process_frame
	await _foto(nome, vp)
	vpc.queue_free()


func _emblema() -> void:
	var vpc := SubViewportContainer.new()
	add_child(vpc)
	var vp := SubViewport.new()
	vp.size = Vector2i(1024, 1024)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vpc.add_child(vp)
	var e := Emblema.new()
	e.raio = 380.0
	e.animado = false
	e.t = 0.6
	e.position = Vector2(512, 512)
	vp.add_child(e)
	for i in 3:
		await get_tree().process_frame
	await _foto("emblema_1024", vp)
	print("captura concluída")
	get_tree().quit()
