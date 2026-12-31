class_name NightLights
extends Node3D
## The safety check, map and real lights share their actual surveyed positions.
## A wall between Lucas and the flame breaks the protection.
const SANCTUARY := preload("res://scenes/Sanctuary.tscn")
const HOLSTER := preload("res://scenes/Holster.tscn")
const MAP := preload("res://assets/act/Landscape/Heights.res")
const DUST := preload("res://scripts/NightFX.gd")
const WARM := Color("ffb354")
const POLES := [
	# Ground anchor X/Z, horizontal direction to the trail, optional cache.
	[7.53,126.4,-1.,-.16,""],[-1.57,94.6,-1.,0.,""],[-5.43,71.7,1.,-.16,""],
	[-16.4,16.92,-1.,-.3,""],[-45.6,42.2,1.,.4,""],[-70.2,26.65,0.,-1.,"west"],
	[-104.6,-60.5,0.,1.,""],[-43.35,-66.5,1.,1.,""],[-75.6,-100.9,-1.,0.,""],
	[-26.6,-132.1,0.,-1.,"north"],[10.8,-83.3,-1.,-.1,""],[4.,-30.7,-1.,.5,""],
	[62.3,-128.7,0.,-1.,""],[99.,-122.1,-.25,1.,"school"],[126.6,-98.,1.,.15,""],
	[99.6,-45.,-.61,-.88,""],[65.7,-36.7,0.,-1.,""],[40.7,-49.,-.7,-1.,""],
	[20.5,10.71,.1,-1.,"east"],[56.4,11.6,.15,1.,""],[64.8,28.2,-.25,-1.,""],
	[119.4,16.9,-.31,-1.,""],[75.4,79.34,0.,-1.,""],[54.8,94.04,0.,-1.,""],
	[94.16,115.,1.,.2,"stop"],[32.4,137.6,-.15,-1.,""],[-40.2,88.2,-.05,1.,""],
	[-69.6,116.2,1.,.5,""],[-106.93,87.4,.6,1.,"chapel"],[-31.6,109.2,-.55,1.,""]
]
const SHELF := Vector3(.801,1.067,-3.948)
var heights:Image
var pools:Array[Vector4] = []
var heads:Array[Node3D] = []
var torch:Array[OmniLight3D] = []
var caches := {}
var cabinet:Node3D
var base_positions := PackedVector3Array()
var moths:Array[GPUParticles3D] = []
var _reserved := {}
var _clock := 0.
var _update := 0.
var _storm:StormController
var _player:LucasController
var _candles:OmniLight3D
var _inside:GPUParticles3D
var _centres := PackedVector3Array()
var _legacy:Array[OmniLight3D] = []
var _death_glow:OmniLight3D

func height(x:float,z:float) -> float:
	var q := Vector2(clampf(x,-150.,150.),clampf(z,-150.,150.))
	var i := Vector2i(q.floor())+Vector2i(156,156)
	var f := q-q.floor()
	var west := heights.get_pixelv(i+Vector2i.DOWN).r
	var east := heights.get_pixelv(i+Vector2i.RIGHT).r
	# Use the same diagonal as the two authored terrain triangles.
	if f.x+f.y<=1.:
		return heights.get_pixelv(i).r*(1.-f.x-f.y)+east*f.x+west*f.y
	return heights.get_pixelv(i+Vector2i.ONE).r*(f.x+f.y-1.)+east*(1.-f.y)+west*(1.-f.x)

func _pool(at:Vector3,radius:float) -> void:
	pools.append(Vector4(at.x,at.y,at.z,radius))
	_centres.append(at)

func install(world:Node3D,storm:StormController,player:LucasController) -> void:
	_storm = storm
	_player = player
	heights = MAP.get_image()
	cabinet = HOLSTER.instantiate()
	world.get_node("HouseInterior").add_child(cabinet)
	cabinet.position = SHELF
	_candles = cabinet.get_node("Shelf/Candle")
	for s:float in [-1.,1.]:
		DUST.halo(cabinet,Vector3(s*.186,.159+.029*s,.084),.32,WARM)
	_inside = DUST.shower(Color(.99,.77,.51,.54),2,29,3.2,.012)
	cabinet.add_child(_inside)
	_inside.position = Vector3(0,.53,.14)
	_inside.emitting = true
	# Do not let the battery-backed pool vanish before the generator sequence.
	for i in 3:
		var fixture:Node3D = world.get_node("Estate/Lamp"+str(i))
		var a := Vector3(0,-.591,.01)
		_pool(fixture.to_global(a),3.7)
		DUST.halo(fixture,a,2.51,WARM)
	for lamp:Node in world.get_node("Roadside/OverheadLights").get_children():
		if lamp is SpotLight3D:
			var p:Vector3 = lamp.global_position+Vector3.UP*.235
			_pool(p,3.72)
			# This glow stays with the glass while the shaft swings in the wind.
			DUST.halo(self,p,2.9,WARM)
			var fill := OmniLight3D.new()
			fill.light_color = WARM
			fill.omni_range = 4.44
			fill.light_volumetric_fog_energy = 2.53
			fill.light_energy = 2.81
			fill.position = p
			add_child(fill)
			_legacy.append(fill)
	for n:Node in world.get_node("Roadside/WaysideLamps").get_children():
		if n is OmniLight3D:
			n.light_energy = 2.96
			n.light_volumetric_fog_energy = 1.64
			DUST.halo(self,n.global_position,1.18,WARM)
			_pool(n.global_position,2.65)
	for j in POLES.size():
		var data:Array = POLES[j]
		var post:Node3D = SANCTUARY.instantiate()
		var anchor := Vector3(data[0],height(data[0],data[1]),data[1])
		post.name = "Refuge%02d"%j
		post.position = anchor
		post.rotation.y = atan2(data[2],data[3])
		base_positions.append(anchor)
		var pouch:Node3D = post.get_node("Cache")
		if str(data[4]).is_empty():
			pouch.free()
		else:
			var action := "cache_"+str(data[4])
			pouch.get_node("cache").set_meta("action",action)
			caches[action] = pouch
		add_child(post)
		var head:Node3D = post.get_node("Cage")
		var glow:OmniLight3D = head.get_node("Wick")
		heads.append(head)
		torch.append(glow)
		DUST.halo(head,Vector3(0,-.468,0),2.28,WARM)
		_pool(glow.global_position,3.49)
	for j in 5:
		var n := DUST.shower(Color("ffcb83"),1,10+j,2.53,.034)
		n.local_coords = true
		n.preprocess = .86
		add_child(n)
		moths.append(n)
	# Cold cinders mark the well even when the moon is behind the clouds.
	var well := DUST.shower(Color(.57,.88,.93,.73),2,45,3.1,.037)
	well.position = Vector3(-22,.95,43)
	well.emitting = true
	add_child(well)
	_death_glow = OmniLight3D.new()
	_death_glow.name = "WellGlow"
	_death_glow.position = Vector3(-22,.75,43)
	_death_glow.light_color = Color("69cfd3")
	_death_glow.omni_range = 3.8
	_death_glow.light_energy = 1.66
	add_child(_death_glow)

func sync(case:ActState) -> void:
	var pistol:Node3D = cabinet.get_node("Pistol")
	pistol.visible = not case.has("pistol")
	InteractionSystem.activate(pistol.get_node("pistol"),pistol.visible)
	for id:String in caches:
		var pouch:Node3D = caches[id]
		pouch.visible = not case.has(id)
		InteractionSystem.activate(pouch.get_node("cache"),pouch.visible)

func shelter(position_at:Vector3) -> int:
	if not visible:
		return -1
	for i in pools.size():
		var p := pools[i]
		if absf(position_at.x-p.x)>p.w or absf(position_at.z-p.z)>p.w:
			continue
		var v := Vector3(p.x-position_at.x,p.y-position_at.y,p.z-position_at.z)
		if v.y<.12 or v.y>5.7 or v.x*v.x+v.z*v.z>p.w*p.w:
			continue
		var a := position_at+Vector3.UP*1.05
		var b := _centres[i]-Vector3.UP*.165
		var ray := PhysicsRayQueryParameters3D.create(a,b,1)
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			return i
	return -1

func _nearest() -> void:
	# Reuse five local swarms over the entire three hundred metre survey.
	var near := []
	var at := _player.global_position
	for i in _centres.size():
		if _centres[i].distance_squared_to(at)<24.*24.:
			near.append(i)
	near.sort_custom(func(i:int,k:int)->bool:
		return _centres[i].distance_squared_to(at)<_centres[k].distance_squared_to(at))
	near.resize(mini(near.size(),moths.size()))
	for k:int in _reserved.keys():
		if not k in near:
			var fx:GPUParticles3D = _reserved[k]
			fx.emitting = false
			fx.hide()
			_reserved.erase(k)
	for i:int in near:
		if i in _reserved:
			continue
		for swarm in moths:
			if swarm.emitting:
				continue
			swarm.global_position = _centres[i]-Vector3.UP*.213
			swarm.show()
			swarm.emitting = true
			swarm.restart()
			_reserved[i] = swarm
			break

func _process(dt:float) -> void:
	if not is_instance_valid(_player):
		return
	_clock += dt
	var quiet := _storm.reduced_flashes
	var t := _clock
	_candles.light_energy = 1.46 if quiet else 1.45+.107*sin(13.*t)+.091*sin(8.4*t)
	_inside.emitting = _player.position.distance_squared_to(cabinet.global_position)<124.
	if not visible:
		return
	_update -= dt
	if _update<=0.:
		_update = .48
		_nearest()
	var p := _player.global_position
	for i in heads.size():
		if p.distance_squared_to(base_positions[i])>46.*46.:
			continue
		var phase := t+i*1.723
		heads[i].rotation.x = sin(phase*2.41)*.134*_storm.wind
		heads[i].rotation.z = sin(phase*1.83)*.179*_storm.wind
		torch[i].light_energy = 3.82 if quiet else 3.71+.18*sin(phase*9.17)+.22*cos(phase*3.2)
	for lamp in _legacy:
		lamp.light_energy = 2.81+_storm.supply*.92
	_death_glow.light_energy = 1.66+.25*cos(t*2.24)
