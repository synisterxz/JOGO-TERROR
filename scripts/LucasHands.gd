class_name LucasHands
extends RefCounted
## Finger deformation and material binding are shared by the three near-field props.
const PIGMENT := preload("res://shaders/Lucas.gdshader")
const LAYER := 64
var flexors:Array[MeshInstance3D] = []
var skin:ShaderMaterial
var amount := 0.
var _damp := .61

func mount(model:Node3D) -> void:
	var finishes := {}
	for mesh:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var part:int = {"Dermis":0,"Keratin":1,"Snap":2}.get(String(mesh.name),3)
		if part not in finishes:
			var mat := ShaderMaterial.new()
			mat.shader = PIGMENT
			mat.set_shader_parameter("part",part)
			finishes[part] = mat
		mesh.material_override = finishes[part]
		mesh.layers = LAYER
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.ignore_occlusion_culling = true
		if mesh.get_blend_shape_count()>0:
			flexors.append(mesh)
	skin = finishes[0]
	skin.set_shader_parameter("damp",_damp)

func bend(value:float) -> void:
	amount = clampf(value,0.,1.)
	for mesh in flexors:
		mesh.set_blend_shape_value(0,amount)

func weather(dt:float,inside:bool) -> void:
	_damp = move_toward(_damp,.18 if inside else .93,dt*(.021 if inside else .09))
	skin.set_shader_parameter("damp",_damp)
