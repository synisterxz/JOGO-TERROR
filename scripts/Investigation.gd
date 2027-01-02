class_name Investigation
extends Control
## Native journal, field map, audio bench and evidence inspector. All hit tests
## use the same logical coordinates as the drawing; tested at 16:9 and 4:3.
signal closed
signal solved(id: String)
signal changed
const L := preload("res://scripts/Letterpress.gd")
const MAP := preload("res://scripts/SitePlan.gd")
const A := preload("res://scripts/RelicArt.gd")
const Atlas := preload("res://scripts/PocketAtlas.gd")
const Plan := preload("res://scripts/GroundPlan.gd")
const Geo := preload("res://scripts/Survey.gd")
const FRAME := Vector2(1576,906)
const Letters := preload("res://scripts/Correspondence.gd")
const Page := preload("res://scripts/EvidencePage.gd")
const Faceplates := preload("res://scripts/Instruments.gd")
const Objects := preload("res://scripts/Keepsakes.gd")
const CREAM := Color("f2e8cd")
const GOLD := Color("e1bb80")
const MUTE := Color("acf0e7")
const ASH := Color("a9bbb9")
const INK := Color("0d191e")
const PLATE := Color("14242a")
const DIM := Color("354348")
const EDGE := Color("69563f")
const SEA := Color("7ac1c0")
const ALERT := Color("edb098")
const LINES := 8
const SLOTS := 12
var bag_page := 0
var bag_focus := ""
const Work := preload("res://scripts/WorkArt.gd")
const Kit := preload("res://scripts/FieldKit.gd")
const Fingers := preload("res://scripts/WorkHands.gd")
var hands := Fingers.new()
var case: ActState
var player: LucasController
var audio: EstateAudio
var voice: AudioStreamPlayer
var fx: AudioStreamPlayer
var hiss: AudioStreamPlayer
var rain: AudioStreamPlayer
var memory := false
var zoom_photo := false
var reading := false
var verso := false
var shelf := 0
var entries:Array = []
var pending := ""
var solo := -1
var page := ""
var selected := ""
var list := 0
var offset := 0
var puzzle: BenchPuzzle
var hot := {}
var hover := ""
var zoom := 1.
var anchor := Vector2.ZERO
var atlas := Atlas.new()
var _last := 0.
var _animating := false
var _clock_tick := -1
var _sequence := []
var _sequence_t := 0.
var _announcement := ""
var _prompt := 0.
var _bad := false
var _recording := ""
var _other_call := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	atlas.name = "Mapa"
	add_child(atlas)
	resized.connect(_resize)
	_resize()
	for key in ["Tape","Mechanism","Hiss","RainBed"]:
		var p := AudioStreamPlayer.new()
		p.name = key
		p.bus = "SFX"
		add_child(p)
	voice = $Tape
	fx = $Mechanism
	hiss = $Hiss
	rain = $RainBed
	rain.bus = "Ambience"
	rain.volume_db = -29.
	hide()

func bind(data: ActState, actor: LucasController, bank: EstateAudio) -> void:
	case = data
	player = actor
	audio = bank

func _resize() -> void:
	zoom = maxf(.01,minf(size.x/1648.,size.y/971.))
	anchor = ((size-FRAME*zoom)*.5).round()
	atlas.place(anchor,zoom)
	queue_redraw()

func text(en: String, pt: String) -> String:
	return GameOptions.text(en,pt)

func _tone(key: String,db := -12.) -> void:
	if not is_instance_valid(audio) or not key in audio.streams:
		return
	fx.stop()
	fx.stream = audio.streams[key]
	fx.pitch_scale = randf_range(.963,1.039)
	fx.volume_db = db
	fx.play()

func _play(key: String) -> void:
	voice.stop()
	_recording = key
	if not key in audio.streams:
		return
	voice.stream = audio.streams[key]
	voice.pitch_scale = 1.
	voice.volume_db = -3.
	voice.play()

func _silence() -> void:
	hands.clear()
	_other_call = false
	memory = false
	zoom_photo = false
	reading = false
	verso = false
	solo = -1
	voice.stop()
	voice.stream = null
	fx.stop()
	hiss.stop()
	_sequence.clear()
	_recording = ""
	_announcement = ""

func _save_puzzle() -> void:
	if puzzle:
		case.boards[puzzle.id] = puzzle.snapshot()

func dismiss() -> void:
	rain.stop()
	pending = ""
	_save_puzzle()
	_silence()
	puzzle = null
	page = ""
	atlas.hide()
	hide()
	hot.clear()

func present(section: String, item := "") -> void:
	_save_puzzle()
	_silence()
	puzzle = null
	page = section
	atlas.visible = section=="map"
	atlas.reset_view()
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	hot.clear()
	if not rain.playing:
		rain.stream = audio.streams.get("rain_indoors_muffled" if case.indoors() else "rain_loop")
		if rain.stream:
			rain.play()
	hover = ""
	list = 0
	bag_page = 0
	bag_focus = ""
	offset = 0
	_animating = false
	_clock_tick = -1
	_bad = false
	_prompt = 0.
	selected = item if not item.is_empty() else str(case.notes.front())
	shelf = 0
	entries = Letters.entries(case.notes,shelf)
	_resize()
	show()
	_tone("paper",-16.)
	if section=="puzzle":
		pending = item
		puzzle = BenchPuzzle.new(item,case.boards.get(item,{}))
		if puzzle.mode==BenchPuzzle.Mode.TUNER:
			hiss.stream = audio.streams.radio_loop
			hiss.volume_db = -24.
			hiss.play()
		if puzzle.id=="chapel":
			_listen()
	elif section=="record" and item=="cassette":
		_play("cassette")
	elif section=="journal":
		offset = maxi(0,entries.find(selected))
		list = offset/LINES
	queue_redraw()

func _listen() -> void:
	if voice.playing or not _sequence.is_empty():
		voice.stop()
		_sequence.clear()
		_announcement = ""
		_recording = ""
		return
	if puzzle and puzzle.id=="chapel":
		_sequence = ["clara_bells","clara_train"]
		_sequence_t = 0.
		return
	if selected in CaseFile.ARCHIVE:
		_play_edit(-1)
		return
	var key := _clip()
	if key!="":
		_play(key)

func _play_edit(slot: int) -> void:
	voice.stop()
	solo = slot
	_recording = "reel"
	if selected in case.restored:
		voice.stream = ReelArchive.original(selected)
	else:
		var work := puzzle
		if not work:
			work = BenchPuzzle.new(selected,case.boards.get(selected,{}))
		var order: Array = work.digits if slot<0 else [work.digits[slot]]
		voice.stream = work.reel.cut_audio(order)
	if voice.stream:
		voice.pitch_scale = 1.
		voice.volume_db = -2.8
		voice.play()

func _two_calls() -> bool:
	return selected=="token" and case.has("line_heard") and case.has("line_reply")

func _clip() -> String:
	if selected=="token":
		if not case.has("line_heard"):
			return ""
		return "line_reply" if _other_call and case.has("line_reply") else "line_call"
	if selected in CaseFile.ARCHIVE:
		return "reel"
	return {"radio":"cassette","cassette":"cassette","well":"well_voice","recorder":"clara_record",
		"chapel":"bell","tv":"tv_switch","sink":"water_drip","generator":"generator_start"}.get(selected,"")

func _process(dt: float) -> void:
	if not visible or page.is_empty():
		return
	var prompt_live := _prompt>0.
	_prompt = maxf(0.,_prompt-dt)
	if puzzle and puzzle.mode==BenchPuzzle.Mode.TUNER:
		var clear := puzzle.clarity()
		hiss.volume_db = lerpf(-23.,-58.,clear)
		if voice.playing:
			voice.pitch_scale = .78+.22*clear
			voice.volume_db = lerpf(-13.,-2.1,clear)
	if voice.playing and _recording in ["wind_loop","radio_loop"] and voice.get_playback_position()>6.:
		voice.stop()
	if not _sequence.is_empty() and not voice.playing:
		_sequence_t -= dt
		if _sequence_t<=0:
			var clip: String = _sequence.pop_front()
			_play(clip)
			_announcement = text("First the bell. Then the bird.","Primeiro o sino. Depois o passarinho.") if clip=="clara_bells" else text("Rain comes before the train.","A chuva vem antes do trem.")
			_sequence_t = .37
	if not voice.playing and _sequence.is_empty():
		_announcement = ""
	if voice.playing and _recording in ["line_call","line_reply"]:
		_announcement = HouseLine.caption(_recording=="line_reply",voice.get_playback_position())
	if voice.playing and _recording=="cassette":
		var t := voice.get_playback_position()
		if t<1.33:
			_announcement = text("Three knocks. Rain on zinc.","Três batidas. Chuva no zinco.")
		elif t<4.:
			_announcement = text("Lucas... open up.","Lucas... abre.")
		elif t<7.61:
			_announcement = text("I promise I’ll be quiet.","Eu prometo que não faço barulho.")
		else:
			_announcement = text("Just don’t leave me in the dark.","Só não me deixa no escuro.")
	# Paper and lettering stay cached between input events. Only the tape
	# heads and transport need a continuous draw while the game is paused.
	var moving := voice.playing or not _sequence.is_empty()
	if hands.tick(dt):
		queue_redraw()
	var clock := int(case.elapsed)
	_last += dt
	if (moving and _last>=1./30.) or moving!=_animating or _clock_tick!=clock or (prompt_live and _prompt==0.):
		_last = 0.
		_animating = moving
		_clock_tick = clock
		queue_redraw()

func _test(p: Vector2) -> String:
	var q := (p-anchor)/maxf(zoom,.001)
	for key: String in hot:
		if hot[key].has_point(q):
			return "v"+key.substr(3) if key.begins_with("pin") else key.trim_prefix("object_").trim_prefix("paper_")
	return ""

func handle(event: InputEvent) -> void:
	if not visible:
		return
	if puzzle and hands.handle(self,event):
		return
	if page=="map" and event is InputEventMouseButton and not event.pressed:
		atlas.dragging = false
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		return
	if event is InputEventMouseMotion:
		var prior := hover
		var q:Vector2 = (event.position-anchor)/zoom
		if page=="map" and atlas.dragging and (event.button_mask&MOUSE_BUTTON_MASK_LEFT):
			hover = ""
			atlas.drag_to(q)
			mouse_default_cursor_shape = Control.CURSOR_DRAG
		else:
			atlas.dragging = false
			hover = _test(event.position)
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hover!="" else Control.CURSOR_ARROW
			if page=="map" and atlas.step>0 and atlas.belongs(q) and hover=="":
				mouse_default_cursor_shape = Control.CURSOR_MOVE
		if hover!=prior or atlas.dragging:
			queue_redraw()
		return
	if event is InputEventMouseButton and event.pressed:
		if reading or zoom_photo:
			if event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
				var action := _test(event.position)
				if action!="":
					_act(action)
			return
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var step := -1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1
			if page=="map":
				var q:Vector2 = (event.position-anchor)/zoom
				atlas.magnify(-step,q-Atlas.AREA.position if atlas.belongs(q) else Atlas.FIT)
				hover = ""
				queue_redraw()
			elif page=="bag":
				_bag_turn(step)
			elif page=="journal":
				_flip(step)
			elif puzzle:
				var key := _test(event.position)
				if key.begins_with("v"):
					_act(key,-step)
			return
		var button := _test(event.position)
		if page=="map" and event.button_index==MOUSE_BUTTON_RIGHT:
			var local:Vector2 = (event.position-anchor)/zoom-Atlas.AREA.position
			if Rect2(Vector2.ZERO,Atlas.AREA.size).has_point(local):
				atlas.refresh(case,player,hover,hot)
				if atlas.needle_hit(local,case.map_pin()):
					_act("erase_mark")
					return
				if button=="":
					_mark_here(atlas.unproject(local))
					return
		if page=="map" and button=="":
			var q:Vector2 = (event.position-anchor)/zoom
			if atlas.belongs(q) and event.button_index==MOUSE_BUTTON_LEFT:
				if event.double_click:
					atlas.magnify(1,q-Atlas.AREA.position)
					queue_redraw()
				else:
					atlas.begin_drag(q)
			return
		if button!="":
			var reverse: bool = event.button_index==MOUSE_BUTTON_RIGHT
			if puzzle and button.begins_with("v") and puzzle.mode in [BenchPuzzle.Mode.GEAR,BenchPuzzle.Mode.DIAL,BenchPuzzle.Mode.TUNER]:
				reverse = reverse or ((event.position-anchor)/zoom).y>hot[button].get_center().y+47.
			_act(button,-1 if reverse else 1)
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode==KEY_N and page in ["journal","record"] and not zoom_photo:
		_act("next_letter")
		return
	if page in ["journal","record"] and event.keycode==KEY_F and _two_calls():
		_act("switch_call")
		return
	if reading or zoom_photo:
		if event.is_action_pressed("pause_game") or event.keycode in [KEY_V,KEY_ENTER,KEY_E]:
			_act("read" if reading else "view_print")
		elif event.keycode==KEY_F and reading and selected in Letters.SIDES:
			_act("turn_page")
		elif event.keycode==KEY_L:
			_act("listen")
		return
	if event.is_action_pressed("pause_game"):
		_act("close")
		return
	if event.keycode==KEY_B and pending!="" and not puzzle:
		present("puzzle",pending)
		return
	if page in ["journal","record"]:
		if event.keycode==KEY_V and selected!="":
			_act("view_print" if selected in PhotoLab.PLATES else "read")
			return
		if event.keycode==KEY_F and selected in Letters.SIDES:
			_act("turn_page")
			return
		if page=="journal" and event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]:
			_filter(int(event.keycode)-int(KEY_1))
			return
	if event.is_action_pressed("inventory"):
		if page=="bag":
			_act("close")
		else:
			present("bag")
		return
	if event.is_action_pressed("map"):
		if page=="map":
			_act("close")
		else:
			present("map")
		return
	if event.is_action_pressed("journal"):
		if page=="journal":
			_act("close")
		else:
			present("journal",selected if selected in case.notes else "")
		return
	if page=="bag":
		match event.keycode:
			KEY_A,KEY_PAGEUP: _bag_turn(-1)
			KEY_D,KEY_PAGEDOWN: _bag_turn(1)
			KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_W,KEY_S:
				var move_by := 1 if event.keycode==KEY_RIGHT else (-1 if event.keycode==KEY_LEFT else (-2 if event.keycode in [KEY_UP,KEY_W] else 2))
				var contents := case.inventory(true)
				if not contents.is_empty():
					var i := contents.find(hover.trim_prefix("item_") if hover.begins_with("item_") else bag_focus)
					i = posmod(i+move_by,contents.size()) if i>=0 else bag_page*SLOTS
					bag_page = i/SLOTS
					bag_focus = contents[i]
					hover = ""
					queue_redraw()
			KEY_ENTER,KEY_KP_ENTER,KEY_E:
				_act(hover if hover.begins_with("item_") else "item_"+bag_focus)
		return
	if page=="map":
		match event.keycode:
			KEY_PLUS,KEY_KP_ADD,KEY_EQUAL: _act("in_map")
			KEY_MINUS,KEY_KP_SUBTRACT: _act("out_map")
			KEY_0,KEY_KP_0,KEY_HOME: _act("fit_map")
			KEY_C: _act("locate")
			KEY_G:
				if event.shift_pressed or not case.map_pin().is_finite():
					_mark_here(Geo.ground(player.position))
				else:
					_act("my_mark")
				return
			KEY_DELETE:
				_act("erase_mark")
				return
			KEY_1,KEY_2,KEY_3:
				if case.has("helena") and case.has("clock") and not case.indoors():
					_act("part_"+Kit.PARTS[event.keycode-KEY_1])
			KEY_T:
				if not case.indoors():
					_act("trail")
			KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT:
				if atlas.step>0:
					var dir:Vector2 = {KEY_UP:Vector2.DOWN,KEY_DOWN:Vector2.UP,KEY_LEFT:Vector2.RIGHT,KEY_RIGHT:Vector2.LEFT}[event.keycode]
					atlas.begin_drag(Vector2.ZERO)
					atlas.drag_to(dir*110.)
					atlas.dragging = false
					queue_redraw()
					return
	if page=="map" and not case.indoors() and event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D,KEY_X]:
		if event.keycode==KEY_X:
			_act("unpin")
		else:
			_act("cycle",-1 if event.keycode in [KEY_LEFT,KEY_A] else 1)
		return
	if puzzle:
		match event.keycode:
			KEY_LEFT,KEY_A: puzzle.selected = posmod(puzzle.selected-1,puzzle.w*puzzle.h)
			KEY_RIGHT,KEY_D: puzzle.selected = (puzzle.selected+1)%(puzzle.w*puzzle.h)
			KEY_UP,KEY_W:
				if puzzle.h>1:
					puzzle.selected = posmod(puzzle.selected-puzzle.w,puzzle.w*puzzle.h)
				else:
					_act("v"+str(puzzle.selected),1)
			KEY_DOWN,KEY_S:
				if puzzle.h>1:
					puzzle.selected = (puzzle.selected+puzzle.w)%(puzzle.w*puzzle.h)
				else:
					_act("v"+str(puzzle.selected),-1)
			KEY_SPACE,KEY_E: _act("v"+str(puzzle.selected),-1 if event.shift_pressed else 1)
			KEY_ENTER,KEY_KP_ENTER: _act("ok")
			KEY_H: _act("hint")
			KEY_F:
				if puzzle.archive or (puzzle.picture and puzzle.picture.style=="turn"):
					_act("v"+str(puzzle.selected),-1)
			KEY_T:
				if puzzle.archive:
					_play_edit(puzzle.selected)
			KEY_R: _act("reset")
			KEY_Z: _act("undo")
			KEY_L: _act("listen")
	elif page=="journal":
		match event.keycode:
			KEY_UP,KEY_W: _flip(-1)
			KEY_DOWN,KEY_S: _flip(1)
			KEY_RIGHT,KEY_D: _flip(LINES)
			KEY_LEFT,KEY_A: _flip(-LINES)
			KEY_L,KEY_SPACE: _act("listen")
			KEY_R: _act("restore")
			KEY_ENTER,KEY_E: _act("restore" if selected in CaseFile.ARCHIVE and selected not in case.restored else "close")
	else:
		match event.keycode:
			KEY_SPACE,KEY_L: _act("listen")
			KEY_ENTER,KEY_E: _act("close")
			KEY_R:
				if selected in CaseFile.ARCHIVE:
					_act("restore")
	queue_redraw()

func _filter(index:int) -> void:
	if not page=="journal" or index<0 or index>=Letters.FILTERS.size():
		return
	_silence()
	shelf = index
	entries = Letters.entries(case.notes,index)
	offset = maxi(0,entries.find(selected))
	list = offset/LINES
	selected = "" if entries.is_empty() else entries[offset]
	hot.clear()
	_tone("paper")
	queue_redraw()

func _flip(step: int) -> void:
	if entries.is_empty():
		return
	offset = posmod(offset+step,entries.size())
	selected = entries[offset]
	list = offset/LINES
	_silence()
	_tone("paper")
	queue_redraw()

func _mark_here(point:Vector2) -> void:
	hover = ""
	atlas.dragging = false
	if case.put_pin(point):
		_prompt = 0.
		_tone("switch",-16.)
		changed.emit()
	else:
		_prompt = 2.5
		_tone("rattle",-23.)
	queue_redraw()

func _next_letter() -> void:
	var unread := case.unread_letters()
	if unread.is_empty():
		return
	var large := reading
	var id := unread[0]
	present("journal",id)
	_filter(1)
	verso = true
	reading = large
	case.note_back(id)
	changed.emit()
	queue_redraw()

func _act(key: String,dir := 1) -> void:
	if puzzle and puzzle.archive and (key.begins_with("v") or key in ["undo","reset"]):
		voice.stop()
		solo = -1
	match key:
		"bag_prev","bag_next":
			_bag_turn(-1 if key=="bag_prev" else 1)
			return
		"in_map","out_map":
			atlas.magnify(1 if key=="in_map" else -1)
			_tone("paper",-24.)
		"fit_map":
			atlas.reset_view()
			_tone("paper",-24.)
		"locate":
			atlas.refresh(case,player,hover,hot)
			atlas.focus_here()
			_tone("switch",-21.)
		"my_mark":
			_prompt = 0.
			atlas.refresh(case,player,hover,hot)
			atlas.focus_pin(case.map_pin())
			hover = ""
			_tone("paper",-20.)
		"erase_mark":
			_prompt = 0.
			hover = ""
			if case.erase_pin():
				_tone("paper",-16.)
		"next_letter":
			_next_letter()
			return
		"trail":
			atlas.toggle_trail()
			_tone("switch",-21.)
		"cycle":
			case.cycle_pin(dir)
			atlas.focus_lead(case)
			hover = ""
			_tone("switch")
		"unpin":
			case.pinned = ""
			atlas.focus_lead(case)
			_tone("paper")
		"work":
			present("puzzle",pending)
		"close":
			closed.emit()
			return
		"map","journal","bag":
			present(key,selected if selected in case.notes else "")
		"read":
			reading = not reading
			hover = ""
			hot.clear()
			_tone("paper")
		"turn_page":
			if selected in Letters.SIDES:
				verso = not verso
				if verso:
					case.note_back(selected)
				_tone("paper")
		"zoom","view_print":
			hover = ""
			hot.clear()
			zoom_photo = not zoom_photo
			_tone("paper")
		"reverse":
			if puzzle and (puzzle.archive or puzzle.picture):
				_act("v"+str(puzzle.selected),-1)
			return
		"solo":
			if puzzle and puzzle.archive:
				_play_edit(puzzle.selected)
		"restore":
			if selected in case.restored:
				memory = not memory
				_tone("paper")
			elif selected in CaseFile.ARCHIVE:
				present("puzzle",selected)
		"switch_call":
			if _two_calls():
				voice.stop()
				_recording = ""
				_announcement = ""
				_other_call = not _other_call
				_tone("line_hook",-12.5)
		"listen":
			_listen()
		"prev","next":
			if entries.is_empty():
				return
			var pages := ceili(float(entries.size())/LINES)
			var target := posmod(list+(-1 if key=="prev" else 1),pages)
			_flip(target*LINES-offset)
		"ok":
			if puzzle and puzzle.valid():
				var id := puzzle.id
				puzzle = null
				case.boards.erase(id)
				_silence()
				solved.emit(id)
				return
			_bad = true
			_prompt = 2.3
			_tone("rattle")
		"reset":
			if puzzle:
				hands.clear()
				puzzle.reset()
				_tone("reload")
		"undo":
			if puzzle:
				hands.clear()
				puzzle.undo()
				_tone("switch")
		"hint":
			if puzzle:
				puzzle.help = (puzzle.help+1)%3
				_tone("paper")
		_:
			if key.begins_with("shelf_"):
				_filter(key.trim_prefix("shelf_").get_slice("_",0).to_int())
				return
			if key.begins_with("item_"):
				var item_id := key.trim_prefix("item_")
				if case.has(item_id) and item_id in case.notes:
					present("journal",item_id)
				elif case.has(item_id) and item_id in CaseFile.ITEMS:
					bag_focus = item_id
					queue_redraw()
				return
			if key.begins_with("v") and puzzle:
				var i := key.substr(1).to_int()
				hands.pouring(puzzle,i)
				puzzle.press(i,dir)
				if puzzle.mode==BenchPuzzle.Mode.WINCH and puzzle.assembled():
					puzzle.selected = 6
				_bad = false
				if puzzle.mode==BenchPuzzle.Mode.AUDIO:
					_sequence.clear()
					voice.stop()
					_announcement = ""
				_tone(puzzle.audio_cue,-6. if puzzle.mode==BenchPuzzle.Mode.AUDIO else -14.)
			elif (key.begins_with("track_") or key.begins_with("part_")) and page=="map":
				var id := key.trim_prefix("track_").trim_prefix("part_")
				if case.has(id):
					present("journal",id)
				elif case.can_pin(id):
					case.pinned = "" if case.pinned==id or dir<0 else id
					if key.begins_with("part_"):
						atlas.focus_lead(case)
					_tone("switch")
			elif key.begins_with("n_"):
				_flip(key.substr(2).to_int()-offset)
	_save_puzzle()
	changed.emit()
	queue_redraw()

func _word(p: Vector2, words: String, pixels := 24, color := CREAM, face: Font = L.BODY,
		align := HORIZONTAL_ALIGNMENT_LEFT, weight := 510, spacing := 0) -> float:
	return L.line(self,p,words,pixels,color,face,weight,spacing,align,false)

func _center(p: Vector2, words: String, px := 22, color := CREAM, font: Font = L.BODY) -> void:
	_word(p,words,px,color,font,HORIZONTAL_ALIGNMENT_CENTER)

func _panel(r: Rect2, fill: Color, edge := EDGE, radius := 1.) -> void:
	draw_rect(r,fill)
	draw_rect(r,edge,false,radius,true)

func _button(id: String,r: Rect2,caption: String,on := false,px := 22) -> void:
	hot[id] = r
	var mark := hover==id
	var color := L.GOLD if mark or on else Color("d3d8cc")
	draw_rect(r,Color("49412e") if mark else (Color("332f23") if on else Color("0a1519aa")))
	var edge := Color(GOLD,.85 if mark else .67) if mark or on else Color("a5b3a567")
	draw_rect(r,edge,false,1.35 if on or mark else 1.,true)
	if mark or on:
		A.corners(self,r.grow(-4.),Color(GOLD,.69),11.,false)
	var font := L.face(L.BODY,600 if mark or on else 505,0)
	while px>15 and font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>r.size.x-18:
		px -= 1
	_word(r.get_center()+Vector2(0,px*.345),caption,px,color,L.BODY,HORIZONTAL_ALIGNMENT_CENTER,600 if mark or on else 505)

func _tab(id:String,x:float,w:float,title:String,on:bool) -> void:
	var r := Rect2(x,43,w,66)
	hot[id] = r
	var focus := id==hover or on
	if focus:
		A.shade(self,r.grow(13),Color(GOLD,.127))
	var ink := L.GOLD if focus else Color("d4d8cc")
	_word(r.get_center()+Vector2(0,7),title,21,ink,L.BODY,HORIZONTAL_ALIGNMENT_CENTER,615 if focus else 490,1)
	if focus:
		var p := Vector2(r.get_center().x,r.end.y+1)
		draw_line(Vector2(r.position.x+11,p.y),p-Vector2(11,0),GOLD,1.3,true)
		draw_line(p+Vector2(11,0),Vector2(r.end.x-11,p.y),GOLD,1.3,true)
		L.diamond(self,p,5.4,GOLD,on)
	else:
		draw_line(r.position+Vector2(-4,23),r.position+Vector2(-4,46),Color(GOLD,.26),1.)

func _paragraph(words: String,r: Rect2,px := 28,color := CREAM,font: Font = L.BODY) -> float:
	var v := L.face(font,510,0)
	var y := r.position.y
	while px>17 and v.get_multiline_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,r.size.x,px).y>r.size.y-3.:
		px -= 1
	y += ceilf(v.get_ascent(px))
	draw_multiline_string(v,Vector2(r.position.x,y),words,HORIZONTAL_ALIGNMENT_LEFT,r.size.x,px,-1,color)
	return y

func _draw() -> void:
	if not is_instance_valid(player) or page=="":
		return
	hot.clear()
	draw_rect(Rect2(Vector2.ZERO,size),Color(.005,.012,.016,.79))
	draw_set_transform(anchor,0.,Vector2.ONE*zoom)
	A.skin(self,Rect2(Vector2.ZERO,FRAME))
	if reading or zoom_photo:
		_draw_reader()
		return
	A.etch(self,A.Mark.RAVEN,Rect2(54,36,86,84),Color(L.GOLD,.89))
	_word(Vector2(157,69),text("Field notes","Caderno de Lucas"),30,L.GOLD,L.TITLE,HORIZONTAL_ALIGNMENT_LEFT,535,1)
	_word(Vector2(158,102),"SANTA MÔNICA   /   14 NOV 2026",16,ASH,A.TYPE,HORIZONTAL_ALIGNMENT_LEFT,530,1)
	if pending!="" and not puzzle:
		_button("work",Rect2(524,49,193,53),text("Bench   B","Bancada   B"),true,20)
	_tab("journal",735.,202.,text("Notes","Anotações"),page in ["journal","record"])
	_tab("bag",946.,191.,text("Inventory   I","Inventário   I"),page=="bag")
	_tab("map",1148.,170.,text("Map   M","Mapa   M"),page=="map")
	_button("close",Rect2(1343,49,180,53),text("Close   Esc","Fechar   Esc"),false,20)
	draw_line(Vector2(52,132),Vector2(1524,132),EDGE,1.4,true)
	match page:
		"puzzle": _draw_puzzle()
		"map": _draw_map()
		"bag": _draw_bag()
		"record","journal": _draw_record()
	draw_line(Vector2(52,833),Vector2(1524,833),EDGE,1.)
	var foot := text("Click to adjust  •  Right click reverses  •  Enter to confirm","Clique para ajustar  •  Botão direito inverte  •  Enter confirma") if puzzle else text("Tab   Notes     I   Inventory     M   Map     Esc   Return","Tab   Anotações     I   Inventário     M   Mapa     Esc   Voltar")
	if puzzle and puzzle.mode in [BenchPuzzle.Mode.PUMP,BenchPuzzle.Mode.WINCH,BenchPuzzle.Mode.ABACUS,BenchPuzzle.Mode.SAMPLES,BenchPuzzle.Mode.ORDER,BenchPuzzle.Mode.POUR]:
		foot = text("Drag or click     A / D   Choose     E   Use     Z   Undo     Enter   Check","Arraste ou clique     A / D   Escolher     E   Usar     Z   Desfazer     Enter   Conferir")
	if puzzle and puzzle.ledger:
		foot = text("Arrows   Move      E   Select      Z   Undo      Enter   Check","Setas   Mover      E   Selecionar      Z   Desfazer      Enter   Conferir")
	if puzzle and puzzle.picture:
		foot = text("Arrows   Move      E   Select      Z   Undo      Enter   Check print","Setas   Mover      E   Selecionar      Z   Desfazer      Enter   Conferir")
	if puzzle and puzzle.archive:
		foot = text("Arrows   Move      E   Select      F   Reverse      T   Solo      L   Play all","Setas   Mover      E   Marcar      F   Inverter      T   Trecho      L   Ouvir tudo")
	if page=="journal":
		foot = text("1–4   Filter     W / S   Entry     A / D   Page     Tab   Close","1–4   Filtros     W / S   Registro     A / D   Página     Tab   Fechar")
		if not case.unread_letters().is_empty():
			foot += text("     N   Unread back","     N   Verso não lido")
	if page=="bag":
		foot = text("A / D   Page      Arrows   Item      Enter   Open note      I   Close","A / D   Página      Setas   Item      Enter   Ler anotação      I   Fechar")
	if page=="record":
		foot = text("Tab   File     M   Map     Esc   Put away","Tab   Caderno     M   Mapa     Esc   Guardar")
	if page=="map":
		if case.map_pin().is_finite():
			foot = text("Right click   Move pin      G   Find pin      Del   Remove      Arrows   Pan      M   Close","Botão direito   Mover alfinete      G   Ver alfinete      Del   Tirar      Setas   Mover      M   Fechar")
		else:
			foot = text("Right click   Place pin      G   Pin my position      Arrows   Pan      Tab   Notes      M   Close","Botão direito   Pôr alfinete      G   Marcar onde estou      Setas   Mover      Tab   Anotações      M   Fechar")
	_word(Vector2(55,871),foot,19,ASH)
	_word(Vector2(1519,871),case.time_label()+text("    /    ACT  I","    /    ATO  I"),20,GOLD,A.TYPE,HORIZONTAL_ALIGNMENT_RIGHT,510,1)

func _heading(pos: Vector2,words: String,limit: float,px := 40) -> void:
	var font := L.face(L.TITLE,540,1)
	while px>20 and font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>limit:
		px -= 1
	_word(pos,words,px,CREAM,L.TITLE,HORIZONTAL_ALIGNMENT_LEFT,540,1)

func _draw_reader() -> void:
	if zoom_photo:
		var big := Rect2(246,58,1084,717)
		A.paper(self,big.grow(10.),Color("fff4df"),0)
		draw_texture_rect_region(PhotoLab.SHEET,big,PhotoLab.frame(selected))
		hot["view_print"] = big
		_word(Vector2(87,849),CaseFile.choose(PhotoLab.CAPTIONS[selected]),22,GOLD,A.TYPE)
		_button("zoom",Rect2(1150,808,334,59),text("Return   V / Esc","Voltar   V / Esc"),true,22)
		return
	Page.draw(self,selected,verso,memory,true)
	hot["paper_read"] = Page.LARGE
	_word(Vector2(95,63),text("READING MODE","MODO DE LEITURA"),17,GOLD,L.BODY,HORIZONTAL_ALIGNMENT_LEFT,600,3)
	_word(Vector2(1480,63),Letters.name_for(selected),20,CREAM,L.BODY,HORIZONTAL_ALIGNMENT_RIGHT)
	_button("read",Rect2(1144,823,338,53),text("Return   V / Esc","Voltar   V / Esc"),true,20)
	if selected in Letters.SIDES:
		_button("turn_page",Rect2(94,823,286,53),text("Read front   F","Ler frente   F") if verso else text("Read back   F","Ler verso   F"),false,20)
	elif selected=="token" and _clip()!="":
		_call_controls(94.,823.,1126.)
	elif _clip()!="":
		_button("listen",Rect2(94,823,208,53),text("Stop   L","Parar   L") if voice.playing else text("Listen   L","Ouvir   L"),voice.playing,20)
		if _announcement!="":
			_word(Vector2(330,858),_announcement,27,CREAM,L.ITALIC)

func _index() -> void:
	_heading(Vector2(54,199),text("Archive","Arquivo"),192,35)
	var unread := case.unread_letters().size()
	if unread>0 and shelf in [0,1]:
		var label := text("%d unread    N","%d por ler    N")%unread
		_button("next_letter",Rect2(241,163,162,45),label,true,18)
	_word(Vector2(459,195),"%02d"%entries.size(),22,GOLD,A.TYPE,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 4:
		var box := Rect2(52.+i*104.,219.,98.,43.)
		var key := "shelf_"+str(i)
		hot[key] = box
		var focus := shelf==i or hover==key
		if focus:
			draw_rect(box,Color("b4925130"))
		draw_line(Vector2(box.position.x,box.end.y),box.end,GOLD if focus else DIM,2. if focus else 1.,true)
		_word(box.get_center()+Vector2(0,6),CaseFile.choose(Letters.FILTERS[i]),19,GOLD if focus else ASH,L.BODY,HORIZONTAL_ALIGNMENT_CENTER,620 if focus else 510)
	var finish := mini(entries.size(),(list+1)*LINES)
	for i in range(list*LINES,finish):
		var r := Rect2(52,277+(i%LINES)*55.,410.,53.)
		var id:String = entries[i]
		var title := Letters.name_for(id)
		var key := "n_"+str(i)
		var lit := hover==key or offset==i
		hot[key] = r
		if lit:
			draw_rect(r,Color("d4ac6942") if offset==i else Color("d4ac691e"))
			draw_rect(Rect2(r.position,Vector2(3.,r.size.y)),GOLD)
		var p := Vector2(r.position.x+28,r.get_center().y)
		var tint := GOLD if lit else ASH
		if id in PhotoLab.PLATES:
			draw_rect(Rect2(p-Vector2(12,11),Vector2(25,23)),tint,false,1.3)
			draw_polyline(PackedVector2Array([p+Vector2(-9,5),p+Vector2(-4,-2),p+Vector2(1,2),p+Vector2(4,-1),p+Vector2(9,5)]),tint,1.4,true)
			draw_circle(p+Vector2(4,-5),2.,tint)
		elif id in CaseFile.ARCHIVE:
			Kit.icon(self,id,p,33.,tint)
		elif Letters.tag(id) in [1,2]:
			A.etch(self,Objects.symbol(id) if Letters.tag(id)==2 else A.Mark.LETTERS,Rect2(p-Vector2(17,16),Vector2(34,32)),tint)
		else:
			L.diamond(self,p,5.5,tint,lit)
		var px := 21
		var weight := 625 if lit else 520
		var folded := case.unread_back(id)
		var max_width := 309. if folded else 333.
		while px>15 and L.face(L.BODY,weight,0).get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>max_width:
			px -= 1
		_word(p+Vector2(28,7),title,px,GOLD if lit else CREAM,L.BODY,HORIZONTAL_ALIGNMENT_LEFT,weight)
		if folded:
			# A folded end of red ribbon marks a reverse still to read.
			var t := Vector2(r.end.x-22,r.position.y+4)
			var ribbon := PackedVector2Array([t+Vector2(-9,0),t+Vector2(9,0),t+Vector2(9,33),t+Vector2(0,26),t+Vector2(-9,33),t+Vector2(-9,0)])
			draw_colored_polygon(ribbon,Color("853927"))
			draw_polyline(ribbon,GOLD,1.25,true)
			L.diamond(self,t+Vector2(0,12),3.2,GOLD,true)
		if id in case.restored:
			L.diamond(self,Vector2(r.end.x-12,p.y),4.,SEA,true)
		draw_line(Vector2(r.position.x+4,r.end.y+1),r.end+Vector2(0,1),Color(ASH,.15),1.1)
	var pages := ceili(float(entries.size())/LINES)
	if pages>1:
		_button("prev",Rect2(52,742,119,53),text("Previous","Anterior"),false,18)
		_button("next",Rect2(343,742,119,53),text("Next","Próxima"),false,18)
	if pages>0:
		_center(Vector2(257,776),"%02d  /  %02d"%[list+1,pages],19,GOLD,A.TYPE)
	else:
		_button("shelf_0_back",Rect2(81,737,345,54),text("Show all","Mostrar tudo"),true,19)
		var art := [A.Mark.RAVEN,A.Mark.LETTERS,A.Mark.TAPE,A.Mark.MANOR]
		A.etch(self,art[shelf],Rect2(875,244,255,222),Color(GOLD,.7))
		_center(Vector2(1001,545),text("Nothing filed here yet","Ainda não há registros aqui"),35,CREAM,L.TITLE)
		_center(Vector2(1001,604),text("New finds will appear in this section.","Os próximos achados vão aparecer nesta seção."),24,ASH)
	draw_line(Vector2(481,170),Vector2(481,800),Color(GOLD,.27),1.2)

func _call_controls(x:float,y:float,end:float) -> void:
	var playing := voice.playing
	var track := 2 if _other_call else 1
	var start := x
	if _two_calls():
		var which := text("Call","Chamada")+"  %02d   /   F"%track
		_button("switch_call",Rect2(start,y,186.,56.),which,_other_call,19)
		start += 201.
	_button("listen",Rect2(start,y,159.,56.),text("Stop   L","Parar   L") if playing else text("Listen   L","Ouvir   L"),playing,20)
	var origin := start+182.
	var width := end-origin-4.
	var pos := voice.get_playback_position() if playing else 0.
	var audio_clip:AudioStream = audio.streams.get(_clip())
	var duration := audio_clip.get_length() if audio_clip else 0.
	var ratio := clampf(pos/maxf(duration,.01),0.,1.)
	var header := text("CLARA   /   LINE 07","CLARA   /   LINHA 07")
	if _announcement!="":
		_paragraph(_announcement,Rect2(origin,y-9.,width,42.),27,CREAM,L.ITALIC)
	else:
		_word(Vector2(origin,y+19),header,17,GOLD,A.TYPE,HORIZONTAL_ALIGNMENT_LEFT,560,1)
		_word(Vector2(end-3.,y+19),"%02d / %02d s"%[int(pos),ceili(duration)],16,SEA,A.TYPE,HORIZONTAL_ALIGNMENT_RIGHT)
	var bar := Vector2(origin,y+42.)
	draw_line(bar,bar+Vector2(width,0),DIM,2.,true)
	for i in 11:
		var a := bar+Vector2(i*width*.1,0.)
		draw_line(a-Vector2(0,3),a+Vector2(0,3),DIM,1.,true)
	draw_line(bar,bar+Vector2(width*ratio,0),SEA,2.3,true)
	L.diamond(self,bar+Vector2(width*ratio,0),5.1,SEA,true)

func _draw_record() -> void:
	var journal := page=="journal"
	var archive := selected in CaseFile.ARCHIVE
	var taped := _clip()!=""
	var ratio := 0.
	var seconds := 0.
	if voice.playing and voice.stream:
		seconds = voice.get_playback_position()
		ratio = clampf(seconds/maxf(.001,voice.stream.get_length()),0.,1.)
	if journal:
		_index()
		if entries.is_empty():
			return
	else:
		Objects.object(self,selected,verso,seconds,ratio,memory)
		if selected in PhotoLab.PLATES:
			hot["view_print"] = Objects.PRINT_RECT
		elif selected in Letters.SIDES:
			hot["object_turn_page"] = Rect2(72,255,382,354)
		elif taped:
			hot["object_listen"] = Rect2(70,317,387,245)
	if journal and selected in PhotoLab.PLATES:
		_album_entry()
	else:
		Page.draw(self,selected,verso,memory,false)
		if selected in Letters.SIDES:
			hot["paper_turn_page"] = Page.NORMAL
		else:
			hot["paper_read"] = Page.NORMAL
	if selected in PhotoLab.PLATES:
		if journal:
			_button("zoom",Rect2(509,735,242,59),text("Enlarge   V","Ampliar   V"),true,20)
		else:
			_button("zoom",Rect2(54,735,408,59),text("Enlarge print   V","Ampliar foto   V"),true,21)
		_button("read",Rect2(764 if journal else 511,735,213,59),text("Read note","Ler anotação"),false,19)
		var left := 1003. if journal else 751.
		_paragraph(case.guidance(),Rect2(left,728.,1516-left,92.),21,GOLD)
		return
	var x := 511. if journal else 54.
	var next_x := x+230.
	if selected in Letters.SIDES:
		_button("turn_page",Rect2(x,735,213.,59.),text("Front   F","Ler frente   F") if verso else text("Back   F","Ler verso   F"),true,20)
		_button("read",Rect2(next_x,735,189.,59.),text("Enlarge   V","Ampliar   V"),false,20)
		next_x += 216.
	else:
		_button("read",Rect2(x,735,212,59),text("Enlarge   V","Ampliar   V"),false,21)
	if selected=="token" and taped:
		_call_controls(next_x,735.,1514.)
		return
	if not taped:
		_paragraph(case.guidance(),Rect2(next_x,726.,1511-next_x,90.),22,GOLD)
		return
	_button("listen",Rect2(next_x,735,184,59),text("Stop   L","Parar   L") if voice.playing else text("Listen   L","Ouvir   L"),voice.playing,21)
	var origin := next_x+213.
	var finish := 1214. if archive else 1514.
	var rail := Rect2(origin,777.,finish-origin,3.)
	draw_rect(rail,DIM)
	draw_rect(Rect2(rail.position,Vector2(rail.size.x*ratio,rail.size.y)),SEA)
	L.diamond(self,rail.position+Vector2(rail.size.x*ratio,1.5),5.3,SEA,true)
	if _announcement!="":
		_paragraph(_announcement,Rect2(origin,731.,rail.size.x,43.),28,CREAM,L.ITALIC)
	else:
		var status := "%05.2f s"%seconds if voice.playing else ("C–60    /    00:12" if selected=="cassette" else text("Ready","Pronta"))
		if archive and not voice.playing:
			status = text("Restored","Restaurada") if selected in case.restored else text("Unsorted","Fora de ordem")
		_word(Vector2(origin,761),status,20,SEA,A.TYPE)
	if archive:
		var action := text("Restore reel   R","Restaurar fita   R")
		if selected in case.restored:
			action = text("Original   R","Lado A   R") if memory else text("Side B   R","Lado B   R")
		_button("restore",Rect2(1240.,735,274,59),action,true,21)

func _album_entry() -> void:
	var paper := Page.NORMAL
	A.paper(self,paper,Color("e3cda6"),1)
	var photo := Rect2(549.,258.,449.,297.5)
	A.paper(self,photo.grow(11.),Color("fff5d7"),1)
	draw_texture_rect_region(PhotoLab.SHEET,photo,PhotoLab.frame(selected))
	A.strip(self,photo.position+Vector2(38.,-6.),-.32,112.,34.)
	A.strip(self,photo.end-Vector2(42.,-4.),-.32,112.,34.)
	hot["view_print"] = photo
	_center(Vector2(photo.get_center().x,621.),CaseFile.choose(PhotoLab.CAPTIONS[selected]),21,A.PEN,A.TYPE)
	A.fold(self,Vector2(1027.,175.),Vector2(1027.,701.))
	_word(Vector2(1061.,247.),Letters.name_for(selected),29,A.CARMINE,L.ITALIC,HORIZONTAL_ALIGNMENT_LEFT,650)
	draw_line(Vector2(1061,267),Vector2(1468,267),Color(A.PEN,.63),1.22,true)
	_paragraph(CaseFile.entry(selected),Rect2(1062.,285.,409.,367.),31,A.PEN,L.ITALIC)
	A.brass_clip(self,Vector2(1423,164))


func _bag_turn(step: int) -> void:
	var items := case.inventory(true)
	var pages := maxi(1,ceili(float(items.size())/SLOTS))
	if pages>1:
		bag_page = posmod(bag_page+step,pages)
		bag_focus = items[bag_page*SLOTS]
		hover = ""
		hot.clear()
		_tone("paper",-20.)
		queue_redraw()

func _draw_bag() -> void:
	_heading(Vector2(58,211),text("Personal effects","Pertences"),666.,39)
	var items := case.inventory(true)
	var pages := maxi(1,ceili(float(items.size())/SLOTS))
	bag_page = clampi(bag_page,0,pages-1)
	var current := hover.trim_prefix("item_") if hover.begins_with("item_") else bag_focus
	var start := bag_page*SLOTS
	_word(Vector2(917,204),"%02d"%items.size()+text("  ITEMS","  ITENS"),18,GOLD,A.TYPE,HORIZONTAL_ALIGNMENT_RIGHT,580,1)
	draw_line(Vector2(57,230),Vector2(918,230),EDGE,1.15,true)
	A.etch(self,A.Mark.KEY,Rect2(487,261,399,387),Color(GOLD,.082))
	if items.is_empty():
		Kit.icon(self,"radio",Vector2(491.,408.),162.,Color(GOLD,.48))
		_center(Vector2(491.,553.),text("There’s nothing in my pockets yet.","Ainda não tenho nada nos bolsos."),33,CREAM,L.ITALIC)
		_center(Vector2(491.,604.),text("Look for the ledger at the lodge.","Procure o diário na guarita."),22,GOLD)
	for row in mini(SLOTS,items.size()-start):
		var id:String = items[start+row]
		var x := 55.+float(row%2)*438.
		var y := 246.+floorf(row/2.)*80.
		var box := Rect2(x,y,425.,75.)
		var available := id in case.notes
		var used := case.item_used(id)
		var mark := current==id
		hot["item_"+id] = box
		draw_rect(box,Color("664a2b87") if mark else Color("08131689"))
		draw_line(box.position+Vector2(0,75),box.end,Color(GOLD,.31),1.1,true)
		if mark:
			A.corners(self,box.grow(-3.),Color(GOLD,.86),13.,false)
		var tint := GOLD if mark or not used else ASH
		Kit.icon(self,id,Vector2(x+41,y+37),52,tint)
		var words := Kit.name_of(id)
		var px := 21
		while px>16 and L.face(L.BODY,565,0).get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>311:
			px -= 1
		_word(Vector2(x+80,y+32),words,px,GOLD if mark else (ASH if used else CREAM),L.BODY,HORIZONTAL_ALIGNMENT_LEFT,565)
		var label := text("Used","Usado") if used else (text("Keepsake","Lembrança") if id in CaseFile.ARCHIVE and id not in ActState.FIELD_WORK else text("Collected","Recolhido"))
		if available:
			label += text("    /    Read note","    /    Ler anotação")
			L.diamond(self,Vector2(box.end.x-20.,y+37),4.,GOLD,mark)
		_word(Vector2(x+80,y+57),label,16,ASH if used else SEA,L.BODY,HORIZONTAL_ALIGNMENT_LEFT,530)
	if pages>1:
		_button("bag_prev",Rect2(56,746,181,53),text("Previous   A","Anterior   A"),false,19)
		_button("bag_next",Rect2(737,746,181,53),text("Next   D","Próxima   D"),false,19)
		_center(Vector2(485,779),"%02d    /    %02d"%[bag_page+1,pages],21,GOLD,A.TYPE)
	elif not items.is_empty():
		_word(Vector2(57,781),text("Point at an item to inspect it. Select a diamond to read its note.","Passe o mouse sobre um item. Clique no losango para ler a anotação."),19,ASH)
	var slip := Rect2(969,179,538,344)
	A.paper(self,slip,Color("f3e3bd"),1)
	A.brass_clip(self,Vector2(1410.,177.))
	if current in items:
		_word(Vector2(1008,239),text("FIELD REGISTER","REGISTRO DE CAMPO"),17,A.CARMINE,A.TYPE,HORIZONTAL_ALIGNMENT_LEFT,570,2)
		_word(Vector2(1465,239),"Nº %02d"%(items.find(current)+1),17,A.PEN,A.TYPE,HORIZONTAL_ALIGNMENT_RIGHT)
		Kit.icon(self,current,Vector2(1238.,327.),118.,A.INDIGO)
		_center(Vector2(1238.,418.),Kit.name_of(current),31,A.CARMINE,L.ITALIC)
		var purpose := Kit.use_for(current)
		var size_px := 21
		while size_px>17 and L.face(L.BODY,500,0).get_string_size(purpose,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x>459.:
			size_px -= 1
		_center(Vector2(1238.,462.),purpose,size_px,A.PEN,L.BODY)
		A.flourish(self,Vector2(1241.,484.),76.,Color(A.PEN,.66))
	else:
		_word(Vector2(1005,241),text("Next lead","Próxima pista"),35,A.CARMINE,L.TITLE)
		draw_line(Vector2(1006,263),Vector2(1468,263),Color(A.PEN,.45),1.24,true)
		_paragraph(case.guidance(),Rect2(1007,285,453,153),32,A.INDIGO,A.HAND)
		A.flourish(self,Vector2(1241.,479.),106.,Color(A.PEN,.66))
	var x := 970.
	var strength := player.lamp.charge
	var col := SEA if strength>.18 else ALERT
	_word(Vector2(x,586),text("Flashlight","Lanterna")+"     %d %%"%ceili(strength*100),22,col)
	_word(Vector2(1510.,586),"%d "%player.lamp.spares+text("spares","reservas"),22,ASH,L.BODY,HORIZONTAL_ALIGNMENT_RIGHT)
	draw_rect(Rect2(x,606,540,4),DIM)
	draw_rect(Rect2(x,606,540.*strength,4),col)
	L.diamond(self,Vector2(x+540.*strength,608.),4.6,CREAM,true)
	_word(Vector2(x,655),text("Field finds","Achados do sítio")+"    %02d / 14"%case.found_count(),21,CREAM)
	_word(Vector2(1509,655),"%.2f km"%(case.distance/1000.),21,CREAM,A.TYPE,HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(x,685.),Vector2(1510,685.),EDGE,1.,true)
	A.keycap(self,Vector2(x+17,742.),"B")
	_paragraph(text("Replace a battery. Below 12% with no spares, use the emergency dynamo.","Troque a pilha. Abaixo de 12% e sem reservas, acione o dínamo de emergência."),Rect2(x+58,708,483,98),20,GOLD)


func _draw_map() -> void:
	var inside := case.indoors()
	var region := Atlas.AREA
	A.paper(self,region.grow(6.),Color("efdfb8"),2,true)
	draw_rect(region.grow(2),Color("5e4b2d"),false,1.4)
	A.corners(self,region.grow(-4.),Color("715536"),24.)
	atlas.refresh(case,player,hover,hot)
	var x := 1025.
	var title := text("Ground floor","Térreo") if inside else text("The estate","O sítio")
	if inside and case.upper:
		title = text("Upstairs","Andar de cima")
	_heading(Vector2(x,209),title,475.,43)
	_word(Vector2(1517,205),("III  /  III" if case.upper else "II  /  III") if inside else "I  /  III",19,ASH,A.TYPE,HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(x,228.),Vector2(1518.,228.),EDGE,1.3,true)
	var following := not inside and case.pinned!=""
	var line := text("MARKED FIND","ACHADO MARCADO") if following else text("NEXT LEAD","PRÓXIMA PISTA")
	L.diamond(self,Vector2(x+6,255),5.3,ALERT,true)
	_word(Vector2(x+22,262),line,17,GOLD,L.BODY,HORIZONTAL_ALIGNMENT_LEFT,650,3)
	_paragraph(case.guidance(),Rect2(x,279,491,123),25,CREAM)
	var here := Geo.ground(player.position)
	var diff := atlas.target()-here
	var has_target := case.marker() in (ActState.ROOM_TARGETS if inside else MAP.PLACES)
	if has_target:
		var label := ("%.1f m" if inside else "%.0f m")%diff.length()
		if GameOptions.values.pt:
			label = label.replace(".",",")
		var angle := rad_to_deg(Geo.ground(-player.global_basis.z).angle_to(diff.normalized()))
		var where := text("Ahead","Em frente") if absf(angle)<24. else (text("Behind","Atrás") if absf(angle)>147. else text("Right","À direita") if angle>0 else text("Left","À esquerda"))
		if diff.length()<1.3:
			where = text("Here","Aqui")
		_word(Vector2(x,419),label+"   •   "+where,23,MUTE,L.BODY,HORIZONTAL_ALIGNMENT_LEFT,590)
		var detail := text("Direct","Em linha reta")
		if not inside and atlas.show_trail and atlas.trail_length()>diff.length()+2.:
			detail = text("Trail   %d m","Trilha   %d m")%ceili(atlas.trail_length())
		_word(Vector2(1516,418),detail,18,ASH,L.BODY,HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(x,438),Vector2(1517,438),Color(EDGE,.88),1.)
	var dot := Vector2(x+11,468)
	draw_colored_polygon(PackedVector2Array([dot+Vector2(1,-12),dot+Vector2(-8,7),dot+Vector2(1,3),dot+Vector2(9,7)]),SEA)
	_word(dot+Vector2(23,6),"Lucas",19,CREAM)
	dot.x += 144.
	draw_circle(dot,9.,ALERT,false,2.4,true)
	L.diamond(self,dot,3.3,ALERT,true)
	_word(dot+Vector2(19,6),text("Goal","Destino"),19,CREAM)
	if inside:
		var room := Plan.title(MAP.room(player.position))
		_word(Vector2(x,528),text("CURRENT ROOM","CÔMODO ATUAL"),17,GOLD,L.BODY,HORIZONTAL_ALIGNMENT_LEFT,640,2)
		_word(Vector2(x,568),room,32,CREAM,L.ITALIC)
		var advice := text("Use E at the front door to release the bolt. You can come back inside at any time.","Use E na porta da frente para soltar o ferrolho. Você pode entrar de novo a qualquer hora.")
		if case.has("mobile") and not case.has("end"):
			if case.upper:
				advice = text("Aim at his mask and press V. Shots only stun him. Brass handles open escape routes.","Mire na máscara e aperte V. Tiros só o atordoam. Os puxadores de latão abrem saídas.")
			else:
				advice = text("The blue bird marks a refuge in the winter garden, west of the dining room. Use E to rest.","O pássaro azul marca o refúgio no jardim de inverno, a oeste do jantar. Use E para descansar.")
		elif case.upper:
			advice = text("The service stair is east of the gallery. Open its gate for a second way down.","A escada de serviço fica a leste da galeria. Destranque a grade para abrir outro caminho até o térreo.")
		elif not case.has("line_survived"):
			advice = text("Phone left of the stairs. Pistol on the right. Use E at the front door to get back out.","Telefone à esquerda da escada. Pistola à direita. Para voltar ao jardim, use E na porta da frente.")
		elif case.has("well") and not case.has("line_reply"):
			advice = text("The phone is ringing again, left of the stairs. Use E to pick up the receiver.","O telefone voltou a tocar à esquerda da escada. Use E para atender.")
		elif not case.has("pistol"):
			advice = text("The warden left his pistol to the right of the stairs. Use E at the front door to get back out.","A pistola do caseiro fica à direita da escada. Para voltar ao jardim, use E na porta da frente.")
		elif case.has("unlatched"):
			advice = text("The front door is open. The clock key fits the upstairs gate.","A porta da frente está aberta. A chave do relógio abre a grade no topo da escada.")
		_paragraph(advice,Rect2(x,594,489,88),21,ASH)
	else:
		_button("trail",Rect2(x+303,448,190,42),text("Trail   T","Trilha   T"),atlas.show_trail,18)
		_outdoor_key(x)
	var level := "%d %%"%roundi(100.*atlas.factor())
	_button("out_map",Rect2(x,706,58,53),"−",false,28)
	_button("fit_map",Rect2(x+66,706,123,53),level,false,19)
	_button("in_map",Rect2(x+197,706,58,53),"+",false,26)
	_button("locate",Rect2(x+271,706,222,53),text("Find me   C","Localizar   C"),false,19)
	if _prompt>0.:
		var area_hint := text("Place the pin within the house.","Marque um ponto dentro da casa.") if inside else text("Place the pin within the estate.","Marque um ponto dentro do sítio.")
		_word(Vector2(x+1,793),area_hint,19,ALERT)
	elif case.map_pin().is_finite():
		var distance := ("%.1f m" if inside else "%.0f m")%case.map_pin().distance_to(here)
		if GameOptions.values.pt:
			distance = distance.replace(".",",")
		var pin_word := text("My pin","Meu alfinete")
		_button("my_mark",Rect2(x,768,302,43),pin_word+"   •   "+distance+"    G",true,18)
		_button("erase_mark",Rect2(x+312,768,181,43),text("Remove   Del","Tirar   Del"),false,18)
	else:
		_word(Vector2(x+1,793),text("Wheel   Zoom   •   Drag   Pan   •   0   Fit","Roda   Zoom   •   Arraste   Mover   •   0   Ajustar"),18,ASH)

func _outdoor_key(x: float) -> void:
	var entry := hover.trim_prefix("track_") if hover.begins_with("track_") else ""
	var work := case.has("helena") and case.has("clock") and not case.has("rig")
	var label := text("FIELD FINDS","ACHADOS DO SÍTIO")+"    %02d / 14"%case.found_count()
	var tip := text("Select a number to see the trail. The lamps keep them away. Zoom in to see their reach.","Marque um número para ver a trilha. Os postes afastam as criaturas. Amplie para ver o alcance da luz.")
	if entry in CaseFile.ARCHIVE:
		label = CaseFile.title(entry)
		if case.has(entry):
			tip = text("Collected. Open the journal to inspect it.","Achado guardado. Clique para abrir o caderno.")
		elif not case.reachable_reel(entry):
			tip = text("Open the gate to reach this place.","Abra o portão para chegar até lá.")
		elif entry==case.pinned:
			tip = text("Click again to follow the story lead.","Clique de novo para voltar à pista principal.")
		else:
			tip = text("Click to mark this find. Follow the red circle.","Clique para marcar o achado. Siga o círculo vermelho.")
	elif work:
		var number := 0
		for id in Kit.PARTS:
			if case.has(id):
				number += 1
		label = text("WINCH PARTS","PEÇAS DO GUINCHO")+"    %d / 3"%number
		if hover.begins_with("part_"):
			var part := hover.trim_prefix("part_")
			label = SitePlan.PLACES[part][2 if GameOptions.values.pt else 3]+"   •   "+Kit.name_of(part)
	var px := 19
	while px>15 and L.face(L.BODY,630,1).get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>492.:
		px -= 1
	_word(Vector2(x,524),label,px,GOLD,L.BODY,HORIZONTAL_ALIGNMENT_LEFT,630,1)
	if work:
		for i in 3:
			var id:String = Kit.PARTS[i]
			var key := "part_"+id
			var r := Rect2(x+i*167.,539,159,73)
			hot[key] = r
			var tint := SEA if case.has(id) else (GOLD if hover==key or case.goal()==id else CREAM)
			_panel(r,Color("483723") if hover==key else Color("091419ba"),Color(tint,.66 if case.goal()==id or hover==key else .36))
			Kit.icon(self,id,r.position+Vector2(79.,22.),39.,tint)
			_word(r.position+Vector2(12,24),str(i+1),15,tint,A.TYPE)
			_center(r.position+Vector2(79.,62.),SitePlan.PLACES[id][2 if GameOptions.values.pt else 3],17,tint)
			if case.has(id):
				var a := r.position+Vector2(136.,21.)
				draw_polyline(PackedVector2Array([a+Vector2(-7,-1),a+Vector2(-2,5),a+Vector2(8,-6)]),SEA,2.6,true)
	else:
		_paragraph(tip,Rect2(x,541,493,77),20,ASH)
	_button("cycle",Rect2(x,628,219,51),text("Next find   D","Outro achado   D"),false,19)
	_button("unpin",Rect2(x+229,628,264,51),text("Story lead   X","Pista principal   X"),case.pinned=="",19)


func _draw_puzzle() -> void:
	var m := puzzle
	_heading(Vector2(55,213),CaseFile.title(selected),835.,38)
	var stage := Rect2(51,243,896,536)
	A.shadow(self,stage,.61)
	draw_texture_rect(A.PULP,stage,false,Color("152424") if m.mode!=BenchPuzzle.Mode.ORDER else Color("452d23"))
	draw_rect(stage,Color("70533a"),false,1.8,true)
	draw_rect(stage.grow(-5.),Color("72563585"),false,1.,true)
	A.corners(self,stage.grow(-6.),Color(A.BRASS,.72),24.)
	draw_line(Vector2(968.,168),Vector2(968.,788),Color(A.BRASS,.26),1.,true)
	_word(Vector2(992,209),text("CUE SHEET","ROTEIRO DE ESCUTA") if m.archive else (text("DARKROOM","LABORATÓRIO") if m.picture else text("WORKBENCH","BANCADA")),18,GOLD,L.BODY,HORIZONTAL_ALIGNMENT_LEFT,600,4)
	var instruction := m.guide()
	_paragraph(instruction,Rect2(990,239,522,244),25,CREAM)
	if m.help>0:
		_word(Vector2(993,496),text("HINT","DICA")+"  %d / 2"%m.help,17,SEA)
	if not _announcement.is_empty():
		_paragraph(_announcement,Rect2(990,501,524,78),26,SEA,L.ITALIC)
	elif _bad and _prompt>0:
		_word(Vector2(993,559),(text("Check the order and the arrows.","Confira a ordem e as setas.") if m.archive else (text("The edges do not meet yet.","As bordas ainda não se encaixam.") if m.picture else text("The mechanism is still locked.","O mecanismo continua travado."))),21,ALERT)
	else:
		var status := text("Moves","Movimentos")+"   %03d"%m.moves
		if m.archive and voice.playing:
			status = "%05.2f s    /    %05.2f s"%[voice.get_playback_position(),voice.stream.get_length()]
		if m.mode==BenchPuzzle.Mode.THREAD:
			status = text("Follow the route by clicking the pins.","Clique nos alfinetes para traçar o caminho.")
		if m.mode==BenchPuzzle.Mode.PIPE:
			status = text("Connected","Ligados")+"   %d / %d"%[m.flow.size(),m.w*m.h]
		if m.mode==BenchPuzzle.Mode.TUNER:
			status = text("Signal","Sinal")+"     %d %%"%roundi(m.clarity()*100.)
		_word(Vector2(993,559),status,21,ASH)
	if not m.archive and (m.id in CaseFile.ITEMS or m.id in ActState.FIELD_WORK.values()):
		var field_id:Variant=ActState.FIELD_WORK.find_key(m.id)
		var pickup:String=str(field_id) if field_id!=null else m.id
		if m.note in Work.HINTS:
			_word(Vector2(992.,452.),CaseFile.choose(Work.HINTS[m.note]),19,ALERT)
		else:
			var ready:=m.valid()
			Kit.icon(self,pickup,Vector2(1026.,436.),61.,SEA if ready else GOLD)
			var msg:=text("READY","PRONTO") if ready else text("REWARD","RECOMPENSA")
			_word(Vector2(1073.,428.),msg,15,SEA if ready else ASH,L.BODY,HORIZONTAL_ALIGNMENT_LEFT,660,2)
			_word(Vector2(1073.,456.),Kit.name_of(pickup),21,SEA if ready else GOLD,L.BODY,HORIZONTAL_ALIGNMENT_LEFT,590)
	var has_audio := m.id in ["chapel","radio","recorder","tv"] or m.archive
	_button("hint",Rect2(989,591,257,56),text("Hint   H","Dica   H"),m.help>0)
	_button("undo",Rect2(1257,591,265,56),text("Undo   Z","Desfazer   Z"))
	_button("reset",Rect2(989,657,257,56),text("Reset   R","Reiniciar   R"))
	if m.picture and m.picture.style=="turn":
		_button("reverse",Rect2(1257,657,265,56),text("Flip   F","Virar   F"))
	if has_audio:
		_button("listen",Rect2(1257,657,265,56),text("Stop   L","Parar   L") if voice.playing else text("Listen   L","Ouvir   L"))
	_button("ok",Rect2(989,730,533,61),text("Confirm      Enter","Confirmar      Enter"),true,24)
	match m.mode:
		BenchPuzzle.Mode.ABACUS,BenchPuzzle.Mode.SAMPLES,BenchPuzzle.Mode.PUMP,BenchPuzzle.Mode.WINCH:
			Work.draw(self,m,hands)
		BenchPuzzle.Mode.LEDGER:
			_ledger(m)
		BenchPuzzle.Mode.THREAD:
			_thread(m)
		BenchPuzzle.Mode.PRINT:
			_draw_negative(m)
		BenchPuzzle.Mode.SPLICE:
			_draw_reel(m)
		BenchPuzzle.Mode.PIPE, BenchPuzzle.Mode.LIGHTS:
			_grid(m)
		BenchPuzzle.Mode.POUR:
			for i in 3:
				var p := Vector2(238.+i*258.,596.)
				var box_height: float = 131.+BenchPuzzle.CAPACITY[i]*23.
				var r := Rect2(p-Vector2(77.,box_height),Vector2(154.,box_height))
				var key := "v"+str(i)
				hot[key] = r.grow(13.)
				var amount:=float(m.digits[i])
				if hands.flow_age<1. and hands.before.size()==3:
					amount = lerpf(float(hands.before[i]),amount,smoothstep(0.,1.,hands.flow_age))
				var filled : float = amount/BenchPuzzle.CAPACITY[i]
				Faceplates.canister(self,r,filled,m.token(i),hover==key or m.selected==i,m.from==i)
				_center(p+Vector2(0.,72.),"%d L"%BenchPuzzle.CAPACITY[i],26,GOLD)
			_center(Vector2(500,731),text("Drag a can onto another, or select both in order.","Arraste uma lata até outra ou selecione as duas em ordem."),21,ASH)
		BenchPuzzle.Mode.ORDER:
			_place_cards(m)
		BenchPuzzle.Mode.AUDIO:
			for i in 4:
				var center := Vector2(189.+i*206.,555.)
				_cell(i,Rect2(center-Vector2(90,92),Vector2(180,184)),m)
				_center(center+Vector2(0,52),m.token(i),23,CREAM)
				for v in 18:
					var amp := (1.+cos(v*1.312+i*1.513))*.5*17.+2.
					var p := center+Vector2((v-8.5)*6.41,-21.)
					draw_line(p-Vector2(0.,amp),p+Vector2(0.,amp),SEA,2.1)
				_center(Vector2(center.x,377.),m.token(m.digits[i]) if i<m.digits.size() else "—",26,GOLD)
			_center(Vector2(500.,309.),text("CLARA’S SOUND GAME","BRINCADEIRA DA CLARA"),18,ASH)
		_:
			_dials(m)
	Work.transit(self,m,hands)

func _cell(i: int,r: Rect2,m: BenchPuzzle) -> void:
	var key := "v"+str(i)
	hot[key] = r
	var lit := hover==key or m.selected==i
	var source := m.from==i
	_panel(r,Color("38514b") if source else (Color("263b3b") if lit else PLATE),GOLD if lit else (SEA if source else DIM),2. if lit else 1.)

func _grid(m: BenchPuzzle) -> void:
	var d := minf(112.,457./m.h)
	var base := Vector2(500.,508.)-Vector2(m.w-1.,m.h-1.)*d*.5
	var lights := m.mode==BenchPuzzle.Mode.LIGHTS
	for i in m.digits.size():
		var c := base+Vector2(i%m.w,i/m.w)*d
		var side := Vector2.ONE*(d-6.)
		_cell(i,Rect2(c-side*.5,side),m)
		if lights:
			var lit: bool = m.digits[i]==1
			Faceplates.dial_ring(self,c,d*.297,4.3,Color("bb9355"))
			draw_circle(c,d*.254,Color("634226") if lit else DIM)
			draw_circle(c,d*.217,GOLD if lit else INK)
			if lit:
				A.shade(self,Rect2(c-Vector2.ONE*d*.7,Vector2.ONE*d*1.4),Color(GOLD,.29))
			draw_arc(c,d*.153,PI,PI*1.48,12,Color(CREAM,.73 if lit else .15),2.7,true)
			continue
		var wire := MUTE if i in m.flow else Color("937252")
		for j in 4:
			var delta := Vector2.UP.rotated(j*PI*.5)*d*.5
			if int(m.digits[i]) & (1<<j):
				draw_line(c,c+delta,wire,d*.127,true)
			if m.help==2 and (int(m.solution[i]) & (1<<j)):
				draw_line(c,c+delta,GOLD,2.1,true)
		draw_circle(c,d*.113,wire)
		draw_circle(c,d*.047,PLATE)
		Faceplates.screw(self,c,d*.063)
	if not lights:
		_center(base-Vector2(d*.92,-7),text("IN","IN"),18,GOLD)
		_center(base+Vector2(d*(m.w-.041),d*(m.h-1)+7),text("OUT","FIM"),18,GOLD)

func _dials(m: BenchPuzzle) -> void:
	var tuning := m.mode==BenchPuzzle.Mode.TUNER
	var gears := m.mode==BenchPuzzle.Mode.GEAR
	var separation := minf(208.,793./m.w)
	if tuning:
		var screen := Rect2(119,282,766,155)
		_panel(screen.grow(9.),Color("2f3230"),Color("937448"))
		_panel(screen,Color("071417"),DIM)
		for i in 29:
			var top := Vector2(132.+i*26.4,291.)
			draw_line(top,top+Vector2(0,137),Color(SEA,.099),1.)
		for i in 9:
			draw_line(Vector2(129.,291.+i*17.),Vector2(875.,291.+i*17.),Color(SEA,.1),1.)
		for side in [-1.,1.]:
			for v in [-1.,1.]:
				Faceplates.screw(self,screen.get_center()+Vector2(385.*side,80.*v),5.)
		for channel in m.digits.size():
			var p := Vector2(136,293+134.*(channel+.5)/m.w)
			for lane in 2:
				var line := PackedVector2Array()
				var value: float = m.solution[channel] if lane==0 else m.digits[channel]
				for k in 282:
					var u := k/281.
					var v := sin(u*54.2+value*TAU/m.limit[channel])*.67+.28*cos(u*118.+value*1.754)
					line.append(p+Vector2(u*731.,v*56./m.w))
				draw_polyline(line,GOLD if lane==0 else Color(SEA,.88),1.44 if lane==0 else 2.4,true)
	elif gears:
		var target := PackedStringArray()
		for val in m.solution:
			target.append(str(val))
		_center(Vector2(500,352),text("Target     ","Referência     ")+"   ".join(target) if m.id!="east" else text("SCHOOL   /   EAST LINE","ESCOLA   /   LINHA LESTE"),26,GOLD,L.TITLE)
	elif m.id=="clock" or m.id=="tin":
		_center(Vector2(500.,346.),text("CLOCKWORK","MECANISMO DE CORDA"),22,GOLD,L.TITLE)
	else:
		_center(Vector2(500.,343.),"SANTA MÔNICA",25,GOLD,L.TITLE)
		L.bookend(self,Vector2(500,334),153,113,GOLD,false)
	for i in m.w:
		var p := Vector2(499.+(i-(m.w-1.)*.5)*separation,565. if tuning else 517.)
		var x := minf(82.,separation*.439)
		var key := "v"+str(i)
		hot[key] = Rect2(p-Vector2(x,102),Vector2(2.*x,204.))
		var active := hover==key or m.selected==i
		if gears or tuning:
			Faceplates.rotor(self,p,minf(60.,x-12.),m.token(i),m.digits[i],m.limit[i],active,tuning)
		else:
			Faceplates.lockwheel(self,p,x,m.token(i),active)
		if i<m.labels.size():
			_center(p+Vector2(0.,139.),str(m.labels[i]),21,ASH)
	if not tuning:
		_center(Vector2(500.,727.),text("Drag a wheel up or down, or turn it with W / S.","Arraste um disco para cima ou para baixo ou gire com W / S."),19,ASH)

func _draw_reel(m: BenchPuzzle) -> void:
	var b := m.reel
	var playhead := voice.get_playback_position() if voice.playing else -1.
	var cursor := 0.
	_paragraph(b.how(),Rect2(87,267,809,67),23,GOLD)
	for i in ReelArchive.COUNT:
		var value: int = m.digits[i]
		var reversed := value>=ReelArchive.COUNT
		var length := b.durations[value%ReelArchive.COUNT]*.1
		var at := Vector2(79.+i%3*283.,345.+i/3*147.)
		_cell(i,Rect2(at,Vector2(270.,134.)),m)
		var tint := ALERT if reversed else SEA
		var active := (solo<0 and playhead>=cursor and playhead<cursor+length) or (playhead>=0. and i==solo)
		_word(at+Vector2(16,31),"%02d   "%(i+1)+m.token(i),19,CREAM)
		var arrow := at+Vector2(227,23)
		var dir := -1 if reversed else 1
		draw_line(arrow-Vector2(15,0),arrow+Vector2(15,0),tint,2.,true)
		for sign_y in [-1,1]:
			draw_line(arrow+Vector2(16*dir,0),arrow+Vector2(8*dir,7*sign_y),tint,2.,true)
		_panel(Rect2(at+Vector2(14,45),Vector2(242,53)),Color("041014"),DIM)
		if b.ready:
			var peaks := b.heights[value]
			for j in peaks.size():
				var h := maxf(1.,sqrt(peaks[j])*24.)
				var dot := at+Vector2(19+j*4.,71.5)
				draw_line(dot-Vector2(0,h),dot+Vector2(0,h),tint,2.5)
		if active:
			var ratio := clampf((playhead-(0. if solo>=0 else cursor))/length,0.,1.)
			var needle := at+Vector2(16.+ratio*238.,44.)
			draw_line(needle,needle+Vector2(0,55.),GOLD,3.4,true)
		_word(at+Vector2(16,121),"%.1f s"%length,16,ASH)
		_word(at+Vector2(253,121),text("REVERSED","INVERTIDO") if reversed else text("FORWARD","NORMAL"),15,tint,L.BODY,HORIZONTAL_ALIGNMENT_RIGHT,620,1)
		cursor += length
	_button("solo",Rect2(78,669,269,60),text("Play strip   T","Ouvir trecho   T"),voice.playing and solo>=0,21)
	_button("reverse",Rect2(362,669,258,60),text("Reverse   F","Inverter   F"),false,21)
	_paragraph(text("All six arrows must point right.","As seis setas devem apontar para a direita."),Rect2(653,668,259,78),19,ASH)

func _draw_negative(m: BenchPuzzle) -> void:
	var origin := Vector2(125.,264.)
	var full := Vector2(748.,496.)
	var dims := full/Vector2(m.w,m.h)
	var plate := m.picture
	_panel(Rect2(origin,full).grow(11.),Color("241f1b"),EDGE,2.)
	for i in m.digits.size():
		var slot := "v"+str(i)
		var tile: int = m.digits[i]
		var flipped := tile>=plate.count
		var pos := origin+Vector2(i%m.w,i/m.w)*dims
		var r := Rect2(pos,dims)
		hot[slot] = r
		draw_set_transform(anchor+r.get_center()*zoom,PI if flipped else 0.,Vector2.ONE*zoom)
		draw_texture_rect_region(PhotoLab.SHEET,Rect2(-dims*.5,dims).grow(-1.32),plate.patch(tile))
		draw_set_transform(anchor,0.,Vector2.ONE*zoom)
		if m.help==2:
			var stamp := pos+Vector2(5,5)
			_panel(Rect2(stamp,Vector2(41,30)),Color("131212"),DIM)
			_center(stamp+Vector2(20.,22.),"%02d"%(1+tile%plate.count),19,ALERT if flipped else CREAM)
		if m.from==i or hover==slot or m.selected==i:
			draw_rect(r.grow(-2.),SEA if m.from==i else GOLD,false,4.,true)
			if m.from==i:
				draw_rect(r.grow(-4.),Color(SEA,.22))
	for side: float in [0.,1.]:
		for i in 18:
			var x := origin.x+24.+i*41.
			var y := 253.+side*510.
			draw_rect(Rect2(x,y,19.,7.),Color("937a51"))

func _place_cards(m:BenchPuzzle) -> void:
	var runner := Rect2(493,313,12,380)
	draw_rect(runner,Color("6c392a"))
	for side in [-1.,1.]:
		var x:float = 499.+side*273.
		draw_line(Vector2(x,347),Vector2(x,674),Color(GOLD,.47),1.25,true)
	for i in m.digits.size():
		var p := Vector2(499.+(i%2-.5)*269.,510.+(i/2-.5)*174.)
		var box := Rect2(p-Vector2(119.,70.),Vector2(238.,140.))
		var slot := "v"+str(i)
		hot[slot] = box
		var held := m.from==i
		var lit := hover==slot or m.selected==i
		draw_circle(p,85.,Color("7c7463"))
		draw_circle(p,79.,Color("4d4f45"))
		draw_circle(p,75.,Color("b39868"),false,2.,true)
		draw_circle(p,65.,Color("1c2522"))
		A.paper(self,box,Color("cee4d3") if held else (Color("fff0c5") if lit else Color("e9d7af")),0)
		var ink := A.INDIGO if held else A.PEN
		draw_rect(box.grow(-9.),Color(ink,.52),false,1.12,true)
		A.corners(self,box.grow(-9.),ink,19.)
		_center(p-Vector2(0,33),"%02d"%(i+1),18,A.CARMINE,A.TYPE)
		_word(p+Vector2(0,17.),m.token(i),43,ink,A.HAND,HORIZONTAL_ALIGNMENT_CENTER,615)
		A.flourish(self,p+Vector2(0,38.),60.,Color(ink,.7))
		if lit or held:
			draw_rect(box.grow(4.),SEA if held else GOLD,false,3.,true)
			L.diamond(self,p-Vector2(0,70),7.4,SEA if held else A.CARMINE,true)
	_center(Vector2(499,298),text("KITCHEN","COZINHA"),19,GOLD,A.TYPE)
	_center(Vector2(499,733),text("LIVING ROOM","ESTAR"),19,GOLD,A.TYPE)
	_center(Vector2(135,515),text("Window","Janela"),23,CREAM,L.ITALIC)
	_center(Vector2(860,515),text("Hall","Corredor"),23,CREAM,L.ITALIC)

func _ledger(m: BenchPuzzle) -> void:
	var table := m.ledger.table
	var note := text("Pick two labels in the same column to swap them.","Troque duas etiquetas da mesma coluna.")
	var paper := Rect2(71,259,857,500)
	A.paper(self,paper,Color("ece1be"),1)
	draw_rect(paper.grow(-13),Color("61462988"),false,1.2,true)
	A.brass_clip(self,Vector2(865,253))
	_word(Vector2(491,307),note,24,A.PEN,L.ITALIC,HORIZONTAL_ALIGNMENT_CENTER,640)
	draw_line(Vector2(103,327),Vector2(895,327),Color(A.PEN,.64),1.5)
	var stride := 342./m.h
	var margin := 166.
	for col in 2:
		_word(Vector2(398.+col*322.,364.),CaseFile.choose(table.heading[col]),21,A.INDIGO,A.TYPE,HORIZONTAL_ALIGNMENT_CENTER,610,2)
	draw_line(Vector2(235,327),Vector2(235,731),Color(A.CARMINE,.63),1.5,true)
	draw_line(Vector2(558,327),Vector2(558,731),Color(A.PEN,.33),1.,true)
	for row in m.h:
		var y := 379.+stride*(row+.5)
		draw_line(Vector2(99,y-stride*.5),Vector2(896,y-stride*.5),Color(A.PEN,.42),1.,true)
		if m.id=="mail":
			A.seal(self,Vector2(margin,y),27.,str(table.rows[row]),A.CARMINE,false)
		else:
			_word(Vector2(margin,y+8.),str(table.rows[row]),24,A.CARMINE,A.TYPE,HORIZONTAL_ALIGNMENT_CENTER)
		for col in 2:
			var index := row*2+col
			var card := Rect2(252.+col*322.,y-stride*.5+7.,290.,stride-14.)
			var key := "v"+str(index)
			hot[key] = card.grow(3.)
			var active := hover==key or m.selected==index
			var held := m.from==index
			var tint := Color("c2e4db") if held else (Color("fef3d1") if active else (Color("ddd6ae") if col==0 else Color("e2bf93")))
			A.paper(self,card,tint,0)
			var edge := A.INDIGO if held else (A.CARMINE if active else Color("6d4c29"))
			draw_rect(card.grow(-2.),edge,false,3. if active or held else .9,true)
			draw_circle(card.position+Vector2(16.,card.size.y*.5),5.,Color("624a2d"))
			draw_circle(card.position+Vector2(16.,card.size.y*.5),3.,Color("39271d"))
			draw_line(card.position+Vector2(32,3),card.position+Vector2(32,card.size.y-3),Color(A.CARMINE,.44),1.6,true)
			var facing := A.HAND if m.id!="survey" else A.TYPE
			_word(card.get_center()+Vector2(13.,9.5),m.ledger.label(m.digits[index],col),34 if m.id!="survey" else 28,A.PEN,facing,HORIZONTAL_ALIGNMENT_CENTER,650)
			if held:
				L.diamond(self,card.end-Vector2(14,card.size.y*.5),6.,edge,true)

func _thread(m: BenchPuzzle) -> void:
	var center := Vector2(496.,509.)
	var scale_map := Vector2(1.47,1.47)
	var points: Array[Vector2] = []
	var positions := [Vector2(263,311),Vector2(808,424),Vector2(635,672),Vector2(258,538),Vector2(192,695),Vector2(800,308),Vector2(805,526)]
	var paper := Rect2(69.,258.,863.,503.)
	A.paper(self,paper,Color("e7d5aa"),1,true)
	draw_rect(paper.grow(-7.),Color(A.PEN,.53),false,1.2,true)
	A.corners(self,paper.grow(-7.),Color(A.PEN,.84),24.)
	Geo.landscape(self,center,scale_map,.82)
	Atlas.compass(self,Vector2(146,420),36.)
	A.etch(self,A.Mark.RAVEN,Rect2(114,557,89,91),Color(A.PEN,.71))
	A.etch(self,A.Mark.MANOR,Rect2(468,440,72,65),Color(A.PEN,.91))
	A.etch(self,A.Mark.CHAPEL,Rect2(253,601,59,62),Color(A.PEN,.9))
	A.etch(self,A.Mark.SHED,Rect2(584,463,64,53),Color(A.PEN,.96))
	A.etch(self,A.Mark.WELL,Rect2(404,525,45,48),Color(A.PEN,.87))
	_center(Vector2(825,621),"Santa Mônica",27,A.PEN,A.HAND)
	A.flourish(self,Vector2(826,644),58.,Color(A.PEN,.84))
	for id in LogSheet.ROUTE:
		points.append(center+Geo.xy(id)*scale_map)
	for i in range(1,m.digits.size()):
		var a := points[m.digits[i-1]]
		var b := points[m.digits[i]]
		draw_line(a+Vector2(2.,3.),b+Vector2(2.,3.),Color(.07,.04,.012,.29),4.,true)
		draw_line(a,b,Color("85241b"),4.2,true)
		draw_line(a-Vector2(0,.96),b-Vector2(0,.96),Color("c34830"),1.13,true)
	for i in points.size():
		var key := "v"+str(i)
		var order := m.digits.find(i)
		var p := points[i]
		var c:Vector2 = positions[i]
		var tag := Rect2(c-Vector2(80,23),Vector2(160,46))
		var on := m.selected==i or hover==key
		hot[key] = tag
		hot["pin"+str(i)] = Rect2(p-Vector2(21.,21.),Vector2(42.,42.))
		draw_dashed_line(c,p,Color("593a23af"),1.56,4.2,true)
		draw_circle(p+Vector2(3,4),15.,Color(.09,.05,.02,.36))
		draw_circle(p,17.,Color("8c261c") if order>=0 else Color("39332a"))
		draw_circle(p,14.5,Color("f5dcb89a"),false,1.4,true)
		if on:
			draw_circle(p,20.,Color("fff4d2"),false,3.,true)
		if order>=0:
			_center(p+Vector2(0,7.),str(order+1),19,CREAM)
		else:
			draw_circle(p-Vector2(4,4),4.,Color("e0c28e"))
		A.shadow(self,tag)
		var fill := Color("74291e") if order>=0 else (Color("153f3b") if on else Color("302d23"))
		draw_rect(tag,fill)
		draw_rect(tag.grow(-3.),GOLD if on else Color(A.BRASS,.58),false,2. if on else 1.)
		_word(c+Vector2(0,8.),m.ledger.label(i,0),23,GOLD if on else CREAM,L.ITALIC,HORIZONTAL_ALIGNMENT_CENTER,650)
	_word(Vector2(896.,728.),"%02d  /  07"%m.digits.size(),24,A.PEN,A.TYPE,HORIZONTAL_ALIGNMENT_RIGHT)
