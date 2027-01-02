extends "res://tools/SetBuilder.gd"
const STRUCTURAL := preload("res://tools/StructuralBake.gd")
const Plan = preload("res://scripts/SitePlan.gd")
const D := 156
const WIDE := 2*D+1
var heights := PackedFloat32Array()
var paths := PackedFloat32Array()
var flats := []
var storm_noise := FastNoiseLite.new()
var detail := FastNoiseLite.new()
const TRUNK_SIDES := 10
var _forest: Array[ArrayMesh] = []
var _litter: Array[ArrayMesh] = []
var trees := 0
var undergrowth := 0
var _limbs: Array[Array] = []
var _trunk_size := 0

func bake() -> void:
	begin("Landscape")
	storm_noise.seed = 91106
	storm_noise.frequency = .016
	storm_noise.fractal_octaves = 3
	detail.seed = 22
	detail.frequency = .29
	detail.fractal_octaves = 3
	for id in Plan.PLACES:
		var p := Plan.point(id)
		flats.append([Vector2(p.x,p.z),p.y,9. if id in ["school","chapel","shed","generator","station","pier"] else 6.])
	draw_paths()
	terrain()
	trees_and_fern()
	fences()
	print(trees," trees • ",undergrowth," ground covers")
	finish("res://scenes/Landscape.tscn")

func draw_paths() -> void:
	paths.resize(WIDE*WIDE)
	paths.fill(10.0)
	var list := Plan.curves()
	for j in list.size():
		var poly := list[j]
		var weight := .72 if j==0 else (1.09 if j<6 else 1.46)
		for i in poly.size()-1:
			var a := poly[i]
			var b := poly[i+1]
			for z in range(maxi(-D,floori(minf(a.y,b.y))-6),mini(D,ceili(maxf(a.y,b.y))+6)+1):
				for x in range(maxi(-D,floori(minf(a.x,b.x))-6),mini(D,ceili(maxf(a.x,b.x))+6)+1):
					var p := Vector2(x,z)
					var dist := p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
					var idx := (z+D)*WIDE+x+D
					paths[idx] = minf(paths[idx],dist*weight)

func verge(x: float,z: float) -> float:
	return paths[(clampi(roundi(z),-D,D)+D)*WIDE+clampi(roundi(x),-D,D)+D]

func height(p: Vector2) -> float:
	var x := p.x
	var z := p.y
	var ridge := .84 * (1.-smoothstep(5,12,z))
	var base := 2.37*sin(x*.054+z*.023)*sin(z*.047)+storm_noise.get_noise_2dv(p)*3.3
	base += -z*.012+.065*detail.get_noise_2dv(p)
	base *= smoothstep(6.,16.,absf(z-63.))
	if z >= 0:
		base *= smoothstep(9.,22.,absf(x-2.))
	if z > 121 and x > -3 and x < 19:
		base *= smoothstep(9.,14.,absf(x-6.))
	base = lerpf(base,ridge,1.-smoothstep(0.,10.,maxf(absf(x)-16.,maxf(z-41.,-z-19.))))
	for place in flats:
		var dist := p.distance_to(place[0])
		var span: float = place[2]
		if dist < span+9.0 and place[0]!=Vector2.ZERO:
			base = lerpf(place[1],base,smoothstep(span,span+9.,dist))
	if p.distance_to(Vector2(102,42))<6:
		base -= 1.5*(1.-smoothstep(4,6,p.distance_to(Vector2(102,42))))
	base += smoothstep(145.,155.,maxf(absf(x),absf(z)))*5.75
	return base

func terrain() -> void:
	group("Serra",O,0,null,1)
	var mesh := ArrayMesh.new()
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var ground_map := Image.create(WIDE,WIDE,false,Image.FORMAT_RF)
	var uvs := PackedVector2Array()
	var uv2s := PackedVector2Array()
	var indices := PackedInt32Array()
	var norm := PackedVector3Array()
	var tan := PackedFloat32Array()
	for z in range(-D,D+1):
		for x in range(-D,D+1):
			var p := Vector2(x,z)
			var h := height(p)
			heights.append(h)
			ground_map.set_pixel(x+D,z+D,Color(h,0.,0.))
			var edge := verge(x,z)
			var r := .86+detail.get_noise_2dv(p)*.23
			colors.append(Color(r,r*.97,r*.9))
			uvs.append(p*.31)
			uv2s.append(Vector2(minf(5.,edge),0.))
			points.append(Vector3(x,h,z))
			if x < D and z < D and (Vector2(x+.5,z+.5)-Plan.WELL).length()>.98:
				var j := (z+D)*WIDE+x+D
				indices.append_array(PackedInt32Array([j,j+1,j+WIDE,j+1,j+WIDE+1,j+WIDE]))
	for i in points.size():
		var x := i%WIDE
		var a := points[i+int(x<WIDE-1)]-points[i-int(x>0)]
		var b := points[mini(i+WIDE,points.size()-1) if i+WIDE<points.size() else i]-points[i-WIDE if i>=WIDE else i]
		var normal := b.cross(a).normalized()
		var tangent := a.normalized()
		norm.append(normal)
		tan.append_array(PackedFloat32Array([tangent.x,tangent.y,tangent.z,-1.]))
	save_res(ImageTexture.create_from_image(ground_map),"Heights")
	var attrs := []
	attrs.resize(Mesh.ARRAY_MAX)
	attrs[Mesh.ARRAY_VERTEX] = points
	attrs[Mesh.ARRAY_NORMAL] = norm
	attrs[Mesh.ARRAY_TANGENT] = tan
	attrs[Mesh.ARRAY_COLOR] = colors
	attrs[Mesh.ARRAY_TEX_UV] = uvs
	attrs[Mesh.ARRAY_TEX_UV2] = uv2s
	attrs[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,attrs)
	mesh.surface_set_material(0,mats[43])
	var tiles := STRUCTURAL.tiles(attrs,mats[43],WIDE)
	save_res(tiles,"Trail")
	add(tiles.instantiate())
	var collision := mesh.create_trimesh_shape()
	save_res(collision,"Contour")
	var body := StaticBody3D.new()
	add(body)
	var shape := CollisionShape3D.new()
	shape.shape = collision
	add(shape,body)
	push(Plan.point("well"))
	for i in 24:
		var u := R*cos(i*TAU/24)+F*sin(i*TAU/24)
		var v := R*cos((i+1)*TAU/24)+F*sin((i+1)*TAU/24)
		quad(40,u*.84,v*.84,v*1.57-U*.01,u*1.57-U*.01)
	pop()
	# Keep the world-space masonry out of the reusable local tree geometry.
	var apron := MeshInstance3D.new()
	apron.name = "WellApron"
	apron.mesh = mesh_from_batches()
	save_res(apron.mesh,"WellApron")
	add(apron)
	for side in [-1,1]:
		solid(R*150*side+U*2,Vector3(.9,20,302))
		solid(F*150*side+U*2,Vector3(302,20,.9))
	mist("LowMistSouth",Vector3(-33,.4,106),Vector3(136,4.3,58),.064)
	mist("LowMistEast",Vector3(93,.5,4),Vector3(48,4.4,46),.051)
	mist("LowMistWest",Vector3(-85,-1,-20),Vector3(69,4.6,74),.067)
	mist("WellMist",Vector3(-22,.7,43),Vector3(14,2.1,18),.089)
	mist("NorthMist",Vector3(31,2.5,-120),Vector3(108,7.8,47),.057)

# The path is a triangle grid. Interpolate exactly the same diagonal as Trail,
# including the steep ground near the reservoir and the map boundary.
func surface(p: Vector2) -> float:
	var x := clampi(floori(p.x),-D,D-1)
	var z := clampi(floori(p.y),-D,D-1)
	var i := (z+D)*WIDE+x+D
	var dx := clampf(p.x-x,0.,1.)
	var dz := clampf(p.y-z,0.,1.)
	if dx+dz<=1.:
		return heights[i]*(1.-dx-dz)+heights[i+1]*dx+heights[i+WIDE]*dz
	return heights[i+WIDE+1]*(dx+dz-1.)+heights[i+1]*(1.-dz)+heights[i+WIDE]*(1.-dx)

func terrain_normal(p: Vector2) -> Vector3:
	var dx := surface(p+Vector2(.38,0))-surface(p-Vector2(.38,0))
	var dz := surface(p+Vector2(0,.38))-surface(p-Vector2(0,.38))
	return Vector3(-dx,.76,-dz).normalized()

# Each section shares the preceding ring, so twists in the trunk cannot split
# open on the side facing away from the player. Only leaves use a cutout.
func trunk(path: PackedVector3Array, radii: PackedFloat32Array, tone: Color) -> void:
	const SIDES := TRUNK_SIDES
	var bark := _surface(11)
	var rings: Array[PackedVector3Array] = []
	var normals: Array[PackedVector3Array] = []
	for j in path.size():
		var ring_points := PackedVector3Array()
		var ring_normals := PackedVector3Array()
		var tangent := (path[mini(j+1,path.size()-1)]-path[maxi(0,j-1)]).normalized()
		for k in SIDES:
			var angle := k*TAU/SIDES
			var v := R.rotated(U,angle)
			var pleat := 1.+sin(angle*4.+j*.22)*(.13 if j<3 else .05)
			ring_points.append(path[j]+v*radii[j]*pleat)
			ring_normals.append((v-tangent*v.dot(tangent)).normalized())
		rings.append(ring_points)
		normals.append(ring_normals)
	for j in path.size()-1:
		for k in SIDES:
			for corner in [0,2,1,0,3,2]:
				var side := k+int(corner==1 or corner==2)
				var idx := j+int(corner>=2)
				_point(bark,rings[idx][side%SIDES],normals[idx][side%SIDES],
					Vector2(float(side)*.161,-path[idx].y*.82),tone)

# The bottom-centre stem of each leaf card overlaps the terminal twig.
# The opaque tip runs into its crown, so mipmaps cannot sever the branch.
func spray(a: Vector3, end: Vector3, width: float, leaf: int, tint: Color) -> void:
	var stem := end-a
	var up := stem.normalized()
	var across := up.cross(F if absf(up.z)<.83 else R).normalized()
	var y := stem*1.68
	var x := across.rotated(up,rand(-1.47,1.47))*width
	var root_point := a-stem*.067
	face(leaf,root_point+y*.5,x,y,tint,0.)
	if leaf==35:
		face(leaf,root_point+y*.472,x.rotated(up,1.47)*.88,y*.944,tint.darkened(.075),0.)

func tree_model(seed_id: int) -> ArrayMesh:
	assert(batches.is_empty())
	_limbs.clear()
	var radius: float = RADII[seed_id]
	var tall: float = [10.74,12.6,10.1,14.16,11.78][seed_id]
	var drift := R.rotated(U,rand(0.,TAU))*rand(.49,1.04)
	var colour: Color = [Color("d2c7b7"),W,Color("cdc8bc"),Color("e1d9ce"),Color("dad4cb")][seed_id]
	var leaves: Color = [W,Color("dcd4b1"),Color("c2cebb"),Color("e7dcc8"),Color("cfb17f")][seed_id]
	var path := PackedVector3Array([-U*.63,O,U*.61,U*1.8])
	var radii := PackedFloat32Array([radius*1.44,radius*1.29,radius,radius*.923])
	for j in 6:
		var f := (j+1.)/6.
		var swing := Vector3(rand(-.23,.23),0.,rand(-.23,.23))
		path.append(U*lerpf(1.8,tall,f)+drift*f+swing)
		radii.append(radius*lerpf(.93,.066,pow(f,1.55)))
	trunk(path,radii,colour)
	_trunk_size = (path.size()-1)*TRUNK_SIDES*6
	# Buttresses merge into the flared base and disappear below the soil.
	for j in 6:
		var v := R.rotated(U,j*TAU/6.+rand(-.14,.14))
		var elbow := v*radius*1.41+U*.088
		tube(11,v*radius*.39+U*rand(.54,.91),elbow,radius*.53,radius*.31,colour,6,false)
		tube(11,elbow-v*.098,elbow+v*radius*1.17-U*.66,radius*.34,.027,colour,5,false)
	var phase := rand(0.,TAU)
	for j in 12:
		# A spiral of primary limbs, each fork rooted on its parent.
		var section := 3+(j>>1)
		var at := path[section].lerp(path[section+1],(.59 if j%2==0 else .79))
		var out := R.rotated(U,phase+j*2.4+rand(-.26,.28))
		var thickness := maxf(.046,radii[section]*.49)
		var reach := rand(1.62,2.49)*lerpf(1.08,.52,float(j)/11.)
		var b := at+out*reach*.67+U*rand(.37,1.12)
		var c := b+out.rotated(U,rand(-.53,.51))*reach*.67+U*rand(.46,1.49)
		var tip := c+out.rotated(U,rand(-.65,.65))*rand(.37,1.08)+U*rand(.75,1.52)
		var fork := b.lerp(c,.18)
		var split := fork+out.rotated(U,rand(.66,1.33)*(1. if j%2 else -1.))*rand(.78,1.57)+U*rand(.97,1.89)
		tube(11,at,b+(b-at).normalized()*.047,thickness,thickness*.66,colour,6,false)
		tube(11,b-(b-at).normalized()*.046,c+(c-b).normalized()*.033,thickness*.68,.043,colour,5,false)
		tube(11,c-(c-b).normalized()*.044,tip,.046,.009,colour,4,true)
		tube(11,fork,split,.047,.008,colour,4,true)
		if seed_id!=0 and (j>1 or seed_id==2):
			spray(c,tip,rand(2.12,3.5),35,leaves)
			spray(fork.lerp(split,.23),split,rand(1.53,2.38),34 if seed_id%2 else 35,leaves)
		else:
			var node := c.lerp(tip,.48)
			tube(11,node,node+out.rotated(U,1.13)*.89+U*.47,.029,.006,colour,4,false)
			node = fork.lerp(split,.56)
			tube(11,node,node+out*.51+U*.55,.026,.005,colour,4,false)
	var mesh := graded_canopy()
	save_res(mesh,"Canopy%02d"%seed_id)
	return mesh

func low_model(seed_id: int) -> ArrayMesh:
	if seed_id==3:
		# One partially buried stone per instance avoids airborne pebbles on banks.
		orb(62,-U*.086,Vector3(.358,.258,.31),Color("c0bfb7"),7,4)
		orb(62,Vector3(-.174,-.076,.172),Vector3(.212,.156,.183),Color("aab1a4"),6,4)
	else:
		for i in 4:
			var size := rand(.56,1.02) if seed_id!=1 else rand(.83,1.48)
			var v := R.rotated(U,i*.78+rand(-.32,.32))*size
			var up := Vector3(rand(-.106,.106),size*rand(.73,1.04),rand(-.098,.098))
			face(30+seed_id,up*.5-U*.118+v*.065,v,up,Color("d9cfb6"),0)
	var mesh := mesh_from_batches()
	save_res(mesh,"Bush%02d"%seed_id)
	return mesh

func instanced(mesh: ArrayMesh, transforms: Array, far: float, shade: bool) -> void:
	if transforms.is_empty():
		return
	var bank := MultiMesh.new()
	bank.transform_format = MultiMesh.TRANSFORM_3D
	bank.mesh = mesh
	bank.instance_count = transforms.size()
	var data := PackedFloat32Array()
	for tr: Transform3D in transforms:
		var b := tr.basis
		var p := tr.origin
		data.append_array(PackedFloat32Array([b.x.x,b.y.x,b.z.x,p.x,b.x.y,b.y.y,b.z.y,p.y,b.x.z,b.y.z,b.z.z,p.z]))
	var batch := MultiMeshInstance3D.new()
	batch.set_script(preload("res://scripts/ForestBatch.gd"))
	batch.set("poses",data)
	batch.name = "Trees" if shade else "Bracken"
	if shade:
		# Forward+ uses the batch transform for LOD. Include the tallest
		# member so even the largest tree retains fine branches up close.
		for tr:Transform3D in transforms:
			batch.lod_bias = maxf(batch.lod_bias,tr.basis.y.length())
	batch.multimesh = bank
	batch.visibility_range_end = far
	batch.visibility_range_end_margin = 7.
	batch.layers = 9 if shade else 1
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shade else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add(batch)

func clear_area(p: Vector2, large: bool) -> bool:
	if absf(p.x)<(17. if large else 7.9) and p.y > -20. and p.y < (40. if large else 6.):
		return true
	if absf(p.y-63)<1.15:
		return true
	if p.distance_to(Geometry2D.get_closest_point_to_segment(p,Plan.WELL,Vector2(3.8,.7)))<3.0:
		return true
	for place in flats:
		if p.distance_to(place[0]) < place[2]*(.92 if large else .52):
			return true
	return false

# Before the original tree meshes were revised, this was the PCG state at
# the start of the parcel survey. Keep existing footpaths and old saves valid.
const SURVEY_STATE := -5774487092880230400
const LANE := [
	# x, z, species, size, yaw. Leave the bedroom to well sightline open.
	[-10.4,11.26,1,1.24,2.7],[3.07,11.59,0,1.17,.46],
	[-9.21,2.50,3,1.35,4.6],[8.94,3.2,4,1.21,4.2],
	[-13.63,23.9,0,1.37,.38],[-7.96,32.8,1,1.29,-.72],
	[1.4,36.6,3,1.19,1.17],[-14.,9.,2,.86,-1.5],
	[6.8,9.71,1,.91,.62],[-9.25,29.6,4,.86,4.35],
	[1.46,21.,0,1.28,2.87],[-8.5,38.4,3,1.27,4.72],
	[1.6,30.8,1,1.25,1.76],[13.9,12.7,2,1.19,4.32],
	[15.11,4.6,1,1.31,3.5],[-15.,1.68,0,1.21,.12],
	[9.62,24.09,1,1.11,3.33],[8.05,16.86,3,1.26,-2.4],
	[3.99,17.36,4,.92,3.7],[6.76,21.2,2,.84,2.17],
	[10.08,34.5,1,.98,.34],[-15.11,14.68,1,1.02,2.46],
	[3.87,38.1,4,.87,-.4],[7.35,26.77,0,1.08,3.78],
	[-14.83,-5.39,1,1.05,2.87],[5.18,25.88,2,1.07,5.87],
	[8.59,36.78,3,.82,4.1],[-13.08,17.93,3,1.12,1.06]
]
const RADII := [.31,.438,.356,.47,.28]
var planted := {}
var hand_placed := 0

func plant(species: Array, id: int, site: Vector2, size: float, yaw: float) -> bool:
	var key := Vector2i((site/3.).floor())
	for dx in range(-1,2):
		for dz in range(-1,2):
			for near: Vector2 in planted.get(key+Vector2i(dx,dz),[]):
				if site.distance_squared_to(near)<4.:
					return false
	var p := Vector3(site.x,surface(site),site.y)
	var diameter: float = RADII[id]*2.*size*.89
	species[id].append(Transform3D(Basis(U,yaw).scaled(Vector3.ONE*size),p))
	solid(p+U*1.36,Vector3(diameter,4.9,diameter))
	if key not in planted:
		planted[key] = []
	planted[key].append(site)
	trees += 1
	return true

func groundcover(herb: Array, site: Vector2, kind: int, size: float, yaw: float) -> void:
	var normal := terrain_normal(site)
	if normal.y<.81:
		return
	var fold := storm_noise.get_noise_2d(site.x*3.7,site.y*3.7)
	# Low ferns near paths, reeds in hollows, clustered stones on exposed slopes.
	if kind==3 and fold<.28:
		kind = 2
	if kind==1 and fold>-.07:
		kind = 0
	var verge_factor := smoothstep(2.3,5.1,verge(site.x,site.y))
	size *= (.54+verge_factor*.43)*clampf(1.02+fold*.62,.67,1.31)
	if kind==3:
		size *= .83
	var orient := Basis(Quaternion(U,normal))*Basis(U,yaw)
	var p := Vector3(site.x,surface(site)-.044*size,site.y)
	herb[kind].append(Transform3D(orient.scaled(Vector3.ONE*size),p))
	undergrowth += 1

func trees_and_fern() -> void:
	for i in RADII.size():
		_forest.append(tree_model(i))
	for i in 4:
		_litter.append(low_model(i))
	group("Avenue")
	var avenue := [[],[],[],[],[]]
	for entry in LANE:
		if plant(avenue,entry[2],Vector2(entry[0],entry[1]),entry[3],entry[4]):
			hand_placed += 1
	for i in avenue.size():
		instanced(_forest[i],avenue[i],105.,true)
	rng.state = SURVEY_STATE
	for z in range(-155,155,31):
		for x in range(-155,155,31):
			group("Grove_%s_%s"%[x,z])
			var species := [[],[],[],[],[]]
			var herb := [[],[],[],[]]
			for i in 7:
				for j in 7:
					var site := Vector2(x+rand(.33,4.08)+i*4.42,z+rand(.33,4.08)+j*4.42)
					if (rng.randf()<.32 and maxf(absf(site.x),absf(site.y))<145.) or verge(site.x,site.y)<3.61 or clear_area(site,true):
						continue
					var size := rand(.57,1.53)
					var yaw := rand(0.,TAU)
					var id := rng.randi_range(0,4)
					if terrain_normal(site).y<.86 or (site.y>50. and absf(site.x-10.3)<1.47):
						continue
					if site.y>121. and site.y<129. and site.x>-5. and site.x<17.:
						continue
					plant(species,id,site,size,yaw)
			for i in 334:
				var site := Vector2(x+rand(0.,31.),z+rand(0.,31.))
				if verge(site.x,site.y)<2.48 or clear_area(site,false):
					continue
				var size := rand(.48,1.52)
				var id := rng.randi_range(0,3)
				var yaw := rand(0.,TAU)
				groundcover(herb,site,id,size,yaw)
			for i in species.size():
				instanced(_forest[i],species[i],95.,true)
			for i in herb.size():
				instanced(_litter[i],herb[i],45.,false)
	root.set_meta("trees",trees)
	root.set_meta("avenue",hand_placed)
	root.set_meta("understory",undergrowth)

# A single mesh around the entire estate has a 314 metre bounding box.
# Even a small desk lamp used to draw the perimeter into its shadow map.
# Split at existing posts only. The static bodies stay in the same group.
func fence_span(collection:Node3D) -> void:
	if batches.is_empty():
		return
	var part := MeshInstance3D.new()
	part.name = "Rails"
	part.mesh = mesh_from_batches()
	part.layers = 9
	collection.add_child(part,true)
	part.owner = collection

func fences() -> void:
	group("IronLine")
	var banks := Node3D.new()
	banks.name = "Rails"
	for s: float in [-1.,1.]:
		var start := -2.184+2.355*s
		var last := Vector3(start,0,63)
		block(13,last+U*1.07,Vector3(.55,2.18,.55))
		box(62,last+U*2.21,Vector3(.64,.16,.64))
		for j in 60:
			if j in [10,28,46]:
				fence_span(banks)
			var p := Vector3(start+(j+1)*2.58*s,0,63+rand(-.169,.169))
			var v := Vector2(p.x,p.z)
			p.y = surface(v)
			box(28,p+U*.82,Vector3(.112,2.21,.112))
			if j<10:
				for h: float in [.24,1.13,1.39]:
					beam(18,last+U*h,p+U*h,.057,.047)
				for k in 12:
					var q := last.lerp(p,(k+.5)/12.)
					var top := q+U*rand(1.42,1.59)
					beam(17,q+U*.067,top,.039,.038)
					tube(28,top,top+U*.13,.062,.003,W,4)
			else:
				for h: float in [.14,.55,.92,1.23,1.55]:
					var a := last+U*h
					var b := p+U*h
					var offset := (a+b)*.5-U*rand(.035,.19)
					beam(17,a,offset,.012,.02)
					beam(17,offset,b,.012,.02)
			last = p
		solid(Vector3(start+s*75,1.23,63),Vector3(150,4.4,.29))
		fence_span(banks)
		for edge in 2:
			var prev := O
			for j in 101:
				if j%17==0:
					fence_span(banks)
				var p := Vector3(-150.+j*3.,0.,s*150.) if edge==0 else Vector3(s*150.,0.,-150.+j*3.)
				p.y = surface(Vector2(p.x,p.z))
				if edge==0 or (j!=0 and j!=100):
					box(2,p+U*.83,Vector3(.19,2.59,.19))
				if j>0:
					for h: float in [.52,1.5]:
						beam(1,prev+U*h,p+U*h,.19,.125)
				prev = p
		# Flush the last perimeter segment before crossing to the other side.
		fence_span(banks)
	for side in [1.,-1.]:
		for j in 10:
			fence_span(banks)
			var start := Vector3(side*(18.+j%3*20.),0.,44.-j*17.)
			var slope := rand(-.7,.7)
			var last := O
			for i in 7:
				var p := start+R.rotated(U,slope)*i*2.71
				if verge(p.x,p.z)<3.9 or clear_area(Vector2(p.x,p.z),false):
					last = O
					continue
				p.y = surface(Vector2(p.x,p.z))
				if last!=O and rng.randf()>.22:
					for h: float in [.42,1.04]:
						beam(2,last+U*h,p+U*(h if rng.randf()>.22 else .07),.124,.047)
				beam(1,p-U*.21,p+U*1.32+R*rand(-.057,.057),.14,.119)
				last = p
	fence_span(banks)
	var packed := PackedScene.new()
	var result := packed.pack(banks)
	assert(result==OK)
	print("Fence spans ",banks.get_child_count())
	banks.free()
	save_res(packed,"000_IronLine")
	add(packed.instantiate())

# Record topology while modelling. The trunk, branch endpoints, leaf cards
# and opaque wood all remain present at every step. Each screen threshold
# is a bound on the displacement of the discarded ring vertex, in metres.
func tube(k:int,a:Vector3,b:Vector3,r:float,r2:=-1.0,col:=W,sides:=10,caps:=true) -> void:
	if k==11:
		_limbs.append([sides,caps,maxf(r,r2)])
	super.tube(k,a,b,r,r2,col,sides,caps)

func branch_indices(source:PackedInt32Array,limit:float) -> PackedInt32Array:
	var start := _trunk_size
	var out := source.slice(0,start)
	for row:Array in _limbs:
		var n:int = row[0]
		var closed:bool = row[1]
		var radius:float = row[2]
		var stride := 12 if closed else 6
		var reduce := radius*(1.-cos(TAU/n))<=limit
		var bottom := PackedInt32Array()
		var top := PackedInt32Array()
		var j := 0
		while j<n:
			# Never skip two adjacent corners. Keep the UV seam at zero.
			var span := 2 if reduce and j%2==0 and j<2*(n-3) else 1
			var a := start+stride*j
			var b := a+stride*(span-1)
			out.append_array(PackedInt32Array([source[b],source[a+1],source[a+2],
				source[b+3],source[b+4],source[a+5]]))
			if closed:
				bottom.append(source[a+8])
				top.append(source[a+10])
			j += span
		# A convex end cap needs only n-2 triangles. Its outer rim,
		# winding, normals and UVs still match the corresponding tube.
		for i in range(1,bottom.size()-1):
			out.append_array(PackedInt32Array([bottom[0],bottom[i+1],bottom[i],
				top[0],top[i],top[i+1]]))
		start += stride*n
	assert(start==source.size(),"Unrecorded bark triangle")
	return out

func graded_canopy() -> ArrayMesh:
	var bark:SurfaceTool = batches[11]
	batches.erase(11)
	bark.index()
	bark.generate_tangents()
	var data := bark.commit_to_arrays()
	var whole:PackedInt32Array = data[Mesh.ARRAY_INDEX]
	var levels := {}
	var last := whole.size()
	for error:float in [.016,.049,.079,.115]:
		var reduced := branch_indices(whole,error)
		if reduced.size()<last:
			levels[error] = reduced
			last = reduced.size()
	var canopy := ArrayMesh.new()
	canopy.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data,[],levels)
	canopy.surface_set_material(0,mats[11])
	canopy.surface_set_name(0,"Surface_11")
	for k in batches:
		var leaves:SurfaceTool = batches[k]
		leaves.index()
		leaves.generate_tangents()
		leaves.commit(canopy)
		canopy.surface_set_name(canopy.get_surface_count()-1,"Surface_%02d"%k)
	batches.clear()
	return canopy
