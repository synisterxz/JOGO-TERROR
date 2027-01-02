class_name HandLight
extends SpotLight3D
## Attachment has its own world transform. No frame-rate dependent Euler lag.
signal sound(cue: String)
signal notice(message: String)
@export_range(30.0, 3600.0) var seconds_per_cell := 1640.0
@export var power := 13.2
var enabled := false
var charge := 1.0
var spares := 3
var indicator := 0.0
var interference := 0.0
var reduced_flashes := false
var _recoil := 0.0
var _dropout := 0.0
var _clock := 0.0
var _brightness := 0.0
var _pulse := 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	top_level = true
	visible = false
	light_energy = 0.0
	_rng.randomize()

func flash() -> void:
	# A separate, self-charging discharge still works with a spent cell.
	# With reduced flashes the click and the creature's response remain.
	if not reduced_flashes:
		_pulse = .223
	_recoil = .874

func toggle() -> void:
	sound.emit("switch")
	indicator = 2.0
	_recoil = 1.0
	if charge <= 0.0:
		notice.emit("empty")
		return
	enabled = not enabled

func replace_cell() -> void:
	indicator = 2.2
	if spares == 0:
		if charge < .12:
			charge = .12
			_dropout = .52
			sound.emit("reload")
			notice.emit("dynamo")
		else:
			notice.emit("no_spare")
		return
	if charge > 0.992:
		notice.emit("full")
		return
	spares -= 1
	charge = 1.0
	_dropout = 0.32
	_recoil = 1.0
	sound.emit("reload")
	notice.emit("reloaded")

func follow(lens: Camera3D, rig: CameraJuice, dt: float, snap := false) -> void:
	_clock += dt
	indicator = maxf(0, indicator-dt)
	_recoil = maxf(0.0, _recoil - dt*5.0)
	_dropout = maxf(0.0, _dropout-dt)
	var m := rig.motion_scale
	var sway := rig.strength * m
	var beat := rig.phase
	var recoil := sin(PI * _recoil) * m
	var offset := Vector3(0.184 + sin(beat)*sway*.022, -0.161 - .036*recoil + cos(2.0*beat)*sway*.018, -0.104)
	var rot := Vector3(.012 + cos(beat*2.)*sway*.013 - .043*recoil, .032 + sin(beat)*sway*.014 + .004*m*sin(_clock*1.67), 0)
	var target := lens.global_basis * Basis.from_euler(rot)
	var aim := global_basis.orthonormalized().get_rotation_quaternion()
	var dest := target.orthonormalized().get_rotation_quaternion()
	var weight := 1.0 if snap or m == 0.0 else 1.0 - exp(-11.5*dt)
	var origin := global_position.lerp(lens.to_global(offset), 1.0 if snap else 1.0 - exp(-29.0*dt))
	global_transform = Transform3D(Basis(aim.slerp(dest,weight)),origin)
	if enabled:
		charge = maxf(0, charge - dt/seconds_per_cell)
		if charge <= 0:
			enabled = false
			_brightness = 0.0
			light_energy = 0.0
			visible = false
			indicator = 3.0
			notice.emit("empty")
			return
		var chance := maxf(interference * interference, .48*(1.-smoothstep(.012,.115,charge)))
		if not reduced_flashes and _dropout <= 0.0 and _rng.randf() < dt*chance*4.6:
			_dropout = _rng.randf_range(.045,.21) + .12*interference
	var target_power := float(enabled and _dropout <= 0.0) * (0.56+.44*smoothstep(.01,.19,charge))
	_brightness = lerpf(_brightness,target_power,1.0-exp(-43.0*dt))
	_pulse = maxf(0.,_pulse-dt)
	light_energy = _brightness * power + (0. if reduced_flashes else smoothstep(0.,.214,_pulse)*power*3.12)
	visible = light_energy > .015

func reaches(point: Vector3) -> bool:
	if not visible or light_energy < 0.6:
		return false
	var d := point-global_position
	if d.length() > spot_range or -global_basis.z.dot(d.normalized()) < cos(deg_to_rad(spot_angle * .74)):
		return false
	var ray := PhysicsRayQueryParameters3D.create(global_position, point, 1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
