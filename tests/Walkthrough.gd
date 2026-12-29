extends SceneTree
## Two spoiler-free gameplay takes with a single edit between the road and the
## powered avenue. Both use LucasController, normal collision and real E/F.
var game: Act1Manager
var p: LucasController
var failed := false
const WALK := [Vector2(-4.35,21.8),Vector2(-3.93,18.6),Vector2(-2.43,13.81),
	Vector2(-2.04,11.06),Vector2(-.13,5.90),Vector2(0,3.03),Vector2(0,1.70)]

func _init() -> void:
	call_deferred("_roll")

func tap(code: Key) -> void:
	for down in [true,false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = down
		root.push_input(ev,true)

func report(expected: bool, beat: String) -> void:
	print(beat," ",p.position," ",p.focus," ok=",expected)
	if not expected:
		failed = true

func turn(yaw: float, pitch: float, ticks: int) -> void:
	var old := Vector2(p.target_yaw,p.target_pitch)
	for i in ticks:
		var ease := smoothstep(0.,ticks*.95,i)
		p.target_yaw = lerp_angle(old.x,yaw,ease)
		p.target_pitch = lerpf(old.y,pitch,ease)
		await physics_frame

func hold(ticks: int) -> void:
	for i in ticks:
		await physics_frame

func take_one() -> void:
	await hold(136)
	tap(KEY_F)
	await turn(-PI*.25,-.234,38)
	Input.action_press("right")
	Input.action_press("forward")
	await hold(74)
	Input.action_release("right")
	Input.action_release("forward")
	await turn(0.,-.528,47)
	await hold(22)
	report(p.focus=="trunk","Road")
	tap(KEY_E)
	await hold(13)
	report(paused and game.hud.desk.selected=="trunk","Envelope")
	await hold(165)
	if paused:
		game.hud.resume()

func take_two() -> void:
	for id in ActState.ROUTE:
		if id=="front":
			break
		game.case.mark(id)
	game.case.mark("lodge_seen")
	game.case.mark("lamp_seen")
	game.case.mark("porch_seen")
	game.case.past = {"p":[-4.188,.003,26.58],"yaw":-.132,"pitch":.066,
		"enabled":false,"charge":.77,"spares":4}
	game._restore()
	game.hud.overlay.key = ""
	game.hud.overlay.goal_time = 0.
	game.hud.overlay.age = 30.
	game.hud.overlay.fade_to_black = 1.
	game._progress = "front"
	game._last_position = p.position
	for i in 27:
		game.hud.overlay.fade_to_black = 1.-smoothstep(1.,26.,i)
		await physics_frame
	var segment := 0
	var flashed := false
	Input.action_press("forward")
	for i in 826:
		if i==59:
			Input.action_press("sprint")
		if i==216:
			Input.action_release("sprint")
		if i==209:
			tap(KEY_F)
		var place := Vector2(p.position.x,p.position.z)
		var diff: Vector2 = WALK[segment]-place
		var distance := diff.length()
		var steer := diff.normalized()
		if segment<WALK.size()-1 and distance<2.75:
			var ahead: Vector2 = WALK[segment+1]-WALK[segment]
			steer = (diff+ahead.normalized()*(2.75-distance)).normalized()
		p.target_yaw = lerp_angle(p.target_yaw,atan2(-steer.x,-steer.y),.118)
		var z := place.y
		var look := .073-.124*smoothstep(0.,2.6,float(i)/60.)
		look += .167*(1.-smoothstep(17.5,25.2,z))
		look += .136*(1.-smoothstep(6.,13.,z))
		look -= .414*(1.-smoothstep(1.7,6.2,z))
		p.target_pitch = lerpf(p.target_pitch,look,.073)
		if z<18.59 and not flashed:
			game.storm.strike(421.0,0)
			flashed = true
		if distance<(.18 if segment==WALK.size()-1 else .65):
			segment += 1
			if segment==WALK.size():
				break
		await physics_frame
	Input.action_release("forward")
	Input.action_release("sprint")
	await turn(0.,-.199,43)
	report(p.focus=="front","Front")
	tap(KEY_E)
	await hold(71)
	report(game.case.has("front"),"Key")
	Input.action_press("forward")
	await turn(0.,.043,64)
	Input.action_release("forward")
	await hold(91)
	report(game.locked and game.cut=="","Crossed")
	Input.action_press("forward")
	await turn(.036,.076,53)
	Input.action_release("forward")
	await turn(.521,-.255,53)
	await hold(39)
	report(p.focus=="marks","Pencil marks")
	await turn(PI*.5,-.084,70)
	Input.action_press("forward")
	await hold(71)
	Input.action_release("forward")
	await turn(.94,-.143,97)
	report(SitePlan.room(p.position)=="living","Living room")
	await hold(26)
	for i in 42:
		game.hud.overlay.fade_to_black = smoothstep(0.,39.,i)
		await physics_frame

func _roll() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.pt = not "--english" in OS.get_cmdline_user_args()
	GameOptions.apply_volume()
	seed(51486)
	game = load("res://scenes/Exterior.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	p = game.player
	game.storm._seeds.seed = 41
	game.storm._next = 65.
	game.audio.rng.seed = 7105
	p.lamp._rng.seed = 1251
	await take_one()
	await take_two()
	print("VIDEO TEST • ","FAIL" if failed else "PASS")
	if Engine.get_write_movie_path()=="":
		await game.shutdown()
	else:
		game.audio.stop_all()
	quit(1 if failed else 0)

