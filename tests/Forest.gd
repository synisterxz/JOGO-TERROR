extends SceneTree
## Validate the actual baked resources used in the Windows build.
var ground := preload("res://assets/act/Landscape/Heights.res").get_image()
var roots := {}
var failures := 0
var trees := 0
var avenue := 0
var low := 0
var leaves := 0
var height_error := 0.
var gap := 0.

func check(ok:bool,label:String) -> void:
	if not ok:
		failures += 1
		if failures<16:
			printerr("FAIL ",label)

func _height(p: Vector3) -> float:
	var at := Vector2(p.x,p.z)+Vector2(156.,156.)
	var cell := Vector2i(at.floor())
	var q := at-Vector2(cell)
	var right := ground.get_pixelv(cell+Vector2i.RIGHT).r
	var down := ground.get_pixelv(cell+Vector2i.DOWN).r
	if q.x+q.y<=1.:
		return ground.get_pixelv(cell).r*(1.-q.x-q.y)+right*q.x+down*q.y
	return ground.get_pixelv(cell+Vector2i.ONE).r*(q.x+q.y-1.)+right*(1.-q.y)+down*(1.-q.x)

func _specimen(mesh: ArrayMesh) -> void:
	var bounds := mesh.get_aabb()
	var label := mesh.resource_path.get_file()
	check(bounds.position.y<-.1 and bounds.end.y>9.,"trunk height "+label)
	check(bounds.position.x> -6. and bounds.end.x<6. and bounds.position.z> -6. and bounds.end.z<6.,"offsite faces "+label)
	check(mesh.surface_get_name(0)=="Surface_11","opaque trunk "+label)
	var wood := mesh.surface_get_material(0) as BaseMaterial3D
	check(wood.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED,"bark transparency "+label)
	var bark: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for surface in range(1,mesh.get_surface_count()):
		check(mesh.surface_get_name(surface) in ["Surface_34","Surface_35"],"only leaves "+label)
		var data := mesh.surface_get_arrays(surface)
		var pts:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var triangles:PackedInt32Array = data[Mesh.ARRAY_INDEX]
		check(triangles.size()%6==0,"whole leaves "+label)
		# Twig crosses the centre line of its leaf card. Every branch tip
		# must be within its own card, not floating beneath a canopy.
		for i in range(0,triangles.size(),6):
			var bottom := (pts[triangles[i]]+pts[triangles[i+2]])*.5
			var top := (pts[triangles[i+1]]+pts[triangles[i+4]])*.5
			var closest := INF
			for v in bark:
				var d := v.distance_to(Geometry3D.get_closest_point_to_segment(v,bottom.lerp(top,.27),bottom.lerp(top,.77)))
				closest = minf(closest,d)
			gap = maxf(gap,closest)
			check(closest<.05,"disconnected leaf card "+label+" "+str(closest))
			leaves += 1

func _inspect(grove: Node) -> void:
	var colliders := {}
	for body: CollisionShape3D in grove.find_children("*","CollisionShape3D",true,false):
		var key := Vector2i((Vector2(body.position.x,body.position.z)*100.).round())
		colliders[key] = body
	for node: MultiMeshInstance3D in grove.find_children("*","MultiMeshInstance3D",true,false):
		var poses: PackedFloat32Array = node.get("poses")
		var tree := node.multimesh.mesh.resource_path.get_file().begins_with("Canopy")
		check(poses.size()==node.multimesh.instance_count*12,"GPU buffer")
		for j in range(0,poses.size(),12):
			var p := Vector3(poses[j+3],poses[j+7],poses[j+11])
			var vertical := Vector3(poses[j+1],poses[j+5],poses[j+9])
			var size := vertical.length()
			var offset := p.y-_height(p)
			var err := absf(offset if tree else offset+.044*size)
			height_error = maxf(err,height_error)
			if err>.001 or size<=.01 or not p.is_finite():
				check(false,"grounding "+str(p))
			if not tree:
				low += 1
				if vertical.y/size<.809:
					check(false,"slope "+str(p))
				continue
			trees += 1
			if grove.name=="Avenue":
				avenue += 1
			var key := Vector2i((Vector2(p.x,p.z)*100.).round())
			roots[key] = p
			if key in colliders:
				var body: CollisionShape3D = colliders[key]
				check(body.position.distance_to(p+Vector3.UP*1.36)<.001 and body.shape.size.y>4.,"collision alignment")
				colliders.erase(key)
			else:
				check(false,"missing trunk collider "+str(p))
	check(colliders.is_empty(),"orphan tree collider")

func _perches() -> void:
	var birds := preload("res://scenes/Perches.tscn").instantiate()
	var limb := birds.get_node("Limb") as MeshInstance3D
	var twig := birds.get_node("Twig") as MeshInstance3D
	var start := limb.transform*(Vector3.DOWN*1.27)
	var end := limb.transform*(Vector3.UP*1.27)
	var socket := twig.transform*(Vector3.DOWN*1.27)
	var base:Vector3 = roots.get(Vector2i(-1363,2390),Vector3.INF)
	check(base.is_finite() and Vector2(start.x,start.z).distance_to(Vector2(base.x,base.z))<.24,"perch to trunk")
	check(socket.distance_to(Geometry3D.get_closest_point_to_segment(socket,start,end))<.09,"twig seated")
	var feet:Vector3 = birds.get_node("Branch").position
	check(feet.distance_to(Geometry3D.get_closest_point_to_segment(feet,start,end))<.11,"raven perched")
	birds.free()

func _init() -> void:
	if ground.is_compressed():
		ground.decompress()
	var terrain := preload("res://scenes/Landscape.tscn").instantiate()
	check(terrain.has_node("Serra/WellApron"),"well paving is a single mesh")
	var apron := terrain.get_node("Serra/WellApron") as MeshInstance3D
	check(apron.get_aabb().get_center().distance_to(SitePlan.point("well"))<.35,"paving at the well")
	for i in 5:
		_specimen(load("res://assets/act/Landscape/Canopy%02d.res"%i))
	for group in terrain.get_children():
		if group.name=="Avenue" or str(group.name).begins_with("Grove_"):
			_inspect(group)
	check(trees>2000 and trees==terrain.get_meta("trees") and roots.size()==trees,"tree count")
	check(low>25000 and low==terrain.get_meta("understory"),"brush count")
	check(avenue==28 and avenue==terrain.get_meta("avenue"),"avenue planting")
	check(leaves>90,"leaf geometry")
	_perches()
	terrain.free()
	print("FOREST TEST • ",trees," trees • ",avenue," avenue • ",low," ground covers • ",leaves," crown cards • max ground error ",height_error," m • max leaf gap ",gap," m • ",failures," failures")
	quit(1 if failures else 0)
