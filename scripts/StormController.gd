class_name StormController
extends Node3D
## Optical and acoustic arrival are separate events. The horizon uses a
## long-range direction. The 3D emitter is placed inside audible game space.
signal struck(distance_metres: float, revealed: bool)
signal thunder_arrived(distance_metres: float)

const SPEED_OF_SOUND := 343.0
const LANTERN := preload("res://scenes/Lantern.tscn")
@export_range(0.0,1.0) var apparition_chance := 0.14
@export var interval_range := Vector2(14,34)
@export var distance_range := Vector2(190,1970)
var reduced_flashes := false
var powered := false
var supply := 0.0
var window_cue := false
var indoor := 0.0
var wind := 0.0
var flash := 0.0
var foreground_threat := 0.0
var _player: LucasController
var _sound: EstateAudio
var _light: DirectionalLight3D
var _env: Environment
var _sky: ShaderMaterial
var _moon: DirectionalLight3D
var _world: Node3D
var _air: Node3D
var _panes: MeshInstance3D
var _window: MeshInstance3D
var _lace: ShaderMaterial
var _lanterns: Array[Node3D] = []
var _filaments: Array[ORMMaterial3D] = []
var _pools: Array[SpotLight3D] = []
var _halos: Array[OmniLight3D] = []
var _seeds := RandomNumberGenerator.new()
var _clock := 0.0
var _next := 11.0
var _age := 20.0
var _strike_dir := Vector3.ZERO
var _strength := 0.0
var _echoes: Array[Dictionary] = []
var _glass_time := 0.0
var _glass_strength := 0.0
var _appearance: Node3D
var _last_cloud := -1.0
var _brightness := 1.0
var _double := true
var _position_at_last_bolt := Vector3.ZERO

func configure(estate: Node3D, atmosphere: Node3D, player: LucasController, audio: EstateAudio) -> void:
	_world = estate
	_air = atmosphere
	_player = player
	_sound = audio
	_seeds.randomize()
	_env = atmosphere.get_node("WorldEnvironment").environment
	_moon = atmosphere.get_node("Moon")
	_light = atmosphere.get_node("Lightning")
	_sky = _env.sky.sky_material
	_panes = estate.get_node("Facade/WindowGlass")
	_window = estate.get_node("Facade/ClaraWindow")
	_lace = estate.get_node("Facade/TornLace").material_override
	for i in 3:
		var head := estate.get_node("Lamp"+str(i)) as Node3D
		var fixture := LANTERN.instantiate()
		head.add_child(fixture)
		_lanterns.append(head)
		_pools.append(fixture.get_node("Pool"))
		_halos.append(fixture.get_node("Halo"))
		_filaments.append(head.get_node("Filament").material_override)
	_next = _seeds.randf_range(6.0,12.0)
	_apply(0.0)

func brightness(value: float) -> void:
	_brightness = value

func rattle(amplitude: float) -> void:
	_glass_time = .72
	_glass_strength = clampf(amplitude,0,1)
	if _player.global_position.distance_to(Vector3(0,2,0)) < 14:
		_sound.at("rattle",Vector3(2.2,3.4,.11),-12.0-amplitude*2.0,"House",17,1.08)

func strike(distance := -1.0, reveal := -1) -> void:
	if indoor > .9:
		return
	if is_instance_valid(_appearance):
		_appearance.hide()
	_appearance = null
	_age = 0.0
	_next = _seeds.randf_range(interval_range.x,interval_range.y)
	var metres := distance if distance > 0 else _seeds.randf_range(distance_range.x,distance_range.y)
	_strength = clampf(1.12-metres/2980.0,.39,1.12)
	_double = _seeds.randf() < .66
	var azimuth := _seeds.randf_range(-1.45,1.45)
	_strike_dir = Vector3(sin(azimuth),.27,-cos(azimuth)).normalized()
	_light.look_at(_light.global_position-_strike_dir)
	_sky.set_shader_parameter("strike_dir", _strike_dir)
	window_cue = reveal == 2
	var show_figure := _seeds.randf() < apparition_chance if reveal < 0 else reveal > 0
	if show_figure:
		_appearance = $AtWindow if (window_cue or _seeds.randf()<.55 or _player.position.z<11) else $AtFence
		_appearance.show()
	_position_at_last_bolt = _player.global_position + _strike_dir * 15
	_echoes.append({"time":metres/SPEED_OF_SOUND, "point":_position_at_last_bolt, "metres":metres})
	struck.emit(metres,show_figure)

func _hear(bolt: Dictionary) -> void:
	var d: float = bolt.metres
	var near := 1.0 - smoothstep(180.0,1330.0,d)
	_sound.at("thunder_distant",bolt.point,lerpf(-9,1.5,near)-indoor*14.0,"Ambience",72.0,.91+.14*near,.07,16)
	if near > .05:
		_player.rig.shake(.1+near*.49)
		rattle(near)
	thunder_arrived.emit(d)

func _process(dt: float) -> void:
	if not is_instance_valid(_player):
		return
	_clock += dt
	_next -= dt
	_age += dt
	for i in range(_echoes.size()-1,-1,-1):
		var bolt := _echoes[i]
		bolt.time -= dt
		if bolt.time <= 0:
			_hear(bolt)
			_echoes.remove_at(i)
	if _next <= 0 and indoor <= .9:
		strike()
	_apply(dt)

func _apply(dt: float) -> void:
	var main := exp(-_age*19.0)
	var tail := exp(-maxf(0.0,_age-.195)*14.0) if _double and _age>.195 else 0.0
	flash = _strength * (main + tail*.63) if _age < .79 else 0.0
	if reduced_flashes:
		flash = _strength*.12*exp(-pow((_age-.41)/.35,2.0)) if _age<1.5 else 0.0
	if _appearance != null and _age > (.63 if reduced_flashes else .39 if window_cue else .274):
		_appearance.hide()
		_appearance = null
	if _appearance != null:
		var d := _player.global_position.distance_to(_appearance.global_position)
		foreground_threat = clampf(1.29 - d/22.0,.19,1.0)
	else:
		foreground_threat = move_toward(foreground_threat,0,dt*.96)
	wind = .54 + sin(_clock*.43)*.22 + sin(_clock*.83+2.0)*.15 + flash*.23
	_lace.set_shader_parameter("gust",wind)
	_light.light_energy = flash * (2.42 if window_cue else 5.6) * (1.0-indoor)
	# Updating a sky uniform invalidates its radiance map. Only refresh the
	# slow cloud cover intermittently instead of rebaking the IBL every frame.
	if _clock-_last_cloud > 1.0:
		_last_cloud = _clock
		_sky.set_shader_parameter("cloud_phase",_clock*.00185)
	if _age<1.62 or _sky.get_shader_parameter("flash_energy") != 0.0:
		_sky.set_shader_parameter("flash_energy",flash)
	_glass_time = maxf(0,_glass_time-dt)
	var tremor := _glass_time*_glass_strength * sin(_clock*117.0)*.007
	_panes.position.z = tremor
	_window.position.z = tremor
	supply = move_toward(supply,float(powered),dt*1.5)
	for i in 3:
		var t := _clock + i * 7.1435
		_lanterns[i].rotation.z = (.042+.095*wind)*(sin(t*2.46)+.32*sin(t*3.81))
		_lanterns[i].rotation.x = .044*sin(t*1.9)
		var pulse := .959+.028*sin(32*t)+.018*sin(15.2*t)
		if not reduced_flashes:
			pulse *= 1.0-smoothstep(.91,.998,.61*sin(2.13*t)+.39*sin(7.23*t))*.87
		pulse *= smoothstep(i*.21,i*.21+.38,supply)*(1.-indoor)
		_pools[i].light_energy = 22.0*pulse
		_halos[i].light_energy = 2.4*pulse
		_filaments[i].emission_energy_multiplier = 12.0*pulse
	_moon.light_energy = 1.21 * (1.-.89*indoor)
	_env.tonemap_exposure = lerpf(1.03,.9,indoor)*_brightness
	_env.ambient_light_energy = lerpf(.68,.234,indoor)
	_env.fog_density = .009*(1.0-indoor)
	_env.volumetric_fog_density = lerpf(.018,.003,indoor)
	_air.get_node("ClaraLight").light_energy = (2.0+(8. if window_cue and _age<.52 else 0.))*(1.0-indoor)
	_air.get_node("RoadMist").visible = indoor<.985
	_air.get_node("YardMist").visible = indoor<.985
	_air.get_node("PorchMist").visible = indoor<.985
