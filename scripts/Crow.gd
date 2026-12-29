class_name StormCrow
extends Node3D
## Rig faces -Z. Wings unfold about the shoulder joints and the primary
## feathers trail behind the arm. All birds in a roost respond to one alarm.
signal alarm(group_id: int)

@export var flock := 0
@export var flight_heading := Vector3(0.6,0,-1)
@export var watch_radius := 5.8

@onready var head: Node3D = $Head
@onready var wings: Array[Node3D] = [$Left, $Right]
var player: LucasController
var audio: EstateAudio
var airborne := false
var alerted := false
var _time := 0.0
var _delay := 0.0
var _phase := 0.0
var _takeoff_yaw := 0.0
var _look := 0.0
var _caw := 0.0
var _target_yaw := 0.0
var _perch := Vector3.ZERO

func _ready() -> void:
	_perch = global_position
	_phase = randf_range(0,TAU)
	_takeoff_yaw = rotation.y
	_target_yaw = atan2(-flight_heading.x,-flight_heading.z)
	var feathers := _wing()
	for i in 2:
		var fan := MeshInstance3D.new()
		fan.mesh = feathers
		fan.layers = 9
		fan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		wings[i].add_child(fan)
		wings[i].scale.x = -1.0 if i == 0 else 1.0
	_pose(0,0)

func _wing() -> ArrayMesh:
	var b := SurfaceTool.new()
	b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var plumage := StandardMaterial3D.new()
	plumage.cull_mode = BaseMaterial3D.CULL_DISABLED
	plumage.vertex_color_use_as_albedo = true
	plumage.roughness = 0.56
	plumage.metallic = 0.17
	b.set_material(plumage)
	for i in 13:
		var u := float(i) / 12.0
		var root := Vector3(0.25*u,0,-.069+0.017*u)
		var tip := Vector3(.064 + .458*u,.039*sin(PI*u)-.021, .18 - .18*pow(u,2.6))
		var along := tip-root
		var half := Vector3(along.z,0,-along.x).normalized() * lerpf(.037,.021,u)
		var mid := root + .69*along + Vector3.UP*.012
		var vertices := [root-half,root+half,mid+half,tip,mid-half]
		for idx in [0,1,2,0,2,4,4,2,3]:
			b.set_color(Color(.009,.013,.021).lightened(.003*float(i%3)))
			b.set_normal(Vector3.UP)
			b.add_vertex(vertices[idx])
	return b.commit()

func _pose(open: float, wave: float) -> void:
	for i in 2:
		var mirror := -1.0 if i==0 else 1.0
		wings[i].rotation = Vector3(-0.1*open, mirror * lerpf(-1.26,0.04,open), mirror*lerpf(-0.38,wave*.89,open))
		wings[i].scale = Vector3(mirror*lerpf(.53,1.0,open),1,lerpf(.47,1.0,open))

func flee(delay: float) -> void:
	if alerted:
		return
	alerted = true
	_delay = delay
	_caw = randf_range(.13,.62)

func _physics_process(dt: float) -> void:
	if not is_instance_valid(player):
		return
	if not alerted:
		_look += dt
		head.rotation.y = .44*sin(.89*_look+_phase) + .2*tanh(sin(_look*2.89)*11.0)
		if player.global_position.distance_to(_perch) <= watch_radius or player.lamp.reaches(_perch + Vector3.UP * .24):
			alarm.emit(flock)
		return
	if _delay > 0:
		_delay -= dt
		return
	if not airborne:
		airborne = true
		audio.at("wing",global_position,-6.5,"SFX",21,1.15,.13)
	_time += dt
	if _time >= _caw:
		audio.at("crow_caw",global_position,-1.5,"SFX",48,1.0,.13,5.2)
		_caw += randf_range(2.2,4.1)
	var beat := _time*(27.9 + _phase*.44)
	var lift := smoothstep(0,.19,_time)
	var glide := .67 + .33*cos(_time*2.41+_phase)
	_pose(lift,cos(beat)*glide)
	var yaw := _target_yaw+.25*sin(_time*1.3+_phase)
	rotation.y = lerp_angle(_takeoff_yaw,yaw,smoothstep(0,.38,_time))
	rotation.x = .23 + .42*exp(-_time*2.1) + sin(beat)*.04
	rotation.z = -.25*cos(_time*1.3+_phase)
	head.rotation.y = lerp_angle(head.rotation.y,0,dt*6)
	var up := 2.45+2.43*exp(-_time*2.8)+.49*sin(beat)
	var travel := Vector3(-sin(yaw),0,-cos(yaw)) * (1.2+6.3*smoothstep(0,1.52,_time))
	global_position += (travel + Vector3.UP*up)*dt
	if _time >= 9:
		hide()
		set_physics_process(false)
