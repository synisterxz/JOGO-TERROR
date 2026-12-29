extends "res://tools/SetBuilder.gd"
const Plan = preload("res://scripts/SitePlan.gd")

func bake() -> void:
	begin("Homestead")
	root.free()
	root = load("res://scenes/Estate.tscn").instantiate()
	stage = root
	var gate_delta := F*51
	var well_delta := Plan.point("well")-Vector3(-7.45,.731,6.46)
	var shed_delta := Plan.point("shed")-Vector3(11.28,.84,1.8)
	for item in ["Road","Fence","Threshold","TreeLine","Forest","Solids/West","Solids/East","Solids/Rear","Solids/Start"]:
		root.get_node(item).free()
	for item in ["GateL","GateR","Mailbox","MailFlap","EstateSign","Targets/mail"]:
		root.get_node(item).position += gate_delta
	for item in ["Well","Targets/well"]:
		root.get_node(item).position += well_delta
	for item in ["Shed","ShedDoor","Battery","Targets/shed","Targets/battery","Solids/ShedFloor","Solids/ShedLip"]:
		root.get_node(item).position += shed_delta
	for i in 167:
		var shape := root.get_node("Solids/Block%03d"%i) as CollisionShape3D
		if (i>=3 and i<=70) or i==77 or (i>=91 and i<=94) or i>=159:
			shape.free()
		elif i==71 or i==72:
			shape.position += gate_delta
		elif i>=95 and i<=112:
			shape.position += well_delta
		elif i>=113 and i<=120:
			shape.position += shed_delta
	# Open a sightline for the well reveal. Move the old trunk and its collision
	# together, then raise low boughs, keeping all original bark and foliage UVs.
	root.get_node("Solids/Block127").position.x -= 4.45
	for oak in root.get_node("Oaks").get_children():
		if not oak is MeshInstance3D:
			continue
		var data: Array = oak.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var changed := false
		for index in vertices.size():
			var v := vertices[index]
			var lateral := v.x-lerpf(3.72,-22.,(v.z-.74)/42.26)
			var high := lerpf(6.47,1.67,(v.z-.74)/42.26)
			var pivot := Vector2(v.x+9.18,v.z-23.9).length()
			var amount := 1.-smoothstep(1.6,5.6,pivot)
			if absf(lateral)<4.05 and v.z>-.1 and v.z<38.:
				v.y += (1.-smoothstep(1.95,4.05,absf(lateral)))*smoothstep(high-3.45,high-1.98,v.y)*4.34
			v.x -= 4.45*amount
			if v!=vertices[index]:
				changed = true
				vertices[index] = v
		if changed:
			data[Mesh.ARRAY_VERTEX] = vertices
			var mesh := ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
			save_res(mesh,"Sightline_"+oak.name)
			oak.mesh = mesh
	var landing := root.get_node("Solids/Landing") as CollisionShape3D
	landing.shape = landing.shape.duplicate()
	landing.shape.size.z = 3.29
	landing.position.z = 1.535
	for item in root.get_node("Well").find_children("*","MeshInstance3D",true,false):
		var material: Material = item.material_override
		if material.resource_name.left(2) in ["12","13"]:
			item.material_override = mats[62 if material.resource_name.left(2)=="12" else 65]
	for item in root.get_node("Porch").find_children("*","MeshInstance3D",true,false):
		if item.material_override.resource_name.left(2) in ["08","09","10"]:
			item.material_override = mats[60]
	var well := root.get_node("Targets/well") as Area3D
	well.position.y = .64
	well.get_node("Reach").shape.size = Vector3(1.94,.96,1.94)
	group("Latch",Vector3(-2.184,1.14,63.08))
	for i in 14:
		push(Vector3((i-6.5)*.08,.15*pow((i-6.5)/6.5,2.),-.04),0.,.85*(i%2))
		ring(17,O,.061,.014,W,8,true)
		pop()
	box(19,Vector3(0,-.137,.065),Vector3(.32,.34,.147))
	box(18,Vector3(0,-.135,.134),Vector3(.25,.18,.02))
	for i in 3:
		tube(20,Vector3(-.115+.08*i,-.135,.152),Vector3(-.049+.08*i,-.135,.152),.051,-1.,W,10)
	hit("gate",Vector3(0,.05,.071),Vector3(3.87,2.24,.69),2.65)
	group("Bucket",Plan.point("well")+U*.12)
	drum(18,O,.235,.36,W,14,.285)
	drum(23,U*.185,.246,.009)
	ring(17,U*.19,.276,.018)
	tube(17,-R*.27+U*.2,U*.53,.011)
	tube(17,R*.27+U*.2,U*.53,.011)
	tube(1,U*.53,U*1.53,.014)
	group("Master",Plan.point("well")+U*.93)
	push(Vector3(.05,0,.105),-.64)
	ring(20,O,.054,.014)
	tube(20,F*.051,F*.235,.013)
	for i in 3:
		beam(20,F*(.18+i*.024),F*(.18+i*.024)+R*(.045-i*.009),.014,.017)
	pop()
	group("Railings")
	for position in [Vector3(-7.79,0,27.97),Vector3(-8.05,0,25.94),Vector3(-1.089,0,19.94)]:
		var h := 1.637 if position.z>27. else 1.47 if position.z>21 else 1.7
		box(1,position+U*h*.5,Vector3(.174,h,.17))
		beam(2,position+U*.53,position+Vector3(-.2,1.1,-1.62),.147,.062)
	finish("res://scenes/Homestead.tscn")
