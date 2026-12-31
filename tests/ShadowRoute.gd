extends "res://tests/SaveGame.gd"
## Cover both routes with independent practice data. This save uses the setter
## from v1.3.0. No part of an installed user's profile is read by this test.
const SAMPLE := "res://tests/fixtures/ato-i-1.3.0.json"
const Y := Vector3.UP

func _start() -> void:
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.flashes = false
	GameOptions.values.motion = false
	ActState.practice = false
	ActState.folder = "user://night-test-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(ActState.folder)!=OK:
		printerr("FAIL create isolated profile")
		quit(1)
		return
	packed = load("res://scenes/Exterior.tscn")
	await fresh(false)
	var hunt := game.hunt
	hunt._rng.seed = 204
	await wait_ticks(336)
	check(game.case.has("road_echo"),"appearance before puzzles")
	check(hunt.foes.size()==1 and hunt.foes[0].phantom,"nonlethal silhouette")
	check(game.score.room.stream.loop and game.score.pursuit.stream.loop,"looped score")
	check(game.score.room.bus==&"Music" and game.score.pursuit.bus==&"Music","music setting controls gameplay")
	await wait_ticks(394)
	check(hunt.foes.is_empty(),"apparition has left")
	check(not game.case.has("pistol") and hunt.wounds==0,"no weapon needed on arrival")
	await stand(Vector3(-2.64,.085,105.52),Vector3(-4.,1.68,95.))
	await wait_ticks(21)
	check(game.case.has("first_hunt") and hunt.hunting(),"unarmed roadside hunt")
	if hunt.hunting():
		var monster := hunt.foes[0]
		var at := monster.global_position
		p.lamp.enabled = true
		await stand(p.position+Y*.013,monster.pose.aim_at())
		await wait_ticks(34)
		game.hud.open("map")
		var age0 := monster.age
		var mix0 := game.score.clock
		await wait_ticks(14)
		check(monster.age==age0 and game.score.clock==mix0,"map pauses even mid-hunt")
		game.hud.resume()
		check(hunt.grace>1.,"short protection on resume")
		await wait_ticks(276)
		check(not hunt.hunting() and hunt.wounds==0 and at.is_finite(),"real road encounter repelled without firing")
	await game.shutdown()
	game.queue_free()
	await process_frame
	await process_frame
	var original := FileAccess.get_file_as_bytes(SAMPLE)
	var target := ActState.folder.path_join(ActState.FILE)
	var file := FileAccess.open(target,FileAccess.WRITE)
	check(file!=null and original.size()>128,"fixture")
	file.store_buffer(original)
	file.close()
	check(ActState.exists(),"1.3 save accepted")
	await fresh(true)
	var state := game.case
	check(game.locked and game.house.active and state.goal()=="clock","original house lead")
	check(state.boards.clock.moves==1 and state.boards.clock["values"][0]==1,"clock in progress")
	check(state.map_pin().distance_to(Vector2(-4.25,-8.36))<.01 and not state.unread_back("helena"),"annotation states")
	check(p.lamp.enabled and p.lamp.spares==2 and absf(p.lamp.charge-.615)<.002,"battery preserved")
	check(not game.gun.drawn() and state.sidearm.rounds==0 and game.lights.cabinet.get_node("Pistol").visible,
		"no duplicated handgun on migrated checkpoint")
	check(original==FileAccess.get_file_as_bytes(target),"migrating did not rewrite original")
	await stand(Vector3(.794,1.575,-2.493),game.targets.pistol.global_position)
	check(p.focus=="pistol","case aim on legacy visit")
	event(KEY_E)
	await wait_ticks(31)
	check(state.has("pistol") and state.sidearm.rounds==7 and state.sidearm.reserve==7,"pickup")
	check(state.notes[0]=="pistol" and not paused,"the case note never interrupts combat")
	var chamber := game.gun
	check(chamber.fire(),"single shot in house")
	await wait_ticks(28)
	event(KEY_1)
	await wait_ticks(32)
	check(not chamber.drawn() and state.sidearm.rounds==6,"holstered pistol")
	await wait_ticks(203)
	check(state.has("stair_echo"),"stair apparition after first visit")
	game.checkpoint()
	await fresh(true)
	state = game.case
	check(state.has("pistol") and not game.gun.drawn() and state.sidearm.rounds==6 and state.sidearm.reserve==7,
		"rounds and holster persisted")
	check(game.targets.pistol.collision_layer==0 and not game.lights.cabinet.get_node("Pistol").visible,"display now empty")
	check(state.has("stair_echo") and state.boards.clock.moves==1,"haunt and work persisted")
	check(state.notes.count("pistol")==1,"only one note from the case")
	game.hud.open("bag")
	game.hud.desk._act("item_pistol")
	check(paused and game.hud.desk.page=="journal" and game.hud.desk.selected=="pistol","read note directly from pistol")
	game.hud.resume()
	# Exit at the actual door, then walk far enough from all porch lights.
	state.mark("clock")
	await stand(Vector3(0.,1.58,-1.49),game.targets.front.global_position)
	event(KEY_E)
	await wait_ticks(73)
	check(state.has("unlatched"),"door unlocked")
	await stand(Vector3(0.,1.6,.74),Vector3(1.,1.4,7.6))
	check(not game.locked and not state.indoors(),"threshold")
	await stand(Vector3(2.4,.29,8.36),Vector3(13.,1.71,8.2))
	await wait_ticks(169)
	check(game.hunt.hunting() and state.has("animal_return") and state.has("heard_hound"),"first return guarantees hound")
	check(game.gun.shots==0 and state.sidearm.rounds==6,"no accidental attack on resume")
	check(game.score.intensity>.1,"adaptive combat audio")
	game.hunt.normal_spawns = false
	game.hunt.clear_wave()
	game._use("cache_east")
	await wait_ticks(5)
	game.checkpoint()
	await fresh(true)
	check(not game.locked and game.case.has("cache_east") and not game.lights.caches.cache_east.visible,
		"pouch removed after read")
	check(game.case.sidearm.reserve==12 and p.is_on_floor(),"pouch restored exactly once")
	var test_state := ActState.new()
	test_state._read_sidearm({"rounds":771,"drawn":true,"reserve":-44,"banished":"oops"})
	check(test_state.sidearm.rounds==0 and not test_state.sidearm.drawn and test_state.sidearm.reserve==0,
		"malformed optional state cannot award weapon")
	test_state.mark("pistol")
	test_state._read_sidearm({"drawn":"false","rounds":201,"reserve":5})
	check(not test_state.sidearm.drawn and test_state.sidearm.rounds==7,"magazine bound")
	await game.shutdown()
	var profile := DirAccess.open(ActState.folder)
	for key in [ActState.FILE,ActState.TEMP,ActState.BACKUP]:
		if profile.file_exists(key):
			profile.remove(key)
	profile = null
	DirAccess.remove_absolute(ActState.folder)
	ActState.folder = "user://"
	print("SHADOW ROUTE TEST | ",checks," checks | ",bad," failures")
	quit(1 if bad else 0)
