extends "res://tests/Walkthrough.gd"
## Record an in-engine tour. The two dark cuts jump ahead in the case,
## first to an open gate, then to the ground floor. No checkpoint is written.
const WORLD := preload("res://scenes/Exterior.tscn")
var shade:ColorRect
var desk:Investigation

func _cut(end:float,ticks:int) -> void:
	var start := shade.color.a
	for i in ticks:
		shade.color.a = lerpf(start,end,smoothstep(0.,float(ticks),float(i+1)))
		await physics_frame

func _hold_backdrop() -> void:
	if DisplayServer.get_name()=="headless":
		return
	# The world stays paused behind the notebook. Cache the last camera image
	# for this recording so static pages do not re-render the forest each frame.
	var still := Sprite2D.new()
	still.centered = false
	still.texture = ImageTexture.create_from_image(root.get_texture().get_image())
	root.add_child(still)
	root.disable_3d = true

func _needle(at:Vector2) -> void:
	desk.atlas.refresh(game.case,p,"",desk.hot)
	var pt := desk.atlas.project(at)+desk.atlas.AREA.position
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = desk.anchor+pt*desk.zoom
		e.button_index = MOUSE_BUTTON_RIGHT
		e.pressed = down
		desk.handle(e)
	report(game.case.map_pin().distance_to(at)<.02,"Place pin")

func _marker(id:String) -> void:
	for lead in ActState.ROUTE:
		if not game.case.has(lead):
			game.case.mark(lead)
		if lead==id:
			break

func _roll() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.apply_volume()
	seed(51486)
	var cover := CanvasLayer.new()
	cover.layer = 14
	root.add_child(cover)
	shade = ColorRect.new()
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.color = Color(0.,0.,0.,0.)
	cover.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var menu := load("res://scenes/MainMenu.tscn").instantiate() as Control
	root.add_child(menu)
	current_scene = menu
	await hold(212)
	# Load before timing the cut so disk speed cannot stretch this take.
	assert(WORLD.can_instantiate())
	menu._load_game()
	var limit := Time.get_ticks_msec()+65000
	while not current_scene is Act1Manager and Time.get_ticks_msec()<limit:
		await process_frame
	if not current_scene is Act1Manager:
		printerr("FAIL starting the game")
		quit(1)
		return
	game = current_scene
	p = game.player
	desk = game.hud.desk
	game.storm._seeds.seed = 41
	game.storm._next = 65.
	game.audio.rng.seed = 7105
	p.lamp._rng.seed = 1251
	await hold(115)
	tap(KEY_F)
	await turn(-PI*.25,-.234,38)
	Input.action_press("right")
	Input.action_press("forward")
	await hold(74)
	Input.action_release("right")
	Input.action_release("forward")
	await turn(0.,-.528,47)
	await hold(25)
	report(p.focus=="trunk","Approach")
	_hold_backdrop()
	tap(KEY_E)
	await hold(116)
	report(paused and desk.selected=="trunk","Envelope")
	tap(KEY_F)
	await hold(100)
	report(desk.verso,"Turn")
	await _cut(1.,16)
	_marker("gate")
	tap(KEY_M)
	await hold(6)
	tap(KEY_D)
	await _cut(0.,16)
	await hold(43)
	_needle(Vector2(-74.,19.))
	await hold(67)
	report(desk.page=="map" and game.case.pinned=="rain","Trace")
	for i in 3:
		tap(KEY_PLUS)
		await hold(10)
	tap(KEY_A)
	tap(KEY_D)
	await hold(68)
	report(desk.atlas.step==3 and game.case.pinned=="rain","Magnify")
	tap(KEY_0)
	await hold(32)
	await _cut(1.,16)
	_marker("helena")
	p.position = Vector3(-4.35,1.56,-1.82)
	game.hud.open("map")
	await _cut(0.,16)
	await hold(43)
	_needle(Vector2(-4.4,-8.5))
	await hold(70)
	report(game.case.has("inside") and desk.page=="map","Plan")
	game.hud.open("record","helena")
	tap(KEY_TAB)
	tap(KEY_2)
	await hold(114)
	report(desk.shelf==1 and desk.selected=="helena","Correspondence")
	tap(KEY_F)
	await hold(92)
	tap(KEY_V)
	await hold(161)
	report(desk.reading and desk.verso and not game.case.unread_back("helena"),"Reader")
	await _cut(1.,33)
	print("INTERFACE TOUR • ","FAIL" if failed else "PASS")
	desk._silence()
	desk.rain.stop()
	game.audio.stop_all()
	quit(1 if failed else 0)
