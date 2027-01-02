extends "res://tests/ActI.gd"
## Follow the complete regression route on foot. A test-only A* guides the
## direction of the normal player input. If a hunter knocks Lucas out, follow
## the normal recovery and plan again from the position chosen by the game.
var heights: Image = preload("res://assets/act/Landscape/Heights.res").get_image()
var sense := PhysicsShapeQueryParameters3D.new()
var shape := CapsuleShape3D.new()
var grid := AStarGrid2D.new()
var space: PhysicsDirectSpaceState3D
var step := .5
var path_inside := false
var walked := 0
var first := true
var recoveries := 0

func xz(position: Vector3) -> Vector2:
	return Vector2(position.x,position.z)

func height(q: Vector2) -> float:
	if game.locked:
		return 1.56
	if absf(q.x-102.)<.94 and q.y<=48.7 and q.y>40.:
		return -1.141-clampf(q.y-47.2,0.,1.42)*.094
	if absf(q.x)<7.1 and q.y>=0 and q.y<=4.64:
		return lerpf(1.56,.84,clampf((q.y-3.18)/1.49,0.,1.))
	var i := Vector2i(q.floor())+Vector2i(156,156)
	var f := q-q.floor()
	var h0 := lerpf(heights.get_pixelv(i).r,heights.get_pixelv(i+Vector2i.RIGHT).r,f.x)
	var h1 := lerpf(heights.get_pixelv(i+Vector2i.DOWN).r,heights.get_pixelv(i+Vector2i.ONE).r,f.x)
	return lerpf(h0,h1,f.y)

func blocked(q: Vector2) -> bool:
	if game.locked:
		if absf(q.x)>6.8 and q.y> -6.27:
			return true
		if q.x>9.85 and q.y> -14.16 and q.y< -9.12:
			return true
	else:
		if absf(q.x)<7.48 and q.y<.35 and q.y> -17.42:
			return true
		if q.distance_to(SitePlan.WELL)<1.195:
			return true
		if absf(q.x)<7.39 and absf(q.x)>1.44 and q.y>3.02 and q.y<4.67:
			return true
		if q.distance_to(Vector2(102,42))<5.23 and (absf(q.x-102)>.79 or q.y<40.6):
			return true
	sense.transform = Transform3D(Basis(),Vector3(q.x,height(q)+(.957 if game.locked else 1.065),q.y))
	return not space.intersect_shape(sense,1).is_empty()

func plan(from: Vector2,to: Vector2,extra := false) -> PackedVector2Array:
	var distance := from.distance_to(to)
	step = .1 if game.locked else (.175 if distance<17. else .4)
	var margin := 12. if distance>20. else 5.5
	if extra:
		margin *= 2.5
	# The west laundry and east workshop extend beyond the original hall.
	var minimum := Vector2(-12.76,-17.) if game.locked else Vector2(-149.,-149.)
	var maximum := Vector2(12.76,-.39) if game.locked else Vector2(149.,149.)
	var lo := Vector2i(((from.min(to)-Vector2.ONE*margin).max(minimum)/step).floor())
	var hi := Vector2i(((from.max(to)+Vector2.ONE*margin).min(maximum)/step).ceil())
	shape.radius = (.258 if extra else .303) if step<.2 else (.32 if extra else .412)
	grid.region = Rect2i(lo,hi-lo+Vector2i.ONE)
	grid.cell_size = Vector2.ONE*step
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for y in range(lo.y,hi.y+1):
		for x in range(lo.x,hi.x+1):
			var id := Vector2i(x,y)
			grid.set_point_solid(id,blocked(Vector2(id)*step))
	var origin := Vector2i((from/step).round())
	var dest := Vector2i((to/step).round())
	for item in [origin,dest]:
		grid.set_point_solid(item,false)
	var trail := grid.get_point_path(origin,dest)
	if trail.is_empty() and not extra:
		return plan(from,to,true)
	if trail.is_empty():
		for cell in [origin,dest]:
			print("Map at ",Vector2(cell)*step)
			for ky in range(-10,11):
				var row := ""
				for kx in range(-10,11):
					var item: Vector2i = cell+Vector2i(kx,ky)
					row += "@" if item==cell else ("?" if not grid.is_in_boundsv(item) else ("#" if grid.is_point_solid(item) else "."))
				print(row)
	if not trail.is_empty():
		trail[trail.size()-1] = to
	return trail

func travel(to: Vector2) -> bool:
	var from := xz(p.global_position)
	if from.distance_to(to)<.048:
		return true
	var path := plan(from,to)
	if path.is_empty():
		printerr("NO PATH ", from," -> ",to)
		return false
	var index := mini(1,path.size()-1)
	var best := INF
	var delay := 0
	while index<path.size():
		if game.hunt.rewind>0.:
			Input.action_release("forward")
			print("INTERRUPTED at ",p.position," after ",walked," ticks")
			return false
		var diff := path[index]-xz(p.global_position)
		var distance := diff.length()
		if distance < (.062 if index==path.size()-1 else step*.52):
			index += 1
			best = INF
			delay = 0
			continue
		var angle := atan2(-diff.x,-diff.y)
		p.rotation.y = angle
		p.target_yaw = angle
		var remaining := xz(p.global_position).distance_to(to)
		Input.action_press("forward",clampf(remaining*3.7,.65,1.))
		if distance<best-.003:
			best = distance
			delay = 0
		delay += 1
		if delay>64 or paused:
			printerr("STUCK ",p.position," -> ",path[index]," -> ",to," | ",index,"/",path.size()," | cut ",game.cut," paused=",paused)
			return false
		walked += 1
		await physics_frame
	Input.action_release("forward")
	await wait_ticks(14)
	return true

func stand(point: Vector3, toward: Vector3) -> void:
	if first:
		first = false
		space = p.get_world_3d().direct_space_state
		shape.height = 1.78
		sense.shape = shape
		sense.collision_mask = 1
	for attempt in 4:
		if game.hunt.rewind>0.:
			Input.action_release("forward")
			for tick in 184:
				if game.hunt.rewind<=0.:
					break
				await physics_frame
			if game.hunt.rewind>0. or not p.enabled:
				break
			recoveries += 1
			print("REPLAN ",recoveries," at ",p.position," heading to ",point)
			await wait_ticks(6)
		var arrived := await travel(xz(point))
		if game.hunt.rewind>0.:
			continue
		if not arrived:
			break
		var aim := toward-p.position-Vector3.UP*1.646
		p.target_yaw = atan2(-aim.x,-aim.z)
		p.target_pitch = atan2(aim.y,Vector2(aim.x,aim.z).length())
		await wait_ticks(18)
		if game.hunt.rewind>0.:
			continue
		print("AT ",str(p.position)," path ",roundi(game.case.distance)," m")
		return
	Input.action_release("forward")
	printerr("FAILED WALK after ",steps," interactions, ",walked," physics ticks, ",game.case.distance," metres")
	await game.shutdown()
	quit(1)
