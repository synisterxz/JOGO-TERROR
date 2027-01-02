extends "res://tests/Line.gd"
## In a Vulkan run pass an output directory after "--". Each pose reports
## base-pass and shadow work separately, never a guessed framerate.
const TAKES := {
	"road":[Vector3(-3.99,.037,36.472),Vector3(.0,2.95,0.)],
	"back":[Vector3(-3.99,.037,36.472),Vector3(1.,2.95,114.)],
	"woods":[Vector3(0.,.023,68.61),Vector3(-54.,3.14,93.68)],
	"porch":[Vector3(0.,1.579,1.89),Vector3(0.,3.1,-5.)],
	"hall":[Vector3(-.147,1.585,-1.493),Vector3(.1,3.475,-7.973)],
	"study":[Vector3(4.316,1.576,-2.116),Vector3(-1.31,3.09,-4.391)],
	"kitchen":[Vector3(-5.341,1.579,-12.623),Vector3(-11.48,2.834,-14.348)],
	"mirror":[Vector3(4.501,1.572,-8.117),Vector3(6.53,3.29,-8.14)],
	"landing":[Vector3(0.,4.961,-8.717),Vector3(0.,6.496,-13.671)],
	"balcony":[Vector3(-1.788,4.937,-8.225),Vector3(-1.193,6.422,-1.123)],
	"piano":[Vector3(-8.031,4.933,-11.31),Vector3(-11.61,6.11,-8.516)]
}
var args := OS.get_cmdline_user_args()

# Build a reference from this exact version, in memory only. The comparison
# holds the doors, props, lights, actors and gameplay geometry constant.
# Join the triangles of the terrain and fence by material, restore normal
# shadow submission and disable structural occlusion and index LOD.
func _merge(path:String) -> void:
	var sectors := game.get_node(path) as Node3D
	var groups := {}
	var original := 0
	for slab:MeshInstance3D in sectors.get_children():
		for i in slab.mesh.get_surface_count():
			var material := slab.mesh.surface_get_material(i)
			# Baked material subresources can be local to a mesh. Fence
			# parts retain the surface names from the material catalogue.
			var name:String = (slab.mesh as ArrayMesh).surface_get_name(i)
			if not groups.has(name):
				var tool := SurfaceTool.new()
				tool.begin(Mesh.PRIMITIVE_TRIANGLES)
				tool.set_material(material)
				groups[name] = tool
			groups[name].append_from(slab.mesh,i,slab.transform)
			original += slab.mesh.surface_get_array_index_len(i)
		slab.hide()
	var total := 0
	var whole := ArrayMesh.new()
	for key:String in groups:
		var tool:SurfaceTool = groups[key]
		tool.commit(whole)
		var i := whole.get_surface_count()-1
		whole.surface_set_name(i,key)
		total += whole.surface_get_array_index_len(i)
	check(total==original and total>0,"reference indices "+path)
	var part := MeshInstance3D.new()
	part.layers = (sectors.get_child(0) as MeshInstance3D).layers
	part.mesh = whole
	sectors.add_child(part)
	print("REFERENCE ",path," | surfaces ",whole.get_surface_count()," | triangles ",total/3)

func _reference() -> void:
	for branch:Node3D in game.find_children("Depth","Node3D",true,false):
		var main := branch.get_parent() as MeshInstance3D
		if main and main.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			branch.hide()
			main.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_merge("Landscape/Serra/Road")
	_merge("Landscape/IronLine/Rails")

# In 4.8 Forward+ the primitive counter on the LOD path can omit
# MultiMesh.instance_count. Compare calls on the shipping settings.
# Compare primitives only between two runs with no_lod on both sides.
func _draw_count(mode:int) -> Array:
	var kind := Viewport.RENDER_INFO_TYPE_VISIBLE if mode==0 else Viewport.RENDER_INFO_TYPE_SHADOW
	return [root.get_render_info(kind,Viewport.RENDER_INFO_OBJECTS_IN_FRAME),
		root.get_render_info(kind,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME),
		root.get_render_info(kind,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)]

func _start() -> void:
	if DisplayServer.get_name()=="headless":
		quit()
		return
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.pt = true
	GameOptions.values.motion = false
	GameOptions.values.flashes = false
	GameOptions.values.lod = "no_lod" not in args and "reference" not in args
	seed(123008)
	game = load("res://scenes/Exterior.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	p = game.player
	h = game.hunt
	c = game.case
	cast = h.token
	h.normal_spawns = false
	game.storm._next = 9999.
	game.storm._seeds.seed = 98
	game._intro = true
	p.rig.motion_scale = 0.
	p.lamp.reduced_flashes = true
	# Use a fixed rain simulation seed and the same number of simulation
	# steps on both builds. No menu, photo mode or resource substitutions.
	for emitter:GPUParticles3D in game.find_children("*","GPUParticles3D",true,false):
		emitter.use_fixed_seed = true
		emitter.seed = 63
		emitter.restart(true)
	for lead in ["book","gate","stair_echo","case_seen","upstairs","archive","emulsion","cases_exit","service_gate","red_exit"]:
		c.mark(lead)
	game.manor.restore()
	if "reference" in args:
		_reference()
	if "no_occlusion" in args or "reference" in args:
		root.use_occlusion_culling = false
	print("DEVICE ",RenderingServer.get_video_adapter_name()," / ",root.size," lod ",root.mesh_lod_threshold," cull ",root.use_occlusion_culling)
	var i := 0
	var report := {}
	for label:String in TAKES:
		if args.size()>1 and label not in args and "all" not in args:
			continue
		if label not in ["road","back","woods","porch"] and not game.locked:
			c.mark("front")
			game._inside()
			game.storm.indoor = 1.
			h.transition(true)
		var v:Array = TAKES[label]
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(1920,1080) if "hd" in args else Vector2i(1152,648)
		await game._test_pose(v[0],v[1],true)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if args.size()>0:
			check(image.save_png(args[0]+"/"+label+".png")==OK,"picture "+label)
		var base := _draw_count(0)
		var shade := _draw_count(1)
		print("CENSUS ",label," ",base," ",shade," ",p.position," ",image.get_size())
		report[label] = {"view":base,"shadow":shade}
		check(base[1]>200,"3D pixels rendered")
		i += 1
	if args.size()>0:
		var stream := FileAccess.open(args[0]+"/work.json",FileAccess.WRITE)
		stream.store_string(JSON.stringify(report,"\t"))
		stream.close()
	check(i>0,"at least one pose")
	print("RENDER TEST | ",i," takes | ",bad," failures")
	# Do not exit in the middle of the post-draw notification.
	await process_frame
	await game.shutdown()
	quit(1 if bad else 0)
