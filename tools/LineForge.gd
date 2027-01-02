extends "res://tools/NightForge.gd"
## An exchange telephone dating from before Santa Mônica was electrified.
## Origin is the centre of the back panel. Positive Z faces the subscriber.
const EBONY := Color("282128")
const COPPER := Color("c48556")
const BLOOD := Color("bf3126")
const IVORY := Color("ffecc1")

func callbox() -> void:
	prepare("Callbox")
	var plinth := pivot("Exchange",O)
	box(67,F*.032,Vector3(.492,.722,.064),Color("ba8066"))
	box(63,F*.067,Vector3(.462,.688,.026))
	box(19,F*.082,Vector3(.421,.65,.017),COPPER)
	box(67,F*.106,Vector3(.406,.633,.058))
	for side:float in [-1.,1.]:
		var border := R*(side*.224)
		box(19,border+F*.081,Vector3(.004,.66,.006))
		for sign_y:float in [-1.,1.]:
			rivet(border+U*(sign_y*.323)+F*.085,.011)
			rivet(R*side*.186+U*sign_y*.294+F*.136,.008)
		var a := R*side*.105+U*.184+F*.136
		tube(VOID,a,a+F*.048,.078,.073,EBONY,28)
		orb(19,a+F*.05,Vector3(.078,.078,.043),Color("ffe8bf"),30,14)
		ring(20,a+F*.052,.077,.003,COPPER,32,true)
		tube(18,a+F*.09,a+F*.102,.011,.008,W,12)
		rivet(a+F*.102,.007)
	var dial := Vector3(.017,-.053,.139)
	tube(19,dial,dial+F*.034,.146,.147,COPPER,48)
	tube(VOID,dial+F*.034,dial+F*.042,.143,.138,W,48)
	tube(42,dial+F*.042,dial+F*.046,.131,.131,IVORY,48)
	ring(19,dial+F*.049,.134,.005,BRONZE,42,true)
	for i in 10:
		var angle := (float(i)*29.-39.)*PI/180.
		var v := Vector3(-sin(angle),cos(angle),0.)
		text(str((i+1)%10),dial+v*.115+F*.049,.021,INK,0,0,FONT)
	# Slot stop, black enamel art-deco nameplate and enamel subscriber number.
	beam(19,dial+Vector3(.11,-.066,.049),dial+Vector3(.079,-.042,.073),.022,.009)
	tube(19,dial+F*.051,dial+F*.064,.053,.049,W,32)
	tube(42,dial+F*.064,dial+F*.066,.043,.043,IVORY,36)
	text("07",dial+F*.068,.039,INK,0,0,DISPLAY)
	box(19,Vector3(.006,-.244,.147),Vector3(.318,.068,.019))
	box(VOID,Vector3(.006,-.244,.159),Vector3(.304,.055,.007))
	text("SANTA MÔNICA",Vector3(.006,-.244,.164),.024,IVORY,0.,0.,DISPLAY)
	for s:float in [-1.,1.]:
		rivet(Vector3(.006+s*.14,-.244,.164),.007)
		var peg := Vector3(-.261,s*.109,.169)
		box(19,peg,Vector3(.179,.021,.024),COPPER)
		tube(19,peg-R*.063,peg-R*.063+F*.052,.012)
		orb(19,peg-R*.063+F*.058,Vector3.ONE*.017)
	# Curved iron transfer bracket. The entire receiver can lift off its two hooks.
	for j in 2:
		var p := Vector3(.186,.071-.045*j,.143)
		tube(19,p,p+F*.013,.013,-1.,BRONZE)
		orb(AMBER,p+F*.013,Vector3.ONE*.0083)
	var lens := Vector3(0,.287,.144)
	tube(19,lens,lens+F*.006,.026)
	orb(LINER,lens+F*.006,Vector3(.021,.021,.019))
	# The black wire from the exchange has been cut off just below the box.
	strand(TAR,[Vector3(.086,-.31,.085),Vector3(.086,-.43,.085),Vector3(.168,-.52,.062),
		Vector3(.255,-.62,.032),Vector3(.246,-.696,.042)],[.008,.008,.007,.008,.006])
	for j in 4:
		var wire := Vector3(.246,-.696,.042)
		tube(19,wire,wire+Vector3(rand(-.019,.019),rand(-.016,-.042),rand(.003,.014)),.0015,.0007,COPPER,6)
	var last := Vector3(-.314,-.364,.192)
	for i in range(1,131):
		var u := float(i)/130.
		var k := Vector3(-.22-.094*cos(PI*u),-.364-.178*sin(PI*u),.192-.1*u)
		k += Vector3(-cos(PI*u)*.011,sin(PI*u)*.011,0)*sin(u*TAU*15.)+F*.011*cos(u*TAU*15.)
		tube(TAR,last,k,.0047,.0047,Color("615455"),7,false)
		last = k
	tube(TAR,last,Vector3(-.121,-.302,.099),.008)
	tube(19,Vector3(-.121,-.335,.099),Vector3(-.121,-.313,.099),.013)
	hit("line",Vector3(-.037,-.045,.23),Vector3(.61,.79,.31),2.62)
	solid(Vector3(-.038,-.018,.073),Vector3(.548,.693,.146))
	pivot("Beacon",lens+F*.007,plinth)
	var ember := StandardMaterial3D.new()
	ember.albedo_color = Color("8a0d0b")
	ember.emission_enabled = true
	ember.emission = Color("ff2108")
	ember.emission_energy_multiplier = 5.
	mats[91] = ember
	orb(91,O,Vector3(.019,.019,.02),W,16)
	bulb("Ruby",Vector3(0,.028,.153),Color("ff3f21"),.56,1.53)
	pivot("Clapper",Vector3(0,.086,.189),plinth)
	tube(19,O,U*.095,.004)
	orb(20,U*.095,Vector3.ONE*.017)
	pivot("Dial",dial+F*.055,plinth)
	ring(19,O,.097,.005,COPPER,48,true)
	ring(19,O,.056,.006,BRONZE,36,true)
	for i in 10:
		var a := (float(i)*29.-39.)*PI/180.
		var v := Vector3(-sin(a),cos(a),0.)
		ring(20,v*.077,.018,.003,BRONZE,16,true)
		beam(19,v*.055,v*.061,.009,.005,BRONZE)
	pivot("Handset",Vector3(-.27,.001,.206),plinth)
	form(STEEL,[Vector4(-.171,.028,.036,.018),Vector4(-.125,.025,.027,.025),
		Vector4(-.072,.024,.024,.045),Vector4(.073,.024,.024,.045),Vector4(.121,.026,.028,.029),
		Vector4(.175,.029,.035,.019)],Color("c82d28"))
	for s:float in [-1.,1.]:
		var p := U*(.159*s)+F*.019
		orb(STEEL,p,Vector3(.049,.052,.072),BLOOD,20,10)
		tube(19,p-F*.017,p-F*.044,.043,.057,COPPER,24)
		tube(STEEL,p-F*.044,p-F*.066,.059,.057,EBONY,24)
		ring(19,p-F*.059,.058,.002,BRONZE,24,true)
		tube(STEEL,p-F*.068,p-F*.075,.055,.048,EBONY,24)
		for i in 12:
			var vent := p-F*.075+(R*cos(i*TAU/12.)+U*sin(i*TAU/12.))*.029
			tube(VOID,vent,vent-F*.001,.004,-1,W,7)
	pivot("Change",Vector3(.123,-.301,.164),plinth)
	box(19,O,Vector3(.137,.018,.098))
	box(19,Vector3(0,.014,.048),Vector3(.142,.038,.009))
	for s:float in [-1.,1.]:
		box(19,Vector3(s*.067,.014,0),Vector3(.008,.036,.097))
	for i in 3:
		var p := Vector3(.018*i-.024,.034+.003*i,.026-.004*i)
		tube(19,p,p+F*.005,.025,-1.,GOLD,16)
		ring(20,p+F*.006,.023,.0026,BRONZE,17,true)
		tube(VOID,p,p+F*.007,.004)
	finish("res://scenes/Callbox.tscn")

func token() -> void:
	prepare("Token")
	pivot("Coin",O)
	tube(19,F*-.002,F*.002,.0215,-1.,BRONZE,32)
	for s:float in [-1.,1.]:
		var p := F*s*.002
		ring(20,p,.0203,.0012,GOLD,28,true)
		ring(19,p,.0158,.0006,BRONZE,24,true)
		tube(VOID,p,p+F*s*.0006,.0039,-1.,W,12)
		for i in 7:
			var v := R*cos(TAU*i/7.)+U*sin(TAU*i/7.)
			tube(20,p+v*.011,p+v*.011+F*.0011*s,.0012,-1.,IVORY,6)
		for i in 4:
			var a := R*(-.009+i*.006)+U*.008
			beam(20,a+p+F*.0009*s,a+p+U*.003+F*.0009*s,.0012,.001)
	finish("res://scenes/Token.tscn")

func glove() -> void:
	prepare("TossHand")
	add(preload("res://assets/models/Token.glb").instantiate(),root)
	finish("res://scenes/TossHand.tscn")
