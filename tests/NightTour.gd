extends "res://tests/Walkthrough.gd"
## Native recording, four short takes. Skip travel and schedule the creatures
## for repeatable framing, then use the usual physics, HUD, audio and controls.
var shade:ColorRect
var hunt:NightHunt
var gun:Sidearm
const Y := Vector3.UP

func fade(goal:float,n:int) -> void:
	var old := shade.color.a
	for i in n:
		shade.color.a = lerpf(old,goal,smoothstep(0.,1.,(i+1.)/n))
		await physics_frame

func place(spot:Vector3,yaw:float,pitch:float,illuminated:bool) -> void:
	p.clear_input()
	p.position = spot
	p.cinematic_pose(.017,yaw,pitch)
	p.lamp.enabled = illuminated
	p.lamp.follow(p.lens,p.rig,.1,true)
	hunt.warn_time = 0.
	game.hud.overlay.key = ""
	game.hud.overlay.custom_time = 0.
	game.hud.overlay.goal_time = 0.
	game.hud.overlay.found_time = 0.
	game.hud.overlay.age = 61.
	game._last_position = spot
	game._progress = game.case.goal()
	# The recording uses a hard cut. Let the existing GPU rain volumes
	# replenish at the next take, instead of keeping the old screen space.
	game.weather._process(.017)

func follow_head(target:EchoHunter,ticks:int) -> void:
	for i in ticks:
		if not is_instance_valid(target):
			failed = true
			break
		var look := p.lens.global_position.direction_to(target.pose.aim_at())
		var w := smoothstep(0.,1.,(i+1.)/minf(ticks,21.))
		p.target_pitch = lerpf(p.target_pitch,asin(look.y),.41*w)
		p.target_yaw = lerp_angle(p.target_yaw,atan2(-look.x,-look.z),.38*w)
		await physics_frame

func shoot() -> void:
	for down in [true,false]:
		var shot := InputEventMouseButton.new()
		shot.button_index = MOUSE_BUTTON_LEFT
		shot.pressed = down
		root.push_input(shot,true)

func _road() -> void:
	game.case.mark("book")
	game.case.mark("gate")
	game.case.mark("lamp_seen")
	game.case.mark("road_echo")
	game._gate = 1.
	game.gate_left.rotation.y = 1.468
	game.gate_right.rotation.y = -1.435
	place(Vector3(-3.958,.041,29.28),-.155,.044,false)
	await hold(8)
	Input.action_press("forward")
	await fade(0.,18)
	await turn(-.057,.127,65)
	game.storm.strike(382.,0)
	await turn(-.136,.081,64)
	await fade(1.,16)
	Input.action_release("forward")
	report(p.position.z<24. and not game.storm.powered,"Lamps before the generator")

func _case() -> void:
	game.case.mark("front")
	game._inside()
	game.storm.indoor = 1.
	hunt.transition(true)
	place(Vector3(.207,1.583,-1.311),-.117,.044,false)
	await hold(8)
	await fade(0.,16)
	game.hunt._stair_echo()
	await turn(-.076,.185,43)
	await hold(37)
	Input.action_press("forward")
	await turn(-.31,-.131,32)
	Input.action_release("forward")
	await turn(-.238,-.298,32)
	var mark:Vector3 = game.targets.pistol.global_position
	var d := p.lens.global_position.direction_to(mark)
	await turn(atan2(-d.x,-d.z),asin(d.y),26)
	await hold(23)
	report(p.inspect()=="pistol","Reaching the case")
	tap(KEY_E)
	await hold(38)
	report(gun.drawn() and gun.visible and gun.issued==1,"Pistol acquired once")
	await fade(1.,16)

func _watchman() -> void:
	game.case.mark("unlatched")
	game._outside()
	game.storm.indoor = 0.
	game._front = 1.
	game.front.rotation.y = 1.588
	place(Vector3(-2.72,.025,42.07),.07,-.062,false)
	await hold(9)
	var figure := hunt.bring(Vector3(-2.679,.024,36.419),false)
	await fade(0.,16)
	await turn(-.004,.002,32)
	await hold(32)
	tap(KEY_F)
	await follow_head(figure,39)
	Input.action_press("aim")
	await follow_head(figure,36)
	shoot()
	await hold(9)
	report(gun.lethal and game.case.sidearm.banished==1 and gun.shots==1,"Porcelain mask")
	Input.action_release("aim")
	await turn(-.032,-.112,47)
	await fade(1.,16)

func _hound() -> void:
	hunt.clear_wave()
	place(Vector3(-2.656,.018,42.015),.042,.018,false)
	await hold(7)
	var animal := hunt.bring(Vector3(-2.715,.018,35.31),true)
	await fade(0.,16)
	await turn(.036,-.071,39)
	tap(KEY_F)
	await follow_head(animal,65)
	Input.action_press("back")
	await follow_head(animal,57)
	Input.action_release("back")
	await turn(.078,-.111,38)
	report(hunt.safe and animal.mode==EchoHunter.Mode.REPELLED,"Hound retreats under the post")
	await hold(57)
	report(not hunt.hunting() and hunt.wounds==0 and gun.shots==1,"Unarmed escape")
	tap(KEY_R)
	await hold(86)
	report(game.case.sidearm.rounds==7 and game.case.sidearm.reserve==6,"Magazine")
	await fade(1.,27)

func _roll() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.apply_volume()
	seed(203)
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
	game.storm._next = 103.
	game.storm._seeds.seed = 775
	game.audio.rng.seed = 824
	p = game.player
	p.lamp._rng.seed = 717
	gun = game.gun
	hunt = game.hunt
	hunt.normal_spawns = false
	hunt._rng.seed = 3475
	await _road()
	await _case()
	await _watchman()
	await _hound()
	print("NIGHT TOUR • ","FAIL" if failed else "PASS")
	await game.shutdown()
	quit(1 if failed else 0)
