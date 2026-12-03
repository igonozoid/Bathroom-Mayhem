extends CharacterBody2D

const RUN_SPEED = 260.0
const JUMP_VELOCITY = -620.0
const FLOOR_Y = 805.0
const SHORT_JUMP = -400.0
const SLIDE_TIME = 0.6
const SWIPE = 26.0
const DOUBLE_TAP = 0.28
const RELIEF_COOLDOWN = 3.0
const PRESSURE_RATE = 5.9
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

const HIP_HEIGHT = 44.0
const TORSO_LEN = 32.0
const THIGH_LEN = 23.0
const SHIN_LEN = 23.0
const UPPER_ARM_LEN = 19.0
const FOREARM_LEN = 18.0
const HEAD_RADIUS = 10.5

@export var skin_color: Color = Color(0.95, 0.72, 0.60)
@export var hair_base_color: Color = Color(0.05, 0.06, 0.10)
@export var hair_highlight_color: Color = Color(0.08, 0.48, 1.0)
@export var eye_color: Color = Color(0.15, 0.68, 1.0)
@export var top_color: Color = Color(0.97, 0.98, 1.0)
@export var shorts_color: Color = Color(0.12, 0.66, 0.66)
@export var shoe_color: Color = Color(0.96, 0.96, 0.98)

enum State { RUNNING, TRIPPING_FAIL, WON, READY }
var current_state: State = State.READY
var panic_level: float = 0.2
var pressure: float = 16.0
var dignity: int = 100
var paper: int = 0
var mayhem: int = 0
var relief_cooldown: float = 0.0
var slide_time: float = 0.0
var slide_queued: bool = false
var slide_k: float = 0.0
var touch_id: int = -1
var touch_from: Vector2 = Vector2.ZERO
var touch_swiped: bool = false
var last_tap: float = -10.0
var fail_reason: String = ""
var ronco_t: float = 2.0
var coracao_t: float = 0.0
var walk_cycle: float = 0.0
var bob_offset: float = 0.0
var lean_angle: float = 0.0
var grounded: bool = true

var hair_points: Array[Vector2] = []
var hair_prev_points: Array[Vector2] = []
const HAIR_SEGMENTS = 14
const HAIR_SEG_LEN = 5.5

var fail_timer: float = 0.0
## Tipo de queda: tropeco, cachorro, banhista, gaivota ou code_brown.
var fail_kind: String = "tropeco"
var pose: Dictionary = {}
var head_ang: float = 0.0
var jorrando: bool = false
## Busto: mola amortecida, excitada pelos passos, pulos e pousos.
var bust_y: float = 0.0
var bust_v: float = 0.0
var _vy_antes: float = 0.0
var anim_t: float = 0.0

@onready var manchas = get_node_or_null("../Manchas")
@onready var tela = get_node_or_null("../RespingosTela")
const Fx := preload("res://gfx/fx.gd")

signal disaster_happened(origin_pos: Vector2)
signal relieved(origin_pos: Vector2)
signal won

func _ready() -> void:
	scale = Vector2(2.0, 2.0)
	z_index = 10
	global_position = Vector2(150.0, FLOOR_Y - (52.0 * scale.y))
	for i in range(HAIR_SEGMENTS):
		var start_pos = global_position + Vector2(-8 * i, -HIP_HEIGHT - TORSO_LEN)
		hair_points.append(start_pos)
		hair_prev_points.append(start_pos)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()
		return
	if current_state != State.RUNNING:
		return
	# O mouse chega como toque (emulate_touch_from_mouse), então basta tratar toque.
	# Arrastar para cima: pulo (segurar: mais alto). Arrastar para baixo: deslize.
	# Toque duplo sem arrastar: alívio — sem pular junto.
	if event is InputEventScreenTouch:
		if event.pressed:
			if touch_id >= 0:
				return
			touch_id = event.index
			touch_from = event.position
			touch_swiped = false
		elif event.index == touch_id:
			touch_id = -1
			if touch_swiped:
				release_jump()
			elif anim_t - last_tap <= DOUBLE_TAP:
				last_tap = -10.0
				relief()
			else:
				last_tap = anim_t
	elif event is InputEventScreenDrag and event.index == touch_id and not touch_swiped:
		var dy: float = event.position.y - touch_from.y
		if dy < -SWIPE:
			touch_swiped = true
			last_tap = -10.0
			jump()
		elif dy > SWIPE:
			touch_swiped = true
			last_tap = -10.0
			slide()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_up"):
		if not event.is_echo():
			jump()
	elif event.is_action_released("ui_accept") or event.is_action_released("ui_up"):
		release_jump()
	elif event.is_action_pressed("ui_down"):
		if not event.is_echo():
			slide()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F:
		relief()

func jump() -> void:
	if grounded:
		slide_time = 0.0
		velocity.y = JUMP_VELOCITY
		grounded = false
		Som.tocar("pulo", -3.0)

## Soltar cedo corta a subida: toque curto, pulo baixo.
func release_jump() -> void:
	if not grounded and velocity.y < SHORT_JUMP:
		velocity.y = SHORT_JUMP

## No ar, o gesto derruba Luana e o deslize começa ao tocar o chão.
func slide() -> void:
	if grounded:
		slide_time = SLIDE_TIME
		Som.tocar("deslize", -2.0)
		_puff(Vector2(global_position.x, FLOOR_Y), Color(0.9, 0.7, 0.5, 0.6), 8, 70.0, 3.0)
	else:
		slide_queued = true
		velocity.y = maxf(velocity.y, 900.0)

func sliding() -> bool:
	return slide_time > 0.0 and grounded

func relief() -> void:
	if relief_cooldown > 0.0:
		return
	relief_cooldown = RELIEF_COOLDOWN
	Som.tocar("alivio", 0.0, randf_range(0.9, 1.1))
	pressure = maxf(0.0, pressure - 24.0)
	dignity = maxi(0, dignity - 9)
	_puff(to_global(_get_hip_pos() + Vector2(-12, -2)), Color(0.55, 0.62, 0.2, 0.6), 22, 130.0, 7.0)
	Fx.fedor(get_parent(), to_global(_get_hip_pos() + Vector2(-10, -4)))
	relieved.emit(global_position)

func _puff(pos: Vector2, col: Color, amount: int, speed: float, size: float) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = amount
	p.lifetime = 0.7
	p.direction = Vector2(-1, -0.4)
	p.spread = 50.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, -50)
	p.scale_amount_min = size * 0.5
	p.scale_amount_max = size
	var g := Gradient.new()
	g.set_color(0, col)
	g.set_color(1, Color(col, 0.0))
	p.color_ramp = g
	p.position = pos
	p.z_index = 11
	get_parent().add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)

## O menu libera a corrida.
func start() -> void:
	if current_state == State.READY:
		current_state = State.RUNNING

## Chegou ao banheiro.
func win() -> void:
	if current_state != State.RUNNING:
		return
	current_state = State.WON
	Som.para()
	Som.tocar("vitoria")
	get_tree().create_timer(0.9).timeout.connect(Som.tocar.bind("descarga"))
	won.emit()

func _process_won(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	slide_time = 0.0
	_apply_virtual_floor(delta)
	walk_cycle += delta * absf(velocity.x) * 0.05
	bob_offset = 0.0
	modulate.a = move_toward(modulate.a, 0.0, delta * 2.5)

func _physics_process(delta: float) -> void:
	if current_state == State.RUNNING:
		_process_running(delta)
	elif current_state == State.TRIPPING_FAIL:
		_process_fail(delta)
	elif current_state == State.WON:
		_process_won(delta)
	else:
		_apply_virtual_floor(delta)
		lean_angle = lerp(lean_angle, 0.06, delta * 6.0)
		bob_offset = 1.0 + sin(anim_t * 2.4) * 1.0
	slide_k = move_toward(slide_k, 1.0 if sliding() else 0.0, delta * 9.0)
	_mola_busto(delta)
	anim_t += delta
	_update_hair_physics(delta)
	queue_redraw()

## Poeira ao pousar; na queda, um baque com estrelinhas e o celular vibrando.
func _pousou(vy: float) -> void:
	var chao := Vector2(global_position.x, FLOOR_Y)
	if current_state == State.TRIPPING_FAIL:
		Fx.poeira(get_parent(), chao, 22)
		Fx.estrelas(get_parent(), to_global(_get_head_pos()))
		Som.tocar("queda", -6.0, 0.8)
		Config.vibra(180)
	elif vy > 300.0:
		Fx.poeira(get_parent(), chao, 7)


func _mola_busto(delta: float) -> void:
	var dv := velocity.y - _vy_antes
	_vy_antes = velocity.y
	var forca := -bust_y * 520.0 - bust_v * 9.0
	if current_state == State.RUNNING and grounded and slide_k < 0.5:
		forca += -cos(walk_cycle * 2.0) * (260.0 + panic_level * 160.0)
	elif current_state == State.READY:
		forca += sin(anim_t * 4.8) * 40.0
	bust_v += forca * delta + clampf(-dv, -900.0, 900.0) * 0.035
	bust_y = clampf(bust_y + bust_v * delta, -2.4, 2.4)


func _apply_virtual_floor(delta: float) -> void:
	var target_y = FLOOR_Y - (52.0 * scale.y)
	if not grounded:
		velocity.y += gravity * delta
	global_position += velocity * delta
	if global_position.y >= target_y and velocity.y >= 0.0:
		global_position.y = target_y
		if not grounded:
			_pousou(velocity.y)
		velocity.y = 0.0
		grounded = true
		if slide_queued:
			slide_queued = false
			if current_state == State.RUNNING:
				slide()

func _process_running(delta: float) -> void:
	pressure = minf(100.0, pressure + PRESSURE_RATE * delta)
	relief_cooldown = maxf(0.0, relief_cooldown - delta)
	slide_time = maxf(0.0, slide_time - delta)
	panic_level = lerp(0.2, 1.0, pressure / 100.0)
	Som.ritmo((pressure - 30.0) / 70.0)
	# Barriga ronca quando aperta; o coração dispara perto do limite.
	ronco_t -= delta
	if pressure > 55.0 and ronco_t <= 0.0:
		ronco_t = randf_range(3.0, 6.0) * (1.4 - pressure / 100.0)
		Som.tocar("ronco", -2.0, randf_range(0.85, 1.1))
	coracao_t -= delta
	if pressure > 82.0 and coracao_t <= 0.0:
		coracao_t = lerpf(0.85, 0.45, (pressure - 82.0) / 18.0)
		Som.tocar("coracao", -4.0)
	if pressure >= 100.0:
		trigger_fail("CODE BROWN!", "code_brown")
		return
	velocity.x = lerp(RUN_SPEED, RUN_SPEED * 1.45, panic_level)
	_apply_virtual_floor(delta)
	if grounded:
		walk_cycle += delta * (12.0 + panic_level * 8.0)
		bob_offset = abs(sin(walk_cycle)) * 5.0
	else:
		bob_offset = 0.0
	lean_angle = lerp(lean_angle, 0.28 + panic_level * 0.22, delta * 10.0)

## Cada coisa derruba Luana de um jeito. A queda sempre termina num desastre.
func trigger_fail(reason: String = "TROMBOU!", kind: String = "tropeco") -> void:
	if current_state == State.TRIPPING_FAIL or current_state == State.WON:
		return
	current_state = State.TRIPPING_FAIL
	fail_reason = reason
	fail_kind = kind
	Som.freia()
	slide_time = 0.0
	slide_k = 0.0
	slide_queued = false
	fail_timer = 0.0
	grounded = false
	match kind:
		"cachorro":
			velocity = Vector2(170.0, -440.0)
		"banhista":
			velocity = Vector2(380.0, -380.0)
		"gaivota":
			velocity = Vector2(-70.0, -260.0)
		"code_brown":
			velocity = Vector2(velocity.x * 0.3, 0.0)
			grounded = true
		_:
			velocity = Vector2(230.0, -200.0)
	if kind == "code_brown":
		Som.tocar("gemido")
	else:
		Som.tocar("queda")
		Som.tocar("grito", -2.0, randf_range(0.95, 1.08))
	_calcula_pose()
	emit_signal("disaster_happened", global_position)

## Quando começa o jato e quando ele para (segundos depois da queda).
func _jato() -> Vector2:
	match fail_kind:
		"code_brown":
			return Vector2(0.9, 3.2)
		"cachorro":
			return Vector2(0.45, 2.6)
		"gaivota":
			return Vector2(0.55, 2.6)
	return Vector2(0.35, 2.4)

func _process_fail(delta: float) -> void:
	fail_timer += delta
	var j := _jato()
	if fail_kind == "code_brown" and fail_timer >= j.x and fail_timer - delta < j.x:
		# O jato empurra Luana para a frente.
		velocity = Vector2(260.0, -300.0)
		grounded = false
		Som.tocar("peidao")
	if grounded:
		velocity.x = move_toward(velocity.x, 0, (420.0 if fail_kind == "banhista" else 800.0) * delta)
		rotation = lerp_angle(rotation, 0.0, minf(1.0, delta * 14.0))
	_apply_virtual_floor(delta)
	_calcula_pose()
	var jorra := fail_timer > j.x and fail_timer < j.y
	if jorra and not jorrando:
		Som.jorro(true)
		if tela:
			tela.respinga(get_global_transform_with_canvas() * _get_hip_pos(), 1.4)
		Config.vibra(400)
	elif not jorra and jorrando:
		Som.jorro(false)
	jorrando = jorra
	if jorra and manchas:
		var hip: Vector2 = pose["hip"]
		var u: Vector2 = (pose["sh"] - hip).normalized()
		var n := Vector2(-u.y, u.x)
		var bunda := (-n * 0.85 - u * 0.5).normalized()
		var origem := to_global(hip + bunda * 7.0)
		var forca := 1.6 if fail_timer - j.x < 0.5 else 1.0
		if tela and randf() < 0.03:
			tela.respinga(get_global_transform_with_canvas() * hip, 0.5)
		for _i in range(6):
			var dir := bunda.rotated(randf_range(-0.4, 0.4) + rotation)
			var vel := dir * randf_range(380.0, 820.0) * forca + Vector2(0, -120)
			var cor := Color(0.44, 0.25, 0.09).lerp(Color(0.26, 0.14, 0.05), randf())
			manchas.gota(origem, vel, randf_range(2.0, 5.0), cor, randf_range(1.5, 3.0))

## Pose da queda no tempo atual: quadril, ombro, cabeça, mãos e pés (locais),
## mais a rotação do corpo inteiro enquanto voa.
func _calcula_pose() -> void:
	var t := fail_timer
	var w := sin(t * 16.0)
	var hip := Vector2(0, 8)
	var sh := Vector2(8, -22)
	var fb := Vector2(-10, 50)
	var ff := Vector2(10, 50)
	var hb := Vector2.ZERO
	var hf := Vector2.ZERO
	var no_ar := not grounded
	match fail_kind:
		"tropeco", "code_brown":
			if fail_kind == "code_brown" and t < _jato().x:
				# Trava, pernas cruzadas, mãos no bumbum, tremendo inteira.
				var tremor := sin(t * 70.0) * 1.2
				hip = Vector2(tremor, 16)
				sh = hip + Vector2(6 + tremor, -30)
				fb = Vector2(-9, 50)
				ff = Vector2(9, 50)
				hb = hip + Vector2(-11, 0)
				hf = hip + Vector2(-9, 4)
				rotation = 0.0
			elif no_ar:
				# Mergulho de super-herói, braços para a frente.
				rotation = lerp_angle(rotation, 1.25, 0.18)
				hip = Vector2(0, 10)
				sh = hip + Vector2(4, -32)
				fb = hip + Vector2(-6, 40)
				ff = hip + Vector2(6, 36)
				hb = sh + Vector2(6, -20)
				hf = sh + Vector2(10, -18)
			else:
				# De cara na areia, bunda para cima, pernas esperneando.
				hip = Vector2(0, 22)
				sh = Vector2(27, 42)
				fb = Vector2(-12, 50)
				ff = Vector2(-22 + w * 6.0, 28 + w * 5.0)
				hb = sh + Vector2(12, 8)
				hf = sh + Vector2(-2, 9)
		"cachorro":
			if no_ar:
				# Cambalhota encolhida, girando para a frente.
				rotation = t * 7.2
				hip = Vector2(0, 14)
				sh = hip + Vector2(10, -26)
				fb = hip + Vector2(16, 10)
				ff = hip + Vector2(20, 6)
				hb = hip + Vector2(18, 8)
				hf = hip + Vector2(22, 4)
			else:
				# Sentada na areia, pernas em V para o alto, braços abanando.
				hip = Vector2(0, 44)
				sh = hip + Vector2(-10, -30)
				fb = hip + Vector2(22 + w * 3.0, -32)
				ff = hip + Vector2(32, -24 - w * 3.0)
				hb = sh + Vector2(-14, 24)
				hf = sh + Vector2(18 + w * 6.0, -16 + w * 6.0)
		"banhista":
			if no_ar:
				# Estrela no ar, dando voltas.
				rotation = t * 8.5
				hip = Vector2(0, 8)
				sh = hip + Vector2(0, -32)
				fb = hip + Vector2(-22, 34)
				ff = hip + Vector2(22, 34)
				hb = sh + Vector2(-26, -6)
				hf = sh + Vector2(26, -6)
			else:
				# Escorpião: de bruços, deslizando, pés sobre as costas.
				hip = Vector2(0, 41)
				sh = Vector2(32, 43)
				fb = hip + Vector2(6, -24)
				ff = hip + Vector2(12 + w * 2.0, -30)
				hb = sh + Vector2(16, 5)
				hf = sh + Vector2(12, 7)
		"gaivota":
			if no_ar:
				# Tombando para trás, braços em hélice.
				rotation = lerp_angle(rotation, -1.4, 0.12)
				hip = Vector2(0, 8)
				sh = hip + Vector2(-2, -32)
				fb = hip + Vector2(10, 40)
				ff = hip + Vector2(18, 30)
				hb = sh + Vector2(cos(t * 20.0) * 18.0, sin(t * 20.0) * 18.0)
				hf = sh + Vector2(cos(t * 20.0 + PI) * 18.0, sin(t * 20.0 + PI) * 18.0)
			else:
				# De costas, pedalando no ar.
				hip = Vector2(0, 42)
				sh = hip + Vector2(-31, 4)
				var c := cos(t * 14.0)
				var s := sin(t * 14.0)
				ff = hip + Vector2(10 + c * 7.0, -32 + s * 7.0)
				fb = hip + Vector2(6 - c * 7.0, -30 - s * 7.0)
				hb = sh + Vector2(-4, -18 + w * 4.0)
				hf = sh + Vector2(12, -20 - w * 4.0)
	var u := (sh - hip).normalized()
	var n := Vector2(-u.y, u.x)
	pose = {"hip": hip, "sh": sh, "hd": sh + u * 11.0 + n * 1.5, "fb": fb, "ff": ff, "hb": hb, "hf": hf}
	head_ang = u.angle() + PI * 0.5

func _update_hair_physics(delta: float) -> void:
	var root_global = to_global(_get_head_pos() + Vector2(-HEAD_RADIUS * 0.95, -5.0))
	hair_points.set(0, root_global)
	hair_prev_points.set(0, root_global)
	var wind = Vector2(-180.0, sin(Time.get_ticks_msec() * 0.008) * 35.0)
	for i in range(1, HAIR_SEGMENTS):
		var vel = (hair_points[i] - hair_prev_points[i]) * 0.85
		hair_prev_points[i] = hair_points[i]
		hair_points[i] += vel + (Vector2(0, 380.0) + wind) * delta * delta
		hair_points[i] = Vector2(hair_points[i].x, minf(hair_points[i].y, FLOOR_Y - 6.0))
	for _iter in range(6):
		hair_points.set(0, root_global)
		for i in range(HAIR_SEGMENTS - 1):
			var diff = hair_points[i + 1] - hair_points[i]
			var dist = diff.length()
			if dist > 0:
				var corr = diff * ((dist - HAIR_SEG_LEN) / dist) * 0.5
				if i > 0:
					hair_points[i] += corr
				hair_points[i + 1] -= corr

func _get_hip_pos() -> Vector2:
	if current_state == State.TRIPPING_FAIL and not pose.is_empty():
		return pose["hip"]
	return Vector2(0, 8.0 + bob_offset).lerp(Vector2(-4, 41), slide_k)

func _get_shoulder_pos() -> Vector2:
	var hip = _get_hip_pos()
	if current_state == State.TRIPPING_FAIL and not pose.is_empty():
		return pose["sh"]
	var reto = hip + Vector2(sin(lean_angle) * TORSO_LEN, -cos(lean_angle) * TORSO_LEN)
	return reto.lerp(hip + Vector2(-29, -13), slide_k)

func _get_head_pos() -> Vector2:
	var shoulder = _get_shoulder_pos()
	if current_state == State.TRIPPING_FAIL and not pose.is_empty():
		return pose["hd"]
	return shoulder + Vector2(sin(lean_angle * 0.5) * 11.0, -11.0).lerp(Vector2(-3, -9), slide_k)

func _solve_ik(root: Vector2, target: Vector2, la: float, lb: float, bend: float) -> Vector2:
	var diff = target - root
	var dist = clamp(diff.length(), 1.0, la + lb - 0.1)
	var dir = diff.normalized()
	var n = Vector2(-dir.y, dir.x) * bend
	var a = acos(clamp((la * la + dist * dist - lb * lb) / (2.0 * la * dist), -1.0, 1.0))
	return root + (dir * cos(a) + n * sin(a)) * la

# ---------------------------------------------------------------- aparência
# Luana é desenhada por código, de perfil 3/4 para a direita. O esqueleto
# (quadril, ombro, cabeça) vem das funções acima; aqui só há forma e luz.

const CONTRALUZ := Color(1.0, 0.72, 0.42)
const PUPILA := Color("141624")
const LABIO := Color("a84f55")


func _draw() -> void:
	var hip = _get_hip_pos()
	var sh = _get_shoulder_pos()
	var hd = _get_head_pos()
	var fb = Vector2(-cos(walk_cycle + PI) * 24.0, 50.0 - max(0.0, sin(walk_cycle + PI)) * 21.0)
	var ff = Vector2(-cos(walk_cycle) * 24.0, 50.0 - max(0.0, sin(walk_cycle)) * 21.0)
	var hb = sh + Vector2(cos(walk_cycle) * 19.0 + 5.0, 19.0 - maxf(0.0, cos(walk_cycle)) * 12.0)
	# Braços alternam com as pernas; no aperto, a mão da frente vai à barriga.
	var hf = sh + Vector2(-cos(walk_cycle) * 19.0 + 5.0, 19.0 - maxf(0.0, -cos(walk_cycle)) * 12.0)
	hf = hf.lerp(hip.lerp(sh, 0.4) + Vector2(8.0, 0.0), smoothstep(0.55, 0.8, panic_level))
	if current_state == State.RUNNING and not grounded:
		fb = hip + Vector2(-14, 30)
		ff = hip + Vector2(17, 25)
		hb = sh + Vector2(21, -9)
		hf = sh + Vector2(-21, -5)
	elif current_state == State.READY:
		fb = Vector2(-7, 50.0)
		ff = Vector2(6, 50.0)
		hb = sh + Vector2(1, 21)
		hf = sh + Vector2(4, 21 + sin(anim_t * 2.4))
	elif current_state == State.TRIPPING_FAIL and not pose.is_empty():
		fb = pose["fb"]
		ff = pose["ff"]
		hb = pose["hb"]
		hf = pose["hf"]
	if slide_k > 0.0:
		fb = fb.lerp(hip + Vector2(31, 7), slide_k)
		ff = ff.lerp(hip + Vector2(42, 5), slide_k)
		hb = hb.lerp(sh + Vector2(-9, 17), slide_k)
		hf = hf.lerp(sh + Vector2(24, -2), slide_k)
	if absf(rotation) < 0.15:
		_draw_shadow()
	_draw_arm(sh + Vector2(2, 1), hb, skin_color.darkened(0.2))
	_draw_leg(hip + Vector2(1.5, 0.5), fb, true)
	_draw_hair()
	_draw_leg(hip, ff, false)
	_draw_torso(hip, sh)
	_draw_head(hd)
	_draw_arm(sh + Vector2(-2, 1), hf, skin_color)


func _draw_shadow() -> void:
	var y = (FLOOR_Y - global_position.y) / scale.y
	var k = clamp(1.0 - (y - 52.0) / 130.0, 0.35, 1.0)
	draw_set_transform(Vector2(2, y + 1.0), 0.0, Vector2(1.0, 0.17))
	draw_circle(Vector2.ZERO, 24.0 * k, Color(0.08, 0.03, 0.12, 0.42 * k))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _seg(p1: Vector2, p2: Vector2, r1: float, r2: float, col: Color) -> void:
	draw_circle(p1, r1, col)
	draw_circle(p2, r2, col)
	if p1.distance_to(p2) < 0.05:
		return
	var n = Vector2(-(p2 - p1).y, (p2 - p1).x).normalized()
	draw_colored_polygon(PackedVector2Array([p1 + n * r1, p2 + n * r2, p2 - n * r2, p1 - n * r1]), col)


## Membro com volume: base, sombra embaixo e contraluz nas costas.
func _limb(p1: Vector2, p2: Vector2, r1: float, r2: float, col: Color, light: float) -> void:
	_seg(p1, p2, r1, r2, col.darkened(0.16))
	var d = Vector2(0.8, -0.5)
	_seg(p1 + d, p2 + d, r1 * 0.82, r2 * 0.8, col)
	if light > 0.0:
		var n = Vector2(-(p2 - p1).y, (p2 - p1).x).normalized()
		if n.x > 0.0:
			n = -n
		draw_line(p1 + n * r1 * 0.85, p2 + n * r2 * 0.85, Color(CONTRALUZ, 0.5 * light), 1.0)


## Contorno fechado suavizado (Catmull-Rom).
func _smooth(pts: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	var c := pts.size()
	for i in c:
		for j in 4:
			out.append(pts[i].cubic_interpolate(pts[(i + 1) % c], pts[(i - 1 + c) % c], pts[(i + 2) % c], j / 4.0))
	return out


func _draw_arm(r: Vector2, t: Vector2, c: Color) -> void:
	var reach = UPPER_ARM_LEN + FOREARM_LEN - 0.5
	if r.distance_to(t) > reach:
		t = r + (t - r).normalized() * reach
	var j = _solve_ik(r, t, UPPER_ARM_LEN, FOREARM_LEN, 1.0)
	_limb(r, j, 4.4, 3.5, c, 1.0)
	_limb(j, t, 3.4, 2.4, c, 0.6)
	draw_circle(t, 2.9, c)
	var d = (t - j).normalized()
	draw_line(t, t + d * 4.6, c, 2.4)
	draw_line(t + Vector2(-d.y, d.x) * 1.6, t + d * 4.0 + Vector2(-d.y, d.x) * 2.4, c.darkened(0.08), 1.8)


func _draw_leg(hip: Vector2, ft: Vector2, back: bool) -> void:
	var c = skin_color.darkened(0.2) if back else skin_color
	var sc = shorts_color.darkened(0.25) if back else shorts_color
	var tc = shoe_color.darkened(0.22) if back else shoe_color
	var reach = THIGH_LEN + SHIN_LEN - 0.4
	if hip.distance_to(ft) > reach:
		ft = hip + (ft - hip).normalized() * reach
	var k = _solve_ik(hip, ft, THIGH_LEN, SHIN_LEN, -1.0)
	_limb(hip, k, 7.8, 5.4, c, 0.0)
	_limb(k, ft, 5.3, 2.9, c, 0.8)
	# Short até o meio da coxa, com barra branca
	var m = hip.lerp(k, 0.36)
	_seg(hip, m, 8.3, 7.6, sc)
	var n = Vector2(-(k - hip).y, (k - hip).x).normalized()
	draw_line(m + n * 7.4, m - n * 7.4, top_color.darkened(0.25 if back else 0.05), 1.8)
	# Meia e tênis, apontados conforme a canela
	draw_line(ft.lerp(k, 0.22), ft, tc.darkened(0.1), 5.6)
	var toe = Vector2(1, 0).rotated(clamp((ft - k).angle() - PI * 0.5, -0.2, 1.1))
	var up = Vector2(toe.y, -toe.x)
	var a = ft + up * -0.2
	_seg(a - toe * 2.0, a + toe * 7.0, 3.6, 2.6, tc)
	draw_line(a - toe * 5.0 - up * 2.8, a + toe * 9.0 - up * 2.4, shorts_color.darkened(0.15 if back else 0.0), 1.9)
	draw_line(a + toe * 1.0 + up * 2.4, a + toe * 4.0 - up * 1.4, shorts_color, 1.4)


func _draw_torso(hip: Vector2, sh: Vector2) -> void:
	var u = (sh - hip).normalized()
	var n = Vector2(-u.y, u.x)
	var h = hip.distance_to(sh)
	var p = func(x: float, k: float) -> Vector2: return hip + n * x + u * h * k
	draw_colored_polygon(_smooth(PackedVector2Array([
		p.call(-7.8, -0.14), p.call(-8.2, 0.08), p.call(-5.6, 0.36), p.call(-6.0, 0.66),
		p.call(-6.4, 0.9), p.call(-2.8, 1.05), p.call(3.6, 1.04), p.call(6.0, 0.88),
		p.call(6.9, 0.7), p.call(5.8, 0.55), p.call(4.9, 0.36), p.call(6.0, 0.14),
		p.call(6.6, 0.0), p.call(5.6, -0.16)])), skin_color)
	draw_colored_polygon(PackedVector2Array([
		p.call(-7.4, 0.1), p.call(-5.2, 0.38), p.call(-5.6, 0.66), p.call(-5.6, 0.88),
		p.call(-3.2, 0.88), p.call(-2.8, 0.6), p.call(-2.6, 0.36), p.call(-4.6, 0.1)]), skin_color.darkened(0.17))
	draw_circle(p.call(3.6, 0.27), 0.7, skin_color.darkened(0.3))
	# Short
	draw_colored_polygon(_smooth(PackedVector2Array([
		p.call(-8.2, -0.2), p.call(-8.6, 0.06), p.call(-7.2, 0.17), p.call(0.0, 0.13),
		p.call(6.4, 0.12), p.call(7.2, 0.0), p.call(6.4, -0.22)])), shorts_color)
	draw_line(p.call(-7.4, 0.16), p.call(6.4, 0.12), top_color, 1.8)
	# Regata esportiva
	draw_colored_polygon(_smooth(PackedVector2Array([
		p.call(-6.4, 0.46), p.call(-6.6, 0.74), p.call(-5.6, 0.92), p.call(-2.6, 0.94),
		p.call(0.6, 0.86), p.call(3.6, 0.93), p.call(6.2, 0.86), p.call(7.3, 0.7),
		p.call(6.3, 0.54), p.call(5.8, 0.44), p.call(0.0, 0.42)])), top_color)
	draw_colored_polygon(PackedVector2Array([p.call(-6.3, 0.48), p.call(-6.4, 0.76), p.call(-3.6, 0.82), p.call(-3.2, 0.46)]), top_color.darkened(0.2))
	draw_line(p.call(-6.4, 0.46), p.call(5.8, 0.44), shorts_color, 2.0)
	draw_line(p.call(-4.0, 0.9), p.call(-2.6, 1.04), top_color, 2.4)
	draw_line(p.call(4.2, 0.9), p.call(2.8, 1.03), top_color, 2.4)
	draw_polyline(PackedVector2Array([p.call(-5.4, 0.36), p.call(-5.9, 0.66), p.call(-6.0, 0.88)]), Color(CONTRALUZ, 0.6), 1.0)
	# Busto, coberto pela regata, balançando na mola.
	var b: Vector2 = p.call(7.2, 0.69) + u * bust_y * 1.6 + n * absf(bust_y) * 0.3
	var base_b: Vector2 = p.call(4.0, 0.69)
	draw_colored_polygon(_smooth(PackedVector2Array([
		base_b + u * 5.4, b + u * 4.2 + n * 1.0, b + n * 3.6, b - u * 3.4 + n * 2.0,
		b - u * 4.8 - n * 0.6, base_b - u * 5.2])), top_color)
	draw_colored_polygon(_smooth(PackedVector2Array([
		b - u * 1.4 + n * 3.0, b - u * 3.8 + n * 1.6, b - u * 4.6 - n * 0.4, base_b - u * 4.0, b - u * 2.2])), top_color.darkened(0.16))
	draw_line(b + u * 2.4 + n * 0.6, b + u * 0.6 + n * 2.6, Color(1, 1, 1, 0.9), 1.1)
	draw_line(b - u * 4.6 - n * 0.4, base_b - u * 5.0, shorts_color, 1.6)


func _blinking() -> bool:
	return current_state == State.RUNNING and fmod(anim_t, 3.1) < 0.11


func _draw_head(hd: Vector2) -> void:
	var fail = current_state == State.TRIPPING_FAIL
	var medo = 1.0 if fail else clamp((panic_level - 0.2) / 0.8, 0.0, 1.0)
	_seg(_get_shoulder_pos(), hd + Vector2(0, 5), 3.3, 3.0, skin_color.darkened(0.18))
	var ang = head_ang if fail else sin(walk_cycle) * 0.03
	draw_set_transform(hd, ang, Vector2(0.94, 0.94))
	# Nuca
	draw_circle(Vector2(-2.0, -1.6), 11.6, hair_base_color)
	# Rosto
	draw_colored_polygon(_smooth(PackedVector2Array([
		Vector2(-6.5, -5.0), Vector2(0.0, -8.5), Vector2(7.6, -6.0), Vector2(9.4, -0.6),
		Vector2(8.6, 4.4), Vector2(6.0, 8.8), Vector2(3.6, 10.2), Vector2(-2.6, 6.4), Vector2(-7.0, 1.0)])), skin_color)
	draw_colored_polygon(_smooth(PackedVector2Array([
		Vector2(-6.6, -2.0), Vector2(-3.4, 1.5), Vector2(-0.8, 5.6), Vector2(3.0, 9.8), Vector2(-2.6, 6.4), Vector2(-7.0, 1.0)])), skin_color.darkened(0.14))
	draw_circle(Vector2(-5.6, 1.4), 2.3, skin_color.darkened(0.06))
	draw_circle(Vector2(-5.4, 1.6), 1.1, skin_color.darkened(0.25))
	# Bochechas e sardas
	draw_circle(Vector2(0.4, 4.0), 2.1, Color(0.95, 0.42, 0.4, 0.2 + 0.25 * medo))
	draw_circle(Vector2(8.0, 3.8), 1.4, Color(0.95, 0.42, 0.4, 0.2 + 0.25 * medo))
	for f in [Vector2(-0.4, 3.1), Vector2(1.2, 2.8), Vector2(2.2, 3.7), Vector2(0.4, 4.5), Vector2(7.2, 3.0), Vector2(8.2, 3.6)]:
		draw_circle(f, 0.42, Color(0.6, 0.33, 0.24, 0.75))
	# Olhos: arregalam com o pânico
	var ab = 2.3 + 0.7 * medo
	for e in [[Vector2(2.0, 0.0), 2.3], [Vector2(7.4, -0.1), 1.6]]:
		var c: Vector2 = e[0]
		var w: float = e[1]
		if _blinking():
			draw_line(c + Vector2(-w, 0.4), c + Vector2(w, 0.4), PUPILA, 1.0)
			continue
		draw_set_transform_matrix(Transform2D(ang, Vector2(0.94, 0.94), 0.0, hd) * Transform2D(0.0, Vector2(w / ab, 1.0), 0.0, c))
		draw_circle(Vector2.ZERO, ab, Color.WHITE)
		draw_circle(Vector2(0.7, 0.2), ab * 0.66, eye_color.darkened(0.15))
		draw_circle(Vector2(0.8, 0.2), ab * (0.4 - 0.12 * medo), PUPILA)
		draw_circle(Vector2(0.1, -0.7), 0.6, Color.WHITE)
		draw_set_transform(hd, ang, Vector2(0.94, 0.94))
		draw_line(c + Vector2(-w, -ab * 0.75), c + Vector2(w * 0.9, -ab * 0.95), PUPILA, 1.1)
	# Sobrancelhas aflitas
	draw_line(Vector2(-0.6, -3.2 + medo * 0.2), Vector2(3.4, -4.4 - medo * 1.1), hair_base_color, 1.2)
	draw_line(Vector2(6.3, -4.4 - medo * 1.1), Vector2(8.9, -3.2 + medo * 0.2), hair_base_color, 1.1)
	# Nariz com o piercing na ponte
	draw_line(Vector2(5.3, 1.6), Vector2(5.8, 3.4), skin_color.darkened(0.25), 0.9)
	draw_circle(Vector2(4.6, -1.6), 0.55, Color("e8f2ff"))
	draw_circle(Vector2(5.6, -1.6), 0.55, Color("e8f2ff"))
	# Boca: dentes cerrados, depois aberta
	if fail:
		draw_circle(Vector2(4.6, 7.0), 2.3, Color("3a1220"))
		draw_rect(Rect2(3.0, 5.1, 3.2, 1.1), Color.WHITE)
	else:
		var bh = 1.0 + 1.3 * medo
		draw_rect(Rect2(2.2, 6.3 - bh * 0.5, 5.0, bh + 0.7), LABIO)
		draw_rect(Rect2(2.7, 6.6 - bh * 0.5, 4.0, bh), Color.WHITE)
		draw_line(Vector2(2.7, 6.6), Vector2(6.7, 6.6), Color(0.5, 0.45, 0.55), 0.5)
	# Franja
	draw_colored_polygon(_smooth(PackedVector2Array([
		Vector2(-9.5, 1.5), Vector2(-11.0, -6.0), Vector2(-5.0, -12.6), Vector2(3.5, -12.8),
		Vector2(9.0, -8.0), Vector2(9.8, -2.6), Vector2(7.6, -5.6), Vector2(3.0, -7.4),
		Vector2(-2.0, -5.2), Vector2(-4.8, -1.6), Vector2(-6.6, 3.0)])), hair_base_color)
	draw_polyline(PackedVector2Array([Vector2(-8.5, -5.0), Vector2(-4.5, -9.6), Vector2(1.0, -10.8)]), hair_highlight_color, 1.8)
	draw_polyline(PackedVector2Array([Vector2(-4.5, -5.5), Vector2(-0.5, -8.2), Vector2(4.5, -9.0)]), hair_highlight_color.lightened(0.15), 1.1)
	draw_polyline(PackedVector2Array([Vector2(-7.0, -10.6), Vector2(-1.0, -13.0), Vector2(4.5, -12.2)]), Color(CONTRALUZ, 0.55), 1.0)
	# Suor
	for i in int(1 + medo * 3.0):
		var k = fmod(anim_t * 1.5 + i * 0.37, 1.0)
		draw_circle(Vector2(-9.0 - k * 9.0, -9.0 + i * 3.0 - k * 5.0 + k * k * 9.0), 1.15, Color(0.75, 0.92, 1.0, 1.0 - k))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Rabo de cavalo sobre a corda física, com mechas azuis.
func _draw_hair() -> void:
	var pts := PackedVector2Array()
	for p in hair_points:
		pts.append(to_local(p))
	for i in range(HAIR_SEGMENTS - 1):
		var k0 = float(i) / (HAIR_SEGMENTS - 1)
		var k1 = float(i + 1) / (HAIR_SEGMENTS - 1)
		_seg(pts[i], pts[i + 1], 1.2 + 4.6 * sin(PI * (0.2 + 0.78 * k0)), 1.2 + 4.6 * sin(PI * (0.2 + 0.78 * k1)), hair_base_color)
	for o in [-1.4, 1.5]:
		var linha := PackedVector2Array()
		for i in range(2, HAIR_SEGMENTS - 1):
			linha.append(pts[i] + Vector2(0, o))
		draw_polyline(linha, hair_highlight_color, 1.4)
	draw_circle(pts[0], 3.2, shorts_color)
