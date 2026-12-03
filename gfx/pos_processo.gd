extends CanvasLayer
## Pós-processamento (shader do HollowVeil) com gradação de entardecer.
## O pânico de Luana fecha as bordas; o desastre dá um tranco de cor.

const SHADER := preload("res://gfx/post.gdshader")

var mat: ShaderMaterial
var choque := 0.0

@onready var luana = get_node_or_null("../Luana")


func _ready() -> void:
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mat = ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("shadow_tint", Color(0.55, 0.55, 0.75))
	mat.set_shader_parameter("highlight_tint", Color(1.0, 0.92, 0.78))
	mat.set_shader_parameter("grade_amount", 0.22)
	mat.set_shader_parameter("contrast", 1.08)
	mat.set_shader_parameter("saturation", 1.18)
	mat.set_shader_parameter("bloom_threshold", 0.8)
	mat.set_shader_parameter("bloom_strength", 0.3)
	mat.set_shader_parameter("vignette", 0.2)
	mat.set_shader_parameter("grain", 0.012)
	rect.material = mat
	add_child(rect)
	if luana:
		luana.disaster_happened.connect(func(_p): choque = 1.0)


func _process(delta: float) -> void:
	visible = Config.efeitos_tela
	choque = maxf(0.0, choque - delta * 1.6)
	mat.set_shader_parameter("shock", choque)
	mat.set_shader_parameter("flash", choque * 0.12)
	if luana:
		# Só a ponta final do pânico mexe na imagem, para não atrapalhar a leitura.
		mat.set_shader_parameter("madness", smoothstep(0.6, 1.0, luana.panic_level) * 0.35)
