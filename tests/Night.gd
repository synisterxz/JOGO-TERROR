extends "res://tests/ActI.gd"
## Deterministic combat regressions use real physics, captured input and ray hits.
## The separate playthrough and map tests retain their normal encounter pacing.
const U := Vector3.UP
const V := Vector3.BACK
const STAND := Vector3(-2.72,.04,42.07)
const FAR := Vector3(-2.72,.05,37.13)
var h:NightHunt
var gun:Sidearm
var c:ActState
var network:NightLights
var checks := 0

func check(ok:bool,label:String) -> void:
	super.check(ok,label)
	checks += 1

func click(which:MouseButton) -> void:
	for down in [true,false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = which
		ev.pressed = down
		root.push_input(ev,true)

func clear() -> void:
	h.clear_wave()
	h._by_noise = 0.
	h._pending = false
	h._silence = 0.
	h.grace = 0.
	h.wounds = 0
	h.damage = 0.
	h.bruised = 0.
	p.lamp.enabled = false
	p.lamp.charge = 1.
	p.lamp.reduced_flashes = true
	p.clear_input()
	p.rig.motion_scale = 0.
	await stand(STAND,FAR+U*1.75)
	await wait_ticks(8)

func music_test() -> void:
	var layers := [game.score.room,game.score.pursuit]
	for layer:AudioStreamPlayer in layers:
		var track := layer.stream
		check(layer.playing and layer.bus==&"Music" and track.loop,"in-game music "+layer.name)
		var voice := track.instantiate_playback()
		voice.start(track.get_length()-.052)
		var samples := voice.mix_audio(1.,7056)
		check(samples.size()==7056 and voice.is_playing() and voice.get_loop_count()==1,"repeating "+layer.name)
		voice.stop()
	check(absf(layers[0].stream.get_length()*2.-layers[1].stream.get_length()*3.)<.001,"phrases stay aligned")

func refuge_test() -> void:
	# Check the legacy lamps as well as the new ones. Require real floor,
	# standing headroom and a line of sight from at least one approach.
	var space := p.get_world_3d().direct_space_state
	var room := PhysicsShapeQueryParameters3D.new()
	room.shape = p.collider.shape
	room.collision_mask = 1
	var accessible := 0
	for index in network.pools.size():
		var lamp := network.pools[index]
		var approaches := 0
		for j in 16:
			var q := Vector3(lamp.x,0.,lamp.z)+V.rotated(U,j*TAU/16.)*lamp.w*.53
			q.y = network.height(q.x,q.z)
			var test := PhysicsRayQueryParameters3D.create(q+U*.43,q-U*.39,1)
			var floor_hit := space.intersect_ray(test)
			if floor_hit.is_empty() or floor_hit.normal.y<.8:
				continue
			var foot:Vector3 = floor_hit.position+U*.029
			room.transform = Transform3D(Basis.IDENTITY,foot+U*.93)
			if space.intersect_shape(room,1).is_empty() and network.shelter(foot)==index:
				approaches += 1
		check(approaches>0,"stand and recover below lamp %d %s"%[index,lamp])
		accessible += int(approaches>0)
	print("Reachable refuges | ",accessible," / ",network.pools.size())

func lamp_test() -> void:
	var storm := game.storm
	check(not storm.powered and storm.supply<.01,"supply begins off")
	for t in 3:
		check(storm._pools[t].light_energy>=11. and storm._halos[t].light_energy>=1.,"road lamp "+str(t))
		check(storm._filaments[t].emission_energy_multiplier>4.,"physical filament "+str(t))
	for cone in game.get_node("Roadside/OverheadLights").get_children():
		if cone is SpotLight3D:
			check(cone.light_energy>=19.,"old grid "+str(cone.name))
	check(network.pools.size()==43 and network.caches.size()==6,"43 refuges, six caches")
	var space := p.get_world_3d().direct_space_state
	var ok := 0
	var worst := 0.
	for j in network.base_positions.size():
		var pos := network.base_positions[j]
		var pole:Node3D = network.heads[j].get_parent()
		var forward := pole.global_basis.z
		var path := pos+forward*1.19
		path.y = network.height(path.x,path.z)+.04
		var scan := PhysicsRayQueryParameters3D.create(pos+U*.66,pos-U*1.18,1)
		var body:StaticBody3D = pole.get_node("Column/Solids")
		scan.exclude = [body.get_rid()]
		var hit := space.intersect_ray(scan)
		if hit.is_empty():
			check(false,"post not on terrain "+str(j))
		else:
			var deviation:float = absf(pos.y-hit.position.y)
			worst = maxf(worst,deviation)
			check(deviation<.154,"post "+str(j)+" off ground "+str(deviation)+" at "+str(pos))
		if network.shelter(path)>=0:
			ok += 1
		else:
			printerr("UNCOVERED ",j," ",path)
	check(ok==network.base_positions.size(),"protection below every trail post")
	print("Light network | grounded=",ok," worst deviation=",snappedf(worst,.001)," m")
	var energy := storm._pools[0].light_energy
	storm.powered = true
	await wait_ticks(64)
	check(storm.supply>.99 and storm._pools[0].light_energy>energy,"raised supply")
	storm.powered = false

func pistol_test() -> void:
	for id in ["book","gate","front","inside"]:
		c.mark(id)
	game._inside()
	h.transition(true)
	await stand(Vector3(.794,1.577,-2.493),game.targets.pistol.global_position)
	check(p.focus=="pistol","ray on the votive case")
	event(KEY_E)
	await wait_ticks(31)
	check(c.has("pistol") and gun.drawn() and gun.visible and p.holding,"picked up and drawn")
	check(c.sidearm.rounds==7 and c.sidearm.reserve==7 and gun.issued==1,"starting ammunition")
	game._use("pistol")
	check(gun.issued==1 and not game.lights.cabinet.get_node("Pistol").visible,"only one pistol")
	check(game.targets.pistol.collision_layer==0,"no ghost prompt")
	event(KEY_1)
	await wait_ticks(24)
	check(not gun.visible and not gun.drawn() and not p.holding,"stow and release")
	click(MOUSE_BUTTON_LEFT)
	await wait_ticks(3)
	check(gun.shots==0,"no shot in pocket")
	event(KEY_1)
	await wait_ticks(35)
	p.lamp.charge=.75
	var before := p.lamp.spares
	event(KEY_B)
	await wait_ticks(3)
	check(p.lamp.spares==before-1 and gun.reloading<=0.,"dedicated battery binding")
	game._outside()
	c.mark("unlatched")
	await clear()

func combat() -> void:
	var a := h.bring(FAR,false)
	await wait_ticks(9)
	check(a.life==3 and not h.safe and not a.phantom,"live watcher")
	check(a.is_on_floor() and a.global_position.y>-.052,"standing on terrain "+str(a.global_position))
	await stand(STAND,a.pose.aim_at())
	Input.action_press("aim")
	await wait_ticks(24)
	check(gun.aim>.9 and p.lens.fov<62.,"sights")
	click(MOUSE_BUTTON_LEFT)
	click(MOUSE_BUTTON_LEFT)
	await wait_ticks(2)
	Input.action_release("aim")
	check(gun.shots==1 and c.sidearm.rounds==6,"one round each cycle "+str(c.sidearm))
	check(gun.lethal and a.life<=0 and c.sidearm.banished==1,"mask hit "+str(a.life))
	check(game.score.intensity>.4,"music reacts")
	await wait_ticks(53)
	check(not h.hunting(),"shattered mask")
	var dog := h.bring(FAR,true)
	await stand(STAND,dog.global_position+U*.802)
	# The lateral aim keeps the muzzle out of the central mask.
	await stand(dog.position+Vector3(2.74,.023,-.21),dog.global_position+Vector3(0,.788,-.201))
	click(MOUSE_BUTTON_LEFT)
	await wait_ticks(4)
	check(gun.shots==2 and dog.life==1 and dog.mode==EchoHunter.Mode.RECOIL,"hound stagger "+str(dog.life))
	await wait_ticks(20)
	await stand(STAND,dog.pose.aim_at())
	click(MOUSE_BUTTON_LEFT)
	await wait_ticks(5)
	check(dog.life<=0,"finish hound")
	event(KEY_R)
	await wait_ticks(12)
	var rounds:int = c.sidearm.rounds
	check(gun.reloading>1.,"reload in progress")
	click(MOUSE_BUTTON_LEFT)
	await wait_ticks(2)
	check(rounds==c.sidearm.rounds,"no shot while reloading")
	await wait_ticks(84)
	check(c.sidearm.rounds==7 and c.sidearm.reserve==4,"rounds conserved "+str(c.sidearm))
	h.clear_wave()
	var old:int = c.sidearm.reserve
	for id:String in network.caches:
		game._use(id)
		game._use(id)
		check(c.has(id) and game.targets[id].collision_layer==0 and not network.caches[id].visible,
			"cache consumed "+id)
	check(c.sidearm.reserve==old+30,"cache pickups unique")
	game.hud.open("pause")
	var shots_before := gun.shots
	click(MOUSE_BUTTON_LEFT)
	await process_frame
	check(gun.shots==shots_before,"no combat in menus")
	game.hud.resume()
	await wait_ticks(6)

func test_defence() -> void:
	await clear()
	var a := h.bring(FAR,false)
	p.lamp.enabled = true
	p.lamp._brightness = 1.
	await stand(STAND,a.pose.aim_at())
	await wait_ticks(164)
	check(is_instance_valid(a) and a.held>1.9 and a.mode==EchoHunter.Mode.REPELLED,"beam repels")
	await wait_ticks(126)
	check(not h.hunting() and h.wounds==0,"survived without firing")
	# Direct approach to an amber lamp and health recovery in the pool.
	await clear()
	await stand(Vector3(-3.06,.023,46.13),FAR+U*.8)
	h.wounds = 1
	h.bring(FAR,true)
	await wait_ticks(169)
	check(h.safe and h.wounds==0 and not h.hunting(),"warm light evacuation")
	await clear()
	var before := gun.shots
	var hunter := h.bring(FAR,true)
	var tell := false
	for n in 264:
		await physics_frame
		if not is_instance_valid(hunter):
			break
		if hunter.mode==EchoHunter.Mode.TELL:
			tell = true
		if h.wounds>0:
			break
	check(tell and h.wounds==1,"hound telegraph followed by hit")
	await wait_ticks(22)
	check(h.wounds==1 and h.grace>0.,"hurt cooldown")
	for j in 530:
		await physics_frame
		if h.rewind>0.:
			break
	check(h.rewind>0. and not p.enabled and c.transient,"third strike knocks down")
	await wait_ticks(161)
	check(not c.transient and p.enabled and h.wounds==0 and p.is_on_floor(),"automatic recovery "+str(p.position))
	check(gun.shots==before and c.has("pistol") and c.has("unlatched"),"inventory and story survive")
	await clear()
	# A real closed gate keeps a shot and an attack apart.
	game._gate=0.
	game.gate_left.rotation.y=.11
	game.gate_right.rotation.y= -.11
	c.flags.erase("gate")
	var base := Vector3(-2.687,.018,63.448)
	var other := Vector3(-2.687,.018,62.041)
	await stand(base,other+U*.83)
	var blocked := h.bring(other,true)
	await wait_ticks(4)
	await stand(base,blocked.pose.aim_at())
	blocked._locked = V
	blocked._strike_test()
	check(h.wounds==0,"gate obstructs bite")
	check(not blocked.seen,"gate blocks vision")
	click(MOUSE_BUTTON_LEFT)
	await wait_ticks(4)
	check(blocked.life==2,"gate obstructs shot")
	check(not gun.lethal and gun.hit_time==0.,"no marker for a blocked shot")
	h.clear_wave()
	c.mark("gate")
	game.gate_left.rotation.y=1.468
	game.gate_right.rotation.y= -1.435
	game._gate=1.

func latch() -> void:
	await clear()
	check(not h.forceable("east") and not h.forceable("mail"),"noisy action keeps story gates")
	for k in ["helena","clock"]:
		c.mark(k)
	var point:Vector3 = Route.POINTS.chapel
	await stand(point,game.targets.chapel.global_position)
	check(p.focus=="chapel" and h.forceable("chapel"),"chapel latch")
	Input.action_press("force_latch")
	await wait_ticks(36)
	check(h.force_time>.34 and not c.has("chapel"),"partial hold")
	Input.action_release("force_latch")
	await wait_ticks(3)
	check(is_zero_approx(h.force_time) and not c.has("chapel"),"release cancels")
	Input.action_press("force_latch")
	await wait_ticks(97)
	Input.action_release("force_latch")
	check(c.has("chapel") and c.has("forced_chapel") and not paused and not desk.visible,"force quiet UI")
	check(c.inventory(true).has("chapel") and "chapel" in c.notes,"cord and written clue kept")
	await wait_ticks(94)
	check(h.hunting(),"noise attracts a hunter")

func _start() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	game = load("res://scenes/Exterior.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	p = game.player
	desk = game.hud.desk
	gun = game.gun
	h = game.hunt
	h._rng.seed = 214
	h.normal_spawns = false
	c = game.case
	network = game.lights
	game.storm._next = 999.
	game._intro = true
	await wait_ticks(12)
	music_test()
	refuge_test()
	event(KEY_M)
	await process_frame
	check(paused and desk.atlas._lights==network,"live map uses the world light anchors")
	event(KEY_ESCAPE)
	await wait_ticks(3)
	await lamp_test()
	await pistol_test()
	await combat()
	await test_defence()
	await latch()
	print("NIGHT TEST | ",checks," checks | ",gun.shots," shots | ",c.sidearm.banished," banished | ",bad," failures")
	await game.shutdown()
	quit(1 if bad else 0)
