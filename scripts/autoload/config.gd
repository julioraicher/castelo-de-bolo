extends Node
## Autoload "Config": acessível de qualquer script como `Config.cfg`.
## Também registra os controles (InputMap) e dá o tema e as cores dos times.

const TEAM_BLUE := 0
const TEAM_RED := 1
const TEAM_NAMES := ["Azul", "Vermelho"]

## Camadas de física (veja Projeto > Configurações > Nomes de camadas).
const LAYER_WORLD := 1
const LAYER_UNITS := 2
## Barreira que só segura quem ANDA (parapeito da ponte, mureta da muralha,
## trava do rio): tiro, mira do mouse e golpes passam por cima dela.
const LAYER_PASSAGEM := 16

## Altura de "está no raio" (decisão do Julio 2026-12-04, NU-07/IT-05): um
## padrão para golpe, poder de área e peça no chão, com exceções nomeadas. Em
## ponte, rampa e margem o mesmo tipo de golpe acerta ou erra igual em toda peça.
const DY_AREA := 1.8       # golpes, poderes de área, armadilhas, poças, teias
const DY_EXPLOSAO := 2.5   # explosões e pouso da catapulta (a onda sobe)
const DY_MIRA := 4.0       # mira e torreta: até a altura da muralha (3,2 m)

## Teclas (revisão 3d, UI-08): UMA tabela monta o InputMap (_setup_input), a
## lista de controles (controles()) e toda tecla escrita na tela (tecla/k).
## Tecla física (posição no teclado): em AZERTY o texto mostra a letra impressa.
const TECLAS := {
	"move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
	"interact": [KEY_F], "dodge": [KEY_SPACE, KEY_SHIFT], "restart": [KEY_F5],
	"super": [KEY_R], "quick": [KEY_Q], "power": [KEY_E],
	"pause": [KEY_ESCAPE, KEY_P], "fullscreen": [KEY_F11], "placar": [KEY_TAB],
	"teste_morte_subita": [KEY_M], "teste_multikill": [KEY_N], "teste_relogio": [KEY_L],  # só no modo teste
}
const BOTOES := {"attack": MOUSE_BUTTON_LEFT, "block": MOUSE_BUTTON_RIGHT}
const NOMES_TECLA := {KEY_ESCAPE: "Esc", KEY_SPACE: "Espaço", KEY_TAB: "Tab", KEY_SHIFT: "Shift",
	KEY_UP: "Seta", KEY_DOWN: "Seta", KEY_LEFT: "Seta", KEY_RIGHT: "Seta"}
const NOMES_BOTAO := {MOUSE_BUTTON_LEFT: "Clique esquerdo", MOUSE_BUTTON_RIGHT: "Clique direito"}

## Lista de controles mostrada em "Controles" e na pausa: [teclas, o que faz].
## "" nas teclas = texto fixo da segunda coluna da linha (andar, mirar).
const _CONTROLES := [
	["move_up move_left move_down move_right", "andar"],
	["Mouse", "mirar"],
	["attack", "atacar (segure para golpear sem parar)"],
	["block", "defender (segure). Erguido na hora do golpe, contra-ataca. Apanhar muito na defesa quebra a guarda"],
	["quick", "habilidade rápida da classe (recarga curta; cada classe tem a sua, veja a ficha em Classes)"],
	["power", "poder especial, quando a barra de Chi enche"],
	["super", "SUPER, quando a barra dourada enche (abates, dano, itens e espíritos)"],
	["dodge", "esquiva (rolamento rápido)"],
	["interact", "pegar chapéu ou máscara · reanimar · subir e lançar na catapulta"],
	["placar", "placar: pontos, abates, assistências, almas e madeira de todos (segure)"],
	["pause", "pausa, controles e configurações"],
	["fullscreen", "tela cheia"],
	["restart", "reiniciar a partida"],
]


## [teclas (separadas por " ou "), o que faz], lendo o InputMap.
func controles() -> Array:
	var out := []
	for par in _CONTROLES:
		var acoes: PackedStringArray = par[0].split(" ")
		var nomes: PackedStringArray = []
		if acoes.size() == 4:  # andar: as quatro letras numa tecla só
			var letras: PackedStringArray = []
			for a in acoes:
				letras.append(tecla(a))
			nomes.append(" ".join(letras))
		elif TECLAS.has(par[0]):
			for i in TECLAS[par[0]].size():
				nomes.append(tecla(par[0], i))
		elif BOTOES.has(par[0]):
			nomes.append(tecla(par[0]))
		else:
			nomes.append(par[0])
		out.append([" ou ".join(nomes), par[1]])
	return out


## Nome da tecla de uma ação como aparece no teclado de quem joga ("F", "Esc").
func tecla(acao: StringName, i := 0) -> String:
	if BOTOES.has(acao):
		return NOMES_BOTAO[BOTOES[acao]]
	var fisicas: Array = []
	for ev in InputMap.action_get_events(acao):
		if ev is InputEventKey:
			fisicas.append((ev as InputEventKey).physical_keycode)
	if fisicas.is_empty():
		fisicas = TECLAS.get(acao, [])
	if i >= fisicas.size():
		return "?"
	var k: Key = fisicas[i]
	if NOMES_TECLA.has(k):
		return NOMES_TECLA[k]
	if DisplayServer.get_name() != "headless":
		var rotulo := DisplayServer.keyboard_get_label_from_physical(k)
		if rotulo != KEY_NONE:
			k = rotulo
	return OS.get_keycode_string(k)


## A tecla entre colchetes, como o texto corrido e as dicas usam: "[F]".
func k(acao: StringName) -> String:
	return "[%s]" % tecla(acao)


var _re_tecla: RegEx
var _acao_da_tecla := {}

## Texto escrito com a tecla padrão entre colchetes ("[F] pegar") passa a
## mostrar a tecla do teclado de quem joga. HUD (dica, aviso, barras) e menus
## passam todo texto por aqui; quem escreve o texto só usa "[F]", "[Q]", "[Tab]".
func teclas(t: String) -> String:
	if not "[" in t:
		return t
	if _re_tecla == null:
		_re_tecla = RegEx.create_from_string("\\[([^\\]\\s]+)\\]")
		for acao in TECLAS:
			var nome: String = NOMES_TECLA.get(TECLAS[acao][0], OS.get_keycode_string(TECLAS[acao][0]))
			if not _acao_da_tecla.has(nome):
				_acao_da_tecla[nome] = acao
	var out := ""
	var pos := 0
	for m in _re_tecla.search_all(t):
		var nome := m.get_string(1)
		out += t.substr(pos, m.get_start() - pos)
		out += k(_acao_da_tecla[nome]) if _acao_da_tecla.has(nome) else m.get_string()
		pos = m.get_end()
	return out + t.substr(pos)


var cfg: GameConfig = preload("res://config/game_config.tres")


func _ready() -> void:
	_setup_input()


## Tema escolhido em Esc > Configurações (lista em game_config.tres > Mundo).
func theme() -> ThemeConfig:
	var t: int = int(Rede.sala.get("tema", Settings.theme)) if Rede.em_partida else Settings.theme  # online: o do anfitrião
	return cfg.themes[clampi(t, 0, cfg.themes.size() - 1)]


## Mapa escolhido em Esc > Configurações (lista em game_config.tres > Mundo).
func map() -> MapLayout:
	if cfg.maps.is_empty():
		return cfg.map
	var m: int = int(Rede.sala.get("mapa", Settings.mapa)) if Rede.em_partida else Settings.mapa
	return cfg.maps[clampi(m, 0, cfg.maps.size() - 1)]


func team_color(team: int) -> Color:
	return theme().team_colors[team]


func _setup_input() -> void:
	# Teclas registradas por código (tabela TECLAS/BOTOES lá em cima). Você também
	# pode editar em Projeto > Configurações do Projeto > Mapa de Entrada.
	for acao in TECLAS:
		_bind_keys(acao, TECLAS[acao])
	for acao in BOTOES:
		_bind_mouse(acao, BOTOES[acao])


func _bind_keys(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)


func _bind_mouse(action: StringName, button: MouseButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)
