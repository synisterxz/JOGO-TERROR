extends "res://tests/Tapes.gd"
## Interrupt each mechanism through the notebook and return using the actual
## keyboard paths. This also tests that a later table cannot load another one.
func _test() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	if DisplayServer.get_name()!="headless" and not OS.get_cmdline_user_args().is_empty():
		snaps = OS.get_cmdline_user_args()[0]
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(1280,720)
	sound = EstateAudio.new()
	root.add_child(sound)
	actor = load("res://scenes/Player.tscn").instantiate()
	root.add_child(actor)
	actor.enabled = false
	hud = load("res://scenes/HUD.tscn").instantiate()
	root.add_child(hud)
	hud.setup(actor,sound,state)
	desk = hud.desk
	state.mark("trunk")
	actor.position = Vector3(3.1,.02,141.67)
	hud.open("map")
	key(KEY_D)
	check(state.pinned=="bridge" and state.goal()=="bridge","first reachable reel")
	key(KEY_A)
	check(state.pinned=="" and state.goal()=="book","back to story")
	if snaps!="":
		await snap("map_intro")
		click("track_rain")
		check(state.goal()=="book","no route through locked gate")
		click("track_beacon")
		check(state.pinned=="beacon","right-side aerial")
		await snap("map_aerial")
		click("track_beacon")
		check(state.pinned=="","toggle")
	state.mark("gate")
	if snaps!="":
		for id in CaseFile.ARCHIVE:
			click("track_"+id)
			check(state.pinned==id and state.marker()==id,"point "+id)
		key(KEY_X)
		check(state.pinned=="","main lead")
		state.mark("bridge")
		click("track_bridge")
		check(desk.page=="journal" and desk.selected=="bridge","read from map")
	state.cycle_pin(1)
	state.mark("inside")
	check(state.pinned=="" and not state.can_pin("beacon"),"indoor map has no estate pins")
	state.flags.erase("inside")
	state.flags.erase("gate")
	hud.resume()
	for id in BenchPuzzle.STOPS+CaseFile.ARCHIVE:
		hud.open("puzzle",id)
		check(paused and desk.puzzle!=null and desk.puzzle.id==id,"enter "+id)
		var game := desk.puzzle
		if game.ledger:
			await snap(id+"_cards")
		key(KEY_E)
		key(KEY_RIGHT)
		key(KEY_RIGHT)
		key(KEY_E)
		key(KEY_H)
		var data := game.snapshot()
		key(KEY_TAB)
		check(desk.pending==id and desk.page=="journal" and desk.puzzle==null,"notes "+id)
		key(KEY_M)
		check(desk.page=="map" and desk.pending==id,"map "+id)
		if id=="radio":
			await snap("resume_work")
		key(KEY_B)
		check(desk.puzzle!=null and desk.puzzle.id==id and desk.puzzle.snapshot()==data,"return "+id)
		key(KEY_R)
		key(KEY_H)
		if id=="map" and snaps!="":
			await RenderingServer.frame_post_draw
			for number in LogSheet.THREAD:
				click("pin"+str(number))
			check(desk.puzzle.valid(),"click real pins")
			await snap("map_thread")
		if id=="survey" and snaps!="":
			await RenderingServer.frame_post_draw
			click("v0")
			click("v4")
			check(desk.puzzle.moves==1,"exchange labels")
			check(desk.puzzle.digits[0]==desk.puzzle.start[4],"meter reading")
		check(Solver.operate(desk.puzzle),"solve "+id)
		key(KEY_ENTER)
		check(not paused and desk.pending.is_empty(),"leave "+id)
	sound.stop_all()
	var until := Time.get_ticks_msec()+128
	while Time.get_ticks_msec()<until:
		await process_frame
	print("NOTEBOOK TEST • ",checks," checks • ",errors," failures")
	quit(1 if errors else 0)
