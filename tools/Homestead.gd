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
	for item in ["Road","Fence","Threshold","TreeLine","Forest","Oaks","Grasses","Solids/West","Solids/East","Solids/Rear","Solids/Start"]:
		root.get_node(item).free()
	for item in ["GateL","GateR","Mailbox","MailFlap","EstateSign","Targets/mail"]:
		root.get_node(item).position += gate_delta
	for item in ["Well","Targets/well"]:
		root.get_node(item).position += well_delta
	for item in ["Shed","ShedDoor","Battery","Targets/shed","Targets/battery","Solids/ShedFloor","Solids/ShedLip"]:
		root.get_node(item).position += shed_delta
	for i in 167:
		var shape := root.get_node("Solids/Block%03d"%i) as CollisionShape3D
		if (i>=3 and i<=70) or i in [74,76,77] or (i>=91 and i<=94) or i>=121:
			shape.free()
		elif i==71 or i==72:
			shape.position += gate_delta
		elif i>=95 and i<=112:
			shape.position += well_delta
		elif i>=113 and i<=120:
			shape.position += shed_delta
	# Landscape owns the new vegetation and its matching trunk collisions.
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
	_remove_old_winch()
	group("Bucket",Plan.point("well")+U*.12)
	stage.visible = false
	drum(18,O,.235,.36,W,14,.285)
	drum(23,U*.185,.246,.009)
	ring(17,U*.19,.276,.018)
	tube(17,-R*.27+U*.2,U*.53,.011)
	tube(17,R*.27+U*.2,U*.53,.011)
	# The moving rope is its own mesh to avoid protruding through the axle.
	group("Master",Plan.point("well")+U*.93)
	push(Vector3(.05,0,.105),-.64)
	ring(20,O,.054,.014)
	tube(20,F*.051,F*.235,.013)
	for i in 3:
		beam(20,F*(.18+i*.024),F*(.18+i*.024)+R*(.045-i*.009),.014,.017)
	pop()
	group("Railings")
	# Both rails end at a post. The third raven sits over a living trunk.
	for line in [
		[Vector3(-7.474,1.32,30.18),Vector3(-7.792,1.637,27.969),Vector3(-8.051,1.474,25.943),Vector3(-8.47,1.29,23.78)],
		[Vector3(-.314,1.29,22.167),Vector3(-1.089,1.699,19.947),Vector3(-.48,1.24,17.48)]
	]:
		var prev := O
		for tip: Vector3 in line:
			var foot := Vector3(tip.x,-.12,tip.z)
			block(1,(foot+tip)*.5,Vector3(.174,tip.y-foot.y,.17))
			box(17,tip-U*.088,Vector3(.184,.039,.184))
			if prev!=O:
				var run := Vector3(tip.x-prev.x,0.,tip.z-prev.z)
				push(Vector3((prev.x+tip.x)*.5,.66,(prev.z+tip.z)*.5),atan2(run.x,run.z))
				solid(O,Vector3(.107,.86,run.length()))
				pop()
				for h: float in [.47,1.02]:
					beam(2,Vector3(prev.x,h,prev.z),Vector3(tip.x,h,tip.z),.112,.087)
					for sign_x: float in [-1.,1.]:
						tube(19,Vector3(tip.x,h,tip.z),Vector3(tip.x+sign_x*.101,h,tip.z),.019,-1.,W,7)
			prev = tip
	# Short garden walls line the porch without clipping the steps or skirts.
	for side: float in [-1.,1.]:
		push(Vector3(5.35*side,.84,4.49))
		for i in 5:
			var p := Vector3(side*(i-2)*.661,0,0)
			box(65,p+U*.107,Vector3(.658,.338,.454))
			box(62,p+U*.302,Vector3(.681,.082,.501))
		solid(U*.139,Vector3(3.321,.41,.5))
		var end := R*side*1.329
		solid(end+U*.545,Vector3(.49,.463,.474))
		drum(15,end+U*.545,.183,.448,W,13,.341)
		ring(15,end+U*.762,.329,.037)
		drum(10,end+U*.752,.317,.055)
		for j in 7:
			var frond := U*(.442+.211*cos(j*5.01))+R.rotated(U,j*2.26)*.119
			face(32,end+U*.749+frond*.5,R.rotated(U,j*1.119)*.854,frond,W,0.)
		pop()
	_build_winch()
	_service_mast()
	finish("res://scenes/Homestead.tscn")

# The v1 roof, webs, brackets, posts and winch were batched by material.
# Separate the moving pieces at bake time, retaining the original roof.
func _remove_old_winch() -> void:
	var base := root.get_node("Well") as Node3D
	var origin := base.transform.affine_inverse()*Plan.point("well")
	base.get_node("Well_132").free()
	for i in [128,129,130]:
		var old := base.get_node("Well_"+str(i)) as MeshInstance3D
		var data := old.mesh.surface_get_arrays(0)
		var v:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var src := PackedInt32Array()
		if data[Mesh.ARRAY_INDEX]!=null:
			src = data[Mesh.ARRAY_INDEX]
		else:
			for j in v.size():
				src.append(j)
		var remaining := PackedInt32Array()
		for j in range(0,src.size(),3):
			var mid := (v[src[j]]+v[src[j+1]]+v[src[j+2]])/3.-origin
			var gear := mid.x>1.18 if i==129 else absf(mid.x)<.54
			if gear and mid.y<2.02:
				continue
			remaining.append(src[j])
			remaining.append(src[j+1])
			remaining.append(src[j+2])
		assert(remaining.size()>0 and remaining.size()<src.size(),"Old winch mesh changed")
		data[Mesh.ARRAY_INDEX] = remaining
		var shell := ArrayMesh.new()
		shell.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		save_res(shell,"Retained_"+str(i))
		old.mesh = shell

func _build_winch() -> void:
	var yaw:float = root.get_node("Well").rotation.y
	var center := Plan.point("well")+U*1.764
	group("Axle",center,yaw)
	tube(1,-R*1.254,R*1.254,.084,-1.,W,14)
	for side:float in [-1.,1.]:
		tube(18,R*.906*side,R*1.182*side,.11,-1.,W,14)
		tube(20,R*.886*side,R*.938*side,.132,-1.,W,16)
		tube(19,R*1.173*side,R*1.204*side,.136,-1.,W,16)
		tube(18,R*.236*side,R*.261*side,.168,-1.,W,18)
		solid(R*1.057*side-U*.48,Vector3(.21,2.66,.196))
	tube(18,R*1.231,R*1.318,.061,-1.,W,8)
	group("Winch",center,yaw)
	stage.visible = false
	for i in 15:
		push(Vector3((i-7)*.029,0.,0.),T)
		ring(26,O,.116,.017,Color("edc38b"),16,true)
		pop()
	# Brass sheave and spokes on the right bearing.
	for z:float in [.309,.406]:
		push(R*z,T)
		ring(20,O,.209,.022,W,22,true)
		pop()
	tube(19,R*.298,R*.418,.127,-1.,W,18)
	for i in 6:
		var radial := U.rotated(R,i*TAU/6.)
		for z:float in [.309,.406]:
			tube(19,R*z+radial*.07,R*z+radial*.209,.018)
		tube(19,R*.309+radial*.194,R*.406+radial*.194,.012)
	var handle := R*1.294
	beam(18,handle,handle-U*.293,.064,.066)
	tube(19,handle-R*.039,handle+R*.044,.085,-1.,W,8)
	tube(18,handle-U*.293,handle-U*.293+R*.317,.026)
	tube(0,handle-U*.293+R*.047,handle-U*.293+R*.293,.054)
	tube(20,handle-U*.293+R*.29,handle-U*.293+R*.325,.052)
	group("WellRope",center,yaw)
	stage.visible = false
	tube(26,-F*.114,-U,.0165,-1.,Color("edc38b"),9)

func _service_mast() -> void:
	# Tie the two supply lines from the last original street lamp to the
	# west wall. The coordinates match the ends in TimberPosts_006.
	group("ServiceMast",Vector3(-11.70,.84,-1.))
	tube(2,-U*.32,U*5.92,.162,.107,W,14)
	solid(U*2.746,Vector3(.272,5.64,.272))
	box(1,U*5.432,Vector3(.204,.148,.973))
	for side:float in [-1.,1.]:
		beam(18,U*5.019,U*5.409+F*side*.379,.046,.043)
		var socket := U*5.66+F*side*.28
		tube(18,socket-U*.19,socket+U*.069,.024)
		for i in 3:
			drum(42,socket+U*(i*.051-.108),.067,.046,W,12,.045)
		var tip := Vector3(4.64,4.15,-1.28+side*.18)
		tube(18,tip,tip+R*.38,.038)
		tube(42,tip,tip+R*.083,.063)
		var last := socket
		for i in range(1,18):
			var f := float(i)/17.
			var q := socket.lerp(tip,f)-U*(1.91*f*(1.-f))
			tube(18,last,q,.014,-1.,W,6,false)
			last=q
	for h:float in [.296,1.005,1.84,5.395]:
		drum(17,U*h,.178-.009*h,.055,W,12)
	box(18,Vector3(.127,1.462,0),Vector3(.21,.626,.332))
	box(6,Vector3(.242,1.462,0),Vector3(.031,.591,.299))
	tube(18,Vector3(.247,1.301,.074),Vector3(.281,1.301,.074),.026)
	for i in 4:
		box(17,Vector3(.261,1.568-i*.037,0),Vector3(.022,.019,.15))
