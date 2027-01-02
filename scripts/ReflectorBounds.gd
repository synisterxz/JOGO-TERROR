extends RefCounted
## Reject an entire projected quad only when all four corners lie outside
## the same camera plane. A centre test fails at grazing angles. The small
## tolerance keeps reflections warm when crossing the border of the view.
static func overlaps(planes:Array[Plane],centre:Vector3,u:Vector3,v:Vector3) -> bool:
	for plane:Plane in planes:
		var gap := plane.distance_to(centre)
		if gap>.035 and gap>absf(plane.normal.dot(u))+absf(plane.normal.dot(v))+.035:
			return false
	return true
