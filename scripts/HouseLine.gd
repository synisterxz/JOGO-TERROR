class_name HouseLine
extends RefCounted
## A disconnected party line. All timers advance on the physics clock, so
## opening notes or pausing cannot outrun a call or change the enemy's target.
const PHONE := preload("res://scenes/Callbox.tscn")
const FIREFLY := preload("res://scripts/NightFX.gd")
const MOUNT := Vector3(-2.527,1.389,-4.255)
const CALL := [
	[.15,2.62,"Don’t let her hear you.","Não deixa ela ouvir você."],
	[2.72,5.45,"Throw the coin far away.","Joga a moeda bem longe."],
	[5.63,8.56,"Now… be very quiet.","Agora… fica quietinho."]
]
const REPLY := [
	[.14,2.93,"I knocked three times.","Eu bati três vezes."],
	[3.01,7.08,"Then… you put your hand against the door.","Depois… você encostou a mão na porta."],
	[7.17,10.43,"I could feel the warmth.","Eu senti o calor."]
]
var hunt:NightHunt
var box:Node3D
var switch:Area3D
var voice:AudioStreamPlayer
var dial:Node3D
var handset:Node3D
var home:Vector3
var change:Node3D
var cord:MeshInstance3D
var beacon:Node3D
var ruby:OmniLight3D
var corona:MeshInstance3D
var sparks:GPUParticles3D
var receiver:AudioStreamPlayer3D
var clapper:Node3D
var pending := false
var speaking := false
var reply := false
var ringing := false
var current:EchoHunter
var sequence := false
var age := 0.
var signal_time := .0
var power := .0
var lifted := 0.
var subtitle := ""
var _message := ""
var _clock := .0
var _timer := 1.9
var _pulses := 0
var _wait := 0.
var _answer_wait := 0.
var _ripple := 0.
var _turn := .0
var _flash := .0
var _first := false
var _ring_type := 0
var _light:OmniLight3D
var _hinted := false
var _reminder := 0.

func install(director:NightHunt) -> void:
	hunt = director
	box = PHONE.instantiate()
	hunt.house.add_child(box)
	box.position = MOUNT
	box.rotation.y = PI*.5
	switch = box.get_node("Exchange/line")
	clapper = box.get_node("Exchange/Clapper")
	dial = box.get_node("Exchange/Dial")
	handset = box.get_node("Exchange/Handset")
	home = handset.position
	change = box.get_node("Exchange/Change")
	cord = MeshInstance3D.new()
	cord.name = "FlexibleCord"
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color("281f21")
	rubber.roughness = .59
	var wire := CylinderMesh.new()
	wire.top_radius = .0077
	wire.bottom_radius = .0057
	wire.height = 1.
	wire.radial_segments = 9
	wire.material = rubber
	cord.mesh = wire
	box.add_child(cord)
	beacon = box.get_node("Exchange/Beacon")
	ruby = beacon.get_node("Ruby")
	corona = FIREFLY.halo(beacon,Vector3(0,0,.032),.49,Color("ff4826"))
	sparks = FIREFLY.shower(Color("ff9b56"),2,22,2.45,.019)
	sparks.position = Vector3(0,.17,.44)
	sparks.emitting = false
	sparks.local_coords = true
	box.add_child(sparks)
	_light = OmniLight3D.new()
	_light.name = "Landing"
	_light.light_color = Color("f56548")
	_light.position = Vector3(-.35,2.72,-5.07)
	_light.light_energy = 0.
	_light.light_volumetric_fog_energy = 1.8
	_light.omni_range = 4.1
	_light.shadow_enabled = true
	_light.shadow_bias = .044
	_light.shadow_normal_bias = 1.28
	hunt.house.add_child(_light)
	voice = AudioStreamPlayer.new()
	voice.name = "Receiver"
	voice.bus = "SFX"
	voice.volume_db = -3.2
	hunt.add_child(voice)
	disconnect_line()

func _stretch() -> void:
	var coil := Vector3(-.314,-.364,.192)
	var receiver_end := handset.transform*Vector3(.01,-.194,.019)
	var axis := receiver_end-coil
	cord.position = (coil+receiver_end)*.5
	cord.quaternion = Quaternion(Vector3.UP,axis.normalized())
	cord.scale = Vector3(1.,axis.length(),1.)

func point() -> Vector3:
	return box.to_global(Vector3(-.06,.018,.245))

func _second() -> bool:
	return hunt.state.has("line_survived") and (hunt.state.has("well") or hunt.state.has("end"))

func prompt() -> String:
	if speaking:
		return GameOptions.text("Hang up","Desligar")
	if pending or hunt.hunting():
		return GameOptions.text("Line busy","Linha ocupada")
	if hunt.state.has("line_reply") or (hunt.state.has("line_survived") and not _second()):
		return GameOptions.text("Listen again","Ouvir de novo")
	return GameOptions.text("Answer the phone","Atender o telefone")

func _silence() -> void:
	if is_instance_valid(receiver) and receiver.playing and receiver.stream==hunt.sound.streams.get("line_ring"):
		receiver.stop()
	receiver = null
	ringing = false
	signal_time = 0.

func disconnect_line() -> void:
	_silence()
	voice.stop()
	pending = false
	speaking = false
	sequence = false
	subtitle = ""
	current = null
	_light.light_energy = 0.
	beacon.hide()
	sparks.emitting = false
	_ripple = 0.
	_flash = 0.
	_turn = 0.
	_timer = 2.37
	_pulses = 0
	_answer_wait = 0.
	_reminder = 0.
	_ring_type = 0
	_hinted = false
	power = 0.
	lifted = 0.
	clapper.rotation.z = 0.
	dial.rotation.z = 0.
	handset.position = home
	handset.rotation = Vector3.ZERO
	_stretch()
	change.visible = not hunt.state.has("token")
	InteractionSystem.activate(switch,false)

func _ring() -> void:
	_silence()
	receiver = hunt.sound.at("line_ring",point(),-3.8,"House",18.,1.,.016,4.88)
	signal_time = 1.
	ringing = true
	_pulses += 1
	_timer = 3.97 if _pulses%2==1 else (14.4 if _pulses<4 else 33.)
	if _pulses==1:
		hunt.score.sting(.48)
		hunt.house.storm.rattle(.226)
		if hunt.warn_time<=.05:
			hunt._cue("A phone… left of the stairs.","Um telefone… à esquerda da escada.",3.35)

func answer() -> void:
	if not hunt.state.indoors() or not hunt.active or _answer_wait>0. or hunt.rewind>0.:
		return
	if speaking:
		_hang(false)
		return
	if pending or hunt.hunting():
		hunt._cue("The line is busy.","A linha está ocupada.",1.64)
		return
	_silence()
	_answer_wait = .61
	hunt.sound.at("line_hook",point(),-6.1,"House",8.,.74,.02,2.8)
	hunt._anger = .36
	if not hunt.state.has("token"):
		hunt.state.mark("token")
		change.hide()
		hunt.sound.at("token_skip",point(),-3.75,"House",6.,.77,.04,1.91)
	reply = _second()
	_first = not hunt.state.has("line_survived")
	_hinted = false
	hunt.token.show_time = 13.
	age = -.52
	speaking = true
	_timer = 23.
	_pulses = 0
	hunt.overlay.key = ""
	hunt.overlay.custom_time = 0.
	hunt.overlay.goal_time = .0
	hunt.warn_time = 0.
	_message = "line_reply" if reply else "line_call"
	voice.stream = hunt.sound.streams.get(_message)
	hunt.checkpoint.emit()

func _hang(complete:bool) -> void:
	voice.stop()
	speaking = false
	_answer_wait = 1.24
	subtitle = ""
	_timer = 13.71
	hunt.sound.at("line_hook",point(),-6.4,"House",8.,1.07,.03,2.8)
	if not complete:
		return
	if reply:
		hunt.state.mark("line_reply")
		hunt._cue("The wire was cut twenty years ago.","Cortaram esse fio há vinte anos.",3.46)
		hunt.sound.at("knock_deep",Vector3(4.48,2.254,-16.14),-4.9,"House",27.,.76,.0,7.)
		hunt.score.sting(.61)
	elif _first:
		pending = true
		_wait = 0.
		_reminder = 0.
		hunt.state.mark("line_heard")
		hunt.state.mark("stair_echo")
		hunt._cue("G   Throw a coin.   C   Crouch and move quietly.",
			"G   Jogue a moeda.   C   Agache e ande devagar.",5.86)
	else:
		hunt._cue("My coin always comes back.","Minha moeda sempre volta.",2.98)
	hunt.checkpoint.emit()

static func caption(second:bool,seconds:float) -> String:
	for line:Array in (REPLY if second else CALL):
		if seconds>=float(line[0]) and seconds<=float(line[1]):
			return GameOptions.text(line[2],line[3])
	return ""

func _speak(dt:float) -> void:
	var previous := age
	age += dt
	if previous<0. and age>=0. and voice.stream:
		voice.play()
	subtitle = caption(reply,age)
	var duration := voice.stream.get_length() if voice.stream else (10.46 if reply else 8.61)
	if age>duration+.06:
		_hang(true)

func _summon(dt:float) -> void:
	_wait += dt
	if _wait<.51:
		return
	# Use a real patch of floor, visible from the player. Prefer an open
	# doorway beside the staircase rather than the player's own threshold.
	var pos := hunt.player.global_position
	var chosen := Vector3.INF
	for raw:Vector3 in [Vector3(3.37,0,-2.85),Vector3(-3.96,0,-2.91),
			Vector3(-1.444,0,-8.222),Vector3(1.544,0,-8.636),
			Vector3(-.035,0,-1.024)]:
		var distance := Vector2(raw.x-pos.x,raw.z-pos.z).length()
		if distance>3.56 and distance<11.5:
			chosen = hunt._position_at(raw,false)
			if chosen.is_finite():
				break
	if not chosen.is_finite():
		chosen = hunt.ahead(false,false)
	if not chosen.is_finite():
		if _wait>6.:
			pending = false
			hunt._cue("The house went quiet.","A casa ficou em silêncio.",2.45)
		return
	current = hunt.bring(chosen,false,false,true)
	pending = false
	sequence = true
	hunt.grace = maxf(hunt.grace,3.38)
	hunt.score.sting(.9)
	hunt.house.storm.rattle(.782)
	hunt.player.rig.shake(.196)
	_flash = 1.
	var bait := hunt.token
	if bait.landed_at.is_finite() and bait.cooldown>2.6:
		current.notify(bait.landed_at,true)
	else:
		current.notify(point(),false)
	# A rig may arrive facing away from the camera. A short root-relative
	# cue tells a player using mono audio which side the noise came from.
	_reminder = 1.79

func _aftermath() -> void:
	sequence = false
	current = null
	hunt.state.mark("line_survived")
	_timer = 11.94
	hunt._until = maxf(hunt._until,28.)
	hunt._silence = maxf(hunt._silence,7.)
	hunt._cue("The bell went quiet. The coin is warm.",
		"O sino calou. A moeda está quente.",3.39)
	hunt.checkpoint.emit()

func _event(dt:float) -> void:
	if not is_instance_valid(current) or current.mode==EchoHunter.Mode.FALL:
		_aftermath()
		return
	_reminder -= dt
	if not _hinted and _reminder<=0.:
		_hinted = true
		var v := hunt.player.to_local(current.global_position)
		var pt := "Bem na frente." if v.z< -absf(v.x) else ("À esquerda." if v.x<0. else "À direita.")
		var en := "Straight ahead." if v.z< -absf(v.x) else ("On the left." if v.x<0. else "On the right.")
		if v.z>absf(v.x):
			pt = "Atrás de mim."
			en = "Behind me."
		hunt._cue(en+" She hunts by sound.",pt+" Ela caça pelo som.",3.7)

func occupied() -> bool:
	return speaking or pending or sequence

func _animate(dt:float) -> void:
	var motion:bool = GameOptions.values.motion
	var soft:bool = not GameOptions.values.flashes
	_clock += dt
	signal_time = maxf(0.,signal_time-dt)
	_flash = maxf(0.,_flash-dt*.82)
	if signal_time<=0.:
		ringing = false
	var started := speaking or pending
	var previous := lifted
	lifted = move_toward(lifted,float(started),dt*2.3)
	var amount := smoothstep(0.,1.,lifted)
	handset.position = home+Vector3(-.052,.061,.052)*amount
	handset.rotation = Vector3(-.21*amount,.29*amount,.164*amount)
	if previous!=lifted:
		_stretch()
	clapper.rotation.z = sin(_clock*65.)*.235*smoothstep(0.,.27,signal_time) if motion else 0.
	_turn = move_toward(_turn,1. if speaking else 0.,dt*(.48 if speaking else 2.6))
	dial.rotation.z = -.99*_turn if motion else 0.
	_ripple = move_toward(_ripple,float(ringing or started or sequence),dt*2.)
	var pulse := .86+.12*sin(_clock*1.9) if soft else .77+.21*cos(_clock*(6.1 if ringing else 2.83))
	var low := .13 if hunt.state.has("line_survived") else .34
	power = lerpf(low,pulse,_ripple)
	beacon.visible = true
	ruby.light_energy = .24+power*.93
	corona.scale = Vector3.ONE*(.47+power*.81)
	var energy := .36*_ripple+_flash*(.7 if soft else 2.29)
	_light.light_energy = energy
	_light.visible = energy>.018
	if sparks.emitting!=(_ripple>.15):
		sparks.emitting = _ripple>.15

func tick(dt:float,available:bool) -> void:
	_answer_wait = maxf(0.,_answer_wait-dt)
	var present := hunt.state.indoors() and available
	if not present:
		if switch.collision_layer!=0 or occupied() or beacon.visible:
			disconnect_line()
		return
	if switch.collision_layer==0:
		change.visible = not hunt.state.has("token")
		InteractionSystem.activate(switch,true)
	if speaking:
		_speak(dt)
	elif pending:
		_summon(dt)
	elif sequence:
		_event(dt)
	else:
		var slot := (2 if _second() and not hunt.state.has("line_reply") else 0) if hunt.state.has("line_survived") else 1
		if _ring_type!=slot:
			_ring_type = slot
			_pulses = 0
			_timer = maxf(_timer,2.41)
		var nearby := hunt.player.global_position.distance_to(point())<9.75
		if slot!=0 and nearby and not hunt.hunting() and hunt.normal_spawns:
			_timer -= dt
			if _timer<=0.:
				_ring()
	_animate(dt)
