class_name Letterpress
extends RefCounted
## Native font variations from the original WOFF2 files. Coordinates are in
## Godot canvas units, scaled with the 1080p reference viewport.
const TITLE := preload("res://assets/fonts/cinzel.woff2")
const BODY := preload("res://assets/fonts/manrope.woff2")
const ITALIC := preload("res://assets/fonts/cormorantgaramond.woff2")
const CREAM := Color("f1ecdb")
const FOG := Color("c6caca")
const GOLD := Color("efd198")
const BRONZE := Color("b99c6c")
const SHADOW := Color(0.0,0.014,0.02,.78)
const INK := Color("332e26")
static var _cache: Dictionary = {}

static func face(type: Font, weight: int, spacing: int) -> FontVariation:
	var key := Vector3i(type.get_instance_id() % 899993,weight,spacing)
	if not _cache.has(key):
		var f := FontVariation.new()
		f.base_font = type
		f.variation_opentype = {2003265652:weight}
		f.spacing_glyph = spacing
		_cache[key] = f
	return _cache[key]

static func line(c: CanvasItem, at: Vector2, words: String, size: int, color: Color,
		type: Font = BODY, weight := 500, spacing := 0, align := HORIZONTAL_ALIGNMENT_CENTER,
		shadow := true) -> float:
	var f := face(type,weight,spacing)
	var width := f.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var start := at
	if align == HORIZONTAL_ALIGNMENT_RIGHT:
		start.x -= width
	elif align == HORIZONTAL_ALIGNMENT_CENTER:
		start.x -= width*.5
	start = start.round()
	if shadow:
		var dark := Color(SHADOW,SHADOW.a*color.a)
		c.draw_string_outline(f,start+Vector2(0,2),words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,Color(dark,dark.a*.34))
		c.draw_string(f,start+Vector2(0,2),words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,dark)
	c.draw_string(f,start,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
	return width

static func diamond(c: CanvasItem, p: Vector2, r: float, color: Color, filled: bool) -> void:
	var points := PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r,p+Vector2.UP*r])
	if filled:
		c.draw_colored_polygon(points,color)
	else:
		c.draw_polyline(points,color,1.35,true)

static func bookend(c: CanvasItem, anchor: Vector2, clearance: float, reach: float, color: Color, double := true) -> void:
	for sign_x in [-1,1]:
		var near := anchor + Vector2(sign_x * clearance,0)
		var far := near + Vector2(sign_x * reach,0)
		diamond(c,near,4,color,true)
		if double:
			diamond(c,near,8,Color(color,color.a*.81),false)
		for i in 24:
			var a := float(i)/24
			c.draw_line(near.lerp(far,a),near.lerp(far,a+1.0/24.0),Color(color,color.a*(.63-a*.58)),1.5,true)
