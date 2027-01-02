class_name PocketAtlas
extends Control
## A clipped movable drawing, not a scaled screenshot. The pointer, map
## render and item hot spots all use the same world-to-page conversion.
const R := preload("res://scripts/RelicArt.gd")
const L := preload("res://scripts/Letterpress.gd")
const GEO := preload("res://scripts/Survey.gd")
const Kit := preload("res://scripts/FieldKit.gd")
const PLAN := preload("res://scripts/GroundPlan.gd")
const AREA := Rect2(53,160,934,640)
const FIT := Vector2(467,320)
const STEPS := [1.,1.28,1.66,2.15,2.8,3.6]
const PAPER := Color("e4d4ac")
const MOSS := Color("30423a")
const LAKE := Color("10525a")
const RED := Color("942d1c")
const CREAM := Color("f9eac1")
const LABEL_POS := {
	"front":Vector2(0,16), "gate":Vector2(57,-10), "well":Vector2(-35,16),
	"book":Vector2(-59,9), "shed":Vector2(0,17), "wash":Vector2(68,14),
	"chapel":Vector2(-46,30), "stop":Vector2(35,19),"radio":Vector2(57,-9),
	"east":Vector2(65,-8), "west":Vector2(-69,-10),"north":Vector2(7,-20)}
const PLATES := {
	"front":[R.Mark.MANOR,Rect2(-50,-86,100,85)],
	"well":[R.Mark.WELL,Rect2(-61,-54,58,55)],
	"shed":[R.Mark.SHED,Rect2(-43,-68,86,69)],
	"chapel":[R.Mark.CHAPEL,Rect2(-92,-66,76,78)]}
var step := 0
var pan := Vector2.ZERO
var dragging := false
var _last := Vector2.ZERO
var _indoor := PLAN.new()
var _state:ActState
var _actor:LucasController
var _lights:NightLights
var _hover := ""
var _paint := ""
var _previous := ""
var _trail := PackedVector2Array()
var _direction := Vector2.UP
var _position := Vector2.ZERO
var _from_map := false
var _goal := ""
var show_trail := true

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	size = AREA.size
	hide()

func place(ref:Vector2,k:float) -> void:
	scale = Vector2.ONE*k
	position = ref+AREA.position*k

func reset_view() -> void:
	pan = Vector2.ZERO
	dragging = false
	step = 0
	_previous = ""
	_paint = ""
	queue_redraw()

func factor() -> float:
	return STEPS[step]

func distance_scale() -> float:
	return (PLAN.FIT if _from_map else 1.955)*factor()

func center_ground() -> Vector2:
	return Vector2(0,-8.5) if _from_map else Vector2.ZERO

func project(pos:Vector2) -> Vector2:
	return FIT+pan+(pos-center_ground())*distance_scale()

func unproject(pos:Vector2) -> Vector2:
	return center_ground()+(pos-FIT-pan)/distance_scale()

func _limit() -> void:
	var bound := FIT*(factor()-1.+(.89 if step>0 else 0.))
	pan = pan.clamp(-bound,bound)
	_paint = ""
	queue_redraw()

func magnify(change:int,at:Vector2=FIT) -> void:
	var old := factor()
	step = clampi(step+change,0,STEPS.size()-1)
	pan = at-FIT-(at-FIT-pan)*(factor()/old)
	_limit()

func focus_here() -> void:
	step = maxi(step,2)
	pan = (center_ground()-_position)*distance_scale()
	_limit()

func focus_pin(point:Vector2) -> void:
	if not point.is_finite():
		return
	step = maxi(step,2)
	dragging = false
	pan = (center_ground()-point)*distance_scale()
	_limit()

static func needle_head(tip:Vector2) -> Vector2:
	return tip+Vector2(16. if tip.x<AREA.size.x-32. else -16.,-32. if tip.y>48. else 32.)

func needle_hit(local:Vector2,point:Vector2) -> bool:
	if not point.is_finite():
		return false
	var tip := project(point)
	return local.distance_to(Geometry2D.get_closest_point_to_segment(local,tip,needle_head(tip)))<14.

func focus_lead(state:ActState) -> void:
	# While the whole site fits, leave it in place. When magnified, show
	# where a newly selected object actually is, even across the estate.
	if step==0 or state.indoors():
		return
	var marker := state.marker()
	if marker in SitePlan.PLACES:
		pan = (center_ground()-GEO.xy(marker))*distance_scale()
		dragging = false
		_limit()

func begin_drag(q:Vector2) -> void:
	dragging = true
	_last = q

func drag_to(q:Vector2) -> void:
	if dragging:
		pan += q-_last
		_last = q
		_limit()

func belongs(q:Vector2) -> bool:
	return AREA.has_point(q)

func toggle_trail() -> void:
	show_trail = not show_trail
	_paint = ""
	queue_redraw()

func trail_length() -> float:
	var d := 0.
	for i in range(1,_trail.size()):
		d += _trail[i-1].distance_to(_trail[i])
	return d

func target() -> Vector2:
	if _from_map:
		return ActState.ROOM_TARGETS.get(_goal,_position)
	return GEO.xy(_goal) if _goal in SitePlan.PLACES else _position

func refresh(state:ActState,actor:LucasController,hover:String,buttons:Dictionary) -> void:
	_state = state
	_actor = actor
	_lights = actor.get_node_or_null("../NightLights") as NightLights
	_goal = state.marker()
	_from_map = state.indoors()
	_hover = hover.trim_prefix("track_") if hover.begins_with("track_") else ""
	if hover.begins_with("part_"):
		_hover = hover.trim_prefix("part_")
	_direction = GEO.ground(-actor.global_basis.z).normalized()
	_position = GEO.ground(actor.position)
	var key := str(_goal,state.sheet_key(),_position,state.has("gate"),state.flags.size())
	if not _from_map:
		var locations := CaseFile.ARCHIVE.duplicate()
		if state.has("helena") and state.has("clock"):
			locations.append_array(Kit.PARTS)
		for id in locations:
			var point := project(GEO.xy(id))
			var rect := Rect2(point-Vector2(16,16),Vector2(32,32)).intersection(Rect2(Vector2.ZERO,AREA.size))
			if rect.has_area() and Rect2(Vector2.ZERO,AREA.size).has_point(point):
				rect.position += AREA.position
				buttons["track_"+id] = rect
		if key!=_previous:
			_trail = GEO.trace(_position,target(),state.has("gate"))
	_previous = key
	var stamp := str(key,_direction,_hover,GameOptions.values.pt,state.notes.size(),state.restored.size(),step,pan,show_trail,state.map_pin())
	if stamp!=_paint:
		_paint = stamp
		queue_redraw()

func _name(pos:Vector2,words:String,px:int,color:Color,font:Font=L.BODY,weight:=660) -> void:
	var face := L.face(font,weight,0)
	var anchor := (pos+Vector2(-face.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*.5,px*.32)).round()
	draw_string_outline(face,anchor,words,HORIZONTAL_ALIGNMENT_LEFT,-1,px,5,PAPER)
	draw_string(face,anchor,words,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

static func compass(c:CanvasItem,p:Vector2,r:float) -> void:
	var ink := Color("44361e")
	c.draw_circle(p,r*.68,Color(ink,.72),false,1.07,true)
	c.draw_circle(p,r*.76,Color(ink,.7),false,1.33,true)
	for i in 32:
		var f := Vector2.UP.rotated(i*TAU/32.)
		c.draw_line(p+f*(r*.77),p+f*(r*.83),ink,1.,true)
	for i in 8:
		var n := Vector2.UP.rotated(i*TAU/8.)
		var side := n.orthogonal()*r*.136
		var tip := p+n*r*(1.19 if i==0 else (1.01 if i%2==0 else .62))
		var tri := PackedVector2Array([p+side,tip,p-side,p+side])
		c.draw_colored_polygon(tri,CREAM)
		c.draw_colored_polygon(PackedVector2Array([p,tip,p+side]),RED if i==0 else ink)
		c.draw_polyline(tri,ink,1.,true)
	c.draw_circle(p,r*.123,ink)
	c.draw_circle(p,r*.068,CREAM)
	L.line(c,p+Vector2(0,-1.25*r),"N",22,RED,L.TITLE,680,1,HORIZONTAL_ALIGNMENT_CENTER,false)
	for i in range(1,4):
		var v := Vector2.UP.rotated(i*PI*.5)
		var names := ["N","L","S","O"] if GameOptions.values.pt else ["N","E","S","W"]
		L.line(c,p+v*1.28*r+Vector2(0,5),names[i],14,ink,L.TITLE,680,0,HORIZONTAL_ALIGNMENT_CENTER,false)

func _grid() -> void:
	var lines := PackedVector2Array()
	var n := 18 if _from_map else 210
	var stride := 2 if _from_map else 25
	for i in range(-n,n+stride,stride):
		var pt := project(Vector2(i,i))
		lines.append(Vector2(pt.x,0.))
		lines.append(Vector2(pt.x,AREA.size.y))
		lines.append(Vector2(0.,pt.y))
		lines.append(Vector2(AREA.size.x,pt.y))
	draw_multiline(lines,Color("62533520"),1.,true)

func _earth() -> void:
	var k := factor()
	var unit := distance_scale()
	GEO.landscape(self,project(Vector2.ZERO),Vector2.ONE*unit,k)
	_topography(unit)
	if show_trail and _trail.size()>1:
		var points := PackedVector2Array()
		for v in _trail:
			points.append(project(v))
		draw_polyline(points,Color("ffefbcbe"),6.,true)
		for i in range(1,points.size()):
			draw_dashed_line(points[i-1],points[i],RED,2.82,7.,false)
	_refuges()
	if step==0:
		R.etch(self,R.Mark.RAVEN,Rect2(47,267,109,109),Color(MOSS,.76))
		R.etch(self,R.Mark.LETTERS,Rect2(798,479,90,94),Color(MOSS,.64))
		L.line(self,Vector2(811,66),"Santa Mônica",28,R.PEN,R.HAND,650,0,HORIZONTAL_ALIGNMENT_CENTER,false)
		L.line(self,Vector2(808,91),GameOptions.text("RURAL DISTRICT","ZONA RURAL"),14,R.PEN,R.TYPE,530,1,HORIZONTAL_ALIGNMENT_CENTER,false)
		R.flourish(self,Vector2(813,109),54.,Color(R.PEN,.78))
		var woods := GameOptions.text("South woods","Bosque Sul")
		_name(Vector2(310,607),woods,26,MOSS,R.HAND,550)
	for place in PLATES:
		var p := project(GEO.xy(place))
		var scale_art := pow(k,.67)
		var area:Rect2 = PLATES[place][1]
		area = Rect2(p+area.position*scale_art,area.size*scale_art)
		R.shade(self,area.grow(9.),Color(PAPER,.86))
		R.etch(self,PLATES[place][0],area,Color("35291d"))
	for place in LABEL_POS:
		var p := project(GEO.xy(place))
		var offset:Vector2 = LABEL_POS[place]
		var delta := offset*minf(1.44,pow(k,.63))
		var name_of:String = SitePlan.PLACES[place][2 if GameOptions.values.pt else 3]
		var tint := RED if place==_goal else R.PEN
		if absf(offset.x)>25.:
			draw_line(p,p+delta*.37,Color(R.PEN,.86),1.16,true)
		if place in Kit.PARTS and _state.has("helena") and _state.has("clock"):
			var obtained := _state.has(place)
			var ring := LAKE if obtained else (RED if place==_goal or place==_hover else MOSS)
			draw_circle(p,16.1,CREAM)
			draw_circle(p,14.25,ring,true,-1.,true)
			Kit.icon(self,place,p,22.,CREAM)
			if obtained:
				_tick(p+Vector2(11,-10))
		elif not place in PLATES or place=="chapel":
			L.diamond(self,p,5.5,tint,true)
			L.diamond(self,p,2.,CREAM,true)
		_name(p+delta,name_of,17 if step==0 else 20,tint,L.BODY,660)
	if step>0:
		var gen := project(GEO.xy("generator"))
		_name(gen+Vector2(61,8),GameOptions.text("Generator","Gerador"),18,R.PEN,L.ITALIC)
		L.diamond(self,gen,4.,R.CARMINE,true)
	for id in CaseFile.ARCHIVE:
		_find(id)

func _flame(pt:Vector2,wide:float,stock:bool) -> void:
	var amber := Color("a85515")
	var ink := Color("1e5e52") if stock else Color("6f3518")
	draw_circle(pt,wide+1.57,CREAM,true,-1.,true)
	draw_circle(pt,wide,ink,true,-1.,true)
	if not stock:
		draw_circle(pt,wide*.79,amber,true,-1.,true)
		L.diamond(self,pt,wide*.68,Color("ffdb77"),true)
	else:
		for i in 3:
			var x := (i-1)*wide*.47
			draw_line(pt+Vector2(x,-wide*.48),pt+Vector2(x,wide*.43),CREAM,wide*.194,true)

func _refuges() -> void:
	if not is_instance_valid(_lights):
		return
	for pos:Vector4 in _lights.pools:
		var pt := project(Vector2(pos.x,pos.z))
		if not Rect2(Vector2.ZERO,AREA.size).grow(21.).has_point(pt):
			continue
		if step>1:
			var halo := pos.w*distance_scale()
			draw_circle(pt,halo,Color("c98a2b36"),true,-1.,true)
			draw_arc(pt,halo,-PI*.63,PI*1.165,32,Color("8b4d229b"),1.18,true)
		_flame(pt,3.04 if step==0 else (4.38 if step==1 else 5.5),false)
	for id:String in _lights.caches:
		if _state.has(id):
			continue
		var node:Node3D = _lights.caches[id]
		var mark := project(GEO.ground(node.global_position))
		_flame(mark,6.14 if step==0 else 8.,true)

func _lamp_key() -> void:
	if not is_instance_valid(_lights):
		return
	if _from_map:
		if _state.upper:
			return
		if not _state.has("line_reply"):
			var phone := project(Vector2(HouseLine.MOUNT.x+.23,HouseLine.MOUNT.z))
			var signal_color := Color("8c342f") if not _state.has("line_survived") or _state.has("well") else LAKE
			draw_circle(phone,15.5,CREAM,true,-1.,true)
			draw_circle(phone,13.9,signal_color,true,-1.,true)
			Kit.icon(self,"line",phone,23.,CREAM)
		if not _state.has("pistol"):
			var pt := project(GEO.ground(_lights.cabinet.global_position))
			draw_circle(pt,14.84,CREAM,true,-1.,true)
			draw_circle(pt,13.03,LAKE,true,-1.,true)
			Kit.icon(self,"pistol",pt,20.5,CREAM)
		return
	var origin := Vector2(794.,573.) if step==0 else Vector2(778.,559.)
	var key := Rect2(origin-Vector2(16.,16.),Vector2(135.,58.))
	draw_rect(key,Color(PAPER,.931))
	draw_rect(key,Color("6e482378"),false,1.1)
	for i in 2:
		var pt := origin+Vector2(0,i*25.)
		_flame(pt,7.8,i==1)
		var word := GameOptions.text("Refuge","Refúgio") if i==0 else GameOptions.text("Ammo","Munição")
		L.line(self,pt+Vector2(16,6),word,17,R.PEN,L.BODY,690,0,HORIZONTAL_ALIGNMENT_LEFT,false)

func _tick(top: Vector2) -> void:
	draw_circle(top,6.2,CREAM)
	draw_polyline(PackedVector2Array([top+Vector2(-3,-.5),top+Vector2(-1,2),top+Vector2(3,-2.5)]),LAKE,2.,true)

func _topography(unit: float) -> void:
	var water := project(GEO.xy("pier")+Vector2(0,-5))
	draw_circle(water,unit*5.15,Color("56847eaa"),true,-1.,true)
	draw_circle(water,unit*5.15,Color(LAKE,.86),false,1.3,true)
	if step>=2:
		for i in range(-3,4):
			var dy := i*1.15
			var w := sqrt(21.-dy*dy)
			draw_line(water+Vector2(-w,dy)*unit,water+Vector2(w,dy)*unit,Color(CREAM,.73),1.13,true)
		var pier := Rect2(water+Vector2(-1.13,-2.)*unit,Vector2(2.26,7.4)*unit)
		draw_rect(pier,CREAM)
		draw_rect(pier,R.PEN,false,1.23,true)
		var bridge := project(GEO.xy("bridge"))
		for sign_x:float in [-1.,1.]:
			draw_line(bridge+Vector2(sign_x*1.8,-4.22)*unit,bridge+Vector2(sign_x*1.8,4.22)*unit,MOSS,2.,true)
		for j in range(-4,5):
			draw_line(bridge+Vector2(-1.75,j)*unit,bridge+Vector2(1.75,j)*unit,R.PEN,1.14,true)
		for loc in ["book","school","wash","stop","station"]:
			var pt := project(GEO.xy(loc))
			var sz := Vector2(9.,6.)*unit if loc in ["station","school"] else Vector2(6.,4.)*unit
			var footprint := Rect2(pt-sz*.5,sz)
			draw_rect(footprint,Color("c0a475"))
			draw_rect(footprint,R.PEN,false,1.35,true)
			draw_line(pt-Vector2(sz.x*.5,0),pt+Vector2(sz.x*.5,0),R.PEN,1.15,true)
	var left := project(Vector2(-2.1,125.18))
	var right := project(Vector2(16.,124.7))
	draw_line(left,right,CREAM,4.6,true)
	draw_line(left,right,Color("79462b"),3.1,true)
	for d in [-1.,1.]:
		draw_line(left+Vector2(1.,0.),left+Vector2(-.92,d*1.37)*unit,Color("79462b"),1.76,true)
	if step>0:
		_name(right+Vector2(51,-13),GameOptions.text("Fallen tree","Tronco caído"),17,R.CARMINE,L.ITALIC,600)
		_name(project(Vector2(-37,-106)),GameOptions.text("North ridge","Serra Norte"),26,Color(MOSS,.87),R.HAND,570)
		_name(project(Vector2(82,65))+Vector2(0,-21),GameOptions.text("Iron fence","Cerca de ferro"),21,Color(MOSS,.8),R.HAND,540)
		var a := project(Vector2(-13.63,23.9))
		var b := project(Vector2(5.8,14.12))
		for pt:Vector2 in [a,b]:
			draw_circle(pt,3.25,R.PEN,true,-1.,true)
			draw_circle(pt,5.7,R.PEN,false,1.14,true)
		if step>=3:
			_name(a+Vector2(-42.,-13.),GameOptions.text("Old oak","Carvalho"),18,MOSS,L.ITALIC,670)
			_name(b+Vector2(46.,16.),GameOptions.text("Swing","Balanço"),18,MOSS,L.ITALIC,670)

func _find(id:String) -> void:
	var p := project(GEO.xy(id))
	var collected := _state.has(id)
	var accessible := _state.reachable_reel(id)
	var lit := _hover==id or _state.pinned==id
	var tint := LAKE if collected else (RED if lit else (MOSS if accessible else Color("76664e")))
	var radius := 15.4 if lit or step>=2 else 13.4
	draw_circle(p+Vector2(1.7,2.5),radius+1.,Color("39271a69"))
	draw_circle(p,radius+1.2,CREAM)
	draw_circle(p,radius,tint,not accessible or collected or lit,-1. if not accessible or collected or lit else 1.9,true)
	var paint := CREAM if not accessible or collected or lit else tint
	if step>=2:
		Kit.icon(self,id,p,24.,paint)
	else:
		L.line(self,p+Vector2(.3,5.2),"%02d"%(CaseFile.ARCHIVE.find(id)+1),15 if radius<15. else 17,paint,L.BODY,780,0,HORIZONTAL_ALIGNMENT_CENTER,false)
	if collected:
		_tick(p+Vector2(radius*.68,-radius*.85))
	if (step>=3 or (step>=1 and id in ActState.FIELD_WORK)) and not lit:
		var sign_y := 1. if id in ["wreck","beacon","pier","cross","school","glass","kiln"] else -1.
		_name(p+Vector2(0.,sign_y*30.),SitePlan.PLACES[id][2 if GameOptions.values.pt else 3],18,R.PEN,L.ITALIC,700)

func _rose() -> void:
	var inside := _from_map
	if step==0:
		compass(self,Vector2(100,520) if inside else Vector2(100,101),37. if inside else 44.)
	var metres := (2. if step==0 else 1.) if inside else (50. if step<2 else 25.)
	var span := metres*distance_scale()
	var pos := Vector2(35.,AREA.size.y-38.)
	if step>0:
		var center := pos+Vector2(span*.5,-4.)
		draw_rect(Rect2(center-Vector2(span*.5+12.,23.),Vector2(span+24.,50.)),Color(PAPER,.89))
	var col := R.PEN
	draw_rect(Rect2(pos-Vector2(0,5),Vector2(span,6)),col,false,1.2)
	for i in 4:
		var x := span*.25*i
		draw_rect(Rect2(pos+Vector2(x,-5),Vector2(span*.25,6)),col if i%2==0 else CREAM)
		draw_line(pos+Vector2(x,-8),pos+Vector2(x,2),col,1.23)
	draw_line(pos+Vector2(span,-8),pos+Vector2(span,2),col,1.23)
	L.line(self,pos+Vector2(span*.5,-11.),"%d m"%int(metres),16,col,R.TYPE,600,0,HORIZONTAL_ALIGNMENT_CENTER,false)

func _draw_needle(point:Vector2) -> void:
	if not point.is_finite():
		return
	var tip := project(point)
	if not Rect2(Vector2.ZERO,AREA.size).has_point(tip):
		return
	var head := needle_head(tip)
	var shadow := Color("3b2c1c4c")
	draw_line(tip,tip+Vector2(28.,5.),shadow,3.,true)
	draw_circle(tip+Vector2(28.,5.),9.,shadow,true,-1.,true)
	draw_circle(tip,5.8,CREAM)
	draw_circle(tip,3.6,Color("241f17"))
	draw_line(tip,head,Color("392719"),4.5,true)
	draw_line(tip,head,Color("f6dc9b"),1.95,true)
	draw_circle(head,13.3,Color("342214"),true,-1.,true)
	draw_circle(head,11.7,Color("ffdc87"),true,-1.,true)
	draw_circle(head,9.7,Color("713619"),true,-1.,true)
	draw_circle(head+Vector2(-.9,-1.7),8.2,Color("cb711c"),true,-1.,true)
	draw_circle(head+Vector2(-2.,-3.),5.5,Color("edab32"),true,-1.,true)
	draw_circle(head+Vector2(-3.2,-4.4),2.5,Color("fff5ba"),true,-1.,true)

func _draw() -> void:
	if not is_instance_valid(_actor) or not visible or _state==null:
		return
	_grid()
	if _from_map:
		_indoor.draw(self,project(Vector2.ZERO),distance_scale(),SitePlan.room(_actor.position),_state)
	else:
		_earth()
	_rose()
	_lamp_key()
	var dest := project(target())
	var at := project(_position)
	if (_from_map and _goal in ActState.ROOM_TARGETS) or (not _from_map and _goal in SitePlan.PLACES):
		var radius := 20. if _goal in CaseFile.ARCHIVE or _goal in Kit.PARTS else 15.
		draw_circle(dest,radius+1.3,CREAM,false,3.,true)
		draw_circle(dest,radius,RED,false,3.2,true)
		draw_arc(dest,radius+4.,-.8,4.,36,Color(RED,.7),1.65,true)
		if _goal not in CaseFile.ARCHIVE and _goal not in Kit.PARTS:
			L.diamond(self,dest,6.7,RED,true)
			L.diamond(self,dest,2.1,CREAM,true)
	var dir := _direction
	var normal := dir.orthogonal()
	var arrow := PackedVector2Array([at+dir*17.,at-dir*10.+normal*9.,at-dir*6.,at-dir*10.-normal*9.,at+dir*17.])
	draw_circle(at+Vector2(1,1),12.,Color("0b202647"))
	draw_polyline(arrow,CREAM,4.8,true)
	draw_colored_polygon(arrow,LAKE)
	draw_line(at+dir*10.,at-dir*2.,Color("88e2d5"),1.68,true)
	_draw_needle(_state.map_pin())
	if _hover!="" and not _from_map:
		var pt := project(GEO.xy(_hover))
		if not Rect2(Vector2.ZERO,AREA.size).has_point(pt):
			return
		var name_of := Kit.name_of(_hover) if _hover in Kit.PARTS else CaseFile.title(_hover)
		var width := L.face(L.BODY,610,0).get_string_size(name_of,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+34
		var mid := pt+Vector2(0,49 if pt.y<67 else -49)
		mid.x = clampf(mid.x,width*.5+7.,AREA.size.x-width*.5-7.)
		var tip := Rect2(mid-Vector2(width*.5,20),Vector2(width,40))
		draw_rect(tip,Color("192624"))
		draw_rect(tip,Color("cfa469"),false,1.25,true)
		L.line(self,mid+Vector2(0,6),name_of,19,CREAM,L.BODY,610,0)
