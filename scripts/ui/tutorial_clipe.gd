class_name TutorialClipe
extends TextureRect
## "GIF" do tutorial: sequência de quadros JPG (00.jpg, 01.jpg...) numa pasta.
## Godot não lê GIF; quadros importados funcionam no navegador e no .exe.
## Os quadros só carregam na 1ª vez que a aba abre e tocam em loop.

const MAX_QUADROS := 80

var pasta := ""
var fps := 10.0
var _quadros: Array[Texture2D] = []
var _carregado := false
var _t := 0.0
var _esperando := false
var _rotulo: Label = null


static func novo(p_pasta: String, tam: Vector2, p_fps: float) -> TutorialClipe:
	var c := TutorialClipe.new()
	c.pasta = p_pasta
	c.fps = p_fps
	c.custom_minimum_size = tam
	c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	c.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_process(false)
	return c


func _quadro(i: int) -> String:
	return "%s/%02d.jpg" % [pasta, i]


func tem_quadros() -> bool:
	return ResourceLoader.exists(_quadro(0)) or (ClipesWeb.precisa() and ClipesWeb.estado != ClipesWeb.FALHOU)


func tocar(sim: bool) -> void:
	# Navegador: os clipes vêm num pacote à parte, baixado na 1ª vez (ClipesWeb).
	if sim and not _carregado and ClipesWeb.precisa():
		ClipesWeb.pedir(get_tree())
		_esperando = true
		_aviso(true)
		set_process(true)
		return
	if sim and not _carregado:
		_carregado = true
		for i in MAX_QUADROS:
			if not ResourceLoader.exists(_quadro(i)):
				break
			var tex := load(_quadro(i)) as Texture2D
			if tex:
				_quadros.append(tex)
		if not _quadros.is_empty():
			texture = _quadros[0]
	set_process(sim and _quadros.size() > 1)


func _process(delta: float) -> void:
	if _esperando:
		if ClipesWeb.estado == ClipesWeb.BAIXANDO:
			return
		_esperando = false
		_aviso(false)
		if ClipesWeb.estado == ClipesWeb.PRONTO:
			tocar(true)
			if _quadros.is_empty() and get_parent() is Control:
				(get_parent() as Control).visible = false  # esta classe não tem clipe
		elif get_parent() is Control:
			(get_parent() as Control).visible = false  # sem internet: sem clipe
		return
	if _quadros.size() < 2:
		set_process(false)
		return
	_t += delta
	texture = _quadros[int(_t * fps) % _quadros.size()]


## "Carregando clipe..." no lugar do quadro enquanto o pacote baixa (navegador).
func _aviso(sim: bool) -> void:
	if sim and _rotulo == null:
		_rotulo = Estilo.rotulo("Carregando clipe...", Estilo.T_PEQUENO, Estilo.TEXTO_FRACO, Estilo.CORPO)
		_rotulo.set_anchors_preset(Control.PRESET_FULL_RECT)
		_rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_rotulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(_rotulo)
	elif not sim and _rotulo:
		_rotulo.queue_free()
		_rotulo = null
