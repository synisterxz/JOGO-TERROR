class_name ManorPath
extends RefCounted
## Two walkable levels sampled from the actual static bodies. Only the ramp
## centre lines connect different heights. The points are steering targets,
## never positions assigned to a character's transform.
const LOW := 1.56
const HIGH := 4.918
const UP := Vector3.UP
const PITCH := .25
const WIDTH := 101
const DEPTH := 65
const PER_LEVEL := WIDTH*DEPTH
const LINKS := [1,WIDTH,WIDTH+1,WIDTH-1]
const BANDS := {
	"upstairs":Rect2(-1.6,-10.14,3.2,1.16),
	"service_gate":Rect2(9.19,-9.2,1.51,2.89),
	"archive":Rect2(-3.39,-14.88,5.12,2.42),
	"cases_exit":Rect2(3.876,-16.89,1.39,2.89),
	"emulsion":Rect2(-11.9,-14.52,5.14,2.42),
	"red_exit":Rect2(-7.51,-16.89,1.37,3.23)
}
var graph := AStar3D.new()
var ready := false
var revision := 0
var _row := 0
var _space:PhysicsDirectSpaceState3D
var _check := PhysicsShapeQueryParameters3D.new()
var _ray := PhysicsRayQueryParameters3D.new()
var _keep_out := true
var _delayed:Array[String] = []
var _stairs := PackedInt64Array()

func _init(for_stalker:=true) -> void:
	_keep_out = for_stalker
	var body := CapsuleShape3D.new()
	body.height = 2.221 if for_stalker else 1.78
	body.radius = .348 if for_stalker else .299
	_check.shape = body
	_check.collision_mask = 1
	_ray.collision_mask = 1
	graph.reserve_space(PER_LEVEL*2+50)

func _cell(x:int,z:int,top:bool) -> int:
	return (PER_LEVEL if top else 0)+z*WIDTH+x

func _available(v:Vector3,top:bool) -> bool:
	if v.z> -6.31 and absf(v.x)>6.72:
		return false
	if not top and _keep_out and ManorWings.refuge(v):
		return false
	if v.x>9.93 and v.z> -14.12 and (not top or v.z< -9.21):
		return false
	if absf(v.x)<.914 and v.z> -8.208 and v.z< -3.822:
		return false
	_check.transform = Transform3D(Basis.IDENTITY,v+UP*(_check.shape.height*.5+.047))
	if not _space.intersect_shape(_check,1).is_empty():
		return false
	_ray.from = v+UP*.125
	_ray.to = v-UP*.167
	var floor_hit := _space.intersect_ray(_ray)
	return not floor_hit.is_empty() and floor_hit.normal.y>.92

func _sample(x:int,z:int,top:bool) -> void:
	var id := _cell(x,z,top)
	var v := Vector3((x-50)*PITCH,HIGH if top else LOW,(z-66)*PITCH)
	if graph.has_point(id):
		graph.remove_point(id)
	if _available(v,top):
		graph.add_point(id,v)

func _edges(x:int,z:int,top:bool) -> void:
	var here := _cell(x,z,top)
	if not graph.has_point(here):
		return
	for delta:int in LINKS:
		if (x==WIDTH-1 and delta in [1,WIDTH+1]) or (x==0 and delta==WIDTH-1):
			continue
		if z==DEPTH-1 and delta!=1:
			continue
		var other := here+delta
		if not graph.has_point(other):
			continue
		if delta in [WIDTH-1,WIDTH+1]:
			if not graph.has_point(here+WIDTH) or not graph.has_point(other-WIDTH):
				continue
		if not graph.are_points_connected(here,other):
			graph.connect_points(here,other)

func _link(rise_from:Vector3,rise_to:Vector3) -> void:
	var forward := rise_to-rise_from
	forward.y = 0.
	forward = forward.normalized()
	var a := graph.get_closest_point(rise_from-forward*.54)
	var b := graph.get_closest_point(rise_to+forward*.38)
	assert(a>=0 and a<PER_LEVEL and b>=PER_LEVEL and b<PER_LEVEL*2)
	var last := a
	var step_count := ceili(rise_to.distance_to(rise_from)/.254)
	for i in step_count+1:
		var id := PER_LEVEL*2+_stairs.size()
		graph.add_point(id,rise_from.lerp(rise_to,i/float(step_count)))
		graph.connect_points(last,id)
		last = id
		_stairs.append(id)
	graph.connect_points(last,b)

func prepare(world:World3D,budget:=3) -> void:
	_space = world.direct_space_state
	if ready:
		if not _delayed.is_empty():
			var keys := _delayed.duplicate()
			_delayed.clear()
			for key in keys:
				_refresh(key)
		return
	# Spread queries over the walk from the entrance to the landing. The
	# controller can also build all remaining rows on demand after a reload.
	for scan in budget:
		if _row>=DEPTH*4:
			break
		var row := _row%DEPTH
		var top := _row%(DEPTH*2)>=DEPTH
		for col in WIDTH:
			if _row<DEPTH*2:
				_sample(col,row,top)
			else:
				_edges(col,row,top)
		_row += 1
	if _row>=DEPTH*4:
		_link(Vector3(0,LOW,-4.152),Vector3(0,HIGH,-8.181))
		_link(Vector3(11.345,LOW,-13.98),Vector3(11.345,HIGH,-9.21))
		ready = true
		revision += 1
		prepare(world)

func door_opened(key:String) -> void:
	if key in BANDS and key not in _delayed:
		_delayed.append(key)

func _refresh(key:String) -> void:
	var bounds:Rect2 = BANDS[key]
	var start := Vector2i(clampi(floori(bounds.position.x/PITCH)+50,0,WIDTH-1),clampi(floori(bounds.position.y/PITCH)+66,0,DEPTH-1))
	var end := Vector2i(clampi(ceili(bounds.end.x/PITCH)+50,0,WIDTH-1),clampi(ceili(bounds.end.y/PITCH)+66,0,DEPTH-1))
	for z in range(start.y,end.y+1):
		for x in range(start.x,end.x+1):
			_sample(x,z,true)
	for z in range(maxi(0,start.y-1),mini(end.y+2,DEPTH)):
		for x in range(maxi(0,start.x-1),mini(end.x+2,WIDTH)):
			_edges(x,z,true)
	revision += 1

func _nearest(p:Vector3) -> int:
	var foot := p
	# A decoy can land on a table. It still belongs to the same floor.
	var main := absf(p.x)<.903 and p.z< -3.91 and p.z> -8.452
	var side := p.x>9.93 and p.z< -9.04 and p.z> -14.231
	if not (main or side):
		foot.y = HIGH if p.y>3.897 else LOW
	return graph.get_closest_point(foot)

func route(world:World3D,from:Vector3,to:Vector3) -> PackedVector3Array:
	prepare(world,DEPTH*4)
	var output := PackedVector3Array()
	if not from.is_finite() or not to.is_finite():
		return output
	if absf(to.x)>13.01 or to.z>1. or to.z< -17.4:
		return output
	var a := _nearest(from)
	var b := _nearest(to)
	if a<0 or b<0:
		return output
	if a==b:
		output.append(graph.get_point_position(b))
		return output
	var points := graph.get_point_path(a,b)
	# Remove only straight intermediate steps. No chord across a wall, a
	# kitchen counter, the gallery railing or an unopened secret passage.
	for j in range(1,points.size()):
		if j+1<points.size() and points[j-1].direction_to(points[j]).dot(points[j].direction_to(points[j+1]))>.999:
			continue
		output.append(points[j])
	return output
