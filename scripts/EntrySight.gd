class_name EntrySight
extends RefCounted
## Treat the open front door as a portal. Only a solid convex block
## occluding every corner can hide the grounds. A single missed corner is
## enough to keep the grounds available as the player turns.
## The frame's actual aperture is smaller than these bounds.
const CORNERS := [Vector3(-.91,1.48,-.263),Vector3(.91,1.48,-.263),
		Vector3(-.91,4.19,-.263),Vector3(.91,4.19,-.263)]
const NEAR := Vector3(0.,2.82,-.263)
var blocks:Array[AABB] = []
var _last := Vector3.INF
var _open := true

func survey(floors:Array[Node3D]) -> void:
	blocks.clear()
	_last = Vector3.INF
	for level in floors:
		for node:OccluderInstance3D in level.find_children("*","OccluderInstance3D",true,false):
			if not node.occluder is BoxOccluder3D:
				continue
			# Only axis-aligned, fixed walls and floors can use a world AABB.
			# Stay strictly inside them. Do not expand rotated geometry.
			var dims:Vector3 = node.occluder.size
			var tr := node.global_transform
			var bounds:AABB = tr*AABB(-dims*.5,dims)
			if not tr.basis.is_conformal() or not is_equal_approx(absf(tr.basis.determinant()),1.):
				continue
			if not is_equal_approx(bounds.get_volume(),dims.x*dims.y*dims.z) or bounds.size[bounds.size.min_axis_index()]<.085:
				continue
			var inner := bounds.grow(-.026)
			if inner.position.z>-.51 or inner.end.y<1.51 or inner.position.y>7.24:
				continue
			blocks.append(inner)
	blocks.sort_custom(func(a:AABB,b:AABB) -> bool: return a.get_volume()>b.get_volume())

func exposed(eye:Vector3) -> bool:
	# Head bob and strafing can reuse a result within the inset margin.
	# Direction is deliberately absent. Turning cannot switch a shadow off.
	if eye.distance_squared_to(_last)<.000225:
		return _open
	_last = eye
	_open = true
	if eye.z> -4.98 or eye.distance_squared_to(NEAR)<26.:
		return true
	for wall:AABB in blocks:
		if wall.end.z<eye.z or wall.intersects_segment(eye,NEAR)==null:
			continue
		var covered := true
		for corner:Vector3 in CORNERS:
			if wall.intersects_segment(eye,corner)==null:
				covered = false
				break
		if covered:
			_open = false
			break
	return _open
