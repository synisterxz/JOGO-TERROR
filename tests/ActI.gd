extends SceneTree
## Exercises real E events and RayCast3D at reachable points in the production
## scene. Travel between sites is skipped. Doors, sequence timers and the
## bathroom event advance in normal 60 Hz physics, independently of wall time.
const Route = preload("res://tests/Route.gd")
const Mechanisms = preload("res://tests/Mechanisms.gd")
var game: Act1Manager
var p: LucasController
var desk: Investigation
var bad := 0
var steps := 0
var slam_count := 0
var end_count := 0
var flash_frames := 0
var bird_count := 0

func _init() -> void:
	call_deferred("_start")

func check(ok: bool, label: String) -> void:
	if not ok:
		printerr("FAIL ",label)
		bad += 1

func wait_ticks(n: int) -> void:
	for i in n:
		await physics_frame

func event(key: Key) -> void:
	for down in [true,false]:
		var input := InputEventKey.new()
		input.physical_keycode = key
		input.keycode = key
		input.pressed = down
		root.push_input(input,true)

func stand(point: Vector3, toward: Vector3) -> void:
	p.enabled = false
	p.clear_input()
	p.position = point
	var aim := toward-point-Vector3.UP*1.646
	p.cinematic_pose(.016,atan2(-aim.x,-aim.z),atan2(aim.y,Vector2(aim.x,aim.z).length()))
	p.enabled = true
	await wait_ticks(3)

func interact(id: String, board := false, solved_id := "") -> void:
	if paused:
		game.hud.resume()
	var target: Area3D = game.targets[id]
	await stand(Route.POINTS[id],target.global_position)
	var found := p.inspect()
	check(found==id,"aim %s got %s, p=%s"%[id,found,p.position])
	if found!=id:
		return
	event(KEY_E)
	await wait_ticks(2)
	if board:
		check(paused and desk.visible and desk.puzzle!=null,"open "+id+" got "+desk.page)
		if desk.puzzle==null:
			if paused:
				game.hud.resume()
			return
		var control := desk.puzzle
		var valid := Mechanisms.operate(control)
		check(valid,id+" solution")
		event(KEY_ENTER)
		await process_frame
	if paused:
		event(KEY_ESCAPE)
		await process_frame
		if paused:
			check(false,"resume "+id)
			game.hud.resume()
	check(game.case.has(solved_id if solved_id!="" else id),"take "+id)
	if id in game.finds:
		check(not game.finds[id].visible,"item was picked up "+id)
	print("USED ",id," • ",game.case.goal())
	steps += 1

func archives(ids: Array) -> void:
	for key in ids:
		await interact(key,key in ActState.FIELD_WORK)
		game.hud.open("record",key)
		desk._act("restore")
		check(desk.puzzle!=null,"open archive "+key)
		if desk.puzzle:
			check(Mechanisms.operate(desk.puzzle),"restore tape "+key)
			desk._act("ok")
		check(key in game.case.restored,"restored "+key)
		check(desk.visible and desk.voice.playing,"replay "+key)
		game.hud.resume()

func doorway(enter: bool) -> void:
	if enter:
		await stand(Route.POINTS.front,game.DOOR)
		p.cinematic_pose(.016,0.,0.)
	else:
		await stand(Vector3(.0,1.575,-1.538),game.targets.front.global_position)
		check(p.inspect()=="front","can reach bolt from inside")
		event(KEY_E)
		await wait_ticks(66)
		check(game.case.has("unlatched") and game.front.rotation.y>1.54,"unbolt")
		p.cinematic_pose(.016,PI,0.)
	Input.action_press("forward")
	await wait_ticks(67 if enter else 77)
	Input.action_release("forward")
	await wait_ticks(112)
	check(game.case.indoors()==enter and game.locked==enter,"crossing %s %s"%[enter,p.position])
	check(game.house.active==enter and game.house.mirror.enabled==enter,"house effects")
	check(game.case.sheet_key()==("floor" if enter else "site"),"map follows the player")
	check(game.audio._zone==(EstateAudio.Space.HOUSE if enter else EstateAudio.Space.OUTSIDE),"room reverb")
	check(slam_count==1,"only one slam")
	print("THRESHOLD ",enter," at ",game.case.time_label()," after ",roundi(game.case.distance)," m, next ",game.case.marker())

func first_visit() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	game = load("res://scenes/Exterior.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	p = game.player
	for id in CaseFile.ARCHIVE + ["chapel","wash","stop"]:
		check(id in game.finds and game.finds[id].visible,"initial prop "+id)
	desk = game.hud.desk
	game.storm._next = 1200.
	game.door_slammed.connect(func(): slam_count += 1)
	game.act_finished.connect(func(): end_count += 1)
	await wait_ticks(6)
	check(game.audio.missing.is_empty(),"audio imports")
	check(p.is_on_floor(),"spawn")
	event(KEY_F)
	await wait_ticks(15)
	check(p.lamp.visible,"flashlight")
	event(KEY_M)
	await process_frame
	check(paused and desk.page=="map","map keyboard")
	event(KEY_TAB)
	await process_frame
	check(desk.page=="journal","journal keyboard")
	event(KEY_ESCAPE)
	await wait_ticks(3)
	check(not paused,"map closes")
	check(game.case.goal()=="book","lodge comes first")
	await interact("book")
	check(game.case.missing("gate")=="" and not game.case.has("mail"),"short route")
	await interact("gate",true)
	await wait_ticks(157)
	check(game.gate_left.rotation.y>1.4 and game.gate_right.rotation.y< -1.4,"swinging gate")
	await interact("front")
	await wait_ticks(64)
	check(game.front.rotation.y>1.54,"front open")
	await doorway(true)
	check(game.front.collision_layer==1 and p.position.z<-.44,"first door slam")
	check(game.ground(Vector3(-5,1.56,-12))=="tile","kitchen tile footstep")
	check(not game.case.has("radio") and not game.case.has("well"),"house before outdoor errands")
	for id in ["welcome","marks","clock","helena"]:
		await interact(id,id=="clock")
	check(game.case.marker()=="stairs" and game.case.goal()=="upstairs","route to landing")

func field_route() -> void:
	await doorway(false)
	check(game.get_node("Landscape").visible and game.get_node("Puddles").visible,"grounds shown")
	check(game.case.marker()=="chapel" and game.case.reachable_reel("bridge"),"field open")
	await archives(["bridge"])
	await interact("chapel",true)
	await archives(["cross"])
	await interact("trunk")
	await interact("radio",true)
	await interact("tree")
	await interact("wash",true)
	await interact("stop",true)
	for item in ["chapel","wash","stop"]:
		check(item in game.case.inventory(),"carry "+item)
	await archives(["beacon"])
	await interact("mail",true)
	await interact("shed")
	await wait_ticks(68)
	check(game.shed.rotation.y>1.65,"workshop")
	await interact("battery")
	await interact("schematic")
	await interact("fuel",true)
	await archives(["pier","school","mill","camp","station","rain","hive","glass","pump","wreck","kiln"])
	for key in ["east","north","west","ceramic","survey","generator"]:
		await interact(key,true)
	await wait_ticks(343)
	check(game.storm.supply>.99 and game.cut=="","generator insert")
	for bird in game._birds:
		if is_instance_valid(bird) and bird.flock in [3,4,7] and bird.airborne:
			bird_count += 1
	check(bird_count>=4,"birds")

func well_and_return(spares:=false) -> void:
	check(not game.estate.get_node("Winch").visible and not game.estate.get_node("Bucket").visible,"winch incomplete")
	await interact("well",true,"rig")
	check(game.estate.get_node("Winch").visible and game.estate.get_node("Bucket").visible,"assembled at well")
	for item in (["braid","bobbin","handle"] if spares else ["chapel","wash","stop"]):
		check(item not in game.case.inventory() and game.case.item_used(item),"mounted "+item)
	await interact("well",true)
	await wait_ticks(260)
	check(game._awaiting_look,"window armed")
	check(is_equal_approx(game.estate.get_node("WellRope").scale.y,.51),"wound rope")
	check(is_equal_approx(game.estate.get_node("Bucket").position.y,.724),"bucket raised")
	await stand(Route.POINTS.well,game.WINDOW)
	var window_ticks := 0
	for i in 190:
		await physics_frame
		if game.storm._appearance==game.storm.get_node("AtWindow"):
			window_ticks += 1
	check(window_ticks>=20 and window_ticks<=25,"window flash %d"%window_ticks)
	check(game.case.has("vista"),"window watched")
	check(game.case.marker()=="front","return with key")
	await doorway(true)
	check(game.case.has("unlatched") and game.front.rotation.y>1.52,"door stays passable")
	for id in ["album","hearth","album_wall","recipe","seating","office_key","sink","fridge","splice_print","pantry","tin","station_print","bill","typewriter","map","press","recorder","drawer","inventory","breaker"]:
		await interact(id,id in BenchPuzzle.STOPS)
	await wait_ticks(104)
	check(game.house.energy and game.house.video_noise!=null,"CRT starts on its own")
	await interact("tv",true)
	await stand(Vector3(4.511,1.568,-8.139),game.house.mirror.global_position)
	for i in 81:
		await physics_frame
		if game.house.mirror.apparition:
			flash_frames += 1
	check(flash_frames==30,"mirror duration = %d"%flash_frames)
	check(game.house.mirror_phase==3 and not game.case.has("turned"),"holding before turn")
	p.cinematic_pose(.017,PI*.5,0.)
	await wait_ticks(5)
	check(game.case.has("turned") and is_instance_valid(game.house.footfalls),"upstairs cue")
	await wait_ticks(562)
	check(game.finished and paused and game.hud.book.page=="ending" and end_count==1,"end card")
	check(game.hud.book.chapter_times!="" and game.case.elapsed>game.case.threshold_time and game.case.threshold_time>game.case.gate_time,"three chapter times")
	print(game.case.chapters())
	if spares:
		check(not game.case.has("generator") and not game.case.has("chapel") and not game.case.has("stop"),"fieldwork optional")
		check(game.case.has("end") and game.case.spare_winch() and game.case.item_used("reserve"),"spare winch ending")
	else:
		check(game.case.restored.size()==14,"full collection")
	check(game.case.has("chair"),"chair drag")
	game.hud.resume()

func _start() -> void:
	await first_visit()
	await field_route()
	await well_and_return()
	print("ACT I TEST • ", roundi(game.case.distance)," m • ",game.case.time_label()," • ",steps," interactions • ",flash_frames," mirror ticks • ",bird_count," crows • ",bad," failures")
	await game.shutdown()
	quit(1 if bad else 0)
