extends "res://tools/SetBuilder.gd"
const Plan = preload("res://scripts/SitePlan.gd")
const D := 156
const WIDE := 2*D+1
var paths := PackedFloat32Array()
var flats := []
var storm_noise := FastNoiseLite.new()
var detail := FastNoiseLite.new()
var _forest: Array[ArrayMesh] = []
var _litter: Array[ArrayMesh] = []
var trees := 0
var undergrowth := 0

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
	save_res(mesh,"Trail")
	var terrain_node := MeshInstance3D.new()
	terrain_node.mesh = mesh
	terrain_node.name = "Road"
	terrain_node.layers = 1
	add(terrain_node)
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
	for side in [-1,1]:
		solid(R*150*side+U*2,Vector3(.9,20,302))
		solid(F*150*side+U*2,Vector3(302,20,.9))
	mist("LowMistSouth",Vector3(-33,.4,106),Vector3(136,4.3,58),.064)
	mist("LowMistEast",Vector3(93,.5,4),Vector3(48,4.4,46),.051)
	mist("LowMistWest",Vector3(-85,-1,-20),Vector3(69,4.6,74),.067)
	mist("WellMist",Vector3(-22,.7,43),Vector3(14,2.1,18),.089)
	mist("NorthMist",Vector3(31,2.5,-120),Vector3(108,7.8,47),.057)

func tree_model(seed_id: int) -> ArrayMesh:
	var fork := O
	var bark := 11 if seed_id%2 else 33
	var radius := rand(.25,.47)
	var tall := rand(8.,14.)
	var drift := rand(-.19,.19)
	var spine := -U*.45
	for i in 6:
		var q := spine+Vector3(drift+rand(-.24,.24),tall/6,rand(-.24,.24))
		tube(bark,spine,q,radius*(1.05-i*.15),radius*(.9-i*.15),W,8,false)
		if i>0:
			for j in (3 if i>2 else 2):
				var angle := (j+i*.477)*2.4
				var vec := Vector3(cos(angle),rand(.21,1.15),sin(angle))
				var a := spine.lerp(q,rand(.04,.95))
				var b := a+vec*rand(1.,2.6)
				var c := b+vec.rotated(U,rand(-.71,.62))*rand(.76,1.72)+U*.85
				tube(bark,a,b,.139-.014*i,.066,W,5,false)
				tube(bark,b,c,.067,.009,W,4,false)
				var tip := b+(c-b).rotated(U,1.56)*.86
				tube(bark,b,tip,.052,.012,W,4,false)
				if seed_id!=0 and i>1:
					var swatch := (R*cos(angle)+F*sin(angle))*rand(2.3,4.5)
					face(34 if seed_id%2 else 35,c,swatch,U*rand(2.75,4.6),W,0.)
					face(35,tip,swatch.rotated(U,1.5),U*2.9,W,0.)
		spine = q
	for i in 6:
		var u := R.rotated(U,i*1.047)
		tube(bark,U*.75,u*rand(.76,1.36)-U*.165,radius*.61,.036,W,5,false)
	var mesh := mesh_from_batches()
	save_res(mesh,"Canopy%02d"%seed_id)
	return mesh

func low_model(seed_id: int) -> ArrayMesh:
	if seed_id==3:
		for i in 4:
			orb(62,Vector3(rand(-.7,.7),-.028,rand(-.7,.7)),Vector3(rand(.1,.55),rand(.11,.37),.32),W,6,4)
	else:
		for i in 5:
			var size := rand(.28,1.25)
			var v := R.rotated(U,rand(-PI,PI))*size
			var up := Vector3(rand(-.15,.15),size*rand(.59,1.04),.06)
			face(30+seed_id,Vector3(rand(-.5,.5),-.075,rand(-.5,.5))+up*.5,v,up,W,0)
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

func trees_and_fern() -> void:
	for i in 5:
		_forest.append(tree_model(i))
	for i in 4:
		_litter.append(low_model(i))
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
					var scale := rand(.57,1.53)
					var p := Vector3(site.x,height(site)-.08,site.y)
					var transform := Transform3D(Basis(U,rand(0.,TAU)).scaled(Vector3.ONE*scale),p)
					species[rng.randi_range(0,4)].append(transform)
					solid(p+U*1.36,Vector3(.54*scale,4.9,.54*scale))
					trees += 1
			for i in 334:
				var site := Vector2(x+rand(0.,31.),z+rand(0.,31.))
				if verge(site.x,site.y)<2.48 or clear_area(site,false):
					continue
				var size := rand(.48,1.52)
				var p := Vector3(site.x,height(site)-.025,site.y)
				herb[rng.randi_range(0,3)].append(Transform3D(Basis(U,rand(0.,TAU)).scaled(Vector3.ONE*size),p))
				undergrowth += 1
			for i in 5:
				instanced(_forest[i],species[i],92.,true)
			for i in 4:
				instanced(_litter[i],herb[i],39.,false)

func fences() -> void:
	group("IronLine")
	for s: float in [-1.,1.]:
		var start := -2.184+2.355*s
		var last := Vector3(start,0,63)
		block(13,last+U*1.07,Vector3(.55,2.18,.55))
		box(62,last+U*2.21,Vector3(.64,.16,.64))
		for j in 60:
			var p := Vector3(start+(j+1)*2.58*s,0,63+rand(-.169,.169))
			box(28,p+U*.88,Vector3(.112,2.02,.112))
			var v := Vector2(p.x,p.z)
			var tip := height(v)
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
					var b := p+U*(h+tip)
					var offset := (a+b)*.5-U*rand(.035,.19)
					beam(17,a,offset,.012,.02)
					beam(17,offset,b,.012,.02)
			last = p
		solid(Vector3(start+s*75,1.23,63),Vector3(150,4.4,.29))
		for i in 4:
			push(Vector3(150*s,0,0) if i<2 else Vector3(0,0,150*s),0.0 if i>=2 else T)
			for j in 50:
				var p := Vector3(-150+(j+i%2*50)*3.,0,0)
				var v := frame*p
				p.y = height(Vector2(v.x,v.z))
				box(2,p+U,Vector3(.19,2.55,.19))
				for h: float in [.52,1.5]:
					box(1,p+R*1.5+U*h,Vector3(3.2,.2,.12))
			pop()
	for side in [1.,-1.]:
		for j in 10:
			var start := Vector3(side*(18.+j%3*20.),0.,44.-j*17.)
			var slope := rand(-.7,.7)
			var last := O
			for i in 7:
				var p := start+R.rotated(U,slope)*i*2.71
				if verge(p.x,p.z)<3.9:
					last = O
					continue
				p.y = height(Vector2(p.x,p.z))
				if last!=O and rng.randf()>.22:
					for h: float in [.42,1.04]:
						beam(2,last+U*h,p+U*(h if rng.randf()>.22 else .07),.124,.047)
				beam(1,p-U*.21,p+U*1.32+R*rand(-.19,.19),.14,.119)
				last = p
