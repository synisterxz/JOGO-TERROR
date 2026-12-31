extends "res://tests/Menu.gd"
## Exercise the route back to the main menu through real controls.
## The test fast-forwards the case, uses a practice profile and never saves.
func _begin() -> void:
	if DisplayServer.get_name()=="headless":
		printerr("Use the Vulkan renderer to exercise menu transitions.")
		quit(2)
		return
	if not OS.get_cmdline_user_args().is_empty():
		output = OS.get_cmdline_user_args()[0]
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.pt = true
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(800,450)
	title = load("res://scenes/MainMenu.tscn").instantiate()
	root.add_child(title)
	current_scene = title
	await settle()
	await inspect_art(title.cover,title.size,"Start")
	await tap(title.buttons[0].get_global_rect().get_center())
	var limit := Time.get_ticks_msec()+90000
	while not current_scene is Act1Manager and Time.get_ticks_msec()<limit:
		await process_frame
	var world := current_scene as Act1Manager
	if not is_instance_valid(world):
		printerr("FAIL scene")
		quit(1)
		return
	await RenderingServer.frame_post_draw
	print("Entered world")
	for lead in ActState.ROUTE:
		world.case.mark(lead)
		if lead=="helena":
			break
	world.player.position = Vector3(-4.35,1.56,-1.82)
	world._inside()
	world.storm.indoor = 1.
	world.player.enabled = true
	await RenderingServer.frame_post_draw
	await key(KEY_M)
	check(paused and world.hud.desk.page=="map" and world.hud.desk.atlas._from_map,"plan")
	await key(KEY_PLUS)
	check(world.hud.desk.atlas.step==1,"room zoom")
	await key(KEY_G)
	check(world.case.map_pin().is_finite(),"indoor pin")
	await key(KEY_G)
	check(world.hud.desk.atlas.step>=2,"refocus saved pin")
	world.hud.open("record","helena")
	await key(KEY_F)
	await key(KEY_V)
	check(paused and world.hud.desk.verso and world.hud.desk.reading,"back of letter")
	check(not world.case.unread_back("helena"),"back recorded")
	print("Read letter and plan")
	await key(KEY_ESCAPE)
	check(paused and not world.hud.desk.reading,"leave large text")
	await key(KEY_ESCAPE)
	check(not paused and not world.hud.desk.visible,"close letter")
	await key(KEY_ESCAPE)
	check(paused and world.hud.book.page=="pause","pause")
	if not paused or world.hud.book.page!="pause":
		quit(1)
		return
	await tap(world.hud.book.get_node("return").get_global_rect().get_center())
	check(world.hud.book.page=="return","confirm return")
	if world.hud.book.page!="return":
		quit(1)
		return
	await tap(world.hud.book.get_node("back").get_global_rect().get_center())
	check(world.hud.book.page=="pause","cancel")
	await tap(world.hud.book.get_node("return").get_global_rect().get_center())
	await tap(world.hud.book.get_node("quit").get_global_rect().get_center())
	await settle()
	if not current_scene is Control:
		printerr("FAIL menu")
		quit(1)
		return
	title = current_scene
	check(not paused and not is_instance_valid(world),"old scene released")
	await inspect_art(title.cover,title.size,"Return")
	print("RETURN TEST • ",checks," checks • ",errors," failures")
	if errors>0:
		quit(1)
		return
	print("Click Sair")
	await tap(title.buttons[3].get_global_rect().get_center())
	limit = Time.get_ticks_msec()+10000
	while Time.get_ticks_msec()<limit:
		await process_frame
	printerr("FAIL menu exit")
	quit(1)

func _finalize() -> void:
	print("Finished cleanly")
