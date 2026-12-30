extends "res://tests/Tapes.gd"
## Exercise map hit testing under translation and zoom, entry navigation,
## the alternate reader and both languages without touching the user's save.
const Atlas := preload("res://scripts/PocketAtlas.gd")
const Surveyor := preload("res://scripts/Survey.gd")
var options := OS.get_cmdline_user_args()

func pointer(p:Vector2,idx:int,down:=true) -> void:
	var e := InputEventMouseButton.new()
	e.position = desk.anchor+(Atlas.AREA.position+p)*desk.zoom
	e.button_index = idx
	e.pressed = down
	desk.handle(e)

func movement(p:Vector2,drag:bool) -> void:
	var e := InputEventMouseMotion.new()
	e.position = desk.anchor+(Atlas.AREA.position+p)*desk.zoom
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if drag else 0
	desk.handle(e)

func present(name_of:String) -> void:
	desk.queue_redraw()
	if snaps=="":
		await process_frame
	else:
		await snap(name_of)

func _test() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values.pt = true
	if DisplayServer.get_name()!="headless" and not options.is_empty():
		snaps = options[0]
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(1600,900) if not "hd" in options else Vector2i(1920,1080)
		if "small" in options:
			root.size = Vector2i(1024,768)
	sound = EstateAudio.new()
	root.add_child(sound)
	actor = load("res://scenes/Player.tscn").instantiate()
	root.add_child(actor)
	actor.enabled = false
	hud = load("res://scenes/HUD.tscn").instantiate()
	root.add_child(hud)
	hud.setup(actor,sound,state)
	desk = hud.desk
	if not "letters" in options:
		await _maps()
	hud.resume()
	state.flags.clear()
	state.notes = ["cassette"]
	state.pinned = ""
	if not "maps" in options:
		await _letters()
	hud.resume()
	sound.stop_all()
	var deadline := Time.get_ticks_msec()+164
	while Time.get_ticks_msec()<deadline:
		await process_frame
	print("FOLIO TEST • ",checks," checks • ",errors," failures")
	quit(1 if errors else 0)

func _maps() -> void:
	actor.position = Vector3(3.1,.02,141.67)
	hud.open("map")
	var panel := desk.atlas
	var q := Vector2(583.,435.)
	check(panel.visible and panel.clip_contents and panel.step==0,"clipped fit")
	check(Surveyor.contours().size()>1000,"terrain")
	check(not Surveyor.trace(Surveyor.xy("radio"),Surveyor.xy("rain"),false).size(),"closed fence")
	for name_of in SitePlan.PLACES:
		var pt := Surveyor.xy(name_of)
		var route := Surveyor.trace(Surveyor.xy("radio"),pt,true)
		check(route.size()>=1 and route[-1].distance_to(pt)<.14,"path "+name_of)
		check(route.size()>=int(Surveyor.xy("radio").distance_to(pt)/16.),"continuous trail "+name_of)
		if pt.y<SitePlan.GATE.y:
			check(route.has(Vector2(-2,63)),"gate "+name_of)
	for start in [Vector2(140,63.8),Vector2(-104,62.45),Vector2(75,64),Vector2(-68,60)]:
		for to in ["chapel","school","radio","rain"]:
			var route := Surveyor.trace(start,Surveyor.xy(to),true)
			check(not route.is_empty(),"off trail")
			for i in range(1,route.size()):
				var a := route[i-1]
				var b := route[i]
				if (a.y-63.)*(b.y-63.)<=0. and not is_equal_approx(a.y,b.y):
					var x := lerpf(a.x,b.x,(63.-a.y)/(b.y-a.y))
					check(absf(x-SitePlan.GATE.x)<1.5,"no shortcuts across the fence")
	await present("sitio")
	var before := panel.unproject(q)
	pointer(q,MOUSE_BUTTON_WHEEL_UP)
	check(panel.step==1 and panel.unproject(q).distance_to(before)<.001,"cursor anchored")
	pointer(q,MOUSE_BUTTON_LEFT)
	movement(q+Vector2(45,68),true)
	check(panel.unproject(q+Vector2(45,68)).distance_to(before)<.001,"drag")
	pointer(q,MOUSE_BUTTON_LEFT,false)
	check(not panel.dragging,"release")
	key(KEY_0)
	check(panel.step==0 and panel.pan==Vector2.ZERO,"fit")
	state.mark("gate")
	state.mark("bridge")
	state.mark("school")
	state.pinned = "rain"
	await present("bosque")
	var rain := Surveyor.xy("rain")
	var point := panel.project(rain)
	for i in 3:
		pointer(point,MOUSE_BUTTON_WHEEL_UP)
	check(point.distance_to(panel.project(rain))<.5,"zoomed pin")
	if snaps!="":
		await RenderingServer.frame_post_draw
		click("track_rain")
		check(state.pinned=="","pin click after zoom")
		click("track_rain")
		movement(point,false)
		check(desk.hover=="track_rain","pin hover after zoom")
	await present("pluviometro")
	key(KEY_C)
	check(panel.project(Surveyor.ground(actor.position)).distance_to(Atlas.FIT)<.2,"centre player")
	key(KEY_D)
	check(panel.project(Surveyor.xy(state.marker())).distance_to(Atlas.FIT)<.2,"follow next lead")
	key(KEY_X)
	check(state.pinned=="" and panel.project(Surveyor.xy(state.marker())).distance_to(Atlas.FIT)<.2,"story lead after unpin")
	key(KEY_0)
	key(KEY_D)
	check(panel.pan==Vector2.ZERO and panel.step==0,"keep whole site in frame")
	key(KEY_X)
	key(KEY_T)
	check(not panel.show_trail,"toggle ink")
	key(KEY_T)
	for id in ActState.ROUTE:
		state.mark(id)
		if id=="clock":
			break
	actor.position = Vector3(-4.35,1.56,-1.82)
	hud.open("map")
	await present("terreo")
	check(panel._from_map and panel.target()==ActState.ROOM_TARGETS.helena,"room objective")
	state.mark("helena")
	panel.refresh(state,actor,"",desk.hot)
	check(state.goal()=="chapel" and panel.target()==ActState.ROOM_TARGETS.exit_house,"lead through front door")
	key(KEY_PLUS)
	key(KEY_PLUS)
	key(KEY_C)
	check(panel.project(Surveyor.ground(actor.position)).distance_to(Atlas.FIT)<.2,"centre in house")
	await present("planta")
	key(KEY_0)
	GameOptions.values.pt = false
	actor.position = Vector3(4.35,1.56,-8.57)
	for id in ActState.ROUTE:
		if id=="mirror":
			break
		state.mark(id)
	hud.open("map")
	await present("house")
	check(panel.target()==ActState.ROOM_TARGETS.mirror,"mirror marker")
	GameOptions.values.pt = true


func _proofread() -> void:
	var count := 0
	for pt in [true,false]:
		GameOptions.values.pt = pt
		for id in CaseFile.RECORDS:
			check(id in CaseFile.ARCHIVE or id in Correspondence.NAMES,"index title "+id)
			var versions := 2 if (id in Correspondence.SIDES or id in CaseFile.ARCHIVE) else 1
			for side in versions:
				var back:bool = side>0 and id in Correspondence.SIDES
				var memory:bool = side>0 and id in CaseFile.ARCHIVE
				var words := Correspondence.words(id,back,memory).replace(" ","").replace("\n","")
				for reading in [true,false]:
					var layout := EvidencePage.layout(id,back,memory,reading)
					check(layout.height<=layout.depth and layout.longest<=layout.width,"fit "+id)
					check(layout.smallest>=(31 if reading else 25),"size "+id)
					var line := ""
					for run in layout.runs:
						line += run.line.replace(" ","")
					check(line==words or layout.title.replace(" ","")+line==words,"whole text "+id)
					count += 1
	print("TYPESETTING • ",count," documents in PT/EN, fronts, versos, tapes and large text")
	GameOptions.values.pt = true

func _letters() -> void:
	_proofread()
	hud.open("journal")
	key(KEY_2)
	check(desk.shelf==1 and desk.entries.is_empty() and desk.selected=="","empty section")
	key(KEY_W)
	key(KEY_V)
	check(not desk.reading,"no stale selection")
	if snaps!="":
		await present("vazio")
		click("shelf_0_back")
	else:
		key(KEY_1)
	check(desk.selected=="cassette","all")
	for id in CaseFile.RECORDS:
		state.mark(id)
	for id in Correspondence.SIDES:
		hud.open("record",id)
		key(KEY_F)
		check(desk.verso and not desk.reading,"flip "+id)
		key(KEY_V)
		check(desk.verso and desk.reading,"large "+id)
		key(KEY_ESCAPE)
		check(desk.verso and not desk.reading and desk.visible,"keep verso")
		key(KEY_TAB)
		key(KEY_2)
		check(not desk.verso and desk.entries.size()==Correspondence.SIDES.size() and desk.selected==id,"only letters "+id)
		key(KEY_DOWN)
		check(not desk.verso and desk.selected!=id and desk.selected in Correspondence.SIDES,"next")
	key(KEY_4)
	check(desk.entries.size()==PhotoLab.PLATES.size(),"photos")
	key(KEY_3)
	check(desk.entries.size()==CaseFile.ARCHIVE.size()+Correspondence.SOUND.size(),"audio")
	key(KEY_1)
	check(desk.entries.size()==state.notes.size(),"all entries")
	key(KEY_TAB)
	check(not desk.visible,"close notes")
	if snaps=="":
		return
	for id in ["helena","trunk","mail","chapel","book","fridge","press","typewriter","recipe","album","station","cassette"]:
		state.flags.clear()
		if id in ActState.ROUTE:
			for lead in ActState.ROUTE:
				state.mark(lead)
				if lead==id:
					break
		elif id=="fridge":
			for lead in ActState.ROUTE:
				state.mark(lead)
				if lead=="inside":
					break
		state.mark(id)
		hud.open("record",id)
		await present("doc_"+id)
		if id=="helena":
			click("paper_turn_page")
			check(desk.verso,"letter click")
			await present("verso")
			click("read")
			check(desk.reading,"open reader")
			await present("leitura")
			click("turn_page")
			check(not desk.verso and desk.reading,"large front again")
			await present("leitura_frente")
			click("paper_read")
			check(not desk.reading and desk.visible,"close reader by page")
			key(KEY_TAB)
			await RenderingServer.frame_post_draw
			click("shelf_1")
			await present("cartas")
			check(desk.shelf==1 and desk.selected==id,"click filter")
			click("n_2")
			check(desk.selected==desk.entries[2],"pick letter")
		elif id=="trunk":
			click("object_turn_page")
			check(desk.verso,"click envelope")
			await present("envelope")
		elif id=="album":
			click("view_print")
			check(desk.zoom_photo,"click print")
			await present("retrato")
			click("view_print")
			check(not desk.zoom_photo,"click zoomed print")
			key(KEY_TAB)
			key(KEY_4)
			await present("fotos")
		elif id=="station":
			key(KEY_TAB)
			key(KEY_3)
			await present("fitas")
			state.restored[id] = true
			key(KEY_R)
			check(desk.memory,"side b")
			await present("lado_b")
		elif id=="cassette":
			click("object_listen")
			check(not desk.voice.playing,"stop cassette")
			click("listen")
			check(desk.voice.playing,"replay cassette")
	hud.open("journal","helena")
	key(KEY_2)
	GameOptions.values.pt = false
	await present("letters")
	key(KEY_F)
	key(KEY_V)
	await present("large")
	GameOptions.values.pt = true
	hud.open("bag")
	await present("inventario")
