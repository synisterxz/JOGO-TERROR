class_name CameraJuice
extends Node3D
## Physical locomotion stays upright. Only this pivot receives camera motion.
signal contact

@onready var lens: Camera3D = $Camera3D
var phase := 0.0
var strength := 0.0
var pitch := 0.064
var motion_scale := 1.0
var shouldering := 0.
var danger := 0.0
var _time := 0.0
var _shock := 0.0
var _sway := Vector2.ZERO
var _roll := 0.0
var _dip := 0.0
var _spring := 0.0
var _last_contact := 0
var _noise := FastNoiseLite.new()
var _fatigue := 0.0

func _ready() -> void:
	_noise.seed = 214
	_noise.frequency = 1.0
	_noise.fractal_octaves = 3
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH

func landing(speed: float) -> void:
	_spring = maxf(-1.9, _spring - clampf(speed * 0.29, 0.0, 1.4))

func shake(trauma: float) -> void:
	_shock = clampf(maxf(_shock, trauma), 0.0, 1.0)

func look_impulse(turn: Vector2) -> void:
	_sway = (_sway + turn * 0.1).limit_length(0.024)

func animate(delta: float, travelled: float, speed: float, fast: bool,
		crouch: float, strafe: float, fatigue: float, offset: Vector3) -> void:
	_time += delta
	_fatigue = lerpf(_fatigue, fatigue, 1.0 - exp(-2.4 * delta))
	strength = lerpf(strength, clampf(speed / 2.42, 0, 1.35), 1.0 - exp(-9.5 * delta))
	# One full figure eight every two strides. The minimum of cos(2t)
	# triggers a footfall, even if this frame skipped over the minimum.
	var stride := lerpf(0.99 if not fast else 1.39, 0.74, crouch)
	phase += travelled * PI / stride
	var count := floori((phase + PI * 0.5) / PI)
	if count > _last_contact:
		_last_contact = count
		_spring -= 0.064 * (1.0 + 0.35 * float(fast))
		contact.emit()
	_spring += (-185.0 * _dip - 19.0 * _spring) * delta
	_dip = clampf(_dip + _spring * delta, -0.122, 0.045)
	_roll = lerpf(_roll, -strafe * 0.028, 1.0 - exp(-7.2 * delta))
	_sway *= exp(-10.0 * delta)
	_shock = maxf(0.0, _shock - delta * 1.76)
	var noise := Vector3(_noise.get_noise_1d(_time*27.0), _noise.get_noise_1d(_time*32.0 + 75.0), _noise.get_noise_1d(_time*20.0 + 214.0))
	var tremor := _shock * _shock + danger * 0.18 + (0.034 if fast else 0.0)
	var breath := sin(_time*1.71) * 0.0045 + sin(_time*4.8) * _fatigue * 0.012
	var amp := strength * (1.0 - 0.49*crouch) * (1.-.69*shouldering)
	var bob := Vector3(sin(phase+PI*.25)*0.027, cos(2.0*phase)*0.022, sin(phase*2.0)*0.007) * amp
	var h := lerpf(1.646, 1.04, crouch)
	position = Vector3(0,h,0) + offset + (bob + Vector3.UP*(breath+_dip) + noise*tremor*0.055)*motion_scale
	rotation = Vector3(pitch,0,0)
	lens.rotation = (Vector3(_sway.y + breath*0.18, _sway.x, _roll - 0.0075*sin(phase)*amp) + noise*tremor*0.062)*motion_scale
	lens.fov = lerpf(lens.fov, 67.0 - 17.*shouldering + (3.1 * motion_scale if fast else 0.0), 1.0-exp(-5.0*delta))
