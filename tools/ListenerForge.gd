extends "res://tools/NightForge.gd"
## The Listener. A porcelain hearing horn in a seamstress's mourning veil.
## The body and all of its children use the same two-bone rig as HunterPose.
const LACE := 90
const SILK := 91
const RUBY := 92
const GOLDEN := Color("e6aa65")
const SEWN := Color("be352e")
const RUSSET := Color("ae5441")
const MOURNING := Color("302637")
const IVORY := Color("ffecdf")
const TIP := Color("d39966")

func listener() -> void:
	prepare("Listener")
	for which in [LACE,SILK]:
		var m := ORMMaterial3D.new()
		m.albedo_texture = load("res://assets/night/lace_albedo.png")
		m.orm_texture = load("res://assets/night/lace_orm.png")
		m.normal_texture = load("res://assets/night/lace_normal.png")
		m.normal_enabled = true
		m.normal_scale = 1.31
		m.ao_enabled = true
		m.vertex_color_use_as_albedo = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m.clearcoat_enabled = true
		m.clearcoat = .29
		m.clearcoat_roughness = .36
		if which==LACE:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = .571
		mats[which] = m
	var filament := StandardMaterial3D.new()
	filament.albedo_color = Color("eb391a")
	filament.emission_enabled = true
	filament.emission = Color("ff3214")
	filament.emission_energy_multiplier = 5.43
	mats[RUBY] = filament
	var top := pivot("Chest",U*1.031)
	_gown()
	for side:float in [-1.,1.]:
		_sleeve(top,side)
		_feet(side)
	var head := pivot("Skull",Vector3(0,1.012,.105),top)
	_porcelain(head)
	finish("res://scenes/Listener.tscn")

func _gown() -> void:
	# A pleated crinoline. The front is a little shorter, so a hurried
	# forward step reads even in the dark corridor.
	form(SILK,[Vector4(-.933,.363,.357,-.072),Vector4(-.808,.391,.369,-.046),
		Vector4(-.492,.321,.313,-.019),Vector4(-.119,.233,.23,0),
		Vector4(.036,.202,.18,0),Vector4(.223,.146,.156,.013),
		Vector4(.352,.164,.163,.024),Vector4(.471,.193,.18,.028),
		Vector4(.624,.239,.191,.019),Vector4(.705,.261,.162,.002),
		Vector4(.779,.157,.108,0)],Color("d0a9bb"),60,16,.018,.187)
	form(LACE,[Vector4(-.948,.411,.416,-.077),Vector4(-.847,.422,.398,-.04),
		Vector4(-.528,.373,.349,-.01),Vector4(-.291,.339,.294,.003),
		Vector4(-.021,.271,.219,.002),Vector4(.113,.195,.181,.017),
		Vector4(.22,.157,.163,.013)],Color("efe3dc"),64,13,.026,.359)
	for i in 33:
		var angle := (i/33.-.5)*TAU
		var side := Vector3(sin(angle),0,cos(angle))
		var end := side*(.393+rand(-.017,.034))+Vector3(0,-.947+rand(.021,.163),-.057)
		end.y += .23*pow(maxf(side.z,0.),5.)
		var b := side*.356-U*.48
		strand(75,[side*.188+U*.177,side*.246-U*.115,b,end],[.0038,.004,.0029,.0018],RUSSET,5)
		if i%4==0:
			orb(19,end,Vector3(.011,.018,.011),GOLDEN)
	for j in 4:
		band(75,Vector3(0,.134+.021*j,.018),.187-j*.004,.177-j*.002,.015,SEWN,36)
	for s:float in [-1.,1.]:
		for j in 6:
			var y := .237+j*.054
			var z := .193+.032*smoothstep(.265,.497,y)
			rivet(Vector3(s*.055,y,z),.009)
			beam(75,Vector3(s*.053,y,z+.009),Vector3(-s*.053,y+.054,z+.014),.006,.004,SEWN)
		# Back seam and rows of brass eyelets around the low shoulder line.
		cord(19,Vector3(0,.583,.249),Vector3(s*.252,.684,.131),.102,.0039,GOLDEN,12)
		cord(75,Vector3(0,.54,.244),Vector3(s*.265,.699,.116),.109,.008,SEWN)
		cord(75,Vector3(0,.29,-.155),Vector3(s*.25,.697,-.13),.046,.008,RUSSET)
	var brooch := Vector3(0,.601,.25)
	ring(19,brooch,.055,.008,GOLDEN,27,true)
	orb(LINER,brooch,Vector3(.05,.05,.024),W,22)
	orb(RUBY,brooch+F*.026,Vector3(.011,.026,.006))
	form(BONE,[Vector4(.735,.101,.111,.027),Vector4(.818,.067,.075,.036),
		Vector4(.939,.071,.077,.098),Vector4(1.007,.089,.083,.109)],Color("c9bca7"),24)
	for i in 6:
		band(75,Vector3(0,.769+i*.017,.051+i*.006),.118-i*.008,.112-i*.004,.01,SEWN,26)
	# Lacquered wires that run from the exchange to her collar.
	for j in 11:
		var f := (j-5)/5.
		var root_point := Vector3(f*.205,.73,-.083)
		var end := Vector3(f*.313,rand(-.908,-.37),rand(-.49,-.419))
		var arc := Vector3(f*.29,.353,-.214-absf(f)*.067)
		strand(TAR,[root_point,arc,Vector3(f*.24,.073,-.271),end],
			[.012,.012,.009,.006],BRONZE.lerp(COAL,rand(.23,.9)),7)
		tube(19,end,end-U*.032,.007,.006,TIP,6)

func _feet(side:float) -> void:
	var thigh := pivot("Hip"+str(int(side)),Vector3(side*.138,1.031,.016))
	var tint := Color("785c62")
	tube(TAR,O,-U*.521,.084,.048,tint,17)
	var shin := pivot("Shin",-U*.513,thigh)
	orb(BONE,O,Vector3(.06,.067,.067),tint)
	form(BONE,[Vector4(-.52,.035,.047,.012),Vector4(-.471,.034,.039,0),Vector4(-.25,.046,.052,-.019),
		Vector4(-.126,.066,.061,-.01),Vector4(0,.052,.06,0)],Color("ac8d81"),18,7,.005)
	for i in 5:
		band(75,Vector3(0,-.377-.014*i,.006),.048,.048,.006,SEWN,17)
	pivot("Foot",-U*.516,shin)
	orb(TAR,Vector3(0,-.032,.058),Vector3(.064,.049,.141),Color("ba9983"),18,10)
	tube(19,Vector3(0,-.035,-.034),Vector3(0,-.078,-.043),.022,.018)
	for i in 4:
		var base := Vector3(side*(i-1.5)*.022,-.042,.142)
		tube(BONE,base,base+F*(.052+.018*i),.015,.004,WORN,8)

func _sleeve(top:Node3D,side:float) -> void:
	var arm := pivot("Sleeve"+str(int(side)),Vector3(side*.259,.678,.025),top)
	form(SILK,[Vector4(-.447,.075,.077,0),Vector4(-.364,.071,.078,0),
		Vector4(-.226,.08,.091,0),Vector4(-.131,.144,.146,-.021),
		Vector4(.029,.153,.134,-.006),Vector4(.11,.059,.068,-.017),
		Vector4(.123,.004,.004,-.016)],Color("f2cfba"),32,8,.015)
	form(LACE,[Vector4(-.342,.138,.131,0),Vector4(-.253,.155,.136,.006),
		Vector4(-.045,.169,.177,-.021),Vector4(.05,.157,.154,-.004),
		Vector4(.116,.065,.061,-.004)],IVORY,32,7,.013,.145)
	band(19,-U*.413,.083,.082,.007,GOLDEN)
	var fore := pivot("Reach",Vector3(0,-.432,0),arm)
	form(BONE,[Vector4(-.474,.029,.028,.036),Vector4(-.311,.039,.041,.012),
		Vector4(-.189,.044,.049,.019),Vector4(-.055,.061,.066,.012),
		Vector4(.045,.068,.074,.011)],Color("d5c3b3"),23,5,.005)
	for j in 19:
		var y := -.09-j*.013
		var k := .062-.0011*j
		var t := TAU*j/5.7
		var t2 := t+TAU/5.7
		var a := Vector3(k*cos(t),y,.011+k*sin(t))
		var b := Vector3(k*cos(t2),y-.013,.011+k*sin(t2))
		tube(75,a,b,.0075,.0075,SEWN,7)
		if j%5==0:
			tube(STEEL,b,b+U*.018,.008)
	for j in 3:
		band(19,-U*(.397+j*.017)+F*.035,.051,.052,.007,GOLDEN,21)
	orb(BONE,Vector3(0,-.513,.053),Vector3(.061,.087,.031),IVORY,16,8)
	for j in 5:
		var x := side*(j-2)*.022
		var base := Vector3(x,-.576+absf(x)*.76,.06)
		var a := base+Vector3(x*.63,-.079,-.016)
		var b := a+Vector3(x*.43,-.064,.027)
		var tip := b+Vector3(-x*.34,-.078+absf(x)*.52,.062)
		if j==0:
			a += Vector3(-side*.042,.062,.052)
			b = a+Vector3(0,-.069,.04)
			tip = b+Vector3(side*.036,-.021,.035)
		strand(BONE,[base,a,b,tip],[.0112,.011,.008,.0021],IVORY,9)
		tube(STEEL,b.lerp(tip,.54),tip+Vector3(0,-.033,.034),.006,.0005,RUSSET,7)
		if j==2:
			band(19,a,.012,.012,.004,BRONZE)
	# Tiny bells on the wrist respond to the approaching arm.
	var chain_at := Vector3(side*.038,-.422,.037)
	pivot("Bell",chain_at,fore)
	cord(19,O,Vector3(.042*side,-.138,0),.015,.0033,GOLDEN)
	var bell := Vector3(.042*side,-.138,0)
	drum(19,bell,.038,.048,GOLDEN,21,.012)
	orb(LINER,bell-U*.023,Vector3.ONE*.015)


func _porcelain(head:Node3D) -> void:
	form(TAR,[Vector4(-.136,.071,.085,.014),Vector4(.017,.144,.139,.02),
		Vector4(.124,.134,.122,.012),Vector4(.18,.092,.09,.008),
		Vector4(.213,.008,.012,.006)],Color("84665e"),32)
	# A lifted arch of threadbare lace leaves the mouth and the dial clear.
	form(LACE,[Vector4(-.396,.355,.339,-.041),Vector4(-.274,.32,.268,-.061),
		Vector4(-.131,.242,.218,-.047),Vector4(.013,.207,.204,-.037),
		Vector4(.134,.176,.174,-.021),Vector4(.233,.153,.146,-.015),
		Vector4(.267,.027,.034,-.014)],Color("cfb2b9"),64,13,.018,.138,false,1.044)
	for s:float in [-1.,1.]:
		# Porcelain cheekbones split just below two blind eye sockets.
		orb(BONE,Vector3(s*.083,-.021,.126),Vector3(.072,.114,.087),IVORY,20,12)
		orb(VOID,Vector3(s*.071,-.016,.198),Vector3(.045,.021,.012),W,16,8)
		for i in 3:
			var from := Vector3(s*(.066+i*.012),-.031,.204)
			tube(75,from,from+Vector3(.014*s,-rand(.048,.089),-.019),.004,.0015,SEWN,5)
		# Twin listening horns replace ears. Their centres are hollow and deep.
		var ear := Vector3(s*.158,.032,.023)
		var end := ear+Vector3(s*.137,.073,.11)
		tube(19,ear,end,.039,.088,GOLDEN,26)
		tube(VOID,end,end+(end-ear).normalized()*.003,.079,.079,W,26)
		orb(19,ear,Vector3(.069,.079,.068),TIP,22)
		for j in 5:
			var root_point := Vector3(s*(.117+j*.014),.151,.046)
			var mid := Vector3(s*(.166+j*.009),.081,.14-j*.017)
			var hook := Vector3(s*(.123+j*.034),rand(-.581,-.242),.189-j*.022)
			strand(75,[root_point,mid,hook],[.007,.006,.003],SEWN.lerp(COAL,j*.19),5)
			orb(19,hook,Vector3(.012,.02,.012),GOLDEN)
	# Halo of disconnected line ends.
	for i in range(-8,9):
		var axis := Vector3(sin(.204*i),cos(.204*i),0)
		var a := axis*.127-F*.063
		var b := a+axis*(.14+.018*cos(i*1.34))
		var tip := b+axis*(.095+.036*sin(i*1.18))+F*rand(.028,.107)
		strand(STEEL,[a,b,tip],[.009,.006,.003],WORN,6)
		orb(19,tip,Vector3.ONE*.012,GOLDEN)
		if i%3==0:
			orb(RUBY,tip+F*.01,Vector3.ONE*.0054)
	ring(19,Vector3(0,0,-.058),.279,.006,GOLDEN,55,true)
	pivot("Rose",Vector3(0,.092,.151),head)
	tube(19,O,F*.059,.152,.148,GOLDEN,40)
	tube(VOID,F*.059,F*.064,.14,.14,W,40)
	ring(19,F*.065,.126,.006,BRONZE,40,true)
	tube(BONE,F*.065,F*.07,.116,.115,IVORY,36)
	ring(19,F*.073,.068,.004,GOLDEN,32,true)
	tube(LINER,F*.073,F*.078,.06,-1.,W,28)
	for j in 10:
		var angle := j*TAU/10.
		var hole := Vector3(sin(angle)*.093,cos(angle)*.093,.072)
		tube(VOID,hole,hole+F*.007,.0185,.019,W,12)
		ring(19,hole+F*.008,.019,.003,GOLDEN,15,true)
		orb(RUBY,hole+F*.007,Vector3.ONE*.005,W,7,5)
	orb(RUBY,F*.081,Vector3(.018,.041,.019),W,22)
	orb(AMBER,F*.101,Vector3(.005,.028,.005))
	# Mouth hangs open, but cannot speak. Red thread ties the hinge to the chin.
	pivot("Jaw",Vector3(0,-.062,.161),head)
	orb(VOID,Vector3(0,-.048,0),Vector3(.093,.101,.049),W,21,12)
	teeth(Vector3(0,-.006,.055),.087,.021,-1.,15,.047,.0063)
	teeth(Vector3(0,-.119,.047),.066,.015,1.,11,.044,.006)
	orb(BONE,Vector3(0,-.151,.013),Vector3(.071,.037,.041),Color("c2a27e"),18,9)
	for s:float in [-1.,1.]:
		strand(BONE,[Vector3(s*.109,.017,-.011),Vector3(s*.092,-.081,.017),
			Vector3(s*.062,-.148,.012),Vector3(0,-.153,.022)],
			[.019,.013,.018,.016],IVORY)
		for i in 3:
			cord(75,Vector3(s*.092,.018,.038),Vector3(s*.064,-.111,.066-i*.021),.028,.003,SEWN,6)
