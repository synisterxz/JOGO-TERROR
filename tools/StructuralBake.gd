extends RefCounted
## Offline geometry preparation. No per-object visibility loop on the CPU.
## Use blocks with a guaranteed solid, opaque interior only. No bounds
## inferred from colliders or from the outer silhouettes of a room.
const STRUCTURE := ["Architecture","MirrorWall","UpperLanding","WingFoundations","BackStair","LongGallery"]

static func occluder(target:Node3D,root:Node3D,location:Transform3D,dims:Vector3) -> void:
	if target.name not in STRUCTURE or dims[dims.min_axis_index()]<.105:
		return
	var area := dims.x*dims.y*dims.z/dims[dims.min_axis_index()]
	if area<1.25:
		return
	var inside := BoxOccluder3D.new()
	inside.size = dims-Vector3.ONE*.034
	var cover := OccluderInstance3D.new()
	cover.name = "Opaque"
	cover.occluder = inside
	cover.transform = location
	target.add_child(cover,true)
	cover.owner = root

## Keep the measured heights and every vertex attribute, even at a sector
## boundary. Share neither mutable arrays nor a rounded local coordinate.
## Each source grid triangle belongs to exactly one tile. The well cutout
## uses the original index stream. Collision still uses the unsplit mesh.
static func tiles(raw:Array,terrain_material:Material,side:int,step:=26) -> PackedScene:
	var group := Node3D.new()
	group.name = "Road"
	var faces:PackedInt32Array = raw[Mesh.ARRAY_INDEX]
	var buckets := {}
	for i in range(0,faces.size(),3):
		var lo := mini(faces[i],mini(faces[i+1],faces[i+2]))
		# The second triangle starts one column to the right of its cell.
		var left := mini(faces[i]%side,mini(faces[i+1]%side,faces[i+2]%side))
		@warning_ignore("integer_division")
		var cell := Vector2i(left/step,(lo/side)/step)
		if not buckets.has(cell):
			buckets[cell] = PackedInt32Array()
		buckets[cell].append(faces[i])
		buckets[cell].append(faces[i+1])
		buckets[cell].append(faces[i+2])
	var issued := 0
	for sector:Vector2i in buckets:
		var points := PackedVector3Array()
		var normals := PackedVector3Array()
		var colors := PackedColorArray()
		var uv := PackedVector2Array()
		var uv2 := PackedVector2Array()
		var frames := PackedFloat32Array()
		var indices := PackedInt32Array()
		var remap := {}
		for src:int in buckets[sector]:
			if not remap.has(src):
				remap[src] = points.size()
				points.append(raw[Mesh.ARRAY_VERTEX][src])
				normals.append(raw[Mesh.ARRAY_NORMAL][src])
				uv.append(raw[Mesh.ARRAY_TEX_UV][src])
				uv2.append(raw[Mesh.ARRAY_TEX_UV2][src])
				colors.append(raw[Mesh.ARRAY_COLOR][src])
				for n in 4:
					frames.append(raw[Mesh.ARRAY_TANGENT][4*src+n])
			indices.append(remap[src])
		issued += indices.size()
		var data := []
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX] = points
		data[Mesh.ARRAY_NORMAL] = normals
		data[Mesh.ARRAY_TANGENT] = frames
		data[Mesh.ARRAY_COLOR] = colors
		data[Mesh.ARRAY_TEX_UV] = uv
		data[Mesh.ARRAY_TEX_UV2] = uv2
		data[Mesh.ARRAY_INDEX] = indices
		var slab := ArrayMesh.new()
		slab.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		slab.surface_set_material(0,terrain_material)
		var patch := MeshInstance3D.new()
		patch.name = "Grid_%02d_%02d"%[sector.x,sector.y]
		patch.layers = 1
		patch.mesh = slab
		# A far corner can exceed the camera's radial depth while remaining
		# inside its projection at the screen edge. Cull terrain against the
		# actual frustum, never the low-resolution house depth buffer.
		patch.ignore_occlusion_culling = true
		group.add_child(patch)
		patch.owner = group
	assert(issued==faces.size())
	var result := PackedScene.new()
	var status := result.pack(group)
	assert(status==OK)
	print("Tiles ",group.get_child_count()," / ",issued/3," terrain triangles")
	group.free()
	return result

# The main meshes are grouped by PBR material. For the shadow map only the
# vertex position, normal bias and face culling matter on plain opaque wood,
# metal and plaster. Reuse every triangle. A candle in a corner shouldn't
# submit the entire upper floor. Separate the long structures into regions.
# Fabrics, cutouts, glass and animated shaders keep their complete surfaces.
static func depth_parts(source:ArrayMesh) -> PackedScene:
	var groups := {}
	var special := ArrayMesh.new()
	var count := 0
	var span := source.get_aabb().size
	var wide := maxf(span.x,span.z)>7.2
	for i in source.get_surface_count():
		var mat := source.surface_get_material(i)
		var data := source.surface_get_arrays(i)
		if (not mat is BaseMaterial3D or mat.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED
				or mat.next_pass!=null or mat.grow or mat.proximity_fade_enabled
				or mat.distance_fade_mode!=BaseMaterial3D.DISTANCE_FADE_DISABLED):
			special.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
			special.surface_set_material(special.get_surface_count()-1,mat)
			continue
		count += 1
		var vertices:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var normals:PackedVector3Array = data[Mesh.ARRAY_NORMAL]
		var indices:PackedInt32Array = data[Mesh.ARRAY_INDEX]
		var mode:int = mat.cull_mode
		var remap := {}
		for j in range(0,indices.size(),3):
			var cell := Vector2i.ZERO
			if wide:
				var center := (vertices[indices[j]]+vertices[indices[j+1]]+vertices[indices[j+2]])/3.
				cell = Vector2i(floori(center.x/5.6+.5),floori(center.z/5.6))
			var key := Vector3i(cell.x,mode,cell.y)
			if not groups.has(key):
				groups[key] = [PackedVector3Array(),PackedVector3Array(),PackedInt32Array()]
			if not remap.has(key):
				remap[key] = {}
			var local:Dictionary = remap[key]
			var dst:Array = groups[key]
			for u in 3:
				var idx := indices[j+u]
				if not local.has(idx):
					local[idx] = dst[0].size()
					dst[0].append(vertices[idx])
					dst[1].append(normals[idx])
				dst[2].append(local[idx])
	if count<3 or (not wide and count-groups.size()<2):
		return null
	var group := Node3D.new()
	group.name = "Depth"
	for key:Vector3i in groups:
		var part:Array = groups[key]
		var buffer := []
		buffer.resize(Mesh.ARRAY_MAX)
		buffer[Mesh.ARRAY_VERTEX] = part[0]
		buffer[Mesh.ARRAY_NORMAL] = part[1]
		buffer[Mesh.ARRAY_INDEX] = part[2]
		var depth := ArrayMesh.new()
		depth.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,buffer)
		if key.y!=BaseMaterial3D.CULL_BACK:
			var mode := StandardMaterial3D.new()
			mode.cull_mode = key.y
			depth.surface_set_material(0,mode)
		_shadow(group,depth)
	if special.get_surface_count():
		_shadow(group,special)
	var pack := PackedScene.new()
	var status := pack.pack(group)
	assert(status==OK)
	group.free()
	return pack

static func _shadow(group:Node3D,data:ArrayMesh) -> void:
	var dst := MeshInstance3D.new()
	dst.name = "Caster"
	dst.mesh = data
	dst.layers = 9
	dst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	dst.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	group.add_child(dst,true)
	dst.owner = group
