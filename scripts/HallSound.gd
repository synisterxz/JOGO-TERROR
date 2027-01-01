class_name HallSound
extends RefCounted
## Trace an indoor sound through traversable spaces. The grid uses collision
## bodies, including furniture and both sides of the staircase. Nothing
## depends on the listener knowing where Lucas is after the stimulus.
const STEP := .236
const FLOOR := 1.56
const UP := Vector3.UP
var grid := AStarGrid2D.new()
var _probe := PhysicsShapeQueryParameters3D.new()
var ready := false
var _space:PhysicsDirectSpaceState3D
var _ray := PhysicsRayQueryParameters3D.new()

func _init() -> void:
	grid.region = Rect2i(-28,-71,57,70)
	grid.cell_size = Vector2.ONE*STEP
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	var body := CapsuleShape3D.new()
	body.radius = .323
	body.height = 2.196
	_probe.shape = body
	_probe.collision_mask = 1
	_ray.collision_mask = 1
	_ray.hit_from_inside = true

func _point(cell:Vector2i) -> Vector3:
	return Vector3(cell.x*STEP,FLOOR,cell.y*STEP)

func _prepare() -> void:
	var bounds := grid.region
	for z in range(bounds.position.y,bounds.end.y):
		for x in range(bounds.position.x,bounds.end.x):
			var id := Vector2i(x,z)
			_probe.transform = Transform3D(Basis.IDENTITY,_point(id)+UP*1.18)
			grid.set_point_solid(id,not _space.intersect_shape(_probe,1).is_empty())
	ready = true

func _nearest(p:Vector3) -> Vector2i:
	var centre := Vector2i(roundi(p.x/STEP),roundi(p.z/STEP))
	var found := Vector2i(99,99)
	var best := INF
	for r in 7:
		for x in range(-r,r+1):
			for z in range(-r,r+1):
				if maxi(absi(x),absi(z))!=r:
					continue
				var id := centre+Vector2i(x,z)
				if not grid.is_in_boundsv(id) or grid.is_point_solid(id):
					continue
				var d := p.distance_squared_to(_point(id))
				if d<best:
					best = d
					found = id
		if best<INF:
			break
	return found

func _open(a:Vector3,b:Vector3) -> bool:
	var offset := UP.cross(b-a).normalized()*.293
	for side:float in [-1.,0.,1.]:
		var shift := UP*.762+side*offset
		_ray.from = a+shift
		_ray.to = b+shift
		if not _space.intersect_ray(_ray).is_empty():
			return false
	return true

func route(world:World3D,origin:Vector3,source:Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	if maxf(absf(source.x),absf(origin.x))>7.1 or source.z< -17.31 or source.z>.15:
		return out
	_space = world.direct_space_state
	if not ready:
		_prepare()
	var start := _nearest(origin)
	var finish := _nearest(source)
	if not grid.is_in_boundsv(start) or not grid.is_in_boundsv(finish):
		return out
	var path := grid.get_id_path(start,finish)
	var last := 0
	while last<path.size()-1:
		var stop := path.size()-1
		while stop>last+1 and not _open(_point(path[last]),_point(path[stop])):
			stop -= 1
		out.append(_point(path[stop]))
		last = stop
	return out

static func length_of(points:PackedVector3Array,start:Vector3) -> float:
	var d := 0.
	var prev := start
	for p in points:
		d += prev.distance_to(p)
		prev = p
	return d
