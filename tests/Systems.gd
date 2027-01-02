extends "res://tests/ActI.gd"
## Movement barriers, physical controls and time-dependent effects at 60 Hz.
var elapsed_ticks := 0
var heard := -1
var count := 0

func check(ok: bool, label: String) -> void:
	count += 1
	super.check(ok,label)

func walk(ticks: int) -> void:
	Input.action_press("forward")
	await wait_ticks(ticks)
	Input.action_release("forward")
	await wait_ticks(9)

func push_door(id: String, origin: Vector3, limit: float, floor_height: float, ticks := 88) -> void:
	var door: Area3D = game.targets[id]
	await stand(origin,door.global_position)
	p.cinematic_pose(.016,0.,0.)
	await walk(ticks)
	print("STOP ",id," ",p.position," / ",door.global_position)
	check(absf(p.position.y-floor_height)<.075 and p.is_on_floor(),id+" floor")
	check(p.position.z>limit and p.position.z<limit+.78,id+" blocked")
	await stand(Route.POINTS[id],door.global_position)
	check(p.inspect()==id,id+" accessible")
	if id=="shed":
		return
	event(KEY_E)
	await wait_ticks(5)
	check(not paused and game.cut=="" and not game.case.has(id),id+" stays locked")
	if id in game.CLOSED:
		check(game.hud.overlay.key==game.CLOSED[id],id+" inscription")

func _start() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	game = load("res://scenes/Exterior.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	p = game.player
	game.storm._next = 600.
	var before := root.scaling_3d_scale
	var aa := root.msaa_3d
	var quality:bool = GameOptions.values.reflections
	for automatic:bool in [false,true]:
		GameOptions.values.lod = automatic
		game.hud.preferences_changed.emit()
		for view:Viewport in [root,game.house.mirror.projection,game.water._views[0],game.water._views[1]]:
			check(is_equal_approx(view.mesh_lod_threshold,float(automatic)),"LOD preference for "+str(view.name))
		check(root.scaling_3d_scale==before and aa==root.msaa_3d and quality==game.water.planar,"native resolution and reflections")
	await wait_ticks(6)
	game.storm.thunder_arrived.connect(func(dist: float):
		if is_equal_approx(dist,343.):
			heard = elapsed_ticks)
	game.storm.strike(343.,0)
	for i in range(1,68):
		elapsed_ticks = i
		await physics_frame
	check(heard>=59 and heard<=62,"thunder at 343 m took %d ticks"%heard)
	check(game.storm._glass_time>0. and p.threat>0.3,"thunder shake")
	Input.action_press("crouch")
	await wait_ticks(23)
	check(p.crouch>.99 and p.collider.shape.height<1.2,"crouch")
	Input.action_release("crouch")
	await wait_ticks(23)
	check(p.crouch<.01 and p.collider.shape.height>1.77,"stand")
	var bird := game.get_node("Perches/Gate") as StormCrow
	await stand(Vector3(.14,.02,72.71),bird.global_position+Vector3.UP*.2)
	await wait_ticks(33)
	check(not bird.alerted and not p.lamp.visible,"distance")
	event(KEY_F)
	# The random interference pulse can coincide with tick 48. Check
	# that the beam came on and the bird responded within the interval.
	var beam := false
	for i in 48:
		await physics_frame
		beam = beam or p.lamp.visible
	check(p.lamp.enabled and beam and bird.airborne,"lamp crows")
	check(game.get_node("Perches/Post").airborne and game.get_node("Perches/Iron").airborne,"flock")
	event(KEY_F)
	await wait_ticks(21)
	p.lamp.charge = 0.
	p.lamp.spares = 0
	event(KEY_R)
	await wait_ticks(36)
	check(is_equal_approx(p.lamp.charge,.12),"dynamo")
	event(KEY_F)
	beam = false
	for i in 18:
		await physics_frame
		beam = beam or p.lamp.visible
	check(p.lamp.enabled and beam,"recovered torch")
	event(KEY_F)
	await wait_ticks(18)
	await push_door("gate",Vector3(-2.184,.02,65.5),62.92,0.)
	await push_door("shed",Route.POINTS.shed,9.065,0.)
	await push_door("front",Route.POINTS.front,-.11,1.56)
	await stand(Vector3(-.93,.02,22.56),game.get_node("Perches/Wire").global_position)
	await wait_ticks(32)
	check(game.get_node("Perches/Wire").airborne,"proximity alarm")
	await stand(Route.POINTS.book,game.targets.book.global_position)
	check(game.audio._zone==EstateAudio.Space.CABIN,"booth")
	await stand(Route.POINTS.well,game.targets.well.global_position)
	check(game.audio._zone==EstateAudio.Space.OUTSIDE,"outside")
	for id in ActState.ROUTE:
		game.case.mark(id)
		if id=="inside":
			break
	game._inside()
	await push_door("upstairs",Vector3(0,1.58,-2.137),-9.63,4.92,289)
	await push_door("basement",Route.POINTS.basement,-16.725,1.56)
	await push_door("back",Vector3(-3.429,1.58,-15.51),-16.783,1.56)
	check(game.audio._zone==EstateAudio.Space.HOUSE,"inside")
	print("SYSTEMS TEST • ",count," checks • ",heard," thunder ticks • ",bad," failures")
	await game.shutdown()
	quit(1 if bad else 0)
