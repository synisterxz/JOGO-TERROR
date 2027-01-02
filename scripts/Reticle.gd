class_name Reticle
extends Control
## HUD animation freezes with physics. Only the separate FieldBook can advance
## while a player reads a letter or listens to a tape.
const NightInk := preload("res://scripts/SurvivalInk.gd")
const Kit := preload("res://scripts/FieldKit.gd")
const RECEIPT_TIME := 4.75
var found := ""
var found_time := 0.
var case: ActState

func receive(id: String) -> void:
	if id in CaseFile.ITEMS:
		found = id
		found_time = RECEIPT_TIME
var goal_time := 0.
var fade_to_black := 0.
var custom := ""
var custom_time := 0.
var caption := ""
var progress := 0.

func objective(duration := 6.2) -> void:
	goal_time = duration

func notify(words: String, seconds := 4.6) -> void:
	custom = words
	custom_time = seconds
	key = ""
	time_left = 0.

var hunt: NightHunt
var rim:ColorRect
var edge:ShaderMaterial

func _ready() -> void:
	rim = ColorRect.new()
	rim.name = "Nerves"
	rim.mouse_filter = MOUSE_FILTER_IGNORE
	edge = ShaderMaterial.new()
	edge.shader = preload("res://shaders/NightRim.gdshader")
	rim.material = edge
	rim.show_behind_parent = true
	rim.hide()
	add_child(rim)
	rim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _edge() -> void:
	if not is_instance_valid(hunt):
		return
	rim.visible = hunt.threat>.04 or hunt.bruised>.02 or hunt.damage>.01
	if not rim.visible:
		return
	var surge := .5+.5*sin(age*10.5) if GameOptions.values.flashes else 0.
	edge.set_shader_parameter("fear",hunt.threat)
	edge.set_shader_parameter("impact",hunt.damage*(1. if GameOptions.values.flashes else .41))
	edge.set_shader_parameter("wounds",hunt.bruised)
	edge.set_shader_parameter("pulse",surge)

var player: LucasController
var age := 0.0
var locked := false
var key := ""
var time_left := 0.0
var _duration := 1.0
var _attention := 0.0
var _effort := 0.0
var _prompt := ""
var _cross := 0.0
var _indicator := 0.0
var _shade := 1.0

func say(id: String, duration := 3.4) -> void:
	if not id in CaseFile.THOUGHT:
		return
	custom_time = 0.
	_duration = duration
	key = id
	time_left = duration

func _process(dt: float) -> void:
	if not is_instance_valid(player) or get_tree().paused:
		return
	age += dt
	_edge()
	if player.enabled and found_time>0.:
		found_time = maxf(0.,found_time-dt)
	custom_time = maxf(0.,custom_time-dt)
	if age>=7.25:
		goal_time = maxf(0.,goal_time-dt)
	_shade = maxf(0,1.0-age/1.42)
	time_left = maxf(0,time_left-dt)
	if time_left <= 0:
		key = ""
	var aimed := not player.focus.is_empty() and player.enabled
	if aimed:
		_prompt = player.focus
		if player.focus=="front" and locked:
			_prompt = "exit_house"
		elif player.focus=="well" and case and not case.has("rig"):
			_prompt = "rig"
		elif player.focus in ActState.FIELD_WORK and case and not case.has(player.focus):
			_prompt = ActState.FIELD_WORK[player.focus]
	_attention = move_toward(_attention,float(aimed),dt*8.6)
	_cross = move_toward(_cross,float(player.enabled),dt*3.8)
	_effort = move_toward(_effort,float(player.stamina < .999),dt*2.6)
	_indicator = move_toward(_indicator,float(player.lamp.indicator>0 or player.lamp.enabled or player.lamp.charge < .20),dt*3.75)
	queue_redraw()

func _translation(pair: Array) -> String:
	return GameOptions.text(pair[0],pair[1])

const R := preload("res://scripts/RelicArt.gd")
const L := preload("res://scripts/Letterpress.gd")
const INTRO_KEYS := [
	["WASD","Move","Mover"],["F","Flashlight","Lanterna"],["E","Interact","Interagir"],
	["TAB","Notes","Caderno"],["I","Items","Itens"],["M","Map","Mapa"],["Q","Lead","Pista"]]

func _prompts(alpha:float) -> void:
	var placements:Array[float] = []
	var length := 0.
	for item in INTRO_KEYS:
		var cap := maxf(33.,L.face(L.BODY,670,1).get_string_size(item[0],HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+18.)
		var caption := GameOptions.text(item[1],item[2])
		placements.append(length+cap*.5)
		length += cap+L.face(L.BODY,560,0).get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+43.
	length -= 31.
	R.ribbon(self,Rect2(-length*.5-19.,-26,length+38.,52),Color(.014,.024,.026,.67*alpha))
	for i in INTRO_KEYS.size():
		var item:Array = INTRO_KEYS[i]
		var p := Vector2(placements[i]-length*.5,0)
		var cap := R.keycap(self,p,item[0],alpha)
		L.line(self,p+Vector2(cap*.5+11.,6.),GameOptions.text(item[1],item[2]),19,Color(L.CREAM,alpha),L.BODY,560,0,HORIZONTAL_ALIGNMENT_LEFT)

func _lead(alpha:float) -> void:
	var msg := case.guidance()
	var face := L.face(L.BODY,570,0)
	var wrap := 457.
	var rows := face.get_multiline_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,wrap,21).y
	var bounds := Rect2(-25,-34,wrap+47,rows+68.)
	draw_rect(bounds,Color(.012,.027,.033,.84*alpha))
	draw_rect(Rect2(-25.,-34.,3.,bounds.size.y),Color(L.BRONZE,alpha))
	draw_rect(bounds.grow(-5.),Color(L.BRONZE,.35*alpha),false,1.,true)
	R.corners(self,bounds.grow(-5),Color(L.BRONZE,.75*alpha),22.,false)
	var tag := GameOptions.text("NEXT LEAD","PRÓXIMA PISTA") if case.pinned.is_empty() else GameOptions.text("MARKED FIND","ACHADO MARCADO")
	L.diamond(self,Vector2(6,-6),5.,Color(L.GOLD,alpha),true)
	L.line(self,Vector2(23,0),tag,16,Color(L.GOLD,alpha),L.BODY,630,2,HORIZONTAL_ALIGNMENT_LEFT)
	R.keycap(self,Vector2(wrap-13,-6),"M",alpha,15)
	draw_multiline_string(face,Vector2(1,35),msg,HORIZONTAL_ALIGNMENT_LEFT,wrap,21,-1,Color(L.CREAM,alpha))

func _receipt(alpha:float) -> void:
	var panel := Rect2(-462.,0,462,125)
	draw_rect(panel,Color(.012,.027,.033,.88*alpha))
	draw_rect(panel.grow(-5.),Color(L.BRONZE,.47*alpha),false,1.,true)
	R.corners(self,panel.grow(-5.),Color(L.GOLD,.82*alpha),19.,false)
	draw_circle(Vector2(-399,62),41,Color(L.BRONZE,.6*alpha),false,1.15,true)
	Kit.icon(self,found,Vector2(-399,62),67.,Color(L.GOLD,alpha))
	var tag := GameOptions.text("ITEM FOUND","ITEM ENCONTRADO")
	if found=="rig":
		tag = GameOptions.text("ASSEMBLED","MONTAGEM CONCLUÍDA")
	L.line(self,Vector2(-335,33),tag,15,Color(L.GOLD,alpha),L.BODY,620,1,HORIZONTAL_ALIGNMENT_LEFT)
	R.keycap(self,Vector2(-32,27),"I",alpha,14)
	var title := Kit.name_of(found)
	var px := 28
	while px>18 and L.face(L.ITALIC,630,0).get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>315:
		px -= 1
	L.line(self,Vector2(-335,67),title,px,Color(L.CREAM,alpha),L.ITALIC,630,0,HORIZONTAL_ALIGNMENT_LEFT)
	var note := Kit.use_for(found)
	px = 18
	while px>15 and L.face(L.BODY,520,0).get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>315:
		px -= 1
	L.line(self,Vector2(-335,99),note,px,Color(L.CREAM,.95*alpha),L.BODY,520,0,HORIZONTAL_ALIGNMENT_LEFT)

func _compass() -> void:
	var north := Vector2.UP.rotated(player.global_rotation.y)
	var gold := Color(L.GOLD,.78)
	draw_circle(Vector2.ZERO,34.,Color(.012,.027,.033,.60),true,-1.,true)
	draw_circle(Vector2.ZERO,31.,Color(L.BRONZE,.54),false,1.23,true)
	for i in 16:
		var f := north.rotated(i*TAU/16.)
		draw_line(f*(23. if i%4==0 else 27.),f*31.,gold,1.,true)
	var side := north.orthogonal()*4.6
	draw_colored_polygon(PackedVector2Array([north*21.,side,-side]),Color("f1ac76"))
	draw_colored_polygon(PackedVector2Array([-north*17.,side,-side]),Color(L.CREAM,.79))
	draw_circle(Vector2.ZERO,2.35,L.GOLD)
	L.line(self,north*42.+Vector2(0,5),"N",15,L.CREAM,L.TITLE,680,0)
	if goal_time>.05 and case.marker() in SitePlan.PLACES:
		var delta := SitePlan.point(case.marker())-player.position
		var d := Vector2(delta.x,delta.z)
		if d.length()>2.:
			var bearing := d.normalized().rotated(player.global_rotation.y)
			L.diamond(self,bearing*28.,4.2,Color("f5ce83"),true)
			var metres := "%d m"%roundi(d.length())
			R.ribbon(self,Rect2(-43,53,86,28),Color(.005,.014,.018,.73))
			L.line(self,Vector2(0,73),metres,17,L.CREAM,L.BODY,610)

func _battery(strength:float) -> void:
	var low := strength<.18
	var col := Color(Color("ef9a76") if low else L.GOLD,_indicator)
	R.shade(self,Rect2(-54,-40,240,80),Color(.005,.017,.023,.9*_indicator))
	R.ribbon(self,Rect2(-10,-17,147,34),Color(.009,.018,.021,.67*_indicator))
	draw_rect(Rect2(0,-10,47,20),col,false,1.53,true)
	draw_rect(Rect2(49,-4,3,8),col)
	for i in 5:
		var charge := clampf(strength*5.-i,0.,1.)
		var start := Vector2(4.+i*8.,-6.)
		draw_rect(Rect2(start,Vector2(6.,12.)),Color(col,col.a*.19))
		draw_rect(Rect2(start,Vector2(6.*charge,12.)),col)
	L.line(self,Vector2(90,7),str(ceili(100*strength))+"%",18,col,L.BODY,640,1)
	if low:
		R.keycap(self,Vector2(142,0),"B",_indicator,15)

func _draw() -> void:
	if not is_instance_valid(player):
		return
	var center := (size*.5).round()
	var gold := L.GOLD
	var w := L.CREAM
	var unit := clampf(minf(size.x/1460.,size.y/920.),.41,1.65)
	draw_set_transform(center,0,Vector2.ONE*unit)
	if _cross>.01 and (hunt==null or hunt.gun.aim<.87):
		draw_circle(Vector2.ZERO,4.,Color(Color.BLACK,.49*_cross))
		draw_circle(Vector2.ZERO,2.35,Color(w,.84*_cross))
	if hunt:
		NightInk.reticle(self,hunt)
	if _attention>.01 and not _prompt.is_empty() and not (hunt and hunt.token.aim):
		var tint := Color(gold,.94*_attention)
		L.diamond(self,Vector2.ZERO,10+3*_attention,tint,false)
		for side:float in [-1.,1.]:
			L.diamond(self,Vector2(side*21.,0.),1.75,tint,true)
		var words := hunt.line.prompt() if hunt and _prompt=="line" else CaseFile.title(_prompt)
		var length := L.face(L.BODY,560,0).get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x
		var x := roundf(-length*.5-18)
		R.ribbon(self,Rect2(x-11,49,length+71,57),Color(.005,.014,.016,.81*_attention))
		R.keycap(self,Vector2(x+8,77),"E",_attention,19)
		L.line(self,Vector2(x+41,85),words,23,Color(w,_attention),L.BODY,560,0,HORIZONTAL_ALIGNMENT_LEFT)
		if hunt:
			NightInk.prompt(self,hunt,_attention)
	if age<7.24:
		draw_set_transform(Vector2(center.x,size.y*.145),0,Vector2.ONE*unit)
		var opacity := smoothstep(.74,2.10,age)*(1.0-smoothstep(5.4,7.24,age))
		var tint := Color(gold,opacity)
		R.shade(self,Rect2(-521,-131,1042,258),Color(.0,.016,.026,.62*opacity))
		var measure := L.line(self,Vector2(2,-29),GameOptions.text("ACT I","ATO I"),19,tint,L.BODY,610,6)
		L.bookend(self,Vector2(0,-36),measure*.5+23,79,tint,false)
		L.line(self,Vector2(2,36),GameOptions.text("THE HOMECOMING","A VOLTA PARA CASA"),48,Color(w,opacity),L.TITLE,510,5)
		R.flourish(self,Vector2(0,65),136.,Color(gold,opacity*.8))
	var talking := hunt!=null and hunt.line.speaking
	if key!="" and caption=="" and not talking:
		var alpha := smoothstep(0,.25,_duration-time_left)*smoothstep(0,.50,time_left)
		var thought := _translation(CaseFile.THOUGHT[key])
		draw_set_transform(Vector2(center.x,size.y-153.*unit),0,Vector2.ONE*unit)
		var length := L.face(L.ITALIC,600,0).get_string_size(thought,HORIZONTAL_ALIGNMENT_LEFT,-1,39).x
		var padding := length*.5+18
		R.ribbon(self,Rect2(-padding,-43,padding*2,61),Color(.002,.008,.011,.805*alpha))
		L.line(self,Vector2.ZERO,thought,39,Color(w,alpha),L.ITALIC,600)
	if age<15.5 and player.enabled and (not hunt or hunt.warn_time<=0.):
		draw_set_transform(Vector2(center.x,size.y-59*unit),0,Vector2.ONE*unit)
		_prompts(smoothstep(1.1,2.5,age)*(1.-smoothstep(12.,15.5,age)))
	if hunt:
		NightInk.status(self,hunt,center,unit,_indicator>.01)
	if _indicator>.01 and player.enabled:
		draw_set_transform(Vector2(size.x-202*unit,size.y-60*unit),0,Vector2.ONE*unit)
		_battery(player.lamp.charge)
	if _effort>.01 and player.enabled:
		draw_set_transform(Vector2(62*unit,size.y-60*unit),0,Vector2.ONE*unit)
		R.shade(self,Rect2(-45,-27,259,54),Color(.01,.022,.031,.57*_effort))
		draw_line(Vector2.ZERO,Vector2(161,0),Color(w,_effort*.32),2.7)
		draw_line(Vector2.ZERO,Vector2(161*player.stamina,0),Color(w,_effort*.91),2.7)
		L.diamond(self,Vector2(161*player.stamina,0),4.,Color(gold,_effort),true)
	if age>=7.25 and goal_time>0. and player.enabled and case!=null:
		var a := smoothstep(0.,.54,goal_time)*smoothstep(7.25,7.65,age)
		var slide := 14.*(1.-a) if GameOptions.values.motion else 0.
		draw_set_transform(Vector2(63.-slide,67.)*unit,0.,Vector2.ONE*unit)
		_lead(a)
	if player.enabled and case:
		if found_time>0. and found!="":
			var a := smoothstep(0.,.46,found_time)*smoothstep(0.,.2,RECEIPT_TIME-found_time)
			var shift := 18.*(1.-a) if GameOptions.values.motion else 0.
			draw_set_transform(Vector2(size.x-(39.-shift)*unit,33.*unit),0.,Vector2.ONE*unit)
			_receipt(a)
		elif not case.indoors() and (case.has("radio") or case.has("pier")):
			draw_set_transform(Vector2(size.x-87.*unit,91.*unit),0.,Vector2.ONE*unit)
			_compass()
	var words_spoken := hunt.line.subtitle if talking else ""
	if words_spoken!="" or (custom_time>0. and not talking) or caption!="":
		var body := words_spoken if words_spoken!="" else (custom if caption=="" else caption)
		var f := L.face(L.ITALIC,600,0)
		var max_width := minf(1146.,size.x/unit*.89)
		var metrics := f.get_multiline_string_size(body,HORIZONTAL_ALIGNMENT_CENTER,max_width,36)
		var pos := Vector2(center.x,size.y-139.*unit)
		draw_set_transform(pos,0.,Vector2.ONE*unit)
		R.ribbon(self,Rect2(-metrics.x*.5-24.,-metrics.y-9.,metrics.x+48.,metrics.y+24.),Color(.003,.009,.012,.79))
		draw_multiline_string(f,Vector2(-max_width*.5,-metrics.y+37.),body,HORIZONTAL_ALIGNMENT_CENTER,max_width,36,-1,w)
	draw_set_transform(Vector2.ZERO)
	if fade_to_black>.001:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,fade_to_black))
	if _shade > .01:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,_shade))
