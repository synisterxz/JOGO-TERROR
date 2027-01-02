class_name HunterPose
extends RefCounted
## Procedural rig. Knees and wrists solve a two-link triangle in the
## animal's local sagittal plane. Stance contacts stay in world space.
const LOCK := preload("res://scenes/Lock.tscn")
const TALL := preload("res://scenes/Watchman.tscn")
const EAR := preload("res://scenes/Listener.tscn")
const LOW := preload("res://scenes/Hound.tscn")
const U := Vector3.UP
const F := Vector3.BACK
var actor:CharacterBody3D
var skin:Node3D
var beast := false
var listening := false
var iron := false
var keys:Node3D
var searching := false
var _disc:Node3D
var _bells:Array[Node3D] = []
var chest:Node3D
var skull:Node3D
var jaw:Node3D
var tail:Node3D
var _arms:Array[Node3D] = []
var _wrists:Array[Node3D] = []
var legs:Array[Dictionary] = []
var phase := .018
var age := .0
var run := .0
var _p := Vector3.ZERO
var _height := .0
var _reach := .0
var _stride := .0
var _direction := Vector3.ZERO
var _blink:OmniLight3D

func attach(holder:CharacterBody3D,hound:bool,listener:=false) -> void:
	actor = holder
	beast = hound
	listening = listener
	iron = holder.has_meta("lock")
	skin = (LOCK if iron else (EAR if listener else (LOW if beast else TALL))).instantiate()
	actor.add_child(skin)
	chest = skin.get_node("Chest")
	skull = chest.get_node("Skull")
	jaw = skull.get_node("Jaw")
	if iron:
		keys = chest.get_node("Sleeve-1/Reach/Keys")
	_height = chest.position.y
	_stride = .764 if beast else .927
	_reach = .212 if beast else .317
	if listening:
		_disc = skull.get_node("Rose")
	if beast:
		tail = chest.get_node("Tail")
	for s:int in [-1,1]:
		var tag := str(s)
		if not beast:
			var arm:Node3D = chest.get_node("Sleeve"+tag)
			_arms.append(arm)
			_wrists.append(arm.get_node("Reach"))
			if listening:
				_bells.append(arm.get_node("Reach/Bell"))
		for hip_name:String in (["Hip","Hock"] if beast else ["Hip"]):
			var hip:Node3D = skin.get_node(hip_name+tag)
			var shin:Node3D = hip.get_node("Shin")
			var foot:Node3D = shin.get_node("Foot")
			var knee := -1. if beast and hip_name=="Hip" else 1.
			legs.append({"hip":hip,"shin":shin,"foot":foot,"origin":hip.position,
				"a":-shin.position.y,"b":-foot.position.y,"bend":knee,
				"offset":PI if (s<0)!=(hip_name=="Hock") else 0.,
				"contact":Vector3.ZERO,"was_up":false,"placed":false})
	_p = holder.global_position
	_blink = OmniLight3D.new()
	_blink.light_color = Color("69c6da") if hound else Color("ffa258")
	if listening:
		_blink.light_color = Color("ff4924")
	if iron:
		_blink.light_color = Color("ff8f47")
	_blink.light_energy = .141 if beast else .086
	_blink.light_volumetric_fog_energy = .61
	_blink.position = Vector3(0,.107,.57 if beast else .36)
	_blink.omni_range = 1.12
	skull.add_child(_blink)
	# A diffuse back light separates the wet outline from unlit tree trunks.
	var rim := OmniLight3D.new()
	rim.name = "Edge"
	rim.position = Vector3(.448,.71 if beast else .944,-.322)
	rim.light_color = Color("7193b6")
	rim.light_energy = .74 if beast else .49
	if listening:
		rim.light_color = Color("8eb4cd")
		rim.light_energy = 1.61
		rim.position = Vector3(-.474,1.67,-.381)
	if iron:
		rim.position = Vector3(.302,.993,-.516)
		rim.light_color = Color("99bac7")
		rim.light_energy = 1.271
	rim.light_volumetric_fog_energy = .84
	rim.omni_range = 2.75
	chest.add_child(rim)
	if iron:
		_box(skull,Vector3(0,.066,.036),Vector3(.386,.38,.399),true)
	elif listening:
		_box(_disc,Vector3(0,0,.061),Vector3(.286,.296,.099),true)
		_box(skull,Vector3(0,-.094,.064),Vector3(.293,.185,.23))
	else:
		_box(skull,Vector3(0,-.021,.24) if hound else Vector3(0,.02,.11),
			Vector3(.373,.415,.61) if hound else Vector3(.34,.463,.393),true)
	_box(chest,Vector3(0,.015,-.052) if hound else Vector3(0,.434,.047),
		Vector3(.489,.598,1.244) if hound else Vector3(.523,.872,.38))
	if not hound:
		_box(chest,Vector3(0,-.41,0),Vector3(.473,.864,.37))
		for a:Node3D in _arms:
			_box(a,Vector3(0,-.207,.0),Vector3(.191,.598,.191))
	else:
		for leg in legs:
			_box(leg.hip,Vector3(0,-.167,0),Vector3(.193,.433,.19))

func _box(parent:Node3D,point:Vector3,size:Vector3,mask:=false) -> void:
	var area := Area3D.new()
	area.collision_layer = 8
	area.collision_mask = 0
	area.monitoring = false
	area.monitorable = false
	area.name = "Porcelain" if mask else "Coat"
	area.set_meta("hunter",actor)
	area.set_meta("mask",mask)
	area.position = point
	var shape := BoxShape3D.new()
	shape.size = size
	var volume := CollisionShape3D.new()
	volume.shape = shape
	area.add_child(volume)
	parent.add_child(area)

func disengage() -> void:
	for hit:Area3D in skin.find_children("*","Area3D",true,false):
		hit.collision_layer = 0

func aim_at() -> Vector3:
	if listening:
		return _disc.to_global(F*.091)
	return skull.to_global(Vector3(0,0,.265 if beast else .15))

func _height_at(point:Vector3) -> float:
	var space := actor.get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(point+U*.47,point-U*.51,1)
	var hit := space.intersect_ray(ray)
	return actor.global_position.y if hit.is_empty() or hit.normal.y<.54 else hit.position.y

func _plant(leg:Dictionary,cycle:float,bounce:float) -> void:
	var hip:Node3D = leg.hip
	var shin:Node3D = leg.shin
	var foot:Node3D = leg.foot
	var home:Vector3 = leg.origin
	var zero := Vector3(home.x,0,home.z)
	var raised := cycle<PI and run>.07
	var stride := _reach*run
	var target := actor.to_global(zero)
	var floor_offset := .063 if beast else .079
	var t := smoothstep(0.,PI,cycle)
	var lead := _direction*stride
	if not leg.placed or (not raised and leg.was_up) or leg.contact.distance_to(target)>.67:
		var next := target+lead if raised or leg.was_up else target
		next.y = _height_at(next)+floor_offset
		leg.contact = next
		leg.placed = true
	var place:Vector3 = leg.contact
	if raised:
		var tip := target+lead
		tip.y = _height_at(tip)+floor_offset
		place = place.lerp(tip,t)+U*maxf(0.,sin(cycle))*(.173 if beast else .137)*run
	elif run<.15:
		target.y = _height_at(target)+floor_offset
		place = target
		leg.contact = target
	leg.was_up = raised
	var local := actor.to_local(place)
	var down := clampf(home.y+bounce-local.y,.416,1.16)
	var z := clampf(local.z-home.z,-.39,.39)
	var x := clampf(local.x-home.x,-.17,.17)
	var a:float = leg.a
	var b:float = leg.b
	var dist := clampf(Vector3(x,down,z).length(),.233,a+b-.003)
	var lift := acos(clampf((a*a+dist*dist-b*b)/(2.*a*dist),-1.,1.))
	var flex := PI-acos(clampf((a*a+b*b-dist*dist)/(2.*a*b),-1.,1.))
	var upper := atan2(-z,Vector2(x,down).length())-float(leg.bend)*lift
	hip.position = home+U*bounce
	hip.rotation = Vector3(upper,0,atan2(x,down))
	shin.rotation.x = flex*float(leg.bend)
	foot.rotation.x = -upper-shin.rotation.x+(sin(cycle)*.31 if raised else 0.)
	foot.rotation.z = -hip.rotation.z

func tick(dt:float,wind:float,strike:float,stagger:float,fix:float,dying:float,look:float) -> bool:
	age += dt
	var shift := actor.global_position-_p
	_p = actor.global_position
	shift.y = 0
	var travelled := minf(.147,shift.length())
	if travelled>.001:
		_direction = shift.normalized()
	var before := floori(phase/PI)
	var gait := smoothstep(.058,1.4,travelled/maxf(.0001,dt))
	run = lerpf(run,gait,1.-exp(-dt*13.6))
	phase += travelled*PI/_stride
	var beat := sin(phase)
	var breathing := sin(age*3.07)*.011
	var jerk := sin(age*14.3)*.032*fix
	var bob := -absf(cos(phase))*.059*run+breathing-.069*wind-.048*stagger
	var attacked := sin(strike*PI)
	var low := minf(1.,dying*1.48)
	chest.position.y = _height+bob-(.44 if beast else .68)*low
	chest.position.z = -.079*wind+attacked*.137-.136*stagger
	chest.rotation = Vector3((.077 if beast else .042)*run+.165*wind+.153*attacked-.341*stagger-.66*low,
		beat*run*.083+attacked*.109,beat*run*.055+stagger*.109+.57*low)
	skull.rotation = Vector3(clampf(-look,-.41,.46)-chest.rotation.x*.7+jerk-.124*wind-.261*stagger,
		sin(age*1.97)*.061-beat*run*.113, (.201 if not beast else .078)*sin(age*.841+.15)+jerk+fix*.29-.28*stagger)
	jaw.rotation.x = .061+.061*sin(age*4.03)+.263*wind+.432*attacked+.231*stagger+.072*fix
	_blink.light_energy = (.122+.117*wind+.093*attacked)*(1.-low)
	if beast:
		tail.rotation = Vector3(-.14-.163*run+.135*cos(phase),.251*sin(age*3.17)+beat*.085,0.)
	else:
		for j in 2:
			var side := -1. if j==0 else 1.
			var swing := side*beat*run
			_arms[j].rotation = Vector3(-.079+swing*.35-.86*wind-1.95*attacked+.185*stagger,
				-side*attacked*.121,side*(.253+.061*sin(age*2.9)+.361*wind+.131*attacked))
			_wrists[j].rotation.x = -.159-.37*wind-.61*attacked-.123*swing
	if iron:
		# Only the guarded right arm strikes. The left supports the keys,
		# hanging down even when the shoulder rises for the wind-up.
		chest.rotation.x += .073+.212*wind+.711*stagger
		chest.rotation.y += -.39*wind+.49*attacked
		chest.position.y -= .243*stagger
		chest.position.z += .149*stagger
		skull.rotation.x += .131*stagger-.04
		skull.rotation.y += .26*wind+.066*sin(age*2.4)
		skull.rotation.z += -.147+.176*sin(age*.91)+.308*stagger
		_blink.light_energy = (.161+.27*wind+.046*sin(age*3.73))*(1.-.922*stagger)
		jaw.rotation.x = .046+.041*sin(age*5.26)+.48*wind+.19*attacked+.23*stagger
		_arms[0].rotation = Vector3(-.28-.17*beat*run+.24*wind-.26*attacked-.27*stagger,0.,-.177-.061*wind)
		_wrists[0].rotation.x = -.238+.19*beat*run-.35*wind
		_arms[1].rotation = Vector3(-.154+.311*beat*run-1.47*wind-1.64*attacked-.32*stagger,
			.174-.27*attacked,.133+.986*wind+.199*attacked+.084*stagger)
		_wrists[1].rotation.x = -.203-.861*wind-.181*run-.33*attacked
		keys.rotation.x = -chest.rotation.x-_arms[0].rotation.x-_wrists[0].rotation.x+run*.55*sin(phase+.89)+.14*sin(age*3.1)
		keys.rotation.z = .188+.098*sin(age*2.54)+.22*run*cos(phase)
	elif listening:
		# Tilt one listening horn toward the noise between steps. The weight
		# under each wrist swings against its accelerating forearm.
		var tilt := .36*sin(age*1.55)+.26*sin(age*.51)
		var reach := .57+.33*sin(age*1.94)
		skull.rotation.z += tilt*(1.-wind)
		skull.rotation.y += .38*sin(age*2.9) if searching else .11*cos(age*2.65)
		_disc.rotation.z = sin(age*1.86)*.22+wind*2.77+attacked*.46+stagger*1.09
		jaw.rotation.x += .1*sin(age*6.)+.25*wind
		_blink.light_energy *= 2.1+wind
		for j in 2:
			var raised := reach if j==0 else (1.-reach)*.54
			_arms[j].rotation.x -= .25*raised
			_wrists[j].rotation.x -= raised*1.46*(1.-attacked)
			_bells[j].rotation.x = -_arms[j].rotation.x-_wrists[j].rotation.x+.29*sin(age*7.+j)+beat*run*.38
			_bells[j].rotation.z = -.72*_arms[j].rotation.z+.18*cos(age*4.1+j)
	for leg in legs:
		_plant(leg,fmod(phase+leg.offset,TAU),bob)
	if dying>0.:
		skin.position.y = -1.336*smoothstep(.25,1.,dying)
	return before!=floori(phase/PI) and run>.37
