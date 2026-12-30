extends "res://tools/SetBuilder.gd"

func props() -> void:
	var web: ORMMaterial3D = mats[72].duplicate()
	web.albedo_texture = load("res://assets/materials/web_cutout.png")
	web.cull_mode = BaseMaterial3D.CULL_DISABLED
	web.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	web.alpha_scissor_threshold = .21
	mats[72] = web
	var paint: ORMMaterial3D = mats[66].duplicate()
	paint.albedo_color = W
	paint.normal_scale = .34
	mats[73] = paint
	var window: ORMMaterial3D = mats[21].duplicate()
	window.albedo_color = Color(.36,.48,.52,.43)
	window.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	window.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats[74] = window
	var leather: ORMMaterial3D = mats[26].duplicate()
	leather.resource_name = "Leather"
	leather.clearcoat_enabled = true
	leather.clearcoat = .33
	leather.clearcoat_roughness = .52
	mats[75] = leather
	var old: ORMMaterial3D = mats[55].duplicate()
	old.albedo_color = Color(.64,.54,.43)
	mats[76] = old
	var photographs: ORMMaterial3D = mats[55].duplicate()
	photographs.albedo_texture = preload("res://assets/art/album-2006.png")
	photographs.albedo_color = Color("d6c4ad")
	photographs.normal_scale = .115
	photographs.clearcoat_enabled = true
	photographs.clearcoat = .142
	photographs.clearcoat_roughness = .46
	mats[77] = photographs

func web(p: Vector3,w: float,h: float,yaw := 0.) -> void:
	push(p,yaw)
	face(72,O,R*w,U*h,W,0.)
	pop()

func drape(p: Vector3, width: float, height: float, yaw := 0., torn := true, tint := W) -> void:
	push(p,yaw)
	var nx := 32
	var ny := 8
	for i in nx:
		for j in ny:
			var points := []
			for ij in [Vector2i(i,j+1),Vector2i(i+1,j+1),Vector2i(i+1,j),Vector2i(i,j)]:
				var u: float = float(ij.x)/nx
				var v: float = float(ij.y)/ny
				var fold := sin(38.*u+v*.5)
				var edge := .1*cos(u*94.)+.185*sin(u*12.4) if torn else .017*fold
				var pt := Vector3((u-.5)*width*(1.+.12*v),-(height+edge)*v,.053*fold+.064*v*v)
				points.append(pt)
			quad(25 if torn else 26,points[0],points[1],points[2],points[3],tint,Vector2(1./nx,1./ny),Vector2(float(i)/nx,float(j)/ny))
	pop()

func panel(p: Vector3, w: float,h: float,k := 63, tint := W, thick := .046) -> void:
	box(k,p,Vector3(w,h,thick),tint)
	var ledge := minf(.049,w*.096)
	for s: float in [-1.,1.]:
		box(k,p+R*(w*.5-ledge*.5)*s+F*thick*.5,Vector3(ledge,h,.021),tint)
		box(k,p+U*(h*.5-ledge*.5)*s+F*thick*.5,Vector3(w-ledge*2.,ledge,.021),tint)
		box(k,p+R*(w*.5-ledge*1.13)*s+F*thick*.5,Vector3(.009,h-ledge*2.,.008),tint.lightened(.14))
		box(k,p+U*(h*.5-ledge*1.13)*s+F*thick*.5,Vector3(w-ledge*2.,.009,.008),tint.lightened(.12))

func knob(p: Vector3, size := .022) -> void:
	tube(19,p,p+F*size*1.14,size*.6)
	orb(20,p+F*size*1.25,Vector3.ONE*size)

func table(p: Vector3, width: float, depth: float, h := .79, k := 63, tint := W, yaw := 0.) -> void:
	push(p,yaw)
	for s: float in [-1.,1.]:
		for t: float in [-1.,1.]:
			var a := Vector3((width*.5-.086)*s,0,(depth*.5-.086)*t)
			tube(k,a+U*.04,a+U*(h-.137),.035,.057,tint,8)
			drum(19,a+U*.046,.045,.047)
			drum(k,a+U*(h-.217),.067,.047,tint,10)
			orb(k,a+U*.126,Vector3(.052,.06,.052),tint,8,5)
			box(k,a+U*(h-.128),Vector3(.118,.141,.118),tint)
		box(k,U*(h-.105)+F*(depth*.5-.079)*s,Vector3(width-.18,.097,.033),tint)
		box(k,U*(h-.105)+R*(width*.5-.079)*s,Vector3(.033,.097,depth-.18),tint)
	box(k,U*(h-.057),Vector3(width-.037,.025,depth-.037),tint)
	box(k,U*(h-.023),Vector3(width,.046,depth),tint)
	solid(U*h*.5,Vector3(width,h,depth))
	pop()

func chair(p: Vector3, yaw := 0.,k := 63, tint := W, collision := true) -> void:
	push(p,yaw)
	for s: float in [-1.,1.]:
		for t: float in [-1.,1.]:
			var v := Vector3(s,0,t)
			tube(k,v*.212,v*.185+U*.463,.019,.032,tint,8)
			tube(k,v*.2+U*.155,Vector3(-s,0,t)*.2+U*.155,.012,-1,tint,7)
		beam(k,R*s*.181-F*.185+U*.444,R*s*.195-F*.267+U*1.03,.05,.047,tint)
		orb(k,R*s*.195-F*.265+U*1.03,Vector3(.038,.062,.038),tint)
		box(k,R*s*.18+U*.415,Vector3(.049,.082,.424),tint)
	box(k,U*.456,Vector3(.472,.048,.469),tint)
	box(k,U*.961-F*.255,Vector3(.423,.111,.038),tint)
	for i in 5:
		tube(k,Vector3((i-2)*.064,.45,-.181),Vector3((i-2)*.064,.94,-.252),.013,.011,tint,6)
	if collision:
		solid(Vector3(0,.452,-.024),Vector3(.443,.895,.47))
	pop()

func book_stack(p: Vector3, count: int, yaw := 0.) -> void:
	for i in count:
		push(p+U*i*.039,yaw+rand(-.16,.16))
		var tone := [GREEN,WOOD,MAROON,INK,CREAM][i%5] as Color
		box(36,U*.019,Vector3(.288,.031,.214))
		for h: float in [.003,.037]:
			box(75,U*h,Vector3(.3,.006,.23),tone)
		box(75,U*.019+F*.105,Vector3(.296,.036,.014),tone)
		for s: float in [-1.,1.]:
			box(20,U*.019+F*.113+R*s*.11,Vector3(.005,.033,.001))
		pop()

func papers(p: Vector3, count: int, yaw := 0., tint := W) -> void:
	for i in count:
		push(p+U*(.0018+i*.0015),yaw+rand(-.16,.16))
		box(36,O,Vector3(.218,.0013,.289),tint)
		if i==count-1:
			for j in 12:
				face(36,Vector3(-.012,.001,-.092+j*.014),R*rand(.1,.172),-F*(.002 if j!=0 else .007),DARK)
			face(37,Vector3(.065,.0011,.082),R*.047,-F*.026)
		pop()

func diary(p: Vector3, id: String, yaw := 0.) -> void:
	push(p,yaw)
	for s: float in [-1.,1.]:
		push(Vector3(.102*s,.026,0),0,0,.093*s)
		box(75,-U*.019,Vector3(.218,.008,.303),MAROON)
		box(36,O,Vector3(.204,.033,.28))
		for i in 12:
			face(36,U*.017+F*(i*.017-.091),R*rand(.075,.175),-F*.003,DARK)
		face(37,U*.017+R*.05+F*.119,R*.052,-F*.006)
		pop()
	box(37,Vector3(.025,.038,.094),Vector3(.017,.001,.224))
	tube(1,Vector3(-.17,.051,-.071),Vector3(-.132,.051,.095),.005)
	if not id.is_empty():
		hit(id,U*.091,Vector3(.62,.224,.496))
	pop()

func photo(p: Vector3, w: float, h: float, yaw := 0., damaged := false, image := -1) -> void:
	push(p,yaw)
	panel(O,w,h,67)
	var dx := R*(w-.089)
	var dy := U*(h-.089)
	var page := F*.027-(dx+dy)*.5
	if image<0:
		face(55,F*.026,dx,dy,W,0.)
	else:
		var crop := Vector2(.493,.489)
		var aspect := dx.length()/dy.length()
		if aspect<1.5:
			crop.x *= aspect/1.5
		else:
			crop.y *= 1.5/aspect
		var pos := Vector2(image%2,image/2)*.5+Vector2(.25,.25)-crop*.5
		quad(77,page,page+dx,page+dy+dx,page+dy,W,crop,pos)
	if damaged:
		var blemish := RandomNumberGenerator.new()
		blemish.seed = 114+int(w*1000)
		if image==0:
			for center: Vector2 in [Vector2(.358,.244),Vector2(.465,.35),Vector2(.564,.239),Vector2(.546,.402)]:
				var offset := F*.031+U*(.5-center.y)*dy.length()+R*(center.x-.5)*maxf(dx.length(),1.5*dy.length())
				for i in 11:
					var x := blemish.randf_range(-.034,.034)*h
					beam(36,offset+R*(x-.016*h)+U*blemish.randf_range(.042,.071)*h,offset+R*(x+.018*h)-U*blemish.randf_range(.036,.057)*h,.005*h,.0017,CREAM)
		elif image<0:
			for i in 13:
				var x := w*(-.16 if i<6 else .14)+rand(-.048,.048)
				beam(36,Vector3(x-.043,h*.18,.027),Vector3(x+.032,h*.01,.027),.0046,.002,CREAM)
		else:
			for i in 7:
				var spot := page+dx*blemish.randf_range(.03,.75)+dy*blemish.randf_range(.21,.94)+F*.003
				beam(36,spot,spot+dx*.167-dy*.191,.0016,.0009,CREAM)
	pop()

func cassette(p: Vector3, yaw := 0.) -> void:
	push(p,yaw)
	box(18,U*.008,Vector3(.151,.016,.098),IRON)
	face(36,U*.0161,R*.136,-F*.076,W,0.)
	face(37,U*.0163-F*.023,R*.13,-F*.011)
	for x: float in [-.033,.033]:
		drum(23,R*x+U*.0163,.012,.001,W,10)
		drum(36,R*x+U*.017,.006,.001,W,8)
	box(23,U*.016-F*.001,Vector3(.026,.002,.015))
	pop()

func tape_deck(p: Vector3,yaw := 0.) -> void:
	push(p,yaw)
	box(18,U*.076,Vector3(.576,.142,.358),W,.42)
	box(48,U*.15,Vector3(.548,.021,.327),W,.42)
	for side: float in [-1.,1.]:
		var spindle := R*side*.122+U*.167-F*.048
		drum(23,spindle,.108,.026,W,24)
		drum(48,spindle+U*.016,.108,.007,W,24)
		drum(20,spindle+U*.026,.016,.013)
		for i in 3:
			drum(18,spindle+U*.021+R.rotated(U,TAU*i/3)*.063,.027,.003)
		knob(Vector3(side*.203,.066,.189),.037)
	for j in 7:
		box(48,Vector3((j-3)*.046,.17,.11),Vector3(.039,.019,.048),MAROON if j==6 else W)
	for i in 26:
		box(23,Vector3(i*.01-.125,.079,.18),Vector3(.004,.068,.004))
	pop()

func enamel_cup(p: Vector3, tint := W) -> void:
	drum(42,p+U*.057,.045,.114,tint,14,.051)
	drum(22,p+U*.113,.048,.003)
	ring(18,p+U*.116,.05,.003)
	ring(42,p+R*.061+U*.066,.027,.007,tint,10,true)

func can(p: Vector3, h: float, r: float, tint := W) -> void:
	drum(61,p+U*h*.5,r,h,tint,16)
	drum(36,p+U*h*.48,r+.001,h*.61,tint,16)
	drum(17,p+U*h,r+.004,.021,W,16)
	for h1: float in [.03,.865]:
		drum(17,p+U*h*h1,r+.002,.008)

func crate(p: Vector3, size := .62, yaw := 0., collision := true) -> void:
	push(p,yaw)
	box(2,U*size*.434,Vector3(size,size*.866,size))
	for s: float in [-1.,1.]:
		for t: float in [-1.,1.]:
			box(0,Vector3(.45*s,.44,.5*t)*size,Vector3(.09,.88,.058)*size)
			box(0,Vector3(0,.44+.394*s,.5*t)*size,Vector3(.91,.084,.06)*size)
		beam(0,Vector3(-.419,.08,.51*s)*size,Vector3(.419,.776,.51*s)*size,size*.099,size*.046)
	if collision:
		solid(U*size*.435,Vector3(size,size*.87,size))
	pop()

func road_sign(words: String, p: Vector3, width: float, yaw := 0., post := true) -> void:
	push(p,yaw)
	if post:
		box(2,U*.83,Vector3(.127,1.94,.14))
		solid(U*.82,Vector3(.132,1.88,.146))
	var q := U*1.62 if post else O
	box(28,q+F*.086,Vector3(width,.41,.051))
	box(64,q+F*.115,Vector3(width-.059,.355,.008),Color("d5c7a9"))
	text(words,q+F*.122,minf(.178,(width-.17)/maxi(words.length(),1)*1.46),CREAM,0.,0.,DISPLAY)
	for s: float in [-1.,1.]:
		tube(19,q+F*.12+R*s*(width*.5-.063),q+F*.14+R*s*(width*.5-.063),.02)
	pop()

func dial(p: Vector3, r: float, angle := .56) -> void:
	tube(17,p,p+F*.034,r,-1.,W,24)
	tube(36,p+F*.035,p+F*.038,r*.862,-1.,CREAM,24)
	for i in 11:
		var a := (i-5)*.41
		var v := Vector3(sin(a),cos(a),0)
		beam(18,p+F*.039+v*r*.66,p+F*.039+v*r*.83,.004,.002)
	beam(7,p+F*.04,p+F*.04+Vector3(sin(angle),cos(angle),0)*r*.72,.007,.003)
	tube(19,p+F*.04,p+F*.048,r*.114)

func chain(a: Vector3,b: Vector3,sag: float, k := 17, width := .011) -> void:
	var q := a
	for i in range(1,17):
		var u := float(i)/16.
		var p := a.lerp(b,u)-U*4.*sag*u*(1.-u)
		tube(k,q,p,width,-1.,W,5,false)
		q = p
