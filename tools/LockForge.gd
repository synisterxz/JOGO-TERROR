extends "res://tools/NightForge.gd"
## A keeper made of the house's ironwork. His overcoat is held shut with
## pieces of the basement door. +Z is the face, boot soles are y = 0.
const VERDE := Color("688680")
const UMBER := Color("7c513d")
const SACK := Color("aca292")
const TANNIN := Color("864338")
const SALT := Color("cab592")
const OIL := Color("474448")

func bake() -> void:
	prepare("Lock")
	rng.seed = 753026
	var chest := pivot("Chest",U*1.025)
	_coat()
	_apron()
	_spine()
	_helmet(chest)
	for side:float in [-1.,1.]:
		_leg(side)
		_arm(chest,side)
	finish("res://scenes/Lock.tscn")

func _coat() -> void:
	# The shoulders pull in different directions. One sleeve has a heavy
	# guard where the rusty lock used to be fastened to a door frame.
	form(COAT,[Vector4(-.478,.296,.203,-.063),Vector4(-.316,.303,.209,-.041),
		Vector4(-.141,.269,.211,-.021),Vector4(.053,.228,.192,0),Vector4(.129,.219,.165,.01),
		Vector4(.195,.224,.174,.007),Vector4(.347,.237,.207,.009),Vector4(.485,.276,.222,.015),
		Vector4(.578,.332,.212,.032),Vector4(.689,.367,.191,.029),
		Vector4(.761,.321,.172,.015),Vector4(.798,.228,.144,.02),
		Vector4(.853,.149,.14,.045),Vector4(.871,.091,.061,.059)],VERDE,56,12,.011,.109,false,.51)
	form(TAR,[Vector4(-.143,.225,.192,0),Vector4(.219,.218,.169,.024),
		Vector4(.579,.178,.195,.054),Vector4(.72,.137,.131,.065),Vector4(.891,.109,.108,.084)],SACK,30,7,.008)
	for s:float in [-1.,1.]:
		var a := Vector3(s*.163,.797,.131)
		var b := Vector3(s*.264,.65,.218)
		var c := Vector3(s*.176,.535,.237)
		var d := Vector3(s*.138,.403,.243)
		quad(COAT,a,b,c,d,SALT)
		beam(75,a,b,.016,.012,UMBER)
		beam(75,b,c,.016,.013,UMBER)
		strand(COAT,[Vector3(.101*s,.821,.18),Vector3(.067*s,.741,.196),
			Vector3(.173*s,.623,.251),Vector3(.226*s,.597,.218)],[.027,.035,.048,.021],SACK,9)
		for i in 7:
			var upper := Vector3(s*.223,.212+.058*i,.095)
			strand(75,[upper,upper+Vector3(s*.038,.023,.054),upper+Vector3(s*.013,.052,.117)],
				[.003,.017,.002],UMBER,6)
		for i in 8:
			var a1 := Vector3(s*rand(.144,.237),rand(.702,.793),rand(-.105,.067))
			var b1 := a1+Vector3(s*rand(-.042,.089),rand(.069,.19),rand(-.1,.035))
			strand(TAR,[a1,a1.lerp(b1,.48)+F*.041,b1],[.026,.012,.003],SACK)
	# Short steel collar with the fixing lugs and hand-sewn seam.
	for ring_i in 3:
		band(STEEL,Vector3(0,.788+.034*ring_i,.061),.183-.008*ring_i,.178,.017,SALT)
	for i in 8:
		var p := Vector3(.129-.256*i/7.,.776+.011*sin(i),.237)
		rivet(p,.008)
	orb(TAR,Vector3(0,.829,.084),Vector3(.124,.146,.131),SALT,21,10)

func _apron() -> void:
	# Hand-shaped oiled canvas surface bows away from the knees at the hem.
	var rows:Array[PackedVector3Array] = []
	for row in 16:
		var strip := PackedVector3Array()
		var t := row/15.
		for col in 17:
			var u := (col-8)/8.
			var width := lerpf(.233,.143,smoothstep(.58,.99,t))
			var torn := (.026*sin(col*3.27)+.022*sin(col*.9)+.208*smoothstep(.41,1.,absf(u)))*(1.-smoothstep(.0,.29,t))
			var z := .245+.102*pow(1.-t,2.)-.056*sin(t*PI)+.017*cos(col*1.24+.87*t)-.037*u*u
			if t>.61:
				z += .035
			strip.append(Vector3(u*width,-.621+1.275*t+torn,z))
		rows.append(strip)
		if row>0:
			for j in 16:
				if row==1 and j in [2,5,11,13]:
					continue
				var col := SACK.lerp(TANNIN,clampf(.11+pow(1.-t,2.)*.63+.114*sin(j*.73)*cos(row),0.,1.))
				quad(COAT,rows[row-1][j],rows[row-1][j+1],strip[j+1],strip[j],col)
		for idx in [0,16]:
			if row>0:
				tube(75,rows[row-1][idx],strip[idx],.006,-1.,UMBER,5)
	for i in 12:
		var q:Vector3 = rows[0][i+2]
		var tip := q+Vector3(rand(-.034,.052),rand(-.19,-.04),rand(-.026,.043))
		strand(COAT,[q,q.lerp(tip,.6)+F*.019,tip],[.019,.013,.001],TANNIN,5)
	for s:float in [-1.,1.]:
		var stud := Vector3(s*.127,.625,.273)
		beam(75,stud,Vector3(s*.203,.79,.147),.069,.024,UMBER)
		beam(75,Vector3(s*.203,.79,.147),Vector3(s*.217,.799,-.065),.065,.022)
		rivet(stud,.023)
		for i in 8:
			var p := stud+Vector3(.011*s*i,.019*i+.001,-.015*i)
			tube(19,p,p+U*.006,.002,-1.,SALT,5)
	# A pair of diagonal apron straps. The brass disks share the sun motif
	# with the storage rooms but the rays are bent like an old strike plate.
	for i in 3:
		band(75,Vector3(0,.078+i*.029,.034),.255,.226,.022,TEA,25)
	for side:float in [-1.,1.]:
		for h:float in [.067,.151]:
			beam(19,Vector3(side*.096,h,.286),Vector3(side*.096,.11,.286),.019,.019)
		beam(STEEL,Vector3(.096*side,.066,.286),Vector3(.096*side,.158,.286),.015,.018,BRONZE)
		for j in 3:
			rivet(Vector3(.118*side+j*side*.032,.108,.259-j*.006),.011)
	for h:float in [.069,.154]:
		beam(STEEL,Vector3(-.095,h,.286),Vector3(.095,h,.286),.016,.02,BRONZE)
	var sun := Vector3(0,.422,.29)
	ring(19,sun,.105,.009,TEA,24,true)
	for i in 12:
		var r := U*cos(i*TAU/12.)+R*sin(i*TAU/12.)
		beam(19,sun+r*.046,sun+r*(.084 if i%2 else .131),.011,.007,TEA)
	orb(STEEL,sun,Vector3(.054,.057,.019),BRONZE,17,8)
	rivet(sun+F*.018,.014)
	cord(STEEL,Vector3(.23,.113,.138),Vector3(-.149,.182,.251),.12,.011,BRONZE,14)

func _spine() -> void:
	for s:float in [-1.,1.]:
		beam(75,Vector3(.22*s,.774,-.101),Vector3(-.154*s,.138,-.174),.071,.029,TEA)
		for j in 5:
			var p := Vector3(.211*s,.69-j*.099,-.142)
			strand(STEEL,[p+R*.057*s+F*.137,p+F*.018,p-R*.113*s-U*.047-F*.067],
				[.009,.023,.008],UMBER,6)
	box(STEEL,Vector3(0,.403,-.215),Vector3(.114,.747,.071),UMBER)
	for j in 9:
		var at := Vector3(0,.116+j*.073,-.264)
		box(19,at,Vector3(.135,.019,.053),TEA)
		orb(STEEL,at-F*.027,Vector3(.031,.028,.031),VERDE,10,6)
	cord(STEEL,Vector3(-.253,.623,-.13),Vector3(.242,.593,-.146),.224,.012,TEA)

func _helmet(chest:Node3D) -> void:
	var head := pivot("Skull",Vector3(0,.932,.126),chest)
	form(TAR,[Vector4(-.129,.084,.099,.008),Vector4(-.086,.134,.108,.014),
		Vector4(.004,.171,.158,-.004),Vector4(.131,.165,.151,-.021),
		Vector4(.211,.142,.124,-.017),Vector4(.232,.086,.102,-.023),
		Vector4(.236,.009,.018,-.01)],OIL,40,8,.007)
	# A deep aperture framed by broad door straps. The mask has a real
	# opening between the plates, leaving the eyes visible on a profile.
	box(VOID,Vector3(0,.05,.133),Vector3(.298,.215,.039))
	for side:float in [-1.,1.]:
		var eye := Vector3(.067*side,.051,.161)
		orb(TAR,eye,Vector3(.055,.043,.033),VERDE,17,9)
		orb(AMBER,eye+F*.031,Vector3(.017,.011,.008),W,12,6)
		orb(VOID,eye+F*.039,Vector3(.0047,.009,.003))
		orb(LAMP,eye+Vector3(.005,.002,.045),Vector3.ONE*.0032)
		box(STEEL,Vector3(.167*side,.086,.028),Vector3(.037,.279,.309),SACK)
		box(19,Vector3(.158*side,.046,.195),Vector3(.036,.226,.039),TEA)
		for i in 4:
			var p := Vector3(.159*side,.134-i*.072,.216)
			rivet(p,.012)
		var pin := Vector3(side*.196,.04,.035)
		tube(19,pin,pin+R*side*.028,.078,.067,TEA,18)
		tube(STEEL,pin+R*.028*side,pin+R*.035*side,.048,.04,BRONZE,10)
		for i in 8:
			var theta := TAU*i/8.
			var lug := pin+R*.028*side+(U*cos(theta)+F*sin(theta))*.051
			tube(STEEL,lug,lug+R*side*.012,.009,-1.,DARK,7)
		for j in 5:
			var start := Vector3(side*rand(.161,.184),.141,-.095+j*.029)
			var end := start+Vector3(side*rand(-.03,.042),rand(-.241,-.457),-.046)
			strand(TAR,[start,start.lerp(end,.44)+R*side*.034,end],[.013,.012,.001],SALT,6)
		for j in 5:
			var p := Vector3(side*(.028+j*.027),.108,.201)
			box(75,p,Vector3(.011,.062,.016),UMBER)
			rivet(p+F*.009,.006)
	# Upper and lower rails of the letter slot, and the broken room number.
	box(STEEL,Vector3(0,.167,.156),Vector3(.353,.142,.088),UMBER)
	box(19,Vector3(0,.098,.203),Vector3(.377,.029,.027),TEA)
	box(STEEL,Vector3(0,.202,.049),Vector3(.383,.044,.312),SACK)
	beam(19,Vector3(-.186,.214,.216),Vector3(.184,.214,.216),.019,.022,TEA)
	box(19,Vector3(.022,.162,.205),Vector3(.142,.065,.014),BRONZE)
	for s:float in [-1.,1.]:
		rivet(Vector3(.081*s+.022,.162,.211),.008)
	for i in 3:
		push(Vector3(-.009+i*.03,.161,.214),0.,0.,-.28)
		box(VOID,O,Vector3(.005,.04,.004))
		pop()
	box(19,Vector3(0,.008,.206),Vector3(.344,.019,.026),SALT)
	box(STEEL,Vector3(0,-.034,.162),Vector3(.294,.073,.082),SACK)
	box(STEEL,Vector3(.013,-.046,.221),Vector3(.127,.127,.032),TEA)
	ring(19,Vector3(.013,-.046,.241),.057,.008,BRONZE,22,true)
	orb(VOID,Vector3(.013,-.031,.24),Vector3(.024,.024,.013))
	quad(VOID,Vector3(-.012,-.084,.245),Vector3(.038,-.084,.245),
		Vector3(.019,-.036,.245),Vector3(.007,-.036,.245))
	orb(AMBER,Vector3(.013,-.036,.251),Vector3(.006,.011,.003))
	for j in 7:
		var q := Vector3(-.108+j*.015,.22,.15)
		strand(TAR,[q,q+U*.038-F*.042,q+Vector3(.046,.041,-.273),
			q+Vector3(.058,-.114,-.35)],[.017,.023,.014,.003],UMBER,7)
	pivot("Jaw",Vector3(0,-.054,.086),head)
	box(TAR,Vector3(0,-.046,.062),Vector3(.224,.109,.114),TANNIN)
	box(STEEL,Vector3(0,-.112,.093),Vector3(.261,.044,.138),UMBER)
	for j in 13:
		var p := Vector3((j-6)*.018,-.099,.14-absf(j-6)*.004)
		tube(19 if j%3==1 else BONE,p,p+U*rand(.046,.105),.009,.002,TEA,7)
	for s:float in [-1.,1.]:
		box(STEEL,Vector3(.132*s,-.062,.044),Vector3(.026,.122,.185),UMBER)
		rivet(Vector3(.13*s,-.084,.141),.012)

func _leg(side:float) -> void:
	var hip := pivot("Hip"+str(int(side)),Vector3(.139*side,1.025,.005))
	form(COAT,[Vector4(-.521,.092,.095,.022),Vector4(-.427,.107,.104,.019),
		Vector4(-.36,.117,.112,.007),Vector4(-.108,.132,.138,.006),Vector4(.055,.109,.109,.0)],
		VERDE,24,7,.011)
	var shin := pivot("Shin",-U*.523,hip)
	form(75,[Vector4(-.503,.087,.074,0),Vector4(-.394,.085,.087,-.018),
		Vector4(-.237,.103,.101,-.021),Vector4(-.098,.112,.111,-.015),Vector4(.05,.094,.09,.013)],UMBER,23,5,.005)
	for j in 4:
		band(75,Vector3(0,-.136-j*.024,-.007),.114,.113,.013,TEA,18)
	box(STEEL,Vector3(side*.016,-.162,.101),Vector3(.073,.066,.014),UMBER)
	rivet(Vector3(side*.016,-.162,.114),.012)
	pivot("Foot",Vector3(0,-.508,0),shin)
	orb(75,Vector3(0,.033,.063),Vector3(.106,.113,.183),UMBER,18,9)
	orb(VOID,Vector3(0,-.039,.055),Vector3(.113,.041,.19),W,17,6)
	orb(STEEL,Vector3(0,.02,.167),Vector3(.108,.071,.089),SACK,15,7)
	for j in 4:
		beam(75,Vector3(-.074,.137-j*.015,.057+j*.026),Vector3(.074,.134-j*.015,.057+j*.026),.013,.012,TEA)

func _arm(chest:Node3D,side:float) -> void:
	var large := side>0.
	var upper := pivot("Sleeve"+str(int(side)),Vector3(.317*side,.654,.032),chest)
	form(COAT,[Vector4(-.481,.094,.096,.003),Vector4(-.393,.102,.106,-.009),
		Vector4(-.367,.129,.124,-.008),Vector4(-.16,.135,.126,.001),
		Vector4(-.016,.158,.133,.011),Vector4(.072,.119,.101,.009),Vector4(.096,.047,.049,.004)],
		SACK if large else VERDE,28,7,.011,.083)
	for i in 3:
		band(75,Vector3(0,-.297-.021*i,-.002),.128,.125,.012,TEA,17)
	var fore := pivot("Reach",Vector3(0,-.461,0),upper)
	form(TAR,[Vector4(-.472,.054,.066,.037),Vector4(-.353,.061,.073,.019),
		Vector4(-.224,.089,.088,-.006),Vector4(-.121,.098,.099,0),Vector4(.011,.106,.118,.009),
		Vector4(.053,.069,.077,.009)],SALT,26,7,.009)
	if large:
		for i in 5:
			var j := i*TAU/5.
			var edge := Vector3(.099*cos(j),0,.1*sin(j))
			beam(STEEL,edge-U*.041,edge*.79-U*.39,.066,.051,UMBER)
		for j in 3:
			band(19,Vector3(0,-.075-.142*j,.008),.128-j*.011,.131-j*.011,.015,TEA)
		box(STEEL,Vector3(side*.062,-.223,.097),Vector3(.106,.252,.068),SACK)
		for h:float in [-.323,-.13]:
			rivet(Vector3(side*.071,h,.134),.018)
	else:
		for j in 4:
			band(75,Vector3(0,-.3-.022*j,.023),.074,.094,.014,TEA,17)
	# Irregular, curved fingers with an opposable thumb.
	orb(75,Vector3(0,-.471,.042),Vector3(.075,.114,.101),SACK,19,9)
	for i in 4:
		var base := Vector3(.014*side,-.526,(i-1.5)*.042+.046)
		var length := .124+.047*sin(i*1.02)
		var middle := base+Vector3(-.021*side,-length*.59,.037)
		var end := middle+Vector3(-.061*side,-length*.377,-.034)
		strand(75 if large else TAR,[base,middle,end],[.032,.024,.017],SALT,9)
		tube(BONE,end,end+Vector3(-.013*side,.017,-.031),.014,.001,TEA,7)
	strand(75,[Vector3(-.041*side,-.423,.056),Vector3(-.084*side,-.472,.129),
		Vector3(-.07*side,-.544,.084)],[.04,.033,.018],SALT,9)
	if not large:
		pivot("Keys",Vector3(-.064,-.548,.076),fore)
		ring(19,O,.103,.012,BRONZE,26,true)
		for i in 6:
			var a := -.899+.356*i
			push(Vector3(sin(a)*.103,-cos(a)*.103,(i%3-1)*.022),rand(-.73,.73),rand(-.2,.263),a*.67)
			ring(19,-U*.034,.037,.009,SALT,13,true)
			var len := rand(.125,.216)
			tube(19,-U*.057,-U*len,.012,.01,BRONZE,9)
			box(STEEL,Vector3(.018,-len+.019,0),Vector3(.05,.044,.018),SALT)
			box(19,Vector3(.039,-len+.031,0),Vector3(.018,.013,.023),TEA)
			box(19,Vector3(.037,-len-.003,0),Vector3(.018,.013,.023),TEA)
			pop()
