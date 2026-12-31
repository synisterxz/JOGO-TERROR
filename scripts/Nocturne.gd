class_name Nocturne
extends Node
## Lastro runs on two compatible loop lengths at 68 BPM. Both transports
## start together. Chases crossfade in place instead of restarting the cue.
const TRACK := preload("res://assets/music/lastro.ogg")
const CHASE := preload("res://assets/music/lastro_perseguicao.ogg")
var room:AudioStreamPlayer
var pursuit:AudioStreamPlayer
var intensity := 0.
var pressure := 0.
var attack_hold := 0.
var envelope := 0.
var duck := 0.
var clock := 0.

func _ready() -> void:
	room = _make("Lastro",TRACK)
	pursuit = _make("Chase",CHASE)
	room.play()
	pursuit.play()

func _make(label:String,music:AudioStreamOggVorbis) -> AudioStreamPlayer:
	var part := AudioStreamPlayer.new()
	part.bus = &"Music"
	part.name = label
	music.loop = true
	part.stream = music
	part.volume_db = -72.
	add_child(part)
	return part

func sting(amount:=1.) -> void:
	attack_hold = maxf(attack_hold,2.1*amount)
	pressure = maxf(pressure,amount)

func mix_scene(dt:float,threat:float,inside:bool,spoken:bool,ending:bool) -> void:
	clock += dt
	attack_hold = maxf(attack_hold-dt,0.)
	pressure = maxf(pressure-dt*(.13 if attack_hold>0. else .32),threat)
	var target := smoothstep(.13,.77,pressure)
	intensity = lerpf(intensity,target,1.-exp(-dt*(4.85 if target>intensity else .72)))
	envelope = move_toward(envelope,0. if ending else 1.,dt*.38)
	duck = move_toward(duck,float(spoken),dt*(6.25 if spoken else .91))
	# Deep rests leave space for footsteps on the upper storey.
	var rest := smoothstep(.65,.97,sin(clock*.097-.68))*(1.-intensity)
	var trim := linear_to_db(maxf(.0005,envelope))-12.5*duck-8.3*rest
	var angle := intensity*PI*.47
	room.volume_db = maxf(-74.,trim+linear_to_db(cos(angle))-(10.8 if inside else 8.7))
	pursuit.volume_db = maxf(-74.,trim+linear_to_db(maxf(.001,sin(angle)))-5.75)
