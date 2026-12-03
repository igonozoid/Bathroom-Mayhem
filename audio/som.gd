extends Node
## Som do jogo (autoload "Som"). Tudo sintetizado por código na inicialização,
## sem nenhum arquivo de áudio, como em IRONVEIL e HollowVeil:
## - efeitos curtos para cada ação;
## - ondas do mar em loop;
## - trilha praiana em loop (ukulele, baixo, steel drum e percussão), gerada
##   numa thread. Abafada no menu, acelera com a pressão e freia como fita
##   quando Luana cai.

const RATE := 22050
const ARQUIVO := "user://recorde.cfg"

var ligado := true
var _sfx := {}
var _players: Array[AudioStreamPlayer] = []
var _musica: AudioStreamPlayer
var _ondas: AudioStreamPlayer
var _faixa: AudioStreamWAV
var _tarefa := -1
var _pcm := PackedFloat32Array()
var _quer_musica := false
var _abafada := true
var _filtro: AudioEffectLowPassFilter
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO) == OK:
		ligado = bool(cfg.get_value("som", "ligado", true))
	for nome in ["Musica", "Efeitos"]:
		if AudioServer.get_bus_index(nome) < 0:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, nome)
			AudioServer.set_bus_send(idx, "Master")
	var im := AudioServer.get_bus_index("Musica")
	AudioServer.set_bus_volume_db(im, -2.0)
	# Limitador na saída: nenhum efeito estoura, mesmo vários ao mesmo tempo.
	var limite := AudioEffectHardLimiter.new()
	limite.ceiling_db = -1.0
	AudioServer.add_bus_effect(0, limite)
	_filtro = AudioEffectLowPassFilter.new()
	_filtro.cutoff_hz = 900.0
	AudioServer.add_bus_effect(im, _filtro)
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.bus = "Efeitos"
		add_child(p)
		_players.append(p)
	_musica = AudioStreamPlayer.new()
	_musica.bus = "Musica"
	add_child(_musica)
	_ondas = AudioStreamPlayer.new()
	_ondas.bus = "Efeitos"
	_ondas.volume_db = -9.0
	add_child(_ondas)
	_aplica_mudo()
	# Sem placa de som (testes e CI), não sintetiza nada.
	if DisplayServer.get_name() == "headless":
		return
	_rng.seed = 7
	_gera_efeitos()
	_ondas.stream = _wav(_fx_ondas(), true)
	_ondas.play()
	_rng.seed = 11
	_tarefa = WorkerThreadPool.add_task(_gera_trilha)


func _process(_delta: float) -> void:
	if _tarefa >= 0 and WorkerThreadPool.is_task_completed(_tarefa):
		WorkerThreadPool.wait_for_task_completion(_tarefa)
		_tarefa = -1
		_faixa = _wav(_pcm, true)
		_pcm = PackedFloat32Array()
		if _quer_musica:
			_toca_faixa()
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Musica"), 0, _abafada)


# ---------------------------------------------------------------- API

func tocar(nome: String, volume_db: float = 0.0, tom: float = 1.0) -> void:
	if not _sfx.has(nome):
		return
	var p: AudioStreamPlayer = null
	for q in _players:
		if not q.playing:
			p = q
			break
	if p == null:
		p = _players[0]
		_players.push_back(_players.pop_front())
	p.stream = _sfx[nome]
	p.volume_db = volume_db
	p.pitch_scale = tom * randf_range(0.96, 1.04)
	p.play()


## Trilha do menu: a mesma faixa, abafada.
func musica_menu() -> void:
	_abafada = true
	_musica.pitch_scale = 1.0
	_quer_musica = true
	_toca_faixa()


func musica_corrida() -> void:
	_abafada = false
	_musica.pitch_scale = 1.0
	_quer_musica = true
	_toca_faixa()


## A trilha acelera com o pânico (0 a 1).
func ritmo(panico: float) -> void:
	if _musica.playing and not _abafada:
		_musica.pitch_scale = lerpf(1.0, 1.16, clampf(panico, 0.0, 1.0))


## Queda: a música freia como uma fita.
func freia() -> void:
	_quer_musica = false
	if not _musica.playing:
		return
	var tw := create_tween()
	tw.tween_property(_musica, "pitch_scale", 0.25, 1.1).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_musica, "volume_db", -30.0, 1.1)
	tw.tween_callback(_musica.stop)


func para() -> void:
	_quer_musica = false
	_musica.stop()


func alterna() -> bool:
	ligado = not ligado
	var cfg := ConfigFile.new()
	cfg.load(ARQUIVO)
	cfg.set_value("som", "ligado", ligado)
	cfg.save(ARQUIVO)
	_aplica_mudo()
	return ligado


func _aplica_mudo() -> void:
	AudioServer.set_bus_mute(0, not ligado)


func _toca_faixa() -> void:
	if _faixa == null:
		return
	_musica.volume_db = 0.0
	if _musica.stream != _faixa:
		_musica.stream = _faixa
	if not _musica.playing:
		_musica.play()


# ---------------------------------------------------------------- utilidades

func _wav(buf: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in buf.size():
		bytes.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = bytes
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = buf.size()
	return s


static func _buf(seg: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(seg * RATE))
	return b


static func _hz(midi: float) -> float:
	return 440.0 * pow(2.0, (midi - 69.0) / 12.0)


## Varredura de frequência com envelope de decaimento; onda 0 seno, 1 quadrada, 2 dente de serra.
static func _varre(b: PackedFloat32Array, t0: float, dur: float, f0: float, f1: float, amp: float, onda: int, queda: float = 6.0) -> void:
	var fase := 0.0
	var i0 := int(t0 * RATE)
	var n := int(dur * RATE)
	for i in n:
		if i0 + i >= b.size():
			break
		var k := float(i) / n
		fase += lerpf(f0, f1, k) / RATE
		var s := sin(fase * TAU)
		if onda == 1:
			s = 1.0 if fmod(fase, 1.0) < 0.5 else -1.0
		elif onda == 2:
			s = fmod(fase, 1.0) * 2.0 - 1.0
		var env := minf(1.0, i / (RATE * 0.004)) * exp(-k * queda)
		b[i0 + i] += s * amp * env


func _ruido(b: PackedFloat32Array, t0: float, dur: float, amp: float, corte0: float, corte1: float, queda: float = 4.0) -> void:
	var lp := 0.0
	var i0 := int(t0 * RATE)
	var n := int(dur * RATE)
	for i in n:
		if i0 + i >= b.size():
			break
		var k := float(i) / n
		var a := clampf(lerpf(corte0, corte1, k) / RATE * TAU, 0.0, 1.0)
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * a
		b[i0 + i] += lp * amp * minf(1.0, i / (RATE * 0.005)) * exp(-k * queda)


# ---------------------------------------------------------------- efeitos

func _gera_efeitos() -> void:
	var b: PackedFloat32Array
	b = _buf(0.16)
	_varre(b, 0.0, 0.16, 280.0, 780.0, 0.32, 1, 5.0)
	_sfx["pulo"] = _wav(b)
	b = _buf(0.45)
	_ruido(b, 0.0, 0.45, 1.4, 2500.0, 600.0, 3.0)
	_sfx["deslize"] = _wav(b)
	b = _buf(0.3)
	_varre(b, 0.0, 0.09, 988.0, 988.0, 0.35, 0, 2.0)
	_varre(b, 0.07, 0.22, 1318.0, 1318.0, 0.35, 0, 5.0)
	_sfx["papel"] = _wav(b)
	b = _buf(0.42)
	for i in 3:
		_varre(b, i * 0.06, 0.07, 380.0, 950.0, 0.25, 0, 3.0)
	_varre(b, 0.2, 0.22, 1568.0, 1568.0, 0.3, 0, 5.0)
	_sfx["agua"] = _wav(b)
	b = _buf(0.55)
	_varre(b, 0.0, 0.55, 230.0, 85.0, 0.32, 2, 2.0)
	_varre(b, 0.0, 0.55, 233.0, 87.0, 0.2, 2, 2.0)
	_sfx["cafe"] = _wav(b)
	_sfx["alivio"] = _wav(_fx_alivio())
	_sfx["ronco"] = _wav(_fx_ronco())
	b = _buf(0.5)
	_varre(b, 0.0, 0.14, 70.0, 45.0, 0.7, 0, 5.0)
	_varre(b, 0.22, 0.16, 65.0, 42.0, 0.5, 0, 5.0)
	_sfx["coracao"] = _wav(b)
	b = _buf(0.9)
	_varre(b, 0.0, 0.3, 140.0, 38.0, 0.55, 0, 3.0)
	_ruido(b, 0.0, 0.35, 1.0, 3000.0, 400.0, 6.0)
	_varre(b, 0.12, 0.5, 170.0, 55.0, 0.3, 2, 3.0)
	_ruido(b, 0.12, 0.6, 0.8, 900.0, 200.0, 3.0)
	_sfx["queda"] = _wav(b)
	b = _buf(0.75)
	for k in 2:
		var t0 := k * 0.34
		var fase := 0.0
		var n := int(0.28 * RATE)
		for i in n:
			var x := float(i) / n
			fase += (lerpf(1150.0, 720.0, x) + sin(i / float(RATE) * TAU * 32.0) * 90.0) / RATE
			var s := (1.0 if fmod(fase, 1.0) < 0.35 else -1.0) * 0.22
			b[int(t0 * RATE) + i] += s * minf(1.0, x * 12.0) * (1.0 - x)
	_sfx["gaivota"] = _wav(b)
	b = _buf(1.1)
	var notas := [72, 76, 79, 84]
	for i in notas.size():
		var longa := i == notas.size() - 1
		_varre(b, i * 0.12, 0.6 if longa else 0.14, _hz(notas[i]), _hz(notas[i]), 0.2, 1, 2.0 if longa else 4.0)
		_varre(b, i * 0.12, 0.6 if longa else 0.14, _hz(notas[i] - 12), _hz(notas[i] - 12), 0.22, 0, 2.0 if longa else 4.0)
	_sfx["vitoria"] = _wav(b)
	_sfx["descarga"] = _wav(_fx_descarga())
	b = _buf(0.04)
	_varre(b, 0.0, 0.04, 1800.0, 1400.0, 0.25, 0, 8.0)
	_sfx["clique"] = _wav(b)


## Pum cômico: dente de serra grave com o tom tremendo e um "brrr" na amplitude.
func _fx_alivio() -> PackedFloat32Array:
	var b := _buf(0.8)
	var fase := 0.0
	var jitter := 0.0
	var lp := 0.0
	for i in b.size():
		var x := float(i) / b.size()
		jitter += (_rng.randf_range(-1.0, 1.0) - jitter) * 0.002
		var f := 82.0 * (1.0 + jitter * 3.0) * lerpf(1.15, 0.8, x)
		fase += f / RATE
		var s := fmod(fase, 1.0) * 2.0 - 1.0
		lp += (s - lp) * 0.25
		var brr := 0.65 + 0.35 * sin(i / float(RATE) * TAU * 27.0)
		var env := minf(1.0, x * 30.0) * (1.0 - smoothstep(0.75, 1.0, x))
		b[i] = (lp * 0.9 + _rng.randf_range(-1.0, 1.0) * 0.08) * brr * env * 0.4
	return b


## Ronco de barriga: grave, ondulado, abafado.
func _fx_ronco() -> PackedFloat32Array:
	var b := _buf(0.9)
	var fase := 0.0
	var lp := 0.0
	for i in b.size():
		var x := float(i) / b.size()
		var f := 62.0 + 22.0 * sin(x * TAU * 2.3) + 10.0 * sin(x * TAU * 7.0)
		fase += f / RATE
		var s := sin(fase * TAU) + 0.5 * sin(fase * TAU * 2.0)
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.03
		b[i] = (s * 0.35 + lp * 0.6) * sin(x * PI) * 0.7
	return b


## Descarga: ruído filtrado girando e escoando.
func _fx_descarga() -> PackedFloat32Array:
	var b := _buf(1.6)
	var lp := 0.0
	for i in b.size():
		var x := float(i) / b.size()
		var corte := lerpf(0.25, 0.04, x) * (0.7 + 0.3 * sin(x * TAU * 9.0 * (1.0 - x * 0.5)))
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * corte
		b[i] = lp * minf(1.0, x * 8.0) * (1.0 - x) * 1.3
	return b


## Ondas do mar: ruído grave com duas ondas que sobem e quebram; loop exato de 8 s.
func _fx_ondas() -> PackedFloat32Array:
	var b := _buf(8.0)
	var lp := 0.0
	var lp2 := 0.0
	for i in b.size():
		var x := float(i) / b.size()
		var onda := pow(maxf(0.0, sin(x * TAU)), 3.0) + 0.6 * pow(maxf(0.0, sin(x * TAU * 2.0 + 1.3)), 4.0)
		var corte := 0.02 + 0.08 * onda
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * corte
		lp2 += (lp - lp2) * 0.3
		b[i] = lp2 * (0.25 + 0.9 * onda) * 1.6
	# Emenda suave no ponto do loop.
	var m := int(0.05 * RATE)
	for i in m:
		var k := float(i) / m
		b[i] = lerpf(b[b.size() - m + i], b[i], k)
	return b


# ---------------------------------------------------------------- trilha

## Uma faixa de 16 compassos em Fá maior, 116 bpm, que emenda sem corte:
## as caudas das notas que passam do fim voltam para o começo.
func _gera_trilha() -> void:
	var bpm := 116.0
	var batida := 60.0 / bpm
	var compasso := batida * 4.0
	var b := _buf(compasso * 16.0)
	var raiz := 53  # Fá
	var acordes := [[0, 4, 7], [9, 12, 16], [5, 9, 12], [7, 11, 14]]
	var ordem := [0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 2, 3, 0, 3]
	var cache := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for c in 16:
		var t := c * compasso
		var ac: Array = acordes[ordem[c]]
		# Ukulele: batida para baixo e para cima em colcheias.
		var batidas := [0.0, 1.0, 1.5, 2.5, 3.0, 3.5]
		for bt in batidas:
			var forte: bool = fmod(bt, 1.0) == 0.0
			for j in ac.size():
				var nota: int = raiz + 12 + int(ac[j])
				var atraso: float = j * 0.012 if forte else (ac.size() - 1 - j) * 0.012
				_mistura(b, t + bt * batida + atraso, _timbre(cache, "uke", nota), 0.07 if forte else 0.05)
		# Baixo: tônica no 1 e no 3, quinta no "e" do 2.
		var tonica: int = raiz - 12 + int(ac[0])
		_mistura(b, t, _timbre(cache, "baixo", tonica), 0.32)
		_mistura(b, t + batida * 1.5, _timbre(cache, "baixo", tonica + 7), 0.2)
		_mistura(b, t + batida * 2.0, _timbre(cache, "baixo", tonica), 0.28)
		# Percussão: bumbo no 1 e no 3, aro no 2 e no 4, chocalho nas colcheias.
		for k in 8:
			_mistura(b, t + k * batida * 0.5, _timbre(cache, "chocalho", 0), 0.05 if k % 2 == 0 else 0.08)
		_mistura(b, t, _timbre(cache, "bumbo", 0), 0.5)
		_mistura(b, t + batida * 2.0, _timbre(cache, "bumbo", 0), 0.42)
		_mistura(b, t + batida, _timbre(cache, "aro", 0), 0.16)
		_mistura(b, t + batida * 3.0, _timbre(cache, "aro", 0), 0.16)
	# Steel drum: frases de dois compassos sobre as notas do acorde (A A B A).
	var frases := []
	for f in 2:
		var frase := []
		var pos := 0.0
		while pos < 8.0:
			var dur: float = [0.5, 0.5, 1.0, 0.5, 1.5][rng.randi() % 5]
			frase.append([pos, dur, rng.randi() % 3, rng.randi() % 2])
			pos += dur
		frases.append(frase)
	for par in [[4, 0], [6, 0], [8, 1], [10, 0], [12, 0], [14, 1]]:
		var c0: int = par[0]
		for n in frases[par[1]]:
			var p: float = n[0]
			if p >= 8.0:
				continue
			var c: int = c0 + int(p / 4.0)
			var ac2: Array = acordes[ordem[c]]
			var nota2: int = raiz + 24 + int(ac2[int(n[2])]) + (12 if int(n[3]) == 1 and int(ac2[int(n[2])]) < 7 else 0)
			_mistura(b, c0 * compasso + p * batida, _timbre(cache, "pan", nota2), 0.15)
	var pico := 0.0
	for v in b:
		pico = maxf(pico, absf(v))
	if pico > 0.0:
		for i in b.size():
			b[i] = b[i] / pico * 0.85
	_pcm = b


## Soma uma nota pronta no buffer, dando a volta no fim (loop sem emenda).
static func _mistura(b: PackedFloat32Array, t0: float, nota: PackedFloat32Array, amp: float) -> void:
	var i0 := int(t0 * RATE)
	var n := b.size()
	for i in nota.size():
		b[(i0 + i) % n] += nota[i] * amp


## Timbres em cache por nota: ukulele (corda com harmônicos), baixo,
## steel drum (parciais inarmônicos), bumbo, aro e chocalho.
static func _timbre(cache: Dictionary, tipo: String, nota: int) -> PackedFloat32Array:
	var chave := tipo + str(nota)
	if cache.has(chave):
		return cache[chave]
	var f := _hz(nota)
	var dur: float = {"uke": 0.32, "baixo": 0.42, "pan": 0.45, "bumbo": 0.18, "aro": 0.06, "chocalho": 0.05}[tipo]
	var b := _buf(dur)
	var semente := 1
	for i in b.size():
		var t := float(i) / RATE
		var k: float = t / dur
		var s := 0.0
		match tipo:
			"uke":
				s = (sin(TAU * f * t) + 0.5 * sin(TAU * f * 2.0 * t) * exp(-t * 14.0) + 0.25 * sin(TAU * f * 3.0 * t) * exp(-t * 22.0)) * exp(-t * 9.0)
			"baixo":
				s = (sin(TAU * f * t) + 0.3 * sin(TAU * f * 2.0 * t)) * exp(-t * 5.0)
			"pan":
				s = (sin(TAU * f * t) + 0.45 * sin(TAU * f * 2.0 * t) * exp(-t * 6.0) + 0.2 * sin(TAU * f * 2.76 * t) * exp(-t * 10.0)) * exp(-t * 6.5)
			"bumbo":
				s = sin(TAU * lerpf(110.0, 42.0, k) * t) * exp(-t * 18.0)
			"aro", "chocalho":
				semente = (semente * 1103515245 + 12345) & 0x7fffffff
				var r := float(semente) / 0x7fffffff * 2.0 - 1.0
				if tipo == "aro":
					s = (r * 0.6 + sin(TAU * 1800.0 * t) * 0.6) * exp(-t * 70.0)
				else:
					s = r * exp(-t * 90.0)
		b[i] = s * minf(1.0, t / 0.003)
	cache[chave] = b
	return b
