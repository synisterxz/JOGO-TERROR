class_name EstateAudio
extends Node3D
## One session owns the sources and pools. One-shots remain at the position of
## the event, even when the listener walks away. Rain beds follow the listener.
enum Space { OUTSIDE, HOUSE, BASEMENT, CABIN }

const DIRECTORY := "res://assets/audio/"
const LOOPS := ["rain_loop", "wind_loop", "roof_loop", "rain_indoors_muffled"]
const CUES := [
	"thunder_distant", "crow_caw", "wing", "door_creak", "door_slam", "house_groan",
	"chair_creak", "heartbeat", "switch", "reload", "paper", "well_echo", "gate",
	"rattle", "bolt", "drip", "scratch", "knock", "breath", "cassette", "concrete",
	"chair_drag", "water_drip", "tv_switch", "generator_start", "breaker", "drawer",
	"well_voice", "upstairs", "bell", "train", "tin_rain", "bird", "clara_eyes",
	"clara_bells", "clara_train", "clara_record",
	"report", "rack", "eject", "keeper_cry", "keeper_inhale",
	"hound_cry", "hound_growl", "knock_deep", "break_mask",
	"line_ring", "line_hook", "line_call", "line_reply",
	"token_flick", "token_land", "token_skip", "veil_listen", "veil_cry", "veil_drag",
	"ward_chime", "ward_chain", "ward_breath", "ward_cry", "shutter"
]
const ROOMS := [
	# Room size, absorption, wet energy, pre-delay in milliseconds.
	Vector4(0.72, 0.85, 0.095, 56.0),
	Vector4(0.41, 0.47, 0.23, 12.5),
	Vector4(0.84, 0.38, 0.36, 27.0),
	Vector4(0.22, 0.88, 0.16, 8.0)
]
const MAX_SOURCES := 32

var streams: Dictionary = {}
var beds: Dictionary = {}
var sends: Dictionary = {}
var sources: Array[AudioStreamPlayer3D] = []
var tape: AudioStreamPlayer
var rng := RandomNumberGenerator.new()
var _last_step := {}
var _zone := Space.OUTSIDE
var _room: Vector4 = ROOMS[0]
var _sent_room := Vector4.INF
var _inside := 0.0
var _roof := 0.0
var _stress := 0.0
var _effort := 0.0
var _heartbeat_clock := 0.6
var _breath_clock := 0.7
var _creak_clock := 7.0
var _drip_clock := 1.15
var _phantom_clock := 5.1
var _phantom_steps := 0
var _scratch_clock := 2.5
var _enabled := false
var listener: Node3D
var missing: Array[String] = []

func _ready() -> void:
	rng.randomize()
	for key in LOOPS + CUES:
		_load_clip(key, key in LOOPS)
	for key in ["tv_static","generator_loop","radio_loop"]:
		_load_clip(key, true)
	for ground in ["wood", "mud", "puddle", "tile"]:
		for i in range(1, 5):
			_load_clip("footstep_%s_%02d" % [ground, i], false)
	for bus in ["Ambience", "SFX", "House"]:
		var index := AudioServer.get_bus_index(bus)
		if index >= 0 and AudioServer.get_bus_effect_count(index) > 0:
			var fx := AudioServer.get_bus_effect(index, 0) as AudioEffectReverb
			if fx:
				sends[bus] = fx
	_sent_room = Vector4.INF
	_apply_reverb()
	# This signal also runs while Lucas reads or the scene is paused.
	get_tree().process_frame.connect(_apply_reverb)
	for key in LOOPS:
		if not streams.has(key):
			continue
		var player := AudioStreamPlayer.new()
		player.name = key
		player.bus = &"Ambience"
		player.volume_db = -72
		player.stream = streams[key]
		player.pitch_scale = rng.randf_range(0.988, 1.014)
		add_child(player)
		beds[key] = player
		player.play(rng.randf_range(0.0, player.stream.get_length() * 0.8))
	tape = AudioStreamPlayer.new()
	tape.name = "TapeTransport"
	tape.bus = &"SFX"
	tape.volume_db = -2.0
	tape.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(tape)
	if streams.has("cassette"):
		tape.stream = streams.cassette

static func clip(key: String, looped: bool) -> AudioStream:
	for ext in ([".ogg", ".wav"] if looped else [".wav", ".ogg"]):
		var path: String = DIRECTORY + key + ext
		if not ResourceLoader.exists(path):
			continue
		var stream := load(path) as AudioStream
		if stream == null:
			continue
		if looped:
			if stream is AudioStreamOggVorbis:
				stream.loop = true
			elif stream is AudioStreamWAV:
				stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
				stream.loop_begin = 0
				stream.loop_end = int(stream.get_length() * stream.mix_rate)
		return stream
	return null

func _load_clip(key: String, looped: bool) -> void:
	var recording := clip(key,looped)
	if recording:
		streams[key] = recording
		return
	missing.append(key)
	push_warning("Missing sound '%s'. Run generate_audio.py and reimport." % key)

func bind_listener(node: Node3D) -> void:
	listener = node
	_enabled = true

func localized_loop(key: String, point: Vector3, db: float, reach: float, bus := "Ambience") -> AudioStreamPlayer3D:
	if not streams.has(key):
		return null
	var emitter := AudioStreamPlayer3D.new()
	emitter.name = key + "_spatial"
	emitter.bus = bus
	emitter.stream = streams[key]
	emitter.max_distance = reach
	emitter.unit_size = 2.8
	emitter.max_db = 0
	emitter.volume_db = db + rng.randf_range(-0.9,0.55)
	emitter.pitch_scale = rng.randf_range(0.967,1.026)
	emitter.attenuation_filter_cutoff_hz = 4700.0
	emitter.panning_strength = .86
	add_child(emitter)
	emitter.global_position = point
	emitter.play()
	return emitter

func _voice() -> AudioStreamPlayer3D:
	for emitter in sources:
		if not emitter.playing:
			return emitter
	if sources.size() >= MAX_SOURCES:
		# The longest-lived voice has the least onset information left.
		var oldest := sources[0]
		for other in sources:
			if other.get_playback_position() > oldest.get_playback_position():
				oldest = other
		oldest.stop()
		return oldest
	var node := AudioStreamPlayer3D.new()
	node.name = "Emitter%02d" % sources.size()
	node.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	node.attenuation_filter_cutoff_hz = 6100.0
	node.max_db = 0
	node.panning_strength = 0.88
	add_child(node)
	sources.append(node)
	return node

func at(key: String, point: Vector3, db := -5.0, bus := "SFX", reach := 24.0,
		pitch := 1.0, spread := 0.064, radius := 3.0) -> AudioStreamPlayer3D:
	if not streams.has(key):
		return null
	var node := _voice()
	node.stream = streams[key]
	node.global_position = point
	node.bus = bus
	node.unit_size = radius
	node.max_distance = reach
	node.volume_db = db + rng.randf_range(-1.6, 1.2)
	node.pitch_scale = pitch * rng.randf_range(1.0 - spread, 1.0 + spread)
	node.play()
	return node

func step(ground: String, point: Vector3, running: bool, crouched: bool) -> void:
	var key := "concrete"
	if ground != "concrete":
		var variant := rng.randi_range(1, 4)
		if variant == _last_step.get(ground, 0):
			variant = variant % 4 + 1
		_last_step[ground] = variant
		key = "footstep_%s_%02d" % [ground, variant]
	var db := -19.5 if crouched else (-5.2 if running else -10.0)
	at(key, point + Vector3.UP * 0.06, db, "SFX", 19.0, 1.07 if running else 0.99, 0.065, 1.5)

func set_space(zone: Space) -> void:
	_zone = zone

func set_shelter(amount: float) -> void:
	_roof = clampf(amount, 0, 1)

func set_tension(danger: float, exertion: float) -> void:
	_stress = clampf(danger, 0, 1)
	_effort = clampf(exertion, 0, 1)

func _apply_reverb() -> void:
	# Godot 4.8 retires old per-voice bus layouts on the next main frame.
	# In an accelerated run that can be sooner than the end of a mix.
	# Cross the driver mutex once a frame, even if the room is steady.
	# Only change the four scalar properties here. No playback or signals
	# are started while the audio driver is held.
	var changed := _sent_room!=_room
	AudioServer.lock()
	if changed:
		for key in sends:
			var effect: AudioEffectReverb = sends[key]
			effect.room_size = _room.x
			effect.damping = _room.y
			effect.predelay_msec = _room.w
			effect.wet = _room.z * (0.52 if key == "Ambience" else 1.19 if key == "House" else 1.0)
	AudioServer.unlock()
	_sent_room = _room

func _bed(key: String, db: float, dt: float) -> void:
	if beds.has(key):
		var node: AudioStreamPlayer = beds[key]
		node.volume_db = lerpf(node.volume_db, db, 1.0 - exp(-4.5 * dt))

func _process(dt: float) -> void:
	_room = _room.lerp(ROOMS[_zone], 1.0 - exp(-3.3 * dt))
	_inside = move_toward(_inside, 0.0 if _zone == Space.OUTSIDE else 1.0, dt * 1.3)
	var under := maxf(_roof, _inside)
	var soft := -8.0 if not _enabled else 0.0
	var floor_db := -74.0 if _zone == Space.BASEMENT else -18.0
	_bed("rain_loop", -12.7 - 19.0 * under - 32.0 * _inside + soft, dt)
	_bed("wind_loop", -15.0 - 12.0 * under - 53.0 * _inside + soft, dt)
	_bed("roof_loop", lerpf(-65.0, floor_db, under) - 23.0 * _inside, dt)
	_bed("rain_indoors_muffled", lerpf(-70.0, floor_db+2.5, _inside), dt)
	if not _enabled or not is_instance_valid(listener):
		return
	var p := listener.global_position
	_heartbeat_clock -= dt
	var pulse := maxf(_stress, _effort * 0.65)
	if _heartbeat_clock <= 0.0 and pulse > 0.11:
		_heartbeat_clock = 60.0 / lerpf(60.0, 150.0, pulse)
		at("heartbeat", p, lerpf(-31, -6, pulse), "Heartbeat", 5.0, 0.93 + 0.21 * pulse, 0.022)
	_breath_clock -= dt
	if _breath_clock <= 0.0 and _effort > 0.32:
		_breath_clock = lerpf(3.9, 2.26, _effort)
		at("breath", p + Vector3.DOWN * 0.2, -27 + _effort * 16, "Heartbeat", 5, 1.08)
	_creak_clock -= dt
	if _creak_clock <= 0.0:
		_creak_clock = rng.randf_range(8.0, 21.0)
		at("house_groan", Vector3(rng.randf_range(-3.5, 3.5), 4.4, -1.6), -13, "House", 17, 0.85, 0.14)
	if _zone != Space.HOUSE:
		return
	_drip_clock -= dt
	_scratch_clock -= dt
	_phantom_clock -= dt
	if _drip_clock < 0.0:
		_drip_clock = rng.randf_range(0.61, 3.27)
		at("drip", Vector3(1.8, 1.6, -3.84), -10, "House", 11, 1, 0.16)
	if _scratch_clock < 0.0:
		_scratch_clock = rng.randf_range(9, 23)
		at("scratch", Vector3(-2.73, 3.19, -2.8), -14, "House", 9, 0.83)
	if _phantom_clock < 0.0:
		if _phantom_steps == 0:
			_phantom_steps = rng.randi_range(2, 5)
		_phantom_steps -= 1
		_phantom_clock = rng.randf_range(0.52, 0.84) if _phantom_steps > 0 else rng.randf_range(18, 35)
		at("footstep_wood_%02d" % rng.randi_range(1, 4), Vector3(1.74 - _phantom_steps * 0.82, 5.26, -2.2), -12.5, "House", 10, 0.84)

func stop_all() -> void:
	set_process(false)
	for emitter in get_children():
		if emitter is AudioStreamPlayer or emitter is AudioStreamPlayer3D:
			emitter.stop()

func _exit_tree() -> void:
	if get_tree().process_frame.is_connected(_apply_reverb):
		get_tree().process_frame.disconnect(_apply_reverb)
	stop_all()
	_apply_reverb()
