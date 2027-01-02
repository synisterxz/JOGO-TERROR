extends "res://tests/Tapes.gd"
## Visual and mouse/keyboard regression for the native menus and desk. Does not
## write preferences and will never pick a real save.
func _test() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	var args := OS.get_cmdline_user_args()
	if DisplayServer.get_name()!="headless" and not args.is_empty():
		snaps = args[0]
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(1600,900)
	var title := preload("res://scenes/MainMenu.tscn").instantiate()
	root.add_child(title)
	await process_frame
	for pt in [true,false]:
		GameOptions.values.pt = pt
		title._layout()
		for panel in ["pause","choose","controls","options","ending","replace","return"]:
			title.ink.hide()
			title.sheet.open(panel)
			var sheet:FieldBook = title.sheet
			if panel=="choose":
				sheet.saved_game = ActState.new()
				sheet.saved_game.mark("gate")
				sheet.saved_game.elapsed = 1856.0
				sheet.saved_game.mark("rain")
			sheet.summary = "01:58:00    •    14 / 14   "+GameOptions.text("FIELD FINDS","ACHADOS DO SÍTIO")
			sheet.chapter_times = GameOptions.text("Road  00:27:03     •     Avenue  00:43:01     •     Investigation  00:47:56","Estrada  00:27:03     •     Alameda  00:43:01     •     Investigação  00:47:56")
			sheet._process(.24)
			await process_frame
			var occupied:Array[Rect2] = []
			for b in sheet._buttons:
				var rect := b.get_global_rect()
				check(Rect2(Vector2.ZERO,sheet.size).encloses(rect),"inside "+panel)
				for previous in occupied:
					check(not previous.intersects(rect),panel+" "+b.action)
				occupied.append(rect)
			if pt and panel not in ["replace","return"]:
				await snap("painel_"+panel)
			elif not pt and panel=="options":
				await snap("options")
			title.sheet.close()
			title.ink.show()
	title.queue_free()
	await process_frame
	GameOptions.values.pt = true
	if snaps!="":
		await _slider()
	sound = EstateAudio.new()
	root.add_child(sound)
	actor = load("res://scenes/Player.tscn").instantiate()
	root.add_child(actor)
	actor.enabled = false
	hud = load("res://scenes/HUD.tscn").instantiate()
	root.add_child(hud)
	hud.setup(actor,sound,state)
	desk = hud.desk
	for id in CaseFile.ITEMS:
		state.mark(id)
	state.mark("trunk")
	hud.open("bag")
	await snap("itens")
	var mail_index := state.inventory(true).find("mail")
	check(mail_index>=0 and "mail" in state.notes,"shed key has a journal entry")
	var mail_page := floori(float(mail_index)/desk.SLOTS)
	for page in mail_page:
		if snaps!="":
			click("bag_next")
			await RenderingServer.frame_post_draw
		else:
			key(KEY_D)
		check(desk.bag_page==page+1,"move to shed key page "+str(page+1))
	if snaps!="":
		await snap("itens_carta")
		click("item_mail")
	else:
		desk._act("item_mail")
	check(desk.page=="journal" and desk.selected=="mail","item opens entry")
	if snaps!="":
		await RenderingServer.frame_post_draw
		click("bag")
	else:
		desk._act("bag")
	check(desk.page=="bag","back to bag")
	hud.resume()
	for id in ["radio","seating","gate","tin","mail","map","fuel","north","breaker","chapel","stop"]:
		hud.open("puzzle",id)
		var board := desk.puzzle
		check(board!=null and board.id==id,"open "+id)
		await snap("mesa_"+id)
		if snaps!="":
			for i in board.w*board.h:
				var slot := "v"+str(i)
				check(slot in desk.hot,"hit "+slot+" "+id)
			if id in ["gate","radio"]:
				var value:int = board.digits[0]
				var center:Vector2 = desk.anchor+desk.hot.v0.get_center()*desk.zoom
				var wheel := InputEventMouseButton.new()
				wheel.pressed = true
				wheel.position = center
				wheel.button_index = MOUSE_BUTTON_WHEEL_UP
				desk.handle(wheel)
				check(board.digits[0]==(value+1)%board.limit[0],"wheel "+id)
				click("v0",true)
				check(board.digits[0]==value,"right click "+id)
				key(KEY_W)
				check(board.digits[0]==(value+1)%board.limit[0],"turn "+id)
				key(KEY_S)
				check(board.digits[0]==value,"reverse "+id)
			if id in ["mail","seating"]:
				var before := board.digits.duplicate()
				click("v0")
				check(board.from==0,"pick up "+id)
				click("v2")
				check(board.digits!=before,"move "+id)
				click("undo")
				check(board.digits==before,"put back "+id)
		hud.resume()
	sound.stop_all()
	var deadline := Time.get_ticks_msec()+139
	while Time.get_ticks_msec()<deadline:
		await process_frame
	print("PANELS TEST • ",checks," checks • ",errors," failures")
	quit(1 if errors else 0)


func _slider() -> void:
	# Exercise a standalone choice, changing a copy in memory only.
	var old:int = GameOptions.values.volume
	var host := Control.new()
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(host)
	var button := MenuChoice.make(host,"volume","Volume",MenuChoice.Kind.SETTING,
		func(_field:String,d:int)->void:
			GameOptions.values.volume = clampi(GameOptions.values.volume+d*5,0,100))
	button.size = Vector2(690,66)
	button.position = Vector2(60,60)
	await process_frame
	var origin := button.get_global_rect().position+Vector2(305,33)
	for x in [0.,46.5,93.]:
		var start := Vector2(3.,0.)
		for down in [true,false]:
			var point := origin+start if down else origin+Vector2(x,0)
			var move := InputEventMouseMotion.new()
			move.position = point
			move.global_position = point
			move.button_mask = 0 if down else MOUSE_BUTTON_MASK_LEFT
			root.push_input(move,true)
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = down
			e.position = point
			e.global_position = point
			e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
			root.push_input(e,true)
			await process_frame
		check(GameOptions.values.volume==roundi(x/93.*100.),"slider %d got %d"%[roundi(x/93.*100.),GameOptions.values.volume])
	GameOptions.values.volume = old
	host.queue_free()
	await process_frame
