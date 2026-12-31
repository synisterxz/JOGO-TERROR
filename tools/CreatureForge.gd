extends "res://tools/NightForge.gd"
## Models face the player along local +Z. The hips and shoulder sockets
## are shared with the locomotion solver in HunterPose.
const ASH := Color("bba387")
const MOSS := Color("516655")

func watchman() -> void:
	prepare("Watchman")
	var hips := pivot("Chest",U*1.055)
	# The fluted coat folds over the boots and splits under the lantern.
	form(COAT,[Vector4(-.809,.355,.236,-.043),Vector4(-.51,.331,.23,-.037),
		Vector4(-.038,.239,.173,0),Vector4(.182,.167,.129,.016),
		Vector4(.34,.174,.141,.04),Vector4(.551,.245,.205,.058),
		Vector4(.683,.328,.188,.059),Vector4(.763,.298,.16,.047),
		Vector4(.841,.123,.1,.055),Vector4(.859,.054,.049,.068)],
		Color("b6bdab"),64,15,.023,.188)
	for side:float in [-1.,1.]:
		strand(75,[Vector3(side*.139,.815,.129),Vector3(side*.209,.652,.196),Vector3(side*.13,.488,.233),Vector3(0,.252,.205)],[.062,.054,.043,.008],Color("59462e"),11)
		for i in 8:
			var pos := Vector3(side*(.205+.081*sin(i*.9)),.736-i*.031,.21-.014*i)
			tube(75,pos,pos+Vector3(side*rand(.02,.088),-.142-i*.034,rand(.028,.092)),.044,.003,Color("473730"),7)
		for i in 10:
			var p := Vector3(side*(.039+.022*i),-.037,.193-.006*(i*.98))
			var q := p+Vector3(side*(.006+i*.01),-rand(.321,.751),.05-i*.008)
			var w := Vector3(.017,0,-.005*side)
			quad(COAT,p-w,q-w*.2,q+w*.75,p+w,Color("817566"))
		for j in 6:
			var p := Vector3(side*.073,.432+.051*j,.287-absf(2.9-j)*.012)
			strand(BONE,[p,Vector3(.18*side,p.y+.019,p.z-.026),Vector3(.251*side,p.y+.07,p.z-.144)],[.005,.014,.006],TEA,8)
		for j in 9:
			var p := Vector3(side*rand(.156,.313),rand(.675,.771),rand(-.075,.142))
			var out := Vector3(side*rand(.065,.165),rand(.12,.26),rand(-.147,.061))
			strand(TAR,[p,p+out*.5,p+out-U*.024],[.02,.013,.001],WORN)
	for i in 6:
		var h := .713-.111*i
		rivet(Vector3(.016,h,.274 if i<=2 else .195),.014)
	# Hanging key-ring and storm glass caged at the breastbone.
	band(75,Vector3(0,.091,.007),.217,.181,.036,Color("5c3a2e"))
	band(19,Vector3(0,.114,.007),.217,.187,.005,BRONZE)
	box(19,Vector3(0,.09,.213),Vector3(.088,.057,.02),BRONZE)
	box(TAR,Vector3(0,.091,.226),Vector3(.065,.034,.005))
	for i in 4:
		var k := Vector3(-.151+i*.033,.061,.205)
		ring(19,k,.023,.0033,GOLD,11,true)
		tube(19,k,k-U*(.081+.018*i),.0055)
		box(19,k+R*.009-U*(.078+.018*i),Vector3(.024,.018,.006))
	cord(19,Vector3(-.21,.746,.224),Vector3(.21,.746,.224),.285,.006,BRONZE)
	cord(75,Vector3(-.196,.8,.237),Vector3(.165,.877,.237),.31,.009,RED)
	cord(75,Vector3(-.234,.763,.23),Vector3(.185,.778,.242),.153,.007,RED)
	var lamp := Vector3(0,.411,.304)
	orb(AMBER,lamp,Vector3(.028,.054,.026),W,14,9)
	for i in 7:
		var radius := R.rotated(U,i*TAU/7.)*.05
		tube(19,lamp+radius+U*.071,lamp+radius-U*.062,.0038)
	for s:float in [-1.,1.]:
		drum(19,lamp+U*.062*s,.071,.019,GOLD,16,.049)
	ring(19,lamp+U*.086,.019,.004,GOLD,16,true)
	bulb("Heart",lamp+F*.049,Color("ff822c"),.33,1.28)
	# A collar of brittle fibres, a high hood and the elongated neck.
	orb(TAR,Vector3(0,.899,.098),Vector3(.124,.232,.138),W,15,10)
	for i in 7:
		band(75,Vector3(0,.817+i*.021,.119),.131,.123,.015,RED.lerp(COAL,i/6.))
	for side:float in [-1.,1.]:
		var arm := pivot("Sleeve"+str(int(side)),Vector3(side*.291,.68,.055),hips)
		form(COAT,[Vector4(-.568,.062,.063,0),Vector4(-.527,.109,.098,0),Vector4(-.397,.101,.099,-.012),Vector4(-.276,.091,.093,-.011),Vector4(-.128,.139,.126,-.009),Vector4(.015,.111,.122,0),Vector4(.115,.024,.035,0)],Color("a3b8b5"),32,9,.013,.078)
		for j in 3:
			band(75,Vector3(0,-.176-j*.023,-.006),.131,.118,.008,TEA)
		var arm_end := pivot("Reach",Vector3(0,-.524,0),arm)
		form(TAR,[Vector4(-.655,.038,.041,.048),Vector4(-.57,.066,.05,.03),Vector4(-.518,.047,.049,.012),Vector4(-.357,.046,.047,.012),Vector4(-.139,.081,.067,.004),Vector4(-.062,.072,.07,0),Vector4(.057,.043,.04,0)],W,24,7,.006)
		for j in 5:
			var f := (j-2)*.024
			var p := Vector3(f,-.582,.069-absf(f)*.45)
			var d := .153+rand(.008,.093)-absf(f)*1.76
			var tip := p+Vector3(f*1.35,-d,-.016+.014*sin(j))
			strand(TAR,[p,p+Vector3(f*.51,-.069,.012),tip+Vector3(-f*.4,.046,.011),tip],[.018,.016,.011,.008],WORN,8)
			tube(BONE,tip,tip+Vector3(f*.52,-.048,.035),.009,.0007,ASH,8)
			var base := Vector3(side*.039,-.12,f)
			strand(BONE,[base,base+Vector3(side*.021,-.165,-.004),Vector3(side*.034,-.526,f*.91)],[.009,.012,.004],TEA)
		for i in 4:
			band(75,Vector3(0,-.166-.018*i,0),.089,.083,.009,TEA)
		ring(19,Vector3(side*.061,-.229,.06),.029,.006,GOLD,14,true)
		var thigh := pivot("Hip"+str(int(side)),Vector3(.156*side,1.055,.024))
		tube(COAT,O,-U*.53,.108,.071)
		var shin := pivot("Shin",-U*.53,thigh)
		form(TAR,[Vector4(-.543,.047,.069,.0),Vector4(-.31,.066,.078,-.021),
			Vector4(-.17,.08,.078,-.014),Vector4(.049,.084,.079,0)],ASH,20,5,.006)
		for i in 6:
			band(75,Vector3(0,-.272-i*.026,-.014),.074,.083,.012,TEA)
		pivot("Foot",-U*.526,shin)
		orb(75,Vector3(0,-.012,.049),Vector3(.077,.071,.167),COAL,15,8)
		for i in 4:
			var a := Vector3((i-1.5)*.034,0,.171)
			tube(BONE,a,a+F*.092-U*.062,.023,.002,TEA,8)
	var head := pivot("Skull",Vector3(0,1.048,.15),hips)
	form(COAT,[Vector4(-.285,.21,.17,-.04),Vector4(-.129,.199,.161,-.066),Vector4(.068,.203,.189,-.029),Vector4(.194,.168,.147,-.049),Vector4(.272,.089,.093,-.066),Vector4(.276,.016,.031,-.069)],Color("766147"),38,8,.014,.095)
	var porcelain := []
	for j in 38:
		var f := float(j)/37.
		var y := lerpf(-.14,.214,f)
		var v := sin(pow(f,.78)*PI)
		var w := .066+.092*v
		porcelain.append(Vector4(y,w,.074+v*.064,.071+.026*v))
	form(BONE,porcelain,W,64,3,.0015,0.,true)
	# Hollow orbits, hairline cracks, a broken nose and black thread.
	for s:float in [-1.,1.]:
		push(Vector3(.069*s,.03,.206),s*.29,0,s*.17)
		orb(VOID,O,Vector3(.054,.029,.018),W,24,10)
		orb(AMBER,Vector3(.003*s,0,.016),Vector3(.007,.009,.004),W,14,8)
		for i in 5:
			var start := Vector3((i-2)*.017,.023,.002)
			var end := start+Vector3(s*.008,.021+rand(.005,.044),rand(-.022,-.009))
			tube(TAR,start,end,.003,.0004)
		pop()
		push(Vector3(s*.089,.128,.155),0.,0.,s*-.42)
		for j in 4:
			tube(75,Vector3(.014*j,-.015,0),Vector3(.014*j,.021,.006),.003,.002,RED,6)
		pop()
		for j in 10:
			var a := Vector3(s*rand(.129,.179),rand(.009,.195),rand(.039,.136))
			strand(TAR,[a,a+Vector3(s*.046,-.156,.047),a+Vector3(s*rand(-.025,.067),rand(-.592,-.273),.087)],[.008,.006,.001],DARK,6)
		var spike := Vector3(.119*s,.149,-.043)
		prong(s,spike,.76 if s<0 else .6,.137*s)
		orb(VOID,Vector3(s*.018,-.055,.242),Vector3(.011,.016,.012))
		strand(TAR,[Vector3(.128*s,.042,.178),Vector3(.137*s,.104,.153),Vector3(.078*s,.127,.186)],[.002,.002,.0006],COAL)
	band(75,Vector3(0,.178,-.02),.179,.189,.011,RED,24)
	orb(VOID,Vector3(0,-.128,.147),Vector3(.092,.072,.067),W,24,8)
	teeth(Vector3(0,-.098,.213),.079,.027,-1.,14,.036,.0069)
	pivot("Jaw",Vector3(0,-.078,.083),head)
	form(BONE,[Vector4(-.141,.015,.014,.069),Vector4(-.128,.053,.038,.076),Vector4(-.098,.083,.041,.081),Vector4(-.076,.085,.032,.089)],ASH,28)
	teeth(Vector3(0,-.078,.129),.076,.031,1.,13,.026,.0053)
	for s:float in [-1.,1.]:
		tube(BONE,Vector3(.112*s,0,0),Vector3(.074*s,-.089,.095),.024,.018,ASH)
		for i in 3:
			tube(75,Vector3(.065*s,-.083,.112),Vector3((.077+i*.009)*s,-.173,.109),.002,.001,RED,5)
	finish("res://scenes/Watchman.tscn")

func hound() -> void:
	prepare("Hound")
	var trunk := pivot("Chest",U*.792)
	# Long bony thorax under an oily coat. +Z points out through the snout.
	push(O,0,T)
	form(TAR,[Vector4(-.76,.036,.025,.015),Vector4(-.65,.186,.173,.014),
		Vector4(-.49,.212,.21,-.006),Vector4(-.26,.167,.174,-.005),
		Vector4(-.072,.154,.19,-.034),Vector4(.148,.225,.295,-.065),
		Vector4(.363,.267,.335,-.071),Vector4(.51,.208,.257,-.065),
		Vector4(.64,.114,.127,-.051)],Color("837b70"),36,11,.009)
	pop()
	# Vertebrae break the silhouette all the way to the nape.
	for i in 16:
		var f := float(i)/15.
		var ht := .147+.194*smoothstep(.32,.89,f)+.053*cos(f*TAU+.5)
		var b := Vector3(0,ht,lerpf(-.63,.533,f))
		orb(BONE,b,Vector3(.049,.046,.055),TEA,10,6)
		var tip := b+Vector3(.025*sin(f*13.),rand(.069,.144)+.064*f,-.067)
		strand(TAR,[b-U*.037,b.lerp(tip,.6),tip],[.038,.023,.001],ASH)
		if i%2==1:
			continue
		for s:float in [-1.,1.]:
			var near := b+Vector3(.026*s,.013,0)
			var radius := .16+.095*f
			strand(BONE,[near,near+Vector3(radius*.7*s,-.069,-.04),
				Vector3(s*radius*1.1,.066,b.z-.068),Vector3(s*radius,-.098,b.z-.075),
				Vector3(s*radius*.49,-.144-.069*f,b.z-.067)],[.036,.03,.025,.018,.006],TEA.lerp(ASH,.45))
	for s:float in [-1.,1.]:
		for i in 41:
			var pt := Vector3(s*rand(.017,.149),rand(.204,.358),rand(.182,.493))
			var end := pt+Vector3(s*rand(.031,.148),rand(-.363,.19),rand(-.467,-.153))
			strand(TAR,[pt,pt.lerp(end,.54)+U*.047,end],[.055,.035,.001],Color("6a6959"),6)
		for i in 9:
			var p := Vector3(s*rand(.168,.246),.134,rand(.22,.544))
			var q := p+Vector3(s*.075,-.364,-.18)
			strand(TAR,[p,p.lerp(q,.5)+R*.032*s,q],[.027,.012,.001],ASH)
	# A fraying dock rope and a brass bell make the collar legible in the dark.
	tube(TAR,Vector3(0,.103,.367),Vector3(0,.046,.748),.241,.145,W,16)
	for j in 5:
		push(Vector3(0,.072,.521+j*.024),0,T-.14)
		band(75,O,.214-j*.008,.21-j*.008,.018,RED.lerp(TEA,.13*j))
		pop()
	var chain := Vector3(.013,-.131,.611)
	for j in 4:
		push(chain-U*.03*j,T*(j%2))
		ring(19,O,.019,.004,BRONZE,10,true)
		pop()
	drum(19,chain-U*.137,.045,.065,GOLD,12,.019)
	orb(ICE,chain-U*.17,Vector3.ONE*.02)
	var tail := pivot("Tail",Vector3(0,.026,-.61),trunk)
	var last := O
	for j in 10:
		var f := (j+1.)/10.
		var pt := Vector3(-f*.14,-.361*sin(f*2.57),-.676*f)
		tube(TAR,last,pt,.075-.059*f,.072-.059*f,W,10)
		orb(BONE,pt,(.067-.05*f)*Vector3(1,1,1.24),TEA,10,5)
		tube(BONE,pt,pt+Vector3(0,.095,-.069),.032-.016*f,.001,TEA,7)
		last=pt
	strand(BONE,[last,last+Vector3(.105,.078,-.01),last+Vector3(.111,.143,.069)],[.03,.02,.001],ASH)
	# Two pairs of splayed legs. The foot IK bends the hocks opposite to the wrists.
	for s:float in [-1.,1.]:
		for row:float in [-1.,1.]:
			var rear := row<0
			var leg := pivot(("Hock" if rear else "Hip")+str(int(s)),Vector3(s*(.154 if rear else .202),.778,row*.426))
			var mass := .132 if rear else .11
			orb(TAR,Vector3(0,.015,0),Vector3(mass,.213,mass*1.25),W,16,10)
			form(TAR,[Vector4(-.432,.057,.058,0),Vector4(-.312,.064,.074,0),
				Vector4(-.211,mass*.849,mass*1.04,-.017),Vector4(-.113,mass,mass*1.2,.012),Vector4(.107,.094,.143,0)],W,27,7,.007)
			for j in 4:
				var p := Vector3(s*mass*.649,.054,.058-.044*j)
				var end := Vector3(.049*s,-.368,.033-.02*j)
				strand(BONE,[p,p.lerp(end,.39)+R*.054*s,end],[.029,.021,.008],TEA)
			var shin := pivot("Shin",-U*.423,leg)
			orb(TAR,O,Vector3(.066,.07,.066),W,13,7)
			strand(TAR,[O,Vector3(0,-.107,-.027),Vector3(0,-.267,.005),-U*.405],[.058,.066,.033,.044],W,11)
			for j in 3:
				band(75,Vector3(0,-.236-.023*j,.007),.051,.056,.008,TEA)
				var p := Vector3((j-1.)*.034,-.012,.041)
				strand(BONE,[p,p+Vector3(0,-.176,-.004),Vector3(p.x*.61,-.384,.028)],[.011,.009,.005],ASH)
			pivot("Foot",-U*.404,shin)
			orb(TAR,Vector3(0,-.005,.021),Vector3(.078,.058,.109),W,16,8)
			for j in 4:
				var toe := Vector3((j-1.5)*.041,-.02,.088)
				orb(TAR,toe,Vector3(.025,.037,.047),W,10,6)
				strand(BONE,[toe,toe+Vector3(toe.x*.26,.005,.048),
					toe+Vector3(toe.x*.48,-.033,.099)],[.021,.013,.001],ASH)
	var head := pivot("Skull",Vector3(0,.052,.624),trunk)
	orb(TAR,Vector3(0,.052,.062),Vector3(.193,.185,.201),W,22,12)
	push(O,0,T)
	form(BONE,[Vector4(-.072,.051,.064,-.042),Vector4(.021,.164,.167,-.067),
		Vector4(.12,.183,.159,-.038),Vector4(.207,.158,.134,-.046),
		Vector4(.276,.091,.082,-.014),Vector4(.398,.078,.073,.016),
		Vector4(.484,.084,.059,.025),Vector4(.522,.052,.037,.028),
		Vector4(.523,.002,.003,.028)],WORN,36,6,.007)
	pop()
	orb(TAR,Vector3(0,-.016,.498),Vector3(.066,.046,.042),W,18,8)
	for s:float in [-1.,1.]:
		var eye := Vector3(s*.108,.071,.219)
		push(eye,.631*s,0,.29*s)
		orb(VOID,O,Vector3(.075,.048,.033),W,22,11)
		orb(ICE,Vector3(0,0,.031),Vector3(.021,.012,.009),W,12,6)
		orb(VOID,Vector3(0,0,.039),Vector3(.003,.01,.002))
		strand(BONE,[Vector3(-s*.058,.014,.002),Vector3(s*.014,.052,.017),Vector3(s*.121,.051,-.064)],[.028,.025,.002],ASH)
		tube(VOID,Vector3(0,-.028,.02),Vector3(.012,-.116,-.002),.011,.002)
		pop()
		orb(VOID,Vector3(s*.034,-.011,.533),Vector3(.013,.009,.009))
		prong(s,Vector3(s*.116,.133,.036),.649,-.16*s)
		strand(TAR,[Vector3(s*.115,.094,.038),Vector3(s*.212,.186,-.017),
			Vector3(s*.338,.275,-.109)],[.093,.062,.001],Color("807568"))
		for i in 6:
			var p := Vector3(s*.156,.034,.111-.022*i)
			strand(TAR,[p,p+Vector3(s*.067,-.039,-.047),p+Vector3(s*.11,-.137,-.059-i*.013)],[.033,.021,.001],W)
		strand(BONE,[Vector3(s*.159,.03,.117),Vector3(s*.152,-.064,.203),Vector3(s*.074,-.077,.347)],[.044,.036,.011],ASH)
		for j in 9:
			var p := Vector3(s*(.125-.007*j),-.051-.003*j,.183+.031*j)
			var ht := .127 if j==7 else rand(.039,.081)
			strand(BONE,[p,p-U*(ht*.51),p-U*ht-F*.016],[.016,.012,.001],ASH)
	teeth(Vector3(0,-.071,.479),.067,.027,-1.,8,.036,.008)
	orb(VOID,Vector3(0,-.112,.133),Vector3(.126,.107,.152))
	pivot("Jaw",Vector3(0,-.073,.096),head)
	for s:float in [-1.,1.]:
		strand(BONE,[Vector3(s*.1,0,0),Vector3(s*.105,-.097,.109),
			Vector3(s*.062,-.107,.319),Vector3(s*.026,-.094,.361)],[.052,.036,.029,.02],ASH,11)
		for j in 10:
			var p := Vector3(s*(.103-.0049*j),-.096,.091+.029*j)
			var ht := .076 if j==8 else rand(.024,.065)
			tube(BONE,p,p+U*ht+F*.008,.012,.001,ASH,8)
	orb(TAR,Vector3(0,-.096,.203),Vector3(.093,.029,.155),W,15,7)
	teeth(Vector3(0,-.088,.356),.047,.01,1.,5,.031,.009)
	finish("res://scenes/Hound.tscn")
