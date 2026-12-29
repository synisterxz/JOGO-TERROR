class_name MenuChoice
extends Button
const Art := preload("res://scripts/RelicArt.gd")

enum Kind { MAIN, ROW, FOOTER, SETTING, COMPACT }
signal triggered(action: String, direction: int)
var kind := Kind.MAIN
var action := ""
var caption := ""
var value := ""
var lit := 0.0
var _hover := false
var _dragging := false
var _from_bar := false

static func make(parent: Control, id: String, title: String, mode: Kind, handler: Callable) -> MenuChoice:
	var b := MenuChoice.new()
	b.name = id
	b.action = id
	b.caption = title
	b.kind = mode
	b.accessibility_name = title
	b.triggered.connect(handler)
	parent.add_child(b)
	return b

func _ready() -> void:
	for state in ["normal","hover","pressed","hover_pressed","disabled","focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(_enter)
	mouse_exited.connect(_leave)
	pressed.connect(_choose)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)

func _enter() -> void:
	if visible and not disabled:
		_hover = true
		grab_focus()

func _leave() -> void:
	_hover = false

func _choose() -> void:
	if _from_bar:
		_from_bar = false
		return
	var dir := 1
	if kind == Kind.SETTING and _hover and get_local_mouse_position().x < size.x-140:
		dir = -1
	triggered.emit(action,dir)

func _set_bar(x:float) -> void:
	var limits:Vector2i = GameOptions.LIMITS[action]
	var fraction := clampf((x-(size.x-385.))/93.,0.,1.)
	var desired := roundi(lerpf(limits.x,limits.y,fraction)/5.)*5
	var change := desired-int(GameOptions.values[action])
	if change!=0 or (action=="volume" and GameOptions.values.muted):
		triggered.emit(action,change/5)

func _bar_released() -> void:
	_from_bar = false

func _gui_input(event: InputEvent) -> void:
	if kind==Kind.SETTING and action in GameOptions.LIMITS:
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
			if event.pressed:
				_dragging = Rect2(size.x-396,size.y*.5-18.,115.,36.).has_point(event.position)
				_from_bar = _dragging
			if _dragging:
				_set_bar(event.position.x)
				accept_event()
				if not event.pressed:
					_dragging = false
					call_deferred("_bar_released")
				return
		if event is InputEventMouseMotion and _dragging:
			if event.button_mask&MOUSE_BUTTON_MASK_LEFT:
				_set_bar(event.position.x)
				accept_event()
			else:
				_dragging = false
				_from_bar = false
			return
	if kind == Kind.SETTING and (event.is_action_pressed("ui_left",true) or event.is_action_pressed("ui_right",true)):
		accept_event()
		triggered.emit(action,1 if event.is_action_pressed("ui_right",true) else -1)

func _process(dt: float) -> void:
	var target := 1.0 if has_focus() else 0.0
	if lit != target:
		lit = move_toward(lit,target,dt*7.5)
		queue_redraw()

func _draw() -> void:
	var ink := Letterpress.FOG.lerp(Letterpress.GOLD,lit)
	var mid := size*.5
	var center := mid+Vector2(0,8)
	match kind:
		Kind.MAIN:
			if lit>.01:
				var band := Rect2(mid-Vector2(264,34),Vector2(528,68))
				Art.shade(self,band,Color("eab563",lit*.185))
			var length := Letterpress.line(self,center,caption.to_upper(),23,ink,Letterpress.BODY,610,4)
			if lit > .01:
				var pigment := Color(ink,lit)
				Letterpress.bookend(self,mid,length*.5+32,86.0*lit,pigment)
				for side:float in [-1.,1.]:
					var v := Vector2(side,0.)
					Letterpress.diamond(self,mid+v*(length*.5+47),2.65,pigment,true)
					draw_line(mid+v*(length*.5+54)+Vector2(0,4),mid+v*(length*.5+77)+Vector2(0,4),Color(ink,lit*.58),1.2,true)
		Kind.ROW:
			Letterpress.line(self,Vector2(18,center.y),caption,26,ink,Letterpress.BODY,530,1,HORIZONTAL_ALIGNMENT_LEFT)
			Letterpress.line(self,Vector2(size.x-18,center.y),value,21,Letterpress.GOLD,Letterpress.BODY,520,2,HORIZONTAL_ALIGNMENT_RIGHT)
			Letterpress.diamond(self,Vector2(-5,mid.y),5.5,Color(ink,lit),true)
			draw_line(Vector2(0,size.y),size,Color(ink,.15+lit*.23),1.3,true)
		Kind.SETTING:
			if lit>.01:
				draw_rect(Rect2(0,6,size.x,size.y-8),Color("c09145",lit*.12))
				draw_rect(Rect2(0,6,2,size.y-8),Color(ink,lit*.86))
			if action in GameOptions.LIMITS:
				var limit:Vector2i = GameOptions.LIMITS[action]
				var fraction := inverse_lerp(float(limit.x),float(limit.y),float(GameOptions.values[action]))
				var from := Vector2(size.x-385,mid.y)
				draw_line(from,from+Vector2(93,0),Color(ink,.26),1.86,true)
				draw_line(from,from+Vector2(93*fraction,0),Letterpress.BRONZE,2.21,true)
				Letterpress.diamond(self,from+Vector2(93*fraction,0),4.68,Letterpress.GOLD,true)
			Letterpress.line(self,Vector2(14,center.y),caption,24,ink,Letterpress.BODY,520,0,HORIZONTAL_ALIGNMENT_LEFT)
			Letterpress.line(self,Vector2(size.x-140,center.y),value,20,Letterpress.GOLD,Letterpress.BODY,610,1)
			for side in [-1,1]:
				var v := Vector2(size.x-140 + 119*side,mid.y)
				draw_polyline(PackedVector2Array([v+Vector2(-side*6,-7),v,v+Vector2(-side*6,7)]),ink,1.65,true)
			draw_line(Vector2(0,size.y),size,Color(ink,.14+lit*.19),1.2,true)
		Kind.FOOTER:
			if action == "pt":
				Letterpress.line(self,mid+Vector2(-30,7),"EN",19,ink if GameOptions.values.pt else Letterpress.GOLD,Letterpress.BODY,600,2)
				Letterpress.line(self,mid+Vector2(30,7),"PT",19,Letterpress.GOLD if GameOptions.values.pt else ink,Letterpress.BODY,600,2)
				draw_line(mid+Vector2(0,-10),mid+Vector2(0,10),Color(ink,.53),1.4,true)
			elif action == "full":
				for x in [-1,1]:
					for y in [-1,1]:
						var corner := mid+Vector2(x*12,y*10)
						draw_polyline(PackedVector2Array([corner-Vector2(x*8,0),corner,corner-Vector2(0,y*7)]),ink,2.0,true)
			elif action == "muted":
				draw_polyline(PackedVector2Array([mid+Vector2(-14,-4),mid+Vector2(-9,-4),mid+Vector2(-2,-11),mid+Vector2(-2,11),mid+Vector2(-9,4),mid+Vector2(-14,4),mid+Vector2(-14,-4)]),ink,1.9,true)
				if GameOptions.values.muted or GameOptions.values.volume == 0:
					for n in [-1,1]:
						draw_line(mid+Vector2(4,n*4),mid+Vector2(13,-n*4),ink,2.0,true)
				else:
					for radius in [8,13]:
						draw_arc(mid+Vector2(-1,0),radius,-.80,.80,15,ink,1.85,true)
			if lit > 0:
				draw_line(Vector2(mid.x-15,mid.y+22),Vector2(mid.x+15,mid.y+22),Color(ink,lit*.77),1.7,true)
		Kind.COMPACT:
			Letterpress.line(self,mid+Vector2(0,7),caption.to_upper(),20,ink,Letterpress.BODY,560,3)
			if lit > 0:
				Letterpress.diamond(self,mid+Vector2(0,23),3.5,Color(ink,lit),true)
