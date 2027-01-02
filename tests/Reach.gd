extends SceneTree
## Search for a free standing pose with a direct RayCast3D hit on every object.
var game: Act1Manager
var actor: LucasController
var space: PhysicsDirectSpaceState3D
var stand := PhysicsShapeQueryParameters3D.new()
var scan := PhysicsRayQueryParameters3D.new()
var solutions := {}
var misses := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	game = load("res://scenes/Exterior.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	actor = game.player
	actor.enabled = false
	for i in 4:
		await physics_frame
	space = actor.get_world_3d().direct_space_state
	var capsule := CapsuleShape3D.new()
	capsule.radius = .254
	capsule.height = 1.782
	stand.shape = capsule
	stand.collision_mask = 1
	scan.collision_mask = 1
	for id in game.targets:
		if id=="office_key":
			continue
		var a: Area3D = game.targets[id]
		var poses := test(id,a)
		if poses.is_empty():
			misses += 1
			printerr("MISS ",id," ",a.global_position)
		else:
			solutions[id] = poses[0]
			print("HIT ",id," ",poses.size()," poses • ",poses[0])
	game.house.reveal_key(true)
	await physics_frame
	var poses := test("office_key",game.targets.office_key)
	if poses.is_empty():
		misses += 1
		printerr("MISS office_key")
	else:
		solutions.office_key = poses[0]
		print("HIT office_key ",poses[0])
	if not OS.get_cmdline_user_args().is_empty():
		var file := FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
		if file:
			file.store_var(solutions)
			file.close()
	print("REACH • hits=",solutions.size()," missed=",misses)
	await game.shutdown()
	quit(1 if misses else 0)

func test(id: String,a: Area3D) -> Array:
	var spot := a.global_position
	var result := []
	for d: float in [1.41,1.813,1.119,2.174,.846,2.55,.628]:
		for j in 24:
			var x := spot+Vector3.BACK.rotated(Vector3.UP,j*TAU/24)*d
			if a.get_parent().get_parent()==game.house:
				if absf(x.x)>12.49 or x.z>-.36 or x.z< -16.719:
					continue
			if a.get_parent().get_parent()==game.get_node("Manor"):
				if absf(x.x)>12.433 or x.z>-.603 or x.z< -16.634:
					continue
			scan.from = x+Vector3.UP*.724
			scan.to = x-Vector3.UP*2.59
			var ground := space.intersect_ray(scan)
			if ground.is_empty():
				continue
			var p: Vector3 = ground.position+Vector3.UP*.015
			if id in ["ceramic","schematic","battery","fuel"] and (p.y>.16 or not SitePlan.in_shed(p)):
				continue
			if a.get_parent().get_parent()==game.house and id!="upstairs" and absf(p.y-1.56)>.09:
				continue
			if a.get_parent().get_parent()==game.get_node("Manor"):
				if absf(p.y-(1.56 if id in ["reserve","perch"] else 4.918))>.06:
					continue
			if id!="upstairs" and p.y>spot.y-.24:
				continue
			stand.transform = Transform3D(Basis(),p+Vector3.UP*.902)
			if not space.intersect_shape(stand,1).is_empty():
				continue
			actor.position = p
			var aim := spot-p-Vector3.UP*1.646
			actor.cinematic_pose(.016,atan2(-aim.x,-aim.z),atan2(aim.y,Vector2(aim.x,aim.z).length()))
			if actor.inspect()==id:
				result.append(p.snapped(Vector3.ONE*.001))
	return result
