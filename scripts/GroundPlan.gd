class_name GroundPlan
extends RefCounted
## Both levels are in metres, north at the top. False walls are drawn as
## continuous ink until the matching mechanism is physically opened.
const R := preload("res://scripts/RelicArt.gd")
const L := preload("res://scripts/Letterpress.gd")
const INK := Color("263b3a")
const BLUE := Color("155561")
const FIT := 30.4
const ROOMS := {
	"living":[Rect2(-6.81,-6.1,4.5,5.85),"Living room","Estar"],
	"dining":[Rect2(-6.81,-11.,4.61,4.9),"Dining room","Jantar"],
	"kitchen":[Rect2(-6.81,-17.,4.61,6.),"Kitchen","Cozinha"],
	"office":[Rect2(2.2,-6.3,4.61,6.05),"Study","Escritório"],
	"bath":[Rect2(2.2,-10.6,4.61,4.3),"Bathroom","Banheiro"],
	"service":[Rect2(2.2,-17.,4.61,6.4),"Service room","Serviço"],
	"hall":[Rect2(-2.2,-4.2,4.4,3.95),"Entrance","Hall"],
	"passage":[Rect2(-2.2,-17.,4.4,12.8),"Corridor","Corredor"],
	"winter":[Rect2(-12.76,-11.,5.95,4.7),"Winter garden","Jardim de inverno"],
	"laundry":[Rect2(-12.76,-17.,5.95,6.),"Laundry","Lavanderia"],
	"boiler":[Rect2(6.81,-17.,3.12,10.7),"Workshop","Oficina"],
	"switch":[Rect2(9.93,-17.,2.83,10.7),"Back stair","Escada de serviço"],
	"clara":[Rect2(2.896,-9.57,3.917,9.32),"Clara","Clara"],
	"parents":[Rect2(-6.813,-9.57,3.917,9.32),"Parents","Pais"],
	"landing":[Rect2(-2.896,-9.57,5.792,9.32),"Landing","Patamar"],
	"gallery":[Rect2(-6.813,-14.17,13.626,4.6),"Gallery","Galeria"],
	"piano":[Rect2(-12.76,-13.489,5.95,7.189),"Piano","Piano"],
	"study_east":[Rect2(6.813,-17.,3.118,10.7),"Sewing","Costura"],
	"loft":[Rect2(-4.54,-17.,9.08,2.83),"Archive","Arquivo"],
	"darkroom":[Rect2(-12.76,-17.,5.95,3.51),"Darkroom","Câmara escura"],
	"west_return":[Rect2(-6.813,-17.,2.273,2.83),"Passage","Passagem"],
	"east_return":[Rect2(4.54,-17.,2.273,2.83),"Passage","Passagem"]
}
const LOWER := ["hall","passage","living","office","dining","kitchen","bath","service","winter","laundry","boiler","switch"]
const UPPER := ["gallery","landing","parents","clara","piano","study_east","loft","darkroom","west_return","east_return","switch"]
const PERIMETER := [
	[-6.813,-.258,-6.813,-6.3],[6.813,-.258,6.813,-6.3],[-12.76,-6.3,-6.813,-6.3],
	[6.813,-6.3,12.76,-6.3],[-12.76,-17.,-12.76,-6.3],[12.76,-17.,12.76,-6.3],[-12.76,-17.,12.76,-17.]]
const WALLS := [
	[-6.813,-.258,-.819,-.258],[.819,-.258,6.813,-.258],
	[-2.2,-.258,-2.2,-1.945],[-2.598,-3.819,-2.2,-3.819],[-2.598,-3.819,-2.598,-6.1],
	[-2.2,-6.1,-2.2,-8.73],[-2.2,-10.76,-2.2,-12.076],[-2.2,-13.876,-2.2,-17.],
	[2.2,-.258,2.2,-1.945],[2.2,-5.825,2.2,-7.06],[2.2,-9.14,2.2,-11.794],[2.2,-13.994,2.2,-17.],
	[-6.813,-6.1,-5.52,-6.1],[-3.29,-6.1,-2.2,-6.1],[-6.813,-11.,-5.52,-11.],[-3.29,-11.,-2.2,-11.],
	[2.2,-6.3,6.813,-6.3],[2.2,-10.6,6.813,-10.6],[-4.7,-17.,-4.7,-14.4],[-5.05,-14.4,-4.7,-14.4],
	[-6.813,-6.3,-6.813,-8.878],[-6.813,-10.802,-6.813,-11.485],[-6.813,-13.947,-6.813,-17.],
	[6.813,-6.3,6.813,-11.14],[6.813,-13.32,6.813,-14.17],[6.813,-16.39,6.813,-17.],
	[-12.76,-11.,-11.1,-11.],[-8.68,-11.,-6.813,-11.],[9.93,-6.3,9.93,-13.97],[9.93,-9.16,12.76,-9.16]]
const UPPER_WALLS := [
	[-6.81,-.258,6.81,-.258],[9.931,-6.3,9.931,-6.754],[9.931,-8.794,9.931,-14.11],
	[9.931,-14.11,12.76,-14.11],[-4.54,-14.17,-4.54,-17.],[4.54,-14.17,4.54,-14.767],[4.54,-16.379,4.54,-17.],
	[-12.76,-13.489,-11.341,-13.489],[-9.251,-13.489,-6.813,-13.489],
	[-6.813,-12.575,-6.813,-14.501],[-6.813,-16.323,-6.813,-17.],[6.813,-12.575,6.813,-17.],
	[-.943,-3.772,.943,-3.772],[-.943,-3.772,-.943,-9.571],[.943,-3.772,.943,-9.571]]
const SYMMETRIC := [
	[2.896,-.26,2.896,-1.516],[2.896,-3.63,2.896,-5.977],[2.896,-8.387,2.896,-10.317],
	[2.896,-12.621,2.896,-14.17],[6.813,-6.3,6.813,-6.764],[6.813,-9.124,6.813,-10.171],
	[.943,-9.571,3.542,-9.571],[5.798,-9.571,6.813,-9.571],[.991,-14.17,4.54,-14.17]]
const UPPER_ITEMS := [
	[-5.447,-4.723,2.34,1.626],[-6.18,-4.723,.56,1.56],[5.626,-4.535,2.121,1.47],[6.32,-4.535,.371,1.38],
	[4.709,-.983,1.551,.711],[-6.105,-3.248,.841,.762],[-6.105,-6.168,.841,.762],
	[-11.967,-9.138,.866,2.32],[-10.549,-9.135,.574,1.11],[-8.283,-7.048,1.419,.894],
	[11.246,-16.119,2.346,.916],[-1.94,-13.57,1.86,1.044],[1.94,-13.57,1.86,1.044],[-8.122,-12.978,2.161,.857],
	[9.601,-12.164,.474,2.389],[-4.46,-7.41,2.38,2.653],[4.831,-7.403,2.421,2.57]]
const UPPER_LABELS := {
	"gallery":Vector2(0.,-11.769),"landing":Vector2(0.,-2.452),"parents":Vector2(-4.86,-2.071),
	"clara":Vector2(4.891,-3.21),"piano":Vector2(-9.618,-10.98),"study_east":Vector2(8.39,-10.82),
	"loft":Vector2(-.196,-15.56),"darkroom":Vector2(-9.885,-15.095)}
const LOWER_LABELS := {
	"hall":Vector2(0,-1.626),"passage":Vector2(0,-11.643),"living":Vector2(-4.575,-3.392),
	"office":Vector2(4.613,-2.338),"bath":Vector2(4.497,-8.145),"dining":Vector2(-4.5,-8.936),
	"kitchen":Vector2(-4.57,-12.611),"service":Vector2(4.486,-13.691),"boiler":Vector2(8.476,-10.511),
	"winter":Vector2(-9.788,-9.31),"laundry":Vector2(-9.618,-13.229)}
const WINDOWS := [[-4.59,-.258,2.179,0],[4.894,-.258,1.799,0],[-9.71,-6.3,3.44,0],[-12.76,-8.23,0,2.107],[.276,-17.,1.73,0]]
const LOCKS := [Vector2(-3.429,-16.783),Vector2(4.506,-16.725)]
const FURNITURE := [
	[-12.147,-12.76,.76,2.75],[-12.147,-12.76,.49,.82],[-3.,-11.61,1.06,.77],[-5.75,-16.44,1.75,.55],
	[-2.73,-14.83,.84,.97],[-4.532,-8.593,1.29,2.78],[-4.53,-8.59,.25,2.71],
	[-3.04,-4.81,.86,1.94],[-3.05,-4.42,.69,.68],[-3.05,-5.19,.69,.68],
	[-5.57,-1.79,1.04,.82],[-6.34,-3.47,.65,1.99],[-2.58,-1.16,.42,1.39],[-5.99,-5.24,1.04,.61],
	[4.73,-9.95,3.05,1.07],[4.73,-9.95,2.7,.79],[3.49,-6.92,1.76,.7],[6.27,-8.14,.63,1.33],
	[6.42,-2.24,.43,2.71],[2.62,-1.14,.47,1.31],[4.42,-4.12,2.77,1.04],[3.014,-5.652,.52,.53],
	[4.43,-4.12,.7,.53],[3.48,-4.12,.61,.57],[5.39,-4.12,.57,.69],[3.15,-11.5,.59,.59],
	[1.69,-1.21,.76,.48],[1.91,-10.12,.26,.95]]
var c:CanvasItem
var origin:Vector2
var unit:float
var factor:float

static func title(room:String) -> String:
	if not room in ROOMS:
		return GameOptions.text("Porch","Varanda")
	var entry:Array = ROOMS[room]
	return GameOptions.text(entry[1],entry[2])

func _at(x:float,z:float) -> Vector2:
	return origin+Vector2(x,z)*unit

func _box(x:float,z:float,w:float,h:float) -> Rect2:
	var dims := Vector2(w,h)*unit
	return Rect2(_at(x,z)-dims*.5,dims)

func _label(p:Vector2,word:String,col:Color,px:=21) -> void:
	var font := L.face(L.ITALIC,680,0)
	var point := p+Vector2(-font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*.5,px*.29)
	c.draw_string_outline(font,point.round(),word,HORIZONTAL_ALIGNMENT_LEFT,-1,px,6,Color("e2d4af"))
	c.draw_string(font,point.round(),word,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func _measure(a:Vector2,b:Vector2,caption:String) -> void:
	var delta := (b-a).normalized()
	var n := delta.orthogonal()
	var col := Color(INK,.71)
	c.draw_line(a,b,col,1.,true)
	for p:Vector2 in [a,b]:
		c.draw_line(p-n*8,p+n*8,col,1.,true)
		c.draw_line(p-(n+delta)*4,p+(n+delta)*4,INK,1.7,true)
	var mid := a.lerp(b,.5)
	c.draw_rect(Rect2(mid-Vector2(45.,10.),Vector2(90.,20.)),Color("e2d3ae"))
	L.line(c,mid+Vector2(0,6),caption,17,INK,R.TYPE,520,0,HORIZONTAL_ALIGNMENT_CENTER,false)

func _lock(at:Vector2) -> void:
	var col := R.CARMINE
	var k := minf(factor,1.25)
	c.draw_circle(at,14*k,Color("edd9ac"))
	c.draw_arc(at-Vector2(0,2*k),5.1*k,PI,TAU,18,col,k*2.,true)
	c.draw_rect(Rect2(at-Vector2(8,2)*k,Vector2(16,11)*k),col)
	c.draw_circle(at+Vector2(0,3*k),2.1*k,R.IVORY)

func _stairs(x:float,start:float,end:float,width:float,n:int,upstairs:bool) -> void:
	var tint := R.CARMINE
	var box := _box(x,(start+end)*.5,width,absf(start-end))
	c.draw_rect(box,Color("f1dfb9cc"))
	c.draw_rect(box,INK,false,1.7*factor,true)
	for i in range(1,n):
		var z := lerpf(start,end,i/float(n))
		c.draw_line(_at(x-width*.5,z),_at(x+width*.5,z),Color(INK,.61),1.12*factor,true)
	var dir := signf(end-start)*(-1. if upstairs else 1.)
	var tail := _at(x,end if upstairs else start)+Vector2(0,dir*8.*factor)
	var tip := _at(x,start if upstairs else end)-Vector2(0,dir*7.*factor)
	c.draw_line(tail,tip,tint,2.14*factor,true)
	for s:float in [-1.,1.]:
		c.draw_line(tip,tip+Vector2(6.*s,-dir*12.)*factor,tint,2.12*factor,true)

func _stroke(x1:float,z1:float,x2:float,z2:float,w:float=4.6) -> void:
	c.draw_line(_at(x1,z1),_at(x2,z2),INK,w*factor,true)

func _fixture(f:Array) -> void:
	var rect := _box(f[0],f[1],f[2],f[3])
	c.draw_rect(rect,Color("b7905f55"))
	c.draw_rect(rect,Color(INK,.79),false,1.28*sqrt(factor),true)

func _open(state:ActState,at:String,x1:float,z1:float,x2:float,z2:float) -> void:
	if not state.has(at):
		_stroke(x1,z1,x2,z2)
		if at in ["service_gate","upstairs"]:
			_lock((_at(x1,z1)+_at(x2,z2))*.5)
	else:
		c.draw_dashed_line(_at(x1,z1),_at(x2,z2),BLUE,2.13*factor,4.31*factor,true,true)

func draw(canvas:CanvasItem,zero:Vector2,metres:float,current:String,state:ActState) -> void:
	c = canvas
	origin = zero
	unit = metres
	factor = unit/FIT
	var high := state.upper
	var rooms := UPPER if high else LOWER
	for id:String in rooms:
		var room:Rect2 = ROOMS[id][0]
		var rect := Rect2(origin+room.position*unit,room.size*unit)
		var concealed := (id=="darkroom" and not state.has("emulsion")) or (id=="loft" and not state.has("archive"))
		c.draw_rect(rect,Color("7466493f") if concealed else Color("f5e9c058"))
		if concealed:
			for j in range(2,int(rect.size.x),9):
				var a := rect.position+Vector2(j,1)
				var reach := minf(rect.size.y-2.,rect.end.x-a.x)
				c.draw_line(a,a+Vector2(reach,reach),Color(INK,.16),1.,true)
			continue
		if current==id:
			c.draw_rect(rect,Color("307e7f51"))
			c.draw_rect(rect.grow(-4.3),Color("1d525ca9"),false,1.4,true)
		if id in ["bath","kitchen","winter","laundry"]:
			for j in range(1,int(room.size.x*2)):
				var a := rect.position+Vector2(j*unit*.5,0)
				c.draw_line(a,a+Vector2(0,rect.size.y),Color(INK,.144),.95)
		for j in range(1,int(room.size.y*2)):
			var a := rect.position+Vector2(0,j*unit*.5)
			c.draw_line(a,a+Vector2(rect.size.x,0),Color(INK,.109),.88)
	for f:Array in (UPPER_ITEMS if high else FURNITURE):
		_fixture(f)
	if high:
		for side:float in [-1.,1.]:
			for wall:Array in SYMMETRIC:
				_stroke(wall[0]*side,wall[1],wall[2]*side,wall[3])
		if state.has("archive"):
			_fixture([-3.804,-15.42,.904,1.369])
		else:
			_fixture([0.,-13.86,1.89,.468])
		if state.has("emulsion"):
			_fixture([-10.39,-16.121,3.69,1.046])
		else:
			_fixture([-10.296,-13.227,2.069,.387])
		_open(state,"upstairs",-.943,-9.571,.943,-9.571)
		_open(state,"service_gate",9.931,-8.794,9.931,-6.754)
		_open(state,"archive",-.991,-14.17,.991,-14.17)
		_open(state,"emulsion",-11.341,-13.489,-9.251,-13.489)
		_open(state,"cases_exit",4.54,-16.379,4.54,-14.767)
		_open(state,"red_exit",-6.813,-16.323,-6.813,-14.501)
	else:
		for x:float in [-1.,1.]:
			for z:float in [-.69,.69]:
				var r := _box(-4.53+1.04*x,-8.59+z,.52,.54)
				c.draw_rect(r,INK,false,1.13*factor,true)
				c.draw_circle(_at(-4.53+.4*x,-8.59+z),.155*unit,INK,false,1.1*factor,true)
		for item in [[8.402,-6.75,2.05,.461],[-11.834,-15.34,1.17,.91],[-11.75,-7.39,.73,.711],[-7.6,-7.42,.63,.737]]:
			_fixture(item)
		c.draw_circle(_at(8.277,-13.422),.746*unit,INK,false,1.83*factor,true)
		c.draw_circle(_at(8.277,-13.422),.536*unit,INK,false,1.09*factor,true)
		var bird := _at(-9.842,-7.394)
		c.draw_circle(bird,.394*unit,BLUE,true,-1.,true)
		L.diamond(c,bird,6.2*factor,R.IVORY,true)
		c.draw_arc(_at(-.819,-.258),1.638*unit,-PI*.5,0.,36,INK,1.1*factor,true)
		c.draw_line(_at(-.819,-.258),_at(-.819,-1.896),INK,1.44*factor,true)
		for lock:Vector2 in LOCKS:
			_lock(origin+lock*unit)
	_stairs(0.,-4.16,-8.19,1.65,19,high)
	_stairs(11.345,-13.98,-9.21,2.39,21,high)
	for wall:Array in PERIMETER:
		_stroke(wall[0],wall[1],wall[2],wall[3],5.8)
	for wall:Array in (UPPER_WALLS if high else WALLS):
		_stroke(wall[0],wall[1],wall[2],wall[3])
	for win:Array in WINDOWS:
		var pos := _at(win[0],win[1])
		var delta := Vector2(win[2],win[3])*unit*.5
		c.draw_line(pos-delta,pos+delta,Color("f7e1ad"),3.6*factor,true)
		c.draw_line(pos-delta,pos+delta,INK,1.*factor,true)
	var labels := UPPER_LABELS if high else LOWER_LABELS
	for id:String in labels:
		if (id=="loft" and not state.has("archive")) or (id=="darkroom" and not state.has("emulsion")):
			continue
		var at:Vector2 = labels[id]
		var point := origin+unit*at
		var size := 20 if id not in ["winter","darkroom","study_east","boiler"] else 18
		if factor>1.44:
			size += 3
		var goal:Vector2 = ActState.ROOM_TARGETS.get(state.marker(),Vector2.INF)
		if state.map_pin().is_finite() and at.distance_to(state.map_pin())<.89:
			point.y -= 17.
		if goal.is_finite() and absf(at.y-goal.y)<.69 and absf(at.x-goal.x)<1.84:
			point.y += 23.
		if current==id:
			point.y -= 18.
		_label(point,title(id),R.CARMINE if current==id else INK,size)
	_measure(_at(-6.8,.58),_at(6.8,.58),GameOptions.text("13.60 m","13,60 m"))
	_measure(_at(-12.76,-17.78),_at(12.76,-17.78),GameOptions.text("25.52 m","25,52 m"))
	if factor<1.07:
		R.etch(c,R.Mark.MANOR,Rect2(762,499,108,92),Color(INK,.718))
		L.line(c,Vector2(170,544),"S. M.",24,Color(INK,.71),R.HAND,660,0,HORIZONTAL_ALIGNMENT_CENTER,false)
	c = null
