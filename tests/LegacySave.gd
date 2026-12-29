extends "res://tests/SaveGame.gd"
## A synthetic save actually written by ActState.commit() from the distributed
## 1.1 project. Never use an existing profile to test backwards compatibility.
const SAMPLE := "res://tests/fixtures/ato-i-1.1.json"

func _start() -> void:
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	ActState.practice = false
	ActState.folder = "user://act-legacy-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(ActState.folder)!=OK:
		printerr("FAIL create isolated profile")
		quit(1)
		return
	var initial := FileAccess.get_file_as_bytes(SAMPLE)
	var target := ActState.folder.path_join(ActState.FILE)
	var staging := FileAccess.open(target,FileAccess.WRITE)
	if staging==null or initial.is_empty():
		printerr("FAIL stage 1.1 sample")
		quit(1)
		return
	staging.store_buffer(initial)
	staging.close()
	check(ActState.exists(),"1.1 file is accepted")
	packed = load("res://scenes/Exterior.tscn")
	await fresh(true)
	var state := game.case
	check(state.has("inside") and game.house.active and game.locked,"indoor checkpoint")
	check(state.goal()=="seating","same goal")
	check(state.restored.get("rain",false),"restored reel")
	check(not game.printed.envelope.visible,"collected envelope")
	check(not game.printed.thread.visible,"unvisited pinboard")
	check(p.position.distance_to(Route.POINTS.seating)<.09,"same spot at the table")
	check(p.lamp.enabled and p.lamp.spares==3 and absf(p.lamp.charge-.77)<.002,"flashlight state")
	check(FileAccess.get_file_as_bytes(target)==initial,"initial load kept original bytes")
	game.hud.open("journal","helena")
	event(KEY_2)
	check(desk.selected=="helena" and desk.shelf==1,"letter filter")
	check(desk.entries.size()==8 and desk.entries.has("trunk"),"all eight collected letters")
	event(KEY_F)
	check(desk.verso and not desk.reading,"1.2 reverse on 1.1 note")
	event(KEY_V)
	check(desk.reading and desk.verso,"reader")
	event(KEY_ESCAPE)
	check(paused and desk.verso and not desk.reading,"back to verso")
	check(not state.unread_back("helena") and state.unread_letters().size()==7,"read indicator after upgrade")
	event(KEY_M)
	check(state.map_pins.is_empty(),"older save provides no pin")
	event(KEY_G)
	var new_pin := state.map_pin()
	check(new_pin.distance_to(Vector2(p.position.x,p.position.z))<.001,"pin in old profile")
	check(desk.page=="map" and desk.atlas.visible,"indoor plan")
	game.hud.open("puzzle","seating")
	var expected := BenchPuzzle.new("seating")
	expected.press(0)
	expected.press(2)
	check(desk.puzzle.digits==expected.digits and desk.puzzle.moves==expected.moves,"partial board")
	for i in 4:
		check(game.printed.places[i].get_meta("place_card")==expected.token(i),"3D place card "+str(i))
	game.hud.resume()
	await wait_ticks(4)
	game.checkpoint()
	await fresh(true)
	check(game.case.restored.get("rain",false) and game.case.goal()=="seating","second load")
	check(game.case.notes==state.notes,"no lost documents")
	check(not game.case.unread_back("helena") and game.case.unread_letters().size()==7,"persist read state")
	check(game.case.map_pin().is_finite() and game.case.map_pin().distance_to(new_pin)<.001,"persist needle")
	check(game.printed.places[0].get_meta("place_card")==expected.token(0),"3D after new save")
	await game.shutdown()
	var profile := DirAccess.open(ActState.folder)
	for file in [ActState.FILE,ActState.TEMP,ActState.BACKUP]:
		if profile.file_exists(file):
			profile.remove(file)
	profile = null
	DirAccess.remove_absolute(ActState.folder)
	ActState.folder = "user://"
	print("LEGACY TEST • ",checks," checks • ",bad," failures")
	quit(1 if bad else 0)
