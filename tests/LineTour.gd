extends "res://tests/NightTour.gd"
## Capture one continuous take. A test profile starts after entering the
## house. The ring, both hands, the hunter and the impact use normal gameplay.
func face(point:Vector3,n:int) -> void:
	var dir := p.lens.global_position.direction_to(point)
	await turn(atan2(-dir.x,-dir.z),asin(dir.y),n)

func _roll() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.pt = not "--english" in OS.get_cmdline_user_args()
	GameOptions.apply_volume()
	seed(5238)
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
	for id in ["book","gate","front","inside","stair_echo","case_seen"]:
		game.case.mark(id)
	game._inside()
	game.storm.indoor = 1.
	hunt.transition(true)
	var wire := hunt.line
	place(Vector3(-.699,1.591,-3.122),.001,.039,false)
	await hold(6)
	await fade(0.,24)
	await turn(.12,.087,65)
	await turn(.21,.041,51)
	report(wire.ringing,"The bell rings")
	await face(wire.point(),46)
	tap(KEY_F)
	await hold(28)
	report(p.inspect()=="line","Answering from the landing")
	tap(KEY_E)
	await hold(79)
	report(wire.speaking and game.case.has("token"),"Clara gives the coin")
	await turn(.984,-.25,64)
	await turn(.443,.076,94)
	await turn(.023,.03,69)
	Input.action_press("crouch")
	await hold(37)
	Input.action_press("left")
	await hold(34)
	Input.action_release("left")
	await turn(.035,.074,86)
	await turn(.176,.181,127)
	var figure := wire.current
	report(is_instance_valid(figure) and wire.sequence and p.crouch>.96,"The Listener arrives")
	if not is_instance_valid(figure):
		quit(1)
		return
	await face(figure.pose.aim_at()-Y*.53,52)
	await hold(19)
	await follow_head(figure,87)
	print("REVEAL ",p.position," listener ",figure.position," distance ",figure.distance)
	Input.action_press("toss")
	await turn(.0,-.065,49)
	await hold(22)
	var aim := hunt.token.prediction
	report(aim.is_finite() and aim.z< -7.8 and hunt.token.glove.visible,"Aiming beside the staircase")
	Input.action_release("toss")
	await hold(44)
	print("LANDING ",aim," • real ",hunt.token.landed_at," • trail ",figure.trail," • listener ",figure.position)
	report(figure.diverted>0. and figure.heard_at.distance_to(aim)<.12,"The hunter takes the bait")
	await face(figure.pose.aim_at()-Y*.47,25)
	var best := INF
	for i in 233:
		var d := p.lens.global_position.direction_to(figure.pose.aim_at()-Y*.42)
		p.target_pitch = lerpf(p.target_pitch,asin(d.y),.084)
		p.target_yaw = lerp_angle(p.target_yaw,atan2(-d.x,-d.z),.098)
		best = minf(best,figure.global_position.distance_to(aim))
		if i%40==0:
			print("FOLLOW ",figure.position," pressure ",figure.pressure," looking ",figure.searching)
		await physics_frame
	report(hunt.wounds==0 and best<1.27,"Quiet escape "+str(best))
	Input.action_release("crouch")
	await turn(.047,-.094,43)
	await fade(1.,31)
	print("LINE TOUR • ","FAIL" if failed else "PASS")
	await game.shutdown()
	quit(1 if failed else 0)
