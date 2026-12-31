extends "res://tests/ActI.gd"
## Repeat the entire story with real press, hold, cancellation and release
## events. Check that every alternate method leaves a playable case file.
var opened := 0
var negatives := 0

func _hold(ticks:int) -> void:
	Input.action_press("force_latch")
	await wait_ticks(ticks)
	Input.action_release("force_latch")
	await wait_ticks(3)

func interact(id: String, board := false, solved_id := "") -> void:
	var h := game.hunt
	var photogram := id in h.silver.FRAMES
	if (not photogram and id not in h.FORCE) or game.case.has(id):
		await super.interact(id,board,solved_id)
		if id=="tv":
			check(opened==h.FORCE.size() and negatives==h.silver.FRAMES.size(),"all alternate paths")
			print("ALTERNATE • ",opened," noisy latches • ",negatives," negatives")
		return
	if paused:
		game.hud.resume()
	var target:Area3D = game.targets[id]
	var point:Vector3 = Route.POINTS[id]
	if id=="album_wall":
		point = Vector3(-3.475,1.575,-4.759)
	await stand(point,target.global_position)
	check(p.inspect()==id and h.forceable(id),"available %s got %s, p=%s"%[id,p.inspect(),p.position])
	if photogram:
		p.lamp.charge = 1.
		p.lamp.enabled = false
		await _hold(16)
		check(h.force_time==0. and not game.case.has(id),"the print stays dark "+id)
		p.lamp.enabled = true
		p.lamp.follow(p.lens,p.rig,.016,true)
		await wait_ticks(6)
	if id in ["gate","album"]:
		Input.action_press("force_latch")
		await wait_ticks(43)
		check(h.force_time>.1 and h.force_time<.8 and not game.case.has(id),"partial hold "+id)
		Input.action_release("force_latch")
		await wait_ticks(4)
		check(h.force_time==0. and not game.case.has(id),"cancel "+id)
	var before := p.lamp.charge
	await _hold(148 if photogram else 95)
	check(not paused and not desk.visible,"no board for "+id)
	check(game.case.has(id) and game.case.has(("exposed_" if photogram else "forced_")+id),"world updated "+id)
	check(not h.forceable(id),"one-shot "+id)
	if id in ActState.FIELD_WORK:
		check(game.case.has(ActState.FIELD_WORK[id]),"bench recorded "+id)
	if id in CaseFile.RECORDS:
		check(id in game.case.notes,"evidence "+id)
	if id in game.finds:
		check(not game.finds[id].visible,"taken "+id)
	if photogram:
		check(before-p.lamp.charge>=.028 and h.silver.sheets[id].visible,"light cost and image "+id)
		negatives += 1
	else:
		opened += 1
	print("SHORTCUT ",id," • ",game.case.goal())
	steps += 1
