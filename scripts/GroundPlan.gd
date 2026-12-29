class_name GroundPlan
extends RefCounted
## Measured plan of the ground floor. Openings follow HouseInterior.build_shell.
const R := preload("res://scripts/RelicArt.gd")
const L := preload("res://scripts/Letterpress.gd")
const INK := Color("263b3a")
const ROOMS := {
	"living": [Rect2(-6.8,-6.1,4.6,5.85),"Living room","Estar"],
	"dining": [Rect2(-6.8,-11.,4.6,4.9),"Dining room","Jantar"],
	"kitchen": [Rect2(-6.8,-17.,4.6,6.),"Kitchen","Cozinha"],
	"office": [Rect2(2.2,-6.3,4.6,6.05),"Study","Escritório"],
	"bath": [Rect2(2.2,-10.6,4.6,4.3),"Bathroom","Banheiro"],
	"service": [Rect2(2.2,-17.,4.6,6.4),"Service room","Serviço"],
	"hall": [Rect2(-2.2,-4.2,4.4,3.95),"Entrance","Hall"],
	"passage": [Rect2(-2.2,-17.,4.4,12.8),"Corridor","Corredor"]}
const WALLS := [
	[-6.8,-.258,-.819,-.258],[.819,-.258,6.8,-.258],[-6.8,-.258,-6.8,-17.],[6.8,-.258,6.8,-17.],[-6.8,-17.,6.8,-17.],
	[-2.2,-.258,-2.2,-2.03],[-2.2,-3.718,-2.2,-8.94],[-2.2,-10.485,-2.2,-12.186],[-2.2,-13.915,-2.2,-17.],
	[2.2,-.258,2.2,-2.03],[2.2,-3.718,2.2,-7.206],[2.2,-8.944,2.2,-11.89],[2.2,-13.648,2.2,-17.],
	[-6.8,-6.1,-5.369,-6.1],[-3.36,-6.1,-2.2,-6.1],[-6.8,-11.,-5.369,-11.],[-3.36,-11.,-2.2,-11.],
	[2.2,-6.3,6.8,-6.3],[2.2,-10.6,6.8,-10.6],[-4.7,-17.,-4.7,-14.4],[-5.05,-14.4,-4.7,-14.4]]
const FURNITURE := [
	[-6.21,-12.76,.76,2.75],[-6.18,-12.76,.49,.82],[-3.,-11.61,1.06,.77],[-5.75,-16.44,1.75,.55],
	[-2.73,-14.83,.84,.97],[-4.532,-8.593,1.29,2.78],[-4.53,-8.59,.25,2.71],
	[-3.04,-4.81,.86,1.94],[-3.05,-4.42,.69,.68],[-3.05,-5.19,.69,.68],
	[-5.57,-1.79,1.04,.82],[-6.34,-3.47,.65,1.99],[-2.58,-1.16,.42,1.39],[-5.99,-5.24,1.04,.61],
	[4.73,-9.95,3.05,1.07],[4.73,-9.95,2.7,.79],[3.49,-6.92,1.76,.7],[6.27,-8.14,.63,1.33],
	[6.42,-2.24,.43,2.71],[2.62,-1.14,.47,1.31],[4.42,-4.12,2.77,1.04],[4.49,-5.19,.52,.53],
	[4.43,-4.12,.7,.53],[3.48,-4.12,.61,.57],[5.39,-4.12,.57,.69],[3.15,-11.5,.59,.59],
	[1.69,-1.21,.76,.48],[1.91,-10.12,.26,.95]]
const WINDOWS := [[-4.59,-.258,2.179,0],[4.894,-.258,1.799,0],[-6.8,-8.83,0,1.81],[-6.8,-12.67,0,1.52],[.276,-17.,1.73,0]]
const LOCKS := [Vector2(-3.429,-16.783),Vector2(4.506,-16.725),Vector2(0,-9.63)]
const LABELS := {"living":-2.66,"office":-2.56,"bath":-8.04,"service":-13.59,"dining":-8.58,"kitchen":-13.57,"passage":-12.18,"hall":-1.51}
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

func draw(canvas:CanvasItem,zero:Vector2,metres:float,current:String) -> void:
	c = canvas
	origin = zero
	unit = metres
	factor = unit/32.
	var bounds := Rect2(_at(-6.8,-17.),Vector2(13.6,16.74)*unit)
	c.draw_rect(bounds,Color("f5e9c060"))
	for id in ROOMS:
		var room:Rect2 = ROOMS[id][0]
		var rect := Rect2(origin+room.position*unit,room.size*unit)
		if id==current:
			c.draw_rect(rect,Color("307e7f48"))
			c.draw_rect(rect.grow(-5.),Color("1d525ca9"),false,1.45,true)
		if id in ["bath","kitchen"]:
			for j in range(1,int(room.size.x*2)):
				var p := rect.position+Vector2(j*unit*.5,0)
				c.draw_line(p,p+Vector2(0,rect.size.y),Color(INK,.15),.95)
		for j in range(1,int(room.size.y*2)):
			var p := rect.position+Vector2(0,j*unit*.5)
			c.draw_line(p,p+Vector2(rect.size.x,0),Color(INK,.13),.88)
	for f in FURNITURE:
		var rect := _box(f[0],f[1],f[2],f[3])
		c.draw_rect(rect,Color("b7905f55"))
		c.draw_rect(rect,Color(INK,.79),false,1.28*sqrt(factor),true)
	for x:float in [-1.,1.]:
		for z:float in [-.69,.69]:
			var r := _box(-4.53+1.04*x,-8.59+z,.52,.54)
			c.draw_rect(r,INK,false,1.13*factor,true)
			c.draw_circle(_at(-4.53+.4*x,-8.59+z),.155*unit,INK,false,1.1*factor,true)
	for i in 18:
		var z := -4.2-.215*i
		c.draw_line(_at(-.81,z),_at(.81,z),Color(INK,.83),1.23*factor,true)
	c.draw_rect(_box(0.,-6.83,1.64,5.26),INK,false,1.7*factor,true)
	var point := _at(0,-8.97)
	c.draw_line(_at(0,-4.25),point,R.CARMINE,1.96*factor,true)
	for s:float in [-1.,1.]:
		c.draw_line(point,point+Vector2(6*s,12)*factor,R.CARMINE,1.8*factor,true)
	for wall in WALLS:
		c.draw_line(_at(wall[0],wall[1]),_at(wall[2],wall[3]),INK,(5.6 if wall==WALLS[0] or wall==WALLS[1] else 5.)*factor,true)
	for win in WINDOWS:
		var pos := _at(win[0],win[1])
		var delta := Vector2(win[2],win[3])*unit*.5
		c.draw_line(pos-delta,pos+delta,Color("f7e1ad"),3.6*factor,true)
		c.draw_line(pos-delta,pos+delta,INK,1.*factor,true)
	c.draw_arc(_at(-.819,-.258),1.638*unit,-PI*.5,0.,36,INK,1.1*factor,true)
	c.draw_line(_at(-.819,-.258),_at(-.819,-1.896),INK,1.44*factor,true)
	for lock:Vector2 in LOCKS:
		_lock(origin+lock*unit)
	for room in ROOMS:
		var rect:Rect2 = ROOMS[room][0]
		var x := rect.get_center().x
		var p := _at(x,LABELS[room])
		var outside := absf(x)>1 and factor<1.29
		if outside:
			var edge := _at(7.1*signf(x),LABELS[room])
			c.draw_line(edge,edge+Vector2(signf(x)*33,0),Color(INK,.75),1.25,true)
			L.diamond(c,edge,3.7,INK,true)
			p = _at(10.36*signf(x),LABELS[room])
		_label(p,title(room),R.CARMINE if current==room else INK,24 if outside else 21)
		if current==room and outside:
			c.draw_line(p+Vector2(-33,17),p+Vector2(33,17),R.CARMINE,1.45,true)
	_measure(_at(-6.8,.58),_at(6.8,.58),GameOptions.text("13.60 m","13,60 m"))
	_measure(_at(-6.8,-17.9),_at(6.8,-17.9),GameOptions.text("North","Norte").to_upper())
	if factor<1.07:
		R.etch(c,R.Mark.KEY,Rect2(749,34,93,97),Color(INK,.75))
		R.etch(c,R.Mark.MANOR,Rect2(757,534,96,86),Color(INK,.73))
		L.line(c,Vector2(128,566),"S. M.",26,Color(INK,.69),R.HAND,660,0,HORIZONTAL_ALIGNMENT_CENTER,false)
	c = null

