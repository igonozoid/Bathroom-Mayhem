extends RefCounted
## Peças de interface com o mesmo visual (painel escuro, borda de cobre,
## fonte do logo nos botões).

const FONTE := preload("res://fontes/NotoSerifDisplay-Black.ttf")
const COBRE := Color("b0703c")
const CREME := Color("ffe9c8")


static func painel(pai: Node, r: Rect2) -> Panel:
	var p := Panel.new()
	p.position = r.position
	p.size = r.size
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.07, 0.04, 0.09, 0.94)
	s.border_color = COBRE
	s.set_border_width_all(2)
	s.set_corner_radius_all(10)
	p.add_theme_stylebox_override("panel", s)
	pai.add_child(p)
	return p


static func texto(pai: Node, s: String, r: Rect2, tam: int, cor: Color = CREME, alinha: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = s
	l.position = r.position
	l.size = r.size
	l.horizontal_alignment = alinha
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.08, 0.9))
	l.add_theme_constant_override("outline_size", 5)
	pai.add_child(l)
	return l


static func botao(pai: Node, s: String, r: Rect2, tam: int = 18) -> Button:
	var b := Button.new()
	b.text = s
	b.position = r.position
	b.size = r.size
	b.pivot_offset = r.size * 0.5
	b.add_theme_font_override("font", FONTE)
	b.add_theme_font_size_override("font_size", tam)
	for estado in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		b.add_theme_color_override(estado, CREME)
	for par in [["normal", Color(0.07, 0.04, 0.09, 0.9)], ["hover", Color(0.18, 0.09, 0.13, 0.95)],
			["focus", Color(0.18, 0.09, 0.13, 0.95)], ["pressed", Color(0.45, 0.22, 0.12, 0.95)]]:
		var s2 := StyleBoxFlat.new()
		s2.bg_color = par[1]
		s2.border_color = COBRE if par[0] != "focus" else Color("f6c445")
		s2.set_border_width_all(2)
		s2.set_corner_radius_all(8)
		b.add_theme_stylebox_override(par[0], s2)
	b.pressed.connect(Som.tocar.bind("clique"))
	pai.add_child(b)
	return b
