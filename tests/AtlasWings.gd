extends "res://tests/Folio.gd"
## Separate survey sheets, with a pin and spoiler state on each storey.
func frame(tag:String,goal:String,room_id:String) -> void:
	state.update_floor(actor.position)
	hud.open("map")
	desk.atlas.refresh(state,actor,"",desk.hot)
	check(desk.atlas._from_map,"home plan "+tag)
	check(SitePlan.room(actor.position)==room_id,"room "+tag)
	check(state.marker()==goal and desk.atlas.target().is_equal_approx(ActState.ROOM_TARGETS[goal]),"target "+tag)
	for w in [Vector2(-12.75,-6.37),Vector2(12.75,-16.996),Vector2(6.8,-.001)]:
		var point := desk.atlas.project(w)
		check(Rect2(Vector2.ZERO,Atlas.AREA.size).has_point(point) and desk.atlas.unproject(point).distance_to(w)<.003,"bounds "+tag)
	await present(tag)
	hud.resume()

func _test() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values.pt = true
	if DisplayServer.get_name()!="headless" and not options.is_empty():
		snaps = options[0]
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(1600,900)
	sound = EstateAudio.new()
	root.add_child(sound)
	actor = load("res://scenes/Player.tscn").instantiate()
	root.add_child(actor)
	actor.enabled = false
	hud = load("res://scenes/HUD.tscn").instantiate()
	root.add_child(hud)
	hud.setup(actor,sound,state)
	desk = hud.desk
	for key in ActState.ROUTE:
		state.mark(key)
		if key=="helena":
			break
	actor.position = Vector3(-4.2,1.57,-1.68)
	await frame("terreo","stairs","living")
	check(state.put_pin(Vector2(-10.15,-10.09)),"garden pin")
	state.mark("upstairs")
	actor.position = Vector3(-1.94,4.919,-7.79)
	await frame("patamar","mobile","landing")
	check(not state.map_pin().is_finite(),"no pin bleed")
	check(state.put_pin(Vector2(-10.15,-8.27)),"upper pin")
	for id in ["mobile","aria","archive","cases_exit","braid"]:
		state.mark(id)
	actor.position = Vector3(-2.646,4.935,-15.347)
	await frame("arquivo","bobbin","loft")
	for id in ["bobbin","emulsion","red_exit","handle","service_gate"]:
		state.mark(id)
	actor.position = Vector3(-8.516,4.92,-15.242)
	await frame("camara","back_stair","darkroom")
	GameOptions.values.pt = false
	actor.position = Vector3(7.57,4.93,-11.748)
	await frame("sewing","back_stair","study_east")
	actor.position = Vector3(-9.21,1.57,-8.15)
	await frame("garden","reserve","winter")
	check(state.map_pin().is_equal_approx(Vector2(-10.15,-10.09)),"return to pin")
	for id in ["mobile","braid","handle"]:
		GameOptions.values.pt = true
		hud.open("record",id)
		await present("paper_"+id)
		hud.resume()
	sound.stop_all()
	var deadline := Time.get_ticks_msec()+153
	while Time.get_ticks_msec()<deadline:
		await process_frame
	print("ATLAS WINGS TEST | ",checks," checks | ",errors," failures")
	quit(1 if errors else 0)
