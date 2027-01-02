extends SceneTree
## Regression checks for the actual shipped resources. No render device needed.
const BOUNDS := preload("res://scripts/ReflectorBounds.gd")
const SOURCE := "res://assets/act/Landscape/"
const FIXED := ["Architecture","MirrorWall","UpperLanding","WingFoundations","BackStair","LongGallery"]
var failures := 0
var levels := 0
var covers := 0
var pairs := 0
var depth_faces := 0
var terrain_faces := 0
var spans := 0

func check(ok:bool,label:String) -> void:
	if not ok:
		failures += 1
		if failures<12:
			printerr("FAIL ",label)

func _trees() -> void:
	for k in 5:
		var mesh := load(SOURCE+"Canopy%02d.res"%k) as ArrayMesh
		var bark := mesh.surface_get_arrays(0)
		var full:PackedInt32Array = bark[Mesh.ARRAY_INDEX]
		var count:int = bark[Mesh.ARRAY_VERTEX].size()
		var serialised:Array = mesh.get("_surfaces")
		var lods:Array = serialised[0].get("lods",[])
		check(lods.size() in [6,8] and count<65536,"tree has complete LOD stream")
		var previous := full.size()
		var threshold := .0
		for index in range(0,lods.size(),2):
			var bytes:PackedByteArray = lods[index+1]
			var n := bytes.size()>>1
			check(lods[index]>threshold and lods[index]<=.116,"ordered geometric errors")
			check(n<previous and n>540 and n%3==0,"decreasing triangles")
			var ok := true
			for j in n:
				var vertex := bytes.decode_u16(j*2)
				if vertex>=count or (j<540 and vertex!=full[j]):
					ok = false
					break
			check(ok,"indexed branches and unchanged trunk")
			previous = n
			threshold = lods[index]
			levels += 1
		for i in range(1,mesh.get_surface_count()):
			check(serialised[i].get("lods",[]).is_empty(),"all leaves at every distance")
		print("CANOPY ",k," | bark ",full.size()/3," -> ",previous/3)
	var woods := preload("res://scenes/Landscape.tscn").instantiate()
	for node:MultiMeshInstance3D in woods.find_children("*","MultiMeshInstance3D",true,false):
		if not node.multimesh.mesh.resource_path.get_file().begins_with("Canopy"):
			continue
		var t:PackedFloat32Array = node.get("poses")
		for offset in range(0,t.size(),12):
			var y := Vector3(t[offset+1],t[offset+5],t[offset+9])
			check(y.length()<=node.lod_bias+.0001,"scale conservative for largest tree")
	woods.free()

func _terrain() -> void:
	var bank := preload("res://assets/act/Landscape/Trail.res").instantiate()
	var surface := preload("res://assets/act/Landscape/Contour.res").get_faces()
	check(bank.get_child_count()==144,"26 metre terrain patches")
	check(surface.size()==194680*3,"original full collision detail")
	# Grid faces retain winding and exact positions. Look up the triangle
	# by its first vertex and half-cell, independently of tile order.
	var original := {}
	for i in range(0,surface.size(),3):
		var p := surface[i]
		var key := Vector3i(int(p.x),int(p.z),int(surface[i+1].x==p.x))
		original[key] = i
	var shared := {}
	var joined := 0
	var peak := 0.
	var n_empty := 0
	for patch:MeshInstance3D in bank.get_children():
		var data := patch.mesh.surface_get_arrays(0)
		var v:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var ix:PackedInt32Array = data[Mesh.ARRAY_INDEX]
		check(patch.ignore_occlusion_culling and patch.transform==Transform3D.IDENTITY,"edge of horizon")
		check(patch.get_aabb().size.x<=26. and patch.get_aabb().size.z<=26.,"patch bounds")
		for j in v.size():
			var at := v[j]
			if (int(at.x)+156)%26!=0 and (int(at.z)+156)%26!=0:
				continue
			var attr := [data[Mesh.ARRAY_NORMAL][j],data[Mesh.ARRAY_TEX_UV][j],data[Mesh.ARRAY_TEX_UV2][j],
				data[Mesh.ARRAY_COLOR][j],data[Mesh.ARRAY_TANGENT].slice(4*j,4*j+4)]
			if shared.has(at):
				joined += 1
				check(attr==shared[at],"seam position, normals, tangent, colour, UV, UV2")
			else:
				shared[at] = attr
		for i in range(0,ix.size(),3):
			var a := v[ix[i]]
			var b := v[ix[i+1]]
			var key := Vector3i(int(a.x),int(a.z),int(b.x==a.x))
			var n:int = original.get(key,-1)
			if n<0:
				n_empty += 1
			elif surface[n]!=a or surface[n+1]!=b or surface[n+2]!=v[ix[i+2]]:
				peak = maxf(peak,maxf(surface[n].distance_to(a),maxf(surface[n+1].distance_to(b),surface[n+2].distance_to(v[ix[i+2]]))))
			original.erase(key)
			terrain_faces += 1
	# In 4.8 create_trimesh_shape snaps positions to 0.1 mm before welding.
	check(n_empty==0 and peak<.000052,"collision within half a weld step")
	print("TRAIL | seam vertices ",joined," max contact difference ",peak*1000.," mm")
	check(original.is_empty() and terrain_faces==194680 and joined>6700,"complete seamless trail")
	bank.free()
	var rails := preload("res://assets/act/Landscape/000_IronLine.res").instantiate()
	var triangles := 0
	for part:MeshInstance3D in rails.get_children():
		spans += 1
		check(part.layers==9 and part.transform==Transform3D.IDENTITY,"fence transform and layers")
		var box := part.get_aabb()
		check(maxf(box.size.x,box.size.z)<55.,"local fence sector")
		for i in part.mesh.get_surface_count():
			triangles += int(part.mesh.surface_get_array_index_len(i)/3.)
	print("FENCE ",spans," | triangles ",triangles)
	check(spans==51 and triangles==37680,"fence geometry")
	rails.free()

func _faces(mesh:Mesh,seen:Dictionary,incoming:bool) -> void:
	for i in mesh.get_surface_count():
		var mat := mesh.surface_get_material(i)
		var mode := int(BaseMaterial3D.CULL_BACK)
		var effect:Material
		if mat is BaseMaterial3D:
			mode = mat.cull_mode
			if mat.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED or mat.next_pass or mat.grow or mat.proximity_fade_enabled or mat.distance_fade_mode!=BaseMaterial3D.DISTANCE_FADE_DISABLED:
				effect = mat
		elif mat:
			effect = mat
		var data := mesh.surface_get_arrays(i)
		var pos:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var normal:PackedVector3Array = data[Mesh.ARRAY_NORMAL]
		var ix:PackedInt32Array = data[Mesh.ARRAY_INDEX]
		# A group may contain several identical, coplanar triangles.
		# Count occurrences. No comparison of resource IDs across files.
		for j in range(0,ix.size(),3):
			var a := ix[j]
			var b := ix[j+1]
			var c := ix[j+2]
			var key := [pos[a],pos[b],pos[c],mode]
			if effect:
				key.append(effect.get_class())
				key.append([data[Mesh.ARRAY_TEX_UV][a],data[Mesh.ARRAY_TEX_UV][b],data[Mesh.ARRAY_TEX_UV][c]])
			if incoming:
				if not seen.has(key):
					seen[key] = []
				seen[key].append([normal[a],normal[b],normal[c]])
			else:
				if not seen.has(key):
					check(false,"extra caster triangle, winding or material")
					continue
				var normals:Array = seen[key].pop_back()
				check(normal[a].distance_to(normals[0])<.0003 and normal[b].distance_to(normals[1])<.0003 and normal[c].distance_to(normals[2])<.0003,"preserved shadow bias normals")
				if seen[key].is_empty():
					seen.erase(key)
				depth_faces += 1

func _architecture() -> void:
	for key:String in ["Manor","HouseInterior","Roadside"]:
		var layout := (load("res://scenes/"+key+".tscn") as PackedScene).instantiate()
		for cover:OccluderInstance3D in layout.find_children("*","OccluderInstance3D",true,false):
			check(cover.get_parent().name in FIXED and cover.occluder is BoxOccluder3D,"opaque static occluder")
			covers += 1
		for branch:Node3D in layout.find_children("Depth","Node3D",true,false):
			var main := branch.get_parent() as MeshInstance3D
			check(main and main.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no duplicate shadows")
			check(branch.transform==Transform3D.IDENTITY,"follows furniture and slides")
			var seen := {}
			_faces(main.mesh,seen,true)
			for caster:MeshInstance3D in branch.get_children():
				check(caster.layers==main.layers and caster.transform==Transform3D.IDENTITY,"caster transform")
				check(caster.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,"invisible outside shadow pass")
				_faces(caster.mesh,seen,false)
			check(seen.is_empty(),"all triangles cast in "+key+"/"+str(main.get_parent().name))
			pairs += 1
		layout.free()
	check(pairs==86 and covers==122 and depth_faces>10000,"complete depth resources")

func _border() -> void:
	# Camera faces towards -Z. Test both sides, behind the eye and a
	# reflection seen only through a thin sliver at screen right.
	var planes:Array[Plane] = [Plane(Vector3.BACK,-.06),Plane(Vector3.FORWARD,100.)]
	for dir:Vector3 in [Vector3.RIGHT,Vector3.LEFT,Vector3.UP,Vector3.DOWN]:
		planes.append(Plane((dir+Vector3.BACK).normalized(),0.))
	var u := Vector3.RIGHT*2.
	var v := Vector3.UP
	check(BOUNDS.overlaps(planes,Vector3(0.,0.,-5.),u,v),"centre")
	check(BOUNDS.overlaps(planes,Vector3(7.02,0.,-5.),u,v),"small guard band")
	check(BOUNDS.overlaps(planes,Vector3(-6.9,0.,-5.),u,v),"mirror edge")
	check(BOUNDS.overlaps(planes,Vector3(1.,0.,1.),u,Vector3.FORWARD*3.),"straddling the near plane")
	check(BOUNDS.overlaps(planes,Vector3(8.,0.,-5.),u,Vector3.FORWARD*4.),"near corner of water")
	check(not BOUNDS.overlaps(planes,Vector3(7.2,0.,-5.),u,v),"past the right edge")
	check(not BOUNDS.overlaps(planes,Vector3(0.,0.,1.),u,v),"behind")
	check(not BOUNDS.overlaps(planes,Vector3(0.,0.,-102.),u,v),"far plane")

func _init() -> void:
	_border()
	_trees()
	_terrain()
	_architecture()
	print("VISIBILITY TEST | ",pairs," depth groups, ",depth_faces," faces | ",covers," occluders | ",terrain_faces," terrain | ",levels," LODs | ",failures," failures")
	quit(1 if failures else 0)
