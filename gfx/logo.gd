extends Control
## Logo do jogo: o emblema, BATHROOM MAYHEM em duas linhas com gradiente de
## pôr do sol e FULL PRESSURE em verde-água. Usado no menu.

const Emblema := preload("res://gfx/emblema.gd")
const FONTE := preload("res://fontes/NotoSerifDisplay-Black.ttf")

const SHADER := """
shader_type canvas_item;
uniform float topo = 0.0;
uniform float altura = 40.0;
varying float ly;
void vertex() { ly = VERTEX.y; }
void fragment() {
	float k = clamp((ly - topo) / altura, 0.0, 1.0);
	vec3 a = vec3(1.0, 0.95, 0.78);
	vec3 b = vec3(0.99, 0.62, 0.27);
	vec3 c = vec3(0.86, 0.27, 0.32);
	vec3 g = k < 0.5 ? mix(a, b, k * 2.0) : mix(b, c, (k - 0.5) * 2.0);
	if (k > 0.46 && k < 0.52) g += 0.12;
	COLOR = vec4(g, COLOR.a);
}
"""

var emblema: Node2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	emblema = Emblema.new()
	emblema.raio = 58.0
	emblema.position = Vector2(size.x * 0.5, 66)
	add_child(emblema)
	var y := 140.0
	for palavra in ["BATHROOM", "MAYHEM"]:
		var l := Label.new()
		l.text = palavra
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, y)
		l.size = Vector2(size.x, 52)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_font_override("font", FONTE)
		l.add_theme_font_size_override("font_size", 42)
		l.add_theme_color_override("font_outline_color", Color("1a0d1e"))
		l.add_theme_constant_override("outline_size", 9)
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
		l.add_theme_constant_override("shadow_offset_y", 3)
		var m := ShaderMaterial.new()
		var sh := Shader.new()
		sh.code = SHADER
		m.shader = sh
		m.set_shader_parameter("topo", 10.0)
		m.set_shader_parameter("altura", 38.0)
		l.material = m
		add_child(l)
		y += 44.0
	var sub := Label.new()
	sub.text = "FULL PRESSURE"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.position = Vector2(0, y + 10)
	sub.size = Vector2(size.x, 24)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var espaco := FontVariation.new()
	espaco.base_font = FONTE
	espaco.spacing_glyph = 5
	sub.add_theme_font_override("font", espaco)
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", Color("6fe0d2"))
	sub.add_theme_color_override("font_outline_color", Color("0f2a30"))
	sub.add_theme_constant_override("outline_size", 4)
	add_child(sub)
