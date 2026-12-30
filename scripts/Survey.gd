class_name Survey
extends RefCounted
## One geometric source for the field atlas and the pinboard. All data here
## is in metres in the same XZ plane as the exterior, with north at -Z.
const MAP := preload("res://scripts/SitePlan.gd")
const HEIGHTS := preload("res://assets/act/Landscape/Heights.res")
static var _isolines := PackedVector2Array()
static var _routes := MAP.curves()
static var _ways: AStar2D
static var _trees: Array[Vector3] = []

static func ground(v:Vector3) -> Vector2:
	return Vector2(v.x,v.z)

static func xy(id:String) -> Vector2:
	return ground(MAP.point(id))

static func paths() -> Array[PackedVector2Array]:
	return _routes

static func trace(a:Vector2,b:Vector2,gate_open:bool) -> PackedVector2Array:
	if not gate_open and minf(a.y,b.y)<MAP.GATE.y-.05:
		return PackedVector2Array()
	if not _ways:
		_ways = AStar2D.new()
		var ids := {}
		for route_index in _routes.size():
			var prev := -1
			for pt in _routes[route_index]:
				# The paved road is visible beneath the fallen tree, but
				# walking routes must use the open west shoulder instead.
				if route_index==0 and pt.y>113.01 and pt.y<135.99:
					prev = -1
					continue
				# Coincident control points denote junctions, never join a
				# neighbouring path on the other side of the fence.
				var key := Vector2i((pt*100.).round())
				if not ids.has(key):
					ids[key] = ids.size()
					_ways.add_point(ids[key],pt)
				var idx:int = ids[key]
				if prev>=0 and prev!=idx:
					_ways.connect_points(prev,idx)
				prev = idx
		_ways.connect_points(ids[Vector2i(-400,8400)],ids[Vector2i(-300,8100)])
		_ways.connect_points(ids[Vector2i(600,13600)],ids[Vector2i(400,13000)])
		# These broad paths meet on the road mesh but their survey points
		# are one metre apart, near the gate and below the porch.
		_ways.connect_points(ids[Vector2i(-100,5100)],ids[Vector2i(-100,5200)])
		_ways.connect_points(ids[Vector2i(0,700)],ids[Vector2i(0,600)])
		_ways.connect_points(ids[Vector2i(8100,1000)],ids[Vector2i(8100,1200)])
	var line := PackedVector2Array([a])
	var from := _nearest_on_same_side(a)
	var to := _nearest_on_same_side(b)
	var path := _ways.get_point_path(from,to)
	if path.is_empty():
		return PackedVector2Array()
	for p in path:
		if not gate_open and p.y<MAP.GATE.y-.05:
			continue
		if p.distance_to(line[-1])>.5:
			line.append(p)
	if b.distance_to(line[-1])>.12:
		line.append(b)
	return line

static func _nearest_on_same_side(q:Vector2) -> int:
	var best := _ways.get_closest_point(q)
	var side := q.y-MAP.GATE.y
	if side*(_ways.get_point_position(best).y-MAP.GATE.y)>=0. and not _crosses_log(q,_ways.get_point_position(best)):
		return best
	var distance := INF
	for candidate in _ways.get_point_ids():
		var p := _ways.get_point_position(candidate)
		if side*(p.y-MAP.GATE.y)<0. or _crosses_log(q,p):
			continue
		var d := q.distance_squared_to(p)
		if d<distance:
			distance = d
			best = candidate
	return best

static func _crosses_log(a:Vector2,b:Vector2) -> bool:
	if (a.y-124.86)*(b.y-124.86)>=0.:
		return false
	var x := lerpf(a.x,b.x,(124.86-a.y)/(b.y-a.y))
	return x> -3.09 and x<16.5

static func forest() -> Array[Vector3]:
	if not _trees.is_empty():
		return _trees
	var rng := RandomNumberGenerator.new()
	rng.seed = 12003
	var rim: Array[Vector2] = []
	for key in MAP.PLACES:
		rim.append(xy(key))
	for i in 152:
		var start := Vector2(rng.randf_range(-177.,177.),rng.randf_range(-138.,138.))
		if absf(start.x)>142. and start.y< -98.:
			continue
		for j in rng.randi_range(2,7):
			var p := start+Vector2(rng.randf_range(-11,11),rng.randf_range(-8,8))
			var size := rng.randf_range(3.,7.)
			var fits := true
			for r in rim:
				if p.distance_squared_to(r)<244.:
					fits = false
					break
			if not fits:
				continue
			for route in _routes:
				for pt in route:
					if pt.distance_squared_to(p)<28.:
						fits = false
						break
				if not fits:
					break
			if fits:
				_trees.append(Vector3(p.x,p.y,size))
	return _trees

static func contours() -> PackedVector2Array:
	if not _isolines.is_empty():
		return _isolines
	var image := HEIGHTS.get_image()
	if image.is_compressed():
		image.decompress()
	# Linear crossings of a 3 m sampling grid. Resolving four-way saddles
	# against the middle elevation keeps adjoining contour segments coherent.
	for j in range(-153,153,3):
		for i in range(-153,153,3):
			var p := Vector2(i,j)
			var pts := [p,p+Vector2(3,0),p+Vector2(3,3),p+Vector2(0,3)]
			var h := PackedFloat32Array()
			for q:Vector2 in pts:
				h.append(image.get_pixel(int(q.x)+156,int(q.y)+156).r)
			var upper := maxf(maxf(h[0],h[1]),maxf(h[2],h[3]))
			var lower := minf(minf(h[0],h[1]),minf(h[2],h[3]))
			var spacing := .83
			var level := ceilf((lower-.21)/spacing)*spacing+.21
			while level<=upper:
				var out := PackedVector2Array()
				for k in 4:
					var after := (k+1)%4
					if (h[k]<level)!=(h[after]<level):
						var v:Vector2 = pts[k]
						out.append(v.lerp(pts[after],(level-h[k])/(h[after]-h[k])))
				if out.size()==4 and (h[0]<level)!=((h[0]+h[1]+h[2]+h[3])*.25<level):
					out.append(out[0])
					out.remove_at(0)
				if out.size()%2==0:
					_isolines.append_array(out)
				level += spacing
	return _isolines

static func landscape(c:CanvasItem,origin:Vector2,ratio:Vector2,detail:=1.) -> void:
	var xf := Transform2D(Vector2(ratio.x,0),Vector2(0,ratio.y),origin)
	c.draw_multiline(xf*contours(),Color("80663b55"),maxf(.73,detail*.67),true)
	var branches := PackedVector2Array()
	var shade := PackedVector2Array()
	for spec in forest():
		var base := xf*Vector2(spec.x,spec.y)
		var h := spec.z*detail
		var tip := base-Vector2(.12,h*1.72)
		branches.append(tip)
		branches.append(base)
		for k in 3:
			var high := tip+Vector2(0,k*h*.39)
			var w := h*(.28+k*.12)
			branches.append(high)
			branches.append(high+Vector2(-w,h*.67))
			branches.append(high)
			branches.append(high+Vector2(w,h*.71))
		shade.append(base+Vector2(-h*.45,.46))
		shade.append(base+Vector2(h*.66,.28))
	c.draw_multiline(shade,Color("372b1e51"),detail*.98,true)
	c.draw_multiline(branches,Color("33493984"),maxf(detail*.95,1.),true)
	for layer in 2:
		for j in _routes.size():
			var line:PackedVector2Array = xf*_routes[j]
			var road := j==0
			var weight := (7.7 if road else 4.35) if layer==0 else (5. if road else 2.15)
			c.draw_polyline(line,Color("735332ce") if layer==0 else Color("f2ddb1"),weight*pow(detail,.76),true)
	var left := xf*Vector2(-150,63)
	var right := xf*Vector2(150,63)
	var gate := xf*MAP.GATE
	for v:Vector2 in [left,right]:
		var t := gate+Vector2(9*signf(v.x-gate.x)*detail,0)
		c.draw_line(v,t,Color("763928a8"),1.43*detail,true)
		c.draw_dashed_line(v+Vector2(0,3),t+Vector2(0,3),Color("7639288b"),1.15*detail,5.*detail)
