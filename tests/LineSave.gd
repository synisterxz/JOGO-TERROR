extends "res://tests/SaveGame.gd"
## Restore an untouched save written by the v1.4.0 game, then save at the
## receiver, during an interrupted hunt and after reaching the front door.
const ORIGINAL := "res://tests/fixtures/ato-i-1.4.0.json"
const PHONE := Vector3(-.699,1.591,-3.122)

func _visit() -> void:
	await fresh(true)
	game.hunt.normal_spawns = false
	await stand(PHONE,game.hunt.line.point())
	await wait_ticks(6)
	check(p.focus=="line" and game.locked,"interactable after restore "+str(p.position))
	check(game.case.boards.clock.moves==1 and game.case.boards.clock["values"][0]==1,"clock progress")
	check(game.case.has("cache_east") and not game.lights.caches.cache_east.visible,"one ammo pouch")
	check(game.case.sidearm.rounds==4 and game.case.sidearm.reserve==11,"pistol inventory")
	check(game.case.sidearm.banished==2 and game.gun.drawn(),"banishments and holster")
	check(game.case.map_pin().distance_to(Vector2(-4.25,-8.36))<.01 and not game.case.unread_back("helena"),"pin and letter")
	check(game.case.goal()=="clock","optional plot keeps the active lead")

func _start() -> void:
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.pt = false
	GameOptions.values.motion = false
	GameOptions.values.flashes = false
	ActState.practice = false
	ActState.folder = "user://line-test-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(ActState.folder)!=OK:
		printerr("FAIL create isolated profile")
		quit(1)
		return
	packed = load("res://scenes/Exterior.tscn")
	var raw := FileAccess.get_file_as_bytes(ORIGINAL)
	var target := ActState.folder.path_join(ActState.FILE)
	var out := FileAccess.open(target,FileAccess.WRITE)
	if out==null or raw.size()<500:
		printerr("FAIL read legacy profile")
		quit(1)
		return
	out.store_buffer(raw)
	out.close()
	check(ActState.exists(),"1.4 profile accepted")
	await _visit()
	check(FileAccess.get_file_as_bytes(target)==raw,"loading does not rewrite the source")
	check(game.hunt.line.change.visible and not game.case.has("token"),"new item available")
	event(KEY_E)
	await wait_ticks(72)
	check(game.hunt.line.speaking and game.hunt.line.subtitle=="Don’t let her hear you.","English subtitles")
	check(not game.hunt.line.change.visible and game.case.has("token"),"answer awards one coin")
	await _visit()
	check(not game.hunt.line.speaking and not game.hunt.line.change.visible,"no stale voice or duplicate item")
	check(game.case.notes.count("token")==1 and game.case.inventory().count("token")==1,"one journal entry")
	event(KEY_E)
	await wait_ticks(597)
	check(game.hunt.line.sequence and not game.case.has("line_survived"),"pending hunt")
	game.checkpoint()
	await _visit()
	check(not game.hunt.hunting() and not game.hunt.line.occupied(),"safe restart of an unfinished pursuit")
	event(KEY_E)
	await wait_ticks(605)
	check(game.hunt.line.sequence and game.hunt.hunting(),"second chance")
	game._unbolt()
	game._front = 1.
	await stand(Vector3(.02,1.577,.51),Vector3(0,3.122,6.2))
	await wait_ticks(7)
	check(not game.locked and not game.hunt.hunting() and game.case.has("line_survived"),"door escape")
	await fresh(true)
	check(not game.locked and game.case.has("line_survived"),"escape survives restart")
	check(not game.hunt.line.speaking and not game.hunt.line.switch.collision_layer,"silent outside")
	game.case.mark("well")
	game.case.mark("vista")
	game._inside()
	await stand(PHONE,game.hunt.line.point())
	await wait_ticks(12)
	event(KEY_E)
	await wait_ticks(92)
	check(game.hunt.line.reply and game.hunt.line.subtitle=="I knocked three times.","reply in English")
	await wait_ticks(606)
	game.checkpoint()
	await fresh(true)
	check(game.case.has("line_reply") and game.case.notes.count("token")==1,"one completed reply")
	check(game.case.sidearm.rounds==4 and game.case.sidearm.reserve==11,"no cost to a peaceful solution")
	await game.shutdown()
	var folder := DirAccess.open(ActState.folder)
	for key in [ActState.FILE,ActState.TEMP,ActState.BACKUP]:
		if folder.file_exists(key):
			folder.remove(key)
	folder = null
	DirAccess.remove_absolute(ActState.folder)
	ActState.folder = "user://"
	print("LINE SAVE TEST | ",checks," checks | ",bad," failures")
	quit(1 if bad else 0)
