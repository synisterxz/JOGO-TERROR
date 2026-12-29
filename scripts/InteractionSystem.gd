class_name InteractionSystem
extends RayCast3D
## The same ray drives both the prompt and the action. Architecture occludes
## targets on the other side of doors. Item volumes are slightly larger than
## their visible geometry for accessibility at low resolutions.
var target: Area3D
var last_point := Vector3.ZERO

func aim() -> String:
	target = null
	force_raycast_update()
	if not is_colliding():
		return ""
	last_point = get_collision_point()
	var object := get_collider() as Area3D
	if object == null or global_position.distance_to(last_point)>float(object.get_meta("reach",2.45)):
		return ""
	target = object
	return str(object.get_meta("action",object.name))

static func activate(object: Area3D, active: bool) -> void:
	if is_instance_valid(object):
		object.collision_layer = 4 if active else 0
