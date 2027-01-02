extends "res://tools/Props.gd"
## Ground floor is authored in local metres with the threshold at (0,0,0).
## ManorForge shares the two landings and the walkable side wings in this coordinate system.
const STRUCTURAL := preload("res://tools/StructuralBake.gd")
const CEIL := 3.17
const MAHOGANY := Color("aa7554")
const CELADON := Color("98ac9a")
const LINEN := Color("d7cbb8")
const VELVET := Color("7a2b2a")
const COAL := Color("25272b")
const BLUE := Color("667d85")
const FIGURE := preload("res://scenes/StillFigure.tscn")

func bake() -> void:
	begin("HouseInterior")
	root.set_script(preload("res://scripts/GroundFloor.gd"))
	props()
	build_shell()
	hall()
	living()
	dining()
	kitchen()
	bathroom()
	study()
	service()
	reflections()
	finish("res://scenes/HouseInterior.tscn")

func block(k:int,p:Vector3,d:Vector3,col:=W,scale:=1.35) -> void:
	super.block(k,p,d,col,scale)
	if k in [4,5,14,15,24,41,60,67]:
		STRUCTURAL.occluder(stage,root,frame*Transform3D(Basis.IDENTITY,p),d)

func partition(a: Vector3,b: Vector3, wall := 24, col := W, both := true) -> void:
	var d := b-a
	var w := d.length()
	push((a+b)*.5,atan2(-d.z,d.x))
	block(wall,U*CEIL*.5,Vector3(w,CEIL,.142),col,2.09 if wall!=41 else 1.67)
	for s: float in [-1.,1.]:
		if not both and s<0:
			continue
		var side := F*s
		if wall!=41:
			box(67,U*.424+side*.075,Vector3(w,.86,.036),col)
			var n := maxi(1,roundi(w/.488))
			for i in n:
				box(63,U*.449+side*.104+R*(float(i)/n-.5)*w,Vector3(.046,.8,.029),MAHOGANY)
			box(63,U*.892+side*.09,Vector3(w,.082,.088))
			box(0,U*.942+side*.089,Vector3(w,.032,.071))
			box(67,U*.821+side*.089,Vector3(w,.057,.072))
		box(1,U*.092+side*.092,Vector3(w,.187,.092))
		box(0,U*.198+side*.096,Vector3(w,.026,.063))
		box(63,U*(CEIL-.124)+side*.096,Vector3(w,.158,.092))
		box(1,U*(CEIL-.049)+side*.131,Vector3(w,.096,.094))
		box(0,U*(CEIL-.212)+side*.098,Vector3(w,.025,.082))
	pop()

func crosswall(x: float, a: float,b: float,k := 24,col := W) -> void:
	partition(Vector3(x,0,a),Vector3(x,0,b),k,col)
func wall(a: float,b: float,z: float,k := 24,col := W) -> void:
	partition(Vector3(a,0,z),Vector3(b,0,z),k,col)

func portal(p: Vector3,width: float,yaw := 0.,title := "") -> void:
	push(p,yaw)
	block(24,U*2.868,Vector3(width,.628,.152))
	box(67,U*2.527,Vector3(width+.274,.141,.278))
	box(63,U*2.621,Vector3(width+.376,.065,.304))
	for s: float in [-1.,1.]:
		var base := R*s*width*.5
		box(63,base+U*1.22,Vector3(.135,2.483,.242))
		box(67,base+U*.136,Vector3(.179,.271,.278))
		for t: float in [-1.,1.]:
			box(0,base+R*s*.069+F*t*.122+U*1.33,Vector3(.048,2.24,.051))
	if not title.is_empty():
		box(19,Vector3(0,2.334,.026),Vector3(1.056,.186,.042))
		text(title,Vector3(0,2.33,.05),.088,INK,0,0,DISPLAY)
	pop()

func fixed_door(p: Vector3, yaw: float, width: float, id: String, color := W) -> void:
	push(p,yaw)
	block(2,U*1.218,Vector3(width,2.449,.119),color)
	for s: float in [-1.,1.]:
		panel(Vector3(.21*s*width,1.723,.073),width*.379,1.181,63,color)
		panel(Vector3(.21*s*width,.584,.073),width*.379,.766,63,color)
		box(1,Vector3(s*width*.502,1.246,.042),Vector3(.116,2.503,.207))
	box(1,Vector3(0,2.47,.041),Vector3(width+.149,.147,.21))
	box(19,Vector3(width*.31,1.058,.138),Vector3(.086,.221,.019))
	knob(Vector3(width*.31,1.074,.146),.041)
	if not id.is_empty():
		hit(id,Vector3(0,1.177,.12),Vector3(width,2.358,.33))
	pop()

func window(p: Vector3,yaw: float,w: float,h: float,drapes := true) -> void:
	push(p,yaw)
	box(1,O,Vector3(w+.177,h+.146,.13))
	for s: float in [-1.,1.]:
		for j in 3:
			box(71,Vector3(w*s*.247,(j-1)*h*.327,.078),Vector3(w*.489,h*.312,.024),BLUE)
			for i in 3:
				face(21,Vector3(w*(s*.25+rand(-.22,.22)),(j-1)*h*.327,.092),R*.004,U*rand(.13,h*.279))
		box(63,Vector3((w*.5+.039)*s,0,.083),Vector3(.109,h+.145,.158))
	box(63,Vector3(0,-h*.5-.042,.096),Vector3(w+.367,.113,.371))
	box(63,Vector3(0,h*.5+.055,.083),Vector3(w+.262,.123,.18))
	box(1,F*.114,Vector3(.057,h,.066))
	for i in [-1.,1.]:
		box(63,Vector3(0,i*h*.165,.124),Vector3(w,.047,.063))
	if drapes:
		tube(19,Vector3(-w*.732,h*.5+.188,.316),Vector3(w*.732,h*.5+.188,.316),.022)
		for s: float in [-1.,1.]:
			orb(20,Vector3(w*.732*s,h*.5+.188,.316),Vector3.ONE*.053)
			drape(Vector3(w*.499*s,h*.5+.166,.3),w*.543,h+.524)
	spot("Lunar",F*.267+U*h*.273,Vector3(.521,-1.562,3.41),Color("94b7ec"),3.36,6.83,29.,true)
	pop()

func build_shell() -> void:
	group("Architecture")
	block(14,Vector3(0,-.424,-8.559),Vector3(13.812,.801,17.094))
	for cell in [[-4.5,-3.05,4.6,6.1,60],[-4.5,-8.55,4.6,4.9,60],
			[-4.5,-14.,4.6,6.,41],[4.5,-3.15,4.6,6.3,60],[4.5,-8.45,4.6,4.3,41],
			[4.5,-13.8,4.6,6.4,14],[0.,-8.5,4.4,17.,60]]:
		box(cell[4],Vector3(cell[0],-.032,cell[1]),Vector3(cell[2],.064,cell[3]),W,1.67 if cell[4]==41 else 2.64)
	solid(Vector3(0,-.071,-8.49),Vector3(13.6,.142,17.))
	for s: float in [-1.,1.]:
		block(5,Vector3(3.85*s,CEIL+.094,-8.52),Vector3(5.962,.188,17.03),LINEN,2.89)
	block(5,Vector3(0,CEIL+.094,-1.852),Vector3(1.79,.188,3.718),LINEN)
	block(5,Vector3(0,CEIL+.094,-13.434),Vector3(1.792,.188,7.154),LINEN)
	wall(-6.8,-.819,-.258)
	wall(.819,6.8,-.258)
	box(63,Vector3(0,2.867,-.253),Vector3(1.66,.652,.16))
	for s: float in [-1.,1.]:
		box(67,Vector3(.824*s,1.255,-.316),Vector3(.159,2.568,.266))
	# The old facade colliders end at -8.72. All entrances into the
	# wings sit behind them. Two separate openings keep both loops usable.
	crosswall(-6.813,-.228,-8.878)
	portal(Vector3(-6.813,0,-9.84),1.924,T)
	crosswall(-6.813,-10.802,-11.485,41)
	portal(Vector3(-6.813,0,-12.716),2.462,T)
	crosswall(-6.813,-13.947,-17.,41)
	crosswall(6.813,-.228,-6.3)
	crosswall(6.813,-10.6,-11.14,14)
	portal(Vector3(6.813,0,-12.23),2.18,-T)
	crosswall(6.813,-13.32,-14.17,14)
	portal(Vector3(6.813,0,-15.28),2.22,-T)
	crosswall(6.813,-16.39,-17.,14)
	wall(-6.8,6.8,-17.,4)
	for s:float in [-1.,1.]:
		crosswall(2.2*s,-.257,-1.945)
	# Open out the throat by the newel posts. The study is now an open
	# double bay with a second approach behind the desk.
	portal(Vector3(-2.2,0,-2.882),1.874,T)
	wall(-2.598,-2.2,-3.819)
	crosswall(-2.598,-3.819,-6.1)
	portal(Vector3(2.2,0,-3.885),3.88,-T)
	crosswall(2.2,-5.825,-7.06)
	wall(-2.598,-2.2,-6.1)
	crosswall(-2.2,-6.1,-8.73)
	crosswall(-2.2,-10.76,-12.076)
	crosswall(-2.2,-13.876,-17.)
	portal(Vector3(-2.2,0,-9.745),2.03,T)
	portal(Vector3(-2.2,0,-12.976),1.8,T)
	crosswall(2.2,-9.14,-11.794)
	crosswall(2.2,-13.994,-17.)
	portal(Vector3(2.2,0,-8.10),2.08,-T)
	portal(Vector3(2.2,0,-12.894),2.20,-T)
	for z:float in [-6.1,-11.]:
		wall(-6.814,-5.52,z)
		wall(-3.29,-2.2,z)
		portal(Vector3(-4.405,0,z),2.23)
	wall(2.2,6.814,-6.3)
	wall(2.2,6.814,-10.6,41)
	group("MirrorWall",O,0.,null,16)
	crosswall(6.813,-6.3,-10.6,41)
	group("RearAnnex")
	# Continuous foundation. Exterior joinery and roof belong to the new wings.
	box(8,Vector3(0,1.535,-17.15),Vector3(13.66,3.621,.17))
	box(15,Vector3(0,-.402,-17.109),Vector3(13.66,.875,.28))
	group("UpperLanding")
	block(60,Vector3(0,3.264,-9.027),Vector3(1.952,.188,1.676))
	for s:float in [-1.,1.]:
		var q := Vector3(.94*s,3.358,-6.736)
		solid(q+U*.638,Vector3(.161,1.306,6.033))
		box(63,q+U*.103,Vector3(.19,.204,6.032))
		box(67,q+U*1.14,Vector3(.21,.106,6.032))
		box(19,q+U*1.20,Vector3(.121,.016,6.053))
		for j in 31:
			var a := q+F*(j-15)*.196
			tube(63,a+U*.18,a+U*1.11,.032,.041,W,8)
			drum(19,a+U*.37,.046,.082)
			orb(0,a+U*.732,Vector3(.054,.101,.054))
		for t:float in [-1.,1.]:
			box(67,q+F*t*2.926+U*.641,Vector3(.193,1.282,.193))
			orb(19,q+F*t*2.926+U*1.342,Vector3.ONE*.092)
	block(67,Vector3(0,3.934,-3.772),Vector3(1.866,1.153,.149))
	box(19,Vector3(0,4.534,-3.772),Vector3(1.896,.014,.163))
	group("BasementShell")
	for j in 16:
		box(14,Vector3(4.5,-.136-j*.178,-15.846+j*.267),Vector3(1.939,.246,.267))
	for side: float in [-1.,1.]:
		box(15,Vector3(4.5+side,-1.849,-13.613),Vector3(.17,3.742,5.79))
	box(14,Vector3(4.5,-3.197,-13.219),Vector3(2.3,.192,6.82))
	fixed_door(Vector3(4.5,-3.093,-10.771),PI,1.5,"")
	for j in 6:
		tube(28,Vector3(3.678,-.75,-15.64),Vector3(3.678+j*.05,-2.89,-12.982),.033)

func hall() -> void:
	group("Hall")
	box(37,Vector3(0,.007,-2.297),Vector3(1.626,.012,3.551),W,1.82)
	face(54,Vector3(0,.014,-2.276),R*1.528,-F*3.437,W,0.)
	for s: float in [-1.,1.]:
		box(26,Vector3(s*.712,.015,-2.27),Vector3(.018,.004,3.321),GOLD)
		for i in 22:
			box(26,Vector3(s*rand(.52,.778),.015,-.642-i*.15),Vector3(rand(.015,.064),.002,rand(.02,.067)),Color("454c32"))
	for i in 19:
		var z := -4.264-i*.212
		var y := 3.358*(i+1)/19.
		box(67,Vector3(0,y-.096,z),Vector3(1.642,.196,.215),W,.91)
		box(63,Vector3(0,y-.02,z+.013),Vector3(1.671,.042,.238))
		box(37,Vector3(0,y+.003,z),Vector3(.895,.005,.208),DARK)
		tube(19,Vector3(-.497,y-.142,z+.114),Vector3(.497,y-.142,z+.114),.011)
	var d := Vector3(0,3.357,-4.028)
	push(Vector3(0,1.676,-6.166),atan2(0.,1.),atan2(d.y,-d.z))
	solid(-U*.08,Vector3(1.722,.188,d.length()+.043))
	pop()
	for s: float in [-1.,1.]:
		var q := Vector3(s*.801,0,-4.183)
		box(0,q+U*.824,Vector3(.216,1.648,.236))
		box(63,q+U*1.63,Vector3(.254,.087,.269))
		orb(63,q+U*1.776,Vector3(.119,.144,.119))
		box(1,q+U*.125,Vector3(.263,.25,.263))
		for i in 19:
			var a := q+Vector3(0,(i+1)*3.358/19.,-.212*i)
			tube(67,a,a+U*.856,.019,.026,W,8)
			drum(19,a+U*.197,.033,.073)
			orb(63,a+U*.54,Vector3(.046,.101,.046),W,8,4)
		beam(63,q+U*1.002,q+d+U*1.004,.107,.105)
		beam(1,q+U*.816,q+d+U*.817,.049,.07)
		solid(q-F*2.+U*1.697,Vector3(.158,3.408,4.054))
		# Proper skirt under the stairs, with a closed back so the tall
		# capsule cannot slip under a shallow section and get pinned.
		for j in 19:
			var h := 3.358*(j+1)/19.
			box(67,Vector3(s*.794,h*.5,-4.264-j*.212),Vector3(.112,h,.218))
			if j in [4,8,12,16]:
				box(63,Vector3(s*.866,h*.476,-4.264-j*.212),Vector3(.042,h*.86,.113))
		box(1,q-F*2.99+U*.825,Vector3(.17,1.51,2.148))
		for i in 4:
			box(63,q+U*(.4+i*.254)-F*(.534+.343*i),Vector3(.102,.816+i*.542,.088))
	block(67,Vector3(0,1.661,-8.194),Vector3(1.716,3.325,.122))
	for s:float in [-1.,1.]:
		panel(Vector3(s*.407,1.501,-8.279),.676,2.53,63)
	var graphite := FontVariation.new()
	graphite.base_font = SERIF
	graphite.variation_opentype = {2003265652:700}
	for i in 6:
		var y := [.853,.964,1.089,1.216,1.298,1.377][i] as float
		var label := ["Lucas 2001","Clara 2003","Lucas 2003","Clara 2005","Clara 2006","Lucas 2006"][i] as String
		beam(18,Vector3(-.898,y,-4.059),Vector3(-.743,y+.004,-4.059),.004,.004)
		var tag := text(label,Vector3(-.802,y+.031,-4.057),.041,Color("120f0c"),0,0,graphite)
		tag.font_size = 80
		tag.pixel_size = .041/80.
		tag.outline_modulate = Color(.89,.82,.65,.47)
		tag.outline_size = 3
	hit("marks",Vector3(-.798,1.069,-4.012),Vector3(.472,1.31,.287))
	web(Vector3(1.53,2.537,-.411),1.184,.999,PI)
	web(Vector3(-1.407,2.326,-5.847),1.25,1.456,.74)
	mist("ColdShaft",Vector3(0,1.575,-4.675),Vector3(4.289,3.049,8.334),.037)
	mist("Hallway",Vector3(0,1.517,-12.224),Vector3(4.277,3.109,8.435),.046)
	spot("SlattedMoon",Vector3(-1.7,2.88,-1.884),Vector3(.681,.111,-4.383),Color("93bae5"),2.21,6.4,22.,true)
	group("Clock",Vector3(1.646,0,-1.201),-T)
	block(67,U*.932,Vector3(.72,1.891,.416))
	box(1,U*.134,Vector3(.828,.255,.533))
	panel(Vector3(0,.891,.217),.579,1.207,63)
	box(21,Vector3(0,.869,.258),Vector3(.445,1.066,.023))
	for s: float in [-1.,1.]:
		tube(19,Vector3(s*.279,.287,.255),Vector3(s*.279,1.441,.255),.021)
		tube(20,Vector3(s*.079,.827,.279),Vector3(s*.079,1.427,.279),.006)
		drum(19,Vector3(s*.081,1.021,.284),.046,.286)
	box(63,U*1.864,Vector3(.785,.763,.478))
	box(1,U*2.262,Vector3(.843,.102,.553))
	orb(63,U*2.313,Vector3(.385,.247,.217))
	orb(19,U*2.589,Vector3(.053,.078,.053))
	var center := Vector3(0,1.883,.243)
	tube(20,center,center+F*.029,.34,-1,W,36)
	tube(36,center,center+F*.032,.312,-1,W,36)
	for i in 60:
		var v := Vector3(sin(TAU*i/60),cos(TAU*i/60),0)
		beam(18,center+F*.033+v*.283,center+F*.033+v*.303,.003,.002)
		if i%5==0:
			text(str(12 if i==0 else i/5),center+F*.037+v*.247,.061,INK,0,0,DISPLAY)
	for i in 2:
		var ang := TAU*14./60. if i==0 else TAU*(2.+14./60.)/12.
		beam(18,center+F*.046,center+F*.046+Vector3(sin(ang),cos(ang),0)*(.266 if i==0 else .176),.014 if i==0 else .02,.006)
	tube(19,center+F*.047,center+F*.068,.022)
	hit("clock",Vector3(0,1.407,.319),Vector3(.846,2.148,.351))
	group("Pendulum",Vector3(1.328,1.467,-1.204),-T)
	tube(19,O,-U*.874,.009)
	tube(20,-U*.826,-U*.826+F*.021,.128,-1,W,18)
	group("HallShelf",Vector3(-1.67,0,-1.058),T)
	table(O,1.139,.509,.887)
	photo(Vector3(0,1.711,-.342),.751,.911,0,true)
	enamel_cup(Vector3(-.318,.889,.024),MAROON)
	papers(Vector3(.162,.887,.041),5)
	hit("welcome",Vector3(.12,1.003,.054),Vector3(.774,.374,.63))
	group("StairLamp",Vector3(0,6.266,-8.914))
	drum(19,O,.193,.178,W,14,.111)
	orb(68,-U*.126,Vector3(.109,.155,.109))
	bulb("Light",Vector3(0,-.295,.06),Color("ffc992"),3.05,6.15,true)

func lounge_seat(p: Vector3, yaw: float, width: float, draped: bool) -> void:
	push(p,yaw)
	solid(Vector3(0,.446,0),Vector3(width,.909,.898))
	for s: float in [-1.,1.]:
		for t: float in [-1.,1.]:
			tube(63,Vector3(s*(width*.5-.116),0,t*.318),Vector3(s*(width*.5-.116),.216,t*.318),.043,.056)
		var arm := R*s*(width*.5-.106)
		box(75,arm+U*.425,Vector3(.212,.428,.821),VELVET)
		tube(75,arm+U*.636-F*.413,arm+U*.636+F*.438,.128,-1,VELVET,14)
		orb(19,arm+U*.636+F*.448,Vector3(.033,.033,.013))
	box(75,U*.271,Vector3(width-.073,.276,.884),DARK)
	var seats := 3 if draped else 1
	for i in seats:
		var w := (width-.324)/seats
		var x := (i+.5-seats*.5)*w
		box(75,Vector3(x,.439,.067),Vector3(w-.012,.157,.718),GREEN if draped else VELVET)
		orb(75,Vector3(x,.498,.064),Vector3(w*.51,.065,.36),GREEN if draped else VELVET,12,6)
		orb(75,Vector3(x,.683,-.338),Vector3(w*.617,.478,.175),GREEN if draped else VELVET,14,8)
		for j in 3:
			orb(19,Vector3(x+w*(j-1)*.227,.781,-.179),Vector3(.014,.014,.016))
	if draped:
		var profile := [Vector2(-.53,.181),Vector2(-.486,.943),Vector2(-.369,1.193),
			Vector2(-.246,1.103),Vector2(-.157,.751),Vector2(-.094,.609),Vector2(.193,.592),
			Vector2(.417,.58),Vector2(.473,.447),Vector2(.481,.182),Vector2(.533,.096)]
		for i in 32:
			for j in profile.size()-1:
				if (j>7 and i in [7,8,9,17,28]) or (j>8 and i in [5,19,20,21,26]):
					continue
				var verts := []
				for q in [Vector2i(i,j+1),Vector2i(i+1,j+1),Vector2i(i+1,j),Vector2i(i,j)]:
					var u: float = q.x/32.
					var at: Vector2 = profile[q.y]
					var fold := .021*sin(u*43.)+.017*cos(q.y*.68+u*17.)
					var y := at.y+fold+.08*absf(u-.5)
					verts.append(Vector3((u-.5)*(width-.271),y,at.x+fold))
				quad(26,verts[0],verts[1],verts[2],verts[3],LINEN,Vector2(1./28.,.104),Vector2(i/28.,j*.104))
	pop()

func bookcase(p: Vector3,yaw: float,w: float, secret: bool) -> void:
	push(p,yaw)
	solid(U*1.228,Vector3(w,2.455,.418))
	box(67,U*1.22-F*.161,Vector3(w,2.437,.055))
	for side: float in [-1.,1.]:
		box(63,R*side*(w*.5-.03)+U*1.226,Vector3(.067,2.441,.433))
		panel(Vector3(side*w*.221,.257,.156),w*.442,.462)
		knob(Vector3(side*.089,.31,.189))
	for j in 6:
		var h := .499+j*.388
		box(63,U*h,Vector3(w,.044,.436))
		if j==5:
			break
		var x := .076
		while x < w-.153:
			var width := rand(.038,.094)
			var height := rand(.164,.328)
			if secret and j==2 and absf(x-w*.5)<.158:
				x += .127
				continue
			var color: Color = [DARK,GREEN,MAHOGANY,VELVET,LINEN,BLUE][rng.randi_range(0,5)]
			var point := Vector3(x-w*.5+width*.5,h+.024,rand(-.019,.038))
			box(75,point+U*height*.5,Vector3(width,height,.268),color)
			for t: float in [.049,.137]:
				box(19,point+U*t+F*.135,Vector3(width,.004,.004))
			x += width+.005
	box(67,U*2.493,Vector3(w+.107,.095,.525))
	if secret:
		push(Vector3(.017,1.291,.099),-.062,.338,.121)
		box(37,U*.144,Vector3(.089,.291,.225))
		box(20,U*.207+F*.115,Vector3(.082,.024,.009))
		box(36,U*.293,Vector3(.018,.086,.167))
		pop()
		hit("helena",Vector3(0,1.423,.226),Vector3(.987,.828,.497))
		web(Vector3(w*.224,2.165,.218),.64,.676)
	pop()

func living() -> void:
	group("LivingRoom")
	window(Vector3(-4.591,1.52,-.434),PI,2.179,1.893)
	lounge_seat(Vector3(-3.242,0,-4.888),-T,1.616,true)
	lounge_seat(Vector3(-5.571,0,-1.793),.457,1.077,false)
	bookcase(Vector3(-2.584,0,-1.168),-T,1.392,true)
	book_stack(Vector3(-3.266,.002,-1.186),5,.23)
	face(54,Vector3(-4.691,.007,-3.638),R*2.016,-F*2.566,W,0.)
	push(Vector3(-6.342,0,-3.472),T)
	block(12,U*.1,Vector3(2.148,.192,1.031))
	block(13,U*1.86-F*.225,Vector3(1.624,2.719,.526))
	for j in 5:
		for s: float in [-1.,1.]:
			box(12,Vector3(.732*s,.303+j*.195,.064),Vector3(.367,.188,.542))
	for j in 4:
		box(12,Vector3(-.696+.463*j,1.281,.071),Vector3(.452,.189,.556))
	box(0,Vector3(0,1.426,.019),Vector3(2.063,.108,.824))
	box(23,Vector3(0,.689,.076),Vector3(1.112,.936,.12))
	for i in 5:
		tube(59,Vector3(-.402,.258+rand(0.,.152),.203),Vector3(.41,.241+rand(0.,.121),.307),.079)
	for i in 8:
		tube(18,Vector3(-.476+i*.136,.176,.39),Vector3(-.476+i*.136,.576,.39),.008)
	tube(18,Vector3(-.488,.496,.39),Vector3(.49,.496,.39),.017)
	photo(Vector3(0,2.19,.096),1.226,.819,0,true,0)
	photo(Vector3(.581,1.687,.263),.421,.364,-.21,true,2)
	for i in 3:
		drum(36,Vector3(-.816+i*.12,1.59,.169),.042,.229+rand(-.1,.068))
	hit("album",Vector3(0,2.,.197),Vector3(1.697,1.283,.647))
	hit("hearth",Vector3(0,.601,.356),Vector3(1.258,1.103,.65))
	pop()
	web(Vector3(-6.117,2.563,-5.921),1.146,1.028,.31)
	group("CRT",Vector3(-5.991,0,-5.24),1.066)
	table(O,1.179,.749,.521,67)
	block(63,U*.913,Vector3(1.039,.767,.656))
	box(18,Vector3(-.028,.917,.338),Vector3(.951,.693,.038))
	box(23,Vector3(-.101,.913,.361),Vector3(.764,.622,.054))
	for i in 2:
		knob(Vector3(.36,1.119-.143*i,.36),.056)
	for i in 10:
		box(48,Vector3(.362,.635+.024*i,.359),Vector3(.109,.007,.013))
	for s: float in [-1.,1.]:
		tube(18,Vector3(.15,1.292,0),Vector3(.15+s*.45,1.882,-.152),.007)
	drum(18,Vector3(.15,1.319,0),.077,.06)
	var screen := MeshInstance3D.new()
	screen.name = "Screen"
	var faceplate := QuadMesh.new()
	faceplate.size = Vector2(.717,.539)
	screen.position = Vector3(-.101,.913,.397)
	screen.mesh = faceplate
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/vhs_static.gdshader")
	material.set_shader_parameter("oxidized",load("res://assets/materials/glass_albedo.png"))
	material.resource_local_to_scene = true
	screen.material_override = material
	add(screen)
	bulb("Phosphor",Vector3(-.101,.937,.643),Color("8ed5fc"),0.,4.384,true)
	hit("tv",Vector3(0,.908,.369),Vector3(1.174,.925,.485),2.91)
	group("PhotoLine",Vector3(-3.04,0,-5.938))
	photo(Vector3(.096,1.894,0),.837,.641,0.,true,1)
	photo(Vector3(-.411,1.592,.012),.354,.437,.13,true,3)
	hit("album_wall",Vector3(0,1.858,.051),Vector3(1.313,1.166,.28))

func plate(p: Vector3,yaw: float, numbered: int) -> void:
	push(p,yaw)
	drum(42,U*.023,.118,.05,LINEN,22,.158)
	drum(42,U*.046,.12,.014,CREAM,22)
	ring(19,U*.052,.144,.004)
	face(36,Vector3(.016,.055,.002),R*.124,-F*.082,CREAM,0.)
	text(["H","P","C","L"][numbered],Vector3(.016,.056,.001),.046,INK,0,-T,SERIF)
	drum(74,Vector3(.17,.106,-.18),.041,.212,CREAM,14,.057)
	ring(48,Vector3(.17,.214,-.18),.057,.003)
	for s: float in [-1.,1.]:
		box(48,Vector3(.191*s,.009,0),Vector3(.013,.005,.231))
		box(19,Vector3(.191*s,.012,.061),Vector3(.019,.008,.116))
		box(48,Vector3(.191*s,.008,-.079),Vector3(.032,.004,.078))
	pop()

func dining() -> void:
	group("DiningRoom")
	photo(Vector3(-6.674,1.724,-7.497),1.272,1.121,T,true,2)
	var center := Vector3(-4.532,0,-8.593)
	table(center,1.289,2.778,.827,63,W)
	box(37,center+U*.834,Vector3(.39,.013,2.666),W)
	for i in 4:
		var side := -1. if i%2==0 else 1.
		var d := -.692 if i<2 else .692
		plate(center+Vector3(side*.395,.828,d),T*side,i)
		if i!=3:
			chair(center+Vector3((.889+i*.023)*side,0.,d+.039*i),-side*T+rand(-.249,.268))
	for i in 3:
		var p := center+Vector3(.038,.843,(i-1)*.323)
		drum(19,p+U*.027,.073,.054)
		drum(19,p+U*.124,.027,.219)
		drum(19,p+U*.223,.062,.042,W,14,.039)
		drum(36,p+U*.326,.031,.164+rand(-.053,.041))
	hit("seating",center+U*.867,Vector3(1.544,.447,2.798))
	photo(Vector3(-5.979,1.817,-10.827),.719,.911,0.,true,0)
	photo(Vector3(-2.914,1.96,-10.829),.639,.792,0.,false,1)
	web(Vector3(-5.977,2.496,-10.647),1.15,1.143,.287)
	group("Sideboard",Vector3(-2.723,0,-7.557),-T)
	block(67,U*.549,Vector3(1.849,1.092,.471))
	box(63,U*1.139,Vector3(1.982,.074,.562))
	for j in 3:
		panel(Vector3((j-1)*.578,.588,.242),.548,.886)
		knob(Vector3((j-1)*.578,.872,.278))
	for i in 4:
		drum(42,Vector3(.632,1.194+i*.025,.061),.121,.036,W,16,.149)
	diary(Vector3(-.351,1.176,.044),"recipe",-.071)
	group("DinnerKey",Vector3(-4.136,.894,-7.929))
	ring(20,O,.029,.008)
	tube(20,R*.026,R*.154,.009)
	box(20,R*.139+F*.014,Vector3(.028,.019,.024))
	hit("office_key",U*.082,Vector3(.535,.281,.524))
	group("DraggedChair",Vector3(-3.555,0,-7.926),-1.394)
	chair(O,0.,63,W,false)
	group("Chandelier",Vector3(-4.532,3.115,-8.593))
	tube(19,O,-U*.784,.014)
	for i in 9:
		ring(19,-U*i*.083,.048,.006,W,9,i%2==0)
	orb(19,-U*.687,Vector3(.118,.233,.118))
	for j in 6:
		push(-U*.771,j*TAU/6)
		tube(19,O,Vector3(.284,-.128,0),.023)
		tube(19,Vector3(.284,-.128,0),Vector3(.591,0,0),.023)
		drum(20,R*.591+U*.028,.081,.085,W,10,.059)
		orb(42,R*.591+U*.147,Vector3(.065,.127,.065),CREAM)
		tube(20,R*.469-U*.039,R*.469-U*.242,.006)
		orb(74,R*.469-U*.28,Vector3(.056,.098,.056))
		pop()
	bulb("Light",Vector3(0,-.938,0),Color("ffcc82"),0.,5.381,true)

func kitchen() -> void:
	group("Kitchen")
	wall(-6.817,-6.491,-14.492,41)
	wall(-5.052,-4.702,-14.492,41)
	crosswall(-4.702,-14.492,-17.,41)
	portal(Vector3(-5.771,0,-14.492),1.439,0,"DESPENSA")
	fixed_door(Vector3(-3.429,0,-16.783),0.,1.396,"back",GREEN)
	tube(17,Vector3(-4.187,.934,-16.542),Vector3(-2.784,.934,-16.542),.036)
	drum(19,Vector3(-3.062,.885,-16.472),.084,.152)
	window(Vector3(-12.561,1.982,-12.671),T,1.518,1.259,false)
	push(Vector3(-12.147,0,-12.76),T)
	block(64,U*.421,Vector3(2.75,.836,.758))
	for i in 4:
		panel(Vector3((i-1.5)*.671,.432,.388),.65,.696,4)
		knob(Vector3((i-1.5)*.671+.185,.671,.432))
	for s: float in [-1.,1.]:
		box(41,Vector3(s*.927,.87,0),Vector3(.867,.083,.918))
		box(41,Vector3(0,.87,s*.404),Vector3(1.,.083,.106))
		can(Vector3(s*1.088,.917,-.256),.187,.069,burnt_sienna())
	box(48,Vector3(0,.763,0),Vector3(.991,.117,.831))
	for s: float in [-1.,1.]:
		box(48,Vector3(s*.476,.837,0),Vector3(.03,.134,.699))
		box(48,Vector3(0,.836,s*.34),Vector3(.926,.144,.023))
		drum(42,Vector3(s*.223,.952,-.385),.043,.083)
		tube(19,Vector3(s*.223-.053,1.,-.385),Vector3(s*.223+.053,1.,-.385),.014)
	tube(17,Vector3(0,.864,-.378),Vector3(0,1.303,-.378),.023)
	tube(17,Vector3(0,1.303,-.378),Vector3(0,1.303,.002),.023)
	tube(17,Vector3(0,1.303,0),Vector3(0,1.245,0),.026)
	drum(28,U*.912,.197,.18,Color("c5805f"),19,.208)
	drum(22,U*1.002,.188,.006)
	ring(17,U*1.005,.206,.01)
	tube(18,Vector3(.181,.96,0),Vector3(.438,.96,.155),.019)
	for i in 5:
		drum(42,Vector3(.887,.935+i*.028,.067),.117,.034,LINEN,18,.157)
	enamel_cup(Vector3(-.884,.919,.058),MAROON)
	hit("sink",U*1.142,Vector3(1.121,.737,.922))
	pop()
	group("Drop",Vector3(-12.147,1.247,-12.76))
	orb(74,O,Vector3(.014,.027,.014),W,7,4)
	group("KitchenWalls")
	push(Vector3(-3.002,0,-11.612),PI)
	block(66,U*.457,Vector3(1.058,.912,.773),LINEN)
	panel(Vector3(0,.438,.414),.875,.609,4)
	box(22,Vector3(0,.408,.464),Vector3(.696,.359,.026))
	for i in 4:
		ring(18,Vector3(.239 if i%2==0 else -.239,.929,.18 if i<2 else -.18),.134,.021)
		knob(Vector3(-.314+i*.206,.822,.419),.038)
	box(48,U*2.271,Vector3(1.229,.161,.89))
	box(48,U*2.727,Vector3(.538,.884,.581))
	pop()
	photo(Vector3(-2.357,1.846,-14.248),.72,.516,-T,true,3)
	hit("splice_print",Vector3(-2.398,1.846,-14.204),Vector3(.248,.613,.747))
	web(Vector3(-5.964,2.656,-11.219),1.206,.874,PI)
	web(Vector3(-6.112,2.639,-16.73),1.066,.847,.12)
	group("Refrigerator",Vector3(-2.922,0,-15.273),-T)
	solid(U*1.05,Vector3(1.072,2.109,.958))
	box(66,Vector3(0,1.047,-.127),Vector3(1.09,2.083,.72),CELADON)
	for s: float in [-1.,1.]:
		box(66,R*s*.506+U*1.064,Vector3(.078,2.048,.927),CELADON)
		box(66,Vector3(0,1.043+s*.982,0),Vector3(1.071,.101,.945),CELADON)
	panel(Vector3(0,1.778,.413),1.05,.573,66,LINEN,.091)
	for i in 4:
		box(48,Vector3(0,.219+i*.336,.339),Vector3(.961,.031,.211))
		can(Vector3(.246,.235+i*.336,.332),.193,.053,Color("6b7352"))
		for j in 4:
			orb(32,Vector3(rand(-.327,.311),.272+i*.336,.361),Vector3(.062,.059,.071),Color("6b7352"),7,4)
	push(Vector3(.504,.742,.454),.639)
	panel(-R*.495,.993,1.416,66,CELADON,.119)
	tube(48,Vector3(-.911,.231,.102),Vector3(-.911,.616,.102),.022)
	face(36,Vector3(-.52,.281,.068),R*.302,U*.396,CREAM,0.)
	tube(7,Vector3(-.514,.456,.071),Vector3(-.514,.456,.097),.034)
	text("14  NOV",Vector3(-.524,.318,.071),.061,INK,0.,0.,SERIF)
	pop()
	hit("fridge",Vector3(0,1.033,.631),Vector3(1.26,1.764,.833))
	group("Pantry",Vector3(-5.744,0,-16.552))
	block(1,U*1.217-F*.15,Vector3(1.751,2.434,.076))
	for side: float in [-1.,1.]:
		box(2,U*1.213+R*.871*side,Vector3(.068,2.43,.55))
	for j in 5:
		box(2,U*(.244+j*.446)+F*.061,Vector3(1.78,.054,.541))
		for i in 7:
			if j==2 and i in [2,3,4]:
				continue
			if rng.randf()>.85:
				continue
			can(Vector3((i-3)*.233,.277+j*.446,rand(.021,.16)),rand(.129,.319),rand(.061,.101),[GREEN,LINEN,WOOD,MAROON][i%4])
	hit("pantry",Vector3(0,1.952,.199),Vector3(1.533,.627,.466))
	group("Tin",Vector3(-5.744,1.169,-16.382))
	drum(73,U*.133,.176,.269,burnt_sienna())
	drum(36,U*.127,.179,.127,LINEN)
	text("CANELA",Vector3(0,.132,.182),.049,INK,0,0,DISPLAY)
	hit("tin",Vector3(0,.164,.09),Vector3(.678,.58,.614))
	group("TinLid",Vector3(-5.744,1.437,-16.382))
	drum(19,O,.184,.042)
	orb(20,U*.029,Vector3(.049,.029,.049))
	group("FuseA",Vector3(-5.744,1.398,-16.382))
	fuse()
	group("BackLight",Vector3(-4.468,2.874,-12.831))
	drum(17,U*.107,.211,.119,W,14,.101)
	orb(68,O,Vector3(.077,.116,.077))
	bulb("Light",-U*.197,Color("c2d3c9"),1.955,5.341,true)

func fuse() -> void:
	tube(42,-R*.114,R*.114,.043)
	for s: float in [-1.,1.]:
		tube(20,R*.086*s,R*.137*s,.047)
	text("15 A",F*.046,.034,INK)

func burnt_sienna() -> Color:
	return Color("b65b36")

func bathroom() -> void:
	group("Bathroom")
	for p in [[Vector3(4.49,1.418,-6.472),PI,4.41],[Vector3(2.32,1.418,-9.874),T,1.371],[Vector3(2.335,1.418,-6.748),T,.735]]:
		push(p[0],p[1])
		box(41,O,Vector3(p[2],2.764,.096),W,1.63)
		box(64,U*.565+F*.056,Vector3(p[2],.142,.026),GREEN)
		pop()
	push(Vector3(4.727,0,-9.946))
	block(42,U*.261,Vector3(3.053,.508,1.072),CELADON)
	box(22,U*.53,Vector3(2.82,.055,.876),BLUE)
	for s: float in [-1.,1.]:
		box(42,U*.564+R*s*1.438,Vector3(.161,.135,1.101))
		box(42,U*.558+F*s*.491,Vector3(2.911,.143,.131))
	tube(48,Vector3(1.4,.511,-.348),Vector3(1.4,2.347,-.348),.02)
	tube(48,Vector3(1.4,2.347,-.348),Vector3(1.108,2.314,-.252),.024)
	drum(17,Vector3(1.123,2.246,-.239),.11,.091,W,12,.046)
	tube(48,Vector3(-1.558,2.512,.572),Vector3(1.616,2.512,.572),.021)
	for i in 13:
		ring(19,Vector3(-.155+i*.137,2.469,.572),.058,.007,W,9,true)
	drape(Vector3(.618,2.441,.574),1.824,2.128,0,true,Color("92a48d"))
	pop()
	push(Vector3(3.487,0,-6.921),PI)
	solid(U*.434,Vector3(.661,.877,.94))
	drum(42,U*.186,.148,.373,LINEN,16,.203)
	orb(42,U*.391+F*.079,Vector3(.282,.219,.372))
	orb(23,U*.541+F*.109,Vector3(.211,.054,.29))
	ring(42,U*.543+F*.123,.237,.033,LINEN,22)
	box(42,Vector3(0,.789,-.219),Vector3(.612,.593,.228),LINEN)
	box(42,Vector3(0,1.119,-.219),Vector3(.641,.068,.247))
	knob(Vector3(.203,.964,-.091))
	pop()
	tube(19,Vector3(4.427,1.341,-6.674),Vector3(5.641,1.341,-6.674),.018)
	drape(Vector3(4.975,1.321,-6.685),.519,.76,PI,false,CELADON)
	web(Vector3(3.,2.559,-10.383),1.21,.828,.08)
	group("Vanity",Vector3(6.224,0,-8.138),-T,null,16)
	block(64,U*.398,Vector3(1.763,.787,.703))
	for s: float in [-1.,1.]:
		panel(Vector3(s*.422,.388,.368),.793,.659,6)
		knob(Vector3(s*.117,.552,.411))
	box(41,U*.842,Vector3(1.902,.107,.868))
	orb(42,U*.907+F*.078,Vector3(.607,.163,.327),LINEN,18,8)
	orb(21,U*1.026+F*.089,Vector3(.438,.056,.238),BLUE,16,6)
	tube(48,Vector3(0,.913,-.217),Vector3(0,1.212,-.217),.028)
	tube(48,Vector3(0,1.212,-.217),Vector3(0,1.212,.013),.027)
	for s: float in [-1.,1.]:
		drum(19,Vector3(.179*s,1.034,-.193),.041,.095)
	enamel_cup(Vector3(.711,.901,.014),LINEN)
	for i in 2:
		tube(6,Vector3(.719,.963,.01),Vector3(.667+i*.073,1.187,.044),.009)
	can(Vector3(-.691,.899,-.137),.204,.069,GREEN)
	for s: float in [-1.,1.]:
		box(18,Vector3(s*.871,1.828,-.334),Vector3(.071,1.308,.133))
		box(18,Vector3(0,1.828+s*.637,-.334),Vector3(1.807,.068,.139))
		box(19,Vector3(.826*s,1.828,-.288),Vector3(.017,1.213,.038))
		tube(48,Vector3(s*.692,2.681,-.31),Vector3(s*.692,2.681,-.133),.071)
	hit("mirror",Vector3(0,1.815,-.178),Vector3(1.718,1.164,.312),3.17)
	group("Fluorescent",Vector3(6.319,2.68,-8.138),-T)
	tube(71,-R*.691,R*.691,.042,-1.,W,14)
	bulb("Light",Vector3(0,-.113,.174),Color("d1f3e2"),0.,4.966,true)
	spot("Rim",Vector3(.5,-.036,.145),Vector3(-.176,-.706,3.73),Color("abd4d1"),.38,5.,39.)
	group("Mirror",Vector3(6.508,1.828,-8.138),-T,null,16)
	stage.set_script(preload("res://scripts/PlanarMirror.gd"))
	var surface := MeshInstance3D.new()
	surface.name = "Glass"
	var shape := QuadMesh.new()
	shape.size = Vector2(1.664,1.213)
	surface.layers = 16
	surface.mesh = shape
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add(surface)
	var view := SubViewport.new()
	view.name = "Reflection"
	view.size = Vector2i(768,432)
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	view.handle_input_locally = false
	view.positional_shadow_atlas_size = 1024
	add(view)
	var lens := Camera3D.new()
	lens.name = "Lens"
	lens.near = .041
	lens.far = 35.
	lens.cull_mask = 33
	add(lens,view)
	mist("Condensation",Vector3(0,0,2.),Vector3(4.04,2.746,4.392),.018)

func study() -> void:
	group("Study")
	window(Vector3(4.894,1.689,-.428),PI,1.799,1.742)
	bookcase(Vector3(6.419,0,-2.241),-T,2.711,false)
	bookcase(Vector3(2.623,0,-1.136),T,1.309,false)
	table(Vector3(4.421,0,-3.776),2.769,1.042,.84,67)
	chair(Vector3(3.014,0,-5.652),.46)
	push(Vector3(4.421,.844,-3.776),PI)
	box(75,Vector3(0,.009,0),Vector3(1.122,.017,.833),GREEN)
	box(18,U*.079,Vector3(.597,.126,.441))
	box(18,Vector3(0,.179,-.097),Vector3(.553,.173,.258))
	tube(23,Vector3(-.321,.257,-.114),Vector3(.321,.257,-.114),.056)
	for s: float in [-1.,1.]:
		tube(48,Vector3(.3*s,.257,-.114),Vector3(.36*s,.257,-.114),.034)
		drum(17,Vector3(.182*s,.267,-.036),.07,.018)
	for row in 4:
		for col in 11:
			var key := Vector3((col-5)*.041+row*.009,.197-.016*row,.047+row*.042)
			drum(19,key,.018,.018,W,8)
			drum(36,key+U*.009,.014,.004,CREAM,8)
	box(23,Vector3(0,.149,.231),Vector3(.273,.013,.037))
	push(Vector3(0,.339,-.171),0.,-.207)
	box(36,U*.047,Vector3(.24,.226,.004))
	text("COMUNICADO\n14 • 11 • 06",U*.069+F*.004,.023,INK)
	pop()
	hit("typewriter",U*.287,Vector3(.72,.445,.653))
	papers(Vector3(-.568,0,.116),7,.178)
	papers(Vector3(-.987,.013,-.197),3,-.64)
	book_stack(Vector3(-1.119,.011,.186),5,.135)
	hit("bill",Vector3(-.814,.112,0),Vector3(.772,.309,.947))
	tape_deck(Vector3(.893,.012,-.041),-.06)
	cassette(Vector3(1.073,.014,.231),-.32)
	hit("recorder",Vector3(.933,.205,-.023),Vector3(.744,.441,.769))
	drum(19,Vector3(.493,.034,-.264),.121,.05)
	tube(19,Vector3(.489,0,-.264),Vector3(.515,.553,-.346),.021)
	tube(19,Vector3(.515,.553,-.346),Vector3(.387,.591,-.178),.021)
	orb(64,Vector3(.386,.592,-.178),Vector3(.219,.136,.129))
	orb(42,Vector3(.385,.535,-.177),Vector3(.139,.056,.082),LINEN)
	pop()
	bulb("DeskLight",Vector3(4.033,1.338,-3.589),Color("ffbc77"),0.,3.06,true)
	for s: float in [-1.,1.]:
		block(67,Vector3(4.42+s*1.006,.404,-3.783),Vector3(.682,.802,.894))
		for i in 3:
			if s>0 and i==2:
				continue
			push(Vector3(4.42+s*1.006,.189+i*.224,-4.249),PI)
			panel(O,.632,.2)
			knob(F*.047)
			pop()
	group("DeskDrawer",Vector3(5.426,.64,-4.253),PI)
	panel(O,.638,.221)
	knob(F*.041)
	tube(19,Vector3(-.16,0,.034),Vector3(-.16,0,.052),.032)
	box(23,Vector3(-.16,0,.054),Vector3(.011,.043,.003))
	box(0,Vector3(0,-.091,-.227),Vector3(.58,.029,.439))
	for s: float in [-1.,1.]:
		box(0,Vector3(s*.276,-.023,-.212),Vector3(.029,.156,.426))
	papers(Vector3(.083,-.076,-.223),3)
	hit("drawer",Vector3(0,.037,.084),Vector3(.839,.448,.424))
	group("FuseB",Vector3(5.426,.63,-4.021),PI)
	fuse()
	group("EstateMap",Vector3(4.467,1.857,-6.106))
	panel(O,2.74,1.636,67)
	face(36,F*.028,R*2.594,U*1.481,LINEN,0.)
	var plan = preload("res://scripts/SitePlan.gd")
	for trail in plan.curves():
		var last := O
		for v in trail:
			var p := Vector3(v.x*.0043,-v.y*.0043,.03)
			if last!=O:
				beam(2,last,p,.012,.002,DARK)
			last = p
	for id in plan.PLACES:
		var a: Vector3 = plan.point(id)
		var pt := Vector3(a.x*.0043,-a.z*.0043,.031)
		tube(19,pt,pt+F*.027,.004)
		orb(7,pt+F*.029,Vector3.ONE*.018,Color("ec6041"),7,4)
	text("SANTA\nMÔNICA",Vector3(-.967,.435,.037),.093,INK,0,0,DISPLAY)
	text("N\n|\nS",Vector3(.988,-.33,.037),.07,INK)
	hit("map",F*.11,Vector3(2.592,1.465,.271))
	group("Clippings",Vector3(6.592,1.746,-4.631),-T)
	box(2,O,Vector3(1.963,1.384,.064))
	for i in 8:
		push(Vector3((i%4-1.5)*.44,.321-(i/4)*.562,.038+i*.005),0,0,rand(-.16,.16))
		face(36,O,R*.42,U*.536,LINEN,0.)
		text(["BUSCAS","SEM PISTAS","MENINA","A NOITE","AS CHUVAS","INQUÉRITO","SÍTIO","APAGÃO"][i],U*.19+F*.003,.047,INK,0,0,SERIF)
		for j in 13:
			face(36,U*(.117-j*.025)+F*.003,R*rand(.219,.366),U*.006,IRON)
		orb(7,Vector3(0,.232,.014),Vector3.ONE*.017)
		pop()
	hit("press",F*.083,Vector3(2.,1.429,.31))
	web(Vector3(-.497,.971,.09),1.009,.444)
	group("OfficeRug")
	face(54,Vector3(4.34,.012,-3.24),R*2.82,-F*3.53,W,0.)

func service() -> void:
	group("Service")
	fixed_door(Vector3(4.506,0,-16.725),0.,1.716,"basement",DARK)
	for j in 3:
		beam(1,Vector3(3.493,.447+j*.586,-16.512),Vector3(5.464,.821+j*.44,-16.519),.155,.043)
	for j in 5:
		crate(Vector3(7.44+j*.83,0,-16.428),rand(.64,.726),rand(-.101,.113))
		if j%2==0:
			crate(Vector3(7.44+j*.83,.676,-16.432),.632,rand(-.127,.219),false)
	for j in 4:
		tube(28,Vector3(2.621+j*.201,2.664,-12.361),Vector3(2.621+j*.201,2.664,-16.713),.064)
		tube(28,Vector3(2.621+j*.201,.042,-16.713),Vector3(2.621+j*.201,2.664,-16.713),.064)
	chair(Vector3(3.152,0,-11.502),.257)
	papers(Vector3(3.146,.483,-11.503),8)
	hit("inventory",Vector3(3.122,.721,-11.489),Vector3(.861,.597,.812))
	web(Vector3(3.811,2.592,-16.241),1.577,.996)
	road_sign("PORÃO",Vector3(4.531,2.018,-16.621),1.121,0,false)
	group("Corridor")
	window(Vector3(.276,1.677,-16.785),0.,1.731,1.856)
	for s: float in [-1.,1.]:
		for j in (3 if s<0. else 0):
			# The first photograph hangs above the exchange. Its lower frame
			# clears both bells and the receiver even when the player answers.
			var point := Vector3(2.504*s,1.772+j*.084,-4.423-j*.647)
			if s<0. and j==0:
				point += Vector3(0,.412,-.108)
			photo(point,.419,.605,-T*s,j!=0,[-1,0,2][j] if s>0 else [3,1,-1][j])
		for j in 3:
			photo(Vector3(2.017*s,1.866,-14.303-j*.779),.722,.552,-T*s,j==1,[1,2,3][j] if s>0 else [-1,0,1][j])
	hit("station_print",Vector3(1.97,1.866,-15.082),Vector3(.251,.718,.715))
	mist("CrossLight",Vector3(.015,1.522,-11.665),Vector3(3.999,2.946,4.299),.034)
	web(Vector3(-1.523,2.578,-16.82),1.111,.837)
	group("Breaker",Vector3(1.846,1.534,-10.117),-T)
	block(17,O,Vector3(1.216,1.526,.371))
	box(18,F*.207,Vector3(1.029,1.339,.083))
	for i in 5:
		var x := -.367+i*.181
		box(14,Vector3(x,-.298,.272),Vector3(.131,.376,.083))
		box(18,Vector3(x,-.277,.322),Vector3(.07,.186,.044))
		box(19,Vector3(x,-.249,.368),Vector3(.077,.073,.043))
		tube(28,Vector3(x,.603,.171),Vector3(x,1.624,.091),.017)
	for s: float in [-1.,1.]:
		var x := s*.214
		box(14,Vector3(x,.264,.291),Vector3(.374,.274,.102))
		box(18,Vector3(x,.287,.337),Vector3(.264,.091,.061))
		for i in [-1.,1.]:
			box(19,Vector3(x+i*.131,.284,.368),Vector3(.033,.142,.084))
		text("15 A",Vector3(x,.166,.353),.042,INK)
	text("QUADRO  II    /    ESCADA",Vector3(0,.556,.258),.065,CREAM)
	hit("breaker",F*.319,Vector3(1.194,1.478,.596))
	bulb("Red",Vector3(0,.065,.522),Color("cd341b"),.147,1.52)
	group("FuseSockets",Vector3(1.461,1.826,-10.117),-T)
	for s: float in [-1.,1.]:
		push(R*s*.214)
		fuse()
		pop()
	orb(70,Vector3(0,-.216,.046),Vector3.ONE*.034)
	group("HallPower")
	for point in [Vector3(.04,2.846,-1.932),Vector3(.244,2.865,-10.71),Vector3(.083,2.867,-14.32)]:
		tube(19,point,point+U*.313,.018)
		drum(18,point,.246,.116,W,15,.126)
		orb(68,point-U*.126,Vector3(.078,.141,.078))
		bulb("Lamp",point-U*.265,Color("ffcf8e"),2.93,5.478,true)
	group("GlassEyes",Vector3(0,1.54,-6.621),0,null,32)
	for side: float in [-1.,1.]:
		orb(70,Vector3(.043*side,.012-.009*side,.197),Vector3(.016,.008,.008),W,9,5)

func reflections() -> void:
	group("ReflectedLucas",Vector3(4.864,0,-8.138),T,null,32)
	var skin := Color("735441")
	var denim := Color("2e383e")
	for s: float in [-1.,1.]:
		tube(75,Vector3(.101*s,.987,0),Vector3(.118*s,.132,0),.109,.069,COAL,11)
		orb(75,Vector3(.118*s,.071,.042),Vector3(.086,.09,.16),COAL)
		tube(75,Vector3(.176*s,1.416,0),Vector3(.288*s,1.11,.041),.108,.077,denim,12)
		var wrist := Vector3(.196*s,1.123+s*.102,.262)
		tube(75,Vector3(.287*s,1.111,.044),wrist,.083,.06,denim,11)
		orb(36,wrist+F*.037,Vector3(.064,.076,.072),skin)
	tube(75,U*.895,U*1.417,.193,.234,denim,17)
	orb(75,U*1.396,Vector3(.289,.137,.207),denim,16,8)
	tube(36,U*1.436,U*1.65,.081,-1,skin,11)
	orb(36,U*1.674,Vector3(.113,.155,.122),skin,18,12)
	orb(75,Vector3(0,1.675,-.09),Vector3(.149,.207,.178),denim,16,12)
	orb(75,Vector3(0,1.786,.054),Vector3(.147,.066,.131),denim,18,8)
	for side: float in [-1.,1.]:
		orb(75,Vector3(.111*side,1.646,.01),Vector3(.041,.164,.122),denim,14,8)
	orb(75,Vector3(0,1.741,-.022),Vector3(.127,.111,.135),INK,16,9)
	orb(75,Vector3(0,1.685,-.062),Vector3(.117,.134,.086),INK,14,8)
	orb(36,Vector3(0,1.651,.114),Vector3(.016,.033,.019),skin)
	orb(75,Vector3(0,1.585,.057),Vector3(.083,.066,.056),DARK)
	for s: float in [-1.,1.]:
		orb(36,Vector3(.112*s,1.654,.005),Vector3(.018,.034,.018),skin)
		orb(23,Vector3(.044*s,1.687,.111),Vector3(.021,.008,.004))
		beam(75,Vector3(.016*s,1.71,.113),Vector3(.066*s,1.721,.097),.009,.008,DARK)
		beam(75,Vector3(.139*s,1.529,.072),Vector3(.021*s,1.277,.234),.072,.029,COAL)
	tube(17,Vector3(.187,1.236,.231),Vector3(.187,1.236,.449),.039,.055)
	tube(48,Vector3(.187,1.236,.449),Vector3(.187,1.236,.473),.057)
	group("Presence",Vector3(3.66,0,-8.171),T,null,32)
	var person := FIGURE.instantiate()
	person.scene_file_path = ""
	person.visible = true
	person.scale = Vector3(1.291,1.301,1.166)
	person.get_node("Head").position.x = -.104
	person.get_node("Head").rotation.z = .329
	person.get_node("Head").scale = Vector3(.244,.362,.24)
	person.get_node("Collar").position.x = -.033
	person.get_node("Collar").scale = Vector3(.59,.283,.351)
	add(person)
	for part in person.get_children():
		part.owner = root
		part.layers = 32
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	group("MoonBounce")
	for p in [Vector3(-4.37,2.164,-2.96),Vector3(-4.974,2.01,-8.334),Vector3(-4.513,2.11,-13.24),
			Vector3(4.427,2.09,-3.42),Vector3(4.652,2.214,-8.381),Vector3(4.101,2.374,-13.14),
			Vector3(-.68,2.06,-7.287),Vector3(-.88,2.021,-11.862)]:
		var fill := bulb("Bounce",p,Color("94b3d2"),.746,4.3)
		fill.light_volumetric_fog_energy = 0.
		fill.light_specular = .21
	group("Probes")
	for pos in [Vector3(4.47,1.618,-8.331),Vector3(-4.47,1.541,-8.513),Vector3(-4.309,1.43,-13.658)]:
		var probe := ReflectionProbe.new()
		probe.position = pos
		probe.size = Vector3(4.49,3.115,4.448)
		probe.box_projection = true
		probe.interior = true
		probe.intensity = .39
		probe.max_distance = 8.1
		probe.cull_mask = 1
		add(probe)
