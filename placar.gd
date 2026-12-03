extends CanvasLayer
## Distância, pressão, avisos, recorde e tela de fim. Depois da queda, um toque recomeça.

const PX_POR_METRO := 50.0
const ESPERA := 1.6      # a queda aparece antes do cartão
const TRAVA := 0.35      # evita reiniciar com um toque que já vinha
const ARQUIVO := "user://recorde.cfg"
const COBRE := Color("b0703c")
const CREME := Color("ffe9c8")

var inicio_x := 0.0
var metros := 0
var recorde := 0
var tempo_fim := -1.0
var reiniciando := false

var rotulo: Label
var rotulo_recorde: Label
var cartao: Control
var titulo: Label
var resultado: Label
var dica: Label
var barra: ColorRect
var estagio: Label
var alivio: Label
var aviso: Label
var aviso_t := 0.0

@onready var luana = get_node_or_null("../Luana")
@onready var gerente = get_node_or_null("../GerenciadorPraia")


func _ready() -> void:
	layer = 9
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO) == OK:
		recorde = int(cfg.get_value("placar", "metros", 0))
	if luana:
		inicio_x = luana.global_position.x
		luana.disaster_happened.connect(func(_p): _fim(false))
		luana.won.connect(func(): _fim(true))
		gerente.evento.connect(_avisa)
	rotulo = _rotulo(self, Rect2(18, 22, 160, 34), 26, CREME, HORIZONTAL_ALIGNMENT_LEFT)
	rotulo_recorde = _rotulo(self, Rect2(182, 28, 160, 24), 14, Color("e0b07a"), HORIZONTAL_ALIGNMENT_RIGHT)
	var fundo := ColorRect.new()
	fundo.position = Vector2(18, 60)
	fundo.size = Vector2(324, 14)
	fundo.color = COBRE
	add_child(fundo)
	var vazio := ColorRect.new()
	vazio.position = Vector2(20, 62)
	vazio.size = Vector2(320, 10)
	vazio.color = Color(0.07, 0.04, 0.09)
	add_child(vazio)
	barra = ColorRect.new()
	barra.position = Vector2(20, 62)
	barra.size = Vector2(0, 10)
	add_child(barra)
	for c in [fundo, vazio, barra]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	estagio = _rotulo(self, Rect2(18, 76, 150, 20), 13, CREME, HORIZONTAL_ALIGNMENT_LEFT)
	alivio = _rotulo(self, Rect2(150, 76, 192, 20), 13, CREME, HORIZONTAL_ALIGNMENT_RIGHT)
	aviso = _rotulo(self, Rect2(0, 108, 360, 48), 17, CREME, HORIZONTAL_ALIGNMENT_CENTER)
	_monta_cartao()


## Chamado pelo menu quando a corrida começa.
func comecou() -> void:
	_avisa("Toque: pular · Toque duplo: alívio\nArraste para baixo: deslizar", CREME, 3.5)


func _avisa(texto: String, cor: Color, tempo: float = 1.3) -> void:
	aviso.text = texto
	aviso.add_theme_color_override("font_color", cor)
	aviso_t = tempo


func _estagio(p: float) -> String:
	if p < 30.0: return "CALMA"
	if p < 50.0: return "PRESSÃO"
	if p < 72.0: return "URGENTE"
	if p < 90.0: return "PÂNICO"
	return "CODE BROWN"


func _rotulo(pai: Node, r: Rect2, tam: int, cor: Color, alinha: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.position = r.position
	l.size = r.size
	l.horizontal_alignment = alinha
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.08, 0.9))
	l.add_theme_constant_override("outline_size", 5)
	pai.add_child(l)
	return l


func _monta_cartao() -> void:
	var p := Panel.new()
	p.position = Vector2(40, 130)
	p.size = Vector2(280, 176)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.07, 0.04, 0.09, 0.9)
	s.border_color = COBRE
	s.set_border_width_all(2)
	p.add_theme_stylebox_override("panel", s)
	titulo = _rotulo(p, Rect2(0, 14, 280, 34), 24, Color("f08a4c"), HORIZONTAL_ALIGNMENT_CENTER)
	resultado = _rotulo(p, Rect2(0, 52, 280, 78), 17, CREME, HORIZONTAL_ALIGNMENT_CENTER)
	dica = _rotulo(p, Rect2(0, 136, 280, 26), 15, Color("e0b07a"), HORIZONTAL_ALIGNMENT_CENTER)
	dica.text = "Toque para tentar de novo"
	p.visible = false
	add_child(p)
	cartao = p


func _process(delta: float) -> void:
	if luana and tempo_fim < 0.0:
		metros = maxi(0, int((luana.global_position.x - inicio_x) / PX_POR_METRO))
		rotulo.text = "%d m" % metros
		rotulo_recorde.text = "WC em %d m" % maxi(0, int((gerente.META_X - luana.global_position.x) / PX_POR_METRO))
		alivio.text = "TOQUE DUPLO: ALÍVIO" if luana.relief_cooldown <= 0.0 else "ALÍVIO EM %.1f s" % luana.relief_cooldown
	if luana:
		var k: float = luana.pressure / 100.0
		barra.size.x = 320.0 * k
		barra.color = Color("58cdbf").lerp(Color("f2b24a"), clampf(k * 2.0, 0.0, 1.0)).lerp(Color("f0413c"), clampf(k * 2.0 - 1.0, 0.0, 1.0))
		estagio.text = _estagio(luana.pressure)
	aviso_t -= delta
	aviso.modulate.a = clampf(aviso_t * 3.0, 0.0, 1.0)
	if tempo_fim < 0.0:
		return
	tempo_fim += delta
	cartao.visible = tempo_fim >= ESPERA
	dica.modulate.a = 0.65 + 0.35 * sin(tempo_fim * 5.0)


func _fim(venceu: bool) -> void:
	metros = maxi(0, int((luana.global_position.x - inicio_x) / PX_POR_METRO))
	rotulo.text = "%d m" % metros
	tempo_fim = 0.0
	var novo := metros > recorde
	if novo:
		recorde = metros
		var cfg := ConfigFile.new()
		cfg.set_value("placar", "metros", recorde)
		if cfg.save(ARQUIVO) != OK:
			push_warning("Não foi possível salvar o recorde.")
	aviso_t = 0.0
	titulo.text = "SANTO TRONO!" if venceu else luana.fail_reason
	titulo.add_theme_color_override("font_color", Color("a7f4c0") if venceu else Color("f08a4c"))
	var linha := "Você chegou a tempo!" if venceu else ("%d m · NOVO RECORDE!" % metros if novo else "%d m · Recorde: %d m" % [metros, recorde])
	resultado.text = "%s\nDignidade %d · Papel %d\nCaos x%d" % [linha, luana.dignity, luana.paper, luana.mayhem]


func _input(event: InputEvent) -> void:
	if reiniciando or tempo_fim < ESPERA + TRAVA:
		return
	var toque: bool = (event is InputEventScreenTouch and event.pressed) \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
		or (event.is_action_pressed("ui_accept") and not event.is_echo())
	if toque:
		reiniciando = true
		get_viewport().set_input_as_handled()
		get_tree().reload_current_scene()
