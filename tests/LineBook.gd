extends "res://tests/Tapes.gd"
## A recording can only be replayed after Lucas has heard the entire call.
## Replays never spawn actors, change the selected lead or advance the world.
func _test() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.pt = true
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
	var lead := state.goal()
	state.mark("token")
	hud.open("bag")
	desk._act("item_token")
	check(paused and desk.page=="journal" and desk.selected=="token","inspect coin")
	key(KEY_F)
	key(KEY_L)
	check(desk._clip().is_empty() and not desk.voice.playing,"no voice before hearing it")
	state.mark("line_heard")
	key(KEY_F)
	check(desk._clip()=="line_call" and not desk._two_calls(),"first recording")
	key(KEY_L)
	check(desk.voice.playing and desk.voice.stream==sound.streams.line_call,"play first")
	key(KEY_L)
	check(not desk.voice.playing,"stop")
	state.mark("line_survived")
	state.mark("well")
	check(not desk._two_calls(),"no spoilers after well")
	state.mark("line_reply")
	desk.queue_redraw()
	await snap("Coin")
	if not snaps.is_empty():
		check(desk.hot.has("switch_call") and desk.hot.has("listen"),"both controls")
		click("switch_call")
	else:
		key(KEY_F)
	check(desk._two_calls() and desk._clip()=="line_reply","second recording")
	key(KEY_L)
	check(desk.voice.playing and desk.voice.stream==sound.streams.line_reply,"play second")
	if not snaps.is_empty():
		desk.voice.seek(3.37)
		await snap("Answer")
	key(KEY_V)
	check(desk.reading and desk.voice.playing,"large print without restarting")
	key(KEY_F)
	check(desk._clip()=="line_call" and not desk.voice.playing,"swap in reader")
	GameOptions.values.pt = false
	key(KEY_L)
	check(desk.voice.stream==sound.streams.line_call and desk.voice.playing,"English selection")
	if not snaps.is_empty():
		desk.voice.seek(.68)
		await snap("Reading")
	key(KEY_V)
	key(KEY_F)
	check(not desk.voice.playing and desk._clip()=="line_reply","swap in journal")
	key(KEY_L)
	if not snaps.is_empty():
		desk.voice.seek(3.38)
		await snap("Return")
	key(KEY_DOWN)
	check(not desk.voice.playing and desk.selected!="token","flipping stops the call")
	key(KEY_UP)
	check(desk._clip()=="line_call","no stale selection")
	for pt in [false,true]:
		GameOptions.values.pt = pt
		for second in [false,true]:
			var times := HouseLine.REPLY if second else HouseLine.CALL
			var file := "line_reply" if second else "line_call"
			var length:float = sound.streams[file].get_length()
			var end := 0.
			for section in times:
				var midpoint:float = (section[0]+section[1])*.5
				check(float(section[0])>=end and float(section[1])<=length,"timed to recording")
				check(HouseLine.caption(second,midpoint)==section[3 if pt else 2],"localised caption")
				end = section[1]
			check(HouseLine.caption(second,end+.02).is_empty(),"end of dialogue")
	check(state.goal()==lead and state.found_count()==0,"independent from archive route")
	hud.resume()
	check(not desk.voice.playing and not paused,"world resumed")
	sound.stop_all()
	var until := Time.get_ticks_msec()+127
	while Time.get_ticks_msec()<until:
		await process_frame
	print("LINE BOOK TEST | ",checks," checks | ",errors," failures")
	quit(1 if errors else 0)
