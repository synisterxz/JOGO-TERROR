class_name GameHUD
extends CanvasLayer
signal preferences_changed
signal solved(id: String)
signal checkpoint
signal resumed

@onready var book: FieldBook = $FieldBook
@onready var overlay: Reticle = $Reticle
@onready var plate: ArrivalPlate = $Arrival
@onready var desk: Investigation = $Investigation
var player: LucasController
var case: ActState
var _switching := false
var _automated := "--verify-act1" in OS.get_cmdline_user_args() or not Engine.get_write_movie_path().is_empty()
var _dirty := false
var _focus_age := 0.

func _ready() -> void:
	plate.hide()
	plate.material.set_shader_parameter("darkness",.26)
	book.selected.connect(_selection)
	book.options_changed.connect(_settings)
	desk.closed.connect(resume)
	desk.solved.connect(_resolve)
	desk.changed.connect(_on_change)

func setup(lucas: LucasController, sound: EstateAudio, state: ActState) -> void:
	player = lucas
	case = state
	_automated = _automated or ActState.practice
	overlay.player = player
	if overlay.case and overlay.case.item_found.is_connected(overlay.receive):
		overlay.case.item_found.disconnect(overlay.receive)
	overlay.case = state
	state.item_found.connect(overlay.receive)
	desk.bind(state,player,sound)
	if not _automated:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _settings() -> void:
	plate.layout()
	preferences_changed.emit()

func _on_change() -> void:
	_dirty = true
	_focus_age = 0.

func _process(dt: float) -> void:
	if not desk.visible or case==null:
		return
	_focus_age += dt
	if _focus_age<120. and not case.has("end"):
		case.elapsed += dt
	if _dirty and _focus_age>.72:
		checkpoint.emit()
		_dirty = false

func _input(event: InputEvent) -> void:
	if _switching or not is_instance_valid(player):
		return
	_focus_age = 0.
	if event.is_action_pressed("fullscreen"):
		GameOptions.full_screen()
	elif desk.visible:
		desk.handle(event)
	elif event.is_action_pressed("pause_game"):
		if book.visible:
			book.back()
		else:
			open("pause")
	elif event.is_action_pressed("remind") and not book.visible and player.enabled:
		overlay.objective(7.)
	elif event.is_action_pressed("journal") and not book.visible and player.enabled:
		open("journal")
	elif event.is_action_pressed("inventory") and not book.visible and player.enabled:
		open("bag")
	elif event.is_action_pressed("map") and not book.visible and player.enabled:
		open("map")
	else:
		return
	get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and not _automated and is_instance_valid(player) and is_inside_tree() and not _switching:
		if not book.visible and not desk.visible:
			open("pause")

func open(page: String, id := "") -> void:
	player.clear_input()
	_focus_age = 0.
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	overlay.hide()
	plate.visible = page in ["pause","ending"]
	get_tree().paused = true
	if page in ["map","bag","journal","record","puzzle"]:
		if book.visible:
			book.close()
		desk.present(page,id)
	else:
		if page=="ending":
			book.chapter_times = case.chapters()
			book.summary = "%s    •    %02d / 14   "%[case.time_label(),case.found_count()]+GameOptions.text("FIELD FINDS","ACHADOS DO SÍTIO")
		book.open(page)
		if page=="pause":
			checkpoint.emit()

func resume() -> void:
	if desk.visible:
		desk.dismiss()
	if book.visible:
		book.close()
	plate.hide()
	overlay.show()
	if not _automated:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false
	resumed.emit()
	checkpoint.emit()

func _resolve(id: String) -> void:
	resume()
	solved.emit(id)

func _selection(key: String) -> void:
	match key:
		"close","stay":
			resume()
		"journal":
			open("journal")
		"quit":
			checkpoint.emit()
			_switching = true
			book.close()
			get_tree().paused = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func locked() -> void:
	overlay.locked = true

func say(key: String, duration := 3.4) -> void:
	overlay.say(key,duration)
