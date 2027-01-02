class_name Sidearm
extends Node3D
## Semi-automatic, seven cartridges. A single press schedules a single ray.
## The view model is on an independent visual layer. Hits originate at the
## crosshair, so pushing the artwork back from a wall never bypasses the wall.
signal report(at:Vector3)
signal message(en:String,pt:String)
signal changed
const SIZE := 7
const LOAD := 1.43
const ARMS := preload("res://scenes/Sidearm.tscn")
const FX := preload("res://scripts/NightFX.gd")
const MASK := 64
var player:LucasController
var sound:EstateAudio
var state:ActState
var field:Node3D
var rig:Node3D
var slide:Node3D
var mag:Node3D
var hand := LucasHands.new()
var torch := TorchHand.new()
var flash:OmniLight3D
var fill:OmniLight3D
var flare:MeshInstance3D
var tossing := false
var aim := 0.
var kick := 0.
var cooldown := 0.
var reloading := 0.
var hit_time := 0.
var lethal := false
var lift := 0.
var ready_to_use := false
var issued := 0
var shots := 0
var _ticket := ""
var _clock := 0.
var _flare_left := 0.
var _drew := false
var _sprint := 0.
var _warning := 0.
var _ejected := false
var _wall := 1.
var _swing := Vector2.ZERO
var _last := Vector2.ZERO
var _brass:Mesh
var _recovered := false

func install(actor:LucasController,case:ActState,audio:EstateAudio,world:Node3D) -> void:
	player = actor
	# Keep the flashlight out of the near-field artwork. Its origin sits
	# centimetres from the slide and would otherwise blow out the sights.
	player.lamp.light_cull_mask &= ~MASK
	state = case
	field = world
	sound = audio
	name = "HeldPistol"
	player.lens.add_child(self)
	rig = ARMS.instantiate()
	add_child(rig)
	for item:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
		item.layers = MASK
		item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		item.ignore_occlusion_culling = true
	slide = rig.get_node("Slide")
	mag = rig.get_node("Magazine")
	hand.mount(rig.get_node("Grip"))
	torch.attach(player)
	flash = OmniLight3D.new()
	flash.light_cull_mask &= ~MASK
	flash.light_color = Color("ffad59")
	flash.light_energy = 0.
	flash.omni_range = 5.7
	flash.position = Vector3(0,0,-.204)
	flash.light_volumetric_fog_energy = 1.6
	add_child(flash)
	flare = FX.halo(self,Vector3(0,0,-.195),.274,Color("ffae51"))
	flare.layers = MASK
	flare.hide()
	# A faint cool bounce makes the metal readable even between lanterns.
	fill = OmniLight3D.new()
	fill.light_color = Color("d7e7f0")
	fill.light_energy = .417
	fill.position = Vector3(-.155,.198,.127)
	fill.light_cull_mask = MASK
	fill.light_volumetric_fog_energy = 0.
	fill.omni_range = .77
	add_child(fill)
	var shell := CylinderMesh.new()
	shell.top_radius = .0045
	shell.bottom_radius = .0051
	shell.height = .021
	shell.radial_segments = 9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("da9954")
	mat.metallic = .732
	mat.roughness = .31
	shell.material = mat
	_brass = shell
	hide()

func drawn() -> bool:
	return state.has("pistol") and state.sidearm.drawn

func available() -> bool:
	return player.enabled and ready_to_use and not get_tree().paused

func acquire() -> void:
	if state.has("pistol"):
		return
	state.mark("pistol")
	state.sidearm.rounds = SIZE
	state.sidearm.reserve = mini(48,state.sidearm.reserve+SIZE)
	state.sidearm.drawn = true
	player.holding = true
	lift = 0.
	issued += 1
	_clack("rack",-4.)
	changed.emit()
	message.emit("1  Stow   ·   Right button to aim   ·   Left to fire   ·   R  Reload",
		"1  Guardar   ·   Botão direito para mirar   ·   Esquerdo para atirar   ·   R  Recarregar")

func refill(id:String) -> void:
	if state.has(id):
		return
	state.mark(id)
	state.sidearm.reserve = mini(48,state.sidearm.reserve+5)
	_clack("eject",-7.)
	if not state.has("pistol"):
		message.emit("Five cartridges. The warden kept his pistol by the stairs.",
			"Cinco cartuchos. O caseiro guardava a pistola junto à escada.")
	else:
		message.emit("Five cartridges. %d in reserve."%state.sidearm.reserve,
			"Cinco cartuchos. Restam %d na reserva."%state.sidearm.reserve)
	changed.emit()

func _clack(key:String,db:float,pitch:=1.) -> void:
	sound.at(key,player.lens.global_position,db,"SFX",7.,pitch,.047,.62)

func clear() -> void:
	_ticket = ""
	aim = 0.
	player.rig.shouldering = 0.
	reloading = 0.
	kick = 0.
	_flare_left = 0.
	flare.hide()
	flash.light_energy = 0.
	_last = Vector2(player.rotation.y,player.rig.pitch)
	_swing = Vector2.ZERO

func _unhandled_input(event:InputEvent) -> void:
	if not available() or not state.has("pistol") or tossing:
		return
	if event.is_action_pressed("wield"):
		_ticket = "wield"
	elif drawn() and event.is_action_pressed("reload"):
		_ticket = "reload"
	elif drawn() and event.is_action_pressed("fire"):
		if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED or ActState.practice:
			_ticket = "fire"

func _start_reload() -> void:
	if not drawn() or reloading>0. or state.sidearm.rounds==SIZE:
		return
	if state.sidearm.reserve<=0:
		_empty()
		return
	reloading = LOAD
	_ejected = false
	_recovered = false
	_clack("eject",-6.)

func _empty() -> void:
	if _warning<=0.:
		_clack("switch",-7.,.82)
		message.emit("Empty. Find a green pouch or run to a lit post.",
			"Sem munição. Procure uma bolsa com luz verde ou corra até um poste aceso.")
		_warning = 3.1

func _cycle(dt:float) -> void:
	var old := reloading
	reloading = maxf(0.,reloading-dt)
	if not _ejected and reloading<.74:
		_ejected = true
		_clack("rack",-6.)
	if not _recovered and reloading<.38:
		_recovered = true
		var cartridges := mini(SIZE-int(state.sidearm.rounds),int(state.sidearm.reserve))
		state.sidearm.rounds += cartridges
		state.sidearm.reserve -= cartridges
		changed.emit()
	if old>0. and reloading<=0.:
		cooldown = maxf(cooldown,.059)

func _eject() -> void:
	if DisplayServer.get_name()=="headless":
		return
	var brass := MeshInstance3D.new()
	brass.mesh = _brass
	brass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	field.add_child(brass)
	brass.global_position = to_global(Vector3(.025,.018,-.052))
	var destination := brass.position+player.lens.global_basis*Vector3(.46,.069,.179)
	var tween := brass.create_tween().set_parallel(true)
	tween.tween_property(brass,"position",destination,.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(brass,"rotation",Vector3(3.33,5.1,7.6),.24)
	tween.chain().tween_callback(brass.queue_free)

func fire() -> bool:
	if not drawn() or tossing or not available() or cooldown>0. or reloading>0. or lift<.8:
		return false
	if state.sidearm.rounds<1:
		if state.sidearm.reserve>0:
			_start_reload()
		else:
			_empty()
		return false
	state.sidearm.rounds -= 1
	shots += 1
	lethal = false
	hit_time = 0.
	cooldown = .312
	kick = 1.
	_flare_left = .052
	var beam := -player.lens.global_basis.z
	var start := player.lens.global_position
	var ray := PhysicsRayQueryParameters3D.create(start,start+beam*51.,9)
	ray.collide_with_areas = true
	ray.hit_from_inside = true
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	var reduced := player.lamp.reduced_flashes
	flash.light_energy = .65 if reduced else 13.41
	flare.visible = not reduced
	sound.at("report",start+beam*.205,-2.1,"SFX",49.,1.,.052,2.)
	player.rig.shake(.26 if aim>.5 else .36)
	_eject()
	FX.smoke(field,to_global(Vector3(0,0,-.197)))
	if not hit.is_empty():
		var target:Node = hit.collider
		var at:Vector3 = hit.position
		var owner_node:Node = target if target.has_method("struck_by") else target.get_parent()
		if target.has_meta("hunter"):
			owner_node = target.get_meta("hunter")
		if is_instance_valid(owner_node) and owner_node is EchoHunter:
			var result:EchoHunter.Impact = owner_node.struck_by(bool(target.get_meta("mask",false)),at,beam)
			if result!=EchoHunter.Impact.BLOCKED:
				lethal = result==EchoHunter.Impact.BROKEN
				hit_time = .273 if lethal else .17
		if hit_time==0. and not reduced:
			FX.burst(field,at-beam*.024)
	report.emit(start)
	changed.emit()
	return true

func tick(dt:float,free:bool) -> void:
	ready_to_use = free
	torch.tick(dt,free,not drawn() and lift<.35,state.indoors())
	if tossing:
		_ticket = ""
	player.holding = drawn()
	if not free:
		if visible or reloading>0. or _ticket!="":
			clear()
		lift = 0.
		hide()
		return
	_clock += dt
	_warning = maxf(0.,_warning-dt)
	cooldown = maxf(0.,cooldown-dt)
	hit_time = maxf(0.,hit_time-dt)
	_flare_left = maxf(0.,_flare_left-dt)
	if _flare_left<=0.:
		flash.light_energy = 0.
		flare.hide()
	kick = maxf(0.,kick-dt*4.6)
	if reloading>0.:
		_cycle(dt)
	if _ticket=="wield":
		state.sidearm.drawn = not drawn()
		player.holding = drawn()
		reloading = 0.
		_clack("eject",-9.,1.2 if drawn() else .8)
		changed.emit()
	elif _ticket=="reload":
		_start_reload()
	elif _ticket=="fire":
		fire()
	_ticket = ""
	lift = move_toward(lift,float(drawn()),dt*3.16)
	var sight := drawn() and not tossing and Input.is_action_pressed("aim") and reloading<=0. and lift>=.92
	aim = move_toward(aim,float(sight),dt*5.7)
	player.rig.shouldering = smoothstep(0.,1.,aim)
	visible = lift>0.
	if not visible:
		_drew = false
		return
	_pose(dt)

func _pose(dt:float) -> void:
	var a := player.rig.shouldering
	var stance := Vector2(player.rotation.y,player.rig.pitch)
	if not _drew:
		_last = stance
		_drew = true
	var delta := (stance-_last).limit_length(.138)
	_last = stance
	_swing = (_swing*exp(-dt*11.)+delta*.44).limit_length(.094)
	_sprint = move_toward(_sprint,float(player.sprinting),dt*5.)
	var sway := player.rig.motion_scale*(1.-a)
	var phase := player.rig.phase
	var move := player.rig.strength
	var load_f := 1.-reloading/LOAD
	var tilt := sin(load_f*PI)
	var rise := 1.-smoothstep(0.,1.,lift)
	var drop := smoothstep(.12,.41,load_f)*(1.-smoothstep(.49,.72,load_f))
	mag.position = Vector3(0,-.152,.037)*drop
	slide.position.z = maxf(.035*smoothstep(.75,.985,kick),.026 if state.sidearm.rounds==0 else 0.)
	hand.bend(smoothstep(.01,.78,kick))
	hand.weather(dt,state.indoors())
	var recoil := sin(PI*pow(kick,3.))*(.39+.61*player.rig.motion_scale)
	var offset := Vector3(.127,-.094,-.364).lerp(Vector3(0,-.029,-.359),a)
	offset += Vector3(sin(phase)*.009*move,cos(phase*2.)*.006*move+cos(_clock*1.62)*.002,0.)*sway
	offset += Vector3(-_swing.x*.18,-_swing.y*.071,0)*sway
	offset += Vector3(.019*tilt,-.18*rise-.076*tilt-.062*_sprint,.041*recoil+.055*tilt)
	var turns := Vector3(.027+.009*sin(phase*2.)*move*sway,.079,-.043)*(1.-a)
	turns += Vector3(.215*recoil-.16*_sprint-.87*rise+.369*tilt,.49*tilt+.29*_sprint,.436*tilt)
	turns += Vector3(-_swing.y,-_swing.x,-.68*_swing.x)*sway
	# Scale the entire model about the eye to preserve the composition at walls.
	var at := player.lens.global_position
	var tip := offset+Basis.from_euler(turns)*Vector3(0,0,-.224)
	var ray := PhysicsRayQueryParameters3D.create(at,player.lens.to_global(tip),1)
	var result := get_world_3d().direct_space_state.intersect_ray(ray)
	var safe:float = 1. if result.is_empty() else clampf(at.distance_to(result.position)/tip.length()*.92,.354,1.)
	_wall = minf(safe,move_toward(_wall,safe,dt*3.2))
	position = offset*_wall
	rotation = turns
	scale = Vector3.ONE*_wall
