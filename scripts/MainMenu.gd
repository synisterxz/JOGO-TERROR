extends Control
const WORLD := "res://scenes/Exterior.tscn"
# Load script dependencies on the main thread. Geometry and audio stay streamed.
const DIRECTOR := preload("res://scripts/Act1Manager.gd")
const CHOICES := [
	["start","Start game","Iniciar jogo"],["controls","Controls","Controles"],
	["options","Options","Opções"],["quit","Quit","Sair"],
	["pt","Language","Idioma"],["muted","Sound","Som"],["full","Full screen","Tela cheia"]
]
@onready var cover: ArrivalPlate = $Arrival
@onready var ink: EstateTitle = $Title
@onready var sheet: FieldBook = $FieldBook
@onready var rain: AudioStreamPlayer = $Rain
@onready var score: AudioStreamPlayer = $Theme
var _leaving := false
var buttons: Array[MenuChoice] = []
var _last := 0
var _time := 0.0
var _loading := false
var _loaded: PackedScene
var _transition := 0.0

func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameOptions.read()
	GameOptions.apply_volume()
	if "--verify-act1" in OS.get_cmdline_user_args():
		ActState.practice = true
	for i in CHOICES.size():
		var entry: Array = CHOICES[i]
		var b := MenuChoice.make(ink,entry[0],"",MenuChoice.Kind.MAIN if i < 4 else MenuChoice.Kind.FOOTER,_choose)
		buttons.append(b)
	for i in buttons.size():
		var b := buttons[i]
		b.focus_neighbor_top = b.get_path_to(buttons[posmod(i-1,buttons.size())])
		b.focus_neighbor_bottom = b.get_path_to(buttons[(i+1)%buttons.size()])
	sheet.selected.connect(_close)
	sheet.options_changed.connect(_layout)
	resized.connect(_layout)
	_layout()
	buttons[0].grab_focus()
	buttons[0].lit = 1.0
	rain.stream = EstateAudio.clip("rain_loop",true)
	if rain.stream:
		rain.play()
	score.play()
	if "--verify-act1" in OS.get_cmdline_user_args():
		get_tree().create_timer(.16).timeout.connect(_verify_menu)

func _verify_menu() -> void:
	var ready_to_play := cover.is_visible_in_tree() and cover.texture != null
	ready_to_play = ready_to_play and score.stream is AudioStreamOggVorbis and score.stream.loop
	ready_to_play = ready_to_play and score.stream.get_length()>57.9 and score.bus==&"Music" and score.playing
	print("TITLE AUDIO | ",score.bus," | ",score.stream.get_length() if score.stream else 0.," s | ",score.playing)
	ready_to_play = ready_to_play and size.x > 0.0 and size.y > 0.0
	ready_to_play = ready_to_play and cover.position.is_zero_approx() and cover.size.is_equal_approx(size)
	if DisplayServer.get_name()!="headless" and "--pictures" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var picture := get_viewport().get_texture().get_image()
		ready_to_play = ready_to_play and picture.save_png("user://ato-i-menu.png")==OK
		# Sample the unobstructed right half of the artwork, independently of
		# the title control. A flat Godot clear colour fails even with a valid
		# Texture2D in the scene tree.
		var low := 1.
		var high := 0.
		for u in range(58,98,2):
			for v in range(8,90,2):
				var y := picture.get_pixel(picture.get_width()*u/100,picture.get_height()*v/100).get_luminance()
				low = minf(low,y)
				high = maxf(high,y)
		print("COVER ",picture.get_size()," luminance range ",high-low)
		ready_to_play = ready_to_play and high-low>.098
	print("MENU ", "PASS" if ready_to_play else "FAIL", " | artwork=", cover.size, " | menu=", size)
	if not ready_to_play:
		rain.stop()
		get_tree().quit(1)
		return
	_load_game()

func _layout() -> void:
	cover.layout()
	ink.queue_redraw()
	var m := ink.metrics()
	var y := ink.button_line()
	var k := minf(size.x/765.,size.y/1270.) if cover.portrait else m.z
	var footer := size.x*.5 if cover.portrait else size.x-181*k
	for i in buttons.size():
		var b := buttons[i]
		var entry: Array = CHOICES[i]
		b.caption = GameOptions.text(entry[1],entry[2])
		b.accessibility_name = b.caption
		b.scale = Vector2.ONE*k
		var center := Vector2(m.x,y+(i*64.0)*k)
		b.size = Vector2(570,63)
		if i >= 4:
			b.tooltip_text = b.caption + ("  F11" if i == 6 else "")
			b.size = Vector2(116 if i==4 else 62,60)
			center = Vector2(footer+[-50,47,114][i-4]*k,size.y-73*k)
		b.position = (center - b.size*k*.5).round()
		b.queue_redraw()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("fullscreen"):
		GameOptions.full_screen()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause_game") and not _loading:
		if sheet.visible:
			sheet.back()
		else:
			buttons[0].grab_focus()
		get_viewport().set_input_as_handled()

func _choose(action: String, _dir: int) -> void:
	if _loading or _leaving:
		return
	match action:
		"start":
			_last = 0
			ActState.load_on_start = false
			if ActState.exists():
				ink.hide()
				sheet.open("choose")
			else:
				_load_game()
		"options","controls":
			_last = 1 if action == "controls" else 2
			ink.hide()
			sheet.open(action)
		"full":
			GameOptions.full_screen()
		"pt","muted":
			GameOptions.change(action)
			_layout()
		"quit":
			_leaving = true
			var fade := create_tween().set_parallel(true)
			fade.tween_property(score,"volume_db",-70.,.23)
			fade.tween_property(rain,"volume_db",-70.,.23)
			await fade.finished
			score.stop()
			rain.stop()
			# Allow the audio mixer to retire both Ogg streams before teardown.
			var release_at := Time.get_ticks_msec()+165
			while Time.get_ticks_msec()<release_at:
				await get_tree().process_frame
			get_tree().quit()

func _close(_action: String) -> void:
	sheet.close()
	if _action in ["continue","new_game"]:
		ink.show()
		ActState.load_on_start = _action=="continue"
		_load_game()
		return
	ink.show()
	buttons[_last].grab_focus()

func _load_game() -> void:
	if _loading:
		return
	_loading = true
	ink.progress = 0.0
	ink.failed = false
	for b in buttons:
		b.hide()
	ink.queue_redraw()
	var result := ResourceLoader.load_threaded_request(WORLD,"PackedScene",false)
	if result != OK:
		_fail()

func _fail() -> void:
	_loading = false
	ink.failed = true
	ink.progress = -1.0
	for b in buttons:
		b.show()
	buttons[0].grab_focus()
	ink.queue_redraw()
	if "--verify-act1" in OS.get_cmdline_user_args():
		get_tree().quit(1)

func _process(dt: float) -> void:
	if _leaving:
		return
	_time += dt
	score.volume_db = -16.0-54.*_transition
	rain.volume_db = lerpf(-48,-22,smoothstep(0,1.66,_time)) - 40*_transition
	if not _loading:
		return
	if not _loaded:
		var progress := []
		var status := ResourceLoader.load_threaded_get_status(WORLD,progress)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			rain.stop()
			_loaded = ResourceLoader.load_threaded_get(WORLD)
			ink.progress = 1.0
		elif status != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_fail()
			return
		else:
			ink.progress = float(progress[0]) if progress.size() > 0 else 0.0
		ink.queue_redraw()
		return
	_transition = minf(1.0,_transition+dt*2.0)
	modulate = Color.WHITE.lerp(Color.BLACK,_transition)
	if _transition >= 1.0:
		_loading = false
		if get_tree().change_scene_to_packed(_loaded) != OK:
			modulate = Color.WHITE
			_transition = 0.0
			_loaded = null
			_fail()

func _exit_tree() -> void:
	score.stop()
	rain.stop()
