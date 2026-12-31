extends "res://tools/NightForge.gd"
## A fictional estate pistol. The foyer display and the view model use the
## same geometry. Only the view model includes Lucas's gloved hand.
const STEEL_EDGE := Color("95a5ab")
const HAND := Color("714834")
const SEAM := Color("dbab72")
const TIMBER := Color("a65c2c")
const SLEEVE := Color("728684")
const FLANGE := Color("abb7ad")

func weapon() -> void:
	prepare("Sidearm")
	pivot("Frame",O)
	_frame()
	pivot("Slide",O)
	_slide()
	pivot("Magazine",O)
	_magazine()
	pivot("Hand",O)
	_hand()
	finish("res://scenes/Sidearm.tscn")

func _frame() -> void:
	box(STEEL,Vector3(0,-.023,-.046),Vector3(.037,.018,.203),W,.152)
	box(STEEL,Vector3(0,-.029,.018),Vector3(.033,.019,.108),STEEL_EDGE,.093)
	box(VOID,Vector3(0,-.0148,-.035),Vector3(.042,.002,.194))
	# Trigger guard folded in five segments and an inset brass trigger.
	var profile := [Vector3(0,-.03,-.068),Vector3(0,-.052,-.065),
		Vector3(0,-.062,-.059),Vector3(0,-.066,-.038),
		Vector3(0,-.063,-.015),Vector3(0,-.054,.002)]
	for j in range(profile.size()-1):
		beam(STEEL,profile[j],profile[j+1],.005,.018)
	strand(19,[Vector3(0,-.03,-.019),Vector3(0,-.042,-.024),
		Vector3(0,-.05,-.022),Vector3(0,-.056,-.016)],[.006,.004,.003,.002],BRONZE,10)
	push(Vector3(0,-.028,.022),0,-.237)
	box(STEEL,Vector3(0,-.047,0),Vector3(.031,.105,.057),W,.134)
	for s:float in [-1.,1.]:
		var x := s*.016
		box(63,Vector3(x,-.052,.001),Vector3(.009,.085,.052),TIMBER,.061)
		tube(63,Vector3(x,-.092,.026),Vector3(x,-.012,.026),.004,-1,TIMBER,9)
		for j in 18:
			var y := -.021-j*.0039
			for t:float in [-1.,1.]:
				beam(75,Vector3(s*.0204,y-.003,t*.017),Vector3(s*.0204,y+.004,-t*.017),.00074,.00074,Color("754221"))
		for y:float in [-.019,-.085]:
			tube(19,Vector3(x,y,0),Vector3(s*.0216,y,0),.0034)
		tube(19,Vector3(x,-.052,0),Vector3(s*.0214,-.052,0),.011,-1,BRONZE,18)
		tube(STEEL,Vector3(x,-.052,0),Vector3(s*.0217,-.052,0),.0084,-1,W,15)
		beam(19,Vector3(s*.022,-.058,0),Vector3(s*.022,-.046,0),.002,.003)
	pop()
	for s:float in [-1.,1.]:
		for z:float in [-.048,-.004,.037]:
			tube(19,Vector3(.017*s,-.023,z),Vector3(.0196*s,-.023,z),.0025)
		box(19,Vector3(s*.019,-.023,.021),Vector3(.004,.004,.026),GOLD)
		orb(STEEL,Vector3(.018*s,-.026,.049),Vector3(.006,.009,.011),STEEL_EDGE)
	# Hammer, beavertail and the round keeper crest.
	box(STEEL,Vector3(0,-.029,.069),Vector3(.029,.006,.032),FLANGE,.071)
	ring(19,Vector3(0,-.004,.072),.009,.003,BRONZE,16,true)
	beam(STEEL,Vector3(0,-.031,.049),Vector3(0,-.01,.073),.012,.009)
	orb(STEEL,Vector3(0,-.021,.066),Vector3(.011,.012,.007),FLANGE,12,6)
	rivet(Vector3(0,-.022,.073),.0042)

func _slide() -> void:
	# Bevels are real faces so rain, torch and muzzle light skim the edges.
	var cross_section := [Vector2(-.022,-.014),Vector2(.022,-.014),
		Vector2(.022,.0085),Vector2(.016,.015),Vector2(.011,.018),
		Vector2(-.011,.018),Vector2(-.016,.015),Vector2(-.022,.0085)]
	var rear := .059
	var muzzle := -.165
	for j in cross_section.size():
		var edge:Vector2 = cross_section[j]
		var next:Vector2 = cross_section[(j+1)%cross_section.size()]
		var a := Vector3(edge.x,edge.y,muzzle)
		var b := Vector3(next.x,next.y,muzzle)
		var line := F*(rear-muzzle)
		quad(STEEL,a,b,b+line,a+line,W if j not in [2,6] else STEEL_EDGE,
			Vector2(edge.distance_to(next)*9.,1.531),Vector2(.071*j,0))
	box(STEEL,Vector3(0,-.002,-.053),Vector3(.0439,.02395,.2243),W,.07)
	box(STEEL,Vector3(0,.011,-.053),Vector3(.0309,.012,.2241),STEEL_EDGE,.131)
	box(STEEL,Vector3(0,.014,-.053),Vector3(.022,.008,.2246),W,.111)
	for s:float in [-1.,1.]:
		box(19,Vector3(s*.011,.0178,-.063),Vector3(.00069,.00065,.196),BRONZE)
		box(19,Vector3(s*.022,-.0095,-.051),Vector3(.00052,.00067,.214),Color("b8a074"))
		for j in 11:
			var z := .0094+j*.00435
			var a := Vector3(s*.022,-.009,z)
			beam(VOID,a,a+Vector3(0,.017,-.006),.0022,.0013)
			beam(STEEL,a+F*.001,a+Vector3(-.0002*s,.017,-.005),.0008,.0012,STEEL_EDGE)
		for j in 5:
			box(STEEL,Vector3(s*.022,.001,-.148+j*.005),Vector3(.001,.015,.002),FLANGE)
		# Symmetric etched sprigs, tiny even when held up to the light.
		for j in 7:
			var a := Vector3(s*.0221,-.005,-.123+.007*j)
			beam(19,a,a+F*.007,.00045,.00052,BRONZE)
			beam(19,a,a+U*(.002+.003*sin(j*.5))+F*.004,.00054,.00068,GOLD)
			beam(19,a+U*.003,a+U*.002+F*.004,.0005,.00042,BRONZE)
	var rim := Vector3(0,.0009,-.166)
	tube(STEEL,rim+F*.004,rim-F*.005,.013,.012,FLANGE,28)
	tube(VOID,rim,rim-F*.0054,.0086,-1,W,24)
	ring(19,rim-F*.0052,.0104,.00067,BRONZE,20,true)
	tube(STEEL,rim-U*.019,rim-U*.019-F*.002,.0055,-1,W,18)
	var port := Vector3(.009,.014,-.044)
	box(VOID,port,Vector3(.024,.009,.053))
	tube(STEEL,port-U*.006-F*.023,port-U*.006+F*.023,.0113,-1,Color("dee6dc"),16)
	for i in 4:
		box(19,port+Vector3(.01,-.005,-.023+.004*i),Vector3(.004,.007,.001),BRONZE)
	# Three luminous dots line up at eye height while aiming.
	box(STEEL,Vector3(0,.0193,.039),Vector3(.036,.005,.02),STEEL_EDGE,.031)
	for s:float in [-1.,1.]:
		var bed := Vector3(.0113*s,.024,.042)
		box(STEEL,bed,Vector3(.011,.009,.013),W,.021)
		orb(RAD,bed+F*.0067,Vector3(.00158,.00165,.00049),W,12,6)
		for j in 4:
			box(VOID,bed+Vector3(.001*s,.0045,.004-j*.00235),Vector3(.008,.00045,.00064))
	var sight := Vector3(0,.023,-.153)
	box(STEEL,sight,Vector3(.0054,.012,.013),W,.021)
	orb(AMBER,sight+F*.0068+U*.001,Vector3(.00125,.00121,.00047),W,12,6)
	for i in 9:
		box(VOID,Vector3(0,.0088-.00239*i,.05932),Vector3(.022,.0007,.00048))
	rivet(Vector3(0,-.005,.0595),.0032)

func _magazine() -> void:
	push(Vector3(0,-.028,.022),0,-.237)
	box(STEEL,Vector3(0,-.065,0),Vector3(.021,.082,.04),W,.093)
	box(STEEL,Vector3(0,-.102,0),Vector3(.041,.009,.062),FLANGE,.114)
	box(75,Vector3(0,-.108,0),Vector3(.04,.004,.06),HAND)
	pop()

func _hand() -> void:
	# Right hand in a worn driving glove, curled along the grip. The trigger
	# finger stays outside the guard until the shooting animation.
	orb(75,Vector3(.031,-.075,.062),Vector3(.028,.043,.048),HAND,25,14)
	push(Vector3(.028,-.073,.063),.287,T+.27)
	form(75,[Vector4(-.041,.015,.025,0),Vector4(-.006,.031,.044,0),Vector4(.029,.037,.04,.005),
		Vector4(.061,.032,.037,.003),Vector4(.118,.036,.036,0)],HAND,32,6,.002)
	for j in 5:
		var q := Vector3(0,.026+.004*j,.004)
		band(75,q,.0359,.04,.0018,COAL)
	band(19,Vector3(0,.052,.003),.032,.037,.001,BRONZE)
	form(COAT,[Vector4(.058,.044,.039,0),Vector4(.066,.049,.046,.002),
		Vector4(.085,.046,.041,.003),Vector4(.1,.055,.049,.001),
		Vector4(.153,.05,.056,.004),Vector4(.221,.075,.07,0),
		Vector4(.313,.082,.072,-.003)],SLEEVE,40,11,.003)
	band(75,Vector3(0,.064,.003),.048,.042,.0018,COAL)
	for j in 2:
		band(75,Vector3(0,.086+.003*j,.003),.047,.044,.001,SEAM)
	tube(19,Vector3(-.045,.074,.0),Vector3(-.052,.074,.0),.007,-1,BRONZE,14)
	pop()
	for j in 3:
		var a := Vector3(.042,-.069-j*.018,.038+j*.009)
		strand(75,[a,a+Vector3(.001,-.0006,-.027),a+Vector3(-.011,.001,-.039),
			a+Vector3(-.047,.002,-.043),a+Vector3(-.065,.006,-.034),a+Vector3(-.068,.01,-.014)],
			[.011,.012,.011,.011,.01,.0094],HAND,14)
		strand(75,[a+Vector3(.01,.001,0),a+Vector3(.011,.002,-.021),a+Vector3(.005,.001,-.031)],
			[.001,.001,.0006],SEAM)
	var palm := Vector3(.019,-.067,.09)
	strand(75,[palm,Vector3(-.014,-.061,.086),Vector3(-.027,-.039,.069),
		Vector3(-.029,-.034,.032),Vector3(-.027,-.029,.007)],[.023,.024,.016,.014,.011],HAND,20)
	strand(75,[Vector3(-.023,-.051,.094),Vector3(-.04,-.036,.067),Vector3(-.039,-.031,.029)],
		[.001,.001,.0006],SEAM,8)
	for i in 8:
		var p := Vector3(-.025,-.035,.076-.004*i)
		beam(75,p-U*.006-R*.012,p+U*.009-R*.013,.0014,.0013,COAL)
	pivot("Index",Vector3(.036,-.051,.042))
	strand(75,[O,Vector3(.003,.002,-.027),Vector3(.001,.006,-.052),
		Vector3(-.004,.009,-.073),Vector3(-.009,.009,-.09)],[.015,.013,.011,.01,.008],HAND,16)
	strand(75,[Vector3(.014,.003,0),Vector3(.014,.004,-.026),Vector3(.01,.008,-.051)],
		[.0008,.001,.0004],SEAM,8)

func holster() -> void:
	prepare("Holster")
	pivot("Shelf",O)
	# A small votive case bracketed to the right-hand stair post, with velvet
	# lining and a crest reused at the ammunition caches.
	box(63,Vector3(0,-.029,0),Vector3(.509,.058,.247))
	for s:float in [-1.,1.]:
		beam(19,Vector3(.075*s,-.217,-.134),Vector3(.075*s,-.044,.072),.022,.022,BRONZE)
		box(19,Vector3(.075*s,-.139,-.126),Vector3(.033,.236,.021))
		rivet(Vector3(.075*s,-.211,-.114),.009)
	solid(Vector3(0,.114,0),Vector3(.461,.309,.199))
	box(75,Vector3(0,.148,-.06),Vector3(.454,.295,.09),HAND)
	box(LINER,Vector3(0,.153,-.011),Vector3(.416,.247,.016),Color("ab6c60"))
	for s:float in [-1.,1.]:
		var x := .209*s
		box(63,Vector3(x,.148,.001),Vector3(.034,.294,.034))
		box(19,Vector3(x-s*.014,.148,.02),Vector3(.004,.267,.005),BRONZE)
		for y:float in [.018,.278]:
			rivet(Vector3(x,y,.019),.009)
		for i in 2:
			var pt := Vector3(s*(.164+.045*i),.037,.077)
			var h := .081+.031*i+.029*s
			drum(19,pt,.027,.019,W,14)
			drum(BONE,pt+U*h*.5,.018,h,CREAM)
			orb(LAMP,pt+U*(h+.009),Vector3(.005,.014,.005),W,12,7)
	for y:float in [.018,.278]:
		box(63,Vector3(0,y,.002),Vector3(.395,.034,.038))
		box(19,Vector3(0,y,.021),Vector3(.395,.003,.004))
	box(LINER,Vector3(0,.019,.057),Vector3(.443,.037,.112))
	for x:float in [-.111,.022]:
		tube(19,Vector3(x,.187,-.011),Vector3(x,.187,.063),.005)
		tube(19,Vector3(x,.187,.063),Vector3(x,.201,.063),.006,.004)
	text("S   •   M      /      1 9 3 2",Vector3(-.061,.073,.002),.019,CREAM,0,0,DISPLAY)
	bulb("Candle",Vector3(-.098,.317,.222),Color("ffb561"),1.65,1.83)
	pivot("Pistol",Vector3(.026,.229,.033)).rotation.y = T
	stage.scale = Vector3.ONE*1.21
	_frame()
	_slide()
	_magazine()
	hit("pistol",Vector3(-.01,-.051,-.025),Vector3(.356,.318,.388),2.64)
	finish("res://scenes/Holster.tscn")
