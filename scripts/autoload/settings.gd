extends Node
## Autoload "Settings": preferências do jogador (volume, tela cheia,
## dificuldade...). Salvas em user://configuracoes.cfg, então valem para
## a próxima vez que o jogo abrir. No navegador ficam no próprio navegador.

signal changed

const PATH := "user://configuracoes.cfg"
const DIFFICULTIES := ["Fácil", "Normal", "Difícil"]
const QUALITIES := ["Mínima", "Baixa", "Média", "Alta"]
const KEYS := ["music_volume", "sfx_volume", "fullscreen", "camera_shake", "damage_numbers", "difficulty", "quality", "show_fps", "theme", "auto_quality", "mapa", "tutorial_visto", "alta_ajuste", "nome_online"]
## Alta dinâmica (Ciclo 2.19): o que o AutoQuality já desligou DENTRO da Alta
## para segurar 30 FPS, nesta ordem (do menos visível ao mais visível):
## 0 nada · 1 resolução 3D 80% · 2 + sem brilho (glow) · 3 + sem contorno no cenário.
const ALTA_AJUSTES := ["nada desligado", "resolução 80%", "resolução 80% + sem brilho", "resolução 80% + sem brilho e sem contorno no cenário"]

var music_volume := 0.8      # 0..1
var sfx_volume := 0.9        # 0..1
var fullscreen := false
var camera_shake := true
var damage_numbers := true
var difficulty := 1          # índice em DIFFICULTIES
## Índice em QUALITIES. No navegador começa em Média (WebGL é mais lento).
var quality := 2 if OS.get_name() == "Web" else 3
## Baixa a qualidade sozinho se o FPS ficar baixo no começo da partida (AutoQuality).
var auto_quality := true
var show_fps := false
var theme := 0               # índice em GameConfig.themes
var mapa := 0                # índice em GameConfig.maps
var tutorial_visto := false  # "Como jogar" abre sozinho só na 1ª partida
var nome_online := ""         # apelido na sala com amigos (Ciclo 2.28)
var alta_ajuste := 0         # índice em ALTA_AJUSTES (zera ao escolher qualidade no menu)

## Salva um instante depois da última mudança (caça 2026-11-19, UI-05): antes só
## salvava ao fechar o menu, então mexer nas Configurações, jogar e fechar a aba
## ou o X da janela perdia volume, qualidade e dificuldade. A espera junta os
## vários apply() de um slider arrastado numa gravação só.
var _salvar_t: Timer


func _ready() -> void:
	_salvar_t = Timer.new()
	_salvar_t.one_shot = true
	_salvar_t.wait_time = 0.4
	_salvar_t.process_mode = Node.PROCESS_MODE_ALWAYS  # salva também com o jogo pausado
	_salvar_t.timeout.connect(save)
	add_child(_salvar_t)
	# Os canais vêm de res://default_bus_layout.tres (carregado antes de tudo,
	# inclusive no navegador). Criar aqui é só um plano B.
	_ensure_bus("Musica")
	_ensure_bus("Efeitos")
	_load()
	if OS.get_name() == "Web":
		fullscreen = false  # o navegador só deixa entrar em tela cheia com um clique/tecla
		_web_setup_escape_lock()
	apply()
	_salvar_t.stop()  # acabou de carregar: nada novo para gravar


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _salvar_t and not _salvar_t.is_stopped():
		save()


## Liga/desliga a tela cheia (tecla F, F11 ou o menu).
func toggle_fullscreen() -> void:
	set_fullscreen(DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN)


func set_fullscreen(on: bool) -> void:
	fullscreen = on
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
	save()
	changed.emit()  # a caixa "Tela cheia" do menu acompanha o F11 (UI-20)


## No navegador, Esc sempre tirava da tela cheia (e também pausa o jogo). Com a
## Keyboard Lock API (Chrome, Edge, Opera), em tela cheia o Esc vai para o jogo;
## para sair, segure Esc ou aperte F.
func _web_setup_escape_lock() -> void:
	JavaScriptBridge.eval("""
		document.addEventListener('fullscreenchange', function () {
			var kb = navigator.keyboard;
			if (!kb || !kb.lock) { return; }
			if (document.fullscreenElement) { kb.lock(['Escape']).catch(function () {}); }
			else { kb.unlock(); }
		});
	""", true)


## Multiplicador do tempo de reação dos bots INIMIGOS (maior = mais lentos).
func bot_reaction_mult() -> float:
	return [1.9, 1.0, 0.75][_dif()]


## Dano causado pelos bots inimigos, relativo ao normal.
func bot_damage_mult() -> float:
	return [0.7, 1.0, 1.05][_dif()]


## Online (Ciclo 2.28) vale a dificuldade do anfitrião: é regra, e todos os
## PCs precisam rodar a mesma.
func _dif() -> int:
	if Rede.em_partida:
		return clampi(int(Rede.sala.get("dificuldade", difficulty)), 0, 2)
	return difficulty


func apply() -> void:
	_set_bus_volume("Musica", music_volume)
	_set_bus_volume("Efeitos", sfx_volume)
	_apply_quality_viewport()
	if OS.get_name() != "Web":
		var want := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != want:
			DisplayServer.window_set_mode(want)
	changed.emit()
	if _salvar_t:
		_salvar_t.start()


func save() -> void:
	if _salvar_t:
		_salvar_t.stop()
	var f := ConfigFile.new()
	for key in KEYS:
		f.set_value("jogo", key, get(key))
	f.save(PATH)


func _load() -> void:
	var f := ConfigFile.new()
	if f.load(PATH) != OK:
		return
	for key in KEYS:
		if f.has_section_key("jogo", key):
			var v: Variant = f.get_value("jogo", key)
			# Revisão 3d (UI-07): .cfg velho ou editado não derruba o menu.
			if typeof(v) != typeof(get(key)) and not (typeof(v) in [TYPE_INT, TYPE_FLOAT] and typeof(get(key)) in [TYPE_INT, TYPE_FLOAT]):
				continue
			set(key, v)
	difficulty = clampi(difficulty, 0, DIFFICULTIES.size() - 1)
	quality = clampi(quality, 0, QUALITIES.size() - 1)
	alta_ajuste = clampi(alta_ajuste, 0, ALTA_AJUSTES.size() - 1)
	theme = maxi(theme, 0)
	mapa = maxi(mapa, 0)
	music_volume = clampf(music_volume, 0.0, 1.0)
	sfx_volume = clampf(sfx_volume, 0.0, 1.0)


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")


func _set_bus_volume(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, 0.0001)))
	AudioServer.set_bus_mute(idx, linear <= 0.001)


## Parte da qualidade que vale para a janela inteira. Sombras e brilho ficam
## na Arena, que escuta o sinal `changed`.
func _apply_quality_viewport() -> void:
	if not is_inside_tree():
		return
	var vp := get_viewport()
	# Alta (Ciclo 2.19): FXAA no lugar do MSAA 2X. O MSAA guarda 2 amostras de
	# cobertura por pixel (≈ dobro da banda de escrita, o que mais pesa na placa
	# integrada); o FXAA é uma única passada sobre a imagem pronta e, no toon com
	# contorno de tinta, a diferença quase não aparece.
	# O screen_space_aa do Viewport só existe no Forward+/Mobile: no
	# Compatibility o Godot recusa (a Alta ficou sem nada do 2.19 ao 2.30c).
	# O FXAA é nosso: assets/shaders/fxaa.gdshader numa camada de tela abaixo
	# do HUD (pega o 3D já ampliado; textos e barras continuam nítidos).
	vp.msaa_3d = Viewport.MSAA_DISABLED
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	_fxaa_ligado(quality == 3)
	# Renderiza o 3D numa resolução menor e amplia. Pixels pintados ∝ escala²:
	# 0,9 -> 81%; 0,75 -> 56%; 0,5 -> 25%. Ajuda muito quando a GPU é o gargalo.
	# A Alta usa 0,9 (invisível no estilo pintado); a Alta dinâmica baixa a 0,8.
	var escala_alta := 0.8 if alta_ajuste >= 1 else 0.9
	vp.scaling_3d_scale = [0.5, 0.75, 1.0, escala_alta][quality]


var _fxaa: CanvasLayer


## Camada de tela com o FXAA (ver _apply_quality_viewport). layer 0: depois
## do 3D e antes do HUD (1), placar (5), menus (10) e mira (60).
func _fxaa_ligado(ligado: bool) -> void:
	ligado = ligado and not OS.has_environment("SEM_FXAA")  # print de antes/depois
	if _fxaa == null:
		if not ligado:
			return
		_fxaa = CanvasLayer.new()
		_fxaa.name = "FXAA"
		_fxaa.layer = 0
		var r := ColorRect.new()
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = load("res://assets/shaders/fxaa.gdshader")
		r.material = m
		_fxaa.add_child(r)
		add_child(_fxaa)
	_fxaa.visible = ligado
