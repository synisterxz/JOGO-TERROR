extends "res://tools/Props.gd"
const Plan = preload("res://scripts/SitePlan.gd")
const OXIDE := Color("a9452d")
const PAINT := Color("465b5b")

func bake() -> void:
	begin("Roadside")
	props()
	arrival()
	guardhouse()
	postal_route()
	garage()
	grid()
	landmarks()
	wayside()
	finish("res://scenes/Roadside.tscn")

func wheel(p: Vector3,size: float,side: float) -> void:
	push(p,0.,0.,-T*side)
	var h := size*.59
	drum(23,O,size,h,W,24)
	for i in 26:
		push(O,i*TAU/26.)
		box(18,F*size,Vector3(size*.17,h*.83,size*.019),INK)
		pop()
	drum(18,U*h*.49,size*.891,h*.17,W,24)
	drum(48,U*h*.61,size*.64,h*.14,W,24)
	drum(28,U*h*.693,size*.49,h*.04,W,24)
	orb(61,U*h*.714,Vector3(.31,.126,.31)*size,W,12,6)
	for i in 6:
		drum(48,R.rotated(U,i*TAU/6)*size*.407+U*h*.73,.016,.018,W,6)
	pop()

func arrival() -> void:
	group("Car",Plan.point("radio"))
	solid(U*.729,Vector3(1.896,1.458,4.76))
	box(18,U*.33,Vector3(1.784,.218,4.31))
	var profile := [
		[-2.405,.433,.796,.854],[-2.292,.37,.849,.95],[-1.018,.393,.955,.966],
		[1.988,.403,1.015,.97],[2.345,.507,.94,.903]]
	for i in profile.size()-1:
		var a: Array = profile[i]
		var b: Array = profile[i+1]
		var p := Vector3(a[3]-.04,a[2],a[0])
		var q := Vector3(b[3]-.04,b[2],b[0])
		quad(73,-p*Vector3(1,-1,-1),-q*Vector3(1,-1,-1),q,p,PAINT)
		for s: float in [-1.,1.]:
			var k := Vector3(s,1,1)
			var l := Vector3(a[3],a[1],a[0])*k
			var r := Vector3(b[3],b[1],b[0])*k
			var u := p*k+R*s*.04-U*.075
			var v := q*k+R*s*.04-U*.075
			if s>0:
				quad(73,l,u,v,r,PAINT)
				quad(73,u,p*k,q*k,v,PAINT)
			else:
				quad(73,r,v,u,l,PAINT)
				quad(73,v,q*k,p*k,u,PAINT)
			beam(48,u-U*.107+R*s*.01,v-U*.107+R*s*.01,.022,.019)
			beam(18,l+U*.077,r+U*.077,.073,.049)
	face(73,Vector3(0,.714,-2.405),-R*1.735,U*.454,PAINT)
	face(73,Vector3(0,.709,2.345),R*1.82,U*.476,PAINT)
	for s: float in [-1.,1.]:
		wheel(Vector3(.934*s,.327,-1.57),.329,s)
		wheel(Vector3(.938*s,.327,1.52),.329,s)
		for z: float in [-1.57,1.52]:
			for j in 12:
				var a := Vector3(s*.976,.33,z)
				beam(48,a+F.rotated(R,-j*PI/12)*.391,a+F.rotated(R,-(j+1)*PI/12)*.391,.025,.028)
		for z: float in [-.906,.175,1.096]:
			beam(23,Vector3(.972*s,.45,z),Vector3(.969*s,.96,z),.012,.012)
		for z: float in [-.046,.904]:
			box(48,Vector3(.994*s,.813,z),Vector3(.04,.036,.17))
		var cabin := [Vector3(.883*s,.973,-.978),Vector3(.731*s,1.483,-.362),
			Vector3(.738*s,1.51,1.624),Vector3(.88*s,1.,2.12)]
		if s<0:
			quad(74,cabin[0],cabin[3],cabin[2],cabin[1])
		else:
			quad(74,cabin[0],cabin[1],cabin[2],cabin[3])
		for j in 4:
			beam(73,cabin[j],cabin[(j+1)%4],.084,.062,PAINT)
			beam(48,cabin[j]+R*s*.027,cabin[(j+1)%4]+R*s*.027,.018,.022)
		for z: float in [.186,1.113]:
			beam(18,Vector3(.889*s,.98,z),Vector3(.739*s,1.512,z+.046),.063,.055)
		beam(48,Vector3(s*.629,1.58,-.197),Vector3(s*.629,1.59,1.48),.026,.042)
		for z: float in [-.19,.68,1.45]:
			box(17,Vector3(s*.629,1.55,z),Vector3(.079,.087,.062))
		beam(18,Vector3(.89*s,1.,-.675),Vector3(1.09*s,1.067,-.706),.031,.042)
		orb(73,Vector3(1.08*s,1.098,-.72),Vector3(.129,.095,.061),PAINT)
		orb(61,Vector3(1.08*s,1.098,-.689),Vector3(.107,.073,.034))
		for z: float in [-.18,1.21]:
			box(75,Vector3(.423*s,.621,z),Vector3(.68,.14,.62),DARK)
			box(75,Vector3(.423*s,.866,z+.267),Vector3(.627,.51,.133),DARK)
			orb(75,Vector3(.423*s,1.146,z+.292),Vector3(.187,.123,.086),DARK)
		for z: float in [-2.396,2.336]:
			box(48,Vector3(0,.437,z),Vector3(1.952,.131,.157))
			box(18,Vector3(.521*s,.48,z),Vector3(.128,.24,.196))
		box(18,Vector3(.657*s,.668,-2.44),Vector3(.49,.26,.069))
		box(69,Vector3(.648*s,.757,2.357),Vector3(.394,.113,.032))
		box(45,Vector3(.687*s,.639,2.357),Vector3(.311,.071,.026))
		for x: float in [.548,.771]:
			tube(48,Vector3(s*x,.67,-2.453),Vector3(s*x,.67,-2.491),.106,-1,W,16)
			tube(68,Vector3(s*x,.67,-2.493),Vector3(s*x,.67,-2.515),.085,-1,W,16)
		spot("Left" if s<0 else "Right",Vector3(s*.649,.67,-2.54),Vector3(s*.978,.29,-12.34),Color("ffe0a2"),21.,21.,24.,true)
		bulb("Brake",Vector3(s*.714,.7,2.452),Color("ff4017"),.59,1.53)
	quad(74,Vector3(.884,.96,-.99),Vector3(-.884,.96,-.99),Vector3(-.731,1.48,-.362),Vector3(.731,1.48,-.362))
	quad(74,Vector3(-.869,1.,2.119),Vector3(.869,1.,2.119),Vector3(.738,1.51,1.624),Vector3(-.738,1.51,1.624))
	box(73,Vector3(0,1.499,.637),Vector3(1.532,.064,2.11),PAINT)
	box(18,Vector3(0,.878,-.791),Vector3(1.748,.23,.343))
	for i in 14:
		box(48,Vector3(i*.064-.42,.652,-2.433),Vector3(.017,.212,.029))
	for i in [-1.,1.]:
		push(Vector3(0,.532,2.39*i),PI if i<0 else 0.)
		box(36,O,Vector3(.395,.12,.012))
		text("BXL  0214",F*.008,.054)
		pop()
	ring(18,Vector3(-.426,.991,-.586),.162,.021,W,14,true)
	beam(18,Vector3(-.704,.96,-1.02),Vector3(-.226,1.102,-.865),.013,.025)
	tube(17,Vector3(-.8,.906,-1.41),Vector3(-.8,1.896,-1.32),.006,.002)
	cassette(Vector3(-.318,.958,-1.26),-.11)
	tube(69,Vector3(-.236,.914,-.711),Vector3(-.236,.955,-.711),.02)
	bulb("RadioLED",Vector3(-.416,1.09,-.53),Color("f49b42"),.51,1.146)
	hit("radio",Vector3(0,.885,-.42),Vector3(2.25,1.39,2.34),3.)
	hit("trunk",Vector3(0,.818,2.07),Vector3(1.97,.95,.98))
	group("Fallen",Vector3(4.7,0,124.86))
	# The old tree took the wire with it. Keep the left shoulder walkable.
	var a := Vector3(-6.79,.722,.32)
	var b := Vector3(6.67,.402,-.16)
	tube(11,a,b,.773,.359,W,16)
	tube(0,a-R*.006,a-R*.026,.644,-1,W,16)
	tube(11,b-R*.115,b+R*4.9-U*.274,.375,.102,W,9)
	solid(Vector3(-.06,.674,.08),Vector3(13.72,1.427,1.37))
	solid(Vector3(8.97,.302,-.16),Vector3(4.57,.703,.623))
	var debris := RandomNumberGenerator.new()
	debris.seed = 51103
	orb(10,a+R*.401-U*.559,Vector3(.93,.702,1.201),Color("655039"),11,6)
	for i in 8:
		var v := R.rotated(F,i*TAU/8.)*.727+F*(.832 if i%2 else -.779)
		var fork := a+R*.356+v
		var tip := fork+v*.391+R*debris.randf_range(-.39,.54)
		if i==1 or i==2:
			tip.x += .482
			tip.y -= .231
		else:
			tip.y = -.188
		tube(11,a+R*.477,fork,.196,.112,W,7)
		tube(11,fork-v*.046,tip,.129,.037,W,6)
	for i in 9:
		var t := .41+i*.069
		var v := a.lerp(b,t)
		var side := -1. if i%2==0 else 1.
		var q := v+Vector3(.62,debris.randf_range(.26,.85),side*debris.randf_range(.49,.99))
		var tip := q+Vector3(debris.randf_range(.63,1.22),debris.randf_range(.19,.86),side*.516)
		tube(11,v,q,.166,.079,W,7)
		tube(11,q-(q-v)*.08,tip,.091,.026,W,6)
		if i%3==0:
			tube(1,tip,tip+(tip-q)*.045,.026,.018,W,5)
			continue
		var leaf_axis := (tip-q)*1.32
		var width := leaf_axis.cross(U).normalized()*1.38
		face(34,q+leaf_axis*.46,width,leaf_axis,Color("cbb589"),0.)
		var fork := q.lerp(tip,.29)
		var end := fork+Vector3(.499,.76,-side*.41)
		tube(11,fork,end,.048,.011,W,5)
		face(35,fork+(end-fork)*.67,-width*.923,(end-fork)*1.46,Color("bfc5a8"),0.)
	hit("tree",Vector3(0,.881,.68),Vector3(12.,1.427,1.038))
	group("RouteSigns")
	road_sign("SANTA MÔNICA",Vector3(-.18,0,129.18),2.7,.27)
	road_sign("BOSQUE SUL",Vector3(2.84,0,117.2),2.2,-.3)
	road_sign("GUARITA",Vector3(-6.08,0.,83.59),1.86,.24)
	road_sign("GALPÃO   •   L",Vector3(2.,0.,52.4),2.36,-.26)
	road_sign("POÇO   •   O",Vector3(-6.,0.,54.5),2.15,.34)
	road_sign("ENTRADA",Vector3(-5.2,0.,60.43),2.12,PI)
	for i in 6:
		var p := Vector3(10.3,0,134.-16*i)
		var q := p-F*16.
		var h := 1.65 if i==1 else 5.36
		var y := 1.65 if i==0 else 5.36
		tube(2,p,p+U*h,.16,.106)
		solid(p+U*h*.5,Vector3(.23,h,.23))
		box(1,p+U*(h-.13),Vector3(2.38,.116,.12))
		for s: float in [-1.,0.,1.]:
			var cable := p+U*h+R*s
			drum(42,cable,.079,.115,W,10)
			if i<5:
				chain(cable,q+R*s+U*y,1.89 if i==0 or i==1 else 1.17,18,.016)
			if i==5:
				chain(cable,Vector3(2.81+s*.18,4.97,54.3),.96,18,.016)
	mist("RainAndLight",Vector3(5,.48,129),Vector3(14,2.59,16),.035)

func guardhouse() -> void:
	group("Lodge",Plan.point("book"))
	block(14,U*.001,Vector3(4.27,.102,4.16))
	block(10,Vector3(0,1.419,-1.96),Vector3(4.15,2.85,.161))
	block(6,Vector3(-1.986,1.419,0),Vector3(.159,2.85,3.94))
	for s: float in [-1.,1.]:
		for t: float in [-1.,1.]:
			box(2,Vector3(1.97*s,1.426,1.943*t),Vector3(.179,2.882,.167))
		block(6,Vector3(1.36*s,.567,1.952),Vector3(1.306,1.219,.14))
		box(2,Vector3(1.36*s,1.16,1.968),Vector3(1.31,.104,.239))
		for k in 3:
			box(4,Vector3((.732+.57*k)*s,1.895,1.951),Vector3(.068,1.54,.091))
		box(74,Vector3(1.386*s,1.854,1.941),Vector3(1.27,1.22,.025))
	block(6,Vector3(2.,.551,0),Vector3(.127,1.196,3.928))
	box(1,Vector3(2.,1.15,0),Vector3(.24,.115,3.91))
	for i in 4:
		box(3,Vector3(1.984,1.96,-1.42+i*.972),Vector3(.063,1.849,.093))
	box(74,Vector3(1.986,1.865,0),Vector3(.027,1.308,3.879))
	box(2,Vector3(0,2.674,1.96),Vector3(4.155,.498,.163))
	road_sign("SÍTIO    /    PORTARIA  01",Vector3(0,2.634,2.006),2.99,0,false)
	box(2,Vector3(0,2.854,0),Vector3(4.41,.146,4.47))
	for i in 25:
		push(Vector3(i*.183-2.2,2.98,0),0,.054,(.125 if i%2 else -.125))
		box(17,O,Vector3(.211,.061,4.71))
		pop()
	table(Vector3(.05,.059,-1.16),2.82,.883,.887,2)
	diary(Vector3(.036,.948,-1.008),"book",-.166)
	papers(Vector3(-.773,.948,-1.183),5,.17)
	enamel_cup(Vector3(.744,.948,-.948),GREEN)
	book_stack(Vector3(.996,.948,-1.401),6)
	chair(Vector3(-1.39,.052,-.19),-2.134)
	photo(Vector3(-1.878,1.614,-.64),.62,.482,T,true)
	web(Vector3(1.476,2.29,-1.842),.892,.922)
	road_sign("VILA • 93,7 FM",Vector3(-.854,1.708,-1.86),1.77,0,false)
	for i in 3:
		box(1,Vector3(1.521,.77+i*.387,-1.884),Vector3(.685,.03,.275))
		for j in 3:
			papers(Vector3(1.326+j*.167,.806+i*.387,-1.844),2,.06)
	chain(Vector3(.32,2.762,-1.392),Vector3(-.37,2.051,-1.138),.214)
	drum(17,Vector3(-.37,2.041,-1.138),.187,.119,W,12,.064)
	orb(68,Vector3(-.37,1.936,-1.138),Vector3(.055,.08,.055))
	bulb("Emergency",Vector3(-.37,1.816,-1.138),Color("ffb45a"),2.65,4.656,true)
	bulb("Porch",Vector3(0,2.149,2.251),Color("ddac78"),.84,4.37)
	group("LodgeDoor",Plan.point("book")+Vector3(-.672,.04,1.982),1.19)
	panel(Vector3(.653,1.178,0),1.288,2.36,6)
	knob(Vector3(1.16,1.05,.047),.043)
	solid(Vector3(.65,1.18,0),Vector3(1.291,2.359,.079))
	group("LodgeMarker",Plan.point("book"))
	mist("LodgeFog",Vector3(0,1.,.1),Vector3(4.1,2.67,4.),.021)

func postal_box(id: String,p: Vector3, number: String) -> void:
	push(p)
	block(2,U*.578,Vector3(.14,1.156,.134))
	block(6,U*1.243,Vector3(.668,.712,.428))
	box(17,U*1.632,Vector3(.81,.054,.514))
	panel(Vector3(0,1.261,.242),.586,.562,28)
	box(23,Vector3(0,1.373,.275),Vector3(.43,.044,.031))
	text(number,Vector3(0,1.194,.281),.082,CREAM)
	knob(Vector3(.189,1.104,.301))
	# The mechanic's three courier lockers have a small tray on the right.
	box(2,Vector3(.434,1.022,.034),Vector3(.554,.044,.431))
	beam(18,Vector3(.294,.949,.053),Vector3(.613,1.005,.053),.047,.049)
	box(19,Vector3(.555,1.053,.247),Vector3(.319,.037,.025))
	push(Vector3(.533,1.045,.067),.19)
	find_mesh(id)
	pop()
	hit(id,Vector3(.11,1.236,.171),Vector3(1.278,1.19,.687))
	drum(20,U*1.744,.113,.167,W,12,.064)
	bulb("Locator",Vector3(.21,1.97,.441),Color("eb994b"),.96,4.5)
	pop()

func shelter(w: float,d: float,h: float,roof := 16) -> void:
	for s: float in [-1.,1.]:
		for t: float in [-1.,1.]:
			block(2,Vector3(s*w*.5,h*.5,t*d*.5),Vector3(.168,h+.06,.167))
			beam(1,Vector3(s*w*.5,h-.7,t*d*.5),Vector3(s*(w*.5-.7),h,t*d*.5),.119,.09)
		box(2,Vector3(0,h,s*d*.5),Vector3(w+.234,.163,.154))
		push(Vector3(w*.257*s,h+w*.108,0),0,0,-.401*s)
		box(roof,O,Vector3(w*.585,.089,d+.759),W,1.5)
		for i in 7:
			box(1,Vector3(0,-.087,(i/6.-.5)*d),Vector3(w*.58,.081,.084))
		pop()
		box(2,Vector3(w*.5*s,h,0),Vector3(.111,.171,d+.73))
	tube(28,Vector3(0,h+w*.221,-d*.5-.42),Vector3(0,h+w*.221,d*.5+.42),.131)

func postal_route() -> void:
	group("Chapel",Plan.point("chapel"))
	block(12,U*.016,Vector3(6.33,.143,7.45))
	shelter(5.76,6.8,3.75)
	block(15,Vector3(0,1.85,-3.36),Vector3(5.88,3.81,.26))
	for s: float in [-1.,1.]:
		block(12,Vector3(2.878*s,.694,0),Vector3(.217,1.341,6.817))
		for z: float in [-1.78,0.,1.78]:
			box(4,Vector3(2.89*s,2.55,z),Vector3(.232,2.49,.212))
			box(14,Vector3(2.89*s,3.478,z),Vector3(.231,.493,1.842))
			beam(1,Vector3(2.89*s,2.836,z),Vector3(2.89*s,3.4,z+.874),.127,.163)
		for z: float in [.716,2.217]:
			block(63,Vector3(1.719*s,.56,z),Vector3(1.69,.072,.42))
			box(63,Vector3(1.719*s,.762,z+.214),Vector3(1.697,.46,.072))
			for t: float in [-1.,1.]:
				box(2,Vector3(1.72*s+t*.62,.308,z),Vector3(.119,.51,.378))
	drum(19,Vector3(0,3.379,-1.906),.372,.594,W,18,.185)
	drum(19,Vector3(0,3.062,-1.906),.46,.093,W,18,.373)
	orb(18,Vector3(0,2.95,-1.903),Vector3(.082,.121,.082))
	tube(26,Vector3(.066,3.198,-1.59),Vector3(.066,1.3,-1.59),.018)
	box(63,Vector3(0,2.11,-3.17),Vector3(.123,1.946,.115))
	box(63,Vector3(0,2.448,-3.17),Vector3(1.21,.113,.114))
	road_sign("SÃO BENTO",Vector3(0,3.367,3.57),2.12,0,false)
	postal_box("chapel",Vector3(0,.08,-1.331),"CAPELA")
	web(Vector3(2.265,2.934,-3.186),1.07,1.31)
	spot("MoonShaft",Vector3(2.22,3.349,-2.),Vector3(-.617,.8,-.984),Color("a1cdff"),5.61,6.,33.)
	group("Laundry",Plan.point("wash"))
	shelter(5.91,4.52,2.72,17)
	block(15,Vector3(0,.633,-2.25),Vector3(5.993,1.372,.238))
	for i in 3:
		var p := Vector3(i*1.138-.933,0,-1.165)
		block(14,p+U*.372,Vector3(1.083,.782,1.18))
		box(22,p+U*.81,Vector3(1.038,.018,1.161))
		for s: float in [-1.,1.]:
			box(41,p+Vector3(s*.492,.81,0),Vector3(.088,.176,1.15))
			box(41,p+Vector3(0,.81,s*.538),Vector3(1.039,.176,.079))
		tube(28,p-F*.54+U*.8,p-F*.54+U*1.44,.032)
		tube(28,p-F*.54+U*1.44,p-F*.309+U*1.44,.032)
		tube(28,p-F*.309+U*1.44,p-F*.309+U*1.38,.032)
		ring(7,p-F*.494+U*1.25,.083,.014,W,9,true)
	chain(Vector3(-2.91,2.48,2.15),Vector3(2.91,2.46,2.15),.37,26)
	drape(Vector3(-1.93,2.279,2.138),1.156,1.167,.07,true,Color("bfbbc3"))
	drape(Vector3(2.039,2.297,2.113),1.017,1.532,-.08,true,Color("bfa08b"))
	postal_box("wash",Vector3(.07,0,.12),"LAVAR")
	road_sign("LAVANDERIA",Vector3(3.728,0,2.12),2.26)
	group("Stop",Plan.point("stop"))
	shelter(5.3,2.68,2.79,17)
	block(6,Vector3(0,1.33,-1.36),Vector3(5.279,2.7,.133))
	block(2,Vector3(-.845,.463,-.738),Vector3(2.94,.099,.537))
	for i in 3:
		box(2,Vector3(-.845,.727+.168*i,-1.003),Vector3(2.94,.125,.066))
		box(14,Vector3(-2.02+i*1.196,.244,-.741),Vector3(.154,.455,.39))
	panel(Vector3(-.816,1.849,-1.208),1.475,.876,3)
	text("VIAÇÃO SERRA   •   LINHA 7\n06.10     08.40     11.10\n13.40     16.10     18.40",Vector3(-.816,1.846,-1.178),.093,CREAM)
	postal_box("stop",Vector3(1.653,0,-.469),"LINHA  7")
	road_sign("SANTA MÔNICA",Vector3(0,2.408,1.388),2.78,0,false)
	papers(Vector3(-1.68,.517,-.673),3,.113)
	web(Vector3(-2.057,2.125,-1.221),.869,.755)
	tube(17,Vector3(-3.91,0,1.4),Vector3(-3.91,2.7,1.4),.049)
	tube(7,Vector3(-3.91,2.36,1.4),Vector3(-3.91,2.36,1.48),.402,-1,W,22)
	text("7",Vector3(-3.91,2.36,1.5),.404,CREAM)

func garage() -> void:
	group("Tools",Plan.point("shed"))
	for i in 7:
		var pos := Vector3(-1.38+i*.461,1.77,-1.723)
		tube(2,pos,pos+U*.449,.022)
		box(17,pos+U*.439,Vector3(.184,.069,.065))
		tube(17,pos+U*.257-F*.045,pos+U*.257+F*.048,.011)
	for i in 4:
		can(Vector3(-1.441+i*.148,1.075,-.83),.24,.061,[OXIDE,CREAM,GREEN,Color.WHITE_SMOKE][i])
	crate(Vector3(-1.95,.086,-1.73),.715,.17)
	crate(Vector3(1.914,.081,-1.846),.756,-.138)
	crate(Vector3(1.94,.735,-1.83),.595,.238)
	diary(Vector3(1.004,1.081,-.586),"schematic",.123)
	for z: float in [-.7,.26,1.22]:
		tube(28,Vector3(2.51,1.52,z),Vector3(2.278,1.52,z),.017)
		for i in 4:
			push(Vector3(2.436-i*.041,1.209,z),-T)
			ring(18,O,.336,.024,W,17,true)
			pop()
	web(Vector3(-1.841,2.42,-2.34),1.299,1.303)
	mist("Workshop",Vector3(0,1.41,0),Vector3(5.18,2.772,4.91),.041)
	spot("Cracks",Vector3(-1.71,2.394,2.211),Vector3(-.53,.846,-.23),Color("639ac0"),2.38,5.,29.)
	group("Fuel",Plan.point("shed")+Vector3(1.954,.848,.659),-T)
	for i in 3:
		push(R*(i-1)*.393)
		var h := .54-i*.088
		box(73,U*h*.5,Vector3(.327,h,.212),[OXIDE,GREEN,Color("e4b059")][i])
		for s: float in [-1.,1.]:
			beam(17,Vector3(.14*s,.05,.11),Vector3(-.14*s,h-.05,.11),.019,.012)
			tube(17,Vector3(s*.081,h,0),Vector3(s*.081,h+.048,0),.017)
		tube(17,Vector3(-.081,h+.048,0),Vector3(.081,h+.048,0),.017)
		drum(18,Vector3(.121,h+.014,.038),.036,.039)
		text(["8 L","5 L","3 L"][i],Vector3(0,h*.71,.119),.049,CREAM)
		pop()
	hit("fuel",Vector3(0,.247,0),Vector3(1.288,.79,.568))
	group("Locker",Plan.point("shed")+Vector3(-2.319,1.743,-.493),T)
	box(64,O,Vector3(.816,.892,.235),W)
	panel(F*.135,.782,.852,17)
	dial(Vector3(0,.189,.16),.143)
	for i in 3:
		tube(19,Vector3(i*.14-.14,-.127,.144),Vector3(i*.14-.14,-.127,.207),.046)
	text("FUSÍVEL   20 A",Vector3(0,-.291,.17),.057,CREAM)
	hit("ceramic",F*.172,Vector3(1.,1.076,.532))
	group("Motor",Plan.point("generator"))
	block(14,U*.07,Vector3(2.47,.155,1.553))
	solid(U*.756,Vector3(1.939,1.433,1.157))
	for s: float in [-1.,1.]:
		for t: float in [-1.,1.]:
			tube(18,Vector3(.936*s,.208,.571*t),Vector3(.936*s,1.46,.571*t),.041)
			tube(18,Vector3(.936*s,.21,.571*t),Vector3(-.936*s,.21,.571*t),.043)
			tube(18,Vector3(.936*s,1.46,.571*t),Vector3(.936*s,1.46,-.571*t),.042)
		box(6,Vector3(0,.327,.526*s),Vector3(1.87,.192,.084))
		box(73,Vector3(.017,1.301,.421*s),Vector3(1.774,.219,.209),Color("cb8139"))
	box(18,U*.724,Vector3(1.484,.716,.831))
	box(7,U*1.401,Vector3(1.613,.146,.892))
	drum(17,Vector3(-.574,1.496,-.214),.084,.103)
	for i in 14:
		box(48,Vector3(-.689+.047*i,.793,.432),Vector3(.021,.543,.071))
	box(17,Vector3(.4,.796,.486),Vector3(.694,.655,.147))
	for i in 2:
		dial(Vector3(.239+i*.302,.939,.566),.117,i-.55)
		knob(Vector3(.239+i*.302,.652,.564),.047)
	tube(18,Vector3(-.992,.51,-.123),Vector3(-.992,2.009,-.123),.063)
	drum(17,Vector3(-.992,1.68,-.123),.116,.49)
	tube(18,Vector3(-.992,2.,-.123),Vector3(-1.127,2.057,-.123),.063)
	text("MENDES   •   220 V",Vector3(-.256,1.293,.531),.071,INK)
	hit("generator",Vector3(0,.886,.383),Vector3(2.044,1.316,.987))
	bulb("Pilot",Vector3(.578,.918,.617),Color("ff611e"),.64,2.83)
	for x: float in [-2.34,2.44]:
		tube(1,Vector3(x,0,3.),Vector3(x,3.92,3.),.127,.09)
		solid(Vector3(x,1.915,3.),Vector3(.222,3.83,.221))
	box(2,Vector3(0,3.71,3.),Vector3(5.22,.126,.133))
	chain(Vector3(-2.34,3.846,3.),Vector3(-8.,3.667,-.268),.617,18,.023)
	# A weatherproof inspection sheet hangs from the east post by the engine.
	push(Vector3(2.44,1.48,3.153),-.278)
	box(2,O,Vector3(.835,1.12,.08))
	face(36,F*.044,R*.732,U*.987,CREAM,0.)
	text("TESTE DE CARGA",Vector3(0,.367,.051),.064,INK)
	text("14    XI    06",Vector3(0,-.383,.051),.043,INK)
	for row in 6:
		box(18,Vector3(0,.269-.104*row,.047),Vector3(.627,.006,.004))
	for col in 4:
		box(18,Vector3(-.313+col*.208,.009,.047),Vector3(.005,.518,.005))
	for row in 5:
		for col in 3:
			var x := -.292+col*.207
			var y := .217-.104*row
			beam(18,Vector3(x,y,.05),Vector3(x+.134,y+.019,.05),.007,.004,INK)
	box(17,U*.505+F*.069,Vector3(.294,.121,.044))
	box(28,U*.617+F*.156,Vector3(1.002,.039,.504))
	hit("survey",F*.095,Vector3(.973,1.22,.251))
	pop()
	group("PowerLED",Plan.point("generator"))
	tube(70,Vector3(.408,.696,.583),Vector3(.408,.696,.597),.029)
	bulb("LED",Vector3(.408,.723,.674),Color("7ee07d"),.61,1.11)
	group("OverheadLights")
	box(2,Vector3(2.81,4.823,54.3),Vector3(.694,.112,.134))
	for i in range(-1,2):
		drum(42,Vector3(2.81+i*.18,4.928,54.3),.057,.132,W,10,.042)
	for x in [Vector3(-5.739,0,46.5),Vector3(2.81,0,54.3),Vector3(-5.579,0,59.9),Vector3(84.396,0,10.65)]:
		tube(2,x,x+U*5.24,.13,.09)
		solid(x+U*2.54,Vector3(.205,5.17,.205))
		var top: Vector3 = x+U*4.82+R*(1.31 if x.x<0 else -1.31)
		beam(1,x+U*4.82,top,.116,.119)
		tube(18,top,top-U*.44,.021)
		drum(18,top-U*.433,.309,.154,W,12,.119)
		orb(68,top-U*.602,Vector3(.091,.137,.091))
		spot("Cone",top-U*.837,top-U*4.8,Color("ffb462"),19.,10.4,44.,true)

func grid() -> void:
	for id: String in ["east","north","west"]:
		group(id.capitalize(),Plan.point(id))
		for s: float in [-1.,1.]:
			tube(1,Vector3(s*1.5,-.08,0),Vector3(s*1.5,7.9,0),.161,.11)
			solid(Vector3(s*1.5,1.64,0),Vector3(.304,3.28,.304))
			beam(18,Vector3(s*1.51,3.3,0),Vector3(-s*1.51,5.73,0),.095,.085)
			for h: float in [6.2,7.516]:
				box(2,Vector3(0,h,0),Vector3(4.66,.181,.233))
				for j in 3:
					drum(42,Vector3(s*1.963,h+.143+j*.117,0),.137,.099,W,10,.061)
				chain(Vector3(s*1.96,h+.4,0),Vector3(.673*s,2.19,-.3),.738,18,.022)
			drum(17,Vector3(.781*s,4.83,.394),.353,1.251)
			for j in 6:
				drum(18,Vector3(.781*s,4.35+.164*j,.394),.384,.035)
		block(14,U*.274,Vector3(2.35,.559,1.4))
		block(64,U*1.46,Vector3(1.896,1.836,.839))
		box(17,U*2.377,Vector3(2.094,.093,1.054))
		for i in 5:
			var x := -.663+i*.3315
			dial(Vector3(x,1.826,.45),.14,rand(-1,1))
			knob(Vector3(x,1.382,.46),.041)
			box(23,Vector3(x,1.099,.428),Vector3(.109,.175,.037))
		text("ALTA TENSÃO    •    "+{"east":"L","north":"N","west":"O"}[id],Vector3(0,.76,.429),.094,CREAM)
		hit(id,Vector3(0,1.491,.444),Vector3(1.899,1.891,.417))
		bulb("Arc",Vector3(0,2.25,.79),Color("ed762d"),1.062,5.3)
		road_sign({"east":"L • ESCOLA","west":"O • BOMBA","north":"N • CHUVA"}[id],Vector3(-2.682,0,1.),2.06,.16)
		for i in 3:
			chain(Vector3(1.971,7.932,0),Vector3(5.27+i,0.,-4.27+i),.731,18,.019)
			chain(Vector3(5.27+i,0.,-4.27+i),Vector3(4.504+i,0.,3.97+i),-.068,18,.022)


func archive(id: String, p: Vector3, title: String, index: int) -> void:
	push(p)
	crate(O,.756,0.)
	box(7,Vector3(0,.459,.384),Vector3(.419,.142,.019))
	text("SM    /    %02d"%index,Vector3(0,.46,.397),.068,CREAM)
	push(Vector3(.097,.657,.106),-.19)
	find_mesh(id)
	pop()
	papers(Vector3(-.117,.664,.097),4,.126)
	box(17,Vector3(.014,1.097,-.299),Vector3(.071,.914,.087))
	road_sign(title,Vector3(0,1.337,-.297),1.73,0.,false)
	bulb("Beacon",Vector3(0,1.09,.006),Color("ffba68"),.78,3.4)
	hit(id,Vector3(0,1.,.039),Vector3(1.25,1.349,.866))
	pop()

func landmarks() -> void:
	group("Pluviometer",Plan.point("rain"))
	for i in 5:
		var x := i*.72-1.44
		tube(17,Vector3(x,0,0),Vector3(x,1.278,0),.046)
		drum(74,Vector3(x,1.636,0),.137,.817)
		drum(48,Vector3(x,2.112,0),.141,.151,W,13,.331)
		var depth: float = [.73,.16,.42,.271,.573][i]
		drum(21,Vector3(x,1.23+depth*.5,0),.126,depth)
		for j in 7:
			box(48,Vector3(x,1.237+j*.117,.129),Vector3(.093,.009,.009))
	box(2,U*.986,Vector3(3.66,.184,.194))
	archive("rain",Vector3(-.216,0,1.149),"PLUVIÔMETRO",1)
	group("Pump",Plan.point("pump"))
	shelter(4.64,3.9,3.08,17)
	block(14,U*.194,Vector3(3.51,.393,1.91))
	tube(64,Vector3(-1.071,1.,0),Vector3(1.226,1.,0),.542,-1,W,18)
	for i in 7:
		tube(17,Vector3(-.716+.28*i,1.,0),Vector3(-.667+.28*i,1.,0),.56,-1,W,18)
	for s: float in [-1.,1.]:
		tube(7,Vector3(s*1.24,1.,0),Vector3(s*1.999,1.,0),.174)
		tube(28,Vector3(s*2.,1.,0),Vector3(s*2.,0,0),.181)
		tube(28,Vector3(s*1.84,1.,0),Vector3(s*1.84,1.,.512),.048)
		ring(7,Vector3(s*1.84,1.,.598),.231,.032,W,14,true)
		dial(Vector3(.644*s,1.013,.544),.194,.72*s)
	archive("pump",Vector3(.488,0,1.492),"CISTERNA",2)
	group("School",Plan.point("school"))
	shelter(8.323,7.846,3.147)
	block(14,U*.024,Vector3(8.46,.127,8.114))
	block(8,Vector3(0,1.529,-3.92),Vector3(8.32,3.12,.135))
	box(6,Vector3(0,1.726,-3.74),Vector3(4.83,1.615,.16),IRON)
	box(2,Vector3(0,.873,-3.568),Vector3(4.95,.092,.27))
	text("14   /   XI   /   2006\n\n3  +  1  =     •     9  –  2  =     •     4  ×  2  =",Vector3(0,1.904,-3.648),.193,CREAM,0,0,SERIF)
	road_sign("ESCOLA RURAL",Vector3(0,2.91,4.012),2.802,0.,false)
	for s: float in [-1.,1.]:
		block(8,Vector3(s*4.147,.521,0),Vector3(.14,1.14,7.897))
		for i in 5:
			box(4,Vector3(4.125*s,2.119,i*1.51-3.023),Vector3(.18,2.172,.124))
		for i in 3:
			push(Vector3(s*1.907,.091,i*1.974-1.427),rand(-.16,.17))
			table(O,1.457,.627,.739,2)
			chair(Vector3(.24,0,.714),PI+rand(-.38,.38))
			book_stack(Vector3(-.322,.74,0),i+1)
			pop()
	archive("school",Vector3(-.071,.091,-2.48),"CADERNO  1B",3)
	group("Platform",Plan.point("station"))
	shelter(7.122,3.26,3.7)
	for s: float in [-1.,1.]:
		box(17,Vector3(0,.15,-4.274+s*.712),Vector3(19.45,.119,.097))
		block(1,Vector3(2.206*s,.47,-.67),Vector3(2.3,.14,.437))
	for i in 24:
		box(1,Vector3(i*.79-9.316,.037,-4.28),Vector3(.267,.108,2.53))
	road_sign("PLATAFORMA    02",Vector3(0,3.214,1.617),3.211,0.,false)
	tube(1,Vector3(-4.7,0,.2),Vector3(-4.7,5.15,.2),.126)
	box(18,Vector3(-4.7,4.19,.2),Vector3(.725,1.578,.319))
	for i in 3:
		tube(69 if i==1 else 22,Vector3(-4.7,3.73+i*.47,.31),Vector3(-4.7,3.73+i*.47,.401),.205)
	archive("station",Vector3(-.44,0,.74),"BILHETE",4)
	group("Camp",Plan.point("camp"))
	for i in 16:
		var v := R.rotated(U,i*TAU/16)
		orb(12,v*.827+U*.074,Vector3(rand(.1,.279),rand(.105,.228),.201),W,7,4)
		tube(59,v*.651,U*.268-v*.163,.075,.052,W,6)
	drum(23,U*.026,.765,.049)
	for i in 3:
		push(R.rotated(U,TAU*i/3)*2.26,TAU*i/3.)
		tube(11,-F*1.08+U*.217,F*1.031+U*.217,.249)
		solid(U*.212,Vector3(.43,.434,2.061))
		pop()
	archive("camp",Vector3(1.613,0,1.66),"NOITE DE LUZ",5)
	group("Glasshouse",Plan.point("glass"))
	for i in 6:
		for s: float in [-1.,1.]:
			var end := Vector3(3.*s,2.456,i*1.54-3.85)
			box(18,end-U*1.217,Vector3(.08,2.491,.076))
			beam(17,end,Vector3(0,3.49,end.z),.08,.092)
			if i>0 and (i!=3 or s>0):
				face(74,end-U*1.219-F*.77,F*1.46,U*2.365)
				face(74,end-R*s*1.495+U*.53-F*.77,R*s*2.945-U*.977,F*1.466)
			var pot := Vector3(2.12*s,.87,end.z*.803)
			drum(15,pot,.207,.324,W,11,.259)
			for j in 5:
				face(32,pot+U*.428,R.rotated(U,j*TAU/5)*1.13,U*rand(.573,1.03),W,0)
	for s: float in [-1.,1.]:
		block(15,Vector3(2.17*s,.329,0),Vector3(1.08,.663,7.236))
		solid(Vector3(3.*s,1.179,0),Vector3(.088,2.366,7.745))
	archive("glass",Vector3(.17,0,.904),"SEMENTES",6)
	group("Bridge",Plan.point("bridge"))
	for j in 22:
		box(60,Vector3(0,.038,j*.386-4.055),Vector3(3.47,.115,.368),W)
	block(1,U*.037,Vector3(3.412,.093,8.436))
	for s: float in [-1.,1.]:
		for i in 5:
			box(2,Vector3(1.67*s,.486,i*2.091-4.19),Vector3(.16,1.436,.139))
		block(2,Vector3(1.67*s,1.141,0),Vector3(.174,.145,8.48))
	archive("bridge",Vector3(-.816,.096,-.291),"PASSARELA",7)
	group("Apiary",Plan.point("hive"))
	for i in 7:
		push(Vector3(i*1.401-4.2,0,-.917+sin(i*.877)),rand(-.15,.17))
		for j in 3:
			box([4,6,7][(i+j)%3],U*(.319+j*.295),Vector3(.782,.284,.844))
			box(18,Vector3(0,.329+j*.295,.425),Vector3(.291,.054,.039))
		box(2,U*1.073,Vector3(.831,.089,.906))
		solid(U*.51,Vector3(.799,1.078,.851))
		pop()
	archive("hive",Vector3(1.746,0,1.39),"COLMEIA  3",8)
	group("Tractor",Plan.point("wreck"))
	block(7,Vector3(0,.876,0),Vector3(1.099,.842,2.989))
	for s: float in [-1.,1.]:
		wheel(Vector3(.813*s,.779,.968),.793,s)
		wheel(Vector3(.662*s,.389,-1.053),.399,s)
		box(73,Vector3(.746*s,1.624,1.),Vector3(.558,.039,1.47),OXIDE)
		for i in 9:
			box(23,Vector3(.557*s,.949,-1.342+i*.119),Vector3(.019,.512,.048))
	tube(18,Vector3(.282,.928,-1.),Vector3(.282,2.73,-1.),.089)
	drum(18,Vector3(.282,2.098,-1.),.13,.638)
	chair(Vector3(0,1.288,.837),PI,18,INK,false)
	archive("wreck",Vector3(.563,0,2.22),"LAVOURA",9)
	group("Aerial",Plan.point("beacon"))
	for i in 3:
		push(O,i*TAU/3)
		tube(17,R*1.126,R*.209+U*13.58,.078,.026)
		for j in 11:
			beam(28,R*(1.12-j*.075)+U*j*1.174,R.rotated(U,TAU/3)*(1.05-j*.075)+U*(j+1)*1.174,.047,.044)
		chain(R*.367+U*10.914,R*5.837,.49,17,.016)
		pop()
	orb(69,U*13.672,Vector3(.12,.173,.12))
	archive("beacon",Vector3(.245,0,2.264),"RÁDIO SERRA",10)
	group("Reservoir",Plan.point("pier"))
	drum(21,-F*5.-U*.209,5.154,.121,W,48)
	# The bank slopes down below the water. Wooden ramps bridge the last
	# metre of mud, and a guard rope keeps Lucas on the sound strip of bank.
	push(Vector3(0,.001,.774),0.,.093)
	solid(O,Vector3(2.22,.086,1.37))
	for i in 5:
		box(60,Vector3(0,.006,(i-2)*.268),Vector3(2.252,.088,.256))
	pop()
	var previous := O
	for i in range(1,24):
		var a := TAU*i/24.
		var pivot := Vector3(sin(a)*5.426,0.,cos(a)*5.426-5.)
		var post := pivot+U*(.64+.08*sin(3.612*i))
		tube(2,pivot-U*.966,post+U*.1,.064,.052,W,8)
		if i>1:
			chain(previous,post,.139,26,.015)
			var center := (a-PI/24.)
			push(Vector3(sin(center)*5.38,-.22,cos(center)*5.38-5.),center)
			solid(O,Vector3(1.45,2.08,.11))
			pop()
		previous = post
	for i in 21:
		box(60,Vector3(0,.057,-i*.343),Vector3(2.28,.133,.327))
	solid(-F*3.44,Vector3(2.256,.218,7.27))
	for s: float in [-1.,1.]:
		for i in 4:
			tube(2,Vector3(s,-2,-i*2.16),Vector3(s,.833,-i*2.16),.118)
		solid(Vector3(s*1.17,.21,-3.51),Vector3(.198,.61,7.24))
		chain(Vector3(s,.719,0),Vector3(s,.714,-6.45),.21,26,.027)
	solid(Vector3(0,.21,-7.08),Vector3(2.,.66,.15))
	archive("pier",Vector3(-.22,.123,-5.185),"REPRESA",11)
	group("Windmill",Plan.point("mill"))
	for s: float in [-1.,1.]:
		for t: float in [-1.,1.]:
			beam(2,Vector3(s*1.958,0,t*1.958),Vector3(s*.52,7.79,t*.52),.209,.194)
	tube(28,Vector3(0,7.412,0),Vector3(0,7.412,1.661),.325)
	for j in 12:
		push(Vector3(0,7.412,1.38),0,0,TAU*j/12)
		beam(28,O,U*3.231,.059,.052)
		push(U*2.416,.346)
		box(17,O,Vector3(.592,1.726,.038))
		pop()
		pop()
	archive("mill",Vector3(-.32,0,2.59),"CATAVENTO",12)
	group("Kiln",Plan.point("kiln"))
	drum(15,U*1.64,2.,3.32,W,22,1.)
	drum(15,U*4.28,.788,2.176,W,16,.481)
	box(23,Vector3(0,.518,1.92),Vector3(.793,1.09,.389))
	solid(U*1.249,Vector3(3.187,2.55,3.199))
	for i in 7:
		crate(Vector3(rand(-3.,-2.12),0,rand(-2.,2.3)),.57,rand(-.32,.36))
	archive("kiln",Vector3(.24,0,2.84),"BARRO",13)
	group("Wayside",Plan.point("cross"))
	block(12,U*.39,Vector3(1.446,.824,1.417))
	box(2,U*2.384,Vector3(.258,3.602,.216))
	box(2,U*3.194,Vector3(1.923,.221,.206))
	for i in 12:
		drum(36,Vector3(rand(-.57,.57),.914,rand(.217,.627)),.037,rand(.146,.294))
	archive("cross",Vector3(-1.16,0,1.322),"PROMESSA",14)


# A separate surface for each recoverable prop. Keep the parent cabinet,
# its collision and its journal target intact after the player takes it.
func find_mesh(id: String) -> void:
	var wall := batches
	batches = {}
	keepsake(id)
	var model := mesh_from_batches()
	batches = wall
	save_res(model,"Find_"+id)
	var node := MeshInstance3D.new()
	node.name = "Find_"+id
	node.mesh = model
	node.layers = 9
	node.set_meta("find",id)
	add(node)

# Distinct keepsakes occupy the lit staging area. Reel restoration is available
# in Lucas's journal. A cassette no longer replaces every physical finding.
func keepsake(id: String) -> void:
	var amber := Color("edc38b")
	match id:
		"chapel":
			for i in 5:
				ring(26,U*(.016+i*.027),.117,.015,amber,16)
			for s:float in [-1.,1.]:
				beam(37,U*.01+R*s*.12,U*.157+R*s*.12,.044,.036)
			tube(26,U*.139+F*.112,F*.162+U*.054,.016,-1.,amber)
			orb(19,F*.162+U*.033,Vector3(.027,.032,.025),W,9,5)
		"wash":
			drum(19,U*.049,.128,.089,W,22)
			for s:float in [.014,.084]:
				drum(20,U*s,.146,.023,W,24)
			drum(18,U*.102,.111,.016,W,20)
			for i in 6:
				var q := R.rotated(U,i*PI/3.)
				beam(20,U*.118,U*.118+q*.131,.027,.017)
				drum(17,U*.103+q*.126,.009,.012,W,8)
			drum(19,U*.119,.043,.042,W,12)
			drum(23,U*.142,.021,.005,W,12)
		"stop":
			var x := Vector3(-.083,.03,.116)
			var y := Vector3(.051,.03,-.058)
			beam(18,x,y,.058,.047)
			drum(17,x,.065,.059,W,8)
			drum(20,x+U*.036,.041,.021,W,8)
			box(23,x+U*.048,Vector3(.036,.008,.036))
			drum(19,y+U*.074,.026,.191,W,10)
			tube(1,y+U*.172-R*.04,y+U*.172+R*.101,.042)
			tube(19,y+U*.172+R*.092,y+U*.172+R*.106,.043)
		"rain":
			box(18,U*.021,Vector3(.303,.043,.153))
			for i in 4:
				var q := R*(i-1.5)*.072
				box(19,q+U*.103,Vector3(.046,.134,.017),Color("ffb895"))
				drum(20,q+U*.052+F*.04,.019,.022,W,9)
				tube(17,q+U*.136,q+U*.136+F*.021,.009)
		"pump":
			tube(18,O,U*.136,.045,.027)
			ring(7,U*.161,.126,.018,W,12)
			for i in 3:
				tube(7,U*.151,U*.156+R.rotated(U,i*TAU/3.)*.131,.016)
		"school":
			box(1,U*.057,Vector3(.38,.114,.081))
			box(19,U*.059+F*.042,Vector3(.366,.101,.007))
			for i in 19:
				var h := .068 if i%3==0 else .038
				box(23,Vector3(-.171+i*.019,.103-h*.5,.047),Vector3(.003,h,.003))
			for s:float in [-1.,1.]:
				tube(20,R*.171*s+U*.029+F*.043,R*.171*s+U*.029+F*.052,.009)
		"station":
			box(36,U*.016,Vector3(.27,.028,.129),amber)
			for i in 5:
				drum(23,U*.031+R*(i-2)*.041,.007,.003)
			tube(18,Vector3(-.109,.066,.069),Vector3(.109,.054,-.005),.016)
			tube(19,Vector3(-.109,.066,.069),Vector3(.113,.112,-.005),.016)
		"camp":
			drum(23,U*.024,.091,.048)
			drum(74,U*.139,.067,.19)
			drum(19,U*.251,.109,.064,amber,14,.048)
			for s:float in [-1.,1.]:
				tube(17,R*.076*s+U*.063,R*.076*s+U*.228,.009)
			orb(68,U*.124,Vector3(.023,.041,.023),amber)
		"glass":
			drum(15,U*.074,.083,.148,amber,11,.103)
			drum(29,U*.149,.097,.014)
			for i in 4:
				var h := U*(.29+.056*sin(i*1.13))
				face(32,U*.14+h*.5,R.rotated(U,i*.814)*.39,h,W,0.)
		"bridge":
			for i in 4:
				ring(26,U*(.018+i*.026),.107,.017,amber,12)
			tube(26,F*.117+U*.076,F*.117+R*.16+U*.028,.013)
		"hive":
			drum(74,U*.113,.083,.226)
			drum(19,U*.092,.078,.175,amber)
			drum(28,U*.226,.089,.028)
			box(36,F*.083+U*.107,Vector3(.115,.066,.003),CREAM)
		"wreck":
			beam(48,-R*.129+U*.026,R*.115+U*.026,.029,.021)
			for s:float in [-1.,1.]:
				ring(48,R*s*.129+U*.021,.039,.012,W,8)
		"beacon":
			box(18,U*.084,Vector3(.231,.167,.091))
			tube(48,Vector3(-.076,.136,0),Vector3(-.137,.428,0),.006)
			for i in 4:
				box(23,Vector3(-.046,.054+i*.022,.046),Vector3(.097,.009,.008))
			tube(20,Vector3(.065,.103,.043),Vector3(.065,.103,.067),.033)
		"pier":
			drum(19,U*.041,.111,.08)
			drum(36,U*.083,.099,.008)
			tube(7,U*.093-F*.074,U*.093+F*.074,.013,.004)
			ring(20,U*.048-F*.142,.032,.008)
		"mill":
			ring(20,U*.03,.094,.031,W,12)
			for i in 8:
				var v := R.rotated(U,i*PI/4)
				beam(19,U*.034,U*.034+v*.144,.056,.039)
		"kiln":
			drum(42,U*.105,.135,.206,CREAM,18,.119)
			ring(42,U*.203,.128,.017)
			drum(10,U*.207,.111,.007)
			drum(42,U*.044,.142,.042)
		"cross":
			for i in 17:
				var a := R.rotated(U,i*TAU/17.)*.108+U*.018
				orb(1 if i%4 else 19,a,Vector3(.018,.016,.021),W,7,4)
			box(19,F*.128+U*.017,Vector3(.023,.017,.119))
			box(19,F*.157+U*.017,Vector3(.078,.017,.023))

func route_board(p: Vector3,yaw: float,arrows: Array) -> void:
	push(p,yaw)
	tube(2,-U*.23,U*2.14,.093,.077,W,8)
	solid(U*.98,Vector3(.18,2.16,.17))
	drum(28,U*2.168,.111,.109,W,8,.031)
	for i in arrows.size():
		var side: float = arrows[i][0]
		var q := Vector3(.27*side,1.88-i*.407,.123)
		var head := q+R*side*.939
		var paint: Color = [Color("4a6a68"),Color("864539"),Color("9c7649")][i]
		box(2,q,Vector3(1.932,.363,.069))
		box(73,q+F*.038,Vector3(1.92,.339,.009),paint)
		# Arrowhead, reflective edging and two brass bolts.
		for s:float in [-1.,1.]:
			beam(36,q+F*.044+U*s*.144-R*.916,q+F*.044+U*s*.144+R*.916,.009,.005,CREAM)
			beam(36,head+F*.046-R*side*.184+U*s*.091,head+F*.046-R*side*.063,.024,.013,CREAM)
			tube(19,q+R*s*.9+F*.042,q+R*s*.9+F*.056,.012)
		text(arrows[i][1],q+F*.052-R*side*.076,.161,CREAM,0.,0.,DISPLAY)
	tube(19,F*.077+U*.806,F*.104+U*.806,.087)
	tube(36,F*.106+U*.806,F*.109+U*.806,.055,-1,CREAM)
	pop()

func wayside() -> void:
	group("Crossroads")
	# On the way back from the house Lucas faces south, so west is on his right.
	route_board(Vector3(1.68,0,78.1),PI,[[1.,"CAPELA"],[-1.,"PONTO  7"],[-1.,"LAVANDERIA"]])
	route_board(Vector3(-.03,0,106.4),.21,[[-1.,"GUARITA"],[-1.,"CASA"]])
	route_board(Vector3(-8.29,.84,4.61),PI-.26,[[1.,"POÇO"],[-1.,"GALPÃO"],[-1.,"PORTÃO"]])
	route_board(Vector3(77.27,0,12.34),.32,[[1.,"ESCOLA"],[1.,"LINHA  L"],[-1.,"CASA"]])
	route_board(Vector3(-25.5,0,45.67),-.37,[[-1.,"BOMBA"],[1.,"CASA"]])
	route_board(Vector3(20.83,3.8,-113.26),-.14,[[1.,"ESCOLA"],[-1.,"PLATAFORMA"],[-1.,"CHUVA"]])
	route_board(Vector3(-121.74,-1.7,-23.72),-.18,[[1.,"ESTUFA"],[1.,"BOMBA"]])
	# Children's swing. The crossbar, eyes, two ropes and seat are one rigid assembly.
	group("Swing",Vector3(5.8,0,14.12),-.36)
	for side: float in [-1.,1.]:
		var q := R*side*1.51
		for dir: float in [-1.,1.]:
			tube(2,q+F*dir*.855-U*.14,q+U*3.27,.112,.089,W,9)
			solid(q+U*.85+F*dir*.57,Vector3(.153,1.73,.224))
		beam(1,q+U*1.476+F*.558,q+U*1.476-F*.558,.089,.102)
		var eye := U*3.119+R*side*.487
		ring(18,eye,.128,.024,W,10,false)
		tube(26,eye,Vector3(side*.487,.64+side*.064,.083),.022)
		orb(26,Vector3(side*.487,.626+side*.064,.083),Vector3(.048,.04,.048))
	tube(2,Vector3(-1.73,3.169,0),Vector3(1.73,3.169,0),.125)
	push(Vector3(0,.621,.082),0.,.035,.132)
	block(7,O,Vector3(1.199,.098,.389))
	box(36,U*.051,Vector3(.074,.006,.233),CREAM)
	pop()
	group("WaysideLamps")
	# Storm lanterns stay warm before the mains are restored.
	for p in [Vector3(-6.52,0,112.98),Vector3(1.34,0,66.71),Vector3(.49,0,38.94),Vector3(-.31,0,15.01),
			Vector3(-18.77,0,42.31),Vector3(78.13,0,10.73)]:
		push(p)
		solid(U*.724,Vector3(.181,1.55,.18))
		box(2,U*.447,Vector3(.139,1.113,.132))
		box(18,U*1.025,Vector3(.286,.094,.277))
		drum(19,U*1.127,.124,.132,W,10,.082)
		drum(74,U*1.329,.096,.304)
		orb(68,U*1.273,Vector3(.036,.069,.036))
		for i in 4:
			var r := R.rotated(U,i*T)*.1
			tube(18,r+U*1.13,r+U*1.49,.013)
		drum(18,U*1.514,.166,.127,W,9,.062)
		bulb("Wick",F*.102+U*1.329,Color("ffb25b"),1.68,5.69)
		pop()
