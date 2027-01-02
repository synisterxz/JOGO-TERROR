extends "res://tests/SaveGame.gd"
## Reload inside both concealed rooms, during a slide, after the relay and
## in the footprints of furniture that changed since the previous build.
const Stops := preload("res://tests/HouseRoute.gd")
const UPPER_PIN := Vector2(10.69,-15.62)
const LOWER_PIN := Vector2(-9.73,-7.31)
const SITE_PIN := Vector2(-22.,43.)

func _aim(key:String) -> void:
	await stand(Stops.STOPS[key],game.targets[key].global_position)
	await wait_ticks(3)
	check(p.inspect()==key,"ray "+key+" got "+p.inspect())
	event(KEY_E)
	await wait_ticks(3)
	if paused:
		event(KEY_ESCAPE)
		await wait_ticks(4)
	check(game.case.has(key),"claimed "+key)

func _restore_in_room(key:String) -> void:
	var saved := p.position
	game.checkpoint()
	check(ActState.exists(),"valid save at "+key)
	await fresh(true)
	check(p.position.distance_to(saved)<.115,"pose "+key+" "+str(p.position))
	check(game.locked and game.case.indoors() and game.case.sheet_key()=="upper","upper "+key)
	check(game.case.map_pin().distance_to(UPPER_PIN)<.001,"upper map pin")
	check(game.case.map_pins.get("floor",Vector2.INF).distance_to(LOWER_PIN)<.001,"lower map pin")
	check(game.case.map_pins.get("site",Vector2.INF).distance_to(SITE_PIN)<.001,"outside map pin")
	check(game.hunt.roaming() and game.hunt.lock.position.distance_to(p.position)>4.,"roamer returns at distance")
	check(game.hunt.wounds==0 and game.hunt.grace>.5,"safe start")
	check(game.case.has(key) and game.targets[key].collision_layer==0,"no duplicate "+key)
	for action:String in ManorWings.ACCESS:
		var name_of:String = ManorWings.ACCESS[action][0]
		var leaf:Node3D = game.manor.get_node(name_of)
		check((leaf.get_node("Solids").collision_layer==0)==game.case.has(action),"door "+action)
		if game.case.has(action) and action not in ["service_gate","upstairs"]:
			var final_pos:Vector3 = game.manor.starts[action]+ManorWings.ACCESS[action][1]
			check(leaf.position.is_equal_approx(final_pos),"panel transform "+action)
	for item:String in ManorWings.PART:
		if game.case.has(item):
			check(not game.manor.get_node(ManorWings.PART[item]).visible,"hidden "+item)
			check(game.case.notes.count(item)==1 and game.case.inventory().count(item)==1,"single inventory item "+item)

func _start() -> void:
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.motion = false
	GameOptions.values.flashes = false
	ActState.practice = false
	ActState.folder = "user://manor-test-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(ActState.folder)!=OK:
		printerr("FAIL isolated save slot")
		quit(1)
		return
	packed = load("res://scenes/Exterior.tscn")
	await fresh(false)
	var c := game.case
	check(c.put_pin(SITE_PIN),"site pin")
	for key in ActState.ROUTE:
		c.mark(key)
		if key=="helena":
			break
	await stand(Stops.BASE,game.targets.clock.global_position)
	game._inside()
	c.update_floor(p.position)
	check(c.put_pin(LOWER_PIN),"floor pin")
	check(not c.put_pin(Vector2(-11.7,-.43)),"keep unused corner out of map")
	check(not c.missing("rig").is_empty(),"well locked")
	await _aim("upstairs")
	await wait_ticks(70)
	check(c.put_pin(UPPER_PIN),"upper pin")
	await _aim("mobile")
	await wait_ticks(11)
	check(game.hunt.roaming(),"awake after the mobile")
	await _aim("aria")
	await _aim("archive")
	check(not game.manor.sliding.is_empty(),"slide in progress")
	await _restore_in_room("archive")
	check(game.case.goal()=="braid","archive objective")
	await _aim("braid")
	await _restore_in_room("braid")
	await _aim("cases_exit")
	await _aim("bobbin")
	await _aim("emulsion")
	await wait_ticks(86)
	await _aim("handle")
	await _restore_in_room("handle")
	check(not game.case.spare_winch() and game.case.missing("rig")=="reserve","power missing")
	await _aim("red_exit")
	await _aim("service_gate")
	await wait_ticks(66)
	await _aim("reserve")
	check(game.case.spare_winch() and not game.case.has("generator"),"alternative power")
	game.checkpoint()
	await fresh(true)
	check(game.case.sheet_key()=="floor" and game.case.map_pin().distance_to(LOWER_PIN)<.001,"lower map restored")
	check(game.storm.powered and game.manor.get_node("Pilot").visible,"relay persists")
	check(game.case.goal()=="rig" and game.case.marker()=="exit_house","return to well")
	check(game.case.missing("rig").is_empty() and game.case.missing("well")=="rig","ready to assemble")
	# Synthetic pose in the recess. Capture with no physics tick between
	# writing the bad position and saving so recovery is actually exercised.
	p.position = Vector3(-1.927,4.93,-13.57)
	game.checkpoint()
	await fresh(true)
	check(p.position.distance_to(Vector3(-1.927,4.93,-13.57))>.634,"recovered from bookshelf "+str(p.position))
	check(game.case.sheet_key()=="upper" and game.case.spare_winch(),"recover on same level")
	check(not p.test_move(p.global_transform,Vector3.UP*.022),"no overlap")
	await game.shutdown()
	var directory := DirAccess.open(ActState.folder)
	for key in [ActState.FILE,ActState.TEMP,ActState.BACKUP]:
		if directory.file_exists(key):
			directory.remove(key)
	directory = null
	DirAccess.remove_absolute(ActState.folder)
	ActState.folder = "user://"
	print("MANOR SAVE | ",checks," checks | ",bad," failures")
	quit(1 if bad else 0)
