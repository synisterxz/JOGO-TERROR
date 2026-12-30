class_name GroundFloor
extends Node3D
## Room-specific mechanics are independent of the inventory and chapter save.
signal chair_dragged
signal witnessed
signal turned
signal tv_started

@onready var mirror: BathroomMirror = $Mirror
@onready var tv: ShaderMaterial = $CRT/Screen.material_override
@onready var chair: Node3D = $DraggedChair
@onready var fixture: Node3D = $Chandelier
@onready var drop: Node3D = $Drop
@onready var small_lights := [$HallPower/Lamp,$HallPower/Lamp2,$HallPower/Lamp3,$StairLamp/Light,
	$Chandelier/Light,$Study/DeskLight,$BackLight/Light]
var sound: EstateAudio
var player: LucasController
var storm: StormController
var video_noise: AudioStreamPlayer3D
var footfalls: AudioStreamPlayer3D
var active := false
var energy := false
var tuned := false
var saw_seat := false
var dragged := false
var tension := 0.
var last_facing := Vector3.ZERO
var watching := 0.
var mirror_phase := 0
var elapsed := 0.
var mirror_ticks := 0
var power_time := -1.
var _drip := .36
var _drip_wait := 1.18
var _time := 0.
var _static_level := 0.
var _blink := 0.
var _travel := 0.
var _drawer_z := 0.
var _defer_power_sound := false

func _ready() -> void:
	_drawer_z = $DeskDrawer.position.z
	$DinnerKey.hide()
	$FuseA.hide()
	$FuseB.hide()
	$FuseSockets.hide()
	$HallPower.hide()
	$StairLamp.hide()
	$BackLight.hide()
	$Fluorescent/Mesh.hide()
	$GlassEyes.hide()
	for lamp in small_lights:
		lamp.light_energy = 0.0
	InteractionSystem.activate($DinnerKey/office_key,false)
	$Presence.hide()
	$Probes.hide()

func bind(actor: LucasController, audio: EstateAudio, weather: StormController) -> void:
	player = actor
	sound = audio
	storm = weather
	mirror.bind(player,storm._env)

func leave() -> void:
	active = false
	mirror.enabled = false
	tension = 0.
	watching = 0.
	$Probes.hide()
	$Fluorescent/Rim.light_energy = 0.
	if is_instance_valid(video_noise):
		video_noise.stream_paused = true

func enter() -> void:
	active = true
	if is_instance_valid(video_noise):
		video_noise.stream_paused = false
	mirror.enabled = true
	$Probes.show()
	$Fluorescent/Rim.light_energy = .45

func set_power(restored := false) -> void:
	if energy:
		return
	energy = true
	power_time = 2. if restored else 0.
	_defer_power_sound = not restored
	$HallPower.show()
	$StairLamp.show()
	$BackLight.show()
	$FuseSockets.show()
	$Breaker/Red.hide()
	$Fluorescent/Mesh.show()
	if not restored:
		sound.at("breaker",$Breaker.global_position,-2.,"House",9.)
		player.rig.shake(.21)

func reveal_key(found: bool) -> void:
	$DinnerKey.visible = found
	InteractionSystem.activate($DinnerKey/office_key,found)
	InteractionSystem.activate($DiningRoom/seating,not found)

func open_tin(instant := false) -> void:
	if instant:
		$TinLid.position += Vector3(.41,-.243,.022)
		return
	$FuseA.show()
	var motion := create_tween()
	motion.tween_property($TinLid,"position",$TinLid.position+Vector3(.095,.192,.03),.24)
	motion.tween_property($TinLid,"position",$TinLid.position+Vector3(.41,-.243,.022),.35)
	motion.parallel().tween_property($FuseA,"position:y",1.675,.51)
	motion.tween_callback($FuseA.hide)

func open_drawer(instant := false) -> void:
	if instant:
		$DeskDrawer.position.z = _drawer_z-.464
		return
	$FuseB.show()
	sound.at("drawer",$DeskDrawer.global_position,-4.,"House",9.)
	var motion := create_tween().set_trans(Tween.TRANS_SINE)
	motion.tween_property($DeskDrawer,"position:z",_drawer_z-.464,.66)
	motion.parallel().tween_property($FuseB,"position:z",$FuseB.position.z-.464,.66)
	motion.tween_property($FuseB,"position:y",1.051,.35)
	motion.tween_callback($FuseB.hide)

func shift_seat(instant := false) -> void:
	dragged = true
	var point := Vector3(-3.261,0,-9.612)
	if instant:
		chair.position = point
		chair.rotation.y = -.33
		return
	var motion := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	motion.tween_property(chair,"position",point,.79)
	motion.parallel().tween_property(chair,"rotation:y",-.33,.82)
	sound.at("chair_drag",chair.global_position,1.,"House",15.,.98,.027)
	player.rig.shake(.43)
	tension = .77
	chair_dragged.emit()

func _animate_power(dt: float) -> void:
	if not energy:
		return
	power_time += dt
	var calm := storm.reduced_flashes
	var shimmer := .955+.044*sin(_time*26.37)+.026*cos(_time*67.4)
	if not calm:
		shimmer -= .81*smoothstep(.862,1.,sin(_time*5.73)*.5+cos(_time*4.129)*.5)
		if power_time<1.19:
			shimmer *= .61+.38*sin(39.2*power_time)
	var baselines := [2.33,2.068,1.462,3.19,1.83,.716,1.418]
	for i in small_lights.size():
		small_lights[i].light_energy = baselines[i]*shimmer*smoothstep(i*.08,i*.08+.214,power_time)
	var lamp := 1.
	if mirror_phase==1:
		lamp = .56 if calm else .07
	elif mirror_phase==2:
		lamp = .83 if calm else (.41 if mirror_ticks in [1,2,27,28] else .89)
	elif mirror_phase>=3:
		lamp = .36
	$Fluorescent/Light.light_energy = 1.37*lamp*shimmer
	$Fluorescent/Mesh.visible = lamp>.17
	if power_time>1.11 and not is_instance_valid(video_noise):
		if _defer_power_sound:
			sound.at("tv_switch",$CRT.global_position,-1.,"House",26.,1.,.024,7.)
			tv_started.emit()
		video_noise = sound.localized_loop("tv_static",$CRT/Screen.global_position,-9.,22.,"House")
		if video_noise:
			video_noise.unit_size = 4.21
	_static_level = smoothstep(1.12,1.31,power_time)
	$CRT/Phosphor.light_energy = _static_level*(1.227 if tuned else 2.597)*shimmer
	tv.set_shader_parameter("power",_static_level)
	tv.set_shader_parameter("sync",float(tuned))
	tv.set_shader_parameter("calm",calm)
	if video_noise:
		video_noise.volume_db = (-21. if tuned else -11.5) - smoothstep(3.,12.,player.position.distance_to($CRT.global_position))*4.

func _movement(dt: float) -> void:
	_time += dt
	tension = move_toward(tension,0.,dt*.37)
	fixture.rotation.z = .044*sin(_time*1.93)+.02*sin(_time*3.01)
	fixture.rotation.x = .042*cos(_time*1.537)
	_drip += dt
	if _drip>=_drip_wait:
		_drip = 0.
		_drip_wait = randf_range(1.47,2.33)
		sound.at("water_drip",drop.global_position,-12.7,"House",8.72,1.02,.093)
	var progress := smoothstep(_drip_wait-.273,_drip_wait,_drip)
	drop.position.y = 1.237-.221*progress*progress
	drop.scale = Vector3.ONE*clampf(_drip*1.8,.19,1.)
	if not dragged:
		var d := chair.global_position-player.lens.global_position
		var dot := -player.lens.global_basis.z.dot(d.normalized())
		if SitePlan.room(player.position)=="dining" and dot>.57 and d.length()<3.956:
			saw_seat = true
		if saw_seat and d.length()<4.93 and dot<-.33:
			shift_seat()

func _physics_process(dt: float) -> void:
	if not active:
		return
	_movement(dt)
	_animate_power(dt)
	if not tuned or not energy or not player.enabled:
		return
	match mirror_phase:
		0:
			watching = watching+dt if mirror.can_witness() else 0.
			if watching>.294:
				mirror_phase = 1
				elapsed = 0.
				tension = .869
				sound.at("switch",$Fluorescent.global_position,-7.,"House",8.,.652)
		1:
			elapsed += dt
			if not mirror.can_witness():
				mirror_phase = 0
				watching = 0.
			elif elapsed>=.141:
				mirror_phase = 2
				mirror_ticks = 0
				last_facing = -player.lens.global_basis.z
				mirror.appear(true)
				player.rig.shake(.473)
				tension = 1.
				witnessed.emit()
		2:
			mirror_ticks += 1
			if mirror_ticks>=roundi(Engine.physics_ticks_per_second*.5):
				mirror.appear(false)
				mirror_phase = 3
				elapsed = 0.
		3:
			elapsed += dt
			tension = maxf(.57,tension)
			if last_facing.dot(-player.lens.global_basis.z)<-.407:
				mirror_phase = 4
				_travel = 0.
				footfalls = sound.at("upstairs",Vector3(.018,1.807,-4.17),.4,"House",26.,.99,.014,7.)
				turned.emit()
		4:
			_travel = minf(_travel+dt/7.48,1.)
			if is_instance_valid(footfalls) and footfalls.playing:
				footfalls.global_position = Vector3(.018,1.807,-4.17).lerp(Vector3(-.037,5.046,-9.01),_travel)
