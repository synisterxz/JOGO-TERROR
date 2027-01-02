extends "res://tests/Traversal.gd"
## Exercise the concealed rooms, both stairs and the new chain
## with actual walking, a collision capsule and the production E ray.
const BASE := Vector3(0,1.59,-1.66)
const STOPS := {
	"upstairs":Vector3(0.,4.92,-8.711),
	"mobile":Vector3(4.55,4.92,-2.42),
	"aria":Vector3(-8.31,4.92,-8.67),
	"archive":Vector3(0.,4.92,-12.16),
	"braid":Vector3(-2.59,4.92,-15.20),
	"cases_exit":Vector3(3.24,4.92,-15.55),
	"bobbin":Vector3(11.24,4.92,-14.662),
	"emulsion":Vector3(-10.31,4.92,-11.46),
	"handle":Vector3(-11.18,4.92,-14.58),
	"red_exit":Vector3(-8.21,4.92,-15.41),
	"service_gate":Vector3(8.59,4.92,-7.77),
	"reserve":Vector3(8.36,1.57,-8.76),
	"perch":Vector3(-9.21,1.57,-8.68)
}
var nav := ManorPath.new(false)
var travelled := 0
var visited := 0
var state:ActState

func prepare() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	seed(132)
	game = load("res://scenes/Exterior.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	p = game.player
	desk = game.hud.desk
	state = game.case
	game.hunt.normal_spawns = false
	game.storm._next = 9999.
	game._intro = true
	p.rig.motion_scale = 0.
	for key in ActState.ROUTE:
		state.mark(key)
		if key=="helena":
			break
	p.position = BASE
	game._inside()
	await survey_house()

func survey_house() -> void:
	game.manor.opened.connect(nav.door_opened)
	await wait_ticks(6)
	var start := Time.get_ticks_usec()
	nav.prepare(p.get_world_3d(),999)
	print("SAMPLE ",nav.graph.get_point_count()," points ",(Time.get_ticks_usec()-start)*.001," ms | levels ",nav._stairs.size())
	for i in nav._stairs.size():
		var id := nav._stairs[i]
		check(nav.graph.get_point_connections(id).size()==2,"ramp "+str(i))
	check(nav.route(p.get_world_3d(),BASE,STOPS.mobile).is_empty(),"cannot pass landing grate")
	check(not nav.route(p.get_world_3d(),BASE,STOPS.upstairs).is_empty(),"main landing accessible")
	check(state.marker()=="stairs" and state.goal()=="upstairs","Helena leads upstairs")

func walk(to:Vector3,via_service:=false) -> bool:
	var path := nav.route(p.get_world_3d(),p.position,to)
	if path.is_empty() or path[-1].distance_to(to)>.67:
		printerr("NO PATH ",p.position," to ",to," nearest ",path[-1] if path.size()>0 else Vector3.INF)
		return false
	if via_service:
		var crossed := false
		for point in path:
			if point.x>10.3 and point.z< -9.:
				crossed = true
		check(crossed,"shortest path uses service stair")
	var prev := p.position
	for spot in path:
		var stalled := 0
		var closest := INF
		while true:
			var delta := spot-p.position
			delta.y = 0.
			var distance := delta.length()
			if distance<(.088 if spot==path[-1] else .148):
				break
			p.rotation.y = atan2(-delta.x,-delta.z)
			p.target_yaw = p.rotation.y
			Input.action_press("forward",clampf(distance*2.59,.54,1.))
			if distance<closest-.002:
				closest = distance
				stalled = 0
			travelled += 1
			stalled += 1
			if stalled>52 or paused or p.position.y<1.43 or p.position.distance_to(prev)>.164:
				printerr("STUCK ",p.position," heading for ",spot," toward ",to)
				Input.action_release("forward")
				return false
			prev = p.position
			await physics_frame
	Input.action_release("forward")
	await wait_ticks(14)
	return p.position.distance_to(to)<.642 and p.is_on_floor()

func use_at(key:String) -> bool:
	var ok := await walk(STOPS[key],key=="reserve")
	if not ok:
		check(false,"walk to "+key)
		return false
	var delta:Vector3 = game.targets[key].global_position - p.lens.global_position
	p.target_yaw = atan2(-delta.x,-delta.z)
	p.target_pitch = atan2(delta.y,Vector2(delta.x,delta.z).length())
	await wait_ticks(23)
	if p.inspect()!=key:
		check(false,"ray at "+key+" instead hit "+p.inspect()+" from "+str(p.position))
		return false
	print(key," ",p.position," / ",state.goal()," / ",state.marker()," / ",state.sheet_key())
	if key in ActState.HOUSE:
		check(state.goal()==key,"goal "+key)
	if key in ActState.ATTIC:
		check(state.upper,"upper floor "+key)
	if key=="perch":
		game.hunt.wounds = 2
	event(KEY_E)
	await wait_ticks(2)
	if key in CaseFile.RECORDS:
		check(paused and desk.page=="record","document "+key)
	if paused:
		event(KEY_ESCAPE)
		await wait_ticks(4)
	if key=="perch":
		check(game.hunt.wounds==0,"restored by the bird")
	else:
		check(state.has(key) and game.targets[key].collision_layer==0,"claimed "+key)
	if key in ManorWings.ACCESS:
		await wait_ticks(94)
		check(game.manor.sliding.is_empty(),"cleared "+key)
		if key=="upstairs":
			check(nav.route(p.get_world_3d(),p.position,STOPS.braid).is_empty(),"bookcase closed")
			check(nav.route(p.get_world_3d(),p.position,STOPS.handle).is_empty(),"wardrobe closed")
	visited += 1
	return true

func walk_house() -> void:
	for key in ["upstairs","mobile","aria","archive","braid","cases_exit","bobbin","emulsion","handle","red_exit","service_gate","reserve","perch"]:
		if not await use_at(key):
			break
	if visited==13:
		check(state.spare_winch() and state.missing("rig")=="","spares fit winch")
		check(state.goal()=="rig" and state.marker()=="exit_house","quick well trip")
		check(await walk(BASE),"walk out from garden")

func _start() -> void:
	await prepare()
	await walk_house()
	if visited==13:
		state.set_indoors(false)
		check(state.goal()=="rig" and state.marker()=="well","well direction")
		state.mark("rig")
		check(state.goal()=="well" and state.item_used("braid"),"wind crank")
		state.mark("well")
		state.mark("vista")
		check(state.goal()=="album" and state.marker()=="front","back into house")
		check(not state.has("chapel") and not state.has("generator"),"no automatic field solutions")
	print("HOUSE ROUTE | ",visited," interactions | ",travelled," ticks on foot | ",roundi(state.distance)," m | ",bad," failures")
	await game.shutdown()
	quit(1 if bad else 0)
