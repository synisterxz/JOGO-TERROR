extends "res://tests/Line.gd"
## These cases use the normal player, Jolt solids, hitboxes and input actions.
const A := Vector3(0.,4.938,-11.41)
const B := Vector3(0.,4.938,-8.549)
const GARDEN := Vector3(-9.04,1.59,-8.529)
const LOBBY := Vector3(.12,1.59,-2.55)
const NEEDLE := Vector3(8.422,4.931,-7.827)
const LAUNDRY := Vector3(11.345,1.57,-15.416)
var ward:HouseLock
var advances := 0
var travelled := 0.

func _place_ward(actor:HouseLock,where:Vector3) -> void:
	actor.velocity = Vector3.ZERO
	actor.position = where
	actor.immune = 0.
	actor.remaining = 0.
	actor._refresh = 0.
	actor._pause = 0.
	actor._change(EchoHunter.Mode.WATCH)
	actor._initial = true
	actor._look_towards(p.position-where,1.)
	actor.pose.tick(.017,0.,0.,0.,0.,0.,0.)

func _wake() -> void:
	await prepare_line()
	for id in ["book","gate","front","marks","clock","inside","unlatched","helena","stair_echo","case_seen","upstairs"]:
		c.mark(id)
	game._inside()
	game.manor.restore()
	h.normal_spawns = true
	await stand(A,B)
	h.transition(true)
	await wait_ticks(21)
	check(not h.lock,"quiet before winding")
	c.mark("mobile")
	await wait_ticks(9)
	ward = h.lock
	check(h.roaming() and c.has("ward_seen") and ward.player==p,"woken by mobile")
	check(h.foes.is_empty() and ward.pose.iron,"only the lock")
	check(ward.pose.keys.visible and ward.pose.skull.visible,"rig")
	check(ward.is_on_floor() and ward.position.distance_to(p.position)>5.4,"real foot contact on spawn")

func _stun() -> void:
	h.grace = 4.6
	_place_ward(ward,B)
	await stand(A,ward.pose.aim_at())
	p.lamp.charge = 0.
	p.lamp.enabled = false
	event(KEY_V)
	await wait_ticks(3)
	check(ward.mode==EchoHunter.Mode.RECOIL and ward.remaining>3.43,"V without batteries")
	check(p.lamp._pulse<=0. and h.recharge>13.,"reduced flashes")
	var left := ward.remaining
	event(KEY_V)
	await wait_ticks(5)
	check(ward.stuns==1 and left>ward.remaining,"no refreshed stun timer")
	game.hud.open("map")
	var paused_for := ward.remaining
	await wait_ticks(12)
	check(paused and is_equal_approx(paused_for,ward.remaining),"no chase in atlas")
	game.hud.resume()
	await wait_ticks(219)
	check(ward.remaining<=0. and ward.mode!=EchoHunter.Mode.RECOIL and ward.immune>0.,"automatic recovery")
	check(not ward.stagger(6.),"stun lock protection")
	p.lamp.charge = 1.
	p.lamp.enabled = true
	gun.acquire()
	h.grace = 11.
	await wait_ticks(82)
	_place_ward(ward,B)
	await stand(A,ward.pose.aim_at())
	Input.action_press("aim")
	await wait_ticks(22)
	click(MOUSE_BUTTON_LEFT)
	await wait_ticks(3)
	Input.action_release("aim")
	check(gun.shots==1 and ward.hits==1 and not gun.lethal,"one real pistol shot")
	check(ward.remaining>4.93 and ward.mode==EchoHunter.Mode.RECOIL,"mask stun "+str(ward.remaining))
	var previous := ward.stuns
	var point := ward.pose.aim_at()
	for j in 18:
		ward.struck_by(j%2==0,point,-p.lens.global_basis.z)
	ward.dissolve(true)
	check(not ward._fell and ward.life==1 and ward.stuns==previous,"immune to execution")
	check(c.sidearm.banished==0 and ward.mode!=EchoHunter.Mode.FALL,"no banish or kill")
	await wait_ticks(390)
	_place_ward(ward,B)
	await stand(A,ward.position+U*1.33)
	click(MOUSE_BUTTON_LEFT)
	await wait_ticks(4)
	check(ward.remaining>2.1 and ward.remaining<2.38 and gun.shots==2,"body stun "+str(ward.remaining))
	h.clear_wave()
	await wait_ticks(12)
	check(h.lock==ward and ward.visible,"ordinary combat cleanup preserves pursuer")
	h.recharge = 0.
	_place_ward(ward,Vector3(-1.618,4.934,-15.71))
	await stand(A,ward.pose.aim_at())
	event(KEY_V)
	await wait_ticks(4)
	check(ward.remaining<=0. and h.recharge<3.,"shelf occludes flash")
	check(not ward._clear(ward.pose.aim_at(),p.lens.global_position),"wall blocks sight")
	var n := ward.stimuli
	_place_ward(ward,B)
	await stand(A,B)
	h._lure(Vector3(4.671,4.941,-11.93))
	await wait_ticks(10)
	check(ward.diverted>4. and ward.stimuli>n,"brass decoy works")

func _trail(where:Vector3,name_of:String) -> void:
	var previous := ward.position
	var closest := 99.
	var steps := 0
	var ramps := 0
	var worst := 0.
	var stuck := 0
	var guard := false
	var activity := 0.
	for tick in 1300:
		if tick%29==0:
			ward.notify(where,true)
		await physics_frame
		var gap := ward.position.distance_to(where)
		closest = minf(closest,gap)
		var d := ward.position.distance_to(previous)
		travelled += d
		activity += d
		if ward.position.y>2. and ward.position.y<4.65:
			ramps += 1
		if d<.001:
			stuck += 1
		if ManorWings.refuge(ward.position) or ward.position.y<1.46:
			guard = true
		worst = maxf(worst,d)
		steps += 1
		previous = ward.position
		if gap<.491:
			break
	check(closest<.51,"follow "+name_of+" at "+str(ward.position)+" target "+str(where))
	check(worst<.141 and not guard,"continuous physics "+name_of)
	if name_of.contains("stair"):
		check(ramps>43,"actually changed elevation "+name_of)
	print("TRACE ",name_of," ",steps," ticks / ",snappedf(activity,.01)," m | still ",stuck," | closest ",snappedf(closest,.01)," | last ",ward.position," | heading ",ward._direction)
	advances += 1

func _pursue() -> void:
	await stand(GARDEN,Vector3(-6.,3.,-8.35))
	h.grace = 170.
	_place_ward(ward,LOBBY)
	await wait_ticks(8)
	check(h.safe and not ward.seen,"blue bird refuge")
	ward._change(EchoHunter.Mode.TRACK)
	await _trail(A,"main stair up")
	await _trail(LOBBY,"main stair down")
	game.manor.operate("service_gate")
	await wait_ticks(82)
	_place_ward(ward,LAUNDRY)
	ward._change(EchoHunter.Mode.TRACK)
	await _trail(NEEDLE,"east stair up")
	await _trail(LAUNDRY,"east stair down")
	await _trail(Vector3(-4.32,1.59,-12.83),"around the boiler")
	await _trail(Vector3(-5.22,1.58,-2.99),"living room")
	var before := ward.stimuli
	ward.notify(GARDEN,true)
	check(ward.stimuli==before,"won’t enter shelter")
	c.mark("aria")
	if not c.has("archive"):
		game.manor.operate("archive")
	await wait_ticks(95)
	game.manor.operate("cases_exit")
	await wait_ticks(45)
	_place_ward(ward,A)
	ward._change(EchoHunter.Mode.TRACK)
	await _trail(Vector3(-2.37,4.94,-15.237),"hidden archive")
	await _trail(Vector3(5.48,4.933,-15.242),"escape panel")
	check(h.wounds==0,"no damage in garden")

func _fight() -> void:
	var health := h.wounds
	h.grace = 0.
	await stand(A,B)
	_place_ward(ward,A+Vector3(0.,0.,1.44))
	ward.diverted = 0.
	ward._change(EchoHunter.Mode.TRACK)
	await wait_ticks(15)
	check(ward.mode==EchoHunter.Mode.TELL and health==h.wounds,"warn before swing")
	var here := p.position
	Input.action_press("left")
	await wait_ticks(34)
	Input.action_release("left")
	await wait_ticks(37)
	check(h.wounds==health and p.position.distance_to(here)>1.19,"evade by stepping aside, distance "+str(p.position.distance_to(here))+" wounds "+str(h.wounds))
	for i in 3:
		await stand(A,B)
		_place_ward(ward,A+Vector3(0.,0.,1.316))
		ward._change(EchoHunter.Mode.TRACK)
		ward._next_check = 0.
		h.grace = 0.
		await wait_ticks(78)
		check(h.wounds==i+1,"single hit "+str(i)+" wounds "+str(h.wounds)+" phase "+str(ward.mode))
	check(h.rewind>0. and not p.enabled,"three hits trigger retreat")
	await wait_ticks(152)
	check(h.rewind<=0. and p.enabled and h.safe and h.wounds==0,"recover in refuge")
	check(h.lock==ward and c.has("archive") and c.has("mobile"),"same opponent and saved clues")
	game._outside()
	await wait_ticks(3)
	check(not ward.visible and not h.roaming(),"cannot pursue outdoors")
	game._inside()
	await wait_ticks(5)
	check(ward.visible and ward==h.lock,"same pursuer after returning")
	c.mark("end")
	await wait_ticks(4)
	check(not ward.visible and c.sidearm.banished==0,"quiet epilogue")

func _start() -> void:
	await _wake()
	await _stun()
	await _pursue()
	await _fight()
	print("FERROLHO TEST | ",checks," checks | ",advances," routes | ",roundi(travelled)," m | ",bad," failures")
	await game.shutdown()
	quit(1 if bad else 0)
