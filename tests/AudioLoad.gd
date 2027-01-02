extends SceneTree
## Exercise the production voice pool and changing bus sends with a real
## Godot driver. Does not load a profile, touch the story or write settings.
const BUS := ["SFX","House","Heartbeat","Ambience"]
const SHORT := ["token_land","line_hook","token_skip","footstep_mud_01",
	"footstep_wood_02","veil_cry","heartbeat","line_ring","crow_caw","report"]
const TICKS := 3200
var checks := 0
var failures := 0
var issued := 0
var peak := 0
var ears := AudioListener3D.new()

func _init() -> void:
	call_deferred("run")

func check(ok:bool,label:String) -> void:
	checks += 1
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func cycle(id:int) -> void:
	var audio := EstateAudio.new()
	root.add_child(audio)
	audio.rng.seed = 71501+id
	audio.bind_listener(ears)
	check(audio.streams.size()==84 and audio.missing.is_empty(),"sound bank")
	check(audio.sends.size()==3 and audio.beds.size()==4,"beds and sends")
	check(process_frame.is_connected(audio._apply_reverb),"one mixer connection")
	var radio := audio.localized_loop("radio_loop",Vector3(0,1.4,0),-54.,12.)
	var pauses := 0
	var changes := 0
	var settled := 0
	for tick in TICKS:
		if tick%200==0:
			audio.set_space(((tick/200+id)%4) as EstateAudio.Space)
			changes += 1
		if tick%400==125:
			var previous := audio._room
			paused = true
			radio.stream_paused = true
			for frame in 16:
				await process_frame
			check(previous==audio._room and previous==audio._sent_room,"pause keeps the room mix")
			radio.stream_paused = false
			paused = false
			pauses += 1
		var a := tick*.022
		ears.position = Vector3(sin(a),1.6,cos(a))
		audio.set_shelter(.5+.5*sin(a))
		audio.set_tension(.5+.5*cos(a),.5+.5*sin(2.*a))
		for n in 2:
			var src := audio.at(SHORT[(tick*2+n)%SHORT.size()],ears.position+Vector3(n-.5,0,-2.),
				-64.,BUS[(tick+n)%4],14.,1.04,.12,.8)
			if not is_instance_valid(src):
				check(false,"valid spatial voice")
				continue
			issued += 1
		await physics_frame
		peak = maxi(peak,audio.sources.size())
		if tick%200==192:
			var expected:Vector4 = EstateAudio.ROOMS[audio._zone]
			var room:AudioEffectReverb = audio.sends.House
			var hall:AudioEffectReverb = audio.sends.Ambience
			check(absf(room.wet-expected.z*1.19)<.001,"house send")
			check(absf(hall.wet-expected.z*.52)<.001,"rain send")
			check(absf(room.predelay_msec-expected.w)<.04 and absf(room.damping-expected.y)<.001,"zone transition")
			settled += 1
	check(changes==16 and pauses==8 and settled==16,"pause schedule")
	check(audio.sources.size()<=EstateAudio.MAX_SOURCES,"pool is bounded")
	check(peak==EstateAudio.MAX_SOURCES,"all channels in use")
	audio.stop_all()
	for child in audio.get_children():
		if child is AudioStreamPlayer or child is AudioStreamPlayer3D:
			check(not child.playing,"stopped "+child.name)
	var previous := audio.get_instance_id()
	audio.queue_free()
	await process_frame
	await process_frame
	check(not is_instance_id_valid(previous),"pool retired")
	print("MIXER ",id," | ",changes," transitions | ",pauses," pauses")

func run() -> void:
	root.add_child(ears)
	ears.make_current()
	var main := AudioServer.get_bus_index("Master")
	var muted := AudioServer.is_bus_mute(main)
	AudioServer.set_bus_mute(main,true)
	var initial := process_frame.get_connections().size()
	for i in 3:
		await cycle(i)
		check(process_frame.get_connections().size()==initial,"no connection carried over")
	# The dummy driver runs on wall time even with --fixed-fps. Let the
	# final stopped streams leave the mixer before tearing it down.
	var deadline := Time.get_ticks_msec()+180
	while Time.get_ticks_msec()<deadline:
		await process_frame
	AudioServer.set_bus_mute(main,muted)
	check(issued==3*TICKS*2,"all voices played")
	print("AUDIO LOAD TEST | ",checks," checks | ",issued," effects | ",peak," voices | ",failures," failures")
	quit(1 if failures else 0)
