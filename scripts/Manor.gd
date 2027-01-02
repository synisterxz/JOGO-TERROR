class_name ManorWings
extends Node3D
## Permanent doors move once. The physics blocker stays on the threshold until
## the panel is clear. No moving wall can drag a character through a bookcase.
signal opened(id:String)
const U := Vector3.UP
const ACCESS := {
	"upstairs":["LandingGate",Vector3(0,2.57,0),1.11],
	"service_gate":["ServiceGate",Vector3(0,2.57,0),.93],
	"archive":["SecretShelves",Vector3(-1.964,0,0),1.41],
	"cases_exit":["ReturnPanel",Vector3(0,0,1.76),.58],
	"emulsion":["FalseWardrobe",Vector3(2.16,0,0),1.34],
	"red_exit":["PlateExit",Vector3(0,0,1.902),.6]
}
const PART := {"braid":"Braid","bobbin":"Pulley","handle":"Handle"}
const TARGETS := ["upstairs","mobile","aria","archive","braid","bobbin","emulsion",
	"handle","reserve","service_gate","perch","red_exit","cases_exit"]
var game:Act1Manager
var state:ActState
var starts := {}
var sliding := {}
var opened_count := 0
var spin := 0.
var turn := 0.
var ringing := 0.
var refrain := 0.
var ready_to_check := false
var _bird := 0.

static func refuge(where:Vector3) -> bool:
	return where.y<2.6 and where.x < -7.11 and where.x> -12.8 and where.z< -6.39 and where.z> -10.94

func bind(host:Act1Manager) -> void:
	game = host
	state = host.case
	opened.connect(host.hunt.path.door_opened)
	for key:String in ACCESS:
		var leaf := get_node(ACCESS[key][0]) as Node3D
		starts[key] = leaf.position
		var barrier := leaf.get_node("Solids") as StaticBody3D
		var rest := barrier.global_transform
		barrier.top_level = true
		barrier.global_transform = rest
	$Pilot.hide()

func restore() -> void:
	ready_to_check = state.saved and state.indoors()
	for id:String in TARGETS:
		if not state.has(id) or id=="perch":
			continue
		if id in ACCESS:
			_set_slide(id,1.)
		if id in PART:
			get_node(PART[id]).hide()
		game._enable(id,false)
	if state.has("reserve"):
		$Transfer.rotation.z = PI
		$Pilot.show()
		game.storm.powered = true
		game.storm.supply = 1.
	state.update_floor(game.player.position)

func _set_slide(id:String,step:float) -> void:
	var data:Array = ACCESS[id]
	var leaf := get_node(data[0]) as Node3D
	var shift:Vector3 = data[1]
	var phase := smoothstep(.0,1.,step)
	# Both secret panels travel behind fixed furniture. The occupied volume
	# is protected for the entire movement, even during a pursuit.
	leaf.position = starts[id]+phase*shift
	if step>=1.:
		leaf.get_node("Solids").collision_layer = 0
		if id in ["service_gate","upstairs"]:
			leaf.hide()
		opened_count += 1
		opened.emit(id)

func _chime(point:Vector3) -> void:
	if _bird>0.:
		game.hud.overlay.notify(GameOptions.text("Wait until the spring stops.","Espere a mola parar."),2.15)
		return
	_bird = 19.
	ringing = 3.8
	game.audio.at("bird",point,-4.7,"House",14.,.97)
	var health := game.hunt.wounds
	game.hunt.wounds = 0
	game.player.stamina = 1.
	game.player.exhausted = false
	game.player.lamp.charge = maxf(.25,game.player.lamp.charge)
	game.hunt.grace = maxf(game.hunt.grace,3.8)
	game.hunt._lure(Vector3(8.312,1.57,-12.96))
	game.checkpoint()
	if health>0:
		game.hud.overlay.notify(GameOptions.text("Breath steady. Something answered in the workshop.","Recuperei o fôlego. Algo respondeu lá na oficina."))
	else:
		game.hud.overlay.notify(GameOptions.text("He cannot enter this garden. The workshop bell draws him away.","Ele não entra neste jardim. O sino da oficina o atrai para longe."))

func operate(id:String) -> bool:
	if id not in TARGETS:
		return false
	var point:Vector3 = game.targets[id].global_position
	if id=="perch":
		_chime(point)
		return true
	if state.has(id):
		return true
	if not game._required(id):
		game.audio.at("rattle",point,-6.7,"House",9.,.817)
		return true
	state.mark(id)
	game._enable(id,false)
	if id in ACCESS:
		sliding[id] = 0.
		var steel := id in ["upstairs","service_gate"]
		game.audio.at("gate" if steel else "chair_drag",point,-5.1,"House",15.,1.414 if steel else .722)
		game.audio.at("bolt",point,-4.6,"House",11.,.852)
		game.player.rig.shake(.195)
	if id in PART:
		get_node(PART[id]).hide()
		game.audio.at("rack" if id!="braid" else "paper",point,-5.7,"House",8.,.696)
	match id:
		"mobile":
			spin = 8.5
			game.audio.at("bird",point,-6.7,"House",14.,.95)
			refrain = 1.22
		"aria":
			turn = 14.
			game.audio.at("scratch",point,-3.7,"House",9.,.927)
			game.audio.at("knock_deep",Vector3(0,6.09,-13.68),.78,"House",16.,.786)
		"reserve":
			$Pilot.show()
			game.storm.powered = true
			game.audio.at("breaker",point,-2.1,"House",14.,.803)
			game.audio.at("house_groan",point,-6.8,"House",18.,1.114)
			game.player.rig.shake(.32)
	if id in ["archive","emulsion","reserve","aria"]:
		game.hunt._heard(point - U*1.17)
	game._refresh()
	game.checkpoint()
	if id in CaseFile.RECORDS:
		game.hud.open("record",id)
	return true

func _resolve_load() -> void:
	# A player saved in an older furniture layout can be inside a wardrobe.
	# Test an upright capsule before moving them. Keep every valid old pose.
	var actor := game.player
	var old := actor.position
	var on_steps := (absf(old.x)<.884 and old.z< -3.66 and old.z> -8.29) or (old.x>10. and old.z< -9.08 and old.z> -14.17)
	if on_steps and old.y>1.45 and old.y<5.25:
		return
	var space := get_world_3d().direct_space_state
	var check := PhysicsShapeQueryParameters3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.73
	capsule.radius = .248
	check.shape = capsule
	check.collision_mask = 1
	var height := 4.928 if old.y>3.28 else 1.57
	for circle in 11:
		var total := 1 if circle==0 else 16
		for arc in total:
			var phi := TAU*arc/float(total)
			var candidate := Vector3(old.x,height,old.z)+Vector3(sin(phi),0,cos(phi))*circle*.236
			if not ActState.point_is_valid("floor",Vector2(candidate.x,candidate.z)) or candidate.z>-.365:
				continue
			if height>3. and ((absf(candidate.x)<.92 and candidate.z< -3.704 and candidate.z> -8.225) or (candidate.x>9.91 and candidate.z< -9.192 and candidate.z> -14.1)):
				continue
			check.transform = Transform3D(Basis.IDENTITY,candidate+U*.911)
			if not space.intersect_shape(check,1).is_empty():
				continue
			var floor_ray := PhysicsRayQueryParameters3D.create(candidate+U*.104,candidate-U*.17,1)
			if space.intersect_ray(floor_ray).is_empty():
				continue
			if circle>0 or absf(old.y-height)>.162:
				actor.position = candidate
				actor.velocity = Vector3.ZERO
			return
	actor.position = Vector3(0,1.592,-1.72)
	actor.velocity = Vector3.ZERO

func advance(dt:float) -> void:
	if ready_to_check:
		ready_to_check = false
		_resolve_load()
	state.update_floor(game.player.position)
	for key:String in sliding.keys():
		var phase:float = minf(1.,sliding[key]+dt/ACCESS[key][2])
		_set_slide(key,phase)
		if phase>=1.:
			sliding.erase(key)
			game.audio.at("knock",get_node(ACCESS[key][0]).global_position,-6.9,"House",9.,.864)
		else:
			sliding[key] = phase
	if state.has("reserve"):
		$Transfer.rotation.z = move_toward($Transfer.rotation.z,PI,dt*9.57)
	_bird = maxf(_bird-dt,0.)
	if not state.indoors():
		return
	if ringing>0.:
		ringing -= dt
		if ringing<=2.62 and ringing+dt>2.62:
			game.audio.at("bell",Vector3(8.277,3.273,-13.422),.24,"House",25.,.89,.013,7.5)
	if refrain>0.:
		refrain -= dt
		if refrain<=0.:
			game.audio.at("knock_deep",Vector3(4.612,6.623,-.492),-1.64,"House",10.,.724)
			game.player.rig.shake(.331)
	spin = maxf(0.,spin-dt)
	turn = maxf(0.,turn-dt)
	if state.has("mobile"):
		$Carousel.rotate_y(dt*(.139+spin*.322))
	if state.has("aria"):
		$Record.rotate_y(-dt*minf(3.49,turn*1.36))
