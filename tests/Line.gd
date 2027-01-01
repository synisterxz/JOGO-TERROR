extends "res://tests/Night.gd"
## Enter through a live phone in the main scene with actual key events.
## All line-specific effects share the physics time base. No real save is read.
var wire:HouseLine
var cast:TokenFlight
const STEP_IN := Vector3(-.699,1.591,-3.122)
const LEFT := Vector3(-1.44,1.582,-3.46)
const BACK_HALL := Vector3(-1.479,3.11,-10.69)
const TRAIL := Vector3(-2.701,.053,42.62)
const SOUTH := Vector3(-2.566,1.212,54.26)

func listen() -> void:
	for id in ["book","gate","front","inside","stair_echo","case_seen"]:
		c.mark(id)
	game._inside()
	await stand(STEP_IN,wire.point())
	await wait_ticks(11)
	check(wire.switch.collision_layer==4 and p.focus=="line","ring target "+str(p.focus))
	check(not c.has("token") and not wire.speaking,"optional, no automatic answer")
	h.normal_spawns = true
	await wait_ticks(148)
	check(wire._pulses==1 and wire.signal_time>.0,"live bell")
	h.normal_spawns = false
	event(KEY_E)
	await wait_ticks(4)
	check(wire.speaking and c.has("token") and not paused,"handset lifted")
	check("token" in c.notes and "token" in c.inventory(),"brass coin item")
	check(wire.voice.stream==game.audio.streams.line_call,"first message")
	await wait_ticks(67)
	check(wire.subtitle!="" and wire.lifted>.9,"synchronised first subtitle")
	var time := wire.age
	event(KEY_ESCAPE)
	await process_frame
	for j in 5:
		await process_frame
	check(paused and is_equal_approx(time,wire.age),"pausing freezes the handset")
	event(KEY_ESCAPE)
	await process_frame
	event(KEY_E)
	await wait_ticks(6)
	check(not wire.speaking and not wire.pending and not c.has("line_heard"),"can hang up before a word ends")
	await wait_ticks(74)
	event(KEY_E)
	await wait_ticks(8)
	check(wire.speaking and c.notes.count("token")==1,"single token on repeat")
	var stamp := wire.age
	var length := wire.voice.stream.get_length()
	var elapsed := 0
	while wire.speaking and elapsed<620:
		await wait_ticks(1)
		elapsed += 1
	var stop := stamp+elapsed/60.
	check(stop>=length and stop<length+.15,"last spoken word is not cut off "+str(stop))
	check(wire.pending and c.has("line_heard") and not wire.sequence,"message arms the encounter")
	await wait_ticks(23)
	check(wire.pending and h.foes.is_empty(),"doorway stays clear for the hook sound")
	await wait_ticks(12)
	var f := wire.current
	if not is_instance_valid(f):
		check(false,"an accessible spawn near the lobby")
		return
	print("LISTENER ",f.position," player ",p.position," phase ",f.phase)
	check(f.listener and f.pose.skin.name=="Listener" and not f.animal,"unique rig")
	check(f.position.distance_to(p.position)>3.5,"time to react")
	h.grace = 12.
	await stand(LEFT,BACK_HALL)
	p.lamp.enabled = false
	Input.action_press("crouch")
	await wait_ticks(21)
	Input.action_press("toss")
	await wait_ticks(24)
	check(cast.aim and cast.path.size()>1,"gesture previews a path")
	var aim_point := cast.prediction
	var before := h.impact_alerts
	Input.action_release("toss")
	await wait_ticks(77)
	check(cast.count==1 and cast.landed_at.is_finite(),"collision with level")
	print("DECOY ",cast.landed_at," expected ",aim_point," target ",f.heard_at," range ",f.distance)
	check(aim_point.distance_to(cast.landed_at)<.22,"same displayed and actual impact")
	check(h.impact_alerts==before+1 and f.heard_at.is_equal_approx(cast.landed_at),"enemy turns towards coin")
	check(f.diverted>0. and not f.seen,"noise lure interrupts tracking")
	print("TRAIL ",f.trail)
	var approach := INF
	for i in 648:
		if is_instance_valid(f):
			approach = minf(approach,f.position.distance_to(aim_point))
		await wait_ticks(1)
	check(approach<1.19,"physically reaches the sound around the stairs "+str(approach))
	Input.action_release("crouch")
	check(not h.hunting() and c.has("line_survived") and h.wounds==0,"survive quietly with no gun")
	check(not wire.occupied() and not c.has("pistol"),"coexistence with unclaimed gun")
	check(cast.cooldown<=0. and not cast.coin.visible,"ready again")
	for item in ["well","vista"]:
		c.mark(item)
	await stand(STEP_IN,wire.point())
	event(KEY_E)
	await wait_ticks(75)
	check(wire.speaking and wire.reply and wire.voice.stream==game.audio.streams.line_reply,"return call after the well")
	check(wire.subtitle=="Eu bati três vezes.","second call in Portuguese "+wire.subtitle)
	await wait_ticks(627)
	check(c.has("line_reply") and not wire.sequence and not wire.pending and not h.hunting(),"no extra fight")
	check(c.notes.count("token")==1 and c.found_count()==0,"all field items remain optional")
	c.mark("unlatched")
	game._outside()
	await stand(TRAIL,SOUTH)
	await wait_ticks(4)
	check(wire.switch.collision_layer==0 and not wire.voice.playing and not wire.beacon.visible,"no receiver light outside")

func diversion() -> void:
	await clear()
	await stand(TRAIL,SOUTH)
	p.lamp.enabled = false
	Input.action_press("toss")
	await wait_ticks(42)
	var cancelled := cast.count
	event(KEY_M)
	await process_frame
	check(paused and desk.page=="map","map instead of gameplay")
	Input.action_release("toss")
	await process_frame
	event(KEY_ESCAPE)
	await wait_ticks(5)
	check(not cast.aim and cast.count==cancelled,"no phantom throw on resume")
	Input.action_press("toss")
	await wait_ticks(42)
	var origin := p.position
	var target := cast.prediction
	check(target.is_finite() and target.distance_to(origin)>6.,"long throw preview "+str(target))
	Input.action_release("toss")
	await wait_ticks(80)
	print("COIN ",cast.landed_at," predicted ",target," bounces ",cast.bounced)
	check(cast.landed_at.is_finite() and target.distance_to(cast.landed_at)<.25,"world-space arc")
	check(cast.cooldown>5. and cast.bounced>0,"impact and return time")
	Input.action_press("toss")
	await wait_ticks(4)
	Input.action_release("toss")
	await wait_ticks(2)
	check(cast.count==cancelled+1,"no double toss")
	cast.recall()
	event(KEY_G)
	await wait_ticks(3)
	check(cast.flying and cast.count==cancelled+2,"quick press and release between ticks")
	event(KEY_G)
	await wait_ticks(3)
	check(cast.count==cancelled+2,"a queued tap cannot skip the return")
	h.transition(true)
	check(not cast.flying and cast.cooldown>6. and not cast.coin.visible,"no duplicate across a doorway")
	h.transition(false)
	cast.recall()
	for animal in [false,true]:
		h.clear_wave()
		var foe := h.bring(FAR,animal)
		var anchor := foe.global_position+Vector3(-3.,.21,3.)
		foe.notify(anchor,true)
		await wait_ticks(52)
		check(not foe.seen and foe.diverted>1. and foe._last_seen==anchor,"coin holds focus "+str(animal))
		foe.notify(p.global_position)
		check(foe.diverted==0.,"a gunshot beats a coin")
		await wait_ticks(10)
		check(foe.seen,"visual reacquisition")
		h.clear_wave()
		await wait_ticks(1)
	game.gun.acquire()
	await wait_ticks(26)
	h.grace = 0.
	var remaining:int = c.sidearm.rounds
	event(KEY_G)
	click(MOUSE_BUTTON_LEFT)
	await wait_ticks(4)
	check(cast.flying and remaining==c.sidearm.rounds,"one gesture at once")
	cast.recall()
	var blind := h.bring(FAR,false,false,true)
	p.lamp.enabled = true
	await stand(TRAIL,blind.pose.aim_at())
	await wait_ticks(127)
	check(blind.held==0. and not blind.seen and blind.mode!=EchoHunter.Mode.REPELLED,"blind enemy ignores light")
	Input.action_press("crouch")
	await wait_ticks(22)
	Input.action_press("left")
	await wait_ticks(18)
	check(not blind.seen and h.noise<.02 and absf(p.velocity.x)>.65,"quiet crouch with torch")
	Input.action_release("left")
	Input.action_release("crouch")
	await wait_ticks(27)
	event(KEY_F)
	await wait_ticks(4)
	check(blind.stimuli>0 and blind.heard_at.distance_to(p.position)<.16,"audible switch")
	await stand(p.position,blind.pose.aim_at())
	await wait_ticks(2)
	click(MOUSE_BUTTON_LEFT)
	await wait_ticks(3)
	check(gun.lethal and blind.life<=0,"one hit to brass dial")
	h.clear_wave()
	await wait_ticks(9)

func prepare_line() -> void:
	ActState.practice = true
	GameOptions.loaded = true
	GameOptions.values = GameOptions.DEFAULTS.duplicate()
	GameOptions.values.pt = true
	game = load("res://scenes/Exterior.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	p = game.player
	h = game.hunt
	desk = game.hud.desk
	c = game.case
	gun = game.gun
	network = game.lights
	wire = h.line
	cast = h.token
	h._rng.seed = 415
	h.normal_spawns = false
	game.storm._next = 999.
	p.lamp.reduced_flashes = true
	p.rig.motion_scale = 0.
	game._intro = true
	await wait_ticks(14)
	check(game.audio.missing.is_empty() and game.audio.streams.size()==79,"complete sound catalogue")
	check(not wire.switch.collision_layer and not wire.beacon.visible,"idle before entering")

func _start() -> void:
	await prepare_line()
	await listen()
	await diversion()
	print("LINE TEST | ",checks," checks | ",cast.count," coins | ",bad," failures")
	await game.shutdown()
	quit(1 if bad else 0)
