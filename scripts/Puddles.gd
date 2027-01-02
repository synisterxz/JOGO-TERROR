class_name RainPools
extends Node3D
## One horizontal mirror per elevation. A mirror only renders while a
## corresponding patch is visible. Reflection layer 4 excludes ground and water.
const BOUNDS := preload("res://scripts/ReflectorBounds.gd")
const SHADER := preload("res://shaders/rain_puddle.gdshader")
const NORMAL := preload("res://assets/materials/glass_normal.png")
const ROAD := [
	[-5.59,17.58,1.43,1.481,-.231],[-3.35,15.41,.961,1.849,.25],
	[-3.07,12.91,.67,.58,.33],[-4.24,18.14,.45,.49,.11],
	[-4.22,20.41,.86,1.52,-.25],[-5.68,22.87,.97,1.37,.22],
	[-3.49,24.17,1.07,.68,-.26],[-4.17,26.11,1.86,1.36,-.53],
	[-4.99,28.48,.61,1.16,.16],[-3.1,30.84,1.3,1.63,-.15],
	[-4.69,31.9,.52,.81,-.46],[-2.15,33.34,.56,1.06,.78],
	[-3.37,34.52,.69,.69,-.01],[-3.94,37.42,.95,1.4,-.52],
	[5.36,132.1,.98,1.82,.25],[6.76,130.8,.75,1.69,-.34],[3.64,127.2,1.1,.97,-.6],
	[-.45,112.5,1.88,1.29,-.14],[-4.21,98.3,.72,1.61,-.41],[-3.55,89.1,.91,1.12,.48],
	[-3.66,76.85,1.48,2.24,.23],[-1.72,65.67,1.85,.81,.18],[-1.13,52.,1.69,1.33,-.3],
	[80.86,11.34,1.2,.71,.2],[85.18,11.44,1.19,.55,.14],[-20.18,44.27,.64,.95,.16]
]
const DECK := [
	[-1.59,2.75,.74,.316,-.15],[.32,2.39,.58,.37,-.14],
	[2.29,2.52,.91,.43,.08],[-4.71,2.36,.71,.38,.13],[4.68,2.83,.64,.25,.21]
]
const HEIGHTS := [0.014,1.572]
var planar := true
var _lenses: Array[Camera3D] = []
var _views: Array[SubViewport] = []
var _materials: Array[ShaderMaterial] = []
var _clock := 0.0
var _hits := PackedVector4Array([Vector4.ZERO,Vector4.ZERO,Vector4.ZERO,Vector4.ZERO])
var _index := 0
var _source: Camera3D
var _patches := [[],[]]

func setup(lens: Camera3D) -> void:
	_source = lens
	for i in 2:
		var view := get_child(i) as SubViewport
		var camera := view.get_node("Mirror") as Camera3D
		view.world_3d = get_viewport().world_3d
		camera.current = true
		camera.environment = get_parent().get_node("Atmosphere/WorldEnvironment").environment.duplicate()
		var env := camera.environment
		env.glow_enabled = false
		env.volumetric_fog_enabled = false
		env.ssao_enabled = false
		env.ssil_enabled = false
		env.fog_density = .024
		env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		env.tonemap_exposure = 1.0
		_views.append(view)
		_lenses.append(camera)
		var material := ShaderMaterial.new()
		material.shader = SHADER
		material.set_shader_parameter("surface_normal",NORMAL)
		material.set_shader_parameter("reflected",view.get_texture())
		material.set_shader_parameter("wetness",1.0 if i==0 else .32)
		_materials.append(material)
		for patch in [ROAD,DECK][i]:
			var tile := MeshInstance3D.new()
			var plane := PlaneMesh.new()
			plane.size = Vector2(patch[2],patch[3])*2.0
			tile.mesh = plane
			tile.material_override = material
			tile.layers = 2
			tile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			tile.position = Vector3(patch[0],HEIGHTS[i],patch[1])
			tile.rotation.y = patch[4]
			tile.name = "Pool%02d" % get_child_count()
			add_child(tile)
			_patches[i].append([tile.position,tile.basis.x*patch[2],tile.basis.z*patch[3]])

func set_detail(pixels:float) -> void:
	for view in _views:
		view.mesh_lod_threshold = pixels

func contains(p: Vector3) -> bool:
	for i in 2:
		if absf(p.y - HEIGHTS[i]) > .13:
			continue
		for a in [ROAD,DECK][i]:
			var v := Vector2(p.x-a[0],p.z-a[1]).rotated(a[4])
			if (v/Vector2(a[2],a[3])).length_squared() < .77:
				return true
	return false

func ripple(p: Vector3, weight: float) -> void:
	_hits[_index] = Vector4(p.x,p.z,_clock,weight)
	_index = (_index + 1) % 4

func _seen(i:int,planes:Array[Plane],eye:Vector3) -> bool:
	if not planar or not is_visible_in_tree() or eye.z<-.36 or eye.y<HEIGHTS[i]:
		return false
	for quad:Array in _patches[i]:
		if eye.distance_squared_to(quad[0])<=735. and BOUNDS.overlaps(planes,quad[0],quad[1],quad[2]):
			return true
	return false

func _process(dt: float) -> void:
	if not is_instance_valid(_source):
		return
	_clock += dt
	var camera := get_viewport().get_camera_3d()
	if not is_instance_valid(camera):
		camera = _source
	var tr := camera.get_camera_transform()
	var planes:Array[Plane] = []
	if planar and is_visible_in_tree() and tr.origin.z>=-.36:
		planes = camera.get_frustum()
	var flip := Vector3(1,-1,1)
	var wh := get_viewport().get_visible_rect().size
	var dims := Vector2i(512,clampi(roundi(512.0*wh.y/maxf(wh.x,1)),144,768))
	for i in 2:
		var live := not planes.is_empty() and _seen(i,planes,tr.origin)
		_materials[i].set_shader_parameter("clock",_clock)
		_materials[i].set_shader_parameter("impacts",_hits)
		_materials[i].set_shader_parameter("mirror_live",live)
		if not live:
			_views[i].render_target_update_mode = SubViewport.UPDATE_DISABLED
			continue
		if _views[i].size != dims:
			_views[i].size = dims
		var eye: Vector3 = tr.origin * flip + Vector3.UP*(2.0*HEIGHTS[i])
		var reflected := Basis(tr.basis.x*flip, -tr.basis.y*flip, tr.basis.z*flip)
		_lenses[i].fov = camera.fov
		_lenses[i].global_transform = Transform3D(reflected,eye)
		_views[i].render_target_update_mode = SubViewport.UPDATE_ONCE

func _exit_tree() -> void:
	for material in _materials:
		material.set_shader_parameter("reflected",null)
