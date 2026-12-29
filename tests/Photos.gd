extends "res://tests/Tapes.gd"
## Check every print through the input layer, in both game languages.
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
	for id in ActState.ROUTE:
		if id=="album":
			break
		state.mark(id)
	hud.setup(actor,sound,state)
	desk = hud.desk
	hud.solved.connect(func(id: String) -> void:
		state.mark(id)
		hud.open("record",id))
	for language in [false,true]:
		GameOptions.values.pt = language
		for id in PhotoLab.PLATES:
			hud.open("puzzle",id)
			var board := desk.puzzle
			var photo := board.picture
			check(board!=null and photo!=null and board.mode==BenchPuzzle.Mode.PRINT,"puzzle "+id)
			for i in photo.count:
				check(PhotoLab.frame(id).grow(1.).encloses(photo.patch(i)),"crop "+id)
			if language:
				await snap("solve_"+id)
			var before := board.digits.duplicate()
			if snaps!="":
				await RenderingServer.frame_post_draw
				click("v0")
				click("v2")
				check(board.digits!=before,"drag "+id)
				key(KEY_Z)
				check(board.digits==before,"undo "+id)
			if photo.style=="turn":
				key(KEY_F)
				check(board.digits!=before,"turn "+id)
				key(KEY_Z)
			key(KEY_H)
			key(KEY_H)
			check(board.help==2,"numbered clues")
			if language and id=="station_print":
				await snap("numbered")
			check(Solver.operate(board),"all pieces placed")
			key(KEY_ENTER)
			await process_frame
			check(state.has(id) and desk.page=="record","received "+id)
			if language:
				await snap("evidence_"+id)
			key(KEY_V)
			check(desk.zoom_photo,"zoom "+id)
			key(KEY_ESCAPE)
			check(not desk.zoom_photo and desk.visible,"close zoom")
			key(KEY_TAB)
			check(desk.page=="journal","log "+id)
			if language and id=="splice_print":
				await snap("picturelogue")
			hud.resume()
	sound.stop_all()
	var until := Time.get_ticks_msec()+141
	while Time.get_ticks_msec()<until:
		await process_frame
	print("PICTURE TEST • ",checks," checks • ",errors," failures")
	quit(1 if errors else 0)

