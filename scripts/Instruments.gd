class_name Instruments
extends RefCounted
## Native brass, Bakelite and enamel parts drawn at the puzzle's logical scale.
const L := preload("res://scripts/Letterpress.gd")
const R := preload("res://scripts/RelicArt.gd")
const ENAMEL := Color("142022")
const LIGHT := Color("f6dba1")
const BRASS := Color("b58a52")
const LOW := Color("593e27")
const MINT := Color("8de0d1")

static func dial_ring(c:CanvasItem,p:Vector2,r:float,w:float,col:Color,phase:=.0) -> void:
	var parts := 42
	for j in parts:
		var angle := TAU*j/parts
		var q := .5+.42*cos(angle+2.21+phase)+.08*sin(angle*4.)
		var shade := col.darkened(.53-.53*q).lightened(.14*pow(q,4.))
		c.draw_arc(p,r,angle,angle+TAU/parts+.009,4,shade,w,true)

static func screw(c:CanvasItem,p:Vector2,r:=5.) -> void:
	c.draw_circle(p+Vector2(1.,1.7),r+1.,Color("0b100ebd"))
	c.draw_circle(p,r,Color("a19276"))
	c.draw_arc(p,r-.86,2.79,5.75,15,Color("f2ce96"),1.,true)
	var d := Vector2.from_angle((p.x+p.y)*.113)*r*.72
	c.draw_line(p-d,p+d,Color("3b3223"),r*.38,true)

static func _selector(c:CanvasItem,p:Vector2,up:bool,lit:bool) -> void:
	var sign_y := -1. if up else 1.
	var y := sign_y*83.
	var col := LIGHT if lit else BRASS
	var v := p+Vector2(0,y)
	c.draw_polyline(PackedVector2Array([v+Vector2(-11,-sign_y*3.),v+Vector2(0,sign_y*3.),v+Vector2(11,-sign_y*3.)]),col,2.3,true)
	c.draw_line(v-Vector2(7,sign_y*11.),v+Vector2(7,-sign_y*11.),col,1.77,true)
	if up:
		c.draw_line(v+Vector2(0,5.),v+Vector2(0,17.),col,1.77,true)

static func rotor(c:CanvasItem,p:Vector2,r:float,number:String,value:int,steps:int,lit:bool,radio:bool) -> void:
	var bound := Rect2(p-Vector2(r+10.,102.),Vector2(2*r+20.,204.))
	var metal := Color("aab7ac") if radio else Color("c6a067")
	var color := MINT if radio and lit else LIGHT
	c.draw_rect(bound,Color("080f10a6"))
	c.draw_rect(bound,Color(BRASS,.84 if lit else .26),false,1.5,true)
	if lit:
		R.corners(c,bound.grow(-5.),color,15.,false)
		R.shade(c,bound.grow(8),Color(color,.13))
	for up in [true,false]:
		_selector(c,p,up,lit)
	c.draw_circle(p+Vector2(2,5),r+1.,Color("020708"))
	c.draw_circle(p,r,ENAMEL)
	dial_ring(c,p,r-2.,3.2,metal)
	dial_ring(c,p,r*.74,7.5,metal)
	c.draw_circle(p,r*.67,Color("071517"))
	c.draw_circle(p,r*.65,Color("162729"))
	c.draw_arc(p,r*.61,2.62,5.033,26,Color("b2d7c846"),1.3,true)
	for tick in steps*2:
		var n := Vector2.UP.rotated(TAU*tick/(steps*2))
		c.draw_line(p+n*(r*.81),p+n*r*(.919 if tick%2==0 else .86),metal,1.48 if tick%2==0 else 1.1,true)
	var d := Vector2.UP.rotated(TAU*value/steps)
	var side := d.orthogonal()*4.
	var needle := PackedVector2Array([p+d*r*.59+side,p+d*r*.59-side,p+d*r*.98])
	c.draw_colored_polygon(needle,Color("99fae7") if radio else Color("ff9265"))
	var px := 44 if number.length()==1 else 37
	L.line(c,p+Vector2(0,px*.34),number,px,color,L.TITLE,590)

static func lockwheel(c:CanvasItem,p:Vector2,x:float,number:String,lit:bool) -> void:
	var r := Rect2(p-Vector2(x,99.),Vector2(2.*x,198.))
	var body := r.grow(-8.)
	R.shadow(c,r,.83)
	c.draw_rect(r,Color("150f09"))
	c.draw_rect(r,Color("d9b379") if lit else Color("85663c"),false,2.3,true)
	R.corners(c,r.grow(-5.),LIGHT if lit else BRASS,14.,false)
	c.draw_rect(body,LOW)
	for j in 38:
		var u := (j+.5)/38.
		var light := .75*sin(PI*u)+.24*exp(-pow((u-.31)*8.,2.))
		var color := Color("3a291d").lerp(Color("c39b60") if lit else Color("876f49"),light)
		c.draw_rect(Rect2(body.position+Vector2(0,body.size.y*j/38.),Vector2(body.size.x,body.size.y/38.+.1)),color)
	for sign_x:float in [-1.,1.]:
		var a := p+Vector2(sign_x*(x-13.),0.)
		c.draw_line(a-Vector2(0,88),a+Vector2(0,88),Color("281b10ac"),1.81)
	for side:float in [-1.,1.]:
		var v := p+Vector2(0,side*65.)
		c.draw_line(v-Vector2(x-14,0),v+Vector2(x-14,0),Color("e4bf7c7c"),1.32)
		_selector(c,p,side<0,lit)
	var face := Rect2(p-Vector2(x-21,51),Vector2(2*x-42,102))
	c.draw_rect(face,Color("0b100e"))
	c.draw_rect(face.grow(-3.),Color("271f15"))
	c.draw_rect(face.grow(-6.),Color("957448"),false,1.1)
	var px := 58 if x>66 else 46
	L.line(c,p+Vector2(0,px*.34),number,px,LIGHT if lit else L.CREAM,L.TITLE,560)
	for sign_x:float in [-1.,1.]:
		L.diamond(c,p+Vector2((x-12.)*sign_x,0),3.7,LIGHT if lit else Color("aa6b3e"),true)

static func canister(c:CanvasItem,body:Rect2,f:float,label:String,selected:bool,held:bool) -> void:
	var top := body.position
	var column := body.size.y
	var width := body.size.x
	var rim := MINT if held else (LIGHT if selected else Color("847459"))
	var cap := Rect2(top+Vector2(14,-15),Vector2(45,17))
	var body_shape := PackedVector2Array([top+Vector2(0,13),top+Vector2(9,0),top+Vector2(width-8,0),
		top+Vector2(width,13),body.end,top+Vector2(0,column),top+Vector2(0,13)])
	c.draw_colored_polygon(body_shape,Color("2b3937"))
	c.draw_polyline(body_shape,rim,3.,true)
	c.draw_rect(cap,LOW)
	c.draw_rect(cap,rim,false,1.7,true)
	for j in 7:
		var p := cap.position+Vector2(5.+j*5.8,2.)
		c.draw_line(p,p+Vector2(0.,13.),BRASS,1.3)
	c.draw_polyline(PackedVector2Array([top+Vector2(72,0),top+Vector2(88,-18),top+Vector2(121,-18),top+Vector2(141,0)]),rim,6.,true)
	var window := body.grow(-15.)
	c.draw_rect(window,Color("0b1514"))
	var start := window.end-Vector2(window.size.x,f*window.size.y)
	if f>0:
		c.draw_rect(Rect2(start,Vector2(window.size.x,window.size.y*f)),Color("805021"))
		c.draw_line(start,start+Vector2(window.size.x,0),Color("e0b461"),2.6,true)
	c.draw_rect(window.grow(-4.),Color("b9956c9c"),false,1.3,true)
	c.draw_line(top+Vector2(28,23),top+Vector2(28,column-21),Color("eddca94a"),4.)
	for offset in [0.,column-38.]:
		var p := top+Vector2(0,offset+19.)
		c.draw_line(p,p+Vector2(width,0),Color(rim,.73),2.3,true)
	L.line(c,body.get_center()+Vector2(0,13),label,40,L.CREAM,L.TITLE,570)
	if selected or held:
		R.corners(c,body.grow(9.),rim,25.,false)

