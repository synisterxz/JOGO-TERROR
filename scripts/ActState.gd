class_name ActState
extends RefCounted
## Save plain data, never serialized Nodes, audio objects or executable code.
signal item_found(id: String)

static var folder := "user://"
const FILE := "santa-monica-act1.json"
const BACKUP := "santa-monica-act1.previous"
const TEMP := "santa-monica-act1.writing"
const REVISION := 3
const PREREQUISITES := {
	"gate":["book"],"front":["gate"],
	"chapel":["helena","clock"],"stop":["helena","clock"],"wash":["helena","clock"],
	"mail":["stop","chapel","wash"],"shed":["mail"],
	"fuel":["schematic"],"ceramic":["schematic","east","north","west"],
	"east":["schematic","school"],"north":["schematic","rain"],"west":["schematic","pump"],
	"survey":["east","north","west"],"generator":["fuel","ceramic","survey"],
	"rig":["chapel","wash","stop","generator"],"well":["rig"],
	"tin":["recipe","marks","clock","pantry"],"seating":["recipe","helena","album","album_wall"],
	"drawer":["office_key"],"map":["station_print","splice_print"],"recorder":["bill","press","typewriter","map","splice_print"],
	"breaker":["well","vista","tin","drawer"],"tv":["breaker","recorder"],"mirror":["tv"]
}
# Radio tuning is optional. Only the lodge and gate precede the first visit.
# "inside" records that visit, "outside_again" is the current side of the door.
const ROUTE := ["book","gate","front","inside","marks","clock","helena",
	"chapel","wash","stop","mail","shed","schematic","fuel","school","east","rain","north","pump","west",
	"ceramic","survey","generator","rig","well","vista","album","album_wall","recipe","seating","office_key",
	"splice_print","pantry","tin","drawer","bill","typewriter","press","station_print","map","recorder",
	"breaker","tv","mirror","turned","end"]
const FIELD_WORK := {"school":"abacus","pump":"prime","rain":"measure"}
const INSTALLED_AT := {
	"gate":"front","clock":"tin","mail":"shed","chapel":"rig","wash":"rig","stop":"rig",
	"fuel":"generator","ceramic":"generator","east":"ceramic","west":"ceramic","north":"ceramic",
	"office_key":"drawer","well":"breaker","tin":"breaker","drawer":"breaker","rig":"well",
	"school":"east","pump":"west","rain":"north","survey":"generator","pantry":"tin","map":"recorder"
}
const ROOM_TARGETS := {
	"exit_house":Vector2(0.,-.19),
	"pantry":Vector2(-5.744,-16.33),
	"album":Vector2(-6.145,-3.47),"album_wall":Vector2(-3.04,-5.89),
	"station_print":Vector2(1.97,-15.082),"splice_print":Vector2(-2.398,-14.204),
	"map":Vector2(4.467,-6.0),
	"marks":Vector2(-.807,-4.171), "clock":Vector2(1.68,-1.21), "recipe":Vector2(-2.73,-7.21),
	"helena":Vector2(-2.61,-1.17),"seating":Vector2(-4.53,-8.59),"office_key":Vector2(-4.16,-7.92),
	"tin":Vector2(-5.744,-16.382),"drawer":Vector2(5.426,-4.593),"bill":Vector2(5.21,-4.18),
	"typewriter":Vector2(4.4,-4.11),"press":Vector2(6.55,-4.6),"recorder":Vector2(3.46,-4.057),
	"breaker":Vector2(1.846,-10.117),"tv":Vector2(-5.99,-5.24),"mirror":Vector2(6.47,-8.138),
	"turned":Vector2(2.16,-8.11),"end":Vector2(0.,-5.02)
}
const GUIDANCE := {
	"exit_house":["Use the front door to return to the grounds.","Use a porta da frente para voltar ao quintal."],
	"rig":["Fit the pulley, cord and crank onto the frame at the well.","Monte a roldana, a corda e a manivela no cavalete do poço."],
	"survey":["Complete the inspection sheet on the post to the right of the outdoor generator.","Confira o teste de carga no poste à direita do gerador externo."],
	"pantry":["Match the labels on the list in the kitchen pantry, above the cinnamon tin.","Organize as etiquetas da lista na despensa da cozinha, acima da lata de canela."],
	"album":["Restore the family print above the living room fireplace.","Restaure a foto de família sobre a lareira na sala de estar."],
	"album_wall":["Examine the pictures on the living room wall beside the way into the dining room.","Examine os quadros da sala de estar ao lado da passagem para a sala de jantar."],
	"station_print":["Find the train picture at the very end of the hall, on the right as you face the far window.","Procure a foto do trem no fim do corredor, à direita de quem olha para a janela do fundo."],
	"splice_print":["Check the photograph beside the kitchen doorway, near the fridge.","Examine o retrato ao lado da passagem da cozinha, perto da geladeira."],
	"map":["Examine the pinboard behind Henrique’s study desk.","Estude o mapa de alfinetes atrás da escrivaninha de Henrique."],
	"radio":["Check the car radio. The envelope at the rear has the settings.","Confira o rádio do carro. Os ajustes estão no envelope, atrás do carro."],
	"book":["Go left around the fallen tree. The gate code is in the lodge ledger.","Contorne o tronco pela esquerda. O diário na guarita dá o código do portão."],
	"chapel":["Find the bell cord at the chapel, west of the lodge.","Procure a corda do sino na capela, a oeste da guarita."],
	"wash":["Recover the pulley from the washhouse on the south path.","Recupere a roldana na lavanderia da trilha sul."],
	"stop":["Find the crank under the bus timetable on the eastern road.","Procure a manivela sob os horários de ônibus na estrada leste."],
	"mail":["Sort the letters left of the gate for the shed key. Approach from the lodge.","Pelo lado da guarita, ordene as cartas na caixa do portão. A chave do galpão está lá."],
	"gate":["Use the numbers from the lodge to unlock the gate.","Abra o portão com os números do diário da guarita."],
	"shed":["Use the postman’s key at the shed east of the house.","Use a chave do carteiro no galpão a leste da casa."],
	"schematic":["Check the workbench at the back of the shed.","Leia o manual na bancada ao fundo do galpão."],
	"fuel":["Measure fuel in the cans on the right side of the shed.","Meça o combustível nas latas à direita no galpão."],
	"school":["Solve the sums on the school abacus to calibrate the east relay.","Resolva as contas no ábaco da escola para calibrar o relé leste."],
	"east":["Set the east line using the sums on the blackboard.","Ajuste a linha leste com as contas da lousa."],
	"rain":["Arrange the rain samples west of the platform to recover the north contacts.","Ordene as amostras do pluviômetro a oeste da plataforma e retire os contatos da linha norte."],
	"north":["Rearm the nine lamps at the north line.","Rearme as nove lâmpadas na linha norte."],
	"pump":["Prime the cistern pump to free the west valve.","Acione a bomba da cisterna para liberar a válvula oeste."],
	"west":["Seal the circuit at the west line.","Feche o circuito da linha oeste."],
	"ceramic":["Take the outdoor fuse from the locker on the shed’s left wall.","Pegue o fusível externo no armário da parede esquerda do galpão."],
	"generator":["Start the external generator, just east of the shed.","Ligue o gerador externo, ao lado leste do galpão."],
	"well":["Look into the well. Free the gears to retrieve the panel key.","Olhe para dentro do poço. Destrave as engrenagens para buscar a chave do quadro."],
	"vista":["Look up at Clara’s window on the upper floor of the house.","Olhe para a janela de Clara no segundo andar da casa."],
	"front":["Take the avenue to the house. The key from the gate opens the front door.","Suba a alameda até a casa. Use a chave do portão na porta da frente."],
	"inside":["Walk across the threshold.","Atravesse a porta principal."],
	"marks":["Find the last pencil mark on the left staircase post.","Veja a última marca a lápis no batente esquerdo da escada."],
	"clock":["Check the clock by the entrance. Its key fits the field boxes.","Veja o relógio à direita da entrada. A chave dele abre as caixas do bosque."],
	"helena":["Open the red book in the living room. Helena listed the missing parts.","Abra o livro vermelho na sala de estar. Helena anotou as peças que faltam."],
	"recipe":["Read the recipe book on the dining room sideboard.","Leia o livro de receitas no aparador da sala de jantar."],
	"seating":["Put the place cards back on the dining table.","Recoloque os cartões na mesa de jantar."],
	"office_key":["Pick up the brass key from Lucas’s place at the table.","Pegue a chave de latão no lugar de Lucas à mesa."],
	"tin":["Search the old cinnamon tin in the back of the kitchen pantry.","Procure na lata de canela no fundo da despensa da cozinha."],
	"drawer":["Get behind the study desk. Open the drawer beneath the bills.","Vá para trás da escrivaninha. Abra a gaveta sob as contas."],
	"bill":["Read the final notice on the study desk.","Leia o aviso de corte sobre a escrivaninha."],
	"typewriter":["Check the paper in the typewriter.","Examine o papel na máquina de escrever."],
	"press":["Read the clippings on the east wall of the study.","Leia os recortes na parede leste do escritório."],
	"recorder":["Recover the three tracks of Henrique’s tape recorder.","Recupere as três pistas do gravador de Henrique."],
	"breaker":["Unlock the panel past the stairs with the well key. Connect both fuses.","Abra o quadro depois da escada com a chave do poço e ligue os dois fusíveis."],
	"tv":["Tune the television in the living room.","Sintonize a TV da sala de estar."],
	"mirror":["Stand in front of the cracked mirror in the bathroom.","Fique de frente para o espelho trincado no banheiro."],
	"turned":["Turn around. Look back towards the bathroom door.","Vire-se. Olhe de volta para a porta do banheiro."],
	"end":["The footsteps lead upstairs.","Os passos seguem para o segundo andar."],
}
static var load_on_start := false
static var practice := false
var flags := {}
var notes: Array = ["cassette"]
var boards := {}
var restored := {}
var elapsed := 0.
var distance := 0.
var gate_time := -1.
var threshold_time := -1.
var past := {}
# Optional addition to revision 3. An older save always leaves the pistol
# waiting at the stair post, even for a completed first visit.
var sidearm := {"rounds":0,"reserve":0,"drawn":false,"banished":0,"escapes":0}

func _read_sidearm(value:Variant) -> void:
	var bounds := {"rounds":7,"reserve":48,"banished":999999,"escapes":999999}
	for k:String in bounds:
		var part:Variant = value.get(k) if value is Dictionary else null
		sidearm[k] = clampi(int(part),0,bounds[k]) if _number(part) else 0
	sidearm.drawn = has("pistol") and value is Dictionary and value.get("drawn") is bool and value.drawn
	if not has("pistol"):
		sidearm.rounds = 0

var saved := false
var pinned := ""
var transient := false
# The map needle and the pages Lucas has turned are optional annotations.
# They never participate in puzzle prerequisites, navigation or door state.
var map_pins := {}
var read_backs:Array[String] = []

func indoors() -> bool:
	return has("inside") and not has("outside_again")

func set_indoors(active: bool) -> void:
	if active:
		if not has("inside"):
			mark("inside")
		flags.erase("outside_again")
		pinned = ""
	elif has("inside"):
		flags.outside_again = true

func sheet_key() -> String:
	return "floor" if indoors() else "site"

static func point_is_valid(sheet:String,point:Vector2) -> bool:
	if not point.is_finite():
		return false
	match sheet:
		"site": return absf(point.x)<=150. and absf(point.y)<=150.
		"floor": return absf(point.x)<=6.8 and point.y>=-17. and point.y<=0.
	return false

func map_pin() -> Vector2:
	return map_pins.get(sheet_key(),Vector2.INF)

func put_pin(point:Vector2) -> bool:
	var sheet := sheet_key()
	if not point_is_valid(sheet,point):
		return false
	map_pins[sheet] = point
	return true

func erase_pin() -> bool:
	return map_pins.erase(sheet_key())

func unread_back(id:String) -> bool:
	return id in Correspondence.SIDES and id in notes and id not in read_backs

func note_back(id:String) -> void:
	if unread_back(id):
		read_backs.append(id)

func unread_letters() -> Array[String]:
	var result:Array[String] = []
	for id:String in notes:
		if unread_back(id) and id not in result:
			result.append(id)
	return result

func _paper_data() -> Dictionary:
	var points := {}
	for sheet:String in map_pins:
		var point:Vector2 = map_pins[sheet]
		if point_is_valid(sheet,point):
			points[sheet] = [point.x,point.y]
	return {"pins":points,"read_backs":read_backs.duplicate()}

func _load_paper(raw:Variant) -> void:
	map_pins.clear()
	read_backs.clear()
	if not raw is Dictionary:
		return
	var points:Variant = raw.get("pins",{})
	if points is Dictionary:
		for sheet in ["site","floor"]:
			var coords:Variant = points.get(sheet)
			if not coords is Array or coords.size()!=2:
				continue
			if not _number(coords[0]) or not _number(coords[1]):
				continue
			var point := Vector2(coords[0],coords[1])
			if point_is_valid(sheet,point):
				map_pins[sheet] = point
	var seen:Variant = raw.get("read_backs",[])
	if seen is Array:
		for id in Correspondence.SIDES:
			if id in seen:
				note_back(id)


func has(id: String) -> bool:
	return bool(flags.get(id,false))

func mark(id: String) -> void:
	var new_item := id in CaseFile.ITEMS and not has(id)
	if id=="gate" and not has("gate"):
		gate_time = elapsed
	if id=="inside" and not has("inside"):
		threshold_time = elapsed
	flags[id] = true
	if id==pinned or id=="inside":
		pinned = ""
	if id in CaseFile.RECORDS and id not in notes:
		notes.push_front(id)
	if new_item:
		item_found.emit(id)

func missing(id: String) -> String:
	for need in PREREQUISITES.get(id,[]):
		if not has(need):
			return need
	return ""

func reachable_reel(id: String) -> bool:
	return id in CaseFile.ARCHIVE and not indoors() and (has("gate") or SitePlan.point(id).z>63.)

func can_pin(id: String) -> bool:
	if has(id) or indoors():
		return false
	if id in ["chapel","wash","stop"]:
		return has("gate") and missing(id)==""
	return reachable_reel(id)

func found_count() -> int:
	var n := 0
	for id in CaseFile.ARCHIVE:
		if has(id):
			n += 1
	return n

func cycle_pin(dir: int) -> void:
	var ids := [""]
	for id in CaseFile.ARCHIVE:
		if can_pin(id):
			ids.append(id)
	pinned = ids[posmod(maxi(0,ids.find(pinned))+dir,ids.size())]

func goal() -> String:
	if not pinned.is_empty() and can_pin(pinned):
		return pinned
	for key in ROUTE:
		if not has(key):
			return key
	return "end"

func crosses_threshold(id: String) -> bool:
	if id in ["front","inside","end","exit_house"]:
		return false
	return indoors() != (id in ROOM_TARGETS)

func guidance(id := "") -> String:
	var chosen := goal() if id=="" else id
	if id=="" and chosen=="end" and has("end"):
		return GameOptions.text("The front door is open. Explore the house and the grounds freely.","A porta da frente está aberta. Explore a casa e o sítio à vontade.")
	if crosses_threshold(chosen):
		if not indoors():
			return GameOptions.text("Return to the house through the front door.","Volte à casa pela porta da frente.")
		if chosen in ["chapel","wash","stop"]:
			return GameOptions.text("Go out the front door. Recover the three winch parts beyond the gate.","Saia pela porta da frente. Busque as três peças do guincho do outro lado do portão.")
		return CaseFile.choose(GUIDANCE.exit_house)
	if id=="" and chosen==pinned and chosen in CaseFile.ARCHIVE:
		return CaseFile.title(chosen)
	return CaseFile.choose(GUIDANCE[chosen]) if chosen in GUIDANCE else CaseFile.title(chosen)

func marker() -> String:
	var id := goal()
	if id=="end" and has("end"):
		return ""
	if crosses_threshold(id):
		return "exit_house" if indoors() else "front"
	if id=="rig":
		return "well"
	if id=="survey":
		return "generator"
	if id in ["schematic","ceramic","fuel"]:
		return "shed"
	if id in ["inside","vista"]:
		return "front"
	if id=="mail":
		return "gate"
	return id

func item_used(id: String) -> bool:
	return id in INSTALLED_AT and has(INSTALLED_AT[id])

func inventory(show_used := false) -> Array:
	var items := []
	for key in CaseFile.ITEMS:
		if has(key) and (show_used or not item_used(key)):
			items.append(key)
	return items

static func format_clock(seconds: float) -> String:
	return "%02d:%02d:%02d"%[int(seconds/3600),int(seconds/60)%60,int(seconds)%60]

func time_label() -> String:
	return format_clock(elapsed)

func chapters() -> String:
	if gate_time<0. or threshold_time<gate_time or elapsed<threshold_time:
		return ""
	# Split at integer boundaries so the three durations always add to the total.
	var parts := [format_clock(floor(gate_time)),format_clock(floor(threshold_time)-floor(gate_time)),format_clock(floor(elapsed)-floor(threshold_time))]
	return GameOptions.text("Road  %s     •     Avenue  %s     •     Investigation  %s","Estrada  %s     •     Alameda  %s     •     Investigação  %s")%parts

static func _number(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(float(value))

static func _read(name_of: String) -> Dictionary:
	var path := folder.path_join(name_of)
	if not FileAccess.file_exists(path):
		return {}
	var stream := FileAccess.open(path,FileAccess.READ)
	if stream==null or stream.get_length()>1048576:
		return {}
	var data = JSON.parse_string(stream.get_as_text())
	stream.close()
	if not data is Dictionary or data.get("revision",-1)!=REVISION:
		return {}
	for key in ["flags","boards","past","restored"]:
		if not data.get(key) is Dictionary:
			return {}
	if not data.get("notes") is Array or "cassette" not in data.notes:
		return {}
	for key in data.notes:
		if not key is String or not key in CaseFile.RECORDS:
			return {}
	for id in data.flags:
		if not data.flags[id] is bool:
			return {}
	for id in data.restored:
		if not id in CaseFile.ARCHIVE or not id in data.notes or not data.restored[id] is bool:
			return {}
	for id in data.boards:
		if (id not in BenchPuzzle.STOPS and id not in CaseFile.ARCHIVE) or not data.boards[id] is Dictionary:
			return {}
	for key in ["elapsed","distance"]:
		if not _number(data.get(key)) or data[key]<0.:
			return {}
	for key in ["gate_time","threshold_time"]:
		if data.has(key) and (not _number(data[key]) or data[key]< -1. or data[key]>data.elapsed):
			return {}
	var pose: Dictionary = data.past
	if not pose.get("p") is Array or not pose.get("enabled") is bool:
		return {}
	var p: Array = pose.p
	for coord in p:
		if not _number(coord):
			return {}
	for key in ["yaw","pitch","charge","spares"]:
		if not _number(pose.get(key)):
			return {}
	if p.size()!=3 or absf(p[0])>151 or absf(p[2])>151 or absf(p[1])>21.:
		return {}
	if absf(pose.pitch)>1.6 or pose.charge<0. or pose.charge>1. or pose.spares<0. or pose.spares>5:
		return {}
	return data

static func exists() -> bool:
	return not practice and (not _read(FILE).is_empty() or not _read(BACKUP).is_empty())

func recover() -> bool:
	var data := _read(FILE)
	if data.is_empty():
		data = _read(BACKUP)
	if data.is_empty():
		return false
	flags = data.flags
	# The older well always had an assembled winch. Keep any partially solved drums.
	if not data.has("fieldwork") and (has("well") or data.boards.has("well")):
		flags.rig = true
	boards = data.boards
	past = data.past
	notes = data.notes
	_load_paper(data.get("paper"))
	_read_sidearm(data.get("sidearm"))
	restored = data.restored
	var marker_id = data.get("pinned","")
	pinned = marker_id if marker_id is String and can_pin(marker_id) else ""
	distance = float(data.get("distance",0.))
	elapsed = float(data.get("elapsed",0.))
	gate_time = float(data.get("gate_time",-1.))
	threshold_time = float(data.get("threshold_time",-1.))
	saved = true
	return true

func capture(player: LucasController) -> void:
	var p := player.global_position
	if p.y< -7. or absf(p.x)>150. or absf(p.z)>150.:
		return
	past = {"p":[p.x,p.y,p.z],"yaw":player.rotation.y,"pitch":player.rig.pitch,
		"enabled":player.lamp.enabled,"charge":player.lamp.charge,"spares":player.lamp.spares}

func restore_pose(player: LucasController) -> void:
	if past.is_empty():
		return
	var xyz: Array = past.p
	player.position = Vector3(xyz[0],xyz[1]+.027,xyz[2])
	player.cinematic_pose(.017,float(past.yaw),float(past.pitch))
	player.lamp.enabled = past.enabled
	player.lamp.charge = clampf(past.charge,0.,1.)
	player.lamp.spares = maxi(0,int(past.spares))
	player.lamp.follow(player.lens,player.rig,.1,true)

func commit() -> bool:
	if practice or transient or past.is_empty():
		return true
	var data := {"revision":REVISION,"fieldwork":1,"flags":flags,"notes":notes,"elapsed":elapsed,
		"gate_time":gate_time,"threshold_time":threshold_time,
		"distance":distance,"past":past,"pinned":pinned,"boards":boards,"restored":restored,
		"paper":_paper_data(),"sidearm":sidearm}
	var file := FileAccess.open(folder.path_join(TEMP),FileAccess.WRITE)
	if file==null:
		return false
	file.store_string(JSON.stringify(data))
	file.flush()
	var ok := file.get_error()==OK
	file.close()
	if not ok or _read(TEMP).is_empty():
		return false
	var dir := DirAccess.open(folder)
	if dir==null:
		return false
	if dir.file_exists(FILE) and not _read(FILE).is_empty():
		if dir.rename(FILE,BACKUP)!=OK:
			return false
	if dir.rename(TEMP,FILE)!=OK:
		return false
	saved = true
	return true
