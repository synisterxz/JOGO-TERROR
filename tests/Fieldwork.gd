extends "res://tests/Tapes.gd"
## Pointer actions in the production Control, including off-target drops,
## reverse wheel travel, saved assemblies and keyboard-only operation.
const Kit := preload("res://scripts/FieldKit.gd")
const Hands := preload("res://scripts/WorkHands.gd")

func press_at(q:Vector2,down:bool) -> void:
	var e:=InputEventMouseButton.new()
	e.position=desk.anchor+q*desk.zoom
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=down
	desk.handle(e)

func move_to(q:Vector2) -> void:
	var e:=InputEventMouseMotion.new()
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	e.position=desk.anchor+q*desk.zoom
	desk.handle(e)

func drag(origin:Vector2,destination:Vector2) -> void:
	press_at(origin,true)
	for n in 6:
		move_to(origin.lerp(destination,(n+1.)/6.))
	press_at(destination,false)

func frame() -> void:
	if DisplayServer.get_name()=="headless":
		await process_frame
	else:
		await RenderingServer.frame_post_draw

func photograph(id:String) -> void:
	if snaps!="":
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		check(im.save_jpg(snaps.path_join(id+".jpg"),.96)==OK,"capture "+id)

func point(slot:int) -> Vector2:
	var id:="v"+str(slot)
	if not desk.hot.has(id):
		check(false,"Missing target "+id+" in "+desk.page+" "+desk.selected)
		return Vector2.ZERO
	return desk.hot[id].get_center()

func station(id:String) -> void:
	hud.open("puzzle",id)
	await frame()
	check(desk.puzzle!=null and desk.selected==id,"open "+id)

func _test() -> void:
	ActState.practice=true
	GameOptions.loaded=true
	GameOptions.values=GameOptions.DEFAULTS.duplicate()
	var args:=OS.get_cmdline_user_args()
	if DisplayServer.get_name()!="headless" and not args.is_empty():
		snaps=args[0]
		DirAccess.make_dir_recursive_absolute(snaps)
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(1280,720)
	sound=EstateAudio.new()
	root.add_child(sound)
	actor=load("res://scenes/Player.tscn").instantiate()
	root.add_child(actor)
	actor.enabled=false
	hud=load("res://scenes/HUD.tscn").instantiate()
	root.add_child(hud)
	hud.setup(actor,sound,state)
	desk=hud.desk
	for name_of in ["abacus","prime","measure","rig"]:
		var board:=BenchPuzzle.new(name_of)
		check(Solver.operate(board),"keyboard solution "+name_of)
		check(BenchPuzzle.new(name_of,JSON.parse_string(JSON.stringify(board.snapshot()))).valid(),"snapshot "+name_of)
	var tamper:=BenchPuzzle.new("rig",{"values":[0,1,3,12]})
	check(tamper.digits==tamper.start,"reject unsupported crank")
	tamper=BenchPuzzle.new("prime",{"values":[0,2,1]})
	check(tamper.digits==tamper.start,"reject sealed empty pump")
	for id in ["gate","radio","east"]:
		await station(id)
		var prior:=desk.puzzle.digits.duplicate()
		drag(point(0),point(0)-Vector2(0,48))
		check(desk.puzzle.digits[0]==(prior[0]+2)%desk.puzzle.limit[0],"spin "+id)
		key(KEY_Z)
		key(KEY_Z)
		check(desk.puzzle.digits==prior,"undo drag "+id)
		await photograph(id)
	for id in ["seating","fuel","mail","album","station","measure"]:
		await station(id)
		var prior:=desk.puzzle.digits.duplicate()
		var dest:=2 if id=="mail" else 1
		press_at(point(0),true)
		move_to(point(0).lerp(point(dest),.6))
		await frame()
		await photograph(id+"_drag")
		move_to(point(dest))
		press_at(point(dest),false)
		check(desk.puzzle.digits!=prior and desk.puzzle.from==-1,"drag "+id)
		key(KEY_Z)
		check(desk.puzzle.digits==prior,"undo "+id)
		drag(point(0),Vector2(11,88))
		check(desk.puzzle.digits==prior and desk.puzzle.from==-1,"cancel "+id)
	await photograph("measure")
	for i in 5:
		var j:=desk.puzzle.digits.find(i)
		if i!=j:
			drag(point(i),point(j))
	check(desk.puzzle.valid(),"samples sorted")
	await station("abacus")
	for i in 3:
		var goal:=Vector2(Hands.LEFT+desk.puzzle.solution[i]*Hands.STEP,Hands.ROWS[i])
		drag(point(i),goal)
	check(desk.puzzle.valid(),"sliding beads")
	await photograph("abacus")
	await station("prime")
	var high:=Vector2(482,413)
	var low:=Vector2(482,617)
	drag(high,low)
	click("v1")
	check(desk.puzzle.digits==[0,0,0],"pump opens early")
	press_at(high,true)
	for pos in [low,low,high,high,low,low]:
		move_to(pos)
	press_at(low,false)
	check(desk.puzzle.digits==[1,5,0],"pressure")
	await photograph("prime")
	click("v1")
	check(desk.puzzle.valid(),"sealed")
	await station("rig")
	drag(point(0),point(3))
	check(desk.puzzle.digits==[0,0,0,0],"wrong winch socket rejected")
	drag(point(1),point(3))
	await photograph("rig")
	hud.resume()
	await station("rig")
	check(desk.puzzle.digits==[2,0,0,0],"pulley on resume")
	drag(point(0),point(4))
	drag(point(2),point(5))
	await frame()
	check(desk.puzzle.assembled(),"slot assembly")
	press_at(Hands.DRUM+Vector2.UP*120.,true)
	for i in range(1,61):
		move_to(Hands.DRUM+Vector2.UP.rotated(TAU*i/60.)*120.)
		if i==36:
			await photograph("wind")
	press_at(Hands.DRUM+Vector2.UP*120.,false)
	check(desk.puzzle.valid(),"turn by dragging "+str(desk.puzzle.digits))
	key(KEY_R)
	for i in [1,3,0,4,2,5]:
		for j in 7:
			if desk.puzzle.selected!=i:
				key(KEY_D)
		key(KEY_E)
	for i in 12:
		key(KEY_E)
	check(desk.puzzle.valid(),"keyboard mount and crank")
	hud.resume()
	sound.stop_all()
	var until := Time.get_ticks_msec()+180
	while Time.get_ticks_msec()<until:
		await process_frame
	print("FIELDWORK TEST • ",checks," checks • ",errors," failures")
	quit(1 if errors else 0)
