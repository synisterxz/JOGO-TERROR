class_name EvidencePage
extends RefCounted
## Typesets each paragraph independently, preserving explicit line breaks.
## Text mode uses the same strings, without handwriting, folds or watermarks.
const KIT := preload("res://scripts/FieldKit.gd")
const R := preload("res://scripts/RelicArt.gd")
const L := preload("res://scripts/Letterpress.gd")
const C := preload("res://scripts/Correspondence.gd")
const NORMAL := Rect2(511,166,1001,538)
const LARGE := Rect2(94,82,1388,727)
const PEN := Color("302619")
const BLUE := Color("143e49")
const RED := Color("873425")
const JADE := Color("2b534c")
const OXIDE := Color("824633")
static var cache := {}

static func _wrap(f:Font,words:String,size:int,width:float) -> PackedStringArray:
	var lines := PackedStringArray()
	for part in words.split("\n"):
		var line := ""
		for atom in part.split(" ",false):
			var attempt := atom if line=="" else line+" "+atom
			if line!="" and f.get_string_size(attempt,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
				lines.append(line)
				line = atom
			else:
				line = attempt
		lines.append(line)
	return lines

static func layout(id:String,back:=false,side_b:=false,reader:=false) -> Dictionary:
	var key := str(id,back,side_b,reader,GameOptions.values.pt)
	if cache.has(key):
		return cache[key]
	var r := LARGE if reader else NORMAL
	var page := C.content(id,back,side_b)
	var header:String = page.header
	var paragraphs:PackedStringArray = page.body
	var typed := id in C.TYPED and not back
	var article := id=="press"
	var tape := C.tag(id)==2
	var is_note := id in ["helena","recipe"]
	var left := r.position.x+(74 if reader else 65)
	var top := r.position.y+(127. if reader else (142. if article else 104.))
	var width := r.end.x-left-(74. if reader else 57.)
	var depth := r.end.y-top-(62. if reader else 51.)
	var title_font := L.face(L.TITLE if reader else (R.TYPE if typed or tape else (L.ITALIC if article else L.TITLE)),610,0)
	var title_size := 41 if reader else (39 if article else (29 if typed or tape else 32))
	var room := width-(0. if reader or article else 140.)
	while title_font.get_string_size(header,HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x>room and title_size>17:
		title_size -= 1
	var runs:Array[Dictionary] = []
	var height := 0.
	var base := 42 if reader else 36
	var small := 100
	var max_width := 0.
	while base>=18:
		runs.clear()
		height = 0.
		small = 100
		max_width = 0.
		for j in paragraphs.size():
			var para := paragraphs[j]
			var hand := back or id=="book" or (para.begins_with("“") and not typed and not article)
			var face:Font = L.ITALIC
			var col := PEN
			var px := base
			var weight := 570
			if reader:
				face = L.BODY
				weight = 560
			elif hand:
				face = R.HAND
				col = BLUE if id!="mail" else Color("362219")
				px = base+3
				weight = 590
			elif typed:
				face = R.TYPE
				px = roundi(base*.821)
				col = Color("292922")
			elif tape:
				weight = 600
			elif article:
				weight = 630
			var pen := L.face(face,weight,0)
			var lines := _wrap(pen,para,px,width-3)
			var step := ceilf(px*(1.39 if reader else (1.124 if hand else 1.208)))
			if j!=0:
				height += roundi(base*(.52 if reader else (.54 if is_note else .42)))
			var y := top+height+ceilf(px*(1.01 if reader else (.83 if face!=R.TYPE else .82)))
			for row in lines:
				max_width = maxf(max_width,pen.get_string_size(row,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)
				runs.append({"font":pen,"px":px,"color":col,"at":Vector2(left,y),"line":row,"paragraph":j})
				height += step
				y += step
			small = mini(small,px)
		if height<=depth and max_width<=width:
			break
		base -= 1
	var info := {"runs":runs,"title":header,"title_size":title_size,"title_font":title_font,"left":left,"top":top,
		"height":height,"width":width,"depth":depth,"smallest":small,"longest":max_width,"box":r}
	cache[key] = info
	return info

static func _seal_for(c:CanvasItem,id:String,p:Vector2,back:bool) -> void:
	if id=="token":
		c.draw_circle(p+Vector2(3.,4.),40.,Color("6e391c3b"),true,-1.,true)
		c.draw_circle(p,39.,Color("b77534"),true,-1.,true)
		c.draw_arc(p,37.,-.29,3.64,46,Color("5c321e"),3.1,true)
		c.draw_arc(p,37.,3.64,TAU-.29,46,Color("f3be67"),3.1,true)
		KIT.icon(c,"token",p+Vector2(1.6,1.8),89.,Color("f5c070"))
		KIT.icon(c,"token",p,89.,Color("6e351f"))
		for i in 34:
			var d := Vector2.RIGHT.rotated(TAU*i/34.)
			c.draw_line(p+d*35.1,p+d*37.8,Color("5b321baa"),1.55,true)
		c.draw_circle(p,4.8,Color("f4deb3"),true,-1.,true)
	elif id=="helena" or id=="recipe":
		R.sun(c,p,31.5,Color("905123"))
	elif id in C.STAMPS:
		R.seal(c,p,38.,C.STAMPS[id],RED,true)
	elif id in ["book","trunk","mail"]:
		R.seal(c,p,37.,"7" if id=="book" else "SM",RED,true)
	elif C.tag(id)==2:
		R.etch(c,R.Mark.TAPE,Rect2(p-Vector2(50.,37.),Vector2(100.,74.)),Color(PEN,.83))
	elif id in C.TYPED:
		R.seal(c,p,34.,"06",Color("633127"),false)
	elif not back:
		var art:int = {"well":R.Mark.WELL,"tree":R.Mark.RAVEN,"clock":R.Mark.KEY,"marks":R.Mark.HARE,"gate":R.Mark.KEY,
			"generator":R.Mark.SHED,"ceramic":R.Mark.HARE,"seating":R.Mark.KEY,"fridge":R.Mark.HARE,"tin":R.Mark.KEY}.get(id,R.Mark.MANOR)
		R.etch(c,art,Rect2(p-Vector2(46.,38.),Vector2(92.,76.)),Color(PEN,.8))

static func _folio(c:CanvasItem,id:String,r:Rect2,back:bool) -> void:
	var ink := Color(PEN,.5)
	var y := r.position.y
	var a := r.position.x
	var b := r.end.x
	if id in ["mail","trunk","book","wash","chapel","stop"]:
		R.paper(c,r,Color("f7e3b6"),2,id!="book")
		if id=="book":
			c.draw_line(Vector2(a+43.,y+8.),Vector2(a+43.,r.end.y-11.),Color("912f2871"),1.5,true)
			for i in 12:
				c.draw_line(Vector2(a+15.,y+126.+i*32.5),Vector2(b-20.,y+126.+i*32.5),Color("27515931"),1.,true)
			for i in 6:
				var p := r.position+Vector2(17.,46.+i*89.)
				c.draw_circle(p,6.,Color("362717"))
				c.draw_line(p-Vector2(25,3),p,Color("82683e"),3.,true)
				c.draw_line(p-Vector2(25,4),p-Vector2(0,1),Color("e3cb9f"),1.,true)
		else:
			for i in 42:
				var p := r.position+Vector2(15+i*23.,13)
				c.draw_line(p,p+Vector2(8,-4),Color(RED if i%2==0 else BLUE,.59),4.,true)
			if id=="trunk":
				R.strip(c,Vector2(b-152,r.end.y-11),-.033,206.,35.)
	elif id=="press" or id=="hearth":
		R.paper(c,r,Color("e3d9b8"),1,false)
		for j in 2:
			var x := a+21. if j==0 else b-21.
			c.draw_line(Vector2(x,y+12),Vector2(x,r.end.y-13),ink,1.1,true)
		if id=="press":
			L.line(c,Vector2(r.get_center().x,y+55),GameOptions.text("The Serra Herald","Correio da Serra"),51,PEN,L.ITALIC,700,0,HORIZONTAL_ALIGNMENT_CENTER,false)
			for j in [65.,69.,121.]:
				c.draw_line(Vector2(a+40,y+j),Vector2(b-40,y+j),ink,1.5,true)
		R.strip(c,Vector2(a+66.,y+11.),-.27,150.,39.)
		R.strip(c,Vector2(b-130,r.end.y-3.),.08,183.,38.)
		if id=="press":
			var pin := Vector2(b-61.,y+41.)
			c.draw_circle(pin+Vector2(3.,4.),9.,Color("34151070"))
			c.draw_circle(pin,9.,RED)
			c.draw_circle(pin-Vector2(3,3),3.,Color("f7a778"))
	elif id in C.TYPED:
		R.paper(c,r,Color("e4e2cc") if id=="typewriter" else Color("f0d8ae"),2)
		c.draw_rect(r.grow(-26.),Color(JADE,.33),false,1.3,true)
		for j in 21:
			for x in [a+13.,b-13.]:
				var pt := Vector2(x,y+23.+j*24.6)
				c.draw_circle(pt,4.3,Color("51391f"))
				c.draw_circle(pt+Vector2(0,1.5),3.2,Color("161e19"))
		R.brass_clip(c,Vector2(b-219.,y-3.))
	elif id=="token":
		R.paper(c,r,Color("f7e5b9"),2,true)
		c.draw_rect(r.grow(-19.),Color(OXIDE,.41),false,1.08,true)
		R.corners(c,r.grow(-19.),Color(OXIDE,.86),33.,false)
		for i in 7:
			var pos := Vector2(a+32.,y+72.+i*65.7)
			c.draw_circle(pos,4.,Color("562719"),true,-1.,true)
			c.draw_arc(pos,5.,1.1,4.85,18,Color("ffefba"),1.4,true)
		R.strip(c,Vector2(a+149.,y+6.),-.04,149.,26.)
	elif id in ["helena","recipe","fridge"]:
		R.paper(c,r,Color("f9ecc9"),1,true)
		c.draw_rect(r.grow(-17.),Color(RED,.39),false,1.12,true)
		R.corners(c,r.grow(-17.),Color(RED,.84),30.)
		R.strip(c,Vector2(a+55.,y+22.),-.63,151.,38.)
	else:
		var tape := C.tag(id)==2
		R.paper(c,r,Color("d9dfc7") if tape else Color("f4e5bf"),2,false)
		if tape:
			for i in 3:
				c.draw_rect(Rect2(a+19+i*7.,y+19.,4.,r.size.y-38.),Color(JADE,.83))
			c.draw_line(Vector2(a+50.,y+21.),Vector2(b-34.,y+21.),Color(JADE,.51),1.3)
		else:
			R.brass_clip(c,Vector2(b-173.,y-3.))
	if id!="press":
		c.draw_line(Vector2(a+62.,y+85.),Vector2(b-201.,y+85.),Color(PEN,.61),1.35,true)
		_seal_for(c,id,Vector2(b-97.,y+64.),back)

static func draw(c:CanvasItem,id:String,back:bool,side_b:bool,reader:bool) -> void:
	var info := layout(id,back,side_b,reader)
	var rect:Rect2 = info.box
	var header_at := Vector2(info.left,rect.position.y+(87. if reader else 67.))
	var title_font:Font = info.title_font
	var title_size:int = info.title_size
	var tint := PEN
	if reader:
		R.shadow(c,rect,.85)
		c.draw_rect(rect,Color("f8f0dc"))
		c.draw_rect(rect.grow(-11),Color("958660"),false,1.2,true)
		c.draw_line(rect.position+Vector2(74.,105.),Vector2(rect.end.x-74.,rect.position.y+105.),Color("958660"),1.45)
	else:
		_folio(c,id,rect,back)
		if id=="press":
			header_at.x = rect.get_center().x-title_font.get_string_size(info.title,HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x*.5
			header_at.y = rect.position.y+110.
		if id in C.STAMPS or id in ["helena","recipe","mail","bill","trunk"]:
			tint = RED
		elif id in C.TYPED or C.tag(id)==2:
			tint = JADE
	c.draw_string(title_font,header_at.round(),info.title,HORIZONTAL_ALIGNMENT_LEFT,-1,title_size,tint)
	for run in info.runs:
		c.draw_string(run.font,run.at.round(),run.line,HORIZONTAL_ALIGNMENT_LEFT,-1,run.px,run.color)
	var footer_y := rect.end.y-24.
	var x := rect.position.x+65.
	var end := rect.end.x-60.
	if reader:
		return
	if id not in C.TYPED:
		if id in C.SIDES:
			var post := GameOptions.text("BACK","VERSO") if back else GameOptions.text("FRONT","FRENTE")
			L.line(c,Vector2(end,footer_y-4),post,15,Color(PEN,.79),R.TYPE,540,2,HORIZONTAL_ALIGNMENT_RIGHT,false)
			if id=="helena" and back:
				R.sun(c,Vector2(x+38.,footer_y-34.),25.,BLUE)
		elif id in CaseFile.ARCHIVE:
			L.line(c,Vector2(x,footer_y),GameOptions.text("SIDE","LADO")+("  B" if side_b else "  A"),17,JADE,R.TYPE,610,1,HORIZONTAL_ALIGNMENT_LEFT,false)
			L.line(c,Vector2(end,footer_y),"C–60    /    %02d"%(CaseFile.ARCHIVE.find(id)+1),17,JADE,R.TYPE,610,1,HORIZONTAL_ALIGNMENT_RIGHT,false)
		elif id=="token":
			var label := GameOptions.text("EXCHANGE  07","CENTRAL  07")
			L.line(c,Vector2(x,footer_y-10.),"SANTA MÔNICA     /     "+label,16,OXIDE,R.TYPE,600,1,HORIZONTAL_ALIGNMENT_LEFT,false)
			KIT.icon(c,"line",Vector2(end-16.,footer_y-17.),37.,OXIDE)
		elif id!="press":
			R.flourish(c,Vector2(rect.get_center().x,footer_y-3.),87.,Color(PEN,.58))
