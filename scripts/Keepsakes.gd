class_name Keepsakes
extends RefCounted
## Physical objects opposite the text, also used for the inventory.
const R := preload("res://scripts/RelicArt.gd")
const C := preload("res://scripts/Correspondence.gd")
const L := preload("res://scripts/Letterpress.gd")
const Kit := preload("res://scripts/FieldKit.gd")
const GOLD := Color("dfc083")
const METAL := Color("898372")
const BLACK := Color("111718")
const RED := Color("993821")
const COL := 264.
const PRINT_RECT := Rect2(71,299,387,256.2)
const EMBLEMS := {"book":R.Mark.LETTERS,"chapel":R.Mark.CHAPEL,"wash":R.Mark.LETTERS,"stop":R.Mark.LETTERS,
	"trunk":R.Mark.LETTERS,"mail":R.Mark.LETTERS,"helena":R.Mark.LETTERS,"well":R.Mark.WELL,
	"gate":R.Mark.KEY,"tin":R.Mark.KEY,"drawer":R.Mark.KEY,"office_key":R.Mark.KEY,"clock":R.Mark.KEY,
	"seating":R.Mark.KEY,"fuel":R.Mark.SHED,"east":R.Mark.SHED,"west":R.Mark.SHED,
	"north":R.Mark.SHED,"ceramic":R.Mark.HARE,"marks":R.Mark.HARE,"fridge":R.Mark.HARE,
	"tree":R.Mark.RAVEN,"tv":R.Mark.TAPE,"hearth":R.Mark.RAVEN,"press":R.Mark.RAVEN,
	"schematic":R.Mark.SHED,"generator":R.Mark.SHED,"survey":R.Mark.SHED}

static func symbol(id:String) -> int:
	if C.tag(id)==2:
		return R.Mark.TAPE
	return EMBLEMS.get(id,R.Mark.MANOR)

static func _caption(c:CanvasItem,p:Vector2,s:String,sz:int,ink:Color,face:Font=R.TYPE,weight:=560) -> void:
	while sz>14 and L.face(face,weight,0).get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>398:
		sz -= 1
	L.line(c,p,s,sz,ink,face,weight,0,HORIZONTAL_ALIGNMENT_CENTER,false)

static func envelope(c:CanvasItem,id:String,back:bool) -> void:
	var area := Rect2(73,317,382,244)
	var flap := Vector2(COL,471)
	var shade := Color("71431e9c")
	R.paper(c,area,Color("d4ab71") if id=="trunk" else Color("ebd8b2"),2)
	if back:
		var crease := Vector2(COL,395)
		var bottom := PackedVector2Array([Vector2(75,559),crease,Vector2(453,559)])
		c.draw_colored_polygon(bottom,Color("9b63342d"))
		c.draw_polyline(bottom,shade,1.2,true)
		var fold := PackedVector2Array([Vector2(74,318),flap,Vector2(454,318)])
		c.draw_polyline(fold,Color("492a1964"),7.,true)
		c.draw_colored_polygon(fold,Color("cab487"))
		c.draw_polyline(fold,shade,1.8,true)
		if id=="trunk":
			R.strip(c,flap,.1,142.,52.)
		else:
			c.draw_circle(flap+Vector2(1,3),26,Color("51311471"))
			c.draw_circle(flap,25.,Color("732516"))
			c.draw_circle(flap,19.,Color("b56140"),false,2.3,true)
			c.draw_circle(flap,16.,Color("4e180e"),false,1.5,true)
			_caption(c,flap+Vector2(0,7),"M",21,Color("c5804e"),L.TITLE,600)
		return
	var stamp := Rect2(361,337,69,82)
	c.draw_rect(stamp.grow(4.),Color("ecd9ae"))
	c.draw_rect(stamp,Color("567468"))
	R.etch(c,R.Mark.CHAPEL,stamp.grow(-6.),Color("fbefd1"))
	for j in range(0,69,7):
		for y in [333.,423.]:
			c.draw_circle(Vector2(364+j,y),1.6,Color("886341"))
	R.seal(c,Vector2(349,380),31.,"SM",Color("6b381f"),true)
	for dy in [459.,513.]:
		c.draw_line(Vector2(105,dy),Vector2(422,dy),shade,1.15,true)
	if id=="trunk":
		var cut := Rect2(91,340,133,40)
		c.draw_rect(cut,Color("603c28"))
		c.draw_rect(cut.grow(-2),Color("182225"))
		c.draw_dashed_line(cut.position,cut.position+Vector2(133,0),Color("ead1a3"),1.6,5.)
	var who := {"trunk":"Lucas Mendes","book":"Helena Mendes","mail":"Antônio Reis","chapel":"Antônio Reis","recipe":"Lucas  e  Clara",
		"stop":"Lucas","wash":"Dona Helena"}
	_caption(c,Vector2(245,451),who.get(id,"Lucas"),39,R.INDIGO,R.HAND,610)
	_caption(c,Vector2(255,505),"Sítio Santa Mônica",28,R.INDIGO,R.HAND,600)
	if id in C.STAMPS:
		R.seal(c,Vector2(403.,508.),29.,C.STAMPS[id],R.CARMINE,false)

static func book(c:CanvasItem) -> void:
	var card := Rect2(125,259,280,344)
	R.shadow(c,card.grow(9.),.89)
	c.draw_rect(Rect2(132,267,282,342),Color("4b1a15"))
	for j in 5:
		c.draw_rect(Rect2(130+j,267+j,280,339),Color("a88c59") if j%2 else Color("765332"))
	c.draw_texture_rect(R.PULP,card,false,Color("7c342b"))
	c.draw_rect(Rect2(130,260,23,342),Color("4919178d"))
	c.draw_line(Vector2(156,263),Vector2(156,600),Color("3b1210"),2.)
	for dy in [275.,295.,566.,586.]:
		c.draw_rect(Rect2(126,dy,28,5),Color("ba8956"))
	var inset := Rect2(170,275,219,309)
	c.draw_rect(inset,Color("e4b87998"),false,1.45,true)
	R.corners(c,inset.grow(-6),GOLD,23.)
	R.sun(c,Vector2(278,360),37.,GOLD)
	_caption(c,Vector2(278,441),"H. M.",37,GOLD,L.TITLE)
	R.flourish(c,Vector2(278,463),62.,GOLD)
	var ribbon := PackedVector2Array([Vector2(320,603),Vector2(342,603),Vector2(342,634),Vector2(331,624),Vector2(320,634)])
	c.draw_colored_polygon(ribbon,Color("ad673b"))

static func sketch(c:CanvasItem) -> void:
	R.paper(c,Rect2(89,277,346,309),Color("ebdfbd"),1)
	R.strip(c,Vector2(140,288),-.39)
	c.draw_circle(Vector2(378,298),21.,Color("ab5426"))
	c.draw_circle(Vector2(372,290),7.,Color("d88737"))
	c.draw_polyline(PackedVector2Array([Vector2(264,310),Vector2(265,399),Vector2(262,479),Vector2(266,550)]),Color("285674"),4.,true)
	for side:float in [-1.,1.]:
		var head := Vector2(COL+side*77,392+side*9.)
		var tint := Color("792b29") if side<0 else Color("294733")
		c.draw_circle(head,22.,tint,false,2.,true)
		for j in [-1.,1.]:
			c.draw_circle(head+Vector2(j*7,-4),2.6,tint)
			c.draw_line(head+Vector2(0,88),head+Vector2(j*25,128),tint,2.2,true)
		c.draw_arc(head+Vector2(0,3),9.,.5,2.82,8,tint,1.6,true)
		c.draw_line(head+Vector2(0,21),head+Vector2(0,88),tint,2.6,true)
		c.draw_line(head+Vector2(0,44),head+Vector2(side*36,76),tint,2.7,true)
		var hand := head+Vector2(-side*68,34)
		c.draw_line(head+Vector2(0,42),hand,tint,2.4,true)
		for k in 5:
			c.draw_line(hand,hand+Vector2(-side*7,-11.+k*4.),tint,1.6,true)
	_caption(c,Vector2(167,565),"Clara",32,Color("394c58"),R.HAND)

static func cassette(c:CanvasItem,id:String,elapsed:float,phase:float,side_b:bool) -> void:
	var rect := Rect2(70,317,387,245)
	R.shadow(c,rect,.93)
	c.draw_rect(rect,Color("131717"))
	c.draw_rect(rect,Color("787060"),false,2.,true)
	c.draw_rect(rect.grow(-5),Color("3a3c37"),false,2.4,true)
	var sticker := Rect2(88,338,350,167)
	R.paper(c,sticker,Color("f5e3b5"),0)
	c.draw_rect(Rect2(91,341,344,6),Color("813525"))
	c.draw_rect(Rect2(91,490,344,9),Color("813525"))
	var band := Rect2(122,400,281,74)
	c.draw_rect(band,Color("141615"))
	c.draw_rect(band.grow(-4.),Color("332720"))
	c.draw_rect(Rect2(219,422,86,29),Color("14191a"))
	for j in 11:
		var x := 223.+7.84*j
		c.draw_line(Vector2(x,427),Vector2(x,433+j%2*6),METAL,1.)
	c.draw_line(Vector2(223+phase*78.,422),Vector2(223+phase*78.,449),GOLD,2.,true)
	for side:float in [-1.,1.]:
		var mid := Vector2(262+side*100.,437.)
		c.draw_circle(mid,29.,Color("b3aa91"))
		c.draw_circle(mid,26.,Color("272f30"))
		c.draw_circle(mid,22.,Color("e9d8ab"))
		c.draw_circle(mid,17.,BLACK)
		for tooth in 8:
			var v := Vector2.from_angle(tooth*PI*.25+elapsed*3.2)
			c.draw_line(mid+v*10.,mid+v*17.,Color("c3b58d"),3.,true)
	for sx in [-1.,1.]:
		for sy in [-1.,1.]:
			var pt := rect.get_center()+Vector2(sx*181,sy*110)
			c.draw_circle(pt,5.,METAL)
			c.draw_line(pt-Vector2(2.,3.),pt+Vector2(2.,3.),BLACK,1.8,true)
		c.draw_circle(Vector2(264.+69.*sx,535.),9.,Color("646057"))
		c.draw_circle(Vector2(264.+69.*sx,535.),6.,BLACK)
	c.draw_colored_polygon(PackedVector2Array([Vector2(236,529),Vector2(249,536),Vector2(236,543)]),GOLD)
	var label := "B" if side_b else "A"
	_caption(c,Vector2(110,381),label,26,BLACK,R.TYPE)
	var name_of := "Rádio Serra" if id=="radio" else ("Clara" if id=="recorder" else "Lucas")
	if id in CaseFile.ARCHIVE:
		name_of = SitePlan.PLACES[id][2 if GameOptions.values.pt else 3]
	_caption(c,Vector2(257,382),name_of,35,R.INDIGO,R.HAND,670)
	_caption(c,Vector2(393,379),"C–60",19,BLACK,R.TYPE)
	_caption(c,Vector2(326,542),"%02d"%maxi(0,CaseFile.ARCHIVE.find(id)+1),16,GOLD)

static func object(c:CanvasItem,id:String,back:bool,elapsed:float,ratio:float,second:bool) -> void:
	var center := Vector2(COL,439)
	R.shade(c,Rect2(42,213,438,431),Color("9674482e"))
	var category := C.tag(id)
	var group := GameOptions.text("FIELD NOTES","ANOTAÇÕES")
	if category:
		group = CaseFile.choose(C.FILTERS[category]).to_upper()
	if id in C.TYPED:
		group = GameOptions.text("DOCUMENTS","DOCUMENTOS")
	if id in ["press","hearth"]:
		group = GameOptions.text("CLIPPINGS","RECORTES")
	_caption(c,Vector2(COL,208),group,19,GOLD)
	R.flourish(c,Vector2(COL,232),123.,Color(GOLD,.79))
	if id in CaseFile.ARCHIVE and not second:
		var slip := Rect2(91,276,345,335)
		R.paper(c,slip,Color("f1dfb9"),1)
		c.draw_rect(slip.grow(-10),Color("94774e"),false,1.3,true)
		c.draw_circle(center,103.,Color(R.PEN,.35),false,1.15,true)
		c.draw_circle(center,109.,Color(R.PEN,.27),false,1.,true)
		Kit.icon(c,id,center,195.,R.INDIGO)
		R.strip(c,slip.position+Vector2(20,1),-.41,106.,31.)
		_caption(c,Vector2(COL,315),"Nº %02d    /    %s"%[CaseFile.ARCHIVE.find(id)+1,SitePlan.PLACES[id][2 if GameOptions.values.pt else 3].to_upper()],16,R.CARMINE)
		_caption(c,Vector2(COL,582),Kit.name_of(id),29,R.PEN,R.HAND,610)
	elif category==2:
		cassette(c,id,elapsed,ratio,second)
	elif id=="helena":
		book(c)
	elif id=="fridge":
		sketch(c)
	elif category==1:
		envelope(c,id,back)
	elif category==3:
		R.paper(c,PRINT_RECT.grow(11.),Color("fff3d5"),1)
		c.draw_texture_rect_region(PhotoLab.SHEET,PRINT_RECT,PhotoLab.frame(id))
		R.strip(c,PRINT_RECT.position+Vector2(22.,-4),-.39,112,34)
		R.strip(c,PRINT_RECT.end-Vector2(17.,-3.),-.39,112,34)
		_caption(c,Vector2(COL,612),CaseFile.choose(PhotoLab.CAPTIONS[id]),19,GOLD)
	else:
		var plate := Rect2(center-Vector2(154,160),Vector2(308,320))
		R.paper(c,plate,Color("d9cba8"),2)
		c.draw_rect(plate.grow(-11),Color("886446"),false,1.3)
		R.etch(c,symbol(id),plate.grow(-22),Color("392e23"))
		R.strip(c,plate.position+Vector2(45,5),-.32,121.,36.)
	_caption(c,Vector2(COL,681),C.name_for(id),34,L.CREAM,L.ITALIC,580)
