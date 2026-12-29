extends "res://tests/Folio.gd"
## Small reproducible checks for handwritten annotations, both sheets, the
## unread-letter queue and the title's dedicated, independently muted channel.
func _test() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.apply_volume()
	if DisplayServer.get_name()!="headless" and not options.is_empty():
		snaps = options[0]
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(1024,768) if "small" in options else Vector2i(1600,900)
	await _score()
	sound = EstateAudio.new()
	root.add_child(sound)
	actor = load("res://scenes/Player.tscn").instantiate()
	root.add_child(actor)
	actor.enabled = false
	hud = load("res://scenes/HUD.tscn").instantiate()
	root.add_child(hud)
	hud.setup(actor,sound,state)
	desk = hud.desk
	await _pins()
	await _backs()
	_persistence()
	hud.resume()
	sound.stop_all()
	var deadline := Time.get_ticks_msec()+168
	while Time.get_ticks_msec()<deadline:
		await process_frame
	print("CADERNO TEST • ",checks," checks • ",errors," failures")
	quit(1 if errors else 0)

func _score() -> void:
	var title := load("res://scenes/MainMenu.tscn").instantiate() as Control
	root.add_child(title)
	for i in 8:
		await process_frame
	var score:AudioStreamPlayer = title.get_node("Theme")
	var mixer := AudioServer.get_bus_index(&"Music")
	var rain := AudioServer.get_bus_index(&"Ambience")
	check(score.playing and score.bus==&"Music" and mixer>0,"title music on dedicated bus")
	check(score.stream is AudioStreamOggVorbis and score.stream.loop,"loop imported")
	check(absf(score.stream.get_length()-58.)<.05,"length")
	if mixer>=0 and rain>=0:
		var level := AudioServer.get_bus_volume_db(rain)
		for amount in [0,5,35,70,100,0,70]:
			GameOptions.values.music = amount
			GameOptions.apply_volume()
			check(AudioServer.is_bus_mute(mixer)==(amount==0),"silent at zero")
			check(is_equal_approx(AudioServer.get_bus_volume_db(rain),level),"rain level preserved")
			if amount>0:
				check(absf(db_to_linear(AudioServer.get_bus_volume_db(mixer))-amount*.01)<.001,"music gain")
		GameOptions.values.muted = true
		GameOptions.apply_volume()
		check(AudioServer.is_bus_mute(0),"master mute")
		GameOptions.values.muted = false
		GameOptions.apply_volume()
		check(not AudioServer.is_bus_mute(0),"master unmute")
	title._choose("options",1)
	await process_frame
	check(title.sheet.has_node("music"),"exposed setting")
	await snap("Opcoes")
	title.queue_free()
	await process_frame
	check(not is_instance_valid(score),"no music after exiting menu")

func _pins() -> void:
	actor.position = Vector3(3,.1,142)
	state.mark("gate")
	state.pinned = "rain"
	hud.open("map")
	var atlas := desk.atlas
	atlas.refresh(state,actor,"",desk.hot)
	check(not state.map_pin().is_finite(),"new page has no pin")
	var goal := state.marker()
	var at := Vector2(-74.,19.)
	pointer(atlas.project(at),MOUSE_BUTTON_RIGHT)
	check(state.map_pin().distance_to(at)<.01,"place on real terrain")
	check(state.marker()==goal and state.pinned=="rain","story and selected reel preserved")
	await present("Alfinete")
	key(KEY_G)
	check(atlas.step>=2 and atlas.project(at).distance_to(Atlas.FIT)<.1,"find pin")
	pointer(atlas.project(at),MOUSE_BUTTON_LEFT)
	movement(atlas.project(at)+Vector2(48,63),true)
	pointer(Atlas.FIT,MOUSE_BUTTON_LEFT,false)
	var replacement := Vector2(-65.,40.)
	pointer(atlas.project(replacement),MOUSE_BUTTON_RIGHT)
	check(state.map_pin().distance_to(replacement)<.01,"moves after zoom and drag")
	await present("Detalhe")
	var tip := atlas.project(replacement)
	pointer(Atlas.needle_head(tip),MOUSE_BUTTON_RIGHT)
	check(not state.map_pin().is_finite(),"remove at pin head")
	key(KEY_G)
	check(state.map_pin().distance_to(Vector2(3.,142.))<.001,"keyboard at Lucas")
	key(KEY_DELETE)
	check(not state.map_pin().is_finite(),"remove by key")
	key(KEY_0)
	pointer(Vector2(40,300),MOUSE_BUTTON_RIGHT)
	check(not state.map_pin().is_finite() and desk._prompt>0.,"margin is not land")
	pointer(atlas.project(at),MOUSE_BUTTON_RIGHT)
	hud.resume()
	hud.open("map")
	check(state.map_pin().distance_to(at)<.01,"reopen")
	for lead in ActState.ROUTE:
		state.mark(lead)
		if lead=="helena":
			break
	actor.position = Vector3(-4.35,1.56,-1.82)
	hud.open("map")
	atlas.refresh(state,actor,"",desk.hot)
	check(not state.map_pin().is_finite() and state.map_pins.size()==1,"separate house sheet")
	var table := Vector2(-4.4,-8.5)
	pointer(atlas.project(table),MOUSE_BUTTON_RIGHT)
	check(state.map_pin().distance_to(table)<.01 and state.map_pins.size()==2,"table marker")
	await present("Planta")
	if snaps!="":
		click("my_mark")
		check(atlas.project(table).distance_to(Atlas.FIT)<.1,"click locate")
		await RenderingServer.frame_post_draw
		click("erase_mark")
		check(not state.map_pin().is_finite(),"click remove")
		state.put_pin(table)
	check(not state.put_pin(Vector2(10.,-2.)) and state.map_pin().distance_to(table)<.01,"invalid location ignored")
	hud.resume()

func _backs() -> void:
	for id in Correspondence.SIDES:
		state.mark(id)
	hud.open("journal","helena")
	key(KEY_2)
	check(state.unread_letters().size()==8,"eight unread backs")
	await present("Cartas")
	key(KEY_F)
	check(desk.verso and not state.unread_back("helena"),"read selected reverse")
	key(KEY_F)
	key(KEY_F)
	check(state.read_backs.size()==1,"no duplicates")
	key(KEY_V)
	key(KEY_N)
	check(desk.verso and desk.reading and desk.selected!="helena","next in large type")
	key(KEY_ESCAPE)
	check(desk.verso and not desk.reading,"stay on reverse")
	await present("Versos")
	if snaps!="":
		click("next_letter")
	else:
		key(KEY_N)
	check(state.unread_letters().size()==5,"next by button or keyboard")
	for i in 5:
		var upcoming := state.unread_letters()
		if upcoming.is_empty():
			check(false,"no early end")
			break
		key(KEY_N)
		check(desk.verso and desk.selected==upcoming[0],"ordered by collection")
	var last := desk.selected
	key(KEY_N)
	check(state.unread_letters().is_empty() and desk.selected==last,"completed")
	await present("Lidas")
	check(not desk.hot.has("next_letter"),"no empty queue button")
	GameOptions.values.pt = false
	state.read_backs.clear()
	key(KEY_2)
	await present("English")
	key(KEY_N)
	check(state.unread_letters().size()==7 and desk.verso,"English queue")
	GameOptions.values.pt = true

func _persistence() -> void:
	var decoded = JSON.parse_string(JSON.stringify(state._paper_data()))
	var copy := ActState.new()
	copy.notes = state.notes.duplicate()
	copy._load_paper(decoded)
	check(copy.map_pins.size()==2 and copy.map_pin().distance_to(Vector2(-74,19))<.01,"roundtrip estate")
	copy.mark("inside")
	check(copy.map_pin().distance_to(Vector2(-4.4,-8.5))<.01,"roundtrip plan")
	check(copy.read_backs==state.read_backs,"roundtrip backs")
	copy._load_paper({"pins":{"site":["x",0],"floor":[-400.,0],"other":[1,2]},"read_backs":["radio","book","book","spoof"]})
	check(copy.map_pins.is_empty() and copy.read_backs==["book"],"invalid data discarded")
	copy.notes = ["cassette"]
	copy._load_paper({"read_backs":["mail"]})
	check(copy.read_backs.is_empty(),"cannot learn about papers still to find")
	copy._load_paper(null)
	check(copy.read_backs.is_empty() and copy.map_pins.is_empty(),"old save defaults")
	check(not copy.put_pin(Vector2(NAN,0)) and not copy.put_pin(Vector2.INF),"non-finite values")
