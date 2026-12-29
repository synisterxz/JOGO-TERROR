class_name RelicArt
extends RefCounted
## Shared native canvas materials. All coordinates are local to the calling page.
const L := preload("res://scripts/Letterpress.gd")
const HAND := preload("res://assets/fonts/caveat.ttf")
const TYPE := preload("res://assets/fonts/courierprime.ttf")
const PULP := preload("res://assets/art/fibras.res")
const PRINTS := preload("res://assets/art/tinta.res")
const PEN := Color("30291e")
const CARMINE := Color("872f20")
const INDIGO := Color("183e4a")
const BRASS := Color("d5af76")
const IVORY := Color("fff2cf")
const COLD := Color("abc1bd")
const LEATHER := Color("192528")
const SHADOW := Color("030605")
const ETCHINGS := [
	Rect2(0,0,415,414), Rect2(431,4,387,399), Rect2(845,9,397,400),
	Rect2(13,485,395,310), Rect2(450,441,347,377), Rect2(842,453,405,350),
	Rect2(4,846,400,401), Rect2(416,911,418,328), Rect2(865,838,343,402)]
enum Mark { MANOR, RAVEN, WELL, TAPE, KEY, LETTERS, CHAPEL, SHED, HARE }
static var _haze: GradientTexture2D

static func etch(c:CanvasItem, id:int, box:Rect2, pigment:Color = PEN) -> void:
	var sample:Rect2 = ETCHINGS[id]
	var ratio := minf(box.size.x/sample.size.x,box.size.y/sample.size.y)
	var area := Rect2(box.get_center()-sample.size*ratio*.5,sample.size*ratio)
	c.draw_texture_rect_region(PRINTS,area,sample,pigment)

static func shade(c:CanvasItem, r:Rect2, color:Color) -> void:
	if not _haze:
		_haze = GradientTexture2D.new()
		_haze.fill = GradientTexture2D.FILL_RADIAL
		_haze.fill_from = Vector2(.5,.5)
		_haze.fill_to = Vector2(1,.5)
		_haze.width = 256
		_haze.height = 128
		_haze.gradient = Gradient.new()
		_haze.gradient.offsets = PackedFloat32Array([0.,.39,.75,1.])
		_haze.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,.83),Color(1,1,1,.315),Color(1,1,1,0)])
	c.draw_texture_rect(_haze,r,false,color)

static func shadow(c:CanvasItem,r:Rect2,opacity:=.6) -> void:
	for j in [12,6,2]:
		var rect := r.grow(j*.5)
		rect.position += Vector2(1.5,2.+j*.37)
		c.draw_rect(rect,Color(SHADOW,opacity*(.43-j*.023)))

static func corners(c:CanvasItem,r:Rect2,color:Color,length:=31.,complex:=true) -> void:
	for sx:float in [-1.,1.]:
		for sy:float in [-1.,1.]:
			var d := Vector2(sx,sy)
			var p := r.get_center()-r.size*.5*d
			var a := Vector2(sx,0)
			var b := Vector2(0,sy)
			c.draw_polyline(PackedVector2Array([p+b*length,p+b*6,p+a*6,p+a*length]),color,1.4,true)
			if complex:
				L.diamond(c,p+d*6.5,2.7,color,true)
				var frame := PackedVector2Array()
				for i in 19:
					var rad := PI*.5*i/18.
					frame.append(p+(a*cos(rad)+b*sin(rad))*15.)
				c.draw_polyline(frame,Color(color,color.a*.73),1.25,true)
				for v:Vector2 in [a,b]:
					L.diamond(c,p+v*(length+3),2.75,color,true)

static func skin(c:CanvasItem,r:Rect2) -> void:
	shadow(c,r,.91)
	c.draw_rect(r,Color("080f11"))
	c.draw_texture_rect(PULP,r.grow(-1),false,LEATHER)
	shade(c,Rect2(r.position-Vector2(100,120),r.size*Vector2(1.3,1.)),Color("3149514b"))
	c.draw_rect(r.grow(-5),Color("504636"),false,1.3,true)
	c.draw_rect(r.grow(-13),Color("ad86566e"),false,1.,true)
	c.draw_rect(r.grow(-18),Color("483b2f"),false,.9,true)
	corners(c,r.grow(-13),Color(BRASS,.84),53.)
	for sx:float in [-1.,1.]:
		var x := r.get_center().x-(r.size.x*.5-8.5)*sx
		c.draw_dashed_line(Vector2(x,r.position.y+47),Vector2(x,r.end.y-47),Color("ebc89445"),1.,4.8)
		c.draw_line(Vector2(x+sx*3,r.position.y+61),Vector2(x+sx*3,r.end.y-61),Color("080c0b9d"),1.)

static func flourish(c:CanvasItem,mid:Vector2,half:float,color:Color) -> void:
	L.diamond(c,mid,5.,color,false)
	L.diamond(c,mid,1.85,color,true)
	for side:float in [-1.,1.]:
		var v := Vector2(side,0)
		for f in [-1.,1.]:
			var petal := PackedVector2Array()
			for i in 18:
				var t := float(i)/17.
				petal.append(mid+v*(8.+t*34.)+Vector2(0,-f*4.6*sin(t*PI*1.32)*(1.-.5*t)))
			c.draw_polyline(petal,Color(color,color.a*.89),1.15,true)
		c.draw_line(mid+v*47,mid+v*half,Color(color,color.a*.5),1.,true)
		L.diamond(c,mid+v*half,2.65,color,true)

static func fold(c:CanvasItem,a:Vector2,b:Vector2,opacity:=1.) -> void:
	var n := (b-a).normalized().orthogonal()
	c.draw_line(a-n*3.,b-n*3.,Color(PEN,.042*opacity),6.,true)
	c.draw_line(a,b,Color(PEN,.15*opacity),1.25,true)
	c.draw_line(a+n*1.4,b+n*1.4,Color(IVORY,.51*opacity),1.6,true)
	c.draw_line(a+n*4.,b+n*4.,Color(IVORY,.16*opacity),4.,true)

static func paper(c:CanvasItem,r:Rect2,tint:=Color("f7e5bd"),layers:=1,crease:=false) -> void:
	shadow(c,r)
	for i in range(layers,0,-1):
		var offset := Vector2(-i*3 if i%2 else i*4,i*4)
		var under := Rect2(r.position+offset,r.size)
		c.draw_rect(under,tint.darkened(.23+.06*i))
		c.draw_rect(under,Color(PEN,.53),false,.9)
	c.draw_texture_rect(PULP,r,false,tint)
	c.draw_rect(r.grow(-1),Color("82562c6a"),false,1.,true)
	if crease:
		for f in [.334,.668]:
			var x:float = r.size.x*f
			fold(c,r.position+Vector2(x,2),r.position+Vector2(x+.6,r.size.y-3),.66)
		fold(c,r.position+Vector2(2,r.size.y*.5),r.end-Vector2(2,r.size.y*.5),.58)

static func strip(c:CanvasItem,p:Vector2,angle:float,length:=132.,width:=40.) -> void:
	var along := Vector2.from_angle(angle)
	var normal := Vector2(-along.y,along.x)
	var rim := PackedVector2Array()
	for side:float in [-1.,1.]:
		for j in 17:
			var n := (-.5+j/16.)*width
			rim.append(p+(along*(length*.5+1.75*sin(53.42*j))+normal*n)*side)
	c.draw_colored_polygon(rim,Color("d0ad65a2"))
	for j in range(-2,3):
		var a := p+normal*j*width*.234
		c.draw_line(a-along*length*.49,a+along*length*.49,Color("fff3c431") if j!=2 else Color("562d1048"),1.)

static func brass_clip(c:CanvasItem,p:Vector2) -> void:
	var pts := PackedVector2Array([p+Vector2(-9,48),p+Vector2(-9,0)])
	for i in 19:
		pts.append(p+Vector2.from_angle(PI+PI*i/18.)*9.)
	pts.append(p+Vector2(9,54))
	for i in 19:
		pts.append(p+Vector2(2.,54)+Vector2.from_angle(PI*i/18.)*7.)
	pts.append(p+Vector2(-5,10))
	for i in 19:
		pts.append(p+Vector2(0,10)+Vector2.from_angle(PI+PI*i/18.)*5.)
	pts.append(p+Vector2(5,45))
	c.draw_polyline(Transform2D(0.,Vector2(2,3))*pts,Color("351b0e73"),4.,true)
	c.draw_polyline(pts,Color("664620"),3.1,true)
	c.draw_polyline(Transform2D(0.,Vector2(-.6,0))*pts,Color("f8d487"),1.4,true)

static func seal(c:CanvasItem,p:Vector2,r:float,mark:String,color:=CARMINE,lines:=true) -> void:
	for radius:float in [r,r*.91,r*.63]:
		c.draw_circle(p,radius,Color(color,.74),false,1.55 if radius!=r else 2.3,true)
	for i in 21:
		var theta := TAU*float(i)/21.
		var v := Vector2.from_angle(theta)
		c.draw_line(p+v*r*.7,p+v*r*.82,Color(color,.57),1.25,true)
	if lines:
		for h in [-10,0,10]:
			var wave := PackedVector2Array()
			for i in 34:
				wave.append(p+Vector2(-r*.64-i*2.5,h+sin(i*.39)*2.2+i*.18))
			c.draw_polyline(wave,Color(color,.6),1.52,true)
	var px := roundi(r*(.99 if mark.length()<=1 else .61))
	L.line(c,p+Vector2(0,px*.34),mark,px,color,L.TITLE,690,0,HORIZONTAL_ALIGNMENT_CENTER,false)

static func sun(c:CanvasItem,p:Vector2,r:float,col:Color) -> void:
	var stroke := PackedVector2Array()
	for i in 54:
		var t := TAU*i/50.
		stroke.append(p+Vector2.from_angle(t)*(r*.49+sin(t*4.47)*.72))
	c.draw_polyline(stroke,col,2.3,true)
	for i in 11:
		var t := TAU*i/11.
		var a := p+Vector2.from_angle(t)*(r*.64)
		var b := p+Vector2.from_angle(t+.064*cos(t*8.))*(r*(1.05+.096*sin(t*4.)))
		c.draw_line(a,b,col,1.87,true)

static func keycap(c:CanvasItem,p:Vector2,s:String,alpha:=1.,px:=17) -> float:
	var w := maxf(33.,L.face(L.BODY,670,1).get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+18.)
	var box := Rect2(p-Vector2(w*.5,15.5),Vector2(w,31))
	c.draw_rect(box,Color(SHADOW,.68*alpha))
	c.draw_rect(box,Color(BRASS,.68*alpha),false,1.1,true)
	c.draw_line(Vector2(box.position.x,box.end.y-2.),box.end-Vector2(0,2),Color(BRASS,.29*alpha),1.)
	L.line(c,p+Vector2(1,px*.33),s,px,Color(L.GOLD,alpha),L.BODY,670,1)
	return w


static func locket(c:CanvasItem,p:Vector2,k:float,col:Color) -> void:
	# Warded keyhole surrounded by a pair of engraved sprigs.
	for r in [26.,31.]:
		c.draw_circle(p,k*r,Color(col,col.a*(.89 if r<30 else .53)),false,1.28*k,true)
	for s:float in [-1.,1.]:
		var arm := PackedVector2Array()
		for j in 25:
			var t := j/24.
			arm.append(p+Vector2((27.+t*70.)*s,11.-13.*sin(t*PI*.79)+t*1.8)*k)
		c.draw_polyline(arm,col,1.26*k,true)
		for j in [4,8,12,16,20]:
			var q := arm[j]
			var height:float = (1.-j/32.)*13.*k
			var end := q+Vector2(s*1.07,-1.)*height
			var mid := q.lerp(end,.5)
			c.draw_colored_polygon(PackedVector2Array([q,mid+Vector2(-s*.14,-.17)*height,end,mid+Vector2(s*.18,.14)*height]),Color(col,col.a*.92))
			c.draw_line(q,q+Vector2(s*1.3,.58)*height,Color(col,col.a*.82),k,true)
		L.diamond(c,arm[-1],2.5*k,col,true)
		L.diamond(c,p+Vector2(0,s*31)*k,4.8*k,col,true)
		for j in 6:
			var v := Vector2.from_angle((-.83+j*.19)+(PI if s<0 else 0.))
			c.draw_line(p+v*26*k,p+v*30*k,Color(col,col.a*.68),1.2*k,true)
	c.draw_circle(p-Vector2(0,6)*k,7.65*k,col)
	c.draw_colored_polygon(PackedVector2Array([p-Vector2(2.8,3)*k,p+Vector2(2.8,-3)*k,p+Vector2(6.2,14)*k,p+Vector2(-6.2,14)*k]),col)

static func ribbon(c:CanvasItem,r:Rect2,col:Color) -> void:
	# Solid strip at reading width with transparent tails behind it.
	c.draw_rect(r,col)
	for sign_x:float in [-1.,1.]:
		var edge := r.get_center()+Vector2(r.size.x*.5*sign_x,-r.size.y*.5)
		for j in 22:
			var x := j*3.5*sign_x
			var alpha := (1.-smoothstep(0.,1.,j/22.))*col.a
			c.draw_rect(Rect2(edge+Vector2(x,0),Vector2(sign_x*3.51,r.size.y)).abs(),Color(col,alpha))

