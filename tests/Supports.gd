extends SceneTree
## Measure visible contacts on triangles, including sloped roofs and the
## dead branch. Physics hulls deliberately omit some of these thin parts.
var cache := {}
var failures := 0
var feet_tested := 0
var max_gap := 0.
var surfaces := {"Surface_26":0,"Surface_75":0,"Surface_72":0}

func check(ok:bool,what:String) -> void:
	if not ok:
		failures += 1
		if failures<16:
			printerr("FAIL ",what)

func _pose(node:Node3D) -> Transform3D:
	var result := node.transform
	var parent := node.get_parent() as Node3D
	while parent:
		result = parent.transform*result
		parent = parent.get_parent() as Node3D
	return result

func _support(p:Vector3,part:MeshInstance3D) -> float:
	var transform := _pose(part)
	var bounds := transform*part.get_aabb()
	if p.x<bounds.position.x or p.x>bounds.end.x or p.z<bounds.position.z or p.z>bounds.end.z:
		return -INF
	if p.y+.22<bounds.position.y or p.y-.22>bounds.end.y:
		return -INF
	if not part in cache:
		cache[part] = transform*part.mesh.get_faces()
	var triangles:PackedVector3Array = cache[part]
	var peak := -INF
	for j in range(0,triangles.size(),3):
		var a := triangles[j]
		var b := triangles[j+1]
		var c := triangles[j+2]
		if p.x<minf(a.x,minf(b.x,c.x)) or p.x>maxf(a.x,maxf(b.x,c.x)):
			continue
		if p.z<minf(a.z,minf(b.z,c.z)) or p.z>maxf(a.z,maxf(b.z,c.z)):
			continue
		var v:Variant = Geometry3D.segment_intersects_triangle(p+Vector3.UP*.22,p+Vector3.DOWN*.22,a,b,c)
		if v is Vector3:
			peak = maxf(peak,v.y)
	return peak

func _contact(crow:StormCrow,meshes:Array) -> void:
	for key in ["ClawL","ClawR"]:
		var claw := crow.get_node(key) as MeshInstance3D
		var foot: Vector3 = _pose(claw)*(Vector3.DOWN*claw.mesh.height*.5)
		var peak := -INF
		for part:MeshInstance3D in meshes:
			peak = maxf(peak,_support(foot,part))
		feet_tested += 1
		var gap := absf(foot.y-peak)
		max_gap = maxf(max_gap,gap)
		check(gap<.02,str(crow.name," ",key," support ",peak," toe ",foot.y))

func _materials(scene:Node) -> void:
	for part:MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		var mesh := part.mesh as ArrayMesh
		if not mesh:
			continue
		for index in mesh.get_surface_count():
			var key := mesh.surface_get_name(index)
			if key not in surfaces:
				continue
			surfaces[key] += 1
			var mat := part.get_active_material(index) as BaseMaterial3D
			var web := key=="Surface_72"
			var mode := BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR if web else BaseMaterial3D.TRANSPARENCY_DISABLED
			check(mat!=null and mat.transparency==mode,str(mesh.resource_path," ",key))

func _powerline(house:Node) -> void:
	var lines := house.get_node("TimberPosts/TimberPosts_006") as MeshInstance3D
	var mast := house.get_node("ServiceMast/Mesh") as MeshInstance3D
	for part:MeshInstance3D in [lines,mast]:
		var cable := _pose(part)*part.mesh.get_faces()
		for z:float in [-.72,-1.28]:
			var socket := Vector3(-11.7,6.5,z)
			var gap := INF
			for vertex in cable:
				gap = minf(gap,vertex.distance_to(socket))
			check(gap<.04,str(part.name," line to socket ",z," gap ",gap))

func _init() -> void:
	var meshes := []
	var loaded := []
	for title in ["Homestead","Roadside","HouseInterior","Landscape","Perches"]:
		var scene:Node = load("res://scenes/"+title+".tscn").instantiate()
		loaded.append(scene)
		if title=="Homestead":
			_powerline(scene)
		if title in ["Homestead","Roadside","HouseInterior"]:
			_materials(scene)
		if title!="HouseInterior":
			for part in scene.find_children("*","MeshInstance3D",true,false):
				if title!="Perches" or part.get_parent()==scene:
					meshes.append(part)
	for bird in loaded[-1].get_children():
		if bird is StormCrow:
			_contact(bird,meshes)
	for key in surfaces:
		check(surfaces[key]>0,"Missing material "+key)
	check(feet_tested==40,"crow count")
	print("SUPPORTS | feet=",feet_tested," max_gap_mm=",snappedf(max_gap*1000.,.01)," materials=",surfaces," failures=",failures)
	cache.clear()
	for scene in loaded:
		scene.free()
	quit(1 if failures else 0)
