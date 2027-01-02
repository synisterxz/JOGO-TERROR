class_name TorchHand
extends RefCounted
## The cone remains independent. The wrist eases out of the way as Lucas
## brings up his pistol or opens the notebook, including on a restored save.
const MODEL := preload("res://scenes/Torch.tscn")
var hand := LucasHands.new()
var tool:Node3D
var click:Node3D
var actor:LucasController
var lamp:OmniLight3D
var lift := 0.
var _reach := 1.
var _spring := 0.
var _clock := 0.
var _ray := PhysicsRayQueryParameters3D.new()

func attach(player:LucasController) -> void:
	actor = player
	tool = MODEL.instantiate()
	player.lens.add_child(tool)
	tool.hide()
	hand.mount(tool.get_node("Lantern"))
	click = tool.get_node("Button")
	for mesh:MeshInstance3D in tool.find_children("*","MeshInstance3D",true,false):
		mesh.layers = LucasHands.LAYER
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.ignore_occlusion_culling = true
	_ray.collision_mask = 1
	_ray.hit_from_inside = true
	lamp = OmniLight3D.new()
	lamp.light_cull_mask = LucasHands.LAYER
	lamp.light_volumetric_fog_energy = 0.
	lamp.light_color = Color("fff2cf")
	lamp.position = Vector3(-.127,.204,.096)
	lamp.omni_range = .69
	tool.add_child(lamp)
	player.lamp.sound.connect(_toggle)

func _toggle(cue:String) -> void:
	if cue=="switch":
		_spring = 1.

func tick(dt:float,available:bool,free_hand:bool,inside:bool) -> void:
	if not available:
		lift = 0.
		tool.hide()
		return
	var light := actor.lamp
	var rig := actor.rig
	var lens := actor.lens
	var carry := free_hand and (light.enabled or _spring>.35)
	lift = move_toward(lift,float(carry),dt*(4.2 if carry else 7.8))
	_spring = move_toward(_spring,0.,dt*3.1)
	tool.visible = lift>.015
	if not tool.visible:
		return
	_clock += dt
	var raise := smoothstep(0.,1.,lift)
	var walk := rig.motion_scale*rig.strength
	var phase := rig.phase
	var press := smoothstep(.08,.64,_spring)
	hand.bend(press)
	hand.weather(dt,inside)
	click.position.y = .019-press*.0021
	click.position.z = -.038-.004*press
	lamp.light_energy = .13+minf(.17,light.light_energy*.012)
	var offset := Vector3(.142,-.139,-.347)
	offset += Vector3(.024,-.198,.044)*(1.-raise)
	offset += Vector3(.012*sin(phase),.006*cos(phase*2.),.004*sin(phase))*walk
	offset.y += (.0029*sin(_clock*1.89)-.011*press)*rig.motion_scale
	var lag := (lens.global_basis.inverse()*light.global_basis).get_euler().limit_length(.17)
	var tilt := Vector3(.047,.244,.382)+lag*.68
	tilt.x -= .41*(1.-raise)+.09*walk*float(actor.sprinting)
	tilt.z += .037*sin(phase)*walk
	_ray.from = lens.global_position
	_ray.to = lens.to_global(offset+Basis.from_euler(tilt)*Vector3(.013,-.008,-.166))
	var result := actor.get_world_3d().direct_space_state.intersect_ray(_ray)
	var safe := 1.
	if not result.is_empty():
		safe = clampf(_ray.from.distance_to(result.position)/_ray.from.distance_to(_ray.to)*.88,.28,1.)
	_reach = minf(safe,move_toward(_reach,1.,dt*3.8))
	tool.rotation = tilt
	tool.position = offset*_reach
	tool.scale = Vector3.ONE*_reach
