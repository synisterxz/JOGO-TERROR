extends "res://tests/HouseRoute.gd"
## The new campaign. Follow the quest with real controls, including ascent,
## hidden doors, the permanent pursuer and service stair. Traversal drives
## Lucas to each ground-floor and outdoor interaction on foot as well.
var encountered := false
var survived := false

func use_at(key:String) -> bool:
	if not await super.use_at(key):
		return false
	if key=="aria":
		encountered = game.hunt.roaming() and state.has("ward_seen")
		check(encountered,"pursuit during the investigation")
	if key=="perch":
		survived = game.hunt.safe and game.hunt.roaming()
		check(survived,"shelter during pursuit")
	return true

func _start() -> void:
	seed(178229)
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.motion = false
	await first_visit()
	state = game.case
	check(await _leave_living_room(),"walk to hall")
	await survey_house()
	await walk_house()
	check(visited==13 and encountered and survived,"pursuit route")
	if visited==13:
		var enemy := game.hunt.lock
		await doorway(false)
		check(not game.hunt.roaming() and not enemy.visible,"stays inside")
		check(state.marker()=="well" and state.goal()=="rig","go to well")
		await well_and_return(true)
		check(enemy==game.hunt.lock and not game.hunt.roaming(),"the same pursuer until the ending")
	print("MANOR RUN | ",roundi(state.distance)," m | ",state.time_label()," | ",recoveries," recoveries | ",steps+visited," interactions | ",travelled," ticks inside | ",bad," failures")
	await game.shutdown()
	quit(1 if bad else 0)

func _leave_living_room() -> bool:
	nav.prepare(p.get_world_3d(),999)
	return await walk(BASE)
