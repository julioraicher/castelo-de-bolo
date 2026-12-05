class_name ArrowRain
extends Node3D
## Poder do Arqueiro: marca um círculo no chão e, depois de um aviso de WARN s,
## faz chover flechas nele. O dano vem em pulsos (a cada PULSE s) em todo
## inimigo dentro do círculo; as flechas são só visuais, desenhadas numa
## MultiMesh (uma chamada de desenho para todas).

const WARN := 0.8
const PULSE := 0.5
const SPAWN_EVERY := 0.05
const DROP_HEIGHT := 11.0
const FALL_SPEED := 32.0
const MAX_ARROWS := 16

var _game: Game
var _shooter: Unit
var _radius := 4.0
var _damage := 10.0
var _duration := 3.0
var _t := 0.0
var _pulse_t := 0.0
var _spawn_t := 0.0
var _arrows: Array[Vector3] = []
var _arremate := false
var _mm: MultiMesh
var _marker_mat: ShaderMaterial


func setup(game: Game, shooter: Unit, center: Vector3, radius: float, damage: float, duration: float) -> void:
	_game = game
	_shooter = shooter
	_radius = radius
	_damage = damage
	_duration = duration
	global_position = center
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # animado à mão

	# Marca no chão (MarcaChao): pisca no aviso, depois o relógio da borda esvazia.
	var col := Config.team_color(shooter.team)
	_marker_mat = MarcaChao.criar(self, "chuva", radius, col.lightened(0.2), col, duration, WARN)

	# Decisão 8 (FX-20): a mesma flecha do tiro normal (haste, ponta e penas na
	# cor do time) no lugar do cilindro chapado.
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.mesh = FxProjetil.malha_flecha(Config.team_color(shooter.team).lightened(0.35))
	_mm.instance_count = MAX_ARROWS
	_mm.visible_instance_count = 0
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = _mm
	mmi.material_override = FxProjetil.mat_solido()
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


func _physics_process(delta: float) -> void:
	_t += delta
	if _t < WARN:
		_marker_mat.set_shader_parameter("alerta", absf(sin(_t * 18.0)))  # pisca: "saia daqui!"
		return
	var raining := _t < WARN + _duration
	if raining:
		_marker_mat.set_shader_parameter("alerta", 0.0)
		_spawn_t -= delta
		while _spawn_t <= 0.0 and _arrows.size() < MAX_ARROWS:
			_spawn_t += SPAWN_EVERY
			var r := _radius * sqrt(randf())  # √u: pontos uniformes no disco, não amontoados no centro
			var a := randf() * TAU
			_arrows.append(Vector3(r * cos(a), DROP_HEIGHT + randf() * 3.0, r * sin(a)))
		_pulse_t -= delta
		if _pulse_t <= 0.0:
			_pulse_t = PULSE
			_hit_inside()
			Sfx.play("shoot", global_position, 0.25)
	else:
		if not _arremate:
			_arremate = true
			_salva_final()
		_marker_mat.set_shader_parameter("alpha_geral", maxf(1.0 - (_t - WARN - _duration) * 2.0, 0.0))
		if _arrows.is_empty():
			queue_free()
			return

	# Flechas caindo (só visual).
	var i := 0
	while i < _arrows.size():
		_arrows[i].y -= FALL_SPEED * delta
		if _arrows[i].y <= 0.3:
			_arrows.remove_at(i)
		else:
			i += 1
	_mm.visible_instance_count = _arrows.size()
	for k in _arrows.size():
		_mm.set_instance_transform(k, Transform3D(Basis(Vector3.RIGHT, 0.15 - PI / 2).scaled(Vector3.ONE * 1.3), _arrows[k]))  # ponta (-z) para baixo


func _hit_inside() -> void:
	for u in _game.units:
		if not u.alive or u.team == _shooter.team:
			continue
		var d := u.global_position - global_position
		if absf(d.y) > Config.DY_AREA:
			continue
		d.y = 0
		if d.length() <= _radius + 0.5:
			u.take_damage(_damage, _shooter, d.normalized() if d.length() > 0.1 else Vector3.FORWARD, 0.3, false, "flecha", 3)


## Arremate: a última salva cai junta no centro, fere mais e arremessa.
func _salva_final() -> void:
	if not is_instance_valid(_shooter):
		return
	var r := _radius * 0.6
	var col := Config.team_color(_shooter.team).lightened(0.5)
	Fx.ring(_game, global_position, col, r)
	FxPoder.arremate_chuva(_game, global_position, r, Config.team_color(_shooter.team))
	Fx.burst(_game, global_position + Vector3(0, 0.5, 0), col, 22, 9.0)
	Sfx.play("explosao", global_position, 0.1, 1.3, -3.0)
	Sfx.play("sino", global_position, 0.05, 0.7)
	_game.camera.shake_at(global_position, 0.4)
	for u in _game.units:
		if not u.alive or u.team == _shooter.team:
			continue
		var d := u.global_position - global_position
		if absf(d.y) > Config.DY_EXPLOSAO:
			continue
		d.y = 0
		if d.length() <= r:
			u.take_damage(_damage * Config.cfg.chuva_arremate_mult, _shooter, d.normalized() if d.length() > 0.1 else Vector3.FORWARD, 1.2)
			u.launch(5.0)
