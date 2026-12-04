extends Node
## Autoload "Sfx": toca efeitos sonoros e a música.
## Uso: Sfx.play("hit", posicao_3d)  ou  Sfx.play_ui("score").
## Os sons ficam em res://assets/audio/<nome>.ogg ou .wav (.ogg ganha se os dois existirem).
## Variações: <nome>_2.ogg, <nome>_3.ogg... tocam sorteadas (o golpe não soa sempre igual).
## Trocar um som: tools/sons/trocar_som.sh (ver .claude/skills/efeitos-sonoros/SKILL.md).

const SOUNDS := ["swing", "hit", "shoot", "magic", "heal", "pickup", "hat", "eat", "death", "score", "alarm", "dodge", "win", "lose", "block", "power", "power_ready",
	"lancar_metal", "pavio", "fogo", "luz", "sombra", "tinido", "flecha_chao", "brasa", "sino", "implosao", "explosao", "poder_boom", "nivel", "captura",
	"besta_virote", "besta_devolve", "torreta_pronta", "torreta_cai", "catapulta_arma", "catapulta_lanca", "catapulta_meteoro",
	# Assinatura por classe (ClassStats.som_*) e eventos que estavam mudos.
	"samurai_poder", "samurai_final", "sombra_entra", "sombra_sai", "ninja_poder", "ninja_final",
	"kitsune_poder", "kitsune_super", "luz_poder", "sombra_poder", "mutirao", "super_maior",
	"madeira_golpe", "renascer", "corte_critico",
	# Reanimar (Ciclo 2.18): pano arrastando no chão e o "voltou" com sino.
	"reanimar_arrasto", "reanimado",
	# Camada do kit de magia (Ciclo 2.20): um som curto por elemento.
	"magia_selo", "magia_fogo", "magia_vento", "magia_luz", "magia_estouro",
	# Heróis raros (Ciclo 2.23): tools/sons/sintetizar_herois.py + Kenney.
	"papel", "agua", "grasnido", "flauta",
	# Assinatura das 14 classes que estavam no som genérico (2.25c): gerar_sons.py assinaturas2.
	"armadilheiro_poder", "armadilheiro_super", "armadilheiro_final", "arqueiro_yumi_poder", "arqueiro_yumi_super", "arqueiro_yumi_final", "bombardeiro_poder", "bombardeiro_super", "bombardeiro_final", "ronin_oni_poder", "ronin_oni_super", "ronin_oni_final", "sumotori_poder", "sumotori_super", "sumotori_final", "kappa_poder", "kappa_super", "kappa_final", "yamabushi_poder", "yamabushi_super", "yamabushi_final", "karasu_tengu_poder", "karasu_tengu_super", "karasu_tengu_final", "onmyoji_poder", "onmyoji_super", "onmyoji_final", "komuso_poder", "komuso_super", "komuso_final", "mujina_poder", "mujina_super", "mujina_final", "tennin_poder", "tennin_super", "tennin_final",
	"sohei_poder", "sohei_super", "sohei_final", "kusarigama_poder", "kusarigama_super", "kusarigama_final",
	"kitsune_final", "kitsune_luz_final", "kitsune_sombria_final",
	# Heróis 2.27 (Ochimusha, Shishimai, Jorogumo): gerar_sons.py herois227.
	"ochimusha_poder", "ochimusha_super", "ochimusha_final", "ochimusha_fantasma", "ochimusha_flecha", "ochimusha_onibi", "ochimusha_caidos",
	"shishimai_poder", "shishimai_super", "shishimai_final", "shishimai_mordida", "shishimai_sino", "shishimai_taiko", "shishimai_festa",
	"jorogumo_poder", "jorogumo_super", "jorogumo_final", "jorogumo_teia", "jorogumo_fios", "jorogumo_casulo", "seda", "seda_gruda",
	# Heróis 2.27b
	"kodama_poder", "kodama_super", "kodama_final", "kodama_semente", "kodama_brota", "kodama_raizes", "kodama_bosque", "kodama_cai", "kodama_floresta",
	"predero_poder", "predero_super", "predero_final", "garrafa_lancar", "garrafa_quebra", "poca_splash", "poca_fogo", "andaime_sobe", "andaime_cai",
	"kaminari_kozo_poder", "kaminari_kozo_super", "kaminari_kozo_final", "kaminari_choque", "kaminari_carga", "kaminari_trovao", "kaminari_relampago", "kaminari_tambor",
	# Ciclo 2.32 (lote D): itens no chão, espírito e armadilhas: gerar_sons.py itens232.
	"item_pocao", "item_escudo", "item_velocidade", "item_dano", "item_medidor", "item_cai",
	"hitodama_pega", "hitodama_preso", "estrepe_arma", "estrepe_fisga", "mina_arma", "armadilha_some",
	# Porrada no ouvido (2026-12-04): camadas do golpe (baque do corpo, estalo do forte,
	# som da arma) e a abertura do R de quem ainda repetia som.
	"baque", "estalo", "arma_corte", "arma_pancada",
	"arqueiro_super", "construtor_super", "kitsune_luz_super", "kitsune_sombria_super", "samurai_super"]
const POOL_SIZE := 48
## Camadas extras do golpe só até esta distância da câmera (m): longe, só gastariam vozes.
const CAMADAS_LONGE := 40.0

const MAX_VARIACOES := 8

var _streams := {}  # nome -> Array[AudioStream] (1 ou mais variações)
var _pool: Array[AudioStreamPlayer3D] = []
var _next := 0
## Sons de interface (revisão 3d, UI-28): 3 canais em rodízio; um aviso não
## corta mais o anterior.
var _ui: Array[AudioStreamPlayer] = []
var _ui_i := 0
var _music: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # música e sons do menu tocam com o jogo pausado
	for s in SOUNDS:
		var lista: Array[AudioStream] = []
		var base: AudioStream = _carregar("res://assets/audio/%s" % s)
		if base:
			lista.append(base)
		for i in range(2, MAX_VARIACOES + 1):
			var v: AudioStream = _carregar("res://assets/audio/%s_%d" % [s, i])
			if v == null:
				break
			lista.append(v)
		if not lista.is_empty():
			_streams[s] = lista
	for i in POOL_SIZE:
		var p := AudioStreamPlayer3D.new()
		p.bus = "Efeitos"
		p.unit_size = 18.0
		p.max_db = 3.0
		add_child(p)
		_pool.append(p)
	for i in 3:
		var p := AudioStreamPlayer.new()
		p.bus = "Efeitos"
		add_child(p)
		_ui.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = "Musica"
	_music.volume_db = 0.0  # a música gerada já é baixinha; atenuar mais a fazia sumir
	add_child(_music)


func _carregar(sem_extensao: String) -> AudioStream:
	for ext in [".ogg", ".wav"]:
		if ResourceLoader.exists(sem_extensao + ext):
			return load(sem_extensao + ext)
	return null


func _sortear(sound: String) -> AudioStream:
	var lista: Array = _streams[sound]
	return lista[randi() % lista.size()]


## pitch < 1 = mais grave (golpe pesado), > 1 = mais agudo (acerto leve/de longe).
func play(sound: String, at: Vector3, pitch_jitter := 0.08, pitch := 1.0, volume_db := 0.0) -> void:
	if not _streams.has(sound):
		return
	var p := _pool[_next]
	_next = (_next + 1) % POOL_SIZE
	p.stream = _sortear(sound)
	p.global_position = at
	p.pitch_scale = pitch + randf_range(-pitch_jitter, pitch_jitter)
	p.volume_db = volume_db
	p.play()


## Golpe de perto em camadas (2026-12-04, "porrada no ouvido"): o som da arma
## (corte/pancada), o baque do corpo e, no golpe forte, o estalo. O "hit" e o
## assobio ("swing") continuam onde estavam. Só som: não mexe em regra.
func golpe(at: Vector3, arma: String, forte: bool) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam and cam.global_position.distance_to(at) > CAMADAS_LONGE:
		return
	play("arma_" + arma, at, 0.08, 0.9 if forte else 1.0, -2.0)
	play("baque", at, 0.06, 0.85 if forte else 1.0, 0.0 if forte else -5.0)
	if forte:
		play("estalo", at, 0.05, 1.0, -1.0)


func has(sound: String) -> bool:
	return _streams.has(sound)


func play_ui(sound: String) -> void:
	if _streams.has(sound):
		var p := _ui[_ui_i]
		_ui_i = (_ui_i + 1) % _ui.size()
		p.stream = _sortear(sound)
		p.play()


## Fim de partida: a mesma música mais rápida e aguda em degraus.
## 0 = normal, 1 = Hora do Caos (2026-12-04), 2 = morte súbita (Ciclo 2.25).
const MUSICA_DEGRAUS := [1.0, 1.06, 1.12]

func musica_nivel(n: int) -> void:
	if _music:
		_music.pitch_scale = maxf(_music.pitch_scale, MUSICA_DEGRAUS[clampi(n, 0, 2)]) if n > 0 else 1.0


func musica_tensa(liga: bool) -> void:
	musica_nivel(2 if liga else 0)


func start_music() -> void:
	musica_tensa(false)
	var path := "res://assets/audio/music.wav"
	if ResourceLoader.exists(path) and not _music.playing:
		# O loop vem da importação (music.wav.import: loop_mode=2, "Forward"), que funciona
		# igual no .exe e no navegador. Religar no sinal finished deixava um
		# buraco e, no navegador, podia nem tocar de novo.
		_music.stream = load(path)
		_music.play()
