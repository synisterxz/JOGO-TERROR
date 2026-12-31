extends "res://tests/Tapes.gd"
## Object discovery, outdoor errands, entry/exit hints and bag pagination.
const Kit := preload("res://scripts/FieldKit.gd")
var prizes := []

func view(tag: String) -> void:
	desk.queue_redraw()
	if snaps.is_empty():
		await process_frame
		return
	for i in 2:
		await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	check(im.save_jpg(snaps.path_join(tag+".jpg"),.94)==OK,"capture "+tag)

func pickup(id: String) -> void:
	prizes.append(id)

func show_hud() -> void:
	hud.resume()
	actor.enabled = true
	actor.set_physics_process(false)
	actor.position = Vector3(2,0,14)
	hud.overlay.age = 23.
	hud.overlay.objective()
	hud.overlay.found_time = 3.
	hud.overlay._shade = 0.
	await view("hud")
	actor.enabled = false

func _test() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.pt = true
	for pt in [false,true]:
		GameOptions.values.pt = pt
		var seen := {}
		for id:String in CaseFile.ITEMS:
			var use := Kit.use_for(id)
			check(id in Kit.LEADS and not use.is_empty() and use not in seen,"distinct lead "+id)
			seen[use] = true
			var label := Letterpress.face(Letterpress.BODY,520,0)
			check(label.get_string_size(use,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x<=315.,"receipt width "+id)
			check(label.get_string_size(use,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x<=459.,"journal width "+id)
	var args := OS.get_cmdline_user_args()
	if DisplayServer.get_name()!="headless" and not args.is_empty():
		snaps = args[0]
		DirAccess.make_dir_recursive_absolute(snaps)
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(1600,900) if "small" not in args else Vector2i(1024,768)
	sound = EstateAudio.new()
	root.add_child(sound)
	actor = load("res://scenes/Player.tscn").instantiate()
	root.add_child(actor)
	actor.enabled = false
	actor.position = Vector3(3.1,.02,141.67)
	hud = load("res://scenes/HUD.tscn").instantiate()
	root.add_child(hud)
	hud.setup(actor,sound,state)
	desk = hud.desk
	state.item_found.connect(pickup)
	var trail := Survey.trace(Survey.xy("radio"),Survey.xy("book"),false)
	check(not trail.is_empty(),"trail to the lodge")
	check(trail.has(Vector2(-4.,125.)),"use west shoulder")
	for i in range(1,trail.size()):
		check(not Survey._crosses_log(trail[i-1],trail[i]),"log detour")
	hud.open("map")
	await view("road")
	check(desk.atlas.trail_length()>55. and desk.atlas.trail_length()<95.,"direct path to lodge via shoulder")
	key(KEY_C)
	await view("detour")
	key(KEY_I)
	check(desk.page=="bag","shortcut I")
	await view("empty")
	for id in ActState.ROUTE:
		state.mark(id)
		state.mark(id)
		if id=="helena":
			break
	check(state.marker()=="exit_house" and state.indoors(),"door to yard")
	check(state.inventory()==["book","clock","helena"],"used house key")
	check(prizes==["book","gate","clock","helena"],"one receipt per item")
	actor.position = Vector3(-3.11,1.55,-2.2)
	key(KEY_M)
	await view("exit")
	state.set_indoors(false)
	actor.position = Vector3(.11,1.55,2.5)
	desk.present("map")
	await view("route")
	for i in [2,0,1]:
		var part: String = Kit.PARTS[i]
		key(KEY_1+i)
		check(state.pinned==part and state.goal()==part,"choose "+part)
		check(not state.crosses_threshold(part),"outside "+part)
		key(KEY_X)
		check(state.pinned=="","clear pin")
		if snaps!="":
			await RenderingServer.frame_post_draw
			click("part_"+part)
			check(state.pinned==part,"part chip "+part)
		state.mark(part)
		check(not state.can_pin(part) and state.pinned=="","picked up "+part)
		if i==0:
			await view("two")
	await show_hud()
	for id in ["mail","shed","schematic","fuel"]:
		state.mark(id)
	actor.position = Vector3(87.,.1,7.)
	hud.open("map")
	await view("school")
	key(KEY_PLUS)
	key(KEY_D)
	await view("ways")
	key(KEY_D)
	key(KEY_PLUS)
	key(KEY_D)
	await view("close")
	hud.resume()
	state.mark("school")
	hud.open("record","school")
	await view("object")
	key(KEY_TAB)
	key(KEY_3)
	await view("archive")
	key(KEY_I)
	await view("parts")
	for id in CaseFile.ITEMS:
		state.mark(id)
		state.mark(id)
	check(prizes.size()==CaseFile.ITEMS.size(),"all receipts once")
	check(state.found_count()==14,"14 field finds")
	check(state.inventory(true).size()==CaseFile.ITEMS.size(),"complete bag")
	check(state.item_used("chapel") and state.item_used("well"),"mounted and used")
	hud.open("bag")
	desk._act("item_pistol")
	check(desk.page=="journal" and desk.selected=="pistol","inspect the case lining")
	await view("recado")
	hud.open("bag")
	var pages := ceili(float(CaseFile.ITEMS.size())/desk.SLOTS)
	for i in pages:
		await view("bag%d"%i)
		check(desk.bag_page==i,"page "+str(i))
		if snaps!="":
			var n := 0
			for button:String in desk.hot:
				if button.begins_with("item_"):
					n += 1
					check(desk.hot[button].end.y<=730.,"item in bounds")
			check(n==mini(12,CaseFile.ITEMS.size()-12*i),"page length")
		key(KEY_D)
	check(desk.bag_page==0,"wrap")
	key(KEY_A)
	check(desk.bag_page==pages-1,"reverse page")
	key(KEY_RIGHT)
	key(KEY_RIGHT)
	check(desk.bag_focus!="","keyboard selection")
	key(KEY_I)
	check(not desk.visible and not paused,"inventory closes")
	hud.open("bag")
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(desk.page=="journal" and desk.selected=="book","open note with Enter")
	hud.resume()
	sound.stop_all()
	var deadline := Time.get_ticks_msec()+180
	while Time.get_ticks_msec()<deadline:
		await process_frame
	print("FINDS TEST • ",checks," checks • ",prizes.size()," items • ",errors," failures")
	quit(1 if errors else 0)
