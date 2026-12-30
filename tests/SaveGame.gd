extends "res://tests/ActI.gd"
## Use a new, isolated folder. This test never reads or replaces a real save.
var checks := 0
var packed: PackedScene

func check(ok: bool,label: String) -> void:
	super.check(ok,label)
	checks += 1

func fresh(restore: bool) -> void:
	if is_instance_valid(game):
		await game.shutdown()
		game.queue_free()
		await process_frame
		await process_frame
	ActState.load_on_start = restore
	game = packed.instantiate()
	root.add_child(game)
	current_scene = game
	p = game.player
	desk = game.hud.desk
	game.storm._next = 60000.
	await wait_ticks(15)
	check(p.is_on_floor(),"feet on ground "+str(p.position))

func arrive(id: String) -> void:
	var position: Vector3 = Route.POINTS[id]
	var aim: Vector3 = game.targets[id].global_position
	await stand(position,aim)
	await wait_ticks(5)
	game.checkpoint()
	check(game.case.saved,"checkpoint "+id)

func _start() -> void:
	GameOptions.loaded = true
	ActState.practice = false
	ActState.folder = "user://act-test-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(ActState.folder)!=OK:
		printerr("FAIL create profile")
		quit(1)
		return
	packed = load("res://scenes/Exterior.tscn")
	check(not ActState.exists(),"empty profile")
	await fresh(false)
	var state := game.case
	state.mark("trunk")
	state.mark("school")
	state.pinned = "bridge"
	state.restored.school = true
	state.elapsed = 2064.25
	state.distance = 938.8
	p.lamp.charge = .47
	p.lamp.spares = 2
	p.lamp.enabled = true
	game.hud.open("puzzle","radio")
	desk._act("v0")
	desk._act("v2",-1)
	desk._act("hint")
	game.hud.resume()
	await arrive("book")
	check(ActState.exists(),"file at lodge")
	await fresh(true)
	check(game.case.has("trunk") and game.case.restored.has("school"),"notes restored")
	check(not game.printed.envelope.visible,"picked-up envelope")
	check(not game.finds.school.visible and game.finds.pump.visible,"collected and untouched props")
	check(game.hud.overlay.found_time==0.,"no pickup notification on load")
	check(game.case.pinned=="bridge" and game.case.goal()=="bridge","marked reel")
	game.case.mark("bridge")
	check(game.case.pinned=="" and game.case.goal()=="book","resume story")
	check(game.case.elapsed>2064. and game.case.distance>938.,"statistics")
	check(p.lamp.enabled and absf(p.lamp.charge-.47)<.003 and p.lamp.spares==2,"flashlight")
	check(p.position.distance_to(Route.POINTS.book)<.08,"spawn at lodge")
	check(game.audio._zone==EstateAudio.Space.CABIN,"room")
	game.hud.open("puzzle","radio")
	check(desk.puzzle.digits==[9,9,2] and desk.puzzle.help==1 and desk.puzzle.moves==2,"partial tuning")
	game.hud.resume()
	state = game.case
	for key in ActState.ROUTE:
		if key=="well":
			break
		state.mark(key)
	state.mark("battery")
	state.mark("unlatched")
	state.set_indoors(false)
	await arrive("generator")
	await fresh(true)
	check(game.case.gate_time>2064. and game.case.threshold_time>=game.case.gate_time and not game.case.indoors(),"outdoor stage timing")
	check(game.estate.get_node("Winch").visible and not game.finds.chapel.visible and not game.finds.stop.visible,"winch restored")
	check(game.storm.powered and game._motor.playing and game._gate==1. and game._shed==1.,"outdoor progression")
	check(not game.estate.get_node("Battery").visible and game.targets.battery.collision_layer==0,"no duplicated battery")
	game.case.mark("well")
	await arrive("well")
	await fresh(true)
	check(game._awaiting_look and game.case.goal()=="vista","reveal on resume")
	check(is_equal_approx(game.estate.get_node("WellRope").scale.y,.51),"shortened rope on load")
	game.case.mark("vista")
	game.case.mark("front")
	game.case.set_indoors(false)
	await arrive("front")
	await fresh(true)
	check(game.front.rotation.y>1.53 and not game.locked,"enter safely")
	game.case.set_indoors(true)
	var seats := BenchPuzzle.new("seating")
	seats.press(0)
	seats.press(2)
	game.case.boards.seating = seats.snapshot()
	await arrive("seating")
	await fresh(true)
	check(game.printed.places[0].get_meta("place_card")==seats.token(0),"partial table")
	game.case.boards.erase("seating")
	for id in ["marks","clock","album","album_wall","helena","recipe","seating","chair"]:
		game.case.mark(id)
	await arrive("office_key")
	await fresh(true)
	check(game.locked and game.house.active and game.house.dragged and game.front.collision_layer==1,"locked floor")
	check(game.targets.office_key.collision_layer==4 and p.inspect()=="office_key","exposed key")
	check(game.audio._zone==EstateAudio.Space.HOUSE,"indoor mix")
	check(game.printed.places[3].get_meta("place_card")=="Lucas","finished table")
	check(not game.printed.thread.visible,"thread concealed")
	for id in ["office_key","splice_print","pantry","tin","drawer","bill","typewriter","press","station_print","map","recorder","breaker"]:
		game.case.mark(id)
	await arrive("breaker")
	await fresh(true)
	check(game.house.energy and game.house.video_noise.playing,"crt")
	check(game.printed.thread.visible,"solved thread")
	check(game.targets.office_key.collision_layer==0,"no duplicated key")
	check(game.case.threshold_time>=game.case.gate_time and not game.case.chapters().is_empty(),"indoor stage timing")
	check(game.case.goal()=="tv","next objective "+game.case.goal())
	check(game.house.get_node("DeskDrawer").position.z<game.house._drawer_z-.45,"open drawer")
	for key in ["tv","mirror","turned","end"]:
		game.case.mark(key)
	await arrive("tv")
	await fresh(true)
	check(game.finished and game.house.mirror_phase==5 and game.house.tuned,"post-credits exploration")
	game.checkpoint()
	game.checkpoint()
	check(FileAccess.file_exists(ActState.folder.path_join(ActState.BACKUP)),"previous checkpoint")
	var broken := FileAccess.open(ActState.folder.path_join(ActState.FILE),FileAccess.WRITE)
	broken.store_string('{"revision":3,"notes":[],"boards":{},"past":{"p":9}}')
	broken.close()
	await fresh(true)
	check(game.finished and game.case.has("tv"),"recover from invalid checkpoint")
	game.checkpoint()
	check(not ActState._read(ActState.FILE).is_empty(),"replace damaged checkpoint")
	event(KEY_ESCAPE)
	await process_frame
	check(paused and game.hud.book.page=="pause","pause event")
	game.hud.book._act("return",1)
	check(game.hud.book.page=="return","confirm quit")
	game.hud.book._act("quit",1)
	await scene_changed
	var menu = current_scene
	menu._choose("start",1)
	check(menu.sheet.visible and menu.sheet.page=="choose","continue button")
	menu.sheet._act("new",1)
	check(menu.sheet.page=="replace","confirm replacement")
	menu.sheet.back()
	menu.sheet._act("continue",1)
	await scene_changed
	game = current_scene
	await wait_ticks(12)
	check(game.finished and game.locked,"menu loads the right file")
	await game.shutdown()
	var profile := DirAccess.open(ActState.folder)
	for item in [ActState.FILE,ActState.TEMP,ActState.BACKUP]:
		if profile.file_exists(item):
			profile.remove(item)
	profile = null
	DirAccess.remove_absolute(ActState.folder)
	ActState.folder = "user://"
	print("SAVE TEST • ",checks," checks • ",bad," failures")
	quit(1 if bad else 0)
