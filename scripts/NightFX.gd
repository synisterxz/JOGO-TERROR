class_name NightFX
extends RefCounted
## Static materials are shared by a small pool of local emitters. One-shot
## particles own their short lifecycle and never enter the interaction layer.
const DUST := preload("res://shaders/LanternDust.gdshader")

static func sprite(size:float,kind:int,tint:Color) -> QuadMesh:
	var q := QuadMesh.new()
	var shader := ShaderMaterial.new()
	shader.shader = DUST
	shader.set_shader_parameter("kind",kind)
	shader.set_shader_parameter("tint",tint)
	q.material = shader
	q.size = Vector2.ONE*size
	return q

static func halo(parent:Node3D,offset:Vector3,size:float,tint:Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = "Corona"
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.layers = 4
	n.position = offset
	n.mesh = sprite(size,0,tint)
	n.visibility_range_end = 51.
	n.extra_cull_margin = 1.
	parent.add_child(n)
	return n

static func shower(tint:Color,kind:int,count:int,life:float,width:float) -> GPUParticles3D:
	var m := ParticleProcessMaterial.new()
	m.direction = Vector3.UP
	m.spread = 142.
	m.initial_velocity_min = .11
	m.initial_velocity_max = .51
	m.gravity = Vector3(0,.126,0)
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = .55
	m.angle_min = -180.
	m.angle_max = 180.
	var c := Gradient.new()
	c.offsets = PackedFloat32Array([0.,.12,.55,1.])
	c.colors = PackedColorArray([Color(1,1,1,0.),Color.WHITE,Color.WHITE,Color(1,1,1,0.)])
	var ramp := GradientTexture1D.new()
	ramp.gradient = c
	m.color_ramp = ramp
	var puff := GPUParticles3D.new()
	puff.name = "Dust"
	puff.emitting = false
	puff.visibility_aabb = AABB(Vector3.ONE*-4.,Vector3.ONE*8.)
	puff.draw_pass_1 = sprite(width,kind,tint)
	puff.layers = 4
	puff.amount = count
	puff.lifetime = life
	puff.process_material = m
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	puff.fixed_fps = 30
	return puff

static func burst(parent:Node3D,where:Vector3,fracture:=false,cold:=false) -> void:
	var tint := Color("89e3e8") if cold else Color("ffb262")
	var fx := shower(tint,2 if fracture else 3,76 if fracture else 25,
		1.14 if fracture else .33,.042 if fracture else .049)
	var m:ParticleProcessMaterial = fx.process_material
	m.emission_sphere_radius = .225 if fracture else .017
	m.initial_velocity_min = .81 if fracture else 1.7
	m.initial_velocity_max = 2.09 if fracture else 3.83
	m.gravity = Vector3.UP*(.56 if fracture else -6.28)
	m.damping_min = .84
	m.damping_max = 1.86
	fx.one_shot = true
	fx.explosiveness = .97
	parent.add_child(fx)
	fx.global_position = where
	fx.emitting = true
	# The headless driver does not send a completed GPU fence.
	parent.get_tree().create_timer(fx.lifetime+.28,false).timeout.connect(fx.queue_free)

static func smoke(parent:Node3D,where:Vector3) -> void:
	var cloud := shower(Color(.61,.71,.77,.057),2,15,.76,.188)
	var m:ParticleProcessMaterial = cloud.process_material
	m.direction = Vector3.UP
	m.emission_sphere_radius = .029
	m.spread = 53.
	m.initial_velocity_max = .49
	m.gravity = Vector3(.151,.381,.137)
	cloud.one_shot = true
	cloud.explosiveness = .91
	parent.add_child(cloud)
	cloud.global_position = where
	cloud.emitting = true
	parent.get_tree().create_timer(1.19,false).timeout.connect(cloud.queue_free)
