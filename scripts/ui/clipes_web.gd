class_name ClipesWeb
extends Node
## Clipes do Como jogar e das fichas fora do download inicial do navegador
## (decisão do Julio 2026-12-04, AS-01): eram metade do jogo (~25 MB) e o
## navegador baixava tudo antes do menu abrir. No export Web a pasta
## assets/tutorial fica de fora (export_presets.cfg) e vai num pacote à parte,
## clipes.pck (tools/pacote_clipes.gd), baixado na 1ª vez que um clipe toca.
## No .exe e no editor os clipes estão no jogo e nada disto roda.

enum { NADA, BAIXANDO, PRONTO, FALHOU }

const PACOTE := "clipes.pck"
const LOCAL := "user://clipes.pck"
const SENTINELA := "res://assets/tutorial/catapulta/00.jpg"

static var estado := NADA
static var _no: ClipesWeb = null


## Este jogo precisa baixar os clipes (navegador, sem os clipes no pacote principal)?
static func precisa() -> bool:
	return OS.has_feature("web") and estado != PRONTO and not ResourceLoader.exists(SENTINELA)


## Começa o download (uma vez por sessão); quem espera olha `estado`.
static func pedir(arvore: SceneTree) -> void:
	if estado != NADA or arvore == null:
		return
	estado = BAIXANDO
	_no = ClipesWeb.new()
	_no.name = "ClipesWeb"
	_no.process_mode = Node.PROCESS_MODE_ALWAYS  # o menu abre com o jogo pausado
	# Deferido: o 1º clipe pode tocar enquanto o menu ainda monta os filhos.
	arvore.root.add_child.call_deferred(_no)


func _ready() -> void:
	var url := PACOTE
	if OS.has_feature("web"):
		url = str(JavaScriptBridge.eval("new URL('%s', document.baseURI).href" % PACOTE, true))
	var req := HTTPRequest.new()
	# Lê 4 MB por quadro (o padrão, 64 KB, levaria ~380 quadros para os ~24 MB).
	req.download_chunk_size = 4 * 1024 * 1024
	add_child(req)
	req.request_completed.connect(_chegou)
	if req.request(url) != OK:
		_falhar("pedido recusado")


func _chegou(resultado: int, codigo: int, _cab: PackedStringArray, corpo: PackedByteArray) -> void:
	if resultado != HTTPRequest.RESULT_SUCCESS or codigo != 200 or corpo.is_empty():
		_falhar("resultado %d, HTTP %d" % [resultado, codigo])
		return
	var f := FileAccess.open(LOCAL, FileAccess.WRITE)
	if f == null:
		_falhar("não gravou %s" % LOCAL)
		return
	f.store_buffer(corpo)
	f.close()
	if not ProjectSettings.load_resource_pack(LOCAL, false):
		_falhar("pacote inválido")
		return
	estado = PRONTO
	print("Clipes do Como jogar: pacote carregado (%d KB)." % (corpo.size() / 1024))
	queue_free()


func _falhar(porque: String) -> void:
	push_warning("Clipes do Como jogar: não baixaram (%s)." % porque)
	estado = FALHOU
	queue_free()
