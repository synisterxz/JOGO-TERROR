class_name PhotoLab
extends RefCounted
## Four contact prints on the same photographic sheet used by the frames in
## the house. A negative can be split into rectangles, strips or whole rows.
const SHEET = preload("res://assets/art/album-2006.png")
const PLATES := {
	"album":[0,4,3,"swap"],
	"album_wall":[1,1,8,"slide"],
	"station_print":[2,5,4,"turn"],
	"splice_print":[3,9,1,"turn"]
}
const FEATURES := {
	"album":["The scalloped roof edge is continuous. Helena stands to the left of Lucas. Line up the porch step along the bottom.","O beiral ondulado é contínuo. Helena está à esquerda de Lucas. Alinhe o degrau na base da fotografia."],
	"album_wall":["Look for the window frame, the candle and the edge of the tablecloth. Start with the strip that has the photographer’s finger in the top corner.","Siga a moldura da janela, a vela e a barra da toalha. Comece pela faixa com o dedo de quem tirou a foto no canto de cima."],
	"station_print":["The roof covers the upper left corner. Clara stands to the left. The tracks curve away to the right, past the red satchel.","O telhado cobre o canto superior esquerdo. Clara fica à esquerda. Os trilhos passam pela mochila vermelha e se afastam à direita."],
	"splice_print":["Find the green tape in the centre. The recorder is on the right. Follow the grain of the wood across the table.","A fita verde fica no centro. O gravador vai à direita. Siga os veios da madeira ao longo da mesa."]
}
const CAPTIONS := {
	"album":["01   /   THE PORCH","01   /   A VARANDA"],
	"album_wall":["02   /   CINNAMON CAKE","02   /   BOLO DE CANELA"],
	"station_print":["03   /   THE LAST TRAIN","03   /   O ÚLTIMO TREM"],
	"splice_print":["04   /   GREEN TAPE","04   /   FITA VERDE"]
}
var key: String
var w: int
var h: int
var count: int
var style: String

func _init(id: String) -> void:
	key = id
	var spec: Array = PLATES[key]
	style = spec[3]
	w = spec[1]
	h = spec[2]
	count = w*h

static func frame(id: String) -> Rect2:
	var index: int = PLATES[id][0]
	var dims := Vector2(SHEET.get_size())*.5
	return Rect2(Vector2(index%2,index/2)*dims,dims).grow(-4.)

func patch(piece: int) -> Rect2:
	var field := frame(key)
	var tile := field.size/Vector2(w,h)
	var local := piece%count
	return Rect2(field.position+tile*Vector2(local%w,local/w),tile)

func scramble() -> Array:
	var data := range(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 14112006+int(PLATES[key][0])
	for i in range(count-1,0,-1):
		var j := rng.randi_range(0,i-1)
		var a: int = data[j]
		data[j] = data[i]
		data[i] = a
	if style=="turn":
		for i in count:
			if i%3==0 or i==4:
				data[i] += count
	return data

func swap(data: Array,a: int,b: int) -> void:
	if style=="slide":
		var strip: int = data.pop_at(a)
		data.insert(b,strip)
	else:
		var temp: int = data[a]
		data[a] = data[b]
		data[b] = temp

func rotate(data: Array,i: int) -> void:
	if style=="turn":
		data[i] = (data[i]+count)%(2*count)

func guide(level: int) -> String:
	if level==1:
		return CaseFile.choose(FEATURES[key])
	if level==2:
		return GameOptions.text("Each piece now carries its original number. Read left to right, then top to bottom. A red number marks an upside-down piece. Flip it with F or the right mouse button.","A numeração mostra a posição original. Leia da esquerda para a direita e de cima para baixo. Um número vermelho marca uma peça de cabeça para baixo. Vire-a com F ou com o botão direito.")
	if style=="slide":
		return GameOptions.text("The print was cut into eight strips. Choose a strip and its new position. The others slide to make space.","Cortaram a foto em oito tiras. Escolha uma e indique a nova posição. As outras deslizam para abrir espaço.")
	var prompt := GameOptions.text("Piece the torn print back together. Select any two pieces to swap them.","Remonte o retrato rasgado. Selecione dois pedaços para trocar suas posições.")
	if style=="turn":
		prompt += GameOptions.text(" F or right click turns a piece upside down."," F ou o botão direito vira a peça de cabeça para baixo.")
	return prompt

