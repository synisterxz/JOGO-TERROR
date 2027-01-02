extends "res://tests/Line.gd"
## Test the actual player clearance graph against the open front doorway.
## Eye heights include a crouched or standing player and the centre of a
## height transition. This deliberately uses physics only in the test.
func _start() -> void:
	await prepare_line()
	for key in ["book","gate","front","inside","marks","clock","helena","upstairs","service_gate","red_exit","archive","emulsion","cases_exit"]:
		c.mark(key)
	game._inside()
	game.manor.restore()
	await stand(Vector3(0.,1.575,-1.538),game.targets.front.global_position)
	await wait_ticks(5)
	var area := game.get_node("Landscape") as Node3D
	check(not area.visible,"closed front door")
	game._unbolt()
	await wait_ticks(73)
	check(area.visible and game._front>.99,"open door from the hall")
	var path := ManorPath.new(false)
	path.prepare(game.get_world_3d(),1000)
	var graph := path.graph
	var query := PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.ZERO,1)
	var space := game.get_world_3d().direct_space_state
	var lost := 0
	var screened := 0
	var visible := 0
	var heights := [1.746,1.406,1.07]
	for id in graph.get_point_ids():
		var point := graph.get_point_position(id)
		for height:float in heights:
			query.from = point+Vector3.UP*height
			var open := game._entry.exposed(query.from)
			screened += int(not open)
			var clear := false
			for xx:float in [-.71,0.,.71]:
				for yy:float in [1.67,2.91,3.99]:
					query.to = Vector3(xx,yy,.41)
					if space.intersect_ray(query).is_empty():
						clear = true
						break
				if clear:
					break
			if clear:
				visible += 1
				if not open:
					lost += 1
					if lost<4:
						printerr("Missing view ",query.from)
	check(lost==0 and visible>1200 and screened>6500,"only hide behind certain cover")
	check(game._entry.exposed(Vector3(.0,5.01,-6.11)),"descending the stairs")
	check(game._entry.exposed(Vector3(.0,6.21,-8.691)),"upper railing")
	check(not game._entry.exposed(Vector3(-10.03,3.2,-8.611)),"behind the west partition")
	check(not game._entry.exposed(Vector3(9.86,6.512,-12.21)),"solid floor in sewing room")
	await stand(Vector3(0.,4.931,-8.791),Vector3(.0,2.54,.0))
	await process_frame
	await process_frame
	check(area.visible,"view from above")
	await stand(Vector3(0.,4.931,-8.791),Vector3(.0,6.55,-12.))
	await process_frame
	await process_frame
	check(area.visible,"turn back without flashing the lights")
	await stand(Vector3(-9.04,1.59,-8.529),Vector3(-10.1,3.,-7.41))
	await process_frame
	await process_frame
	check(not area.visible and game.get_node("Manor").visible,"refuge")
	await stand(Vector3(.0,1.575,-1.538),Vector3(.0,2.54,.0))
	await process_frame
	await process_frame
	check(area.visible and game.locked,"return to the open door")
	print("ENTRY TEST | ",graph.get_point_count()*heights.size()," eyes | ",visible," sight lines | ",screened," hidden | ",lost," gaps | ",bad," failures")
	await game.shutdown()
	quit(1 if bad else 0)
