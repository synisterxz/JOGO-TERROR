class_name NightHunt
extends Node3D
## Encounter pacing belongs to the world, not the notebook. A player who
## declines the pistol can still complete the entire story.
signal forced(id:String)
signal checkpoint
const FX := preload("res://scripts/NightFX.gd")
const FORCE := {
	"gate":"gate","clock":"clock","chapel":"chapel","wash":"wash","stop":"stop",
	"mail":"mail","school":"abacus","rain":"measure","pump":"prime","east":"east",
	"north":"north","west":"west","ceramic":"ceramic","tin":"tin","pantry":"pantry"
}
const HOME := Vector3(0,1.587,-1.611)
const START := Vector3(3.21,.031,139.56)
const Y := Vector3.UP
const REWIND := 2.27
var player:LucasController
var state:ActState
var sound:EstateAudio
var score:Nocturne
var lights:NightLights
var gun:Sidearm
var overlay:Reticle
var house:GroundFloor
var token := TokenFlight.new()
var line := HouseLine.new()
var acoustics := HallSound.new()
const RECHARGE := 13.5
var lock:HouseLock
var path := ManorPath.new()
var recharge := 0.
var _flash := false
var noise := 0.
var impact_alerts := 0
var foes:Array[EchoHunter] = []
var threat := 0.
var safe := false
var protection := -1
var wounds := 0
var damage := 0.
var bruised := 0.
var grace := 1.
var rewind := 0.
var force_time := 0.
var silver := preload("res://scripts/SilverPrint.gd").new()
var exposing := false
var beam_aligned := false
var opportunity := ""
var warning := ""
var warn_time := 0.
var warmth := 0.
var chase_count := 0
var normal_spawns := true
var active := false
var _clock := 0.
var _until := 24.
var _door_age := 0.
var _room := false
var _force_id := ""
var _pending := false
var _by_noise := 0.
var _shut := false
var _rehomed := false
var _retreat_point := Vector3.INF
var _retreat_side := false
var _retreat_yaw := 0.
var _wound_time := 0.
var _restored := 0.
var _anger := 0.
var _silence := 0.
var _direction := 1.
var _rng := RandomNumberGenerator.new()
var _shape := PhysicsShapeQueryParameters3D.new()
var _noise_position := Vector3.ZERO
var _attack_origin := Vector3.ZERO
var _behind := 0.

func bind(actor:LucasController,case:ActState,bgm:Nocturne,weapon:Sidearm,network:NightLights,
		audio:EstateAudio,screen:Reticle,ground:GroundFloor) -> void:
	player = actor
	state = case
	score = bgm
	gun = weapon
	lights = network
	sound = audio
	overlay = screen
	house = ground
	silver.install(house)
	_rng.randomize()
	var hull := CapsuleShape3D.new()
	hull.radius = .342
	hull.height = 2.213
	_shape.shape = hull
	_shape.collision_mask = 1
	gun.report.connect(_heard)
	token.install(self,player,sound)
	token.landed.connect(_lure)
	line.install(self)
	name = "Hunt"

func _cue(en:String,pt:String,length:=3.65) -> void:
	warning = GameOptions.text(en,pt)
	warn_time = length

func roaming() -> bool:
	return is_instance_valid(lock) and lock.visible and _room and not state.has("end")

func _awaken(where:Vector3) -> HouseLock:
	if is_instance_valid(lock):
		return lock
	path.prepare(player.get_world_3d(),ManorPath.DEPTH*4)
	var id := path.graph.get_closest_point(where)
	if id<0:
		return null
	clear_wave()
	lock = HouseLock.new()
	add_child(lock)
	lock.arrive(player,sound,lights,path,path.graph.get_point_position(id)+Y*.027)
	lock.strike.connect(_hit)
	lock.staggered.connect(_dazed)
	score.sting(.54)
	_anger = .78
	return lock

func _dazed(seconds:float) -> void:
	if seconds>HouseLock.FLASH_TIME+.1:
		_cue("The mask jammed. Run!","A máscara travou. Corre!",2.323)
	elif seconds>HouseLock.BODY_TIME+.1:
		_cue("The light stunned him. Move!","A luz atordoou o Ferrolho. Corre!",2.173)
	else:
		_cue("He won’t stay down.","Ele já vai levantar.",1.83)

func _use_flash() -> void:
	if not roaming() or rewind>0. or not active or line.occupied() or gun.reloading>0. or token.aim:
		return
	if recharge>.0:
		_cue("Flash recharging.","O clarão está recarregando.",1.1)
		return
	if lock.remaining>0. or lock.immune>0.:
		_cue("Wait until he lowers his arm.","Espere ele se recompor.",1.17)
		return
	player.lamp.flash()
	player.rig.shake(.094)
	sound.at("shutter",player.lens.global_position,-1.79,"SFX",10.,.982,.026)
	if not lock.try_flash():
		recharge = 2.843
		_cue("Aim at the mask within six metres.","Mire na máscara a menos de seis metros.",2.361)
		lock.notify(player.global_position)
	else:
		recharge = RECHARGE

func _lock_tick(dt:float) -> void:
	if _room and (state.has("helena") or state.has("upstairs")):
		path.prepare(player.get_world_3d(),4)
	var awake := normal_spawns and _room and state.has("mobile") and not state.has("end") and not line.occupied()
	if not awake:
		if is_instance_valid(lock):
			lock.suspend(true)
		return
	if not is_instance_valid(lock):
		var first := not state.has("ward_seen")
		var start := Vector3(7.71,4.918,-11.47) if first else Vector3(0.,4.918,-11.413)
		if start.distance_to(player.position)<6.3:
			start = Vector3(-8.531,4.918,-9.68)
		_awaken(start)
		if first:
			state.mark("ward_seen")
			_cue("V   Flash his mask. Bullets only stun him.","V   Clarão na máscara. Tiros só o atordoam.",6.73)
			checkpoint.emit()
		grace = maxf(2.39,grace)
	if not is_instance_valid(lock):
		return
	if not lock.visible:
		lock.suspend(false)
		grace = maxf(grace,3.864)
		lock.notify(player.global_position)
	lock.tick(dt,safe,grace)
	threat = maxf(threat,lock.pressure)

func _lure(where:Vector3) -> void:
	if roaming():
		var recorded := lock.stimuli
		lock.notify(where,true)
		if lock.stimuli>recorded:
			impact_alerts += 1
			sound.at("ward_chain",lock.pose.aim_at(),-4.,"House",11.,.911)
	for enemy in foes:
		if is_instance_valid(enemy):
			var count := enemy.stimuli
			enemy.notify(where,true)
			if count!=enemy.stimuli:
				impact_alerts += 1
				if enemy.listener:
					sound.at("veil_drag",enemy.pose.aim_at(),-4.7,"House",18.,1.13,.03,4.)
	if hunting() and active:
		score.sting(.32)

func _unhandled_input(event:InputEvent) -> void:
	if event.is_action_pressed("stun") and active and player.enabled and roaming() and not get_tree().paused:
		_flash = true
	if event.is_action_pressed("toss") and active and player.enabled and state.has("token"):
		if not get_tree().paused and rewind<=0. and gun.reloading<=0. and gun.aim<=.21:
			token.queue_toss()

func small_noise() -> void:
	# A metallic click matters to the blind pursuer but carries for only
	# a few metres. Clothing and the lamp beam are otherwise harmless.
	if not active or rewind>0.:
		return
	noise = maxf(noise,.75)
	if roaming() and lock.distance<4.84 and lock.diverted<=0.:
		lock.notify(player.global_position)
	for enemy in foes:
		if is_instance_valid(enemy) and enemy.listener and enemy.distance<6.:
			enemy.notify(player.global_position)

func _heard(where:Vector3) -> void:
	noise = 1.
	_noise_position = where
	if roaming():
		lock.notify(where)
	_anger = maxf(_anger,.76)
	for f in foes:
		if is_instance_valid(f):
			f.notify(where)
	if not hunting() and _silence<=0.:
		_until = minf(_until,4.2)

func hunting() -> bool:
	if roaming() and lock.chasing and lock.distance<6.8:
		return true
	for f in foes:
		if is_instance_valid(f) and not f.phantom and f.mode!=EchoHunter.Mode.FALL:
			return true
	return false

func resume() -> void:
	token.cancel()
	grace = maxf(grace,1.74)
	gun.clear()
	_clear_force()

func _clear_force() -> void:
	force_time = 0.
	_force_id = ""
	player.strain = 0.

func clear_wave() -> void:
	for foe in foes:
		if is_instance_valid(foe):
			foe.pose.disengage()
			foe.hide()
			foe.queue_free()
	foes.clear()

func transition(inside:bool) -> void:
	if line.sequence and not inside and rewind<=0.:
		state.mark("line_survived")
	line.disconnect_line()
	token.recall(true)
	_room = inside
	_flash = false
	if not inside and is_instance_valid(lock):
		lock.suspend(true)
	acoustics.ready = false
	_door_age = 0.
	_pending = false
	_by_noise = 0.
	_until = _rng.randf_range(28.,42.) if inside else _rng.randf_range(17.,29.)
	clear_wave()
	grace = 2.35
	warn_time = 0.
	_clear_force()

func _banish(_foe:EchoHunter) -> void:
	state.sidearm.banished += 1
	_anger = .54
	_silence = 5.95
	if not hunting():
		_until = _rng.randf_range(25.,47.) if not _room else _rng.randf_range(51.,70.)
	checkpoint.emit()

func _escaped(_foe:EchoHunter) -> void:
	state.sidearm.escapes += 1
	if not hunting() or foes.size()<=1:
		_until = _rng.randf_range(24.,48.) if not _room else _rng.randf_range(49.,69.)
	_silence = 4.

func _hit(foe:EchoHunter) -> void:
	if rewind>0. or grace>0. or safe or not active:
		return
	_attack_origin = foe.pose.aim_at()
	_anger = 1.
	score.sting()
	wounds += 1
	_wound_time = 0.
	_restored = 0.
	grace = 2.05
	damage = 1.
	player.rig.shake(.79)
	sound.at("heartbeat",player.lens.global_position,-1.8,"Heartbeat",4.,.86)
	sound.at("knock_deep",player.lens.global_position,-2.1,"House",12.,1.33,.04,3.)
	player.stamina = maxf(.48,player.stamina)
	player.exhausted = false
	if wounds==1:
		if roaming():
			_cue("Rest in the winter garden. Ground floor, west.","Recupere o fôlego no jardim de inverno. Térreo, oeste.",4.)
		else:
			_cue("Get clear. Rest under a lamp.","Afaste-se. Recupere o fôlego sob um poste.",3.4)
	elif wounds==2:
		_cue("One more hit. Run!","Mais um golpe e eu caio. Corre!",3.5)
	else:
		rewind = REWIND
		line.disconnect_line()
		token.recall()
		_rehomed = false
		state.transient = true
		player.clear_input()
		player.enabled = false
		gun.tick(0.,false)
		_clear_force()
		overlay.goal_time = 0.
		overlay.custom_time = 0.
		overlay.key = ""
		warn_time = 0.

func _recover(dt:float) -> void:
	rewind = maxf(0.,rewind-dt)
	var elapsed := REWIND-rewind
	if elapsed<.68 and GameOptions.values.motion:
		var facing := (_attack_origin-player.lens.global_position).normalized()
		var facing_yaw := atan2(-facing.x,-facing.z)
		var t := 1.-exp(-dt*9.74)
		player.cinematic_pose(dt,lerp_angle(player.rotation.y,facing_yaw,t),
			lerpf(player.rig.pitch,asin(clampf(facing.y,-.8,.69)),t))
	overlay.fade_to_black = smoothstep(.21,.74,elapsed)*smoothstep(0.,.73,rewind)
	if elapsed>.92 and not _rehomed:
		_rehomed = true
		clear_wave()
		var base := HOME if _room else START
		var yaw := 0. if _room else -.38
		if _room and state.has("mobile"):
			base = Vector3(-8.926,1.571,-8.843)
			yaw = -1.71
			if is_instance_valid(lock):
				lock.suspend(true)
		if not _room and state.has("gate"):
			base = Vector3(-3.48,.032,23.67)
		if not _room and _retreat_side==state.has("gate") and _retreat_point.is_finite():
			base = _retreat_point
			yaw = _retreat_yaw
		player.global_position = base+Y*.032
		player.cinematic_pose(.024,yaw,.014)
		player.lamp.follow(player.lens,player.rig,.12,true)
		player.stamina = 1.
		wounds = 0
		damage = 0.
		bruised = 0.
		_anger = .19
		_pending = false
		_by_noise = 0.
		_until = 31.
		_silence = 9.
		_noise_position = base
		sound.at("breath",player.lens.global_position,-2.5,"Heartbeat",4.,.866)
	if rewind<=0.:
		state.transient = false
		player.clear_input()
		player.enabled = true
		grace = 6.
		overlay.fade_to_black = 0.
		overlay.notify(GameOptions.text("I woke up. I still have everything.",
			"Eu acordei. Ainda estou com tudo."),3.7)
		overlay.objective(6.)
		checkpoint.emit()

func _position_at(v:Vector3,ghost:bool,allow_light:=false) -> Vector3:
	var start := player.global_position
	if absf(v.x)>146. or absf(v.z)>146.:
		return Vector3.INF
	if _room:
		if absf(v.x)>6.42 or v.z< -16.43 or v.z>-.77:
			return Vector3.INF
	else:
		if absf(v.x)<7.53 and v.z<4.86 and v.z> -17.51:
			return Vector3.INF
		if not state.has("gate") and start.z>62.6 and v.z<64.:
			return Vector3.INF
	var space := get_world_3d().direct_space_state
	var ref := 1.56 if _room else lights.height(v.x,v.z)
	var ground := Vector3(v.x,ref,v.z)
	var ray := PhysicsRayQueryParameters3D.create(ground+Y*.51,ground-Y*.57,1)
	var hit := space.intersect_ray(ray)
	if hit.is_empty() or hit.normal.y<.728 or absf(hit.position.y-ref)>.24:
		return Vector3.INF
	var at:Vector3 = hit.position+Y*.023
	if not allow_light and not ghost and lights.shelter(at)>=0:
		return Vector3.INF
	_shape.transform = Transform3D(Basis.IDENTITY,at+Y*1.21)
	if not space.intersect_shape(_shape,1).is_empty():
		return Vector3.INF
	var eye := at+Y*1.471
	var path := PhysicsRayQueryParameters3D.create(player.lens.global_position,eye,1)
	if not space.intersect_ray(path).is_empty():
		return Vector3.INF
	for other in foes:
		if is_instance_valid(other) and other.global_position.distance_squared_to(at)<7.45:
			return Vector3.INF
	return at

func ahead(ghost:bool,ambush:bool) -> Vector3:
	var p := player.global_position
	var direction := -player.lens.global_basis.z
	direction.y = 0.
	direction = direction.normalized()
	var offset := _rng.randf_range(-.216,.216)
	if ambush and not _room:
		offset = _direction*_rng.randf_range(1.12,2.29)
		_direction *= -1.
	var attempts := [0.,.29,-.31,.63,-.68,1.2,-1.2,1.79,-1.86,2.51,-2.56,PI]
	var gaps:Array = [8.72,5.5,3.75] if _room else ([8.12,5.57,4.1] if ghost else [11.71,8.31,6.78])
	for gap:float in gaps:
		for turn:float in attempts:
			var to := p+direction.rotated(Y,turn+offset)*gap
			var point := _position_at(to,ghost)
			if point.is_finite():
				return point
	return Vector3.INF

func bring(at:Vector3,hound:bool,phantom:=false,blind:=false) -> EchoHunter:
	if not at.is_finite():
		return null
	var foe := EchoHunter.new()
	add_child(foe,true)
	foe.acoustics = acoustics if _room else null
	foe.spawn(player,sound,lights,at,hound,phantom,blind)
	foe.strike.connect(_hit)
	foe.banished.connect(_banish)
	foe.retreated.connect(_escaped)
	foes.append(foe)
	if phantom:
		score.sting(.74)
		_anger = .69
	else:
		chase_count += 1
		score.sting(.68)
	return foe

func _start(hound:bool,ambush:bool) -> bool:
	var listen := not hound and state.has("line_survived") and chase_count%3==2
	var foe := bring(ahead(false,ambush),hound,false,listen)
	if not foe:
		return false
	if listen:
		_cue("That bell again. G to throw a coin.",
			"O sino de novo. Use G para jogar a moeda.",3.47)
	elif hound and not state.has("heard_hound"):
		state.mark("heard_hound")
		_cue("When it crouches, step aside. Run to the light.",
			"Quando ele abaixar, desvie para o lado. Corra para a luz.",4.58)
	elif not hound and not state.has("met_warden"):
		state.mark("met_warden")
		_cue("Keep the flashlight on its mask. Hold the beam steady.",
			"Use F e mantenha a lanterna na máscara dele.",4.68)
	elif not _room:
		var d := player.to_local(foe.global_position)
		if d.z>1.:
			_cue("Behind me.","Atrás de mim.",1.61)
	_until = _rng.randf_range(30.,46.)
	return true

func _stair_echo() -> void:
	# An impossible knock higher than the ceiling just before an apparition
	# looks down through the balusters. It cannot attack during this cue.
	var point := Vector3(0,2.813,-5.49)
	sound.at("knock_deep",point+Y*1.48,-4.,"House",15.,.836,.023,4.)
	sound.at("scratch",point,-7.5,"House",10.,.79,.026,3.)
	house.storm.rattle(.571)
	var figure := bring(point,false,true)
	figure.pose.skin.scale = Vector3.ONE*.86
	_anger = .881
	player.rig.shake(.24)
	_cue("I heard the stairs. I was alone.","A escada rangeu. Eu estava sozinho.",3.7)

func _story() -> bool:
	var pos := player.global_position
	if not _room and not state.has("inside") and not state.has("gate"):
		if not state.has("road_echo") and (_clock>5.62 or pos.z<131.):
			var choice := ahead(true,false)
			if choice.is_finite():
				state.mark("road_echo")
				bring(choice,false,true)
				if not player.lamp.reduced_flashes:
					house.storm.strike(431.,0)
				return true
		if not state.has("first_hunt") and pos.z<116. and pos.z>84. and not safe and _clock>8.:
			if _start(false,false):
				state.mark("first_hunt")
				return true
	if _room and _door_age>4.8 and not state.has("stair_echo") and absf(pos.x)<2. and pos.z> -4.:
		state.mark("stair_echo")
		_stair_echo()
		return true
	if _room and not state.has("pistol") and not state.has("case_seen") and _door_age>9.55 and pos.z> -6.:
		state.mark("case_seen")
		overlay.notify(GameOptions.text("The warden’s pistol. By the candles, right of the stairs.",
			"A pistola do caseiro. Junto às velas, à direita da escada."),4.86)
		return true
	if not _room and state.has("inside") and not state.has("animal_return") and not safe and _door_age>2.41:
		if pos.distance_to(Vector3.ZERO)>7.5 and _start(true,false):
			state.mark("animal_return")
			return true
	return false

func _ambience(dt:float) -> void:
	_behind -= dt
	if _behind<=0.:
		_behind = _rng.randf_range(28.,54.)
		var ear := player.lens.global_position
		var right := player.global_basis.x*_direction
		var ahead_of := ear+right*1.2+player.global_basis.z*3.3
		if _room:
			sound.at("knock_deep",ear+Y*1.29+right*1.71,-6.7,"House",16.,.81,.035,4.)
			sound.at("scratch",ahead_of,-5.9,"House",13.,1.29)
			house.storm.rattle(.46)
		else:
			sound.at("keeper_inhale",ahead_of,-9.8,"SFX",12.,1.067,.06,3.77)
		score.sting(.46)

func _director(dt:float) -> void:
	if line.occupied() or (_room and state.has("mobile")):
		return
	_silence = maxf(0.,_silence-dt)
	_until -= dt
	_door_age += dt
	if _by_noise>0.:
		_by_noise -= dt
		if _by_noise<=0.:
			_pending = true
	if state.has("end"):
		return
	if _pending and not safe and grace<1.27:
		_pending = false
		if hunting():
			_heard(_noise_position)
		else:
			_pending = not _start(not _room and state.has("inside") and _rng.randf()<.68,true)
			if _pending:
				_by_noise = 1.23
				_pending = false
		return
	if not normal_spawns or state.has("end") or _silence>0. or not foes.is_empty() or _clock<2.:
		return
	if _story():
		return
	if _clock>11.:
		_ambience(dt)
	if _until>0. or safe or grace>.81 or _door_age<4.:
		return
	if not state.has("inside") and not state.has("gate") and player.position.z>116.:
		return
	if _room and not state.has("pistol") and not state.has("helena"):
		return
	if _room and (not state.has("helena") or _door_age<15.):
		return
	var hound := not _room and state.has("inside") and (chase_count%3==1 or _rng.randf()<.4)
	if not _start(hound,true):
		_until = 2.48

func forceable(id:String) -> bool:
	return (id in FORCE or id in silver.FRAMES) and not state.has(id) and state.missing(id)=="" and active

func _negative(id:String) -> void:
	player.lamp.charge = maxf(0.,player.lamp.charge-.028)
	player.lamp.indicator = 2.3
	state.mark("exposed_"+id)
	state.boards.erase(id)
	var back := player.lens.global_position+player.lens.global_basis.z*1.04
	sound.at("knock_deep",back,-5.7,"House",13.,1.26,.065,2.)
	sound.at("keeper_inhale",back,-9.41,"House",12.,.89,.035,1.71)
	score.sting(.76)
	_anger = .684
	if not player.lamp.reduced_flashes:
		FX.burst(self,silver.glow.global_position,true,true)
	player.rig.shake(.225)
	_cue("There was a hand on the other side.","Tinha uma mão do outro lado.",2.56)
	if not hunting() and normal_spawns and not state.has("end"):
		var at := _position_at(player.position+player.global_basis.z*3.86,true)
		if at.is_finite():
			bring(at,false,true)
	_until = minf(_until,7.4)
	opportunity = ""
	forced.emit(id)

func _force(dt:float) -> void:
	var focus := "" if token.aim else player.focus
	opportunity = focus if forceable(focus) else ""
	exposing = opportunity in silver.FRAMES
	beam_aligned = exposing and silver.focused(player,opportunity)
	if opportunity=="" or not Input.is_action_pressed("force_latch") or gun.reloading>0. or (exposing and not beam_aligned):
		_clear_force()
		return
	if _force_id!=focus:
		_clear_force()
		_force_id = focus
		_noise_position = player.interactor.get("last_point")
		if exposing:
			sound.at("scratch",_noise_position,-11.7,"House",8.,.81)
		else:
			sound.at("rattle",_noise_position,-2.5,"SFX",17.,.88)
			player.rig.shake(.152)
	player.strain = 1.
	force_time = minf(1.,force_time+dt/(2.27 if exposing else 1.43))
	if exposing:
		silver.light(focus,force_time)
	if force_time<1.:
		return
	_clear_force()
	if exposing:
		_negative(focus)
		return
	var key:String = FORCE[focus]
	state.boards.erase(key)
	state.mark("forced_"+focus)
	_heard(_noise_position)
	_anger = .818
	score.sting(.74)
	if not player.lamp.reduced_flashes:
		FX.burst(self,_noise_position)
	player.rig.shake(.429)
	sound.at("knock_deep",_noise_position,-1.6,"House",27.,1.08,.057,5.4)
	sound.at("bolt",_noise_position,-3.1,"SFX",14.,.66)
	_cue("It heard the latch.","Ele ouviu a trava.",2.83)
	_by_noise = 1.37
	opportunity = ""
	forced.emit(key)

func _shelter(dt:float) -> void:
	var previous := safe
	protection = -1 if _room else lights.shelter(player.global_position)
	safe = protection>=0 or (_room and ManorWings.refuge(player.global_position))
	warmth = move_toward(warmth,float(safe),dt*2.86)
	if safe and not _room and player.is_on_floor() and player.crouch<.05:
		_retreat_point = player.global_position
		_retreat_side = state.has("gate")
		_retreat_yaw = player.rotation.y
	if safe and not previous and roaming():
		_cue("I am safe in the winter garden.","Estou a salvo no jardim de inverno.",2.84)
	elif safe and not previous and hunting():
		_cue("It won’t cross the light.","Ele não atravessa a luz.",3.06)
	_wound_time += dt
	damage = maxf(0.,damage-dt*1.62)
	bruised = lerpf(bruised,wounds/3.,1.-exp(-dt*2.49))
	if wounds<=0:
		_restored = 0.
		return
	if safe or _wound_time>=18.:
		_restored += dt
		if _restored>(2.32 if safe else 6.):
			wounds -= 1
			_restored = 0.
	else:
		_restored = 0.

func tick(dt:float,blocked:bool,inside:bool) -> void:
	_clock += dt
	silver.fade(dt)
	if _room!=inside:
		transition(inside)
	if rewind>0.:
		_recover(dt)
		return
	active = not blocked and player.enabled
	token.tick(dt,active and state.has("token"),gun.reloading>0. or gun.aim>.21,inside)
	gun.tossing = token.aim or token.thrown
	gun.tick(dt,active)
	line.tick(dt,active)
	if not active:
		_flash = false
		if is_instance_valid(lock):
			lock.suspend(true)
		if not _shut:
			clear_wave()
			_clear_force()
			warn_time = 0.
			_pending = false
			_by_noise = 0.
		_shut = true
		opportunity = ""
		threat = 0.
		return
	_shut = false
	warn_time = maxf(0.,warn_time-dt)
	grace = maxf(0.,grace-dt)
	_anger = maxf(0.,_anger-dt*.414)
	var speed := Vector2(player.velocity.x,player.velocity.z).length()
	var sound_level := .0
	if speed>.38 and (player.crouch<=.61 or speed>=1.43):
		sound_level = 1. if player.sprinting else .57
	noise = move_toward(noise,sound_level,dt*3.6)
	_shelter(dt)
	recharge = maxf(0.,recharge-dt)
	if _flash:
		_flash = false
		_use_flash()
	_force(dt)
	for i in range(foes.size()-1,-1,-1):
		if not is_instance_valid(foes[i]):
			foes.remove_at(i)
	_director(dt)
	threat = maxf(bruised*.47,_anger)
	_lock_tick(dt)
	for enemy in foes:
		enemy.tick(dt,safe,grace)
		threat = maxf(threat,enemy.pressure)
	threat = clampf(threat,0.,1.)
