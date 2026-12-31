class_name LucasController
extends CharacterBody3D
signal used(target: String)
signal stepped(point: Vector3, running: bool, quiet: bool)
signal focus_changed(target: String)
signal notice(key: String)
signal equipment_sound(key: String)

@export var walk_speed := 2.48
@export var sprint_speed := 4.85
@export var crouch_speed := 1.22
@export var sensitivity := 0.002
@onready var rig: CameraJuice = $CameraJuice
@onready var lens: Camera3D = $CameraJuice/Camera3D
@onready var lamp: HandLight = $Flashlight
@onready var collider: CollisionShape3D = $Collider
@onready var interactor: RayCast3D = $CameraJuice/Camera3D/InteractionSystem
var holding := false
var strain := 0.
var enabled := true
var stamina := 1.0
var exhausted := false
var exertion := 0.0
var crouch := 0.0
var sprinting := false
var focus := ""
var target_yaw := -0.005
var target_pitch := 0.064
var lean := Vector3.ZERO
var threat := 0.0
var _rest := 0.0
var _was_down := false
var _capsule: CapsuleShape3D
var _use := false
var _look_accum := Vector2.ZERO

func _ready() -> void:
	_capsule = collider.shape.duplicate() as CapsuleShape3D
	collider.shape = _capsule
	rig.contact.connect(_step)
	lamp.sound.connect(equipment_sound.emit)
	lamp.notice.connect(notice.emit)
	rotation.y = target_yaw
	rig.pitch = target_pitch
	rig.animate(0,0,0,false,0,0,0,Vector3.ZERO)
	lamp.follow(lens,rig,0.0,true)

func _unhandled_input(event: InputEvent) -> void:
	if not enabled or get_tree().paused:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look_accum += event.screen_relative
	elif event.is_action_pressed("flashlight"):
		lamp.toggle()
	elif event.is_action_pressed("battery") or (event.is_action_pressed("reload") and not holding):
		lamp.replace_cell()
	elif event.is_action_pressed("interact"):
		_use = true

func clear_input() -> void:
	_use = false
	_look_accum = Vector2.ZERO
	velocity = Vector3.ZERO
	sprinting = false
	_set_focus("")

func _step() -> void:
	if enabled and is_on_floor():
		stepped.emit(global_position, sprinting, crouch > .51)

func _set_focus(key: String) -> void:
	if key != focus:
		focus = key
		focus_changed.emit(key)

func inspect() -> String:
	return interactor.call("aim")

func _look(delta: float) -> void:
	var drag := _look_accum.limit_length(1560.0)*sensitivity*(1.-.331*rig.shouldering)
	_look_accum = Vector2.ZERO
	target_yaw -= drag.x
	target_pitch = clampf(target_pitch-drag.y,-1.47,1.44)
	rig.look_impulse(drag)
	var weight := 1.0-exp(-33.0*delta)
	rotation.y = lerp_angle(rotation.y,target_yaw,weight)
	rig.pitch = lerpf(rig.pitch,target_pitch,weight)

func _can_stand() -> bool:
	var base := global_position+Vector3.UP*0.93
	var ray := PhysicsRayQueryParameters3D.create(base,global_position+Vector3.UP*1.83,1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func _physics_process(delta: float) -> void:
	if not enabled:
		return
	_look(delta)
	var input := Input.get_vector("left","right","forward","back")
	var direction := basis * Vector3(input.x,0,input.y)
	var down := Input.is_action_pressed("crouch") or (crouch > .02 and not _can_stand())
	if down and not _was_down:
		rig.landing(1.3)
	_was_down = down
	var next := move_toward(crouch, float(down), delta * 4.24)
	if not is_equal_approx(next,crouch):
		crouch = next
		_capsule.height = lerpf(1.78,1.153,crouch)
		collider.position.y = _capsule.height * .5
	sprinting = input.length() > .5 and input.y < 0 and not down and crouch < .25 and not exhausted and rig.shouldering<.18 and Input.is_action_pressed("sprint")
	var rate := lerpf(sprint_speed if sprinting else walk_speed,crouch_speed,crouch)*(1.-.325*rig.shouldering)*(1.-.71*strain)
	var alpha := 1.0-exp(-delta*(14.0 if input.length() > 0 else 22.0))
	velocity.x = lerpf(velocity.x, direction.x*rate, alpha)
	velocity.z = lerpf(velocity.z, direction.z*rate, alpha)
	var on_ground := is_on_floor()
	if not on_ground:
		velocity.y = maxf(velocity.y-15.6*delta,-24.0)
	elif velocity.y < 0:
		velocity.y = 0
	var fall_speed := -velocity.y
	var previous := global_position
	move_and_slide()
	if not on_ground and is_on_floor() and fall_speed > .79:
		rig.landing(fall_speed)
	var distance := Vector2(global_position.x-previous.x, global_position.z-previous.z).length()
	var speed := distance/maxf(0.00001,delta)
	sprinting = sprinting and speed > 1.05
	if sprinting:
		_rest = 1.4
		stamina = maxf(0,stamina-delta*.128)
		if stamina == 0:
			exhausted = true
	else:
		_rest = maxf(0,_rest-delta)
		if _rest <= 0:
			stamina = minf(1,stamina+delta*.19)
		if stamina > .295:
			exhausted = false
	exertion = move_toward(exertion, float(sprinting), delta*(.22 if sprinting else .105))
	rig.danger = threat
	rig.animate(delta,distance if is_on_floor() else 0.0,speed,sprinting,crouch,input.x,exertion,global_basis.inverse()*lean)
	lamp.interference = threat
	lamp.follow(lens,rig,delta)
	_set_focus(inspect())
	if _use:
		_use = false
		if not focus.is_empty():
			used.emit(focus)
		else:
			notice.emit("closer")

func cinematic_pose(dt: float, yaw: float, pitch: float) -> void:
	rotation.y = yaw
	target_yaw = yaw
	target_pitch = pitch
	rig.pitch = pitch
	lean = Vector3.ZERO
	crouch = move_toward(crouch,0,dt*3.9)
	_capsule.height = lerpf(1.78,1.153,crouch)
	collider.position.y = _capsule.height*.5
	rig.animate(dt,0,0,false,crouch,0,0,Vector3.ZERO)
	lamp.follow(lens,rig,dt)
