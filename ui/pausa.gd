extends CanvasLayer
## Pausa: botão II, Esc, P, o "voltar" do Android ou o app indo para segundo
## plano. Continuar, recomeçar, configurações ou voltar ao menu.

const Estilo := preload("res://ui/estilo.gd")
const Config_UI := preload("res://ui/configuracoes.gd")
const Menu := preload("res://menu.gd")

var raiz: Control
var painel: Control
var cfg_ui: Control
var continuar: Button

@onready var luana = get_node_or_null("../Luana")
@onready var placar = get_node_or_null("../Placar")


func _ready() -> void:
	layer = 11
	process_mode = Node.PROCESS_MODE_ALWAYS
	if placar:
		placar.pausa_pedida.connect(pausa)
	raiz = Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.visible = false
	add_child(raiz)
	var veu := ColorRect.new()
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.color = Color(0.05, 0.02, 0.09, 0.6)
	raiz.add_child(veu)
	painel = Control.new()
	painel.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(painel)
	Estilo.painel(painel, Rect2(50, 150, 260, 330))
	var t := Estilo.texto(painel, "PAUSA", Rect2(50, 166, 260, 44), 28, Color("f6913a"))
	t.add_theme_font_override("font", Estilo.FONTE)
	continuar = Estilo.botao(painel, "CONTINUAR", Rect2(80, 226, 200, 46), 20)
	continuar.pressed.connect(retoma)
	Estilo.botao(painel, "RECOMEÇAR", Rect2(80, 284, 200, 42), 17).pressed.connect(func():
		get_tree().paused = false
		get_tree().reload_current_scene())
	Estilo.botao(painel, "CONFIGURAÇÕES", Rect2(80, 338, 200, 42), 16).pressed.connect(_abre_config)
	Estilo.botao(painel, "MENU INICIAL", Rect2(80, 392, 200, 42), 16).pressed.connect(func():
		Menu.pular = false
		get_tree().paused = false
		get_tree().reload_current_scene())


func _pode() -> bool:
	return luana != null and luana.current_state == luana.State.RUNNING


func pausa() -> void:
	if not _pode() or get_tree().paused:
		return
	get_tree().paused = true
	Som.pausa(true)
	raiz.visible = true
	painel.visible = true
	continuar.grab_focus()


func retoma() -> void:
	if cfg_ui:
		cfg_ui.queue_free()
		cfg_ui = null
	raiz.visible = false
	get_tree().paused = false
	Som.pausa(false)


func _abre_config() -> void:
	painel.visible = false
	cfg_ui = Config_UI.new()
	raiz.add_child(cfg_ui)
	cfg_ui.foca()
	cfg_ui.fechou.connect(func():
		cfg_ui.queue_free()
		cfg_ui = null
		painel.visible = true
		continuar.grab_focus())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_P):
		if get_tree().paused and raiz.visible:
			if cfg_ui == null:
				retoma()
		else:
			pausa()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		pausa()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		pausa()
