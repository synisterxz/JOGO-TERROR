class_name TokenFlight
extends RefCounted
## A single coin returns to Lucas's pocket. The preview and real throw use
## the same ballistic integrator, first surface and time step.
signal landed(point:Vector3)
const HAND := preload("res://scenes/TossHand.tscn")
const TOKEN := preload("res://scenes/Token.tscn")
const DUST := preload("res://scripts/NightFX.gd")
const FALL := Vector3(0,-15.4,0)
const STEP := 1./60.
const WAIT := 7.
var actor:LucasController
var sound:EstateAudio
var coin:Node3D
var glint:MeshInstance3D
var glove:Node3D
var grip:Node3D
var _thumb:Node3D
var _index:Node3D
var _lift := 0.
var _snap := 0.
var _wall := 1.
var _clock := 0.
var aim := false
var held := 0.
var cooldown := 0.
var show_time := 0.
var flying := false
var point := Vector3.ZERO
var velocity := Vector3.ZERO
var prediction := Vector3.INF
var normal := Vector3.ZERO
var path := PackedVector3Array()
var landed_at := Vector3.INF
var pulse := 0.
var count := 0
var bounced := 0
var pitched := 0.
var _debt := 0.
var _block := true
var _tap := false
var jammed := 0.
var thrown := false
var _light:OmniLight3D
var _ray := PhysicsRayQueryParameters3D.new()

func install(parent:Node3D,player:LucasController,audio:EstateAudio) -> void:
	actor = player
	sound = audio
	coin = TOKEN.instantiate()
	parent.add_child(coin)
	coin.hide()
	glint = DUST.halo(coin,Vector3.ZERO,.314,Color("f3c166"))
	_light = OmniLight3D.new()
	_light.light_color = Color("f9bc62")
	_light.omni_range = .83
	_light.light_volumetric_fog_energy = .19
	_light.light_energy = .09
	coin.add_child(_light)
	_ray.collision_mask = 1
	_ray.hit_from_inside = true
	glove = HAND.instantiate()
	actor.lens.add_child(glove)
	_thumb = glove.get_node("Palm/Thumb")
	_index = glove.get_node("Palm/Index")
	grip = TOKEN.instantiate()
	glove.add_child(grip)
	for item:MeshInstance3D in glove.find_children("*","MeshInstance3D",true,false):
		item.layers = Sidearm.MASK
		item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		item.ignore_occlusion_culling = true
	var fill := OmniLight3D.new()
	fill.light_color = Color("fee2b7")
	fill.light_cull_mask = Sidearm.MASK
	fill.light_volumetric_fog_energy = 0.
	fill.light_energy = .64
	fill.position = Vector3(.103,.123,.139)
	fill.omni_range = .51
	glove.add_child(fill)
	glove.hide()

func queue_toss() -> void:
	# A press and release can arrive between two physics ticks.
	if not _block and not flying and cooldown<=0.:
		_tap = true

func cancel() -> void:
	_tap = false
	aim = false
	held = 0.
	path.clear()
	prediction = Vector3.INF
	_block = Input.is_action_pressed("toss")

func recall(keep_time:=false) -> void:
	cancel()
	flying = false
	if not keep_time:
		cooldown = 0.
	jammed = 0.
	landed_at = Vector3.INF
	pulse = 0.
	coin.hide()
	glove.hide()
	_lift = 0.
	_snap = 0.
	_debt = 0.

func _cast(a:Vector3,b:Vector3) -> Dictionary:
	_ray.from = a
	_ray.to = b
	return actor.get_world_3d().direct_space_state.intersect_ray(_ray)

func _toss() -> Vector3:
	var power := smoothstep(.03,.71,held)
	var forward := -actor.lens.global_basis.z
	return forward*lerpf(7.95,13.7,power)+Vector3.UP*lerpf(2.06,2.96,power)

func _preview() -> void:
	var p := actor.lens.global_position
	var v := _toss()
	path.clear()
	prediction = Vector3.INF
	for i in 144:
		var next := p+v*STEP+FALL*(.5*STEP*STEP)
		var contact := _cast(p,next)
		if not contact.is_empty():
			prediction = contact.position
			path.append(prediction)
			break
		p = next
		v += FALL*STEP
		if i>=2 and i%4==2:
			path.append(p)

func launch() -> bool:
	if flying or cooldown>0. or not is_instance_valid(actor) or not actor.enabled:
		return false
	point = actor.lens.global_position
	velocity = _toss()
	if not _cast(point,point+velocity.normalized()*.34).is_empty():
		show_time = 1.
		jammed = 1.
		return false
	flying = true
	thrown = true
	_snap = 1.
	jammed = 0.
	landed_at = Vector3.INF
	cooldown = WAIT
	show_time = WAIT+.6
	count += 1
	bounced = 0
	pitched = 0.
	_debt = 0.
	coin.global_position = point
	coin.scale = Vector3.ONE
	coin.hide()
	_light.light_energy = .07
	sound.at("token_flick",point,-5.6,"SFX",5.,1.,.04,.92)
	return true

func _contact(hit:Dictionary) -> void:
	normal = hit.normal
	if normal.length_squared()<.9:
		normal = -velocity.normalized()
	point = hit.position+normal*.022
	var speed := velocity.length()
	if bounced==0:
		landed_at = hit.position
		pulse = 1.
		landed.emit(landed_at)
		sound.at("token_land",point,-1.6,"SFX",31.,.88,.04,7.4)
		if not actor.lamp.reduced_flashes:
			DUST.burst(coin.get_parent(),point,false,false)
	elif speed>1.2 and bounced<4:
		sound.at("token_skip",point,-6.-bounced*1.55,"SFX",17.,1.12,.14,4.1)
	bounced += 1
	velocity = velocity.bounce(normal)*.4
	if bounced>=6 or (normal.y>.62 and velocity.length()<1.05):
		flying = false
		velocity = Vector3.ZERO
		if normal.y>.62:
			coin.global_basis = Basis(Quaternion(Vector3.BACK,normal))
			point -= normal*.018

func _advance(dt:float) -> void:
	_debt += dt
	while flying and _debt+1e-7>=STEP:
		_debt -= STEP
		pitched += STEP
		var next := point+velocity*STEP+FALL*(.5*STEP*STEP)
		var contact := _cast(point,next)
		velocity += FALL*STEP
		coin.rotate_x(STEP*25.27)
		coin.rotate_y(STEP*9.42)
		if contact.is_empty():
			point = next
		else:
			_contact(contact)
		coin.global_position = point
		coin.visible = pitched>.035
		if pitched>4.5 or point.y< -11.:
			flying = false
			coin.hide()

func _controls(dt:float,can_toss:bool,busy:bool) -> void:
	thrown = false
	jammed = maxf(0.,jammed-dt)
	show_time = maxf(0.,show_time-dt)
	cooldown = maxf(0.,cooldown-dt)
	pulse = maxf(0.,pulse-dt*1.72)
	if flying:
		_advance(dt)
	if coin.visible:
		_light.light_energy = .091+pulse*(.09 if actor.lamp.reduced_flashes else .84)
		coin.scale = Vector3.ONE*maxf(.001,smoothstep(.1,.41,cooldown))
		if cooldown<=.1:
			coin.hide()
	if not can_toss or busy or cooldown>0.:
		cancel()
		return
	if not Input.is_action_pressed("toss"):
		_block = false
		if aim or _tap:
			launch()
			cancel()
		return
	if _block:
		return
	_tap = false
	aim = true
	held = minf(.72,held+dt)
	show_time = 2.
	_preview()

func _pose(dt:float) -> void:
	_clock += dt
	var animate := actor.rig.motion_scale
	_snap = move_toward(_snap,0.,dt*2.66)
	_lift = move_toward(_lift,1. if aim else 0.,dt*(5.81 if aim else 3.73))
	if _lift<=.001 and _snap<=.001:
		glove.hide()
		return
	var flick := sin(PI*pow(_snap,2.))*(.41+animate*.59)
	var spread := smoothstep(.019,.76,_snap)
	var raised := smoothstep(0.,1.,_lift)
	var power := smoothstep(0.,.7,held)
	var lift := maxf(raised,flick)
	var offset := Vector3(-.115,-.063,-.302)
	offset += Vector3(-.024,-.225,.021)*(1.-lift)
	offset += Vector3(.038,.036,-.106)*flick
	offset += Vector3(-.012,-.005,.019)*power*animate
	offset += Vector3(.0028*sin(_clock*2.6),.002*cos(_clock*1.71),0.)*animate
	var walk := actor.rig.strength*animate
	offset += Vector3(.007*cos(actor.rig.phase),.005*sin(actor.rig.phase*2.),0.)*walk
	var turns := Vector3(-.135+.057*power,.28,-.12)
	turns += Vector3(.316,-.22,-.451)*flick
	turns.x -= .41*(1.-lift)
	var eye := actor.lens.global_position
	var end := offset+Basis.from_euler(turns)*Vector3(-.056,.017,-.073)
	var hit := _cast(eye,actor.lens.to_global(end))
	var safe := 1. if hit.is_empty() else clampf(eye.distance_to(hit.position)/end.length()*.88,.342,1.)
	_wall = minf(safe,move_toward(_wall,safe,dt*3.7))
	glove.position = offset*_wall
	glove.rotation = turns
	glove.scale = Vector3.ONE*_wall
	_thumb.rotation = Vector3(.24,-.62,-.28)*spread
	_index.rotation = Vector3(-.54,.37,.29)*spread
	grip.visible = aim
	glove.show()

func tick(dt:float,can_toss:bool,busy:bool) -> void:
	_controls(dt,can_toss,busy)
	if not can_toss:
		glove.hide()
		_lift = 0.
		_snap = 0.
	elif aim or glove.visible or _snap>0.:
		_pose(dt)
