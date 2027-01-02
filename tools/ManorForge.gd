extends "res://tools/HouseInterior.gd"
## A pair of weatherboard additions around the original parlour.
## Coordinates are shared with ManorPlan, with no change of scene at the stairs.
const H := 3.358
const REAR := -17.
const SIDE := 12.76
const EAST := 11.06
const VERDIGRIS := Color("56777a")
const TARNISH := Color("bc8c52")
const PALE := Color("f8e8be")
const VINE := Color("486054")
const RUST := Color("94473a")
const INDIGO := Color("424a55")
const BLACKENED := Color("352a25")
const OCHRE := Color("cc9e5a")

func bake() -> void:
	begin("Manor")
	root.set_script(preload("res://scripts/Manor.gd"))
	props()
	rng.seed = 2140622
	_ground()
	_exterior()
	_dapple()
	_plant_room()
	_boiler()
	_stairs()
	_level()
	_bedrooms()
	_gallery()
	_piano()
	_studio()
	_hidden()
	finish("res://scenes/Manor.tscn")

func floor_plane(x1:float,x2:float,z1:float,z2:float,mat:=60) -> void:
	var centre := Vector3((x1+x2)*.5,-.094,(z1+z2)*.5)
	var dims := Vector3(absf(x2-x1),.188,absf(z1-z2))
	block(mat,centre,dims,W,mat_scale(mat))
	box(5,centre-U*.084,Vector3(dims.x,.023,dims.z),LINEN,2.79)

func mat_scale(mat:int) -> float:
	return 2.61 if mat==60 else 1.81

func _ground() -> void:
	group("WingFoundations")
	for s:float in [-1.,1.]:
		block(15,Vector3(s*9.777,-.519,-11.65),Vector3(6.023,.74,10.826))
		floor_plane(s*6.791,s*12.76,-6.3,-17.,41 if s<0. else 14)
		wall(minf(s*6.813,s*SIDE),maxf(s*6.813,s*SIDE),-6.3,4,VERDIGRIS)
		wall(minf(s*6.813,s*SIDE),maxf(s*6.813,s*SIDE),REAR,14)
		crosswall(s*SIDE,-6.3,REAR,4,CELADON)
	# Double-jamb opening between the conservatory and the laundry.
	wall(-SIDE,-11.1,-11.,41)
	portal(Vector3(-9.89,0,-11.),2.42)
	wall(-8.68,-6.81,-11.,41)
	# A narrow tool room left of the service staircase breaks pursuit.
	portal(Vector3(8.338,0,-10.6),3.05)
	crosswall(9.93,-13.973,-6.28,15)
	group("EngineBay")
	for p:Vector3 in [Vector3(8.27,1.9,-8.32),Vector3(8.09,1.54,-12.06)]:
		var bounce := bulb("ColdFill",p,Color("90acb7"),.85,4.94)
		bounce.light_volumetric_fog_energy = .12
		bounce.light_specular = .13

func _exterior() -> void:
	group("Siding")
	# The original house front and its bedroom light remain visible from the road.
	for s:float in [-1.,1.]:
		for segment:Array in [[Vector3(s*9.8,0,-6.125),0.,6.13],[Vector3(s*12.935,0,-11.65),s*T,10.95],
				[Vector3(s*9.782,0,-17.18),PI,6.17]]:
			push(segment[0],segment[1])
			var span:float = segment[2]
			box(15,-U*.267,Vector3(span,1.255,.158))
			box(8,U*3.383,Vector3(span,6.79,.128),Color("adbcb4"),2.328)
			for i in 32:
				box(9,U*(.211*i+.119)+F*.074,Vector3(span,.025,.047),Color("879492"),1.467)
			for side:float in [-1.,1.]:
				box(6,U*3.16+R*side*(span*.5-.09)+F*.104,Vector3(.194,7.11,.131))
				box(10,U*(3.24+side*.139)+F*.121,Vector3(span+.081,.148,.143))
				for row:int in 2:
					push(Vector3(side*span*.23,1.814+H*row,.131))
					var tint:int = 71 if (s<0. and row==0) or (s>0. and row==1 and side>0.) else 21
					box(6,O,Vector3(1.692,2.11,.095))
					box(tint,F*.053,Vector3(1.385,1.918,.05),Color("8bafae") if s<0. else Color("dfa66d"))
					for j in 3:
						box(4,F*.099+U*(j-1)*.625,Vector3(1.451,.061,.078))
					box(4,F*.097,Vector3(.068,1.971,.071))
					box(63,-U*1.041+F*.117,Vector3(1.886,.158,.341))
					box(10,U*1.07+F*.122,Vector3(1.85,.123,.241))
					pop()
			tube(28,R*(span*.5-.244)+U*6.675+F*.149,R*(span*.5-.244)-U*.786+F*.149,.071)
			pop()
		# Pitched gables with a continuous lead flashing and ridge.
		for face_sign:float in [-1.,1.]:
			var base := Vector3(9.774*s,6.587,-11.655+face_sign*5.457)
			for i in 15:
				box(8,base+U*i*.108,Vector3(6.09-.394*i,.121,.177),Color("8c9691"))
			for r:float in [-1.,1.]:
				beam(4,base+F*face_sign*.09+U*1.738,base+R*r*3.472+F*face_sign*.09-U*.041,.178,.211)
				box(4,base+U*r*.095,Vector3(6.349,.142,.247))
			ring(19,base+U*.69+F*face_sign*.131,.38,.053,TARNISH,18,true)
			tube(18,base+U*.69,base+U*.69+F*face_sign*.142,.347)
			for i in 4:
				box(5,base+F*face_sign*.16+U*(.498+i*.121),Vector3(.513,.034,.047))
		for slope:float in [-1.,1.]:
			push(Vector3(s*9.774+slope*1.693,7.408,-11.674),0,0,-slope*.47)
			box(16,O,Vector3(3.908,.184,12.15),W,3.08)
			tube(28,R*slope*1.957-F*6.13,R*slope*1.957+F*6.13,.082)
			pop()
		box(16,Vector3(s*9.774,8.27,-11.674),Vector3(.279,.208,12.17))
		var porch := Vector3(s*9.775,2.171,-5.939)
		orb(68,porch,Vector3(.073,.154,.073),GOLD)
		drum(18,porch+U*.126,.158,.176,W,12,.056)
		bulb("Porch",porch+F*.168,Color("ffbc72"),1.92,5.856)
	box(8,Vector3(0,5.017,-17.177),Vector3(13.71,3.531,.146))
	for j in 32:
		box(9,Vector3(0,6.687+j*.148,-17.178),Vector3(13.715-.426*j,.157,.147))
	for s:float in [-1.,1.]:
		push(Vector3(s*3.591,9.074,-12.551),0,0,-s*.606)
		box(16,O,Vector3(8.936,.198,10.547),W,2.837)
		pop()
		push(Vector3(s*3.58,5.019,-17.312),PI)
		box(10,O,Vector3(2.121,1.848,.14))
		for j in 3:
			for i in 3:
				box(21,F*.096+U*(j-1)*.552+R*(i-1)*.633,Vector3(.578,.497,.056))
		pop()
	box(16,Vector3(0,11.647,-12.54),Vector3(.405,.22,10.51))
	for i in 3:
		var x := -9.883+i*9.883
		var p := Vector3(x,2.198,-17.59)
		orb(68,p,Vector3(.064,.113,.064))
		drum(18,p+U*.124,.128,.126,W,12,.059)
		bulb("Porch",p-F*.086,Color("f5ad6f"),1.593,4.981)

func _lantern(where:Vector3,yaw:float,warm:=true,scale_of_light:=1.) -> void:
	push(where,yaw)
	box(63,O,Vector3(.112,.391,.039))
	tube(19,O,F*.186,.021)
	tube(19,F*.136,F*.186+U*.308,.017)
	ring(20,F*.185+U*.226,.069,.009,TARNISH,14,true)
	var p := U*.058+F*.264
	drum(18,p+U*.135,.117,.118,W,12,.046)
	drum(19,p-U*.117,.101,.042,TARNISH,14)
	drum(68 if warm else 71,p,.047,.179,GOLD if warm else Color("94dce9"),14,.058)
	for j in 5:
		var edge := R*cos(j*TAU/5.)+F*sin(j*TAU/5.)
		tube(19,p-U*.126+edge*.085,p+U*.107+edge*.093,.005)
	var l := bulb("Sconce",p+F*.108,Color("ffbb73") if warm else Color("94d3df"),2.21*scale_of_light,4.12)
	l.light_volumetric_fog_energy = .64
	l.light_specular = .53
	pop()

func _dapple() -> void:
	group("WinterGarden")
	for j in 3:
		window(Vector3(-11.502+j*1.68,1.672,-6.473),PI,1.45,2.315,false)
	window(Vector3(-12.592,1.691,-8.557),T,2.217,2.304,false)
	for s:float in [-1.,1.]:
		push(Vector3(-9.8+2.114*s,0,-7.051))
		block(63,U*.363,Vector3(1.372,.713,.598),VERDIGRIS)
		box(19,U*.716,Vector3(1.431,.105,.637))
		box(29,U*.757,Vector3(1.307,.036,.602))
		for i in 3:
			_fern(Vector3((i-1)*.393,.756,rand(-.073,.073)),rand(.717,1.14))
		pop()
	for j in 7:
		push(Vector3(-12.37+j*.866,2.852,-8.68))
		beam(6,-F*2.157-U*.42,F*2.216+U*.226,.098,.123)
		pop()
	for p:Vector3 in [Vector3(-11.924,0,-10.249),Vector3(-7.697,0,-8.156)]:
		drum(42,p+U*.276,.309,.553,VINE,20,.482)
		drum(19,p+U*.547,.491,.061,TARNISH,20)
		drum(29,p+U*.571,.448,.039)
		solid(p+U*.331,Vector3(.724,.662,.711))
		_fern(p+U*.591,1.38)
	var pole := Vector3(-9.842,0,-7.394)
	drum(63,pole+U*.194,.269,.388,VERDIGRIS,16,.095)
	drum(19,pole+U*.707,.056,1.101,TARNISH,12)
	drum(63,pole+U*1.174,.116,.214,WOOD,16,.381)
	solid(pole+U*.696,Vector3(.532,1.4,.537))
	_cage(pole+U*1.269)
	box(19,pole+U*1.014+F*.124,Vector3(.467,.114,.031))
	text("A Z U L",pole+U*1.016+F*.144,.056,INK,0,0,DISPLAY)
	hit("perch",pole+U*1.547,Vector3(.801,1.115,.805))
	var light := bulb("Sanctuary",pole+U*1.794+F*.19,Color("9dffee"),2.15,5.137,true)
	light.light_volumetric_fog_energy = 2.5
	spot("Ray",Vector3(-12.46,2.51,-8.191),Vector3(-8.53,.301,-9.77),Color("a2d3f1"),3.17,6.09,27.,true)
	mist("Haze",Vector3(-9.586,1.311,-8.554),Vector3(5.773,2.875,4.411),.049)
	face(54,Vector3(-9.733,.011,-9.102),R*2.989,-F*3.37,W,0.)
	_lantern(Vector3(-11.911,2.014,-10.83),0,false)
	_lantern(Vector3(-6.6,1.957,-8.409),T,false)

func _fern(base:Vector3,h:float) -> void:
	for i in 17:
		var t := i*2.39996
		var axis := R*cos(t)+F*sin(t)
		var span := rand(.46,.84)*h
		var tip := base+U*h*rand(.45,1.22)+axis*span
		var prev := base
		for j in range(1,6):
			var u := j*.2
			var at := base.lerp(tip,u*u)+U*span*.461*sin(PI*u)
			tube(27,prev,at,.005*(1.-u*.61),-1.,VINE,5,false)
			if j>1:
				var a := (at-prev).normalized()
				var side := U.cross(axis)
				for k:float in [-1.,1.]:
					var v := side*span*k*(1.21-u)*.277
					var d := a*.204
					var color := VINE.lerp(OCHRE,rand(.02,.331))
					quad(26,prev,prev+v*.973+d*.469,at+d*.619+v,at,color)
			prev = at

func _bird(at:Vector3,metal:=false) -> void:
	var k := 19 if metal else 42
	orb(k,at,Vector3(.091,.061,.047),GOLD if metal else VERDIGRIS,15,9)
	orb(k,at+R*.068+U*.054,Vector3.ONE*.043,GOLD if metal else PALE,12,8)
	tube(19,at+R*.095+U*.052,at+R*.151+U*.042,.016,.001,OCHRE)
	for s:float in [-1.,1.]:
		orb(18,at+R*.081+U*.064+F*.038*s,Vector3.ONE*.005)
		orb(k,at-R*.032+U*.022+F*.044*s,Vector3(.061,.032,.017),TARNISH if metal else INDIGO)
		tube(19,at+R*.02,at-U*.075+R*.02+F*s*.02,.004)
	beam(k,at-R*.053,at-R*.174+U*.071,.044,.019)

func _cage(p:Vector3) -> void:
	drum(19,p,.319,.083,TARNISH,24)
	for j in 19:
		var edge := R*cos(j*TAU/19.)+F*sin(j*TAU/19.)
		var q := p+edge*.292
		tube(19,q,q+U*.433,.006)
		tube(19,q+U*.433,p+U*.626+edge*.189,.006)
		tube(19,p+U*.626+edge*.189,p+U*.684+edge*.046,.006)
	for h:float in [.104,.457]:
		ring(19,p+U*h,.292,.012,TARNISH,24)
	ring(20,p+U*.774,.094,.014,TARNISH,18,true)
	tube(63,p-R*.29+U*.216,p+R*.29+U*.216,.015)
	_bird(p+U*.291)
	orb(70,p+R*.086+U*.348+F*.037,Vector3.ONE*.009)

func _plant_room() -> void:
	group("Laundry")
	# Cast-iron wash boiler and copper feed. The old sink and moving
	# droplet have been relocated here, beyond the open kitchen arch.
	for i in 2:
		push(Vector3(-11.447+i*1.437,0.,-16.046))
		drum(18,U*.313,.612,.633,COAL,22)
		drum(19,U*.887,.667,.656,RUST,24,.652)
		drum(23,U*1.22,.581,.044)
		drum(22,U*1.246,.526,.014,VERDIGRIS)
		solid(U*.628,Vector3(1.168,1.266,1.153))
		for s:float in [-1.,1.]:
			ring(19,U*(.896+s*.274),.675,.026,TARNISH,26)
			ring(17,R*.659*s+U*1.122,.126,.026,BLACKENED,12,true)
		tube(19,U*1.277-F*.391,U*2.64-F*.391,.054)
		tube(19,U*2.64-F*.391,U*2.64+R*.721*(1.-i*2.)-F*.391,.051)
		for j in 12:
			var axis := R*cos(j*TAU/12.)+F*sin(j*TAU/12.)
			orb(19,axis*.664+U*.719,Vector3.ONE*.032)
		pop()
	table(Vector3(-7.956,0,-16.307),1.695,.925,.936)
	for j in 6:
		var x := -8.618+j*.241
		can(Vector3(x,.939,-16.511),rand(.221,.343),.094,BLUE if j%2 else MAROON)
	papers(Vector3(-7.844,.941,-16.136),7)
	emblem(Vector3(-7.957,1.905,-16.796),.39,0.)
	for i in 4:
		var p := Vector3(-11.62+i*1.39,2.923,-14.931)
		if i<3:
			tube(17,p,p+R*1.39,.009)
		if i!=3:
			drape(p+R*.601,.94,1.044,0,true,LINEN if i%2 else BLUE)
	_lantern(Vector3(-9.001,1.923,-16.8),0.)
	_lantern(Vector3(-7.201,2.135,-14.386),-T,false,.69)
	mist("Vapour",Vector3(-10.52,1.432,-15.75),Vector3(3.4,2.932,2.141),.107)
	spot("Sky",Vector3(-10.032,2.942,-11.724),Vector3(-8.037,.46,-15.748),Color("85a2b1"),1.991,6.46,25.)

func emblem(p:Vector3,r:float,yaw:float) -> void:
	push(p,yaw)
	ring(19,O,r,.019,TARNISH,32,true)
	ring(20,F*.006,r*.412,.016,GOLD,24,true)
	for j in 12:
		var dir := R*cos(TAU*j/12.)+U*sin(TAU*j/12.)
		tube(20,dir*.52*r,dir*r*(.94 if j%2 else .812),.014,.004,GOLD,6)
	orb(68,F*.023,Vector3(.031,.031,.017),GOLD)
	pop()

func _boiler() -> void:
	group("Workshop")
	# Manifold on a green ceramic panel, with mechanical interlock.
	var p := Vector3(8.402,1.224,-6.749)
	push(p,PI)
	block(66,O,Vector3(2.015,2.454,.465),VINE)
	panel(F*.246,1.868,2.309,64,VERDIGRIS)
	for x:float in [-.548,0.,.548]:
		var tap := R*x+U*.537+F*.298
		dial(tap,.213,x*.74+.62)
		tube(19,tap-U*.317,tap-U*.214,.042)
		tube(19,tap+U*.696,tap+U*1.668,.052)
	for i in 12:
		var edge := R*(i/6-.5)*1.321+U*(i%6*.176-.777)+F*.317
		box(18,edge,Vector3(.289,.119,.034))
		orb(69,edge+F*.032+R*.084,Vector3.ONE*.029)
		text(str(i+1),edge+F*.021-R*.046,.051,PALE)
	box(18,F*.31-U*.367,Vector3(.682,1.111,.076))
	text("P O Ç O",U*.09+F*.362,.091,PALE,0,0,DISPLAY)
	text("RESERVA",U*-.779+F*.362,.082,PALE)
	box(23,-U*.343+F*.371,Vector3(.287,.622,.035))
	box(19,-U*.343+F*.396,Vector3(.066,.561,.043))
	hit("reserve",F*.5,Vector3(1.616,1.877,.686),2.615)
	pop()
	_lantern(Vector3(7.289,1.866,-6.562),PI)
	_lantern(Vector3(8.388,2.312,-16.827),0.,false,1.37)
	var pt := Vector3(8.277,0,-13.422)
	block(14,pt+U*.239,Vector3(1.67,.479,1.392))
	drum(17,pt+U*1.233,.692,1.643,INDIGO,24)
	orb(17,pt+U*2.077,Vector3(.692,.283,.694),VERDIGRIS,20,9)
	solid(pt+U*1.334,Vector3(1.405,2.496,1.411))
	for i in 4:
		ring(19,pt+U*(.58+i*.481),.699,.041,TARNISH,32)
	var valve := pt+U*1.407+F*.916
	tube(19,valve-F*.431,valve,.092)
	ring(7,valve,.254,.037,W,24,true)
	for j in 5:
		tube(7,valve,valve+.249*(U*cos(j*TAU/5)+R*sin(j*TAU/5)),.019)
	for j in 3:
		var end := pt+U*(2.315+j*.188)+F*(j-1)*.207
		tube(17,end,end-R*4.25,.068,-1.,TARNISH)
		tube(19,end,end-U*.309,.059)
		orb(17,end,Vector3.ONE*.083)
	_lantern(Vector3(9.779,1.923,-12.079),-T)
	_lantern(Vector3(12.534,1.723,-15.757),-T,false)
	_lantern(Vector3(3.963,2.133,-10.793),PI,false)
	group("Transfer",p+Vector3(0,-.358,-.438))
	ring(19,O,.097,.022,TARNISH,18,true)
	tube(19,F*.04,-F*.072,.049)
	for s:float in [-1.,1.]:
		tube(19,R*s*.069,R*s*.069+U*.322-F*.109,.019)
	tube(7,-R*.206+U*.322-F*.109,R*.206+U*.322-F*.109,.032)
	group("Pilot",p+Vector3(.552,.92,-.34))
	drum(18,O,.097,.059)
	orb(70,-F*.079,Vector3(.075,.074,.043))
	bulb("Power",F*-.326,Color("78ffcc"),1.52,3.7)

func _stairs() -> void:
	group("BackStair")
	const RUN := 4.77
	const WIDTH := 2.70
	var lo := Vector3(11.345,0,-13.98)
	var hi := lo+Vector3(0,H,RUN)
	for i in 21:
		var step := RUN/21.
		var edge := lo+U*(H*(i+1)/21.)+F*((i+.5)*step)
		box(63,edge-U*.083,Vector3(WIDTH,.167,step),VERDIGRIS)
		box(60,edge-U*.016,Vector3(WIDTH,.034,step+.032))
		box(19,edge-U*.037-F*.118,Vector3(WIDTH,.014,.022))
		box(37,edge+U*.005,Vector3(1.446,.009,step),RUST)
		var h := H*(i+1)/21.
		for s:float in [-1.,1.]:
			var rail := edge+R*s*1.201
			tube(19,rail,rail+U*.918,.019,.027,TARNISH,8)
			drum(19,rail+U*.208,.039,.077,TARNISH,10)
			if i%7==0:
				box(67,rail+U*.456,Vector3(.11,1.03,.11))
	var d := hi-lo
	push((lo+hi)*.5,0,-atan2(H,RUN))
	solid(-U*.094,Vector3(WIDTH+.111,.21,d.length()+.062))
	pop()
	for s:float in [-1.,1.]:
		var rail := lo+R*s*1.201+U*1.065
		beam(63,rail,rail+d,.099,.09)
		beam(19,rail-U*.057,rail+d-U*.057,.033,.035,TARNISH)
		solid(rail+F*2.392+U*1.421,Vector3(.133,5.13,4.767))
	block(15,Vector3(11.345,1.581,-9.161),Vector3(2.95,3.161,.122))
	_lantern(Vector3(12.602,2.813,-12.789),-T)
	_lantern(Vector3(12.602,4.632,-10.258),-T,false)
	group("ServiceGate",Vector3(9.931,H,-7.774),T)
	_gate(2.04,"service_gate")
	group("LandingGate",Vector3(0,H,-9.571))
	_gate(1.739,"upstairs")

func _gate(span:float,id:String) -> void:
	box(67,U*.223,Vector3(span,.442,.124),VERDIGRIS)
	for j in 13:
		var p := R*((j-6)*span/12.)
		tube(17,p+U*.342,p+U*2.378,.022,-1.,W,8)
		orb(19,p+U*2.244,Vector3(.044,.066,.044))
		if j%2:
			ring(19,p+U*1.553,span/13.,.011,TARNISH,14,true)
	for h:float in [.432,.962,1.852,2.414]:
		box(17,U*h,Vector3(span,.062,.113))
	for s:float in [-1.,1.]:
		box(19,R*s*span*.49+U*1.231,Vector3(.08,2.473,.141),TARNISH)
		emblem(U*1.255+F*s*.106,.179,PI if s<0. else 0.)
	solid(U*1.247,Vector3(span,2.493,.149))
	hit(id,U*1.154,Vector3(span,2.261,.423),2.64)
	bulb("Glow",U*1.342+F*.308,Color("fcbe85"),.982,1.863)

func _level() -> void:
	group("LongGallery",U*H)
	# The original ceiling carries the restored upper floor. Cutouts
	# meet both ramps flush. No extra floor over the central well.
	for s:float in [-1.,1.]:
		box(60,Vector3(s*3.85,-.027,-8.526),Vector3(5.967,.057,16.993),W,2.78)
	box(60,Vector3(0,-.027,-1.979),Vector3(1.771,.057,3.53),W,2.776)
	box(60,Vector3(0,-.027,-13.436),Vector3(1.776,.057,7.159),W,2.776)
	floor_plane(-SIDE,-6.817,-6.3,REAR)
	floor_plane(6.817,9.938,-6.3,REAR)
	floor_plane(9.938,SIDE,-6.3,-9.206)
	floor_plane(9.938,SIDE,-14.112,REAR)
	block(67,Vector3(11.349,.61,-14.113),Vector3(2.824,1.22,.169))
	box(19,Vector3(11.349,1.238,-14.113),Vector3(2.847,.045,.197))
	# The art of the service well extends all the way to the gallery, the
	# physical balusters stop the player at its edges.
	for s:float in [-1.,1.]:
		crosswall(6.813*s,-.251,-6.3,24,CELADON if s<0 else LINEN)
		wall(minf(s*SIDE,s*6.813),maxf(s*SIDE,s*6.813),-6.3,24,CELADON)
		crosswall(SIDE*s,-6.3,-17.,24,BLUE)
		block(5,Vector3(9.786*s,CEIL+.093,-11.615),Vector3(5.99,.184,10.882),LINEN,2.894)
		block(5,Vector3(3.407*s,CEIL+.093,-8.631),Vector3(6.816,.184,16.808),LINEN,2.894)
	wall(-SIDE,SIDE,REAR,4,CELADON)
	wall(-6.816,6.816,-.253,24,LINEN)
	for s:float in [-1.,1.]:
		# Upper bedrooms share an open south hall across the balustrade.
		crosswall(2.896*s,-.26,-1.516)
		portal(Vector3(2.896*s,0,-2.573),2.114,-s*T)
		crosswall(2.896*s,-3.63,-5.977)
		portal(Vector3(2.896*s,0,-7.182),2.41,-s*T)
		crosswall(2.896*s,-8.387,-10.317)
		portal(Vector3(2.896*s,0,-11.469),2.304,-s*T)
		crosswall(2.896*s,-12.621,-14.17)
		crosswall(6.813*s,-6.3,-6.764)
		portal(Vector3(6.813*s,0,-7.944),2.36,-s*T)
		crosswall(6.813*s,-9.124,-10.171)
		portal(Vector3(6.813*s,0,-11.373),2.404,-s*T)
		if s<0:
			crosswall(-6.813,-12.575,-14.501)
			portal(Vector3(-6.813,0,-15.412),1.822,T)
			crosswall(-6.813,-16.323,REAR)
		else:
			crosswall(6.813,-12.575,REAR)
		wall(minf(s*.943,s*2.896),maxf(s*.943,s*2.896),-9.571,24,VINE)
		box(63,Vector3(s*.982,1.402,-9.57),Vector3(.178,2.836,.208))
		var left := 2.896*s
		var right := 3.542*s
		wall(minf(left,right),maxf(left,right),-9.571)
		portal(Vector3(4.67*s,0,-9.571),2.256)
		wall(minf(5.798*s,6.815*s),maxf(5.798*s,6.815*s),-9.571)
	portal(Vector3(0,0,-9.571),1.89)
	# A solid panel ABOVE the opening stops a view out through the stair head.
	block(67,Vector3(0,2.861,-9.57),Vector3(2.,.582,.27),VINE)
	crosswall(9.931,-6.3,-6.754)
	portal(Vector3(9.931,0,-7.774),2.04,-T)
	crosswall(9.931,-8.794,-14.113)
	# Two pockets on the far side of the long hall.
	wall(-4.54,-.991,-14.17,24,VINE)
	wall(.991,4.54,-14.17,24,VINE)
	block(24,Vector3(0,2.849,-14.17),Vector3(2.02,.691,.176),VINE)
	crosswall(-4.54,-14.17,-17.)
	crosswall(4.54,-14.17,-14.767)
	portal(Vector3(4.54,0,-15.573),1.612,T)
	crosswall(4.54,-16.379,-17.)
	wall(-SIDE,-11.341,-13.489)
	wall(-9.251,-6.813,-13.489)
	block(24,Vector3(-10.296,2.853,-13.489),Vector3(2.143,.653,.166))
	# Pocket in the wall behind the darkroom.
	group("RedRoomReturn",U*H)
	_lantern(Vector3(-5.679,2.136,-16.806),0.,false)
	_lantern(Vector3(5.573,2.136,-16.806),0.)
	group("Balcony",U*H)
	ring(19,Vector3(0,2.621,-3.763),.37,.021,TARNISH,22)
	for j in 6:
		var v := R*cos(TAU*j/6.)+F*sin(TAU*j/6.)
		var lamp := Vector3(0,2.64,-3.763)+.37*v
		drum(19,lamp,.054,.065,TARNISH)
		tube(19,lamp,Vector3(0,3.151,-3.763),.011)
		orb(68,lamp+U*.069,Vector3(.043,.101,.043))
	bulb("Amber",Vector3(0,2.383,-3.763),Color("ffd2a4"),1.84,5.374,true)
	_lantern(Vector3(-1.798,1.868,-9.777),PI)
	_lantern(Vector3(1.798,1.868,-9.777),PI)
	_lantern(Vector3(-2.704,1.957,-4.633),T,false)
	_lantern(Vector3(2.704,1.957,-4.633),-T,false)

func _bed(at:Vector3,yaw:float,width:float,small:=false) -> void:
	push(at,yaw)
	var col := CELADON if small else VELVET
	solid(U*.389,Vector3(width,.773,2.178))
	for s:float in [-1.,1.]:
		for t:float in [-1.,1.]:
			var p := Vector3(s*(width*.5-.051),0,t*1.027)
			box(63,p+U*.508,Vector3(.094,1.021,.098),MAHOGANY)
			orb(19,p+U*1.084,Vector3(.089,.106,.089),TARNISH)
		var h := .85 if s<0 else .634
		box(67,Vector3(0,h,1.037*s),Vector3(width-.1,.377 if s<0 else .249,.094))
		if s<0.:
			for j in 3:
				panel(Vector3((j-1)*(width-.23)/3.,h,.0+s*.978),(width-.273)/3.,.312,63,TARNISH)
		box(0,Vector3(s*width*.478,.346,0),Vector3(.087,.184,2.011))
	box(26,U*.493,Vector3(width-.065,.231,2.025),LINEN)
	box(26,U*.604+F*.327,Vector3(width+.034,.073,1.332),col)
	for s:float in [-1.,1.]:
		box(26,R*s*width*.502+U*.478+F*.303,Vector3(.066,.321,1.412),col)
	for j in range(1 if small else 2):
		var x := .0 if small else width*.232*(-1. if j<1 else 1.)
		orb(26,Vector3(x,.697,-.711),Vector3(.381,.126,.24),LINEN,20,10)
	# Rippled blanket, stitched border and a folded corner.
	for i in 17:
		for j in 13:
			var pts := []
			for k in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,1)]:
				var u:float = (i+k.x)/17.
				var v:float = (j+k.y)/13.
				var rise := .018*cos(u*35.+v*4.)+.021*sin(12.*v+sin(10.*u))+.092*pow(v,9.)
				pts.append(Vector3(width*(u-.5),.687+rise,.917-v*1.289))
			quad(26,pts[0],pts[1],pts[2],pts[3],GOLD if j==2 or j==12 else col,Vector2(.17,.149))
	pop()

func _bedrooms() -> void:
	group("Nursery",U*H)
	_bed(Vector3(5.929,0,-4.535),-T,1.47,true)
	window(Vector3(4.196,1.672,-.449),PI,1.823,2.106)
	photo(Vector3(6.645,1.93,-4.505),1.117,.813,-T,true,1)
	face(54,Vector3(4.694,.015,-2.618),R*2.943,-F*2.693,W,0.)
	table(Vector3(4.709,0,-.983),1.551,.711,.823)
	book_stack(Vector3(5.183,.823,-.929),5)
	enamel_cup(Vector3(4.225,.823,-1.119),VERDIGRIS)
	for i in 9:
		var shift := R*rand(-.062,.061)+F*rand(-.051,.052)
		tube(19 if i%2 else 7,Vector3(4.225,.874,-1.119)+shift*.46,Vector3(4.225,1.102,-1.119)+shift,.007)
	var bearing := Vector3(4.612,.825,-.974)
	drum(63,bearing+U*.093,.206,.186,CELADON,20)
	ring(19,bearing+U*.181,.217,.014,TARNISH,28)
	tube(19,bearing+U*.125,bearing+U*.744,.018)
	orb(70,bearing+U*.725,Vector3.ONE*.046)
	hit("mobile",bearing+U*.408,Vector3(.721,.891,.716),2.623)
	emblem(Vector3(6.623,1.943,-2.113),.562,-T)
	for i in 5:
		push(Vector3(6.657,1.22+i*.041,-2.667+i*.358),-T,0,rand(-.166,.189))
		box(36,O,Vector3(.299,.398,.007),PALE)
		orb(19,U*.161+F*.011,Vector3.ONE*.021)
		for j in 3:
			var paper := F*(.008+.003*j)
			var v := R*(.067*cos(j*2.))+.046*U*sin(j*.976)
			ring(7 if j%2 else 0,paper+v,.034,.004,RUST,8,true)
			beam(7,paper+v-U*.037,paper+v-U*.132,.007,.003)
		pop()
	_lantern(Vector3(6.621,2.191,-5.64),-T)
	_lantern(Vector3(3.093,2.107,-4.376),T,false,.721)
	bulb("Nightlight",bearing+U*.647-F*.414,Color("f8b562"),1.28,2.676)
	var night := spot("Pane",Vector3(4.712,2.611,-.789),Vector3(3.697,.53,-4.069),Color("edbd7e"),2.65,5.2,28.)
	night.light_volumetric_fog_energy = 2.81
	group("Carousel",bearing+U*(H+.694))
	for i in 5:
		var v := R*cos(i*TAU/5.)+F*sin(i*TAU/5.)
		tube(19,O,v*.317-U*.07,.008)
		var pt := v*.317-U*(.276+.067*cos(i*3.))
		tube(48,v*.317-U*.07,pt+U*.062,.002)
		_bird(pt,i%2==0)
	group("Parents",U*H)
	_bed(Vector3(-5.447,0,-4.723),T,1.626)
	window(Vector3(-4.736,1.66,-.449),PI,2.076,1.936)
	for j in 2:
		var centre := Vector3(-6.105,0,-3.248-j*2.92)
		table(centre,.842,.762,.741)
		if j==0:
			papers(centre+U*.749,4)
			enamel_cup(centre+U*.749+F*.234,LINEN)
		else:
			book_stack(centre+U*.741,3)
	_lantern(Vector3(-6.658,1.776,-3.286),T)
	_lantern(Vector3(-6.658,1.812,-6.114),T,false)
	photo(Vector3(-6.624,1.787,-4.685),1.142,.821,T,true,3)
	face(54,Vector3(-4.391,.014,-2.453),R*2.671,-F*2.588,W,0.)
	lounge_seat(Vector3(-5.912,0,-1.261),2.342,1.193,false)
	drum(19,Vector3(-5.926,1.909,-1.386),.336,.024,PALE)
	tube(19,Vector3(-5.926,.54,-1.386),Vector3(-5.926,1.908,-1.386),.028)
	orb(68,Vector3(-5.926,1.817,-1.386),Vector3(.067,.124,.067))
	bulb("Amber",Vector3(-5.739,1.671,-1.509),Color("f39256"),1.404,3.036)

func _gallery() -> void:
	group("Portraits",U*H)
	for s:float in [-1.,1.]:
		face(54,Vector3(s*4.942,.012,-11.456),R*4.194,-F*1.719,W,0.)
		face(54,Vector3(s*1.989,.012,-6.635),R*1.332,-F*5.277,W,0.)
		photo(Vector3(1.901*s,1.934,-9.377),1.056,.902,PI,true,0 if s<0 else 1)
		photo(Vector3(3.09*s,1.804,-13.268),.873,.764,T*s,true,3 if s<0 else 2)
		photo(Vector3(6.609*s,1.841,-5.781),.683,.733,-T*s,false,2)
		# Splayed pilasters frame a wall of books. The middle bay slides clear.
		bookcase(Vector3(1.941*s,0,-13.244),0.,1.864,false)
		solid(Vector3(1.952*s,1.242,-13.756),Vector3(1.891,2.484,.701))
		box(67,Vector3(1.947*s,2.543,-13.754),Vector3(1.89,.112,.731))
		box(19,Vector3(1.007*s,1.233,-12.994),Vector3(.057,2.498,.059),TARNISH)
		_lantern(Vector3(1.969*s,2.695,-13.202),0,true,1.26)
		_lantern(Vector3(6.569*s,1.943,-13.041),-T*s,false,1.58)
		_lantern(Vector3(3.091*s,1.822,-1.095),T*s)
		if s<0:
			window(Vector3(4.93*s,1.739,-9.375),PI,.0+1.14,1.37,false)
		for j in 3:
			var centre := Vector3(3.502*s+.411*s*j,1.605+j*.157,-14.058)
			photo(centre,.319,.51,0.,j==1,(j+(1 if s<0 else 0))%4)
		var pos := Vector3(1.213*s,1.977,-.432)
		photo(pos,1.641,1.494,PI,true,3 if s<0 else 1)
		var bounce := bulb("Blue",Vector3(s*4.631,2.361,-12.33),Color("89aac1"),.986,5.56)
		bounce.light_volumetric_fog_energy = .14
		bounce.light_specular = .165
	face(54,Vector3(0,.019,-11.74),R*2.706,-F*3.216,W,0.)
	face(54,Vector3(0,.019,-1.953),R*5.45,-F*1.426,W,0.)
	spot("ReadingLamp",Vector3(.51,2.98,-11.09),Vector3(-.078,1.45,-13.823),Color("ecb677"),2.317,4.551,27.,true)
	_lantern(Vector3(0,1.815,-.416),PI,false,1.35)
	mist("Veil",Vector3(0,1.457,-11.492),Vector3(8.775,3.011,4.369),.034)
	web(Vector3(2.669,2.897,-10.958),1.438,.94,-T)
	web(Vector3(-1.671,2.912,-2.221),1.866,.932,-.781)
	# A recessed brass guide connects the two uprights. The sun and the
	# entire wooden panel slide into a protected channel behind the books.
	box(19,Vector3(0,.016,-13.886),Vector3(2.11,.026,.069),TARNISH)
	box(67,Vector3(0,2.687,-13.861),Vector3(2.29,.283,.497))
	box(19,Vector3(0,2.595,-13.602),Vector3(2.143,.049,.044),TARNISH)
	for s:float in [-1.,1.]:
		box(63,Vector3(1.004*s,1.249,-13.48),Vector3(.074,2.507,.068))
	# At the join a brass sun echoes the seal on Helena's book.
	group("SecretShelves",Vector3(0,H,-13.856))
	bookcase(O,0.,1.917,false)
	box(67,U*1.374+F*.242,Vector3(.377,.508,.052),VINE)
	emblem(U*1.386+F*.28,.162,0.)
	hit("archive",U*1.39+F*.286,Vector3(1.527,1.454,.466),2.513)
	bulb("Aureole",Vector3(.036,1.543,.447),Color("ffd781"),.279,1.457)
	group("ReturnPanel",Vector3(4.54,H,-15.573),-T)
	_hidden_leaf(1.64,"cases_exit",VINE)

func _hidden_leaf(width:float,key:String,col:Color) -> void:
	block(67,U*1.232,Vector3(width,2.48,.113),col)
	for s:float in [-1.,1.]:
		for t:float in [-1.,1.]:
			panel(U*1.256+R*width*.236*s+F*t*.071,width*.389,2.23,63,col)
		var knob_at := U*1.14+F*s*.138+R*.442
		knob(knob_at,.047)
		if s>0:
			box(19,U*1.543+F*.155,Vector3(.424,.142,.041))
			text("SAÍDA",U*1.543+F*.181,.074,INK,0.,0.,DISPLAY)
			bulb("Exit",U*1.718+F*.368,Color("94f2dc"),.94,2.42)
	hit(key,U*1.267,Vector3(width,2.295,.563))

func _piano() -> void:
	group("MusicRoom",U*H)
	window(Vector3(-9.77,1.756,-6.492),PI,2.758,1.982)
	face(54,Vector3(-9.648,.012,-10.32),R*3.428,-F*4.886,W,0.)
	# Upright piano with two octaves of chipped ivory and raised accidentals.
	push(Vector3(-11.967,0,-9.138),T)
	block(67,Vector3(0,.769,-.131),Vector3(2.32,1.534,.591),BLACKENED)
	box(63,Vector3(0,1.544,-.112),Vector3(2.449,.096,.743),BLACKENED)
	panel(Vector3(0,1.221,.198),2.122,.481,63,MAHOGANY)
	box(1,Vector3(0,.877,.398),Vector3(2.313,.132,.593))
	solid(Vector3(0,.671,.475),Vector3(2.316,.582,.476))
	for i in 43:
		var p := R*(i-21)*.049+U*.971+F*.42
		push(p,0,rand(-.031,.043) if i%5==0 else 0.)
		box(42,O,Vector3(.047,.054,.372),PALE if i%7 else Color("c5ac91"))
		if i%7 in [0,1,3,4,5] and i<42:
			box(18,Vector3(.025,.045,-.067),Vector3(.031,.061,.241))
		pop()
	for s:float in [-1.,1.]:
		box(63,Vector3(s*1.119,.961,.42),Vector3(.079,.187,.47))
		tube(63,Vector3(s*1.086,.024,.592),Vector3(s*1.086,.876,.472),.041,.067)
		box(19,Vector3(s*.116,.088,.328),Vector3(.055,.069,.335),TARNISH)
	for i in 2:
		var page := R*(i*2-1)*.157+U*1.25+F*.291
		push(page,(i*2-1)*.058,-.189)
		box(36,O,Vector3(.301,.411,.012),LINEN)
		for j in 6:
			for k in 5:
				box(1,U*(.147-j*.053-k*.006)+F*.009,Vector3(.252,.001,.001))
		pop()
	emblem(Vector3(0,1.407,.306),.068,0.)
	pop()
	table(Vector3(-10.549,0,-9.135),.574,1.11,.521,67)
	box(75,Vector3(-10.552,.572,-9.135),Vector3(.61,.129,1.111),VELVET)
	var base := Vector3(-11.878,1.599,-9.812)
	orb(19,base+U*.111,Vector3(.069,.127,.065),TARNISH)
	for j in 3:
		drum(36,Vector3(-11.91,1.696,-8.509+j*.119),.041,.197+j*.037)
		orb(68,Vector3(-11.909,1.825+j*.018,-8.509+j*.119),Vector3(.009,.032,.012))
	_lantern(Vector3(-12.585,2.192,-9.631),T)
	_lantern(Vector3(-7.011,1.927,-9.732),-T,false)
	# The brass horn turns up towards the player. Interacting spins the
	# wax disc, waking the wire that releases the library counterweight.
	var top := Vector3(-8.283,.911,-7.047)
	table(top-U*.911,1.419,.894,.911)
	push(top,PI)
	box(63,U*.108,Vector3(.682,.216,.572))
	box(19,U*.214,Vector3(.653,.028,.546),TARNISH)
	drum(17,U*.237,.233,.036,BLACKENED,32)
	for j in 15:
		var turn := j/14.
		var here := Vector3(-.274,-.062,.035)+U*(.261+turn*turn*.35)
		here += R*(turn*.23)+U*turn*.25+F*(turn*turn*turn*.31)
		var next := here+Vector3(.017,.029+turn*.029,.009+turn*turn*.059)
		tube(19,here,next,.033+.169*turn*turn*turn,.041+.177*pow(turn+.04,3.),TARNISH,18,false)
		if j==14:
			tube(18,next,next+Vector3(.001,.003,.004),.207,-1.,BLACKENED,18)
			orb(68,next+Vector3(.001,.006,.008),Vector3(.031,.031,.031))
	tube(19,Vector3(.261,.22,-.213),Vector3(.235,.312,-.184),.014)
	tube(19,Vector3(.235,.312,-.184),Vector3(.137,.284,.061),.018)
	orb(19,Vector3(.137,.284,.061),Vector3(.035,.026,.022))
	hit("aria",U*.383,Vector3(1.025,1.084,.909))
	bulb("Voice",U*.887+F*.56,Color("f2ad63"),1.581,2.579)
	pop()
	group("Record",top+U*(H+.267))
	drum(18,O,.224,.017,BLACKENED,38)
	for r:float in [.216,.21,.196,.183,.168,.147,.118,.102]:
		ring(17,U*.011,r,.0017,INDIGO,28)
	drum(7,U*.011,.061,.011,RUST,24)
	orb(20,U*.018,Vector3.ONE*.016)
	box(19,U*.019+R*.029,Vector3(.031,.005,.012))

func _studio() -> void:
	group("NeedleRoom",U*H)
	window(Vector3(8.299,1.739,-6.492),PI,1.561,1.991,false)
	window(Vector3(11.066,1.695,-6.537),PI,1.89,1.964,false)
	_lantern(Vector3(9.729,1.864,-10.053),-T)
	_lantern(Vector3(11.491,1.853,-16.83),0.,false)
	face(54,Vector3(8.382,.011,-10.727),R*1.762,-F*6.211,W,0.)
	# Thread reels suspended on the east wall, sight line from the gallery.
	for j in 7:
		for i in 4:
			var p := Vector3(9.711,.736+i*.29,-12.871+j*.278)
			tube(63,p+R*.115,p-R*.181,.029)
			tube(26,p+R*.046,p-R*.117,.088,-1.,[VELVET,BLUE,GOLD,VINE][(i+j)%4])
			tube(20,p-R*.119,p-R*.151,.103)
	var point := Vector3(10.678,.935,-16.296)
	table(point-U*.935,2.346,.916,.935)
	# Treadle and flywheel with the original small brass pulley.
	push(point)
	box(18,U*.049,Vector3(.993,.086,.472),BLACKENED)
	box(19,U*.101,Vector3(.761,.012,.373))
	box(17,Vector3(.297,.393,0),Vector3(.208,.577,.211))
	tube(18,Vector3(.311,.61,0),Vector3(-.328,.61,0),.123,.082)
	tube(17,Vector3(-.333,.333,0),Vector3(-.333,.668,0),.067,.082)
	tube(19,Vector3(-.333,.12,0),Vector3(-.333,.385,0),.007)
	box(26,Vector3(-.239,.121,.091),Vector3(.465,.021,.506),VELVET)
	box(26,Vector3(-.239,-.092,.429),Vector3(.469,.466,.019),VELVET)
	tube(19,Vector3(.297,.607,.117),Vector3(.576,.607,.122),.028)
	orb(19,Vector3(.291,.461,.109),Vector3(.064,.098,.027))
	for s:float in [-1.,1.]:
		box(18,Vector3(s*.756,-.481,0),Vector3(.134,.867,.396))
		for i in 7:
			tube(17,Vector3(-.724+i*.235,-.652,-.114),Vector3(-.724+i*.235,-.652,.148),.016)
		tube(17,Vector3(-.744,-.652,s*.149),Vector3(.744,-.652,s*.149),.026)
		drum(19,Vector3(.847*s,.166,.084),.086,.202,TARNISH)
		drum(26,Vector3(.847*s,.174,.084),.082,.171,VELVET if s>0. else VINE)
	pop()
	bulb("Thread",point+U*1.196+F*.449,Color("ffd699"),2.33,3.245,true)
	group("Pulley",point+U*(H+.607)+F*.177+R*.568)
	for r:float in [.196,.16,.053]:
		ring(19,O,r,.018,GOLD,26,true)
	for i in 6:
		tube(20,O,R*.175*cos(TAU*i/6.)+U*.175*sin(TAU*i/6.),.017)
	orb(68,F*.024,Vector3.ONE*.023)
	hit("bobbin",F*.047,Vector3(.715,.715,.586))

func _hidden() -> void:
	group("Archive",U*H)
	for k in 4:
		var pt := Vector3(-3.864+k*1.293,0.,-16.583)
		block(67,pt+U*1.287,Vector3(1.283,2.572,.628),VERDIGRIS)
		for i in 3:
			for j in 8:
				var file := pt+Vector3((i-1)*.405,.212+j*.312,.326)
				panel(file,.394,.301,1,MAHOGANY,.024)
				box(19,file+U*.021+F*.023,Vector3(.252,.105,.022),TARNISH)
				box(36,file+U*.023+F*.037,Vector3(.219,.064,.008),PALE)
				box(17,file-U*.058+F*.059,Vector3(.161,.034,.044))
				if j%3==0:
					text("%03d"%[24*k+i*8+j],file+U*.026+F*.048,.044,INK)
	var p := Vector3(-3.804,.871,-15.426)
	table(p-U*.871,.904,1.369,.871)
	book_stack(p-F*.494,3)
	_lantern(Vector3(-4.329,2.168,-15.517),T)
	emblem(Vector3(-4.324,1.513,-15.471),.369,T)
	_lantern(Vector3(2.017,1.808,-16.809),0.,false)
	photo(Vector3(2.58,1.737,-16.824),.821,.676,0.,true,2)
	photo(Vector3(3.491,1.735,-16.824),.882,.693,0.,true,3)
	chain(Vector3(-4.266,2.917,-14.678),Vector3(-1.654,2.754,-15.633),.371)
	mist("Dust",Vector3(-1.194,1.526,-15.561),Vector3(5.739,2.761,2.57),.036)
	group("Braid",p+U*(H+.056))
	for i in 8:
		ring(37,U*i*.039,.287-i*.009,.022,Color("c56c42"),24)
	tube(37,R*.223+U*.264,R*.364+U*.009,.022,-1.,RUST)
	orb(68,R*.358+U*.036,Vector3.ONE*.026)
	hit("braid",U*.173,Vector3(.793,.717,.766))
	# The twin sun doors retract behind a fixed coat rack, out of the path
	# of the player. Its backing is deep enough for both brass handles.
	group("CloakRack",Vector3(-8.122,H,-12.741))
	solid(Vector3(0,1.246,-.237),Vector3(2.161,2.492,.857))
	box(67,U*1.241,Vector3(2.184,2.482,.107),INDIGO)
	box(63,U*2.558-F*.253,Vector3(2.224,.11,.793))
	box(63,U*.224+F*.061,Vector3(2.169,.448,.321))
	for side:float in [-1.,1.]:
		panel(Vector3(side*.521,.236,.237),.964,.34,67,VERDIGRIS)
		box(63,Vector3(side*1.028,1.324,.081),Vector3(.119,2.418,.167))
		for tier in 2:
			var hook := Vector3(side*(.248+.453*tier),1.772,.063)
			orb(19,hook,Vector3(.067,.107,.041),TARNISH)
			tube(19,hook-U*.041,hook-U*.091+F*.117,.016)
			tube(19,hook-U*.091+F*.117,hook-U*.009+F*.146,.017)
			orb(19,hook-U*.009+F*.146,Vector3.ONE*.026,TARNISH)
			if tier==0:
				ring(19,hook-U*.139+F*.105,.047,.009,TARNISH,12,true)
				tube(19,hook-U*.19+F*.11,hook-U*.314+F*.11,.014)
				box(19,hook-U*.291+F*.107+R*.019,Vector3(.037,.032,.017))
	box(20,U*1.995+F*.062,Vector3(1.971,.056,.042))
	box(75,U*.502+F*.114,Vector3(2.086,.113,.361),VELVET)
	box(19,Vector3(-2.174,.013,-.488),Vector3(2.133,.022,.063),TARNISH)
	group("FalseWardrobe",Vector3(-10.296,H,-13.227))
	block(67,U*1.251,Vector3(2.069,2.503,.387),INDIGO)
	for side:float in [-1.,1.]:
		var door := R*.491*side+U*1.264+F*.211
		panel(door,.941,2.348,63,VINE)
		panel(door-U*.611+F*.046,.776,.816,67,VINE)
		panel(door+U*.428+F*.046,.776,1.129,67,VERDIGRIS)
		knob(door-R*.33*side+F*.092,.043)
		emblem(door+F*.147+U*.467,.284,0.)
	box(67,U*2.488,Vector3(2.178,.127,.537))
	bulb("Small",Vector3(.016,1.812,.69),Color("ffa770"),.54,2.348)
	hit("emulsion",Vector3(0,1.489,.336),Vector3(1.773,2.066,.541))
	group("PlateExit",Vector3(-6.814,H,-15.412),-T)
	_hidden_leaf(1.869,"red_exit",RUST)
	group("Plates",U*H)
	_lantern(Vector3(-12.543,1.928,-11.863),T,false)
	# Enlarger, developer baths and a line of portraits, under red inspection light.
	var desk := Vector3(-10.343,.942,-16.248)
	table(desk-U*.942,3.69,1.046,.942)
	for j in 2:
		var tray := desk+R*(.278+j*.972)
		box(42,tray+U*.034,Vector3(.924,.074,.794),LINEN)
		box(22,tray+U*.084,Vector3(.819,.051,.714),INDIGO)
		for s:float in [-1.,1.]:
			box(42,tray+U*.117+R*.436*s,Vector3(.046,.154,.749))
			box(42,tray+U*.117+F*.379*s,Vector3(.854,.154,.042))
		face(77,tray+U*.112,R*.549,-F*.391,LINEN,0.)
	for j in 6:
		can(Vector3(-12.023+j*.234,.943,-16.606),.263,.091,VERDIGRIS if j%2 else LINEN)
	var post := desk-R*1.032
	box(63,post+U*.051,Vector3(1.088,.111,.631))
	tube(17,post-F*.196,post+U*1.409-F*.196,.054)
	box(17,post+U*1.293,Vector3(.413,.263,.751))
	drum(18,post+U*1.018+F*.215,.196,.411,BLACKENED,18)
	drum(19,post+U*.736+F*.215,.131,.141,TARNISH,18)
	drum(69,post+U*.652+F*.215,.096,.034)
	spot("Enlarger",post+U*.642+F*.217,post+F*.209,Color("ff9c65"),1.124,1.642,33.)
	var wire := Vector3(-12.466,2.357,-16.58)
	tube(17,wire,wire+R*5.276,.009)
	for j in 6:
		var pt := wire+R*(2.137+j*.477)
		photo(pt-U*.244,.389,.413,0.,j%2==1,(3+j)%4)
		box(0,pt-U*.05+F*.061,Vector3(.027,.138,.058))
	var lamp := Vector3(-9.956,2.712,-15.323)
	tube(17,lamp,lamp+U*.452,.014)
	drum(18,lamp,.344,.263,W,16,.088)
	orb(69,lamp-U*.146,Vector3(.126,.198,.126))
	bulb("RedLamp",lamp-U*.376,Color("ff4424"),2.67,5.221,true)
	mist("Smoke",Vector3(-10.596,1.665,-15.092),Vector3(4.698,2.758,2.665),.055)
	group("Handle",post+U*(H+.326)+F*.181)
	tube(19,-F*.341,F*.087,.039)
	tube(19,F*.087,F*.088+R*.301,.037)
	tube(63,R*.301+F*.089,R*.301+F*.32,.049,-1.,MAHOGANY)
	orb(68,F*.104,Vector3.ONE*.049)
	hit("handle",Vector3(.146,.082,.153),Vector3(.926,.786,.687),2.652)
