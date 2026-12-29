extends SceneTree
## Optional deterministic rebuild of the original height-mark plate.
## Lines in riscos_no_batente.png end at column 362, seventeen pixels above
## their start. Fold the wood surface along those lines, keeping the lettering.
const FILE := "res://assets/world/meshes/Threshold_124.res"
const DATES := [212.0,381.0,582.0,778.0]
const X := [0.,23.,86.,141.,190.,241.,289.,322.,345.,356.,362.,512.]
const PROFILE := [
	Vector2(-4.1,0),Vector2(-2.9,.00023),Vector2(-.25,-.00179),
	Vector2(.32,-.00191),Vector2(2.85,.00016),Vector2(4.4,0)
]

func rows(column: float) -> Array[Vector3]:
	var points: Array[Vector3] = [Vector3(column,0,0)]
	var reach := minf(1.0,column/362.0)
	for y: float in DATES:
		var line := y - 17.0*reach
		var cut := (1.0-smoothstep(336.,362.,column))*(.91+.09*cos(y+.56*column))
		for v in PROFILE:
			points.append(Vector3(column,line+v.x,v.y*cut))
	points.append(Vector3(column,1024.,0))
	return points

func xyz(v: Vector3) -> Vector3:
	return Vector3(1.6585+.203*v.x/512.,3.319-.808*v.y/1024.,-5.284+v.z)

func triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal := (xyz(c)-xyz(a)).cross(xyz(b)-xyz(a)).normalized()
	for point: Vector3 in [a,b,c]:
		st.set_normal(normal)
		st.set_uv(Vector2(point.x/512.,point.y/1024.))
		var occlusion := 1.0-.21*clampf(-point.z/.00184,0,1)
		st.set_color(Color(occlusion,occlusion,occlusion))
		st.add_vertex(xyz(point))

func _init() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var left := rows(0)
	for x in X.slice(1):
		var right := rows(x)
		for i in left.size()-1:
			triangle(st,left[i],right[i],left[i+1])
			triangle(st,left[i+1],right[i],right[i+1])
		left = right
	st.generate_tangents()
	st.index()
	var result := st.commit()
	result.resource_name = "Lucas and Clara"
	var uid := ResourceLoader.get_resource_uid(FILE)
	var err := ResourceSaver.save(result,FILE,ResourceSaver.FLAG_COMPRESS)
	if err == OK and uid != ResourceUID.INVALID_ID:
		err = ResourceSaver.set_uid(FILE,uid)
	print("Height marks  ",error_string(err),"  depth ",result.get_aabb().size.z," m")
	quit(0 if err==OK else 1)
