extends "res://tests/LineTour.gd"
## Reproducible gameplay for the release film. The test save starts with
## the music box playing and the pistol holstered. Once the lock is awake
## the same live character follows the player. No forced stagger or damage.
var ward:HouseLock

func _roll() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.pt = not "--english" in OS.get_cmdline_user_args()
	GameOptions.apply_volume()
	seed(2158)
	var cover := CanvasLayer.new()
	cover.layer = 31
	root.add_child(cover)
	shade = ColorRect.new()
	shade.color = Color.BLACK
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game = load("res://scenes/Exterior.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game._intro = true
	game.storm._next = 100.
	game.storm._seeds.seed = 773
	game.audio.rng.seed = 824
	p = game.player
	p.lamp._rng.seed = 169
	gun = game.gun
	hunt = game.hunt
	hunt._rng.seed = 415
	hunt.normal_spawns = false
	for id in ["book","gate","front","inside","stair_echo","case_seen","marks","clock","helena","upstairs","mobile","aria","pistol"]:
		game.case.mark(id)
	game.case.sidearm.drawn = false
	game.case.sidearm.rounds = 7
	game.case.sidearm.reserve = 7
	game._inside()
	game.storm.indoor = 1.
	hunt.transition(true)
	game.manor.restore()
	var start := Engine.get_physics_frames()
	place(Vector3(.038,4.942,-8.693),.21,-.04,false)
	await hold(8)
	await fade(0.,20)
	tap(KEY_F)
	await turn(.002,.012,52)
	Input.action_press("forward")
	await turn(.002,-.024,70)
	Input.action_release("forward")
	await face(game.targets.archive.global_position,36)
	await hold(15)
	report(p.inspect()=="archive" and gun.torch.tool.visible,"Sun on the bookcase")
	tap(KEY_E)
	await hold(27)
	hunt.normal_spawns = true
	await turn(-.039,.026,71)
	ward = hunt.lock
	report(game.case.has("archive") and game.manor.sliding.is_empty() and is_instance_valid(ward),"Open archive")
	if not ward or failed:
		await finish(start)
		return
	await turn(-.212,.019,28)
	await face(ward.pose.aim_at(),54)
	await follow_head(ward,32)
	for i in 150:
		if ward.distance<3.64 and ward.seen:
			break
		await follow_head(ward,1)
	report(ward.distance<4.6 and ward.seen,"Heard the bookcase "+str(ward.distance))
	tap(KEY_V)
	await hold(21)
	report(ward.remaining>2.9 and ward.stuns==1,"Flash on mask")
	await turn(.01,-.001,41)
	Input.action_press("forward")
	await turn(.017,-.05,82)
	Input.action_release("forward")
	await turn(-1.064,-.042,46)
	report(p.position.z< -14.52,"Through the passage")
	tap(KEY_1)
	await turn(-3.107,.037,53)
	await follow_head(ward,35)
	for j in 260:
		if ward.distance<3.73 and ward.seen and ward.immune<=0.:
			break
		await follow_head(ward,1)
	report(ward.seen and ward.immune<=0. and ward.remaining<=0.,"He is up again "+str(ward.distance))
	Input.action_press("aim")
	await follow_head(ward,26)
	shoot()
	await hold(9)
	Input.action_release("aim")
	report(gun.shots==1 and ward.remaining>4.67 and ward.stuns==2 and ward.life>0,"Mask hit and still alive")
	await turn(-3.02,-.047,31)
	await turn(-1.677,-.083,54)
	Input.action_press("forward")
	await turn(-1.587,-.028,66)
	Input.action_release("forward")
	await face(game.targets.cases_exit.global_position,33)
	await hold(19)
	report(p.inspect()=="cases_exit","Return panel")
	tap(KEY_E)
	await hold(44)
	var gap := p.lens.global_position.direction_to(Vector3(6.1,6.303,-15.681))
	await turn(atan2(-gap.x,-gap.z),asin(gap.y),22)
	Input.action_press("forward")
	await hold(63)
	await fade(1.,24)
	Input.action_release("forward")
	report(game.case.has("cases_exit") and p.position.x>4.57,"Out to the side corridor")
	report(hunt.wounds==0 and game.case.sidearm.banished==0,"Escape")
	await finish(start)

func finish(start:int) -> void:
	var ticks := Engine.get_physics_frames()-start
	print("MANOR TOUR • ","FAIL" if failed else "PASS"," • ",ticks," ticks")
	await game.shutdown()
	quit(1 if failed else 0)
