class_name WeatherFX
extends Node3D
## The GPU owns every particle. Only the emission volumes and light uniforms
## move on the CPU, so droplets already in flight stay in world space.
var player: LucasController
var storm: StormController
var _materials: Array[ShaderMaterial] = []
var _indoors := false
var _origin_set := false
var _previous := Vector3.ZERO

func _ready() -> void:
	for system: GPUParticles3D in get_children():
		_materials.append(system.draw_pass_1.material)
		system.process_material.set_shader_parameter("ground_heights",preload("res://assets/act/Landscape/Heights.res"))

func memory_mode(active: bool) -> void:
	$Dust.visible = not active
	$Dust.emitting = not active
	$Gold.visible = active
	$Gold.emitting = active

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	var eye := player.lens.global_position
	var forward := -player.lens.global_basis.z
	var centre := eye + forward * 6.0
	$Rain.global_position = Vector3(centre.x-1.0,eye.y+12.35,centre.z)
	$Spray.global_position = Vector3(centre.x,0,centre.z)
	$Mist.global_position = Vector3(centre.x-2.,eye.y-1.,centre.z)
	$Dust.global_position = eye+forward*2.
	$Gold.global_position = eye+forward*2.
	if not _origin_set or _previous.distance_squared_to(eye)>625.:
		_origin_set = true
		for system in [$Rain,$Spray,$Mist]:
			system.restart()
	_previous = eye
	$Rain.process_material.set_shader_parameter("wind",storm.wind)
	$Paper.process_material.set_shader_parameter("wind",storm.wind)
	var inside := storm.indoor > 0.97
	if inside != _indoors:
		_indoors = inside
		for effect in [$Rain,$Spray,$Mist,$Paper]:
			effect.visible = not _indoors
			effect.emitting = not _indoors
	for mat in _materials:
		mat.set_shader_parameter("beam_origin",player.lamp.global_position)
		mat.set_shader_parameter("beam_dir",-player.lamp.global_basis.z)
		mat.set_shader_parameter("beam_energy",player.lamp.light_energy/player.lamp.power)
		mat.set_shader_parameter("sunlight",storm.flash)
