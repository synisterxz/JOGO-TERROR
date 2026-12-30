extends "res://tests/InterfaceTour.gd"
## Short native gameplay recording with time cuts. Practice mode cannot touch
## the player's save. Every gesture is handled by the real notebook controls.
const H := preload("res://scripts/WorkHands.gd")
const Art := preload("res://scripts/WorkArt.gd")
var cursor: Polygon2D
var cover: CanvasLayer
var last := Vector2(1005,437)

func point_at(at: Vector2,pressed: bool) -> void:
	last = at
	cursor.position = desk.anchor+at*desk.zoom
	cursor.scale = Vector2.ONE*desk.zoom
	cursor.color = Color("e5b574") if pressed else Color("fff2d7")
	var ev := InputEventMouseMotion.new()
	ev.position = cursor.position
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	desk.handle(ev)

func button(down: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.position = cursor.position
	ev.pressed = down
	ev.button_index = MOUSE_BUTTON_LEFT
	desk.handle(ev)
	cursor.color = Color("e5b574") if down else Color("fff2d7")

func slide(at:Vector2,steps:int,pressed:=false) -> void:
	var old := last
	for j in steps:
		point_at(old.lerp(at,smoothstep(0.,float(steps),float(j+1))),pressed)
		await physics_frame

func drag(a:Vector2,b:Vector2,ticks:int) -> void:
	await slide(a,14)
	button(true)
	await hold(4)
	await slide(b,ticks,true)
	button(false)
	await hold(9)

func change(id:String) -> void:
	await _cut(1.,10)
	game.hud.open("puzzle",id)
	await hold(6)
	report(desk.puzzle and desk.puzzle.id==id,"Open "+id)
	cursor.show()
	await _cut(0.,11)
	await hold(14)

func stage(spot: Vector3,yaw:float,pitch:float) -> void:
	game.case.past = {"p":[spot.x,spot.y,spot.z],"yaw":yaw,"pitch":pitch,"enabled":true,"charge":.81,"spares":3}
	game._restore()
	game._refresh()
	game._progress = game.case.goal()
	game._last_position = p.position
	game.hud.overlay.age = 59.
	game.hud.overlay.key = ""
	game.hud.overlay.goal_time = 0.
	game.hud.overlay.found_time = 0.

func _roll() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.pt = true
	GameOptions.apply_volume()
	seed(923)
	cover = CanvasLayer.new()
	cover.layer = 15
	root.add_child(cover)
	cursor = Polygon2D.new()
	cursor.polygon = PackedVector2Array([Vector2(0,0),Vector2(2,26),Vector2(8,20),Vector2(13,30),Vector2(18,27),Vector2(13,17),Vector2(22,16)])
	cover.add_child(cursor)
	cursor.hide()
	shade = ColorRect.new()
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.color = Color.BLACK
	cover.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game = WORLD.instantiate()
	root.add_child(game)
	current_scene = game
	p = game.player
	desk = game.hud.desk
	game.storm._seeds.seed = 41
	game.storm._next = 65.
	game.audio.rng.seed = 7105
	p.lamp._rng.seed = 1251
	_marker("gate")
	stage(Vector3(-3.17,.035,19.81),-.125,.253)
	game.case.mark("lamp_seen")
	await hold(5)
	Input.action_press("forward")
	await _cut(0.,18)
	await turn(-.19,.103,103)
	await hold(24)
	tap(KEY_Q)
	await hold(65)
	Input.action_release("forward")
	report(game.case.goal()=="front" and p.position.z<14.,"Avenue")
	await _cut(1.,13)
	_marker("helena")
	stage(Vector3(.0,1.57,-1.6),PI,-.263)
	await hold(6)
	tap(KEY_Q)
	await _cut(0.,15)
	await hold(43)
	report(p.focus=="front" and game.locked,"Front door")
	tap(KEY_E)
	await hold(48)
	Input.action_press("forward")
	await turn(PI,-.083,66)
	Input.action_release("forward")
	await hold(20)
	report(not game.locked and game.case.has("unlatched"),"Return to grounds")
	_hold_backdrop()
	tap(KEY_M)
	await hold(53)
	tap(KEY_3)
	await hold(70)
	report(game.case.marker()=="stop" and desk.page=="map","Parts map")
	game.case.pinned = ""
	_marker("fuel")
	await change("abacus")
	await drag(Vector2(H.LEFT+H.STEP,H.ROWS[0]),Vector2(H.LEFT+H.STEP*4.,H.ROWS[0]),46)
	await drag(Vector2(H.LEFT+H.STEP*3.,H.ROWS[1]),Vector2(H.LEFT+H.STEP*7.,H.ROWS[1]),42)
	report(desk.puzzle.digits.slice(0,2)==[4,7],"Abacus")
	await hold(13)
	_marker("east")
	await change("measure")
	await drag(Vector2(194,508),Vector2(802,477),60)
	report(desk.puzzle.moves>0,"Rain gauge")
	await hold(27)
	_marker("north")
	await change("prime")
	var high := Vector2(479.,418.)
	var low := Vector2(479.,615.)
	await slide(high,16)
	button(true)
	for v in [low,high,low]:
		await slide(v,26,true)
	button(false)
	await hold(13)
	await slide(Vector2(719.,641.),18)
	button(true)
	button(false)
	await hold(25)
	report(desk.puzzle.valid(),"Pressure")
	await _cut(1.,11)
	cursor.hide()
	_marker("generator")
	game.hud.open("bag")
	await hold(5)
	point_at(Vector2(233,444),false)
	await _cut(0.,13)
	await hold(83)
	await change("rig")
	for i in [1,0,2]:
		await drag(Vector2(211,384+i*123),Art.ANCHORS[[1,0,2][i]],40)
	report(desk.puzzle.assembled(),"Three parts")
	await slide(H.DRUM+Vector2.UP*119.,17)
	button(true)
	for i in range(1,91):
		point_at(H.DRUM+Vector2.UP.rotated(TAU*float(i)/90.)*119.,true)
		await physics_frame
	button(false)
	await hold(22)
	report(desk.puzzle.valid(),"Crank")
	tap(KEY_ENTER)
	await hold(3)
	report(game.case.has("rig") and game.estate.get_node("Winch").visible,"Install")
	cursor.hide()
	await _cut(1.,13)
	if paused:
		game.hud.resume()
	root.disable_3d = false
	for child in root.get_children():
		if child is Sprite2D:
			child.queue_free()
	p.position = Vector3(-19.33,.023,45.13)
	game._last_position = p.position
	p.cinematic_pose(.016,.899,-.095)
	game.hud.overlay.found_time = 4.15
	game.hud.overlay.objective()
	await hold(6)
	await _cut(0.,14)
	await turn(.91,-.148,78)
	await hold(32)
	await _cut(1.,21)
	print("FIELD TOUR • ","FAIL" if failed else "PASS")
	await game.shutdown()
	quit(1 if failed else 0)
