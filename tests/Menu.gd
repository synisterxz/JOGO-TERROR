extends SceneTree
## Tests the production scene change through actual pointer events. Also guards
## the portrait cover, full-rect anchors, footer bounds and pause cover.
var errors := 0
var checks := 0
var output := ""
var title: Control

func _init() -> void:
	call_deferred("_begin")

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		printerr("FAIL ",text)

func settle() -> void:
	for i in 4:
		await process_frame

func tap(point: Vector2) -> void:
	var move := InputEventMouseMotion.new()
	move.position = point
	move.global_position = point
	root.push_input(move,true)
	for pressed in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = point
		e.global_position = point
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		root.push_input(e,true)
	await settle()

func key(code: Key) -> void:
	for pressed in [true,false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		root.push_input(e,true)
	await settle()

func inspect_art(plate: ArrivalPlate, bounds: Vector2, label: String) -> void:
	await RenderingServer.frame_post_draw
	check(plate.is_visible_in_tree() and is_instance_valid(plate.texture),label+" texture")
	check(plate.size.is_equal_approx(bounds) and plate.position.is_zero_approx(),label+" anchors")
	var tall := bounds.x<bounds.y
	check(plate.portrait==tall and plate.texture==(plate.tall if tall else plate.wide),label+" aspect")
	var frame := root.get_texture().get_image()
	var low := 1.
	var high := 0.
	for u in range(5,95,4):
		for v in range(6,95,4):
			var value := frame.get_pixel(frame.get_width()*u/100,frame.get_height()*v/100).get_luminance()
			low = minf(low,value)
			high = maxf(high,value)
	print(label," ",frame.get_size()," • contrast ",high-low," • ",plate.texture.resource_path)
	check(high-low>.14,label+" pixels")
	if output!="":
		check(frame.save_png(output.path_join(label+".png"))==OK,label+" capture")

func _begin() -> void:
	if DisplayServer.get_name()=="headless":
		printerr("Use the Vulkan renderer to exercise menu drawing.")
		quit(2)
		return
	ActState.practice = true
	GameOptions.loaded = true
	root.mode = Window.MODE_WINDOWED
	if not OS.get_cmdline_user_args().is_empty():
		output = OS.get_cmdline_user_args()[0]
	title = load("res://scenes/MainMenu.tscn").instantiate()
	root.add_child(title)
	current_scene = title
	for size in [Vector2i(1280,720),Vector2i(925,530),Vector2i(620,885),Vector2i(800,600),Vector2i(1480,600),Vector2i(960,540)]:
		root.size = size
		await settle()
		var rect := Rect2(Vector2.ZERO,title.size)
		await inspect_art(title.cover,title.size,"menu_%d_%d"%[size.x,size.y])
		for b: MenuChoice in title.buttons:
			var box := b.get_global_rect()
			check(rect.encloses(box),str(size)+" "+b.action+" in "+str(rect)+" got "+str(box))
		await tap(title.buttons[1].get_global_rect().get_center())
		check(title.sheet.visible and title.sheet.page=="controls","open controls "+str(size))
		await key(KEY_ESCAPE)
		check(title.ink.visible and not title.sheet.visible,"return "+str(size))
	await tap(title.buttons[2].get_global_rect().get_center())
	check(title.sheet.visible and title.sheet.page=="options","open options")
	await key(KEY_ESCAPE)
	await tap(title.buttons[0].get_global_rect().get_center())
	var deadline := Time.get_ticks_msec()+60000
	while current_scene is not Act1Manager and Time.get_ticks_msec()<deadline:
		await process_frame
	var game := current_scene as Act1Manager
	check(is_instance_valid(game),"play button")
	if game:
		await settle()
		await key(KEY_ESCAPE)
		check(paused and game.hud.book.page=="pause","pause on road")
		if paused:
			await inspect_art(game.hud.plate,game.hud.overlay.size,"pause_960")
			await key(KEY_ESCAPE)
			check(not paused and game.player.enabled,"resume")
		await game.shutdown()
		# Retire the world and its GPU resources before closing the test window.
		game.queue_free()
		await settle()
		check(not is_instance_valid(game), "world released on exit")
	print("MENU TEST • ",checks," checks • ",errors," failures")
	quit(1 if errors else 0)
