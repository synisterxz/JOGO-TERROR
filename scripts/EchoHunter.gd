class_name EchoHunter
extends CharacterBody3D
## A hearing and sight driven encounter. All attacks have a tell, a committed
## direction and a recovery. The player can sidestep even the faster hound.
signal strike(source:EchoHunter)
signal banished(source:EchoHunter)
signal retreated(source:EchoHunter)
enum Impact { BLOCKED, WOUNDED, BROKEN }
enum Mode { WATCH, TRACK, TELL, RUSH, REST, RECOIL, REPELLED, FALL }
const Y := Vector3.UP
const FX := preload("res://scripts/NightFX.gd")
var pose := HunterPose.new()
var player:LucasController
var audio:EstateAudio
var lights:NightLights
var animal := false
var phantom := false
var life := 3
var distance := 99.
var pressure := 0.
var mode := Mode.WATCH
var phase := 0.
var age := 0.
var held := 0.
var seen := false
var delivered := false
var grace := 0.
var last_aim := Vector3.ZERO
var lost := 0.
var _next_check := 0.
var _direction := Vector3.ZERO
var _locked := Vector3.BACK
var _last_seen := Vector3.ZERO
var _obstructed := 0.
var _manoeuvre := 1.
var _breath := 3.19
var _visible_to_player := false
var _safe := false
var _fell := false
var _near_lamp := false
var _committed := false
var _fade := 0.
var _cold := 0.
var _away := 0.
var _eye := 0.
var _look := 0.
var _shape:CollisionShape3D
var _drink := 0.
var _noise := 0.

func spawn(actor:LucasController,sound:EstateAudio,network:NightLights,
		where:Vector3,hound:bool,ghost:bool=false) -> void:
	player = actor
	audio = sound
	lights = network
	animal = hound
	phantom = ghost
	name = "Hound" if hound else "Watchman"
	life = 2 if animal else 3
	_eye = .836 if animal else 1.764
	collision_layer = 0
	collision_mask = 1
	floor_snap_length = .43
	floor_max_angle = .89
	floor_constant_speed = true
	floor_stop_on_slope = true
	_shape = CollisionShape3D.new()
	var hull := CapsuleShape3D.new()
	hull.height = .981 if hound else 2.223
	hull.radius = .292 if hound else .263
	_shape.shape = hull
	_shape.position.y = hull.height*.5
	add_child(_shape)
	if hound:
		# The snout extends well beyond the chest capsule. It needs its own
		# solid so a charge at a closed gate does not put the mask through it.
		var guard := CollisionShape3D.new()
		var ball := SphereShape3D.new()
		ball.radius = .234
		guard.name = "MuzzleGuard"
		guard.shape = ball
		guard.position = Vector3(0,.836,.914)
		add_child(guard)
	global_position = where
	_last_seen = player.global_position
	_look_towards(_last_seen-global_position,1.)
	pose.attach(self,hound)
	if phantom:
		pose.disengage()
		sound.at("keeper_inhale",where+Y*1.83,-2.,"House",25.,.96,.014,8.)
	else:
		_say(false,1.47)
	var target := player.global_position-global_position
	distance = target.length()
	_direction = Vector3(target.x,0,target.z).normalized()
	_manoeuvre = -1. if where.z<0. else 1.
	pose.tick(.01,0.,0.,0.,0.,0.,0.)

func _say(cry:bool,pitch:=1.) -> void:
	var cue := ("hound_cry" if cry else "hound_growl") if animal else ("keeper_cry" if cry else "keeper_inhale")
	audio.at(cue,pose.aim_at(),-1.2 if cry else -4.7,"SFX",34.,pitch,.071,6.6 if cry else 8.)

func _look_towards(vec:Vector3,weight:float) -> void:
	if vec.x*vec.x+vec.z*vec.z>.002:
		rotation.y = lerp_angle(rotation.y,atan2(vec.x,vec.z),weight)

func _clear(a:Vector3,b:Vector3) -> bool:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1)).is_empty()

func notify(at:Vector3) -> void:
	if mode in [Mode.FALL,Mode.REPELLED] or phantom:
		return
	_last_seen = at
	_noise = 3.8
	lost = 0.
	if mode==Mode.WATCH:
		_change(Mode.TRACK)

func _change(next:Mode) -> void:
	mode = next
	phase = 0.
	match next:
		Mode.TELL:
			_say(true,1.12 if animal else .947)
			delivered = false
			_committed = false
		Mode.REPELLED:
			_away = 0.
			_say(false,.81)
		Mode.REST:
			held = 0.
		Mode.FALL:
			pose.disengage()
			velocity = Vector3.ZERO
			pressure = .1
			_fell = true

func dissolve(with_sound:=false) -> void:
	if _fell:
		return
	var origin := pose.aim_at()
	if with_sound:
		audio.at("break_mask",origin,-1.7,"SFX",24.,.93,.058,4.7)
	if not player.lamp.reduced_flashes:
		FX.burst(get_parent(),origin,true,animal)
		FX.burst(get_parent(),global_position+Y*(.58 if animal else 1.18),true,animal)
	_change(Mode.FALL)

func struck_by(mask:bool,where:Vector3,direction:Vector3) -> Impact:
	if phantom or _fell:
		return Impact.BLOCKED
	# A pose may overlap a thin door during a turn. Confirm that the shot
	# actually reached this side before accepting even a critical hit.
	var centre := Vector3(global_position.x,where.y,global_position.z)
	if not _clear(where-direction*.011,centre):
		return Impact.BLOCKED
	life -= 3 if mask else 1
	if life<=0:
		dissolve(true)
		banished.emit(self)
		return Impact.BROKEN
	_change(Mode.RECOIL)
	_last_seen = player.global_position
	_direction = Vector3(direction.x,0,direction.z).normalized()
	if not player.lamp.reduced_flashes:
		FX.burst(get_parent(),where,false,animal)
	_say(true,.811)
	return Impact.WOUNDED

func _sense() -> void:
	var eye := global_position+Y*_eye
	var tgt := player.lens.global_position
	var vec := (tgt-eye).normalized()
	var ray_ok := _clear(eye,tgt)
	_look = clampf(asin(clampf(vec.y,-1.,1.)),-.46,.54)
	var hidden := player.crouch>.61 and not player.lamp.enabled and player.velocity.length()<1.43
	var visual := ray_ok and (not hidden or distance<5.7 or age<1.75)
	var audible := not hidden and distance<(16.4 if player.sprinting else 6.63) and player.velocity.length()>.38
	seen = visual
	if visual or audible or _noise>0.:
		_last_seen = player.global_position
		lost = 0.
	_visible_to_player = ray_ok and -player.lens.global_basis.z.dot(-vec)>.69
	_near_lamp = lights.shelter(global_position)>=0
	var illuminated := player.lamp.reaches(pose.aim_at()) or player.lamp.reaches(global_position+Y*(_eye*.84))
	_cold = 1. if ray_ok and illuminated and distance<17.2 else 0.

func _turn(direction:Vector3) -> Vector3:
	# Keep a remembered side of the obstacle to avoid left/right oscillation.
	var base := global_position+Y*(.483 if animal else .713)
	var side := Y.cross(direction)*.253
	var sight := direction*minf(1.51,distance)
	if _clear(base,base+sight) and _clear(base+side,base+side+sight) and _clear(base-side,base-side+sight):
		return direction
	for angle:float in [.608,1.17,1.59,2.07]:
		for s:float in [_manoeuvre,-_manoeuvre]:
			var candidate := direction.rotated(Y,angle*s)
			var offset := Y.cross(candidate)*.246
			if _clear(base+offset,base+candidate*1.19+offset) and _clear(base-offset,base+candidate*1.19-offset):
				_manoeuvre = s
				return candidate
	return direction.rotated(Y,_manoeuvre*1.38)

func _move(vec:Vector3,pace:float,dt:float) -> void:
	var follow := 1.-exp(-dt*(31. if mode==Mode.RUSH else 10.8))
	velocity.x = lerpf(velocity.x,vec.x*pace,follow)
	velocity.z = lerpf(velocity.z,vec.z*pace,follow)
	if is_on_floor():
		velocity.y = -.124
	else:
		velocity.y = maxf(-16.,velocity.y-17.2*dt)
	var from := global_position
	move_and_slide()
	var stuck := global_position.distance_to(from)<.231*pace*dt
	_obstructed = _obstructed+dt if stuck and pace>1. else maxf(0.,_obstructed-dt*.58)

func _step() -> void:
	if distance>23. or phantom:
		return
	var inside := global_position.z<0 and absf(global_position.x)<7.51 and global_position.z> -18.
	var key := ("footstep_wood_" if inside else "footstep_mud_")+"%02d"%(floori(pose.phase/PI)%4+1)
	audio.at(key,global_position+Y*.14,-8.41 if animal else -5.33,"SFX",22.,1.24 if animal else .714,.065,3.1)

func _strike_test() -> void:
	if delivered or _safe or grace>0.:
		return
	var origin := global_position+Y*(_eye*.88)
	var target := player.lens.global_position
	var v := player.global_position-global_position
	v.y = 0.
	var reach := 1.46 if animal else 1.6
	if v.length()>reach or (v.length()>.443 and v.normalized().dot(_locked)<.32):
		return
	if not _clear(origin,target) or absf(player.global_position.y-global_position.y)>.95:
		return
	delivered = true
	strike.emit(self)

func tick(dt:float,safe:bool,grace_time:float) -> void:
	age += dt
	phase += dt
	_breath -= dt
	_noise = maxf(0.,_noise-dt)
	_next_check -= dt
	grace = grace_time
	_safe = safe
	var relative := player.global_position-global_position
	relative.y = 0.
	var chase := _last_seen-global_position
	chase.y = 0.
	distance = relative.length()
	var focus := relative.normalized()
	if _fell:
		var decay := clampf(phase/.73,0.,1.)
		pose.tick(dt,0.,0.,1.-decay,0.,decay,_look)
		if phase>.74:
			queue_free()
		return
	if _next_check<=0.:
		_next_check = .065 if distance<8. else .142
		_sense()
		if mode not in [Mode.RUSH,Mode.RECOIL]:
			_direction = _turn(chase.normalized()) if chase.length()>.1 else focus
	lost += dt
	var freeze := _cold>.5 and not animal
	if mode in [Mode.WATCH,Mode.TRACK,Mode.TELL]:
		held = clampf(held+(dt if freeze else -.51*dt),0.,3.12)
	_drink = move_toward(_drink,float(freeze),dt*6.4)
	pressure = maxf(.142,.31+.7*(1.-smoothstep(1.1,16.5,distance)))
	if mode in [Mode.TELL,Mode.RUSH]:
		pressure = 1.
	if lost>1.9:
		pressure *= 1.-smoothstep(1.9,6.51,lost)
	if _safe or mode==Mode.REPELLED:
		pressure *= .47
	if _breath<=0. and not phantom and mode==Mode.TRACK:
		_say(false)
		_breath = 3.33+fmod(age,1.77)
	if not phantom and mode!=Mode.REPELLED and (held>2.03 or _near_lamp or _safe):
		_change(Mode.REPELLED)
	if not phantom and (lost>7.25 or age>43. or distance>37. or global_position.y< -7. or _obstructed>3.38):
		retreated.emit(self)
		dissolve()
		return
	var pace := 0.
	var vec := _direction
	var wind := 0.
	var strike_f := 0.
	var recoil := 0.
	if phantom:
		_look_towards(focus,1.-exp(-dt*2.8))
		if _visible_to_player:
			_fade += dt
		if _fade>1.88 or age>5.96 or distance<3.35 or held>.513:
			audio.at("knock_deep",pose.aim_at(),-4.3,"House",22.,1.36,.04,6.)
			dissolve()
			return
		pose.tick(dt,0.,0.,0.,.967,0.,_look)
		return
	match mode:
		Mode.WATCH:
			_look_towards(focus,1.-exp(-dt*5.8))
			if phase>(.78 if animal else 1.283):
				_change(Mode.TRACK)
		Mode.TRACK:
			_look_towards(_direction,1.-exp(-dt*8.34))
			pace = 4.04 if animal else 2.78
			if distance>13.:
				pace += .42
			if not seen and lost>.96 and chase.length()<.69:
				pace = .04
			if freeze:
				pace = 0.
			elif seen and distance<(3.13 if animal else 2.28) and grace<.233:
				_look_towards(focus,1.)
				_change(Mode.TELL)
		Mode.TELL:
			var duration := .717 if animal else .868
			wind = smoothstep(0.,duration,phase)
			if wind<.63:
				_look_towards(focus,1.-exp(-dt*11.5))
			elif not _committed:
				_locked = global_basis.z
				_committed = true
			if freeze:
				_change(Mode.TRACK)
			elif phase>=duration:
				_change(Mode.RUSH)
		Mode.RUSH:
			var length := .336 if animal else .364
			strike_f = clampf(phase/length,0.,1.)
			vec = _locked
			pace = (8.91 if animal else 4.78) if distance>.59 and not delivered else 0.
			if strike_f>.16:
				_strike_test()
			if phase>=length:
				_change(Mode.REST)
		Mode.REST:
			pace = 1.17 if phase<.47 else 0.
			vec = -focus
			if phase>(1.77 if delivered else 1.19):
				_change(Mode.TRACK)
		Mode.RECOIL:
			pace = 3.67*(1.-smoothstep(0.,.355,phase))
			recoil = 1.-smoothstep(.014,.619,phase)
			if phase>.64:
				_change(Mode.TRACK)
		Mode.REPELLED:
			_away += dt
			pace = 2.94 if animal else 1.83
			vec = -focus
			_look_towards(focus,1.-exp(-dt*6.7))
			if _away>1.41:
				retreated.emit(self)
				dissolve()
				return
	_move(vec,pace,dt)
	if pose.tick(dt,wind,strike_f,recoil,_drink,0.,_look):
		_step()
