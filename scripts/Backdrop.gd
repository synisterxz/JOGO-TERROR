class_name ArrivalPlate
extends TextureRect

@export var wide: Texture2D
@export var tall: Texture2D
var portrait := false
var _age := 0.0

func _ready() -> void:
	# A nested TextureRect can lose its inherited anchors on binary export.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(layout)
	layout()

func layout() -> void:
	portrait = size.x < size.y * 1.02
	texture = tall if portrait else wide
	material.set_shader_parameter("portrait",portrait)
	material.set_shader_parameter("aspect",size.x/maxf(1,size.y))
	material.set_shader_parameter("source_aspect",float(texture.get_width())/float(texture.get_height()))
	material.set_shader_parameter("movement",float(GameOptions.values.motion))

func _process(delta: float) -> void:
	if is_visible_in_tree():
		_age += delta
		material.set_shader_parameter("elapsed",_age)
