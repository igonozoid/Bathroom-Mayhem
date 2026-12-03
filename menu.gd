extends CanvasLayer
## Abertura, menu e tutorial. O mundo já roda atrás; Luana espera parada.
## Depois de uma partida, o reinício volta direto para a corrida.

const Logo := preload("res://gfx/logo.gd")
const Config_UI := preload("res://ui/configuracoes.gd")
const FONTE := preload("res://fontes/NotoSerifDisplay-Black.ttf")
const ARQUIVO := "user://recorde.cfg"
const COBRE := Color("b0703c")
const CREME := Color("ffe9c8")

## Sobrevive ao reload da cena: depois da primeira partida, o menu é pulado.
static var pular := false

var t := 0.0
var raiz: Control
var tela_menu: Control
var tela_tutorial: Control
var jogar: Button
var tutorial_visto := false
var comecar_depois := false

@onready var luana = get_node_or_null("../Luana")
@onready var placar = get_node_or_null("../Placar")


func _ready() -> void:
	layer = 10
	if pular:
		_comecar.call_deferred()
		return
	Som.musica_menu()
	var cfg := ConfigFile.new()
	var recorde := 0
	if cfg.load(ARQUIVO) == OK:
		tutorial_visto = bool(cfg.get_value("menu", "tutorial_visto", false))
		recorde = int(cfg.get_value("placar", "metros", 0))
	if placar:
		placar.visible = false
	raiz = Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(raiz)
	var veu := _Veu.new()
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(veu)
	tela_menu = Control.new()
	tela_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(tela_menu)
	var logo := Logo.new()
	logo.position = Vector2(0, 40)
	logo.size = Vector2(360, 300)
	tela_menu.add_child(logo)
	jogar = _botao(tela_menu, "JOGAR", Rect2(146, 392, 180, 52), 24)
	jogar.pressed.connect(_jogar)
	var como := _botao(tela_menu, "COMO JOGAR", Rect2(156, 454, 160, 38), 15)
	como.pressed.connect(_mostra_tutorial.bind(false))
	var cfg_b := _botao(tela_menu, "CONFIGURAÇÕES", Rect2(156, 500, 160, 38), 14)
	cfg_b.pressed.connect(_abre_config)
	var botoes := [jogar, como, cfg_b]
	if OS.has_feature("pc"):
		var sair := _botao(tela_menu, "SAIR", Rect2(186, 546, 100, 32), 13)
		sair.pressed.connect(func(): get_tree().quit())
		botoes.append(sair)
	for b in botoes:
		b.pressed.connect(Som.tocar.bind("clique"))
	if recorde > 0:
		_texto(tela_menu, "RECORDE %d m" % recorde, Rect2(146, 362, 180, 24), 14, Color("f6c445"))
	_texto(tela_menu, "Um jogo IGNF Lab · feito em Godot", Rect2(0, 600, 360, 20), 11, Color(1, 0.9, 0.8, 0.55))
	tela_tutorial = _monta_tutorial()
	tela_tutorial.visible = false
	raiz.add_child(tela_tutorial)
	raiz.modulate.a = 0.0
	jogar.grab_focus.call_deferred()


func _process(delta: float) -> void:
	t += delta
	if raiz:
		raiz.modulate.a = minf(1.0, t * 1.4)
		if jogar:
			jogar.scale = Vector2.ONE * (1.0 + 0.03 * sin(t * 4.0))


func _abre_config() -> void:
	tela_menu.visible = false
	var c := Config_UI.new()
	raiz.add_child(c)
	c.foca()
	c.fechou.connect(func():
		c.queue_free()
		tela_menu.visible = true
		jogar.grab_focus())


func _jogar() -> void:
	if not tutorial_visto:
		_mostra_tutorial(true)
	else:
		_comecar()


func _mostra_tutorial(depois_comeca: bool) -> void:
	comecar_depois = depois_comeca
	tela_menu.visible = false
	tela_tutorial.visible = true
	(tela_tutorial.get_node("Entendi") as Button).grab_focus()


func _fecha_tutorial() -> void:
	tutorial_visto = true
	var cfg := ConfigFile.new()
	cfg.load(ARQUIVO)
	cfg.set_value("menu", "tutorial_visto", true)
	cfg.save(ARQUIVO)
	if comecar_depois:
		_comecar()
	else:
		tela_tutorial.visible = false
		tela_menu.visible = true
		jogar.grab_focus()


func _comecar() -> void:
	pular = true
	if raiz:
		raiz.queue_free()
		raiz = null
	if placar:
		placar.visible = true
		placar.comecou()
	Som.musica_corrida()
	if luana:
		luana.start()


# ---------------------------------------------------------------- peças

func _texto(pai: Node, s: String, r: Rect2, tam: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = s
	l.position = r.position
	l.size = r.size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.08, 0.9))
	l.add_theme_constant_override("outline_size", 5)
	pai.add_child(l)
	return l


func _botao(pai: Node, s: String, r: Rect2, tam: int) -> Button:
	var b := Button.new()
	b.text = s
	b.position = r.position
	b.size = r.size
	b.pivot_offset = r.size * 0.5
	b.add_theme_font_override("font", FONTE)
	b.add_theme_font_size_override("font_size", tam)
	for estado in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		b.add_theme_color_override(estado, CREME)
	for par in [["normal", Color(0.07, 0.04, 0.09, 0.88)], ["hover", Color(0.16, 0.08, 0.12, 0.92)],
			["focus", Color(0.16, 0.08, 0.12, 0.92)], ["pressed", Color(0.4, 0.2, 0.12, 0.95)]]:
		var s2 := StyleBoxFlat.new()
		s2.bg_color = par[1]
		s2.border_color = COBRE if par[0] != "focus" else Color("e0b860")
		s2.set_border_width_all(2)
		b.add_theme_stylebox_override(par[0], s2)
	pai.add_child(b)
	return b


func _monta_tutorial() -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var p := Panel.new()
	p.position = Vector2(24, 70)
	p.size = Vector2(312, 470)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.07, 0.04, 0.09, 0.93)
	s.border_color = COBRE
	s.set_border_width_all(2)
	p.add_theme_stylebox_override("panel", s)
	c.add_child(p)
	var titulo := _texto(c, "COMO JOGAR", Rect2(24, 82, 312, 40), 24, Color("f08a4c"))
	titulo.add_theme_font_override("font", FONTE)
	var linhas := [
		["cima", "Arraste para cima: pular\nSegure o dedo: pulo mais alto"],
		["arrasta", "Arraste para baixo: deslizar\n(passa sob a gaivota)"],
		["duplo", "Toque duplo: peido de alívio\n-24 de pressão, custa dignidade"],
		["itens", "Papel e água de coco ajudam.\nCafé é péssima ideia."],
	]
	for i in linhas.size():
		var ic := _Icone.new()
		ic.tipo = linhas[i][0]
		ic.position = Vector2(40, 136 + i * 88)
		ic.size = Vector2(64, 64)
		c.add_child(ic)
		var l := _texto(c, linhas[i][1], Rect2(114, 132 + i * 88, 210, 72), 14, CREME)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_texto(c, "Chegue ao WC antes que a pressão encha.", Rect2(32, 486, 296, 24), 13, Color("6fe0d2"))
	var ok := _botao(c, "ENTENDI", Rect2(110, 556, 140, 44), 18)
	ok.name = "Entendi"
	ok.pressed.connect(_fecha_tutorial)
	ok.pressed.connect(Som.tocar.bind("clique"))
	return c


## Escurece o alto e o pé da tela para o logo e os botões se destacarem.
class _Veu extends Control:
	func _draw() -> void:
		for i in 32:
			var y := i * 20.0
			var k := absf(y - 300.0) / 340.0
			draw_rect(Rect2(0, y, 360, 20), Color(0.05, 0.02, 0.09, 0.15 + 0.5 * k * k))


## Ícones dos gestos, desenhados por código.
class _Icone extends Control:
	var tipo := ""
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _mao(p: Vector2) -> void:
		draw_circle(p, 9.0, Color("f2c6a8"))
		draw_rect(Rect2(p.x - 4, p.y - 26, 8, 22), Color("f2c6a8"))
		draw_circle(p + Vector2(0, -26), 4.0, Color("f2c6a8"))

	func _draw() -> void:
		draw_circle(Vector2(32, 32), 31, Color("2c8f92"))
		draw_circle(Vector2(32, 32), 28, Color("143c48"))
		match tipo:
			"cima":
				var k := fmod(t, 1.2) / 1.2
				for i in 3:
					draw_rect(Rect2(28, 34 - i * 7, 8, 3), Color(1, 0.9, 0.6, 0.3 + i * 0.25))
				_mao(Vector2(32, 54 - k * 12))
			"toque":
				var k := fmod(t, 1.2) / 1.2
				draw_arc(Vector2(32, 22), 6 + k * 14, 0, TAU, 20, Color(1, 0.9, 0.6, 1.0 - k), 2.0)
				_mao(Vector2(32, 52))
			"arrasta":
				var k := fmod(t, 1.2) / 1.2
				for i in 3:
					draw_rect(Rect2(28, 10 + i * 7, 8, 3), Color(1, 0.9, 0.6, 0.3 + i * 0.25))
				_mao(Vector2(32, 40 + k * 12))
			"duplo":
				for i in 2:
					var k := fmod(t * 1.6 + i * 0.25, 1.0)
					draw_arc(Vector2(32, 22), 5 + k * 12, 0, TAU, 20, Color(0.65, 0.95, 0.75, 1.0 - k), 2.0)
				_mao(Vector2(32, 52))
			"itens":
				draw_rect(Rect2(12, 22, 16, 18), Color("fff8ea"))
				draw_circle(Vector2(20, 22), 5.0, Color("e8dccf"))
				draw_circle(Vector2(20, 22), 2.0, Color("8a5a40"))
				draw_circle(Vector2(44, 32), 10.0, Color("7fbf55"))
				draw_rect(Rect2(38, 21, 12, 3), Color("f2f7e6"))
				draw_line(Vector2(14, 50), Vector2(50, 50), Color(1, 0.9, 0.6, 0.4), 1.0)
