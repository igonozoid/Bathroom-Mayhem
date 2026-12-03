extends Node
## Configurações do jogador (autoload "Config"), salvas em user://recorde.cfg.

const ARQUIVO := "user://recorde.cfg"

signal mudou

var musica := 0.8
var efeitos := 1.0
var efeitos_tela := true
var particulas := true
var vibrar := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO) == OK:
		musica = float(cfg.get_value("config", "musica", musica))
		efeitos = float(cfg.get_value("config", "efeitos", efeitos))
		efeitos_tela = bool(cfg.get_value("config", "efeitos_tela", efeitos_tela))
		particulas = bool(cfg.get_value("config", "particulas", particulas))
		vibrar = bool(cfg.get_value("config", "vibrar", vibrar))


func salva() -> void:
	var cfg := ConfigFile.new()
	cfg.load(ARQUIVO)
	for k in ["musica", "efeitos", "efeitos_tela", "particulas", "vibrar"]:
		cfg.set_value("config", k, get(k))
	cfg.save(ARQUIVO)
	mudou.emit()


func apaga_recorde() -> void:
	var cfg := ConfigFile.new()
	cfg.load(ARQUIVO)
	if cfg.has_section("placar"):
		cfg.erase_section("placar")
	cfg.save(ARQUIVO)


func vibra(ms: int) -> void:
	if vibrar:
		Input.vibrate_handheld(ms)
