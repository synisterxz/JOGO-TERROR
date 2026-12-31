extends "res://tools/NightForge.gd"
## Grounded storm lamp. The teal glass above a red pouch identifies a
## place where Lucas can find ammunition without opening the journal.
func sanctuary() -> void:
	prepare("Sanctuary")
	pivot("Column",O)
	# Base extends through the steepest banks. The oil tank is inset on
	# either side to leave a clear path past the foot of the post.
	drum(14,U*.015,.287,.466,W,8,.256)
	drum(18,U*.332,.214,.231,W,12,.133)
	drum(2,U*1.711,.111,2.882,W,12,.084)
	solid(U*1.475,Vector3(.31,3.2,.311))
	for height:float in [.37,.45,.764,.807,1.94,2.37,2.944,3.109]:
		drum(19,U*height,.124 if height<1. else .099,.041,BRONZE,14)
	drum(18,U*3.155,.148,.09,W,10,.09)
	orb(19,U*3.245,Vector3(.045,.07,.045),BRONZE)
	# Iron scroll under the cantilevered arm. The chain and the loop of
	# the lantern meet at the moving pivot.
	beam(2,Vector3(0,2.995,-.201),Vector3(0,2.995,.986),.097,.118)
	strand(18,[U*2.331,Vector3(0,2.593,.182),Vector3(0,2.834,.439),Vector3(0,2.945,.895)],[.029,.025,.022,.017])
	push(Vector3(0,2.789,.215),T)
	ring(18,O,.131,.016,W,16,true)
	for i in 4:
		var d := R.rotated(F,i*T)
		tube(19,O,d*.126,.006)
	orb(19,O,Vector3.ONE*.033)
	pop()
	for j in 4:
		push(Vector3(0,2.953-j*.043,.887),j*T)
		ring(19,O,.029,.006,BRONZE,12,true)
		pop()
	for s:float in [-1.,1.]:
		box(18,Vector3(.059*s,2.998,.015),Vector3(.022,.162,.241))
		tube(19,Vector3(.057*s,2.998,.061),Vector3(.084*s,2.998,.061),.022)
		for i in 6:
			tube(19,Vector3(.067*s,.523+.043*i,.091),Vector3(.069*s,.556+.043*i,.09),.007)
	# Pale bands can be read even at fog distance.
	band(AMBER,U*1.649,.113,.113,.008)
	band(19,U*1.679,.113,.113,.015)
	band(19,U*1.622,.113,.113,.015)
	pivot("Cage",Vector3(0,2.802,.887))
	ring(19,-U*.052,.063,.011,BRONZE,20,true)
	drum(18,-U*.144,.174,.104,W,10,.072)
	drum(18,-U*.226,.332,.108,W,10,.174)
	drum(19,-U*.276,.337,.022,BRONZE,10)
	drum(19,-U*.299,.226,.026,W,10)
	drum(18,-U*.702,.198,.102,W,10,.219)
	drum(19,-U*.654,.229,.035,W,10)
	orb(19,-U*.783,Vector3(.061,.069,.061),BRONZE)
	for i in 8:
		var theta := TAU*i/8.
		var d := F.rotated(U,theta)
		tube(18,d*.228-U*.29,d*.189-U*.661,.012)
		drum(19,d*.21-U*.468,.022,.031,W,9)
		tube(AMBER,d*.119-U*.328,d*.119-U*.613,.006)
	orb(LAMP,-U*.457,Vector3(.112,.173,.112),W,20,11)
	drum(AMBER,-U*.49,.136,.207,W,12,.143)
	bulb("Wick",Vector3(0,-.489,.083),Color("ffad57"),3.85,5.67)
	var cone := spot("Pool",-U*.814,-U*3.042,Color("ffb265"),9.7,7.6,63.)
	cone.spot_attenuation = 1.37
	cone.spot_angle_attenuation = 1.12
	cone.light_size = .074
	pivot("Cache",Vector3(0,1.236,.145))
	box(75,O,Vector3(.334,.243,.107),HAND_COLOR)
	box(LINER,F*.055,Vector3(.301,.2,.015))
	box(75,F*.069+U*.071,Vector3(.348,.098,.035),Color("62392a"))
	for s:float in [-1.,1.]:
		box(75,Vector3(.139*s,.006,.081),Vector3(.027,.205,.012),Color("37251e"))
		rivet(Vector3(.139*s,-.045,.09),.012)
		tube(19,Vector3(.148*s,.09,-.014),Vector3(.017*s,.158,-.133),.008)
	for i in 5:
		var pt := Vector3(-.089+i*.044,-.043,.074)
		drum(19,pt,.013,.059,GOLD,10)
		drum(RAD,pt+U*.034,.012,.009)
		orb(19,pt+U*.046,Vector3(.009,.015,.009),BRONZE)
	box(19,F*.09+U*.052,Vector3(.111,.044,.009))
	text("S  •  M",Vector3(0,.052,.096),.024,INK,0.,0.,DISPLAY)
	bulb("Signal",Vector3(0,.008,.177),Color("77f8ca"),.38,.937)
	hit("cache",Vector3(0,-.017,.005),Vector3(.694,.653,.531),2.48)
	finish("res://scenes/Sanctuary.tscn")

const HAND_COLOR := Color("744630")
