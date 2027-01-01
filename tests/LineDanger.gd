extends "res://tests/Line.gd"
## Trigger her through the phone and take three actual strikes. No damage,
## cooldown, grace period or survival flag is injected by this test.

func answer_and_wait() -> EchoHunter:
	await stand(STEP_IN,wire.point())
	await wait_ticks(12)
	check(p.focus=="line" and wire.switch.collision_layer==4,"live ringing target after entering")
	event(KEY_E)
	await wait_ticks(5)
	check(wire.speaking and not wire.reply and c.has("token"),"first call can be attempted")
	for tick in 650:
		await wait_ticks(1)
		if wire.sequence:
			break
	check(wire.sequence and wire.current!=null,"phone dispatched a listener")
	return wire.current

func face(f:EchoHunter) -> void:
	var direction := p.global_position.direction_to(f.global_position)
	p.cinematic_pose(.016,atan2(-direction.x,-direction.z),0.)

func caught(f:EchoHunter) -> void:
	if not is_instance_valid(f):
		return
	var nearest := INF
	var face_gap := INF
	var impact := INF
	var movement := false
	var committed := false
	var warnings := 0
	var last := -1
	var blocked := 0
	var pain := 0
	var hits := 0
	var cooldown := 0.
	var valid_pause := true
	# Force Lucas to give away his position by walking at the bells.
	# Releasing the control between strikes still leaves him in reach.
	for tick in 1510:
		if not is_instance_valid(f) or h.rewind>0.:
			break
		face(f)
		nearest = minf(nearest,p.global_position.distance_to(f.global_position))
		if f.mode==EchoHunter.Mode.RUSH:
			impact = minf(impact,p.global_position.distance_to(f.global_position))
		face_gap = minf(face_gap,p.lens.global_position.distance_to(f.pose.aim_at()))
		if last!=f.mode:
			last = f.mode
			if last==EchoHunter.Mode.TELL:
				warnings += 1
				committed = false
		if not committed and last==EchoHunter.Mode.TELL and f._committed:
			var previous := f.stimuli
			h._lure(STEP_IN+Vector3(0,0,-3.4))
			if f.stimuli==previous and f.mode==EchoHunter.Mode.TELL and f.diverted==0.:
				blocked += 1
			committed = true
		if f.distance>.78 and not movement:
			Input.action_press("forward")
			movement = true
		elif f.distance<.62 and movement:
			Input.action_release("forward")
			movement = false
		if h.wounds>0 and h.wounds<3 and h.grace>0.:
			cooldown = maxf(cooldown,h.grace)
			if pain>0 and pain<85 and hits!=h.wounds:
				valid_pause = false
		if h.wounds!=hits:
			hits = h.wounds
			pain = 0
			print("LISTENER HIT ",hits," after ",tick," ticks, separation ",f.distance," at ",f.position," player ",p.position," camera ",p.lens.global_position," facing ",f.global_basis.z)
		pain += 1
		await wait_ticks(1)
	Input.action_release("forward")
	print("LISTENER CLOSEST ",nearest," camera to dial ",face_gap," at strike ",impact)
	check(impact<1.6 and impact>.766 and face_gap>.28,"dial in front of camera on contact")
	check(warnings>=3 and blocked>=3,"warning and commitment on every strike")
	check(valid_pause and cooldown>1.9,"damage has a recovery window")
	check(h.wounds==3 and h.rewind>0. and not p.enabled,"third strike actually downs Lucas")
	check(c.transient and not wire.occupied() and not wire.voice.playing,"interrupted line")
	event(KEY_G)
	event(KEY_E)
	await wait_ticks(12)
	check(not cast.flying and not cast.aim and not wire.speaking,"no input during collapse")
	await wait_ticks(161)
	check(not c.transient and p.enabled and p.is_on_floor() and h.wounds==0,"control restored")
	check(game.locked and p.position.distance_to(NightHunt.HOME)<.28,"wake on the correct floor "+str(p.position))
	check(not h.hunting() and not wire.occupied() and h.grace>5.,"room clear on recovery")
	check(c.has("token") and c.notes.count("token")==1 and c.has("line_heard") and not c.has("line_survived"),"progress and retry")
	check(not c.has("unlatched") and not c.has("pistol"),"no automatic unlock or weapon")

func escape(f:EchoHunter) -> void:
	if not is_instance_valid(f):
		return
	# Sound on the far side of the hall wins until Lucas runs.
	h._lure(Vector3(-1.479,1.574,-10.69))
	await wait_ticks(19)
	check(f.diverted>4.5 and f.heard_at.z< -10.,"coin buys time when thrown early")
	face(f)
	Input.action_press("sprint")
	Input.action_press("forward")
	await wait_ticks(13)
	check(p.sprinting and h.noise>.45,"sprint makes noise")
	check(f.seen and f.diverted==0.,"a noisy sprint overrides the diversion")
	Input.action_release("forward")
	Input.action_release("sprint")
	await doorway(false)
	check(c.has("line_survived") and not c.has("line_reply"),"retreat by the real front door")
	check(not h.hunting() and not wire.occupied() and not wire.beacon.visible,"no pursuer or phone outside")
	check(c.notes.count("token")==1 and c.inventory().count("token")==1,"one coin across attempts")
	await doorway(true)
	await stand(STEP_IN,wire.point())
	await wait_ticks(8)
	check(wire.prompt()=="Ouvir de novo","return to a quiet line before the well")
	event(KEY_E)
	await wait_ticks(620)
	check(not h.hunting() and not wire.occupied() and not c.has("line_reply"),"replay does not repeat the attack or reveal the second message")
	check(c.goal()=="marks" and not c.has("pistol"),"normal case route is intact")

func _start() -> void:
	await prepare_line()
	game.door_slammed.connect(func(): slam_count += 1)
	await interact("book")
	await interact("gate",true)
	await wait_ticks(165)
	await interact("front")
	await wait_ticks(69)
	await doorway(true)
	var first := await answer_and_wait()
	await caught(first)
	var second := await answer_and_wait()
	await escape(second)
	print("LINE DANGER TEST | ",checks," checks | ",bad," failures")
	await game.shutdown()
	quit(1 if bad else 0)
