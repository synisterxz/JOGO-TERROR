extends "res://tests/Traversal.gd"
## Verify the path from the indoor recovery point with the normal controller.
## Start in the office shortly before the last corridor investigation.
func _start() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	game = load("res://scenes/Exterior.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	p = game.player
	desk = game.hud.desk
	game.storm._next = 999.
	game.hunt._rng.seed = 521
	for lead in ActState.ROUTE:
		game.case.mark(lead)
		if lead=="drawer":
			break
	game.case.mark("unlatched")
	game.case.mark("stair_echo")
	game.case.mark("case_seen")
	game._inside()
	game._refresh()
	p.position = Route.POINTS.drawer
	p.lamp.enabled = false
	await wait_ticks(10)
	var h := game.hunt
	h.wounds = 2
	h.grace = 0.
	var watcher := h.bring(Vector3(5.681,1.59,-4.541),false)
	var warned := false
	for i in 317:
		await physics_frame
		warned = warned or watcher.mode==EchoHunter.Mode.TELL
		if watcher.mode==EchoHunter.Mode.RUSH:
			break
	check(warned and watcher.mode==EchoHunter.Mode.RUSH and p.enabled,"third strike begins as Lucas leaves the office")
	if watcher.mode==EchoHunter.Mode.RUSH:
		await interact("inventory")
		check(recoveries==1 and game.locked and game.house.active,"one recovery inside the house")
		check(p.enabled and p.is_on_floor() and not game.case.transient,"control returned on the floor")
		check(game.case.has("drawer") and game.case.has("inventory") and walked>90,"continued on foot, no progress lost")
	print("WAKE TEST | ",recoveries," recovery | ",walked," walking ticks | ",bad," failures")
	await game.shutdown()
	quit(1 if bad else 0)
