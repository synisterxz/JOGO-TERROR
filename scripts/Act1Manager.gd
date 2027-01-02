class_name Act1Manager
extends Node3D
## One continuous world from the broken road to the bathroom. The director
## owns flags, acoustic transitions, interactables and the four scripted beats.
signal door_slammed
signal act_finished
signal objective_changed(id: String)
const ENTRY := preload("res://scripts/EntrySight.gd")
const DOOR := Vector3(0,2.72,.01)
const WINDOW := Vector3(3.72,6.62,.765)
const MOTOR := Vector3(87,.94,10.)
const WELL := Vector3(-22,.642,43.)
const GATE := Vector3(-2.184,1.042,63.)
const CLOSED := {"basement":"locked_down","back":"locked_back"}
const FILM := ["engine","bucket","window","slam","ending"]
@onready var player: LucasController = $Player
@onready var audio: EstateAudio = $AudioManager
@onready var storm: StormController = $Storm
@onready var water: RainPools = $Puddles
@onready var weather: WeatherFX = $WeatherFX
@onready var hud: GameHUD = $HUD
@onready var estate: Node3D = $Estate
@onready var house: GroundFloor = $HouseInterior
@onready var manor: ManorWings = $Manor
@onready var gate_left: AnimatableBody3D = $Estate/GateL
@onready var gate_right: AnimatableBody3D = $Estate/GateR
@onready var shed: AnimatableBody3D = $Estate/ShedDoor
@onready var front: AnimatableBody3D = $Estate/FrontDoor
@onready var bolt: Node3D = $Estate/FrontDoor/Bolt
@onready var rocker: Node3D = $Estate/Rocker
@onready var mailbox: Node3D = $Estate/MailFlap
var case := ActState.new()
var lights := NightLights.new()
var score := Nocturne.new()
var gun := Sidearm.new()
var hunt := NightHunt.new()
var printed := preload("res://scripts/PrintedClues.gd").new()
var targets := {}
var finds := {}
var cut := ""
var age := 0.
var locked := false
var finished := false
var _clock := 0.
var _gate := 0.
var _shed := 0.
var _front := 0.
var _entry := ENTRY.new()
var _rock_time := -1.
var _rock_next := 0.
var _shock := 0.
var _save_time := 0.
var _progress := ""
var _before := Vector2.ZERO
var _shot: Camera3D
var _fired := false
var _thunder := false
var _intro := false
var _awaiting_look := false
var _lamp_material: BaseMaterial3D
var _headlights: BaseMaterial3D
var _birds: Array[StormCrow] = []
var _motor: AudioStreamPlayer3D
var _radio: AudioStreamPlayer3D
var _generator_subtitle := false
var _last_position := Vector3.ZERO
var _already_placed := false
var _motor_wait := 0.
var _verify := "--verify-act1" in OS.get_cmdline_user_args()

func _ready() -> void:
	GameOptions.read()
	if _verify:
		ActState.practice = true
	audio.bind_listener(player.lens)
	storm.configure(estate,$Atmosphere,player,audio)
	storm.thunder_arrived.connect(_on_thunder)
	lights.name = "NightLights"
	add_child(lights)
	lights.install(self,storm,player)
	score.name = "Nocturne"
	add_child(score)
	weather.player = player
	weather.storm = storm
	water.setup(player.lens)
	house.bind(player,audio,storm)
	_entry.survey([house,manor])
	printed.mount($Roadside,house)
	house.chair_dragged.connect(_chair_moved)
	house.tv_started.connect(_tv_woke)
	house.witnessed.connect(_mirror)
	house.turned.connect(_complete_turn)
	for node in $Perches.get_children():
		if node is StormCrow:
			_bind_crow(node)
	for model: MeshInstance3D in $Roadside.find_children("Find_*","MeshInstance3D",true,false):
		finds[model.get_meta("find")] = model
	for area: Area3D in find_children("*","Area3D",true,false):
		var id := str(area.get_meta("action",area.name))
		targets[id] = area
	shot_init()
	hud.setup(player,audio,case)
	gun.install(player,case,audio,self)
	gun.message.connect(_weapon_note)
	gun.changed.connect(_equipment_changed)
	add_child(hunt)
	hunt.bind(player,case,score,gun,lights,audio,hud.overlay,house)
	manor.bind(self)
	hunt.checkpoint.connect(checkpoint)
	hunt.forced.connect(_force_open)
	hud.overlay.hunt = hunt
	hud.preferences_changed.connect(_preferences)
	hud.solved.connect(_solve)
	hud.checkpoint.connect(checkpoint)
	hud.resumed.connect(_on_resume)
	player.used.connect(_use)
	player.stepped.connect(_footfall)
	player.equipment_sound.connect(_equipment)
	player.notice.connect(_notice)
	_preferences()
	_lamp_material = _emission($Roadside/OverheadLights/Mesh,68)
	_headlights = _emission($Roadside/Car/Mesh,68)
	_radio = audio.localized_loop("radio_loop",Vector3(5.79,1.,135.44),-11.,15.)
	if ActState.load_on_start and case.recover():
		_restore()
	else:
		player.cinematic_pose(.01,-.513,-.088)
		player.lamp.follow(player.lens,player.rig,.1,true)
		_enable("office_key",false)
		$Roadside/PowerLED.hide()
		$Estate/Master.hide()
		_progress = case.goal()
	ActState.load_on_start = false
	manor.restore()
	_last_position = player.position
	_light_power()
	_refresh()
	if _verify:
		_native_check.call_deferred()

func _emission(node: MeshInstance3D, id: int) -> BaseMaterial3D:
	for i in node.mesh.get_surface_count():
		if node.mesh.surface_get_name(i)=="Surface_%02d"%id:
			var finish: BaseMaterial3D = node.mesh.surface_get_material(i).duplicate()
			node.set_surface_override_material(i,finish)
			return finish
	return null

func shot_init() -> void:
	_shot = Camera3D.new()
	_shot.name = "StormInsert"
	_shot.cull_mask = player.lens.cull_mask
	_shot.near = .058
	_shot.far = 121.
	add_child(_shot)

func _enable(id: String, state: bool) -> void:
	if id in targets:
		InteractionSystem.activate(targets[id],state)

func _bind_crow(bird: StormCrow) -> void:
	bird.player = player
	bird.audio = audio
	bird.alarm.connect(_flock)
	_birds.append(bird)

func _preferences() -> void:
	var cfg := GameOptions.values
	player.sensitivity = .002*cfg.sensitivity/100.0
	player.rig.motion_scale = 1.0 if cfg.motion else 0.0
	player.lamp.reduced_flashes = not cfg.flashes
	storm.brightness(cfg.exposure*.01)
	storm.reduced_flashes = not cfg.flashes
	water.planar = cfg.reflections
	# In screen pixels. A threshold of zero requests the original indices
	# at every distance. Reflections must use the same preference.
	var error := 1.0 if cfg.lod else 0.0
	get_viewport().mesh_lod_threshold = error
	house.mirror.projection.mesh_lod_threshold = error
	water.set_detail(error)

func _notice(key: String) -> void:
	hud.say(key,2.2)

func _equipment(cue: String) -> void:
	hunt.small_noise()
	audio.at(cue,player.lamp.global_position,-11.0,"SFX",6.,1.,.037,.52)

func _flock(number: int) -> void:
	for bird in _birds:
		if is_instance_valid(bird) and bird.flock==number:
			bird.flee(randf_range(.018,.298))

func _on_thunder(metres: float) -> void:
	_shock = maxf(_shock,.7*(1.-smoothstep(205,1080,metres)))

func _chair_moved() -> void:
	hunt.acoustics.ready = false
	case.mark("chair")
	hud.say("chair")
	checkpoint()

func _tv_woke() -> void:
	hud.say("static",4.2)

func _mirror() -> void:
	case.mark("mirror")
	hud.overlay.goal_time = 0.
	_shock = 1.

func _complete_turn() -> void:
	if not case.has("end"):
		case.mark("turned")
		hud.say("run",4.)
		_begin("ending",true)

func _on_resume() -> void:
	hunt.resume()
	if finished:
		hud.overlay.fade_to_black = 0.
		player.enabled = true
	_refresh()

func checkpoint() -> void:
	if not is_inside_tree() or cut!="" or case.transient or ActState.practice:
		return
	if house.mirror_phase in [1,2,3,4] and not finished:
		return
	if not player.is_on_floor() and not locked:
		return
	case.capture(player)
	_save_time = 0.
	if not case.commit():
		hud.say("save_failed",4.)

func _notification(what: int) -> void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		checkpoint()

func _restore() -> void:
	_intro = true
	hud.overlay.age = 9.1
	case.restore_pose(player)
	if case.has("gate"):
		_gate = 1.
		$Estate/Latch.hide()
		_enable("gate",false)
		gate_left.rotation.y = 1.468
		gate_right.rotation.y = -1.435
	if case.has("mail"):
		mailbox.rotation.x = 1.32
	if case.has("shed"):
		_shed = 1.
		shed.rotation.y = 1.693
		_enable("shed",false)
	if case.has("battery"):
		$Estate/Battery.hide()
		_enable("battery",false)
	if case.has("generator"):
		storm.powered = true
		storm.supply = 1.
		_motor = audio.localized_loop("generator_loop",MOTOR,-10.,35.)
	$Estate/Master.hide()
	$Roadside/PowerLED.visible = case.has("generator")
	if case.has("well"):
		_raise_bucket(1.)
		_awaiting_look = not case.has("vista")
	if case.has("inside"):
		if case.has("chair"):
			house.shift_seat(true)
		house.reveal_key(case.has("seating") and not case.has("office_key"))
		if case.has("tin"):
			house.open_tin(true)
		if case.has("drawer"):
			house.open_drawer(true)
		if case.has("breaker"):
			house.set_power(true)
		house.tuned = case.has("tv")
		if case.has("end"):
			finished = true
			house.mirror_phase = 5
		else:
			case.flags.erase("turned")
			case.flags.erase("mirror")
	if case.has("front"):
		var opened := not case.has("inside") or case.has("unlatched")
		_front = 1. if opened else 0.
		front.rotation.y = _front*1.588
		bolt.position.x = 0. if opened else .179
		_enable("front",not opened)
	if case.indoors():
		_inside()
		storm.indoor = 1.
	hud.say("restore")
	hud.overlay.objective()

func _refresh() -> void:
	printed.sync(case)
	lights.sync(case)
	for part in [$Estate/Winch,$Estate/WellRope,$Estate/Bucket]:
		part.visible = case.has("rig")
	if not case.has("well"):
		_raise_bucket(0.)
	for id in finds:
		finds[id].visible = not case.has(id)
	var next := case.goal()
	if _progress!=next:
		_progress = next
		objective_changed.emit(next)
		if not finished and cut=="" and next!="turned":
			hud.overlay.objective(6.7)

func _begin(name_of: String, allow_movement := false) -> void:
	assert(name_of in FILM)
	cut = name_of
	age = 0.
	_fired = false
	_thunder = false
	case.transient = true
	_before = Vector2(player.rotation.y,player.rig.pitch)
	player.clear_input()
	player.enabled = allow_movement
	hud.overlay.goal_time = 0.

func _finish_shot() -> void:
	player.lens.make_current()
	hud.overlay.fade_to_black = 0.
	hud.overlay.caption = ""
	player.enabled = true
	player.clear_input()
	cut = ""
	case.transient = false
	_refresh()
	if not finished:
		hud.overlay.objective(6.)
	checkpoint()

func _required(id: String) -> bool:
	var missing := case.missing(id)
	if missing.is_empty():
		return true
	if id=="drawer":
		hud.say("locked_drawer",4.)
		audio.at("rattle",targets.drawer.global_position,-8.,"House",10.)
	elif id=="front":
		hud.say("front_missing",4.)
		audio.at("rattle",DOOR,-5.,"House",10.)
	elif id=="mirror":
		hud.say("glass",2.)
	elif id=="tv" and not case.has("breaker"):
		hud.say("screen",3.)
	else:
		hud.overlay.notify(case.guidance(missing),5.)
	return false

func _weapon_note(en:String,pt:String) -> void:
	hud.overlay.notify(GameOptions.text(en,pt),4.2)

func _equipment_changed() -> void:
	lights.sync(case)
	checkpoint()

func _use(id: String) -> void:
	if cut!="" or not player.enabled or get_tree().paused:
		return
	if id=="line":
		hunt.line.answer()
		return
	if id=="pistol":
		gun.acquire()
		return
	if id in lights.caches:
		gun.refill(id)
		return
	if manor.operate(id):
		return
	if id in CLOSED:
		audio.at("rattle",targets[id].global_position,-6.,"House",8.4)
		hud.say(CLOSED[id])
		return
	if id=="front" and locked:
		_unbolt()
		return
	if id=="battery":
		if not case.has(id):
			player.lamp.spares += 2
			player.lamp.indicator = 2.
			case.mark(id)
			$Estate/Battery.hide()
			_enable("battery",false)
			_equipment("reload")
			hud.say("found")
			checkpoint()
		return
	if id=="mirror":
		if not _required(id):
			return
		if not house.mirror.can_witness():
			hud.overlay.notify(GameOptions.text("Face the centre of the mirror.","Fique de frente para o centro do espelho."))
		return
	# The well and three field stations each share one physical interaction
	# point with their follow-on task or their optional notebook recording.
	if id in ActState.FIELD_WORK and not case.has(id):
		hud.open("puzzle",ActState.FIELD_WORK[id])
		return
	if id=="well" and not case.has("rig"):
		if _required("rig"):
			hud.open("puzzle","rig")
		return
	if case.has(id) and id in CaseFile.RECORDS:
		hud.open("record",id)
		return
	if not _required(id):
		return
	if id in BenchPuzzle.STOPS:
		if id=="well" and -player.lens.global_basis.z.y>-.21:
			hud.say("down")
			return
		if id=="mail":
			audio.at("rattle",mailbox.position,-5.)
			create_tween().tween_property(mailbox,"rotation:x",1.32,.34)
		hud.open("puzzle",id)
		return
	match id:
		"shed":
			case.mark("shed")
			_enable("shed",false)
			audio.at("door_creak",shed.position,-4.,"House",15.,.892)
			hud.say("dark",4.1)
		"front":
			case.mark("front")
			_enable("front",false)
			audio.at("door_creak",DOOR,-1.83,"House",18.,.69,.019)
		"office_key":
			case.mark(id)
			house.reveal_key(false)
			audio.at("bolt",player.position,-9.,"SFX",8.,1.479)
			hud.say("key")
		_:
			if id in CaseFile.RECORDS:
				case.mark(id)
				_refresh()
				hud.open("record",id)
	_refresh()
	checkpoint()

func _force_open(id:String) -> void:
	if id=="mail":
		create_tween().tween_property(mailbox,"rotation:x",1.32,.34)
	_solve(id,true)

func _solve(id: String,noisy:=false) -> void:
	if id in CaseFile.ARCHIVE:
		case.restored[id] = true
		hud.open("journal",id)
		hud.desk.memory = true
		hud.desk._listen()
		checkpoint()
		return
	var at: Variant = ActState.FIELD_WORK.find_key(id)
	if at!=null:
		case.mark(id)
		id = str(at)
	case.mark(id)
	_equipment("switch")
	match id:
		"rig":
			audio.at("bolt",WELL,-2.,"House",12.,.83)
			hud.say("fitted",4.)
		"gate":
			_enable("gate",false)
			$Estate/Latch.hide()
			audio.at("gate",GATE,-.7,"SFX",31.,.816,.027,4.3)
			hud.say("gate")
		"generator":
			_begin("engine")
			audio.at("generator_start",MOTOR,-2.,"SFX",30.,1.,.019,4.1)
			$Roadside/PowerLED.show()
			_shock = .67
		"well":
			_begin("bucket")
			audio.at("gate",WELL,-5.,"House",17.,1.36,.031)
			$Estate/Master.show()
			$Estate/Master.position.y = .208
		"radio":
			hud.open("record","radio")
			hud.desk._play("cassette")
		"seating":
			if not house.dragged:
				house.shift_seat()
			house.reveal_key(true)
			hud.open("record",id)
		"tin":
			house.open_tin()
			hud.say("tin")
		"drawer":
			house.open_drawer()
			hud.say("drawer")
		"recorder":
			hud.open("record",id)
			hud.desk._play("clara_record")
		"breaker":
			house.set_power()
		"tv":
			house.tuned = true
			hud.say("feedback",3.4)
			hud.open("record",id)
		_:
			if not noisy and id in CaseFile.RECORDS:
				hud.open("record",id)
	_refresh()
	checkpoint()

func _under_roof(p: Vector3) -> bool:
	return p.z<3.316 and p.z>-.14 and absf(p.x)<7.14

func ground(p: Vector3) -> String:
	if locked:
		return "tile" if SitePlan.room(p) in ["kitchen","bath","laundry","winter"] else "wood"
	if water.contains(p):
		return "puddle"
	if SitePlan.in_shed(p) or SitePlan.in_booth(p):
		return "concrete"
	if _under_roof(p) or (absf(p.x)<1.70 and p.z<4.53 and p.z>-.38):
		return "wood"
	return "mud"

func _footfall(point: Vector3, running: bool, crouched: bool) -> void:
	var surface := ground(point)
	if surface=="puddle":
		water.ripple(point,1. if running else .41 if crouched else .78)
	audio.step(surface,point,running,crouched)

func _light_power() -> void:
	var t := _clock
	var flash := .94+.04*cos(t*12.91)
	if not storm.reduced_flashes:
		flash *= 1.-smoothstep(.794,.955,sin(t*2.14)*.61+sin(t*8.136)*.39)*.984
	$Roadside/Car/Left.light_energy = 21.*flash
	$Roadside/Car/Right.light_energy = 18.4*flash
	if _headlights:
		_headlights.emission_energy_multiplier = flash*5.23
	if _lamp_material:
		_lamp_material.emission_energy_multiplier = 7.8+storm.supply*3.5
	for cone in $Roadside/OverheadLights.get_children():
		if cone is SpotLight3D:
			cone.light_energy = (22.+storm.supply*11.+sin(t*4.61))
			cone.spot_angle = 54.
			cone.rotation.x = -PI*.5+.067*storm.wind*sin(t*2.636)
	$Roadside/Motor/Pilot.light_energy = .158+.067*sin(t*3.38) if not storm.powered else .031

func _animate(dt: float) -> void:
	if case.has("gate") and _gate<1.:
		_gate = minf(1.,_gate+dt/2.528)
		var bounce := .026*sin(39.*_gate)*(1.-_gate)
		gate_left.rotation.y = lerpf(.11,1.468,smoothstep(0.,.92,_gate))+bounce
		gate_right.rotation.y = lerpf(-.11,-1.435,smoothstep(.089,1.,_gate))-bounce
	if case.has("shed") and _shed<1.:
		_shed = minf(1.,_shed+dt/.944)
		shed.rotation.y = 1.693*smoothstep(0.,1.,_shed)
	if case.has("front") and (not case.has("inside") or case.has("unlatched")) and _front<1.:
		_front = minf(1.,_front+dt/.982)
		front.rotation.y = 1.588*smoothstep(0.,1.,_front)
		if _front>=1.:
			front.collision_layer = 1
	if _rock_time>=0. and _rock_time<17.:
		_rock_time += dt
		var fade := exp(-_rock_time*.157)*(1.-smoothstep(13.,17.,_rock_time))
		rocker.rotation.x = .171*sin(_rock_time*3.78)*fade
		if _rock_time>=_rock_next:
			_rock_next += .836
			audio.at("chair_creak",rocker.global_position,-6.-1.61*_rock_time,"House",13.,.93,.093)
	if not locked:
		_light_power()
	if _radio:
		_radio.volume_db = -27. if case.has("radio") else -11.

func _show_grounds(on: bool) -> void:
	# Expose the yard before the door starts to move. Never show a blank
	# backdrop through an open door, even on a reload in the entrance hall.
	for obj:Node3D in [lights,$Estate/Facade,$Manor/Siding,$Landscape,$Roadside,$Perches,$Atmosphere/PorchProbe,
			$Atmosphere/YardProbe,$Puddles]:
		obj.visible = on

func _inside() -> void:
	locked = true
	case.set_indoors(true)
	case.update_floor(player.position)
	hud.locked()
	house.enter()
	audio.set_space(EstateAudio.Space.HOUSE)
	audio.set_shelter(0.)
	var open := case.has("unlatched")
	_show_grounds(open or cut=="slam")
	_enable("front",not open)
	$Estate/Targets/front.position.z = -.134
	for emitter in [_radio,_motor]:
		if is_instance_valid(emitter):
			emitter.stream_paused = true

func _unbolt() -> void:
	if case.has("unlatched"):
		return
	case.mark("unlatched")
	_show_grounds(true)
	bolt.position.x = 0.
	front.collision_layer = 0
	_enable("front",false)
	audio.at("bolt",DOOR,-4.,"House",7.,1.12)
	audio.at("door_creak",DOOR,-5.,"House",14.,1.14)
	_front = 0.
	hud.say("bolt")
	checkpoint()

func _outside() -> void:
	# Record an escape through the open door in the same save as the crossing.
	if hunt and hunt.line.sequence and hunt.rewind<=0.:
		case.mark("line_survived")
	locked = false
	case.set_indoors(false)
	house.leave()
	hud.overlay.locked = false
	_show_grounds(true)
	audio.set_space(EstateAudio.Space.OUTSIDE)
	audio.set_shelter(1.)
	for emitter in [_radio,_motor]:
		if is_instance_valid(emitter):
			emitter.stream_paused = false
	_refresh()
	hud.overlay.objective(7.)
	checkpoint()

# Evaluate after the body and the head have moved. Shadow casters can
# stay relevant when the player faces away from the open doorway.
func _process(_dt:float) -> void:
	if not locked or not case.has("unlatched") or cut!="":
		return
	var lens := get_viewport().get_camera_3d()
	var show_yard := not is_instance_valid(lens) or _entry.exposed(lens.get_camera_transform().origin)
	if $Estate/Facade.visible!=show_yard:
		_show_grounds(show_yard)

func _watch(p: Vector3) -> void:
	if cut!="":
		return
	if locked:
		if case.has("unlatched") and _front>.71 and p.z>.21 and p.z<2. and absf(p.x)<1.06:
			_outside()
		return
	if _awaiting_look and case.has("well") and not case.has("vista"):
		var aim := -player.lens.global_basis.z.dot(player.lens.global_position.direction_to(WINDOW))
		if (aim>.909 and p.distance_to(WELL)<53. and p.z>4.) or (_under_roof(p) and absf(p.x)<1.47):
			_begin("window")
			return
	if _rock_time<0. and p.z<6.26 and p.z>.31 and absf(p.x-3.13)<5.736:
		_rock_time = 0.
		_shock = .358
	if case.has("front") and _front>.83 and p.z<-.599 and p.z> -1.82 and absf(p.x)<.767:
		if not case.has("inside"):
			_begin("slam")
			front.collision_layer = 0
			_shock = .56
			_inside()
		else:
			_inside()
			_refresh()
			hud.overlay.objective(7.)
			checkpoint()
		return
	if not case.has("lodge_seen") and p.distance_to(SitePlan.point("book"))<8.:
		case.mark("lodge_seen")
		hud.say("booth")
	if not case.has("lamp_seen") and p.z<26. and p.z>10. and absf(p.x)<7. and _clock>8.:
		case.mark("lamp_seen")
		hud.say("window")
	if not case.has("porch_seen") and case.has("well") and _under_roof(p):
		case.mark("porch_seen")
		if CaseFile.ARCHIVE.any(func(id: String) -> bool: return id not in case.notes):
			hud.say("outside",3.)

func _slam() -> void:
	_front = 0.
	front.rotation.y = 0.
	_show_grounds(false)
	front.collision_layer = 1
	audio.at("door_slam",DOOR,-1.25,"House",19.,.95,.028)
	storm.rattle(.88)
	player.rig.shake(.88)
	hud.say("rain",4.56)
	_shock = 1.
	door_slammed.emit()

func _engine_shot() -> void:
	if not _fired and age>=.967:
		_fired = true
		_flock(3)
		_flock(4)
		storm.powered = true
		# The generator also drives birds nesting out of sight under the eaves.
		for i in 4:
			var bird := preload("res://scenes/Crow.tscn").instantiate() as StormCrow
			bird.flock = 7
			bird.position = Vector3(82.271+i*.433,3.42,8.42)
			bird.flight_heading = Vector3(-.973+i*.55,0.,-.687)
			$Perches.add_child(bird)
			_bind_crow(bird)
			bird.flee(.058*i)
	if age>2.92 and not is_instance_valid(_motor):
		_motor = audio.localized_loop("generator_loop",MOTOR,-10.,35.)
	if age>=2.02 and age<5.12:
		if not _shot.current:
			_shot.global_position = Vector3(-3.82,1.94,26.73)
			_shot.look_at(Vector3(.19,4.031,.12))
			_shot.make_current()
		_shot.fov = lerpf(57.,42.,smoothstep(2.,5.11,age))
		if age>2.764 and not _thunder:
			_thunder = true
			storm.strike(310.,0)
	else:
		player.lens.make_current()
	hud.overlay.fade_to_black = maxf(1.-smoothstep(.012,.253,absf(age-2.03)),1.-smoothstep(.012,.248,absf(age-5.12)))
	if age>5.45:
		_finish_shot()
		hud.say("engine",4.35)

func _window_shot() -> void:
	if not _shot.current:
		# Hold on the sightline through the two oaks instead of turning the
		# player's body. A field-of-view cut is gentler with reduced motion.
		_shot.global_position = Vector3(-21.727,1.736,44.537)
		_shot.look_at(WINDOW)
		_shot.make_current()
	_shot.fov = lerpf(52. if GameOptions.values.motion else 12.,9.38,smoothstep(.03,1.46,age))
	if age>1.475 and not _fired:
		_fired = true
		storm.strike(218.,2)
		player.rig.shake(.177)
		_shock = .863
	hud.overlay.fade_to_black = smoothstep(2.477,2.833,age)
	if age>=2.839:
		_awaiting_look = false
		case.mark("vista")
		_finish_shot()
		hud.say("seen")

func _raise_bucket(amount: float) -> void:
	var height := .12+amount*.604
	$Estate/Bucket.position.y = height
	$Estate/WellRope.scale.y = 1.764-height-.53
	$Estate/Winch.rotation.x = -amount*.604/.116

func _shot_tick(dt: float) -> void:
	age += dt
	var t := age
	if not player.enabled:
		player.cinematic_pose(dt,_before.x,_before.y)
	match cut:
		"engine":
			_engine_shot()
		"window":
			_window_shot()
		"bucket":
			var amt := smoothstep(0.,1.31,t)
			_raise_bucket(amt)
			$Estate/Master.position.y = .208+amt*.719
			if t>1.28 and not _fired:
				_fired = true
				audio.at("bolt",WELL,-4.,"House",12.,1.286)
				audio.at("well_voice",WELL-Vector3.UP*2.48,.3,"House",18.,1.,.012,5.18)
				hud.say("well",3.27)
				_shock = .96
				weather.memory_mode(true)
			if t>2.26:
				$Estate/Master.hide()
			if t>4.146:
				_awaiting_look = true
				weather.memory_mode(false)
				_finish_shot()
		"slam":
			front.rotation.y = 1.588*(1.-smoothstep(.126,.37,t))
			if t>=.37 and not _fired:
				_fired = true
				_slam()
			if t>=.71 and not _thunder:
				_thunder = true
				audio.at("bolt",DOOR,-3.7,"House",12.,1.,.04)
			bolt.position.x = .179*smoothstep(.711,.871,t)
			if t>1.328:
				_finish_shot()
		"ending":
			if t>6.968 and not _fired:
				_fired = true
				audio.at("switch",Vector3(0.,5.12,-8.4),-1.,"House",19.,.766,.015,8.41)
			hud.overlay.fade_to_black = smoothstep(6.56,8.686,t)
			if t>9.072:
				finished = true
				case.mark("end")
				house.mirror_phase = 5
				_finish_shot()
				hud.open("ending")
				act_finished.emit()

func _physics_process(dt: float) -> void:
	_clock += dt
	_save_time += dt
	if not finished:
		case.elapsed += dt
	var p := player.global_position
	var advance := p.distance_to(_last_position)
	if advance<1. and player.enabled:
		case.distance += advance
	_last_position = p
	if not _intro and _clock>1.12:
		_intro = true
		hud.say("return",4.38)
		hud.overlay.objective(8.8)
	if not locked:
		audio.set_space(EstateAudio.Space.CABIN if SitePlan.in_shed(p) or SitePlan.in_booth(p) else EstateAudio.Space.OUTSIDE)
		audio.set_shelter(1. if _under_roof(p) else 0.)
	storm.indoor = move_toward(storm.indoor,float(locked),dt*1.846)
	manor.advance(dt)
	_shock = maxf(0.,_shock-dt*.59)
	hunt.tick(dt,cut!="" or house.mirror_phase in [1,2,3,4],locked)
	player.threat = maxf(hunt.threat,maxf(_shock,maxf(storm.foreground_threat,house.tension)))
	audio.set_tension(player.threat,player.exertion)
	score.mix_scene(dt,player.threat,locked,audio.tape.playing or hunt.line.speaking or cut=="ending",finished)
	_animate(dt)
	if hunt.rewind<=0.:
		_watch(p)
	if cut!="":
		_shot_tick(dt)
	if house.mirror_phase==3 and house.elapsed>2.4 and hud.overlay.key!="turn":
		hud.say("turn",4.)
	if _save_time>=24. and cut=="":
		_save_time = 0.
		checkpoint()

func _capture_desk(tag:String) -> bool:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image().save_png("user://ato-i-"+tag+".png")==OK

func _test_pose(point:Vector3,look:Vector3,lit:bool) -> void:
	player.clear_input()
	player.position = point
	_last_position = point
	_progress = case.goal()
	var d := (point+Vector3.UP*1.646).direction_to(look)
	player.cinematic_pose(.017,atan2(-d.x,-d.z),asin(d.y))
	player.lamp.enabled = lit
	player.lamp.follow(player.lens,player.rig,.1,true)
	hunt.warn_time = 0.
	hud.overlay.key = ""
	hud.overlay.age = 61.
	hud.overlay.custom_time = 0.
	hud.overlay.goal_time = 0.
	hud.overlay.found_time = 0.
	for i in 4:
		await get_tree().physics_frame

# --verify-act1 is restricted to a throwaway playthrough. The pictures use
# procedural poses and normal rendering, interaction rays and hit detection.
func _check_line(photos:bool) -> bool:
	var wire := hunt.line
	var coin := hunt.token
	var start := Vector3(-.699,1.591,-3.122)
	await _test_pose(start,wire.point(),true)
	var focus := player.inspect()
	var ok := focus=="line" and not case.has("token")
	if not ok:
		print("LINE | missing receiver ",focus)
		return false
	wire._ring()
	for i in 3:
		await get_tree().physics_frame
	if photos:
		ok = await _capture_desk("telefone") and ok
	_use(focus)
	ok = ok and wire.speaking and case.has("token") and not wire.change.visible
	# This smoke test only samples the call. tests/Line.gd plays both
	# conversations on the physics clock and verifies the full gestures.
	wire.age = -.001
	await get_tree().physics_frame
	await get_tree().physics_frame
	ok = ok and wire.voice.stream==audio.streams.line_call
	wire.age = 8.681
	await get_tree().physics_frame
	wire._wait = .52
	for i in 3:
		await get_tree().physics_frame
	var foe := wire.current
	if not is_instance_valid(foe):
		print("LINE | missing listener")
		return false
	var reveal := Vector3(.572,1.57,-2.86)
	await _test_pose(reveal,foe.pose.aim_at()-Vector3.UP*.39,true)
	ok = ok and foe.listener and not foe.animal and not foe.seen
	if photos:
		ok = await _capture_desk("escuta") and ok
	await _test_pose(Vector3(-1.44,1.58,-3.46),Vector3(-1.479,3.11,-10.69),true)
	Input.action_press("toss")
	coin.held = .71
	coin._lift = 1.
	for i in 3:
		await get_tree().physics_frame
	ok = ok and coin.aim and coin.glove.visible and coin.prediction.is_finite()
	if photos:
		ok = await _capture_desk("arremesso") and ok
	Input.action_release("toss")
	await get_tree().physics_frame
	await get_tree().physics_frame
	coin._advance(.9)
	ok = ok and foe.diverted>0. and coin.landed_at.is_finite()
	print("LINE | receiver=",focus," | listener=",foe.listener," | token=",case.has("token"),
		" | decoy=",foe.diverted>0.," | result=",ok)
	hunt.clear_wave()
	coin.recall()
	wire.disconnect_line()
	return ok

func _check_night(photos:bool) -> bool:
	var ok := lights.pools.size()==43 and lights.caches.size()==6
	ok = ok and score.room.playing and score.pursuit.playing and score.room.stream.loop and score.pursuit.stream.loop
	for i in 3:
		ok = ok and storm._pools[i].light_energy>=11. and storm._filaments[i].emission_energy_multiplier>4.
	_intro = true
	storm.indoor = 1.
	hunt.transition(true)
	ok = await _check_line(photos) and ok
	await _test_pose(Vector3(.4,1.575,-2.81),targets.pistol.global_position,false)
	var held := player.inspect()
	if photos:
		ok = await _capture_desk("estojo") and ok
	if held=="pistol":
		_use(held)
	ok = ok and gun.drawn() and gun.issued==1
	hud.open("bag")
	hud.desk._act("item_pistol")
	ok = ok and hud.desk.page=="journal" and hud.desk.selected=="pistol"
	if photos:
		ok = await _capture_desk("recado") and ok
	hud.resume()
	gun.lift = 1.
	var shot:MeshInstance3D = hunt.silver.sheets.album
	await _test_pose(Vector3(-4.924,1.575,-2.767),shot.global_position,true)
	var focus := player.inspect()
	ok = ok and focus=="album" and hunt.silver.focused(player,focus)
	hunt.silver.light("album",1.)
	if photos:
		ok = await _capture_desk("negativo") and ok
	_outside()
	hunt.transition(false)
	storm.indoor = 0.
	var road := Vector3(-2.72,.023,42.07)
	await _test_pose(road,Vector3(-2.72,1.497,37.17),true)
	var watchman := hunt.bring(Vector3(-2.72,.023,37.174),false)
	hunt.grace = 4.
	for i in 5:
		await get_tree().physics_frame
	if photos:
		ok = await _capture_desk("vigia") and ok
	await _test_pose(road,watchman.pose.aim_at(),true)
	var fired := gun.fire()
	var mask:bool = fired and gun.lethal and watchman.life<=0 and case.sidearm.rounds==6
	ok = ok and mask
	hunt.clear_wave()
	gun.kick = 0.
	gun.cooldown = 0.
	gun.hit_time = 0.
	gun._flare_left = 0.
	var animal := hunt.bring(Vector3(-2.55,.016,38.94),true)
	await _test_pose(road,Vector3(-2.59,.998,38.94),true)
	ok = ok and animal.animal and animal.life==2 and animal.pose.aim_at().is_finite()
	if photos:
		ok = await _capture_desk("farejador") and ok
	print("NIGHT | lights=",lights.pools.size()," | caches=",lights.caches.size()," | case=",held," | negative=",focus," | mask=",mask," | rounds=",case.sidearm.rounds," | hound=",animal.animal)
	return ok

func _check_manor(photos:bool) -> bool:
	hunt.transition(true)
	for id in ["front","marks","clock","inside","helena","stair_echo","case_seen","upstairs","mobile","aria"]:
		case.mark(id)
	_inside()
	storm.indoor = 1.
	manor.restore()
	var hands := not gun.hand.flexors.is_empty() and not hunt.token.hand.flexors.is_empty() and not gun.torch.hand.flexors.is_empty()
	case.sidearm.drawn = false
	gun.lift = 0.
	gun.torch.lift = 1.
	await _test_pose(Vector3(0.,4.937,-12.16),targets.archive.global_position,true)
	var shelf := player.inspect()
	var ok := hands and shelf=="archive" and gun.torch.tool.is_visible_in_tree()
	if photos:
		ok = await _capture_desk("galeria") and ok
	manor.operate("archive")
	if get_tree().paused:
		hud.resume()
	manor.sliding.clear()
	manor._set_slide("archive",1.)
	ok = ok and case.has("archive")
	await _test_pose(Vector3(0.,4.937,-9.16),Vector3(0.,6.46,-15.561),true)
	if photos:
		ok = await _capture_desk("estante") and ok
	for id in ["braid","bobbin","emulsion"]:
		manor.operate(id)
		if get_tree().paused:
			hud.resume()
	manor.sliding.clear()
	manor._set_slide("emulsion",1.)
	await _test_pose(Vector3(-7.398,4.951,-15.56),Vector3(-11.19,6.2,-15.48),true)
	if photos:
		ok = await _capture_desk("revelacao") and ok
	var secrets := case.has("archive") and case.has("emulsion")
	ok = ok and secrets
	await _test_pose(Vector3(-7.53,1.59,-10.122),Vector3(-10.7,3.,-7.841),true)
	if photos:
		ok = await _capture_desk("inverno") and ok
	var start := Vector3(.021,4.937,-11.48)
	await _test_pose(start,Vector3(0.,6.53,-7.704),true)
	hunt.normal_spawns = true
	hunt.grace = 6.
	var ward := hunt._awaken(Vector3(0.,4.918,-8.726))
	if not is_instance_valid(ward):
		printerr("MANOR | no connected node")
		return false
	ward._look_towards(start-ward.position,1.)
	ward.pose.tick(.017,0.,0.,0.,0.,0.,0.)
	case.sidearm.drawn = true
	gun.torch.lift = 0.
	gun.lift = 1.
	await _test_pose(start,ward.pose.aim_at(),true)
	if photos:
		ok = await _capture_desk("ferrolho") and ok
	var before:int = case.sidearm.banished
	var fired := gun.fire()
	var stunned:bool = fired and not gun.lethal and ward.remaining>4.9 and ward.life==1 and before==case.sidearm.banished
	hunt.normal_spawns = false
	print("MANOR | hands=",hands," | shelf=",shelf," | secrets=",secrets," | stunned=",stunned," | life=",ward.life," | result=",ok and stunned)
	return ok and stunned

func _native_check() -> void:
	hunt.normal_spawns = false
	await get_tree().physics_frame
	await get_tree().physics_frame
	var ok := targets.size()>=83 and audio.missing.is_empty() and audio.streams.size()>=84
	ok = ok and is_instance_valid(house.mirror.lens) and is_instance_valid(house.tv.shader)
	ok = ok and is_instance_valid(_lamp_material) and is_instance_valid(_headlights)
	ok = ok and hud.plate.texture!=null and GameOptions.values.has("pt")
	var trees := 0
	for group in $Landscape.get_children():
		for obj in group.get_children():
			if obj is MultiMeshInstance3D and obj.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				trees += obj.multimesh.instance_count
	ok = ok and trees>2000 and trees==$Landscape.get_meta("trees",0) and $Landscape.has_node("Serra/WellApron")
	ok = ok and $Landscape.get_meta("avenue",0)==28 and finds.size()==17 and not $Estate/Winch.visible
	ok = ok and case.goal()=="book" and not case.has("radio")
	var parts := ["trunk","radio","book","gate","fuel","survey","generator","well","front","marks","helena",
		"recipe","tin","drawer","breaker","tv","mirror","upstairs","basement","back"]
	for key in parts:
		ok = ok and key in targets
	for key in BenchPuzzle.STOPS:
		var model := BenchPuzzle.new(key)
		ok = ok and not model.valid() and not model.guide().is_empty()
	var photos := DisplayServer.get_name()!="headless" and "--pictures" in OS.get_cmdline_user_args()
	if photos:
		hud.overlay.age = 3.3
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var scene := get_viewport().get_texture().get_image()
		ok = ok and scene.save_png("user://ato-i-estrada.png")==OK
	var reel_count := 0
	for key in CaseFile.ARCHIVE:
		var track := ReelArchive.new(key)
		if track.ready:
			reel_count += 1
	ok = ok and reel_count==CaseFile.ARCHIVE.size()
	hud.open("map")
	await get_tree().process_frame
	if photos:
		await RenderingServer.frame_post_draw
		var map := get_viewport().get_texture().get_image()
		ok = ok and map.save_png("user://ato-i-mapa.png")==OK
	ok = ok and hud.desk.page=="map" and hud.desk.atlas.visible
	hud.desk._mark_here(Vector2(-74.,19.))
	ok = ok and case.map_pin().is_equal_approx(Vector2(-74.,19.))
	if photos:
		ok = await _capture_desk("alfinete") and ok
	ok = ok and printed.places.size()==4 and printed.leaves.size()==4 and printed.envelope.visible
	# --verify-act1 is isolated from the player's checkpoint. Exercise the
	# actual imported sheet, the folded letter and the indoor plan in the PCK.
	case.mark("trunk")
	printed.sync(case)
	lights.sync(case)
	hud.open("record","trunk")
	ok = ok and not printed.envelope.visible and hud.desk.selected=="trunk"
	if photos:
		ok = await _capture_desk("envelope") and ok
	hud.desk._act("turn_page")
	ok = ok and hud.desk.verso and not case.unread_back("trunk")
	if photos:
		ok = await _capture_desk("verso") and ok
	for lead in ActState.ROUTE:
		case.mark(lead)
		if lead=="helena":
			break
	player.position = Vector3(-4.35,1.56,-1.82)
	_inside()
	ok = ok and case.marker()=="stairs" and house.active and locked
	hud.open("map")
	ok = ok and not case.map_pin().is_finite()
	hud.desk._mark_here(Vector2(-4.4,-8.5))
	ok = ok and case.map_pins.size()==2 and case.map_pin().is_equal_approx(Vector2(-4.4,-8.5))
	if photos:
		ok = await _capture_desk("terreo") and ok
		ok = ok and hud.desk.atlas._from_map
	hud.open("record","helena")
	if photos:
		ok = await _capture_desk("carta") and ok
	hud.desk._act("read")
	ok = ok and hud.desk.reading and not hud.desk.verso
	if photos:
		ok = await _capture_desk("leitura") and ok
	hud.open("journal","helena")
	hud.desk._filter(1)
	var before := case.unread_letters().size()
	if photos:
		ok = await _capture_desk("arquivo") and ok
	hud.desk._act("next_letter")
	ok = ok and before>0 and case.unread_letters().size()==before-1 and hud.desk.verso
	if photos:
		ok = await _capture_desk("novoverso") and ok
	print("NOTEBOOK | map pins=",case.map_pins.size()," | unread before=",before," | unread now=",case.unread_letters().size())
	hud.resume()
	# The release self-check uses the real latch, threshold and notebook
	# handlers. Travel and animation time are skipped between checks.
	player.position = Vector3(0.,1.561,-1.5)
	_use("front")
	_animate(1.1)
	player.position = Vector3(0.,1.561,.82)
	_watch(player.position)
	ok = ok and not locked and not house.active and case.has("unlatched") and $Landscape.visible
	ok = ok and case.marker()=="chapel" and case.map_pin().is_equal_approx(Vector2(-74.,19.))
	hud.open("map")
	hud.desk._act("part_stop")
	ok = ok and case.marker()=="stop"
	if photos:
		ok = await _capture_desk("pecas") and ok
	for id in ["stop","chapel","wash","mail","shed","schematic","fuel"]:
		case.mark(id)
	_refresh()
	ok = ok and not finds.stop.visible and not finds.wash.visible and not finds.chapel.visible and finds.pump.visible
	hud.open("bag")
	ok = ok and case.inventory().has("chapel") and case.item_used("gate")
	if photos:
		hud.desk.bag_focus = "wash"
		ok = await _capture_desk("inventario") and ok
	var boards := 0
	for id in ["abacus","measure","prime","rig"]:
		var bench := BenchPuzzle.new(id)
		bench.press(0)
		if id=="rig":
			bench.press(4)
		if id=="measure":
			bench.press(1)
		case.boards[id] = bench.snapshot()
		hud.open("puzzle",id)
		if hud.desk.puzzle.snapshot()==bench.snapshot() and bench.moves>0:
			boards += 1
	if photos:
		ok = await _capture_desk("guincho") and ok
	ok = ok and boards==4
	hud.resume()
	case.mark("rig")
	_refresh()
	ok = ok and $Estate/Winch.visible and case.item_used("wash") and not case.inventory().has("wash")
	player.position = Vector3(0.,1.561,-1.2)
	_watch(player.position)
	ok = ok and case.indoors() and house.active and locked and cut=="" and front.rotation.y>1.53
	print("FIELD | finds=",finds.size()," | boards=",boards," | re-entry=",case.indoors()," | winch=",$Estate/Winch.visible)
	ok = await _check_night(photos) and ok
	ok = await _check_manor(photos) and ok
	print("ACT I ", "PASS" if ok else "FAIL"," | trees=",trees," | targets=",targets.size()," | audio=",audio.streams.size()," | reels=",reel_count," | secrets=2 | plate=",hud.plate.size)
	await shutdown()
	get_tree().quit(0 if ok else 1)

func shutdown() -> void:
	# Give the audio mixer a chance to release its final stream references.
	process_mode = Node.PROCESS_MODE_DISABLED
	score.room.stop()
	score.pursuit.stop()
	hunt.line.disconnect_line()
	audio.stop_all()
	hud.desk.rain.stop()
	hud.desk._silence()
	var deadline := Time.get_ticks_msec()+147
	while Time.get_ticks_msec()<deadline:
		await get_tree().process_frame
