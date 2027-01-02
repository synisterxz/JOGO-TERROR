class_name BathroomMirror
extends Node3D
## X-plane reflection. The mirror camera, proxy and presence share the level's
## World3D. Only layer 6 is exclusive to the reflection. The sink and the wall
## directly behind the camera are on layer 5 and cannot feed back into it.
const BOUNDS := preload("res://scripts/ReflectorBounds.gd")
const COATING = preload("res://shaders/mirror_dirty.gdshader")
@onready var glass: MeshInstance3D = $Glass
@onready var projection: SubViewport = $Reflection
@onready var lens: Camera3D = $Reflection/Lens
@onready var proxy: Node3D = $"../ReflectedLucas"
@onready var shadow: Node3D = $"../Presence"
@onready var eyes: Node3D = $"../GlassEyes"
var material: ShaderMaterial
var source: Camera3D
var player: LucasController
var enabled := false
var apparition := false
var live := false

func _ready() -> void:
	material = ShaderMaterial.new()
	material.shader = COATING
	material.set_shader_parameter("grime",preload("res://assets/materials/soil_albedo.png"))
	material.set_shader_parameter("stained_glass",preload("res://assets/materials/glass_normal.png"))
	glass.material_override = material
	projection.world_3d = get_viewport().world_3d
	lens.current = true
	material.set_shader_parameter("reflected",projection.get_texture())
	shadow.hide()
	eyes.hide()
	proxy.hide()
	for part in proxy.find_children("*","GeometryInstance3D",true,false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func bind(actor: LucasController, env: Environment) -> void:
	player = actor
	source = player.lens
	lens.environment = env.duplicate()
	var e := lens.environment
	e.ssil_enabled = false
	e.ssao_enabled = false
	e.glow_enabled = false
	e.volumetric_fog_enabled = false
	e.ambient_light_energy = .48
	e.fog_enabled = false
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.tonemap_exposure = 1.06

func facing() -> float:
	if not is_instance_valid(source):
		return -1.0
	return -source.global_basis.z.dot(source.global_position.direction_to(global_position))

func can_witness() -> bool:
	if not enabled or not is_instance_valid(player):
		return false
	var p := source.global_position
	var dx := global_position.x-p.x
	return absf(global_position.y-p.y)<1.34 and dx>.54 and dx<3.29 and absf(p.z-global_position.z)<.947 and facing()>.918 and absf(source.global_basis.z.x)>.82

func appear(show_shadow: bool) -> void:
	apparition = show_shadow
	if show_shadow:
		var p := player.global_position
		shadow.global_position = Vector3(maxf(2.63,p.x-1.06),global_position.y-1.828,p.z+.018)
		eyes.global_position = shadow.global_position + Vector3(.013,2.16,.134)
		eyes.rotation.y = PI*.5
	shadow.visible = show_shadow
	eyes.visible = show_shadow

func _process(_delta: float) -> void:
	if not is_instance_valid(source):
		return
	var eye := source.global_position
	var proximity := global_position.distance_squared_to(eye)
	var render := enabled and absf(eye.y-global_position.y)<1.54 and eye.x>1.54 and eye.x<global_position.x and proximity<28.0 and facing()>.02
	if render:
		var box := glass.get_aabb()
		var tr_glass := glass.global_transform
		render = BOUNDS.overlaps(source.get_frustum(),tr_glass*box.get_center(),
			tr_glass.basis.x*box.size.x*.5,tr_glass.basis.y*box.size.y*.5)
	if render!=live:
		material.set_shader_parameter("live",render)
		live = render
		proxy.visible = live
	if not live:
		projection.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	var wh := get_viewport().get_visible_rect().size
	var width := 960 if GameOptions.values.reflections else 448
	var dims := Vector2i(width,clampi(roundi(width*wh.y/maxf(wh.x,1.)),190,1200))
	if projection.size!=dims:
		projection.size = dims
	var tr := source.global_transform
	var flip := Vector3(-1,1,1)
	var reflected := Basis(-tr.basis.x*flip,tr.basis.y*flip,tr.basis.z*flip)
	lens.global_transform = Transform3D(reflected,eye*flip+Vector3.RIGHT*2.*global_position.x)
	lens.fov = source.fov
	proxy.global_position = player.global_position - Vector3.UP*.53*player.crouch
	proxy.rotation.y = player.rotation.y+PI
	projection.render_target_update_mode = SubViewport.UPDATE_ONCE

func _exit_tree() -> void:
	if material:
		material.set_shader_parameter("reflected",null)
