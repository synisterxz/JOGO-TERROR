extends RefCounted
## Deterministic modelling tools for the offline scene baker. A metre is one unit.
## Model space is right-handed. Local front of a cabinet, book or dial is +Z.
const U := Vector3.UP
const R := Vector3.RIGHT
const F := Vector3.BACK
const O := Vector3.ZERO
const W := Color.WHITE
const T := PI * .5
const INK := Color("282222")
const GOLD := Color("eaca85")
const GREEN := Color("456153")
const CREAM := Color("e3d3a9")
const MAROON := Color("822f28")
const IRON := Color("4e4940")
const DARK := Color("494038")
const WOOD := Color("805138")
const FONT := preload("res://assets/fonts/manrope.woff2")
const SERIF := preload("res://assets/fonts/cormorantgaramond.woff2")
const DISPLAY := preload("res://assets/fonts/cinzel.woff2")
const DIRECTORY := "res://assets/act/"
const SURFACES := "res://assets/world/surfaces/"
var root: Node3D
var stage: Node3D
var frame := Transform3D()
var mats := {}
var batches := {}
var rng := RandomNumberGenerator.new()
var _mesh_id := 0
var _stack := []
var _body: StaticBody3D
var _tag := ""
var _mask := 9
var _count := 0

func begin(title: String) -> void:
	root = Node3D.new()
	root.name = title
	stage = root
	rng.seed = 14112006
	_tag = title
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIRECTORY+title))
	for file in DirAccess.get_files_at(SURFACES):
		if file.ends_with(".tres"):
			mats[file.left(2).to_int()] = load(SURFACES+file)
	# Legacy slot 26 is the cutout used by the old spider webs. Preserve
	# that specific material at 72. Ropes, upholstery and books need cloth
	# with uninterrupted coverage even when the camera is far away.
	mats[72] = mats[26]
	var canvas: ORMMaterial3D = mats[37].duplicate()
	canvas.albedo_color = Color("d8caba")
	canvas.cull_mode = BaseMaterial3D.CULL_DISABLED
	canvas.resource_name = "Canvas"
	mats[26] = canvas
	for record in [
		[60,8,.53,.31],[61,17,.91,.13],[62,12,.83,.2],[63,0,.66,.26],
		[64,6,.46,.39],[65,13,.9,.19],[66,4,.88,.26],[67,1,.34,.3]
	]:
		var finish: ORMMaterial3D = mats[record[1]].duplicate()
		finish.clearcoat_enabled = true
		finish.clearcoat = record[2]
		finish.clearcoat_roughness = record[3]
		finish.resource_name = "Wet_%02d"%record[0]
		mats[record[0]] = finish
	for i in [68,69,70,71]:
		var light := StandardMaterial3D.new()
		light.vertex_color_use_as_albedo = true
		light.emission_enabled = true
		light.emission = [Color("ffd195"),Color("dc5324"),Color("abe3d0"),Color("c2d7ef")][i-68]
		light.emission_energy_multiplier = [5.,2.1,1.85,.19][i-68]
		mats[i] = light

func add(node: Node, to: Node = null) -> void:
	if to == null:
		to = stage
	to.add_child(node,true)
	node.owner = root

func group(title: String, p := O, yaw := 0.0, parent: Node3D = null, mask := 9) -> Node3D:
	flush()
	assert(_stack.is_empty(), "Unpaired frames entering "+title)
	stage = Node3D.new()
	stage.name = title
	add(stage,parent if parent else root)
	stage.position = p
	stage.rotation.y = yaw
	_mask = mask
	frame = Transform3D()
	_body = null
	return stage

func rand(lo: float, hi: float) -> float:
	return rng.randf_range(lo,hi)

func push(p: Vector3, yaw := 0.0, pitch := 0.0, roll := 0.0) -> void:
	_stack.append(frame)
	frame = frame*Transform3D(Basis.from_euler(Vector3(pitch,yaw,roll)),p)

func pop() -> void:
	frame = _stack.pop_back()

func _surface(key: int) -> SurfaceTool:
	if not batches.has(key):
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		s.set_material(mats[key])
		batches[key] = s
	return batches[key]

func _point(s: SurfaceTool, p: Vector3, normal: Vector3, tex: Vector2, tint: Color) -> void:
	s.set_color(tint)
	s.set_normal(frame.basis*normal)
	s.set_uv(tex)
	s.add_vertex(frame*p)

func quad(k: int, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col := W,
		uv := Vector2.ONE, start := Vector2.ZERO, n := O) -> void:
	var s := _surface(k)
	if n == O:
		n = (b-a).cross(d-a).normalized()
	_point(s,a,n,start+Vector2(0,uv.y),col)
	_point(s,c,n,start+Vector2(uv.x,0),col)
	_point(s,b,n,start+uv,col)
	_point(s,a,n,start+Vector2(0,uv.y),col)
	_point(s,d,n,start,col)
	_point(s,c,n,start+Vector2(uv.x,0),col)

func face(k: int, p: Vector3, x: Vector3, y: Vector3, col := W, scale := 1.0) -> void:
	var a := p-(x+y)*.5
	var uv := Vector2(x.length(),y.length())/scale if scale > 0 else Vector2.ONE
	quad(k,a,a+x,a+x+y,a+y,col,uv)

func box(k: int, p: Vector3, d: Vector3, col := W, scale := 1.35) -> void:
	var x := R*d.x
	var y := U*d.y
	var z := F*d.z
	face(k,p+z*.5,x,y,col,scale)
	face(k,p-z*.5,-x,y,col,scale)
	face(k,p+x*.5,-z,y,col,scale)
	face(k,p-x*.5,z,y,col,scale)
	face(k,p+y*.5,x,-z,col,scale)
	face(k,p-y*.5,x,z,col,scale)

func block(k: int, p: Vector3, d: Vector3, col := W, scale := 1.35) -> void:
	box(k,p,d,col,scale)
	solid(p,d)

func solid(p: Vector3, d: Vector3) -> CollisionShape3D:
	if not is_instance_valid(_body):
		_body = StaticBody3D.new()
		_body.name = "Solids"
		add(_body)
	var shape := BoxShape3D.new()
	shape.size = d
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.transform = frame*Transform3D(Basis.IDENTITY,p)
	add(collision,_body)
	return collision

func hit(id: String, p: Vector3, d: Vector3, reach := 2.42) -> Area3D:
	var area := Area3D.new()
	area.name = id
	area.collision_layer = 4
	area.collision_mask = 0
	area.monitoring = false
	area.monitorable = false
	area.set_meta("reach",reach)
	area.set_meta("action",id)
	area.transform = frame*Transform3D(Basis.IDENTITY,p)
	add(area)
	var shape := BoxShape3D.new()
	shape.size = d
	var c := CollisionShape3D.new()
	c.name = "Reach"
	c.shape = shape
	add(c,area)
	return area

func beam(k: int, a: Vector3, b: Vector3, width: float, depth: float, col := W) -> void:
	var axis := (b-a).normalized()
	var ortho := axis.cross(F if absf(axis.z)<.92 else R).normalized()
	var old := frame
	frame *= Transform3D(Basis(ortho,axis,ortho.cross(axis)),(a+b)*.5)
	box(k,O,Vector3(width,a.distance_to(b),depth),col)
	frame = old

func tube(k: int, a: Vector3, b: Vector3, r: float, r2 := -1.0,
		col := W, sides := 10, caps := true) -> void:
	var axis := (b-a).normalized()
	if r2 < 0:
		r2 = r
	var x := axis.cross(F if absf(axis.z)<.92 else R).normalized()
	var z := x.cross(axis)
	var h := b.distance_to(a)
	var s := _surface(k)
	for i in sides:
		var t := TAU*i/sides
		var tn := TAU*(i+1)/sides
		var u := x*cos(t)+z*sin(t)
		var v := x*cos(tn)+z*sin(tn)
		var normal := ((v+u).normalized()+axis*((r-r2)/maxf(.001,h))).normalized()
		quad(k,a+v*r,a+u*r,b+u*r2,b+v*r2,col,Vector2(TAU*r/sides,h)*.83,Vector2(-TAU*r*(i+1)*.83/sides,0),normal)
		if caps:
			var u0 := Vector2(cos(t),sin(t))*.5+Vector2.ONE*.5
			var u1 := Vector2(cos(tn),sin(tn))*.5+Vector2.ONE*.5
			_point(s,a,-axis,Vector2.ONE*.5,col)
			_point(s,a+v*r,-axis,u1,col)
			_point(s,a+u*r,-axis,u0,col)
			_point(s,b,axis,Vector2.ONE*.5,col)
			_point(s,b+u*r2,axis,u0,col)
			_point(s,b+v*r2,axis,u1,col)

func drum(k: int,p: Vector3,r: float,h: float,col := W,sides := 16,r2 := -1.0) -> void:
	tube(k,p-U*h*.5,p+U*h*.5,r,r2,col,sides)

func orb(k: int, p: Vector3, radii: Vector3, col := W, n := 10, rings := 6) -> void:
	var s := _surface(k)
	for j in rings:
		for i in n:
			for m in [0,2,1,0,3,2]:
				var u := float(i+int(m==1 or m==2))/n
				var v := float(j+int(m>=2))/rings
				var y := (v-.5)*PI
				var dir := Vector3(cos(u*TAU)*cos(y),sin(y),-sin(u*TAU)*cos(y))
				_point(s,p+dir*radii,(dir/radii).normalized(),Vector2(u,1.-v),col)

func ring(k: int,p: Vector3,r: float,thick: float,col := W,n := 16,vertical := false) -> void:
	for i in n:
		var axis := U if vertical else F
		var a := p+(R*cos(TAU*i/n)+axis*sin(TAU*i/n))*r
		var b := p+(R*cos(TAU*(i+1)/n)+axis*sin(TAU*(i+1)/n))*r
		tube(k,a,b,thick,-1,col,6,false)

func text(words: String,p: Vector3, height: float, col := INK, yaw := 0.0,
		pitch := 0.0, font: Font = FONT) -> Label3D:
	var label := Label3D.new()
	label.font = font
	label.font_size = 48
	label.pixel_size = height/48.
	label.text = words
	label.modulate = col
	label.outline_size = 0
	label.shaded = true
	label.double_sided = false
	label.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	label.transform = frame*Transform3D(Basis.from_euler(Vector3(pitch,yaw,0)),p)
	label.visibility_range_end = 26
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add(label)
	return label

func bulb(title: String, p: Vector3, color: Color, energy: float, reach: float, shadows := false) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.name = title
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.light_volumetric_fog_energy = 1.05
	lamp.shadow_enabled = shadows
	lamp.shadow_bias = .043
	lamp.shadow_normal_bias = 1.36
	lamp.shadow_blur = 1.3
	lamp.omni_range = reach
	lamp.position = frame*p
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = maxf(reach,38.0)
	lamp.distance_fade_shadow = 18.
	lamp.distance_fade_length = 10.
	add(lamp)
	return lamp

func spot(title: String, p: Vector3, target: Vector3, color: Color, energy: float,
		reach: float, angle: float, shadows := false) -> SpotLight3D:
	var lamp := SpotLight3D.new()
	lamp.name = title
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.shadow_enabled = shadows
	lamp.shadow_bias = .027
	lamp.shadow_normal_bias = 1.31
	lamp.shadow_blur = 1.22
	lamp.spot_range = reach
	lamp.spot_angle = angle
	lamp.spot_angle_attenuation = 1.7
	lamp.light_volumetric_fog_energy = 2.5
	lamp.transform = frame*Transform3D(Basis.looking_at(target-p,U if absf((target-p).normalized().y)<.997 else R),p)
	add(lamp)
	return lamp

func mist(title: String,p: Vector3,d: Vector3,density: float) -> void:
	var fog := FogVolume.new()
	fog.name = title
	var material := FogMaterial.new()
	material.density = density
	material.albedo = Color("a5becd")
	material.edge_fade = .58
	material.height_falloff = .24
	fog.material = material
	fog.size = d
	fog.position = frame*p
	add(fog)

func save_res(resource: Resource, suffix: String) -> void:
	var path := DIRECTORY+_tag+"/"+suffix+".res"
	resource.take_over_path(path)
	var result := ResourceSaver.save(resource,path,ResourceSaver.FLAG_COMPRESS|ResourceSaver.FLAG_CHANGE_PATH)
	assert(result==OK,"Could not bake "+path)

func mesh_from_batches() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for k in batches:
		var s: SurfaceTool = batches[k]
		s.index()
		s.generate_tangents()
		s.commit(mesh)
		mesh.surface_set_name(mesh.get_surface_count()-1, "Surface_%02d"%k)
	batches.clear()
	return mesh

func flush() -> void:
	if batches.is_empty():
		return
	var mesh := mesh_from_batches()
	var title := "%03d_%s"%[_mesh_id,stage.name]
	save_res(mesh,title)
	_mesh_id += 1
	var visible := MeshInstance3D.new()
	visible.name = "Mesh"
	visible.mesh = mesh
	visible.layers = _mask
	add(visible)
	if _tag in ["HouseInterior","Manor","Roadside"] and _mask==9:
		var depth := preload("res://tools/StructuralBake.gd").depth_parts(mesh)
		if depth:
			save_res(depth,title+"_depth")
			visible.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add(depth.instantiate(),visible)

func finish(path: String) -> void:
	flush()
	assert(_stack.is_empty())
	var pack := PackedScene.new()
	var result := pack.pack(root)
	assert(result==OK)
	result = ResourceSaver.save(pack,path)
	assert(result==OK)
	print("Baked ",path,"  •  ",root.find_children("*","MeshInstance3D",true,false).size()," assemblies  •  ",root.find_children("*","Area3D",true,false).size()," interactions")
	root.free()
