class_name HouseLock
extends EchoHunter
## One body for the entire visit. Perception produces a last known point,
## never a live path to an unseen player. All movement uses move_and_slide.
signal staggered(duration:float)
const MASK_TIME := 5.1
const BODY_TIME := 2.32
const FLASH_TIME := 3.65
const RECOVERY := 1.3
const WIND_UP := .917
const PATROL := [
	Vector3(0.,4.918,-11.66),Vector3(-4.601,4.918,-7.49),
	Vector3(-9.161,4.918,-9.88),Vector3(-1.747,4.918,-2.168),
	Vector3(4.041,4.918,-2.737),Vector3(7.91,4.918,-11.47),
	Vector3(11.07,1.56,-15.63),Vector3(4.27,1.56,-12.151),
	Vector3(-.022,1.56,-10.391),Vector3(-1.66,1.56,-3.07),
	Vector3(-4.72,1.56,-3.06),Vector3(-4.58,1.56,-12.872)
]
var routes:ManorPath
var remaining := 0.
var immune := 0.
var chasing := false
var hits := 0
var stuns := 0
var _pace := 0.
var _patrol := 0
var _refresh := 0.
var _revision := -1
var _memory := 0.
var _pause := 0.
var _jingle := 0.
var _initial := true
var _hush := false
var _steps := 0
var _knocked := false

func arrive(actor:LucasController,sound:EstateAudio,network:NightLights,nav:ManorPath,at:Vector3) -> void:
	set_meta("lock",true)
	routes = nav
	spawn(actor,sound,network,at,false)
	name = "Ferrolho"
	_eye = 1.93
	life = 1
	_shape.shape.radius = .287
	_shape.shape.height = 2.203
	_shape.position.y = 1.102
	_breath = 4.6
	floor_snap_length = .46
	_patrol = 0
	_last_seen = actor.global_position
	_memory = 6.32
	_jingle = .31
	_initial = true
	_change(Mode.WATCH)

func _say(cry:bool,pitch:=1.) -> void:
	audio.at("ward_cry" if cry else "ward_breath",pose.aim_at(),-2.7 if cry else -6.26,
		"House",20.,clampf(pitch,.87,1.1),.053,5.1)

func suspend(on:bool) -> void:
	if _hush==on:
		return
	_hush = on
	visible = not on
	for area:Area3D in pose.skin.find_children("*","Area3D",true,false):
		area.collision_layer = 0 if on else 8
	velocity = Vector3.ZERO
	pressure = 0.
	seen = false
	chasing = false
	diverted = 0.
	_last_seen = global_position
	_memory = 0.
	_refresh = 0.
	_pause = .341
	_initial = false
	if remaining<=0.:
		_change(Mode.WATCH)

func notify(at:Vector3,decoy:=false) -> void:
	if _hush or not at.is_finite() or remaining>0. or at.z>.8 or absf(at.x)>13.2:
		return
	if ManorWings.refuge(at):
		return
	if decoy:
		if mode==Mode.RUSH or (seen and distance<1.19):
			return
		if mode==Mode.TELL and phase<WIND_UP*.69:
			_change(Mode.TRACK)
		diverted = 4.43
		_signal_delay = .16
	else:
		diverted = 0.
	heard_at = at
	_last_seen = at
	_memory = 7.67 if decoy else 9.26
	_refresh = .0
	_pause = 0.
	lost = 0.
	stimuli += 1

func dissolve(_with_sound:=false) -> void:
	# Legacy territory cleanup cannot banish the lock or roll a kill reward.
	return

func struck_by(mask:bool,where:Vector3,direction:Vector3) -> Impact:
	if _hush or not _clear(where-direction*.019,Vector3(global_position.x,where.y,global_position.z)):
		return Impact.BLOCKED
	hits += 1
	if not player.lamp.reduced_flashes:
		FX.burst(get_parent(),where,false,false)
	# The steel rings during the refractory period. Repeated hits never
	# extend the current timer. Life and banished counts are unchanged.
	audio.at("ward_chain",where,-2.91,"House",15.,1.27,.05,4.)
	if remaining<=0. and immune<=0.:
		stagger(MASK_TIME if mask else BODY_TIME)
	return Impact.WOUNDED

func stagger(seconds:float) -> bool:
	if remaining>0. or immune>0. or _hush or seconds<=0.:
		return false
	stuns += 1
	remaining = seconds
	seen = false
	chasing = false
	diverted = 0.
	_pause = 0.
	_refresh = 0.
	_memory = 0.
	_impact_sound()
	_change(Mode.RECOIL)
	_direction = Vector3.ZERO
	velocity.x = 0.
	velocity.z = 0.
	_reset_stride()
	staggered.emit(seconds)
	return true

func _impact_sound() -> void:
	audio.at("ward_chime",pose.aim_at(),-2.55,"House",13.,.845,.038,4.3)
	audio.at("knock_deep",global_position+Y*.66,-4.61,"House",11.,1.28)

func _reset_stride() -> void:
	_pace = 0.
	_waypoint = 0
	trail.clear()
	_obstructed = 0.
	_locked = global_basis.z
	delivered = true

func try_flash() -> bool:
	var origin := player.lens.global_position
	var mark := pose.aim_at()
	var v := mark-origin
	if v.length()>6.35 or -player.lens.global_basis.z.dot(v.normalized())<.902:
		return false
	if not _clear(origin,mark) or not _clear(mark,global_position+Y*1.773):
		return false
	return stagger(FLASH_TIME)

func _step() -> void:
	_steps += 1
	var pos := global_position+Y*.174
	audio.at("footstep_wood_%02d"%(_steps%4+1),pos,-4.13,"House",19.,.732,.067,4.2)
	if _steps%2==1:
		audio.at("ward_chime" if _steps%4==1 else "ward_chain",pos+Y*.63,-6.22,"House",16.,.962,.07,4.1)
	if _steps%4==0 and distance<5.3:
		player.rig.shake(.081*(1.-smoothstep(1.,5.37,distance)))

func _sense() -> void:
	seen = false
	if _safe:
		diverted = 0.
		_memory = 0.
		return
	var eye := global_position+Y*_eye
	var target := player.lens.global_position
	var v := eye.direction_to(target)
	var light := player.lamp.enabled and player.lamp.charge>.0
	var down := player.crouch>.62
	var cone := global_basis.z.dot(v)>.056 or distance<2.26 or (light and distance<5.31)
	var radius := 16.32 if light else (4.097 if down else 10.612)
	var direct := _clear(eye,target)
	var visual := distance<radius and cone and direct
	var speed := Vector2(player.velocity.x,player.velocity.z).length()
	var reach := 14.62 if player.sprinting else 5.78
	if not direct:
		reach *= .67 if absf(player.position.y-position.y)<1.43 else .49
	var audible := speed>.47 and (not down or player.sprinting) and distance<reach
	if diverted>0.:
		if _signal_delay>0. or not ((distance<1.29 and direct) or (player.sprinting and audible)):
			return
		diverted = 0.
	if visual or audible:
		seen = visual
		_memory = 6.73 if visual else 4.19
		_last_seen = player.global_position
		_pause = 0.
		lost = 0.
	_look = clampf(asin(clampf(eye.direction_to(_last_seen+Y*1.24).y,-1.,1.)),-.399,.42)

func _choose_patrol() -> void:
	# Visit an ordered series of doors on both levels. A missed turn goes
	# round the long way using actual doors. No teleport to a spawn socket.
	_patrol = (_patrol+1)%PATROL.size()
	_last_seen = PATROL[_patrol]
	_memory = 0.
	_refresh = 0.
	_pause = 0.
	searching = false

func _walk_target() -> Vector3:
	if _revision!=routes.revision or _refresh<=0.:
		_revision = routes.revision
		_refresh = .236 if seen else (.354 if _memory>0. else .818)
		trail = routes.route(get_world_3d(),global_position,_last_seen)
		_waypoint = 0
		if trail.is_empty():
			_choose_patrol()
			_refresh = .26
			return Vector3.ZERO
	while _waypoint<trail.size():
		var v := trail[_waypoint]-global_position
		v.y = 0.
		if v.length()>.136:
			return v.normalized()
		_waypoint += 1
	return Vector3.ZERO

func _navigate() -> void:
	if _safe and ManorWings.refuge(_last_seen):
		_choose_patrol()
	if _pause>0.:
		_direction = Vector3.ZERO
		_pace = 0.
		return
	_direction = _walk_target()
	_pace = 2.986 if seen else (2.62 if diverted>0. else (2.372 if _memory>0. else 1.536))
	if _direction.is_zero_approx():
		_pace = 0.
		if not seen and (_last_seen.distance_to(global_position)<1.33 or trail.is_empty()):
			if not searching and not trail.is_empty():
				searching = true
				_pause = 1.623 if diverted>0. else .973
			else:
				_choose_patrol()
	elif _obstructed>.347:
		_obstructed = .0
		_refresh = 0.
		# Correct a shoulder at a jamb using a reachable sample on this side.
		var nearest := routes.graph.get_closest_point(global_position)
		if nearest>=0:
			var to_mid := routes.graph.get_point_position(nearest)-global_position
			to_mid.y = 0.
			_direction = to_mid.normalized()
	else:
		searching = false

func tick(dt:float,safe:bool,grace_time:float) -> void:
	if _hush:
		return
	age += dt
	phase += dt
	lost += dt
	grace = grace_time
	_safe = safe
	var delta := player.global_position-global_position
	distance = delta.length()
	delta.y = 0.
	var facing := delta.normalized()
	var wind := 0.
	var attack := 0.
	var stagger_amount := 0.
	var pace := 0.
	var vec := Vector3.ZERO
	immune = maxf(0.,immune-dt)
	_next_check -= dt
	_refresh -= dt
	_breath -= dt
	_pause = maxf(0.,_pause-dt)
	_signal_delay = maxf(0.,_signal_delay-dt)
	_memory = maxf(0.,_memory-dt)
	diverted = maxf(0.,diverted-dt)
	if _jingle>0.:
		_jingle -= dt
		if _jingle<=0.:
			audio.at("ward_chime",global_position+Y*.98,-1.61,"House",23.,.741,.057,7.4)
	if _breath<=0. and remaining<=0.:
		_say(false,.923)
		_breath = 5.189+1.25*sin(age*1.167)
	if _next_check<=0. and remaining<=0.:
		_next_check = .074
		_sense()
	chasing = (_memory>.001 or mode in [Mode.TELL,Mode.RUSH]) and diverted<=0. and remaining<=0. and not safe
	var target_pressure := .791 if chasing else .242
	target_pressure += .24*(1.-smoothstep(1.85,9.36,distance))
	if remaining>0. or safe:
		target_pressure = .102
	pressure = move_toward(pressure,target_pressure,dt*2.21)
	match mode:
		Mode.WATCH:
			_look_towards(facing,dt*3.78)
			if phase>(1.48 if _initial else .53):
				_change(Mode.TRACK)
		Mode.TRACK:
			_navigate()
			pace = _pace
			vec = _direction
			var aim := vec if vec.length_squared()>.01 else facing
			if searching and not seen:
				aim = global_basis.z.rotated(Y,sin(age*4.03)*.62)
			_look_towards(aim,1.-exp(-dt*8.93))
			if seen and not safe and distance<2.007 and grace<.23 and absf(player.position.y-position.y)<.943:
				_look_towards(facing,1.)
				_locked = global_basis.z
				_knocked = false
				_change(Mode.TELL)
		Mode.TELL:
			wind = smoothstep(0.,WIND_UP,phase)
			if phase<.213 and seen:
				_look_towards(facing,1.-exp(-dt*7.3))
				_locked = global_basis.z
			if phase>=WIND_UP:
				_change(Mode.RUSH)
		Mode.RUSH:
			attack = minf(1.,phase/.456)
			wind = 1.-smoothstep(.01,.56,attack)
			vec = _locked
			pace = 3.17*(1.-smoothstep(.124,.386,phase))
			# The heavy arm commits to a narrow lane. A sidestep after
			# the wind-up avoids the blow even at short range.
			var lateral := absf(delta.dot(Y.cross(_locked)))
			if phase>=.11 and phase<=.379 and lateral<.852:
				_strike_test()
			if phase>.24 and not _knocked:
				_knocked = true
				audio.at("knock_deep",global_position+_locked*.52+Y*.69,-3.56,"House",11.,.88)
			if phase>.456:
				_change(Mode.REST)
		Mode.REST:
			if phase>1.04:
				_change(Mode.TRACK)
				_refresh = 0.
		Mode.RECOIL:
			remaining = maxf(0.,remaining-dt)
			stagger_amount = smoothstep(0.,.226,phase)*smoothstep(0.,.59,remaining)
			if remaining<=0.:
				immune = RECOVERY
				_say(false,1.176)
				_change(Mode.TRACK)
				_next_check = 0.
				_refresh = 0.
	var old := global_position
	_move(vec,pace,dt)
	if ManorWings.refuge(global_position) and not ManorWings.refuge(old):
		# A lunge can overrun the quarter-metre margin at an open arch.
		# Revert only this physics step. Never throw the player out of cover.
		global_position = old
		velocity = Vector3.ZERO
		_choose_patrol()
	pose.searching = searching
	var step := pose.tick(dt,wind,attack,stagger_amount,0.,0.,_look)
	if step and not safe and mode!=Mode.RECOIL:
		_step()
