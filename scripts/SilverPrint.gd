class_name SilverPrint
extends RefCounted
## Projected on the real photographs in the framed meshes. A short exposure
## replaces an optional darkroom visit and leaves a trace in the case file.
const MATERIAL := preload("res://shaders/SilverPrint.gdshader")
const T := PI*.5
const FRAMES := {
	"album":[Vector3(-6.204,2.19,-3.472),T,Vector2(1.126,.72)],
	"album_wall":[Vector3(-2.944,1.894,-5.896),0.,Vector2(.737,.54)],
	"splice_print":[Vector3(-2.399,1.846,-14.248),-T,Vector2(.618,.418)],
	"station_print":[Vector3(1.975,1.866,-15.082),-T,Vector2(.622,.453)]
}
var sheets := {}
var materials := {}
var glow:OmniLight3D
var artwork := ""
var strength := 0.
var exposed := 0.

func install(interior:GroundFloor) -> void:
	for i in FRAMES.size():
		var id:String = FRAMES.keys()[i]
		var info:Array = FRAMES[id]
		var paper := QuadMesh.new()
		var image := MeshInstance3D.new()
		var mat := ShaderMaterial.new()
		mat.shader = MATERIAL
		mat.set_shader_parameter("aspect",info[2].x/info[2].y)
		mat.set_shader_parameter("plate",i)
		mat.set_shader_parameter("phosphor",Color("b2fbe9") if i%2==0 else Color("ffebb9"))
		paper.size = info[2]
		paper.material = mat
		image.mesh = paper
		image.name = "Negative_"+id
		image.position = info[0]
		image.rotation.y = info[1]
		image.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		image.visibility_range_end = 8.
		image.hide()
		interior.add_child(image)
		sheets[id] = image
		materials[id] = mat
	glow = OmniLight3D.new()
	glow.name = "Afterimage"
	glow.light_color = Color("74d6c9")
	glow.light_volumetric_fog_energy = .47
	glow.omni_range = 1.496
	glow.light_energy = 0.
	interior.add_child(glow)

func focused(actor:LucasController,id:String) -> bool:
	if id not in FRAMES or not actor.lamp.enabled or actor.lamp.charge<.032:
		return false
	var point:Vector3 = actor.interactor.get_collision_point()
	var d:Vector3 = actor.lamp.global_position.direction_to(point)
	# Slight tolerance at arm's length for the handheld lamp's parallax.
	return -actor.lamp.global_basis.z.dot(d)>.782

func fade(dt:float) -> void:
	if artwork=="":
		return
	exposed = maxf(exposed-dt,0.)
	if exposed<=0.:
		strength = move_toward(strength,0.,dt*2.49)
	_paint()
	if strength<=0.:
		sheets[artwork].hide()
		artwork = ""

func light(id:String,amount:float) -> void:
	if artwork!=id:
		if artwork!="":
			sheets[artwork].hide()
		artwork = id
		var sheet:MeshInstance3D = sheets[id]
		glow.global_position = sheet.global_position+sheet.global_basis.z*.19
		sheet.show()
	strength = clampf(amount,0.,1.)
	exposed = 1.7 if amount>=1. else .075
	_paint()

func _paint() -> void:
	materials[artwork].set_shader_parameter("revealed",strength)
	glow.light_energy = .598*strength
