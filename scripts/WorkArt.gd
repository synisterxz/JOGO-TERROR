extends RefCounted
## Mechanical drawings on the same 1576 x 906 canvas as the field journal.
const A := preload("res://scripts/RelicArt.gd")
const L := preload("res://scripts/Letterpress.gd")
const B := preload("res://scripts/BenchPuzzle.gd")
const H := preload("res://scripts/WorkHands.gd")
const Kit := preload("res://scripts/FieldKit.gd")
const WHITE := Color("f6e9c7")
const GOLD := Color("dbb178")
const BRASS := Color("99683e")
const HONEY := Color("fdcf7e")
const CLAY := Color("b15e3e")
const RUST := Color("7b3c29")
const SEA := Color("8ad7bf")
const TEAL := Color("315e5c")
const INK := Color("111a1b")
const BLACK := Color("091012")
const SHADE := Color("0507089a")
const TEXT := Color("c5c7b6")
const ANCHORS := [Vector2(645,373),Vector2(476,553),Vector2(802,553)]
const HINTS := {
	"pressure":["Valve opened early. Start at zero.","Pressão fora da faixa. Tente de novo."],
	"safety":["Safety release. Pump pressure reset.","A válvula de segurança zerou a pressão."],
	"mismatch":["Check the outline on the frame.","Compare o formato com o do encaixe."],
	"incomplete":["Fit the three parts first.","Monte as três peças primeiro."]
}

static func choose(en:String,pt:String) -> String:
	return GameOptions.text(en,pt)

static func word(c:CanvasItem,p:Vector2,s:String,px:int,ink:=WHITE,face:Font=A.TYPE,kern:=0) -> void:
	L.line(c,p,s,px,ink,face,580,kern,HORIZONTAL_ALIGNMENT_CENTER,ink!=INK)

static func screw(c:CanvasItem,p:Vector2,r:=7.) -> void:
	c.draw_circle(p+Vector2(1.7,2.),r+1.8,BLACK)
	c.draw_circle(p,r,BRASS)
	c.draw_arc(p,r,-PI,-.27,13,GOLD,1.45,true)
	c.draw_line(p+Vector2(-.62,.44)*r,p+Vector2(.62,-.44)*r,INK,2.3,true)

static func plinth(c:CanvasItem,r:Rect2,fill:Color,stud:=true) -> void:
	c.draw_rect(Rect2(r.position+Vector2(2.,5.),r.size),SHADE)
	c.draw_texture_rect(A.PULP,r,false,fill)
	c.draw_rect(r,Color("a58150"),false,1.7,true)
	c.draw_rect(r.grow(-5.),Color(GOLD,.38),false,.94,true)
	if stud:
		for sx:float in [-1.,1.]:
			for sy:float in [-1.,1.]:
				screw(c,r.get_center()+Vector2(sx,sy)*(r.size*.5-Vector2.ONE*14.),5.)

static func rod(c:CanvasItem,a:Vector2,b:Vector2,thick:float,tint:Color) -> void:
	c.draw_line(a+Vector2.DOWN*3.,b+Vector2.DOWN*3.,BLACK,thick+3.,true)
	c.draw_line(a,b,tint,thick,true)
	var side:=(b-a).normalized().orthogonal()
	c.draw_line(a+side*thick*.29,b+side*thick*.29,tint.lightened(.31),maxf(1.,thick*.14),true)

static func active(ui,m:BenchPuzzle,i:int) -> bool:
	return ui.hover=="v"+str(i) or m.selected==i or m.from==i

static func draw(ui,m:BenchPuzzle,h) -> void:
	match m.mode:
		B.Mode.ABACUS: _abacus(ui,m)
		B.Mode.SAMPLES: _samples(ui,m)
		B.Mode.PUMP: _pump(ui,m,h)
		B.Mode.WINCH: _winch(ui,m,h)

static func _abacus(ui,m:BenchPuzzle) -> void:
	word(ui,Vector2(499,304),choose("COUNTING FRAME    /    CLASS  03","CONTADOR DA ESCOLA    /    TURMA  03"),19,GOLD,A.TYPE,1)
	plinth(ui,Rect2(99,331,804,353),Color("5e3523"))
	for i in 3:
		var y:float=H.ROWS[i]
		var value:int=m.digits[i]
		var row:=Rect2(130,y-41,744,88)
		ui.hot["v"+str(i)]=row
		var focus:=active(ui,m,i)
		ui.draw_rect(row,Color("142726") if focus else INK)
		ui.draw_rect(row,WHITE if focus else BRASS,false,1.44,true)
		word(ui,Vector2(208,y+12),m.labels[i],33,WHITE,A.HAND)
		rod(ui,Vector2(291,y),Vector2(820,y),7.,BRASS)
		# Nine turned beads and a travelling brass index divide the counted
		# group on the left from the uncounted group on the right.
		for j in 9:
			var center:=Vector2(H.LEFT+H.STEP*j+(H.STEP if j>=value else 0.),y)
			var tint:=CLAY if j<value else Color("466464")
			ui.draw_circle(center+Vector2(1,4),19.,BLACK)
			ui.draw_circle(center,18.5,tint.darkened(.27))
			ui.draw_circle(center-Vector2(.8,1.),16.,tint)
			ui.draw_arc(center,15.4,3.38,5.35,16,tint.lightened(.41),2.1,true)
			ui.draw_circle(center-Vector2(5,7),2.8,Color(WHITE,.65))
		var dial:=Vector2(H.LEFT+H.STEP*value,y)
		ui.draw_circle(dial,21.,Color("29211b"))
		ui.draw_circle(dial,18.,SEA if m.solution[i]==value else GOLD)
		word(ui,dial+Vector2(0,8),str(value),24,INK,L.BODY)
		L.diamond(ui,dial+Vector2(0,28),5.1,HONEY,true)
		L.diamond(ui,Vector2(849,y),7.,SEA if m.solution[i]==value else BRASS,m.solution[i]==value)
	word(ui,Vector2(498,733),choose("Drag a row   •   A / D  select     W / S  count","Arraste a fileira   •   A / D  selecionar     W / S  contar"),20,TEXT,L.BODY)

static func _tube(c:CanvasItem,p:Vector2,value:int,alpha:float) -> void:
	var glass:=Rect2(p.x-36,p.y-252,72,252)
	c.draw_rect(glass,Color(Color("81baba"),.18*alpha))
	var height:=value*2.85
	c.draw_rect(Rect2(p.x-33,p.y-height,66,height),Color(TEAL,alpha))
	for i in 9:
		c.draw_rect(Rect2(p.x-33,p.y-height+height*i/9.,66,height/9.+.5),Color(SEA,.22*alpha*(1.-i/8.)))
	c.draw_line(p+Vector2(-33,-height),p+Vector2(33,-height),Color(SEA,alpha),3.)
	c.draw_rect(glass,Color(TEXT,alpha),false,2.3,true)
	c.draw_rect(Rect2(p.x-27,p.y-239,6,227),Color(WHITE,.25*alpha))
	c.draw_line(p+Vector2(27,-237),p+Vector2(27,-11),Color(WHITE,.37*alpha),1.81)
	for i in 17:
		var a:=p+Vector2(32,-i*14.25)
		c.draw_line(a,a-Vector2(18 if i%2==0 else 9,0),Color(WHITE,.79*alpha),1.56)
		if i%4==0 and i:
			L.line(c,a+Vector2(22,4),str(5*i),14,Color(GOLD,.85*alpha),A.TYPE)
	for y in [-252.,0.]:
		var band:=Rect2(p.x-40,p.y+y-7,80,14)
		c.draw_rect(band,Color(BRASS,alpha))
		c.draw_rect(band,Color(GOLD,alpha),false,1.7)
		c.draw_line(band.position+Vector2(2.,3.),band.position+Vector2(77.,3.),Color(WHITE,.7*alpha),1.4)

static func _samples(ui,m:BenchPuzzle) -> void:
	word(ui,Vector2(499,305),choose("DAILY RAINFALL    /    NOVEMBER","PRECIPITAÇÃO DIÁRIA    /    NOVEMBRO"),19,GOLD,A.TYPE,1)
	rod(ui,Vector2(119,409),Vector2(886,409),24.,Color("76432b"))
	rod(ui,Vector2(119,580),Vector2(886,580),24.,Color("76432b"))
	plinth(ui,Rect2(104,629,793,67),Color("704532"))
	for i in 5:
		var p:=Vector2(194.+i*152.,618.)
		var r:=Rect2(p.x-62.,336.,124.,352.)
		ui.hot["v"+str(i)] = r
		if active(ui,m,i):
			ui.draw_rect(r,Color(SEA,.061))
			A.corners(ui,r,SEA if m.from==i else HONEY,16.)
		_tube(ui,p,int(m.labels[m.digits[i]]),.55 if m.from==i else 1.)
		word(ui,p+Vector2(0,52),m.token(i),24,HONEY if m.from==i else WHITE)
	word(ui,Vector2(239,738),choose("LESS","MENOS"),17,SEA,L.BODY,2)
	word(ui,Vector2(761,738),choose("MORE","MAIS"),17,SEA,L.BODY,2)
	ui.draw_line(Vector2(307,731),Vector2(696,731),SEA,1.2)
	ui.draw_polyline(PackedVector2Array([Vector2(677,725),Vector2(696,731),Vector2(677,737)]),SEA,2.,true)

static func _pump(ui,m:BenchPuzzle,h) -> void:
	var axis:=Vector2(219,516)
	var down:bool=m.digits[0]==1
	var pressure:int=m.digits[1]
	var hand_y:float=613. if down else 419.
	if h.moved and h.slot==0 and not m.valid():
		hand_y = clampf(h.pointer.y,414.,618.)
	var handle:=Vector2(481,hand_y)
	var face:=Vector2(717,426)
	var valve:=Vector2(720,641)
	word(ui,Vector2(332,317),choose("CISTERN  /  MANUAL PUMP","CISTERNA  /  BOMBA MANUAL"),20,GOLD,A.TYPE,1)
	plinth(ui,Rect2(122,672,420,47),Color("393d33"))
	rod(ui,Vector2(219,674),Vector2(219,443),73.,TEAL)
	for y:float in [458.,585.,659.]:
		rod(ui,Vector2(173,y),Vector2(265,y),19.,BRASS)
	rod(ui,Vector2(289,672),Vector2(289,555),41.,BRASS)
	rod(ui,Vector2(289,555),axis.lerp(handle,.267),17.,TEXT)
	rod(ui,Vector2(219,627),Vector2(157,627),18.,TEAL)
	rod(ui,Vector2(157,627),Vector2(157,397),16.,TEAL)
	rod(ui,Vector2(157,397),Vector2(228,397),14.,TEAL)
	rod(ui,Vector2(228,397),Vector2(228,429),14.,TEAL)
	var grab:=Rect2(174,378,384,282)
	ui.hot.v0=grab
	ui.hot.v1=Rect2(612,567,215,150)
	rod(ui,axis,handle,18.,BRASS)
	screw(ui,axis,18.)
	rod(ui,axis.lerp(handle,.746),handle,33.,CLAY if active(ui,m,0) else RUST)
	if active(ui,m,0):
		A.corners(ui,Rect2(handle-Vector2(58,40),Vector2(107,80)),HONEY,14.)
	var arrow:=Vector2(458,552 if down else 480)
	for i in 3:
		var v:=arrow+Vector2(0,(-i if down else i)*17)
		ui.draw_polyline(PackedVector2Array([v-Vector2(11,-7 if down else 7),v,v+Vector2(11,7 if down else -7)]),Color(GOLD,1.-.23*i),2.,true)
	rod(ui,face+Vector2(0,90),valve,22.,BRASS)
	for part in [[128.,BLACK],[124.,BRASS],[118.,GOLD],[113.,INK],[106.,Color("eddcaf")]]:
		ui.draw_circle(face,part[0],part[1])
	var first:=PI*.8
	var spacing:=PI*1.4/9.
	ui.draw_arc(face,89,first+spacing*4.55,first+spacing*5.45,14,Color("48866d"),15.,true)
	ui.draw_arc(face,89,first+spacing*7.3,first+spacing*9.,14,CLAY,13.,true)
	for i in 10:
		var v:=Vector2.from_angle(first+spacing*i)
		ui.draw_line(face+v*82,face+v*96,INK,2.2,true)
		word(ui,face+v*67+Vector2(0,6),str(i),18,INK)
	word(ui,face+Vector2(0,52),"%d bar"%pressure,19,INK)
	var pointer:=Vector2.from_angle(first+spacing*pressure)
	ui.draw_line(face-pointer*14,face+pointer*86,RUST,4.3,true)
	screw(ui,face,9.)
	var valve_colour:=SEA if m.valid() else (HONEY if active(ui,m,1) else CLAY)
	ui.draw_circle(valve,54.,INK)
	ui.draw_circle(valve,51.,valve_colour,false,11.,true)
	for j in 5:
		rod(ui,valve,valve+Vector2.from_angle(j*TAU/5.+(.83 if m.valid() else .07))*47.,9.,valve_colour)
	screw(ui,valve,12.)
	if active(ui,m,1):
		A.corners(ui,Rect2(646,573,147,134),HONEY,16.)
	word(ui,Vector2(337,751),choose("Lift","Levantar") if down else choose("Push down","Baixar"),19,TEXT,L.BODY)
	word(ui,Vector2(719,751),choose("Closed","Fechado") if m.valid() else choose("Close valve","Fechar registro"),19,SEA if pressure==5 else TEXT,L.BODY)


static func _winch(ui,m:BenchPuzzle,h) -> void:
	var fitted:=m.assembled()
	word(ui,Vector2(211,300),choose("PARTS","PEÇAS"),17,GOLD,L.BODY,3)
	for i in 3:
		var p:=Vector2(211,384+i*123)
		var r:=Rect2(p-Vector2(118,55),Vector2(236,110))
		var id:String=Kit.PARTS[i]
		var used:=i+1 in m.digits.slice(0,3)
		if not used:
			ui.hot["v"+str(i)] = r
		plinth(ui,r,Color("42645d") if active(ui,m,i) and not used else Color("283634"),false)
		Kit.icon(ui,id,p-Vector2(0,13),63.,Color(GOLD,.18) if used else WHITE)
		word(ui,p+Vector2(0,36),Kit.name_of(id),19,Color(TEXT,.58) if used else TEXT,L.BODY)
		if active(ui,m,i) and not used:
			A.corners(ui,r,HONEY,21.)
		if used:
			L.diamond(ui,p+Vector2(88,-27),6.,SEA,true)
	var center:=H.DRUM
	# Wooden A-frame and iron trip plate.
	for k in [-1.,1.]:
		var foot:=center+Vector2(192*k,176.)
		rod(ui,foot,center+Vector2(83*k,-171),24.,Color("8c5631"))
		rod(ui,foot-Vector2(35.,0),foot+Vector2(35.,0),14.,BRASS)
	rod(ui,center-Vector2(171,158),center+Vector2(171,-158),21.,Color("8c5631"))
	rod(ui,center-Vector2(203,-48),center+Vector2(203,48),18.,Color("926343"))
	var twine:=SEA if fitted else Color("aa814e")
	if m.digits[1]!=0:
		ui.draw_polyline(PackedVector2Array([Vector2(464,533),Vector2(603,350),Vector2(638,331),Vector2(680,342),Vector2(695,373),Vector2(695,637)]),twine,5.,true)
	if not fitted:
		for i in 3:
			var p:Vector2=ANCHORS[i]
			var r:=Rect2(p-Vector2(72,72),Vector2(144,144))
			var part:String=Kit.PARTS[m.solution[i]-1]
			var full:bool=m.digits[i]!=0
			var hover:=active(ui,m,i+3)
			var right:bool=m.from+1==m.solution[i]
			if not full:
				ui.hot["v"+str(i+3)] = r
			ui.draw_circle(p,65.,BLACK)
			ui.draw_circle(p,59.,TEAL if full else INK)
			for j in 14:
				ui.draw_arc(p,60.,j*TAU/14.,(j+(.99 if full else .61))*TAU/14.,10,
					SEA if full else (HONEY if hover else BRASS),3.,true)
			Kit.icon(ui,part,p,91.,WHITE if full else Color(GOLD,.68))
			if hover and not full:
				A.corners(ui,r,SEA if right else GOLD,17.)
			var label:String=[choose("Bearing","Suporte"),choose("Drum","Tambor"),choose("Axle","Eixo")][i]
			word(ui,p+Vector2(0,95),label,19,SEA if full else WHITE,L.BODY)
	else:
		ui.hot.v6=Rect2(center-Vector2(172.,172.),Vector2(344.,344.))
		canvas_drum(ui,center,m,h)
	var message:=choose("Fit the pieces in their sockets","Encaixe as peças nos suportes")
	if fitted:
		message=choose("Tension","Tensão")+"   %02d / 12"%m.digits[3]
	word(ui,Vector2(499,740),message,21,SEA if fitted else TEXT,L.BODY)

static func canvas_drum(ui,p:Vector2,m:BenchPuzzle,h) -> void:
	for part in [[163.,BLACK],[159.,BRASS],[150.,GOLD],[144.,INK],[106.,BRASS],[96.,Color("3a2b22")]]:
		ui.draw_circle(p,part[0],part[1])
	for i in 12:
		var a:float=i*TAU/12.-PI*.5
		var v:=Vector2.from_angle(a)
		ui.draw_arc(p,128.,a+.042,a+TAU/12.-.042,10,SEA if i<m.digits[3] else Color("665239"),11.,true)
		ui.draw_line(p+v*141.,p+v*112.,GOLD,2.1,true)
	for i in 7:
		ui.draw_circle(p,37.+7.5*i,GOLD,false,4.1,true)
	var angle:float=m.digits[3]*TAU/12.-PI*.5
	if h.slot==6:
		angle += h.turns
	var end:=p+Vector2.from_angle(angle)*121.
	rod(ui,p,end,24.,BRASS)
	for item in [[p,33.],[end,23.]]:
		ui.draw_circle(item[0],item[1],BLACK)
		ui.draw_circle(item[0],item[1]-3.,CLAY if item[0]==end else GOLD)
		screw(ui,item[0],item[1]*.48)
	ui.draw_arc(p,177.,-.73,.52,25,SEA,3.1,true)
	var point:=p+Vector2.from_angle(.52)*177.
	ui.draw_polyline(PackedVector2Array([point+Vector2(-3,-21),point,point+Vector2(19,-9)]),SEA,3.2,true)

static func transit(ui,m:BenchPuzzle,h) -> void:
	if h.flow_age<1. and m.mode==B.Mode.POUR:
		var a:=Vector2(238.+h.flow_from*258.,596.-(131.+B.CAPACITY[h.flow_from]*23.))
		var b:=Vector2(238.+h.flow_to*258.,596.-(131.+B.CAPACITY[h.flow_to]*23.))
		var mid:Vector2=a.lerp(b,.5)-Vector2(0,103.)
		for i in 14:
			var f:float=clampf(h.flow_age*1.42-i*.032,0.,1.)
			var pt:=a.lerp(mid,f).lerp(mid.lerp(b,f),f)
			ui.draw_circle(pt,4.-i*.139,HONEY)
	if not h.moved or h.slot<0 or h.slot!=m.from:
		return
	var area:Rect2=ui.hot.get("v"+str(h.slot),Rect2())
	if area.size.x<=0.:
		return
	var p:Vector2=h.pointer.clamp(Vector2(103,250),Vector2(1470,800))
	var dest:Rect2=ui.hot.get("v"+str(h.drop),Rect2())
	if dest.size.x>0. and h.drop!=h.slot:
		A.corners(ui,dest.grow(3.),SEA,16.)
	ui.draw_dashed_line(area.get_center(),p,Color(GOLD,.75),1.9,7.)
	if m.mode==B.Mode.SAMPLES:
		var tube:=Rect2(p-Vector2(57,145),Vector2(114,294))
		A.shadow(ui,tube,.81)
		ui.draw_rect(tube,Color("122725dc"))
		_tube(ui,p+Vector2(0.,122.),int(m.labels[m.digits[h.slot]]),.96)
	elif m.mode==B.Mode.WINCH:
		ui.draw_circle(p,50.,INK)
		ui.draw_circle(p,50.,HONEY,false,2.8,true)
		Kit.icon(ui,Kit.PARTS[h.slot],p,75.,WHITE)
	elif m.mode==B.Mode.PRINT:
		var tile:=int(m.digits[h.slot])%m.picture.count
		var card:=Rect2(Vector2.ZERO,area.size*.67)
		card.position=p-card.size*.5
		A.shadow(ui,card,.86)
		ui.draw_rect(card.grow(3.),WHITE)
		ui.draw_texture_rect_region(PhotoLab.SHEET,card,m.picture.patch(tile))
	else:
		var width:=227.
		var s: String
		if m.mode==B.Mode.LEDGER:
			s=m.ledger.label(m.digits[h.slot],h.slot%2)
			width=280.
		else:
			s=m.token(h.slot)
		var card:=Rect2(p-Vector2(width*.5,31),Vector2(width,62))
		A.paper(ui,card,Color("f1dcb5"),0)
		word(ui,p+Vector2(0,7),s,22,INK,L.BODY)
