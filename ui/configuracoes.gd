extends Control
## Tela de configurações (usada pelo menu e pela pausa): volumes, efeitos de
## tela, partículas, vibração e apagar o recorde.

const Estilo := preload("res://ui/estilo.gd")

signal fechou

var _apagar: Button
var _confirma := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	var p := Estilo.painel(self, Rect2(24, 80, 312, 470))
	var t := Estilo.texto(p, "CONFIGURAÇÕES", Rect2(0, 12, 312, 40), 22, Color("f6913a"))
	t.add_theme_font_override("font", Estilo.FONTE)
	_volume(p, "Música", 70, Config.musica, func(v): Config.musica = v)
	_volume(p, "Efeitos sonoros", 140, Config.efeitos, func(v): Config.efeitos = v)
	_liga(p, "Efeitos de tela", 210, Config.efeitos_tela, func(v): Config.efeitos_tela = v)
	_liga(p, "Partículas", 262, Config.particulas, func(v): Config.particulas = v)
	_liga(p, "Vibração (celular)", 314, Config.vibrar, func(v): Config.vibrar = v)
	_apagar = Estilo.botao(p, "APAGAR RECORDE", Rect2(56, 368, 200, 36), 14)
	_apagar.pressed.connect(_apaga)
	var v := Estilo.botao(p, "VOLTAR", Rect2(86, 416, 140, 42), 18)
	v.name = "Voltar"
	v.pressed.connect(func():
		Config.salva()
		fechou.emit())


func foca() -> void:
	(find_child("Voltar", true, false) as Button).grab_focus()


func _volume(p: Panel, nome: String, y: float, valor: float, aplica: Callable) -> void:
	Estilo.texto(p, nome, Rect2(20, y, 272, 24), 15, Estilo.CREME, HORIZONTAL_ALIGNMENT_LEFT)
	var s := HSlider.new()
	s.position = Vector2(20, y + 28)
	s.size = Vector2(272, 24)
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = valor
	s.value_changed.connect(func(x):
		aplica.call(x)
		Config.mudou.emit())
	p.add_child(s)


func _liga(p: Panel, nome: String, y: float, valor: bool, aplica: Callable) -> void:
	var c := CheckButton.new()
	c.text = nome
	c.position = Vector2(14, y)
	c.size = Vector2(284, 40)
	c.button_pressed = valor
	c.add_theme_font_size_override("font_size", 14)
	c.add_theme_color_override("font_color", Estilo.CREME)
	c.add_theme_color_override("font_pressed_color", Estilo.CREME)
	c.add_theme_color_override("font_hover_color", Estilo.CREME)
	c.add_theme_color_override("font_hover_pressed_color", Estilo.CREME)
	c.add_theme_color_override("font_focus_color", Estilo.CREME)
	c.toggled.connect(func(x):
		aplica.call(x)
		Config.mudou.emit())
	p.add_child(c)


func _apaga() -> void:
	if not _confirma:
		_confirma = true
		_apagar.text = "CONFIRMA? TOQUE DE NOVO"
		return
	Config.apaga_recorde()
	_apagar.text = "RECORDE APAGADO"
	_apagar.disabled = true
