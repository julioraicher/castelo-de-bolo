extends SceneTree
## Prancha da decisão 8 da revisão (2026-12-04): os efeitos que brigavam com a
## direção (estrela repetida, primitiva chapada, aditivo, anel triplicado).
## Rode no commit "antes" e no "depois" e compare as duas pranchas:
##   xvfb-run -a -s "-screen 0 1600x1400x24" godot --path . --rendering-driver opengl3 \
##     --rendering-method gl_compatibility --audio-driver Dummy \
##     -s tools/prancha_decisao8.gd -- DIR --sandbox --semente=7
## Use a mesma --semente nos dois. Salva DIR/q_N.png + DIR/legendas.txt; tools/prancha_juntar.py monta a
## prancha antes/depois. Sem tipos do jogo por nome aqui (o script compila
## antes dos autoloads).

var _saida := ""
var _quadros: Array = []  # legendas, na ordem dos q_N.png
var g: Node
var cam: Camera3D


func _init() -> void:
	_rodar.call_deferred()


func _esperar(n: int) -> void:
	for k in n:
		await process_frame


## Espera em tempo de jogo (respeita o time_scale), não em quadros: o xvfb é
## lento e cada quadro dele cobre um pedaço de tempo diferente.
func _segundos(t: float) -> void:
	await create_timer(t, true, false, false).timeout


## Como Arena.random_cake_spot, mas com sorteio próprio (fixo) e exigindo
## 9 m livres atrás (onde fica a câmera).
func _ponto_livre() -> Vector3:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var area: Vector2 = g.arena.map.cake_area
	var p := Vector3.ZERO
	for i in 200:
		p = Vector3(rng.randf_range(-area.x, area.x) * 0.7, 0.0, rng.randf_range(-area.y, area.y) * 0.7)
		var ok := true
		for k in 10:
			var q := p + Vector3((k % 3 - 1) * 2.0, 0, k)
			if g.arena.ground_y(q.x, q.z) > 0.3:
				ok = false
				break
		if ok:
			return p
	return p


func _mirar(alvo: Vector3, dist := 7.0, alto := 5.0) -> void:
	cam.fov = 40.0
	cam.global_position = alvo + Vector3(0, alto, dist)
	cam.look_at(alvo)


func _foto(legenda: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var w := img.get_width()
	var h := img.get_height()
	var cw := int(h * 4.0 / 3.0)
	img = img.get_region(Rect2i((w - cw) / 2, 0, cw, h))
	_quadros.append(legenda)
	img.save_png(_saida.path_join("q_%d.png" % _quadros.size()))
	# Limpa o que sobrou do efeito antes do próximo quadro (tempo rápido).
	var ts := Engine.time_scale
	Engine.time_scale = 4.0
	await _esperar(45)
	Engine.time_scale = ts


func _classe(id: String) -> void:
	g.player.set_class(load("res://config/classes/%s.tres" % id))


func _rodar() -> void:
	_saida = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(_saida)
	root.size = Vector2i(1280, 720)
	root.get_node("/root/Settings").auto_quality = false
	var jogo: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(jogo)
	await _esperar(30)
	g = jogo if "oficinas" in jogo else jogo.find_child("Game", true, false)
	for m in g.get_children():
		if "_painel" in m and m.has_method("_begin"):
			m._painel.visible = false
			m._started = true
	paused = false
	g.hud.visible = false
	await _esperar(40)
	cam = root.get_viewport().get_camera_3d()
	cam.set_process(false)
	cam.set_physics_process(false)
	var u: Node3D = g.player
	var fr: Vector3 = g.arena.forward(u.team)
	# Ponto livre no meio do mapa, sorteado com semente própria: antes e depois
	# saem no mesmo lugar, nasça o jogador onde nascer.
	var pt := _ponto_livre()
	pt.y = g.arena.ground_y(pt.x, pt.z, pt.y + 5.0)
	var lado := Vector3.UP.cross(fr).normalized()
	u.global_position = pt - fr * 3.0
	u.reset_physics_interpolation()
	await _esperar(10)
	var FP: GDScript = load("res://scripts/fx/fx_poder.gd")
	var FH: GDScript = load("res://scripts/fx/fx_herois.gd")
	var FPJ: GDScript = load("res://scripts/fx/fx_projetil.gd")
	var FO: GDScript = load("res://scripts/fx/fx_obra.gd")
	var FX: GDScript = load("res://scripts/fx/fx.gd")
	Engine.time_scale = 0.25

	# 1. Selo Sombrio: marca no chão + selo da assinatura + talismãs.
	_classe("kitsune_sombria")
	var ae: Node3D = load("res://scripts/fx/area_effect.gd").new()
	g.add_child(ae)
	ae.setup(g, u, pt, "selo", 4.0, 0.0, 3.0)
	FP.selo(g, pt, 4.0)
	_mirar(pt, 8.0, 7.0)
	await _segundos(0.6)
	await _foto("Selo Sombrio: estrela e talismãs")
	if is_instance_valid(ae): ae.queue_free()
	await _esperar(40)

	# 2. Chuva de flechas (Yumi): flechas caindo.
	_classe("arqueiro_yumi")
	var ar: Node3D = load("res://scripts/fx/arrow_rain.gd").new()
	g.add_child(ar)
	ar.setup(g, u, pt, 4.0, 0.0, 3.0)
	_mirar(pt + Vector3(0, 2.0, 0), 9.0, 1.0)
	await _segundos(1.6)
	await _foto("Chuva de flechas: as flechas")
	if is_instance_valid(ar): ar.queue_free()
	await _esperar(20)

	# 3. Campo minado: minas em voo.
	_classe("armadilheiro")
	FP.campo_minado(u, [pt + lado * 2.0, pt - lado * 2.0, pt + fr * 2.0])
	_mirar(pt - fr * 1.5 + Vector3(0, 1.5, 0), 5.0, 2.0)
	await _segundos(0.2)
	await _foto("Campo minado: minas voando")
	await _esperar(40)

	# 4. Ringue de sal (dohyo).
	_classe("sumotori")
	FH.dohyo(u, 3.5, 3.0)
	_mirar(u.global_position, 6.0, 4.0)
	await _segundos(0.6)
	await _foto("Ringue de sal: corda e papéis")
	await _esperar(60)

	# 5. Lâmina de vento (Yamabushi) e orbe do vazio, parados no ar.
	var n1 := Node3D.new()
	g.add_child(n1)
	n1.global_position = pt + Vector3(0, 1.2, 0) - lado * 1.0
	FPJ.montar(n1, "vento", Color(0.3, 0.5, 1.0))
	var n2 := Node3D.new()
	g.add_child(n2)
	n2.global_position = pt + Vector3(0, 1.2, 0) + lado * 1.0
	FPJ.montar(n2, "magia", Color(0.3, 0.5, 1.0))
	var bolha := MeshInstance3D.new()
	bolha.mesh = SphereMesh.new()
	bolha.material_override = FX.bubble(Color(1, 0.85, 0.4))
	g.add_child(bolha)
	bolha.global_position = pt + Vector3(0, 1.0, 0) + fr * 2.0
	_mirar(pt + Vector3(0, 1.1, 0), 4.5, 1.2)
	await _segundos(0.1)
	await _foto("Vento, orbe do vazio e bolha")
	for n in [n1, n2, bolha]:
		if is_instance_valid(n): n.queue_free()

	# 6. Saideira (Predero): selo no chão.
	_classe("predero")
	FO.saideira(u, pt, [pt + lado * 1.5, pt - lado * 1.5, pt + fr * 1.5], 0.15)
	_mirar(pt, 8.0, 7.0)
	await _segundos(0.6)
	await _foto("Saideira: selo no chão")
	Engine.time_scale = 1.0
	var f := FileAccess.open(_saida.path_join("legendas.txt"), FileAccess.WRITE)
	f.store_string("\n".join(PackedStringArray(_quadros)))
	f.close()
	quit()
