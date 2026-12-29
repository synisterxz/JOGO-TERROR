class_name ReelArchive
extends RefCounted
## Each spliced scene has six mono PCM sections, with boundaries measured in
## tenths of a second. A piece is encoded as its zero-based number, plus six
## when reversed. All matching, playback and drawing share these boundaries.
const COUNT := 6
const ROOT := "res://assets/audio/reels/"
const SAMPLES := 2400
const WIDTH := 59
static var catalogue := {}
var id := ""
var style := ""
var data: Dictionary
var tracks: Array[PackedByteArray] = []
var heights: Array[PackedFloat32Array] = []
var durations := PackedInt32Array()
var ready := false

static func library() -> Dictionary:
	if catalogue.is_empty():
		var file := FileAccess.open(ROOT+"index.json",FileAccess.READ)
		if file:
			var raw = JSON.parse_string(file.get_as_text())
			if raw is Dictionary and "reels" in raw and "library" in raw:
				catalogue = raw
	return catalogue

static func original(key: String) -> AudioStreamWAV:
	return load(ROOT+key+".wav") as AudioStreamWAV

static func coda(key: String) -> String:
	var scene: Dictionary = library().reels[key]
	return CaseFile.choose(scene.reward)

func _init(key: String) -> void:
	id = key
	var details := library()
	data = details.reels[id]
	style = data.style
	for cue in data.cut:
		durations.append(int(details.library[cue].units))
	ready = _unpack(original(key))

func _unpack(master: AudioStreamWAV) -> bool:
	if master==null or master.stereo or master.mix_rate!=24000 or master.format!=AudioStreamWAV.FORMAT_16_BITS:
		return false
	var pcm := master.data
	var offset := 0
	tracks.resize(COUNT*2)
	heights.resize(COUNT*2)
	for i in COUNT:
		var count := durations[i]*SAMPLES
		var end := offset+count*2
		if end>pcm.size():
			return false
		var forward := pcm.slice(offset,end)
		var reverse := PackedByteArray()
		reverse.resize(forward.size())
		var peaks := PackedFloat32Array()
		peaks.resize(WIDTH)
		for sample in count:
			var source := sample*2
			var destination := (count-1-sample)*2
			reverse[destination] = forward[source]
			reverse[destination+1] = forward[source+1]
			if sample%5==0:
				var slot := sample*WIDTH/count
				peaks[slot] = maxf(peaks[slot],absf(forward.decode_s16(source))/32768.)
		tracks[i] = forward
		tracks[i+COUNT] = reverse
		heights[i] = peaks
		var flipped := peaks.duplicate()
		flipped.reverse()
		heights[i+COUNT] = flipped
		offset = end
	return offset==pcm.size()

func cut_audio(cuts: Array) -> AudioStreamWAV:
	if not ready:
		return original(id)
	var pcm := PackedByteArray()
	for number in cuts:
		pcm.append_array(tracks[number])
	var recording := AudioStreamWAV.new()
	recording.mix_rate = 24000
	recording.format = AudioStreamWAV.FORMAT_16_BITS
	recording.stereo = false
	recording.data = pcm
	return recording

func label(piece: int) -> String:
	var cue: String = data.cut[piece%COUNT]
	return CaseFile.choose(library().library[cue].label)

func start_order() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5906+CaseFile.ARCHIVE.find(id)*568
	var values := [0,1,2,3,4,5]
	# A Sattolo cycle guarantees that all six original positions move.
	for i in range(COUNT-1,0,-1):
		var j := rng.randi_range(0,i-1)
		var tmp: int = values[i]
		values[i] = values[j]
		values[j] = tmp
	for i in range(1,COUNT,2):
		var pos := i-rng.randi_range(0,1)
		values[pos] += COUNT
	return values

func flip(cuts: Array, position: int) -> void:
	cuts[position] = (int(cuts[position])+COUNT)%(COUNT*2)

func join(cuts: Array, start: int, end: int) -> void:
	match style:
		"splice":
			var piece: int = cuts[start]
			cuts[start] = cuts[end]
			cuts[end] = piece
		"slide":
			var piece: int = cuts.pop_at(start)
			cuts.insert(end,piece)
		"fold":
			var low := mini(start,end)
			var high := maxi(start,end)
			var span := cuts.slice(low,high+1)
			span.reverse()
			for i in span.size():
				cuts[low+i] = span[i]
				flip(cuts,low+i)

func how() -> String:
	match style:
		"slide":
			return GameOptions.text("Select a strip, then the slot it should move to.","Escolha um trecho e a posição para onde ele deve deslizar.")
		"fold":
			return GameOptions.text("Choose two ends. The entire span flips and plays backwards.","Marque duas pontas. A faixa inteira vira ao contrário, inclusive o som.")
	return GameOptions.text("Choose two strips to exchange them.","Escolha dois trechos para trocar de lugar.")

func guide(level: int, cuts: Array) -> String:
	if level==0:
		return CaseFile.choose(data.clue)
	if level==1:
		for i in COUNT:
			if cuts[i]%COUNT!=i:
				return GameOptions.text("Position %d needs “%s”. Fix the order first, then check which strips run backwards.","Na posição %d vem “%s”. Acerte primeiro a ordem. Depois veja quais trechos estão ao contrário.")%[i+1,label(i)]
		return GameOptions.text("Order is right. A left arrow marks reversed audio. Turn it over with F or the right mouse button.","Ordem correta. A seta para a esquerda indica áudio invertido. Vire o trecho com F ou com o botão direito.")
	var names := PackedStringArray()
	for i in COUNT:
		names.append("%d. %s"%[i+1,label(i)])
	return "     ".join(names)+"\n\n"+GameOptions.text("All arrows should point right.","Todas as setas devem apontar para a direita.")

