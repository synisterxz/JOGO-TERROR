extends SceneTree
## Export the survey, floor plan and a letter for printing or reading outside
## the game. The same drawing code is used at 3x. No marker or clue route.
const MAG := 3

class Sheet extends PocketAtlas:
	func prepare(inside:bool) -> void:
		_state = ActState.new()
		_state.mark("gate")
		_from_map = inside
		step = 0
		show_trail = false
		_goal = ""
		show()
		queue_redraw()

	func _draw() -> void:
		if _state==null:
			return
		var page := Rect2(Vector2.ZERO,AREA.size)
		R.paper(self,page,Color("f4e6c4"),0,true)
		_grid()
		if _from_map:
			_indoor.draw(self,project(Vector2.ZERO),distance_scale(),"")
		else:
			_earth()
		_rose()
		R.corners(self,page.grow(-8.),Color("6b5535"),28.)
		draw_rect(page.grow(-6.),Color("6b5535"),false,1.45,true)

class Stationery extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(0.,0.,1061.,634.),Color("f8f5eb"))
		draw_set_transform(-EvidencePage.NORMAL.position+Vector2(30.,48.))
		EvidencePage.draw(self,"helena",true,false,false)

func _init() -> void:
	call_deferred("_publish")

func _publish() -> void:
	var args := OS.get_cmdline_user_args()
	if DisplayServer.get_name()=="headless" or args.is_empty():
		printerr("Use a rendering device and pass a writable folder after --")
		quit(2)
		return
	var folder := args[0].simplify_path()
	var status := DirAccess.make_dir_recursive_absolute(folder)
	if status!=OK:
		printerr(error_string(status))
		quit(2)
		return
	GameOptions.values.pt = not "--english" in args
	var view := SubViewport.new()
	view.disable_3d = true
	view.size = Vector2i(PocketAtlas.AREA.size)*MAG
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_2d = Viewport.MSAA_4X
	root.add_child(view)
	var map := Sheet.new()
	view.add_child(map)
	map.scale = Vector2.ONE*MAG
	map.prepare(false)
	for key in ["sitio","terreo","helena"]:
		if key=="terreo":
			map.prepare(true)
		elif key=="helena":
			map.hide()
			view.size = Vector2i(1061,634)*MAG
			var letter := Stationery.new()
			view.add_child(letter)
			letter.scale = Vector2.ONE*MAG
		for i in 3:
			await RenderingServer.frame_post_draw
		var image := view.get_texture().get_image()
		var path := folder.path_join(key+".jpg")
		status = image.save_jpg(path,.956)
		print("SHEET ",key," ",image.get_size()," • ",error_string(status))
		if status!=OK:
			quit(1)
			return
	view.queue_free()
	await process_frame
	quit(0)
