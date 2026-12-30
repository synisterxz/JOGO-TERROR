extends SceneTree
## Compare the live assembly to every original PCM master. A keyboard and
## pointer exercise uses exactly the same local coordinates as the UI.
const Solver = preload("res://tests/Mechanisms.gd")
var errors := 0
var samples := 0
var checks := 0
var desk: Investigation
var sound: EstateAudio
var actor: LucasController
var state := ActState.new()
var hud: GameHUD
var snaps := ""

func _init() -> void:
	call_deferred("_test")

func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		printerr("FAIL ",what)
		errors += 1

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	desk.handle(event)

func click(item: String, reverse := false) -> void:
	if item not in desk.hot:
		check(false,"not drawn "+item)
		return
	var event := InputEventMouseButton.new()
	event.position = desk.anchor+desk.hot[item].get_center()*desk.zoom
	event.button_index = MOUSE_BUTTON_RIGHT if reverse else MOUSE_BUTTON_LEFT
	for down in [true,false]:
		event.pressed = down
		desk.handle(event)

func snap(name_of: String) -> void:
	if snaps=="":
		return
	for i in 3:
		await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	check(im.save_png(snaps.path_join(name_of+".png"))==OK,"save "+name_of)

func _test() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	if DisplayServer.get_name()!="headless" and not OS.get_cmdline_user_args().is_empty():
		snaps = OS.get_cmdline_user_args()[0]
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(1280,720)
	var catalog := ReelArchive.library()
	check(catalog.reels.size()==14,"index")
	for id in CaseFile.ARCHIVE:
		var model := BenchPuzzle.new(id)
		var sound_bank := model.reel
		var master := ReelArchive.original(id)
		var original := master.data
		samples += original.size()/2
		check(sound_bank.ready and sound_bank.tracks.size()==12,"unpack "+id)
		check(model.digits!=model.solution,"scramble "+id)
		check(original!=sound_bank.cut_audio(model.digits).data,"scrambled audio "+id)
		var start := model.digits.duplicate()
		model.press(1,-1)
		check(start!=model.digits,"reverse "+id)
		model.press(1,-1)
		check(model.digits==start,"two reversals "+id)
		model.press(0)
		model.press(4)
		var saved := BenchPuzzle.new(id,JSON.parse_string(JSON.stringify(model.snapshot())))
		check(saved.digits==model.digits,"snapshot "+id)
		check(Solver.operate(saved),"live solution "+id)
		check(sound_bank.cut_audio(saved.digits).data==original,"PCM round trip "+id)
		for i in 6:
			check(Array(sound_bank.heights[i]).max()>.04,"signal "+id+" "+str(i))
			var rev := sound_bank.heights[i+6].duplicate()
			rev.reverse()
			check(sound_bank.heights[i]==rev,"wave direction "+id+" "+str(i))
		for pt in [true,false]:
			GameOptions.values.pt = pt
			check(not ReelArchive.coda(id).is_empty() and not sound_bank.how().is_empty(),"translations "+id)
		for corrupt in [[-1,0,1,2,3,4],[1,1,2,3,4,5],[0,1,2,3,4,16],[1,2,3],[null,1,2,3,4,5]]:
			check(not model._compatible({"values":corrupt}),"bad input "+id)
	GameOptions.values.pt = true
	sound = EstateAudio.new()
	root.add_child(sound)
	actor = load("res://scenes/Player.tscn").instantiate()
	root.add_child(actor)
	actor.enabled = false
	hud = load("res://scenes/HUD.tscn").instantiate()
	root.add_child(hud)
	hud.setup(actor,sound,state)
	desk = hud.desk
	state.mark("station")
	hud.open("record","station")
	key(KEY_R)
	check(desk.puzzle!=null and desk.puzzle.archive,"open reel")
	var order := desk.puzzle.digits.duplicate()
	key(KEY_RIGHT)
	key(KEY_F)
	check(desk.puzzle.digits[1]!=order[1],"keyboard reversal")
	key(KEY_Z)
	key(KEY_T)
	check(desk.voice.playing and desk.solo==1,"preview one")
	key(KEY_L)
	key(KEY_L)
	check(desk.voice.playing and desk.solo==-1,"preview all")
	if snaps!="":
		await snap("reel")
		click("v2",true)
		check(desk.puzzle.digits[2]!=order[2],"right click")
		click("reverse")
		check(desk.puzzle.digits==order,"reverse button")
		click("v2")
		click("v3")
		check(desk.puzzle.digits!=order,"splice mouse")
		click("undo")
		check(desk.puzzle.digits==order,"undo button")
		click("hint")
		check(desk.puzzle.help==1,"hints")
		await snap("reelhint")
		state.restored.station = true
		desk.present("journal","station")
		desk.memory = true
		desk._listen()
		await snap("sideb")
		GameOptions.values.pt = false
		desk.present("puzzle","school")
		await snap("reelen")
	hud.resume()
	sound.stop_all()
	var until := Time.get_ticks_msec()+127
	while Time.get_ticks_msec()<until:
		await process_frame
	print("TAPES TEST • ",checks," checks • ",samples," PCM samples • ",errors," failures")
	quit(1 if errors else 0)
