extends RefCounted
## Partículas simples (adaptado de IRONVEIL, fx.gd): poeira de areia, brilhos
## de coleta, estrelinhas de impacto e nuvens de cheiro.

static func _rampa(c: Color) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, c)
	g.set_color(1, Color(c, 0.0))
	return g


static func explosao(pai: Node, pos: Vector2, cor: Color, qtd: int = 12, vel: float = 120.0,
		vida: float = 0.45, grav: Vector2 = Vector2(0, 300), tam: float = 3.0, dir: Vector2 = Vector2(0, -1), abre: float = 180.0) -> void:
	if pai == null or not Config.particulas:
		return
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = maxi(1, qtd)
	p.lifetime = vida
	p.direction = dir
	p.spread = abre
	p.initial_velocity_min = vel * 0.35
	p.initial_velocity_max = vel
	p.gravity = grav
	p.damping_min = 20.0
	p.damping_max = 60.0
	p.scale_amount_min = tam * 0.6
	p.scale_amount_max = tam
	p.color_ramp = _rampa(cor)
	p.position = pos
	p.z_index = 12
	pai.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


static func poeira(pai: Node, pos: Vector2, qtd: int = 10) -> void:
	explosao(pai, pos, Color(0.95, 0.8, 0.58, 0.8), qtd, 110.0, 0.5, Vector2(0, 160), 5.0, Vector2(0, -1), 80.0)


static func brilho(pai: Node, pos: Vector2, cor: Color) -> void:
	explosao(pai, pos, cor, 16, 170.0, 0.5, Vector2(0, 120), 4.0)
	explosao(pai, pos, Color(1, 1, 1, 0.9), 6, 90.0, 0.3, Vector2.ZERO, 3.0)


static func estrelas(pai: Node, pos: Vector2) -> void:
	explosao(pai, pos, Color(1.0, 0.92, 0.4), 10, 140.0, 0.6, Vector2(0, 60), 4.5)


static func fedor(pai: Node, pos: Vector2) -> void:
	explosao(pai, pos, Color(0.55, 0.68, 0.22, 0.55), 14, 60.0, 1.2, Vector2(0, -60), 9.0, Vector2(-1, -0.6), 60.0)
