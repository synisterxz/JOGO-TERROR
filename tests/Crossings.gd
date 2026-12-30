extends "res://tests/SaveGame.gd"
## Isolated checkpoints on both sides of the front door, before and after the
## first slam. Interact with the real bolt and walk the threshold on each pass.

func reload_side(indoor:bool) -> void:
	var stamp := game.case.threshold_time
	game.checkpoint()
	await fresh(true)
	game.door_slammed.connect(func(): slam_count += 1)
	check(game.locked==indoor and game.case.indoors()==indoor,"correct side after loading")
	check(is_equal_approx(game.case.threshold_time,stamp),"first arrival time kept")
	check(game.house.active==indoor and game.house.mirror.enabled==indoor,"indoor effects")
	check(game.case.has("inside") and game.case.has("front"),"remember first visit")
	check(game.audio._zone==(EstateAudio.Space.HOUSE if indoor else EstateAudio.Space.OUTSIDE),"room mix")
	check(game.front.collision_layer==1 and game.hud.overlay.found_time==0.,"door and pickup state")

func walk_back_out() -> void:
	await stand(Vector3(0.,1.575,-1.538),game.DOOR)
	p.cinematic_pose(.016,PI,0.)
	Input.action_press("forward")
	await wait_ticks(78)
	Input.action_release("forward")
	await wait_ticks(15)
	check(not game.locked and game.case.has("outside_again"),"leave again")
	check(not game.house.active and game.get_node("Landscape").visible,"repeated exit")
	check(game.audio._zone==EstateAudio.Space.OUTSIDE and not game._radio.stream_paused,"sound returns")

func _start() -> void:
	GameOptions.loaded = true
	ActState.practice = false
	ActState.folder = "user://door-test-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(ActState.folder)!=OK:
		quit(1)
		return
	packed = load("res://scenes/Exterior.tscn")
	await fresh(false)
	game.door_slammed.connect(func(): slam_count += 1)
	await interact("book")
	await interact("gate",true)
	await wait_ticks(168)
	await interact("front")
	await wait_ticks(69)
	await doorway(true)
	await reload_side(true)
	check(game.targets.front.collision_layer==4 and game.front.rotation.y<.01,"closed door reachable")
	check(not game.get_node("Landscape").visible and not game.case.has("unlatched"),"slam persisted")
	# Return to the car without doing the indoor tasks, then come back.
	await doorway(false)
	check(game.case.marker()=="front" and game.case.goal()=="marks","early exit keeps house goal")
	await reload_side(false)
	check(game.case.marker()=="front" and game.front.rotation.y>1.53,"early exit checkpoint")
	await doorway(true)
	check(game.targets.front.collision_layer==0,"open door has no phantom prompt")
	await interact("marks")
	await interact("clock",true)
	await interact("helena")
	await reload_side(true)
	check(game.case.marker()=="exit_house" and game.get_node("Landscape").visible,"return trip in journal")
	await walk_back_out()
	event(KEY_M)
	await process_frame
	event(KEY_3)
	await process_frame
	check(game.case.pinned=="stop" and game.case.marker()=="stop","choose order after visit")
	event(KEY_ESCAPE)
	await wait_ticks(4)
	await reload_side(false)
	check(game.case.pinned=="stop" and game.finds.stop.visible,"optional route saved")
	await interact("stop",true)
	check(game.case.pinned=="" and game.case.marker()=="chapel","story resumes")
	await reload_side(false)
	check(game.case.has("stop") and not game.finds.stop.visible and "stop" in game.case.inventory(),"crank persisted")
	await doorway(true)
	event(KEY_I)
	await process_frame
	check(paused and desk.page=="bag","inventory opens from walking")
	event(KEY_I)
	await process_frame
	check(not paused,"inventory closes")
	game.hud.overlay.goal_time = 0.
	event(KEY_Q)
	await process_frame
	check(game.hud.overlay.goal_time>6.,"reminder during walk")
	await walk_back_out()
	check(game.case.marker()=="chapel" and game.front.rotation.y>1.53,"story goal after third departure")
	check(slam_count==1,"door slammed once across checkpoints")
	game.hud.resume()
	await game.shutdown()
	var profile := DirAccess.open(ActState.folder)
	for item in [ActState.FILE,ActState.TEMP,ActState.BACKUP]:
		if profile.file_exists(item):
			profile.remove(item)
	profile = null
	DirAccess.remove_absolute(ActState.folder)
	ActState.folder = "user://"
	print("CROSSINGS TEST • ",checks," checks • ",slam_count," slam • ",bad," failures")
	quit(1 if bad else 0)
