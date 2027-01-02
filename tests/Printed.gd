extends "res://tests/ActI.gd"
## Verify each prop in the running 3D scene. Changing a prop's physical
## appearance must not change the collision or the measured interaction ray.
var output := ""
var checks := 0

func check(ok:bool,label:String) -> void:
	checks += 1
	super.check(ok,label)

func _snap(label:String,frames:=3) -> void:
	if output=="":
		return
	for i in frames:
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	check(image.save_png(output.path_join("mundo_"+label+".png"))==OK,label+" capture")
	print("VIEW ",label," ",image.get_size())

func _inspect(id:String,at:Vector3,where:Vector3=Vector3.ZERO) -> void:
	var point:Vector3 = Route.POINTS[id] if where==Vector3.ZERO else where
	p.lamp.enabled = true
	await stand(point,at)
	p.lamp.follow(p.lens,p.rig,.16,true)
	game.hud.overlay.age = 32.
	game.hud.overlay._attention = 1.
	game.hud.overlay._prompt = id
	game.hud.overlay.goal_time = 0.
	game.hud.overlay.time_left = 0.
	check(p.inspect()==id,"reach "+id+" got "+p.inspect())
	await _snap(id)

func _start() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	if DisplayServer.get_name()!="headless" and not OS.get_cmdline_user_args().is_empty():
		output = OS.get_cmdline_user_args()[0]
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(1024,576)
	game = load("res://scenes/Exterior.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	p = game.player
	game.storm._next = 6000.
	var prop := game.printed
	var state := game.case
	check(prop.leaves.size()==4 and prop.places.size()==4,"paper and cards")
	check(prop.thread.get_child_count()==6 and not prop.thread.visible,"no solution on wall")
	check(prop.envelope.visible,"sealed letter")
	check(prop.drawing.mesh!=null and prop.chart.mesh!=null,"map and sketch")
	check(prop.places[0].get_meta("place_card")=="Clara","initial")
	game.hud.overlay.age = 3.2
	game.hud.overlay._shade = 0.
	await _snap("entrada",5)
	await _inspect("trunk",prop.envelope.global_position)
	state.mark("trunk")
	game._refresh()
	check(not prop.envelope.visible,"envelope in notebook")
	await _inspect("book",prop.leaves[0].global_position+Vector3.RIGHT*.1,Vector3(-9.92,.067,79.66))
	state.mark("inside")
	game._inside()
	game.storm.indoor = 1.
	await _inspect("recipe",prop.leaves[2].global_position)
	await _inspect("fridge",prop.drawing.global_position)
	await _inspect("seating",game.targets.seating.global_position)
	var layout := BenchPuzzle.new("seating")
	layout.press(0)
	layout.press(2)
	state.boards.seating = JSON.parse_string(JSON.stringify(layout.snapshot()))
	game._refresh()
	check(prop.places[0].get_meta("place_card")==layout.token(0),"resumed partial table")
	state.mark("seating")
	game._refresh()
	for i in 4:
		check(prop.places[i].get_meta("place_card")==["Helena","Henrique","Clara","Lucas"][i],"place "+str(i))
	await _inspect("map",prop.chart.global_position,Vector3(4.37,1.575,-4.927))
	state.mark("map")
	game._refresh()
	check(prop.thread.visible,"completed thread")
	game.hud.overlay.hide()
	await _snap("fio",2)
	# Leave the room through the same scene change the pause menu uses.
	# The last capture resumes this coroutine from frame_post_draw.
	await process_frame
	if output!="":
		game.hud.open("pause")
		game.hud._selection("quit")
		for frame in 6:
			await process_frame
		check(current_scene is Control and not is_instance_valid(game),"returned from the study")
		if current_scene is Control:
			# Use the normal fade and allow the mixer to retire both Ogg
			# playbacks before SceneTree and AudioServer are torn down.
			await current_scene._choose("quit",0)
	else:
		await game.shutdown()
	print("PRINTED TEST • ",checks," checks • ",bad," failures")
	quit(1 if bad else 0)
