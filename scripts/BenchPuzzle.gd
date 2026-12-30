class_name BenchPuzzle
extends RefCounted
## The puzzle engine does not depend on UI nodes. Mouse, keyboard and the QA
## walkthrough all operate the same mechanisms. Snapshots contain moves only.
enum Mode { DIAL, ORDER, PIPE, LIGHTS, POUR, TUNER, GEAR, AUDIO, SPLICE, PRINT, LEDGER, THREAD, ABACUS, SAMPLES, PUMP, WINCH }
const SOUNDS := ["bell","bird","tin_rain","train"]
const CAPACITY := [8,5,3]
const STOPS := ["measure","prime","abacus","rig","radio","chapel","wash","stop","mail","gate","fuel","east","north","west","ceramic","survey","generator",
	"well","clock","album","album_wall","station_print","splice_print","seating","pantry","tin","map","recorder","breaker","tv"]
const WALK := {
	"wash":[4,3,0,1,2,3,7,6,5,4,8,9,10,11],
	"west":[5,5,0,5,10,15,20,21,16,11,6,1,2,3,4,9,8,7,12,13,14,19,18,17,22,23,24],
	"breaker":[6,5,0,1,7,6,12,18,24,25,19,13,14,8,2,3,4,5,11,10,9,15,16,17,23,22,21,20,26,27,28,29]
}
var id := ""
var mode := Mode.DIAL
var w := 0
var h := 1
var digits: Array = []
var solution: Array = []
var labels: Array = []
var start: Array = []
var limit: Array = []
var from := -1
var selected := 0
var moves := 0
var help := 0
var note := ""
var audio_cue := ""
var history: Array = []
var flow := {}
var leaking := false
var archive := false
var reel: ReelArchive
var picture: PhotoLab
var ledger: LogSheet

func _init(key: String, saved: Dictionary = {}) -> void:
	id = key
	archive = key in CaseFile.ARCHIVE
	match key:
		"abacus":
			mode = Mode.ABACUS
			digits = [1,3,5]
			solution = [4,7,8]
			labels = ["3 + 1","9 − 2","4 × 2"]
		"measure":
			mode = Mode.SAMPLES
			digits = [4,0,2,1,3]
			solution = [0,1,2,3,4]
			labels = ["16","27","42","57","73"]
		"prime":
			mode = Mode.PUMP
			w = 2
			digits = [0,0,0]
			solution = [1,5,1]
			limit = [2,10,2]
		"rig":
			mode = Mode.WINCH
			w = 7
			# Zero is empty. Loose slots 0..2 map to cord, pulley and crank.
			digits = [0,0,0,0]
			solution = [2,1,3,12]
		"radio":
			mode = Mode.TUNER
			digits = [8,9,3]
			solution = [6,7,6]
			limit = [21,10,10]
			labels = ["MHz","× 0,1","RF"]
		"chapel":
			mode = Mode.AUDIO
			digits = []
			solution = [0,1,2,3]
			w = 4
		"stop":
			digits = [0,6,1,0]
			solution = [1,6,1,0]
			labels = ["H","H","M","M"]
		"mail","survey","pantry":
			mode = Mode.LEDGER
			ledger = LogSheet.new(id)
			w = 2
			h = ledger.count
			digits = ledger.initial()
			solution = ledger.table.answer.duplicate()
		"map":
			mode = Mode.THREAD
			ledger = LogSheet.new(id)
			digits = []
			solution = LogSheet.THREAD.duplicate()
			w = solution.size()
		"gate":
			digits = [9,9,9]
			solution = [4,7,2]
		"east":
			mode = Mode.GEAR
			digits = [7,2,1]
			solution = [4,7,8]
			labels = ["I","II","III"]
		"north":
			mode = Mode.LIGHTS
			w = 3
			h = 3
			digits = [1,1,1,1,1,1,1,1,1]
			solution = digits.duplicate()
			for slot in [0,2,3,5,7,8]:
				_lights(slot)
		"wash","west","breaker":
			mode = Mode.PIPE
			_pipes()
		"fuel":
			mode = Mode.POUR
			digits = [8,0,0]
			solution = [4,4,0]
		"ceramic":
			digits = [0,0,0]
			solution = [6,1,8]
			labels = ["L" if GameOptions.values.pt else "E","N","O" if GameOptions.values.pt else "W"]
		"generator":
			mode = Mode.GEAR
			digits = [7,5,0,8]
			solution = [2,2,0,5]
			labels = ["V","V","V","A"]
		"well":
			mode = Mode.GEAR
			digits = [6,2,5,1]
			solution = [0,0,0,0]
			limit = [8,8,8,8]
			labels = ["I","II","III","IV"]
		"album","album_wall","station_print","splice_print":
			mode = Mode.PRINT
			picture = PhotoLab.new(key)
			w = picture.w
			h = picture.h
			digits = picture.scramble()
			solution = range(picture.count)
		"clock":
			digits = [0,0,0,0]
			solution = [0,2,1,4]
			labels = ["H","H","M","M"]
		"seating":
			mode = Mode.ORDER
			digits = [1,0,3,2]
			solution = [2,3,1,0]
			w = 2
			h = 2
		"tin":
			digits = [1,9,9,9,0,0]
			solution = [0,2,1,4,0,6]
			labels = ["H","H","M","M","A","A"]
		"recorder":
			mode = Mode.TUNER
			digits = [7,1,8]
			solution = [3,8,5]
			labels = ["I","II","III"]
		"tv":
			mode = Mode.TUNER
			digits = [0,0,0,0]
			solution = [7,2,6,4]
			labels = ["CH","H","V","TR"]
		_:
			assert(archive,"Unknown mechanism "+key)
			mode = Mode.SPLICE
			reel = ReelArchive.new(id)
			w = 3
			h = 2
			digits = reel.start_order()
			solution = [0,1,2,3,4,5]
	if w==0:
		w = digits.size()
	if limit.is_empty():
		limit.resize(w)
		limit.fill(10)
	start = digits.duplicate()
	if _compatible(saved):
		digits.clear()
		for value in saved["values"]:
			digits.append(int(value))
		moves = clampi(int(saved.get("moves",0)),0,999999)
		help = clampi(int(saved.get("help",0)),0,2)
	update_flow()

func _compatible(saved: Dictionary) -> bool:
	if not saved.get("values") is Array:
		return false
	var v: Array = saved["values"]
	if mode in [Mode.AUDIO,Mode.THREAD]:
		if v.size()>solution.size():
			return false
	elif v.size()!=start.size():
		return false
	for key in ["moves","help"]:
		if not (saved.get(key,0) is int or saved.get(key,0) is float):
			return false
	var used := []
	var volume := 0
	for i in v.size():
		if not (v[i] is int or v[i] is float) or int(v[i])!=v[i]:
			return false
		var n := int(v[i])
		if n<0:
			return false
		match mode:
			Mode.LEDGER:
				if n>=h or n*2+i%2 in used: return false
				used.append(n*2+i%2)
			Mode.THREAD:
				if n>=LogSheet.ROUTE.size() or n in used: return false
				used.append(n)
			Mode.AUDIO:
				if n>=SOUNDS.size(): return false
			Mode.POUR:
				if n>CAPACITY[i]: return false
				volume += n
			Mode.PRINT:
				var bound := picture.count*(2 if picture.style=="turn" else 1)
				if n>=bound or n%picture.count in used: return false
				used.append(n%picture.count)
			Mode.SPLICE:
				if n>=12 or n%6 in used: return false
				used.append(n%6)
			Mode.WINCH:
				if i<3 and n!=0 and n!=solution[i]:
					return false
				if i==3 and (n>solution[3] or (n!=0 and 0 in v.slice(0,3))):
					return false
			Mode.PUMP:
				if n>=limit[i] or (i==2 and n>0 and (v[0]!=1 or v[1]!=5)):
					return false
			Mode.ORDER,Mode.SAMPLES:
				if n>=start.size() or n in used: return false
				used.append(n)
			Mode.LIGHTS:
				if n>1: return false
			Mode.PIPE:
				var pipe: int = start[i]
				var fits := false
				for j in 4:
					fits = fits or pipe==n
					pipe = rotated_mask(pipe,1)
				if not fits: return false
			_:
				if n>=limit[i]: return false
	return mode!=Mode.POUR or volume==8

func snapshot() -> Dictionary:
	return {"values":digits.duplicate(),"moves":moves,"help":help}

func _dir(a: int,b: int) -> int:
	if b-a==1:
		return 2
	if b-a==-1:
		return 8
	return 4 if b>a else 1

func _pipes() -> void:
	var route: Array = WALK[id].duplicate()
	w = route.pop_front()
	h = route.pop_front()
	solution.resize(w*h)
	for j in route.size():
		var tile: int = route[j]
		var first := 8 if j==0 else _dir(tile,route[j-1])
		var last := 2 if j==route.size()-1 else _dir(tile,route[j+1])
		solution[tile] = first | last
	digits = solution.duplicate()
	for i in digits.size():
		for times in (i*7+i*i+3+int(i/3))%4:
			digits[i] = rotated_mask(digits[i],1)

static func rotated_mask(mask: int, dir: int) -> int:
	return (((mask<<1)&15)|(mask>>3)) if dir>0 else ((mask>>1)|((mask&1)<<3))

func update_flow() -> void:
	if mode!=Mode.PIPE:
		return
	flow.clear()
	leaking = false
	if int(digits[0])&8==0:
		return
	var queue := [0]
	flow[0] = true
	while not queue.is_empty():
		var slot: int = queue.pop_front()
		for side in 4:
			if (int(digits[slot]) & (1<<side))==0:
				continue
			if (slot==0 and side==3) or (slot==w*h-1 and side==1):
				continue
			var nx: int = slot%w+[0,1,0,-1][side]
			var ny: int = slot/w+[-1,0,1,0][side]
			var other := ny*w+nx
			if nx<0 or ny<0 or nx>=w or ny>=h or (int(digits[other]) & (1<<((side+2)%4)))==0:
				leaking = true
			elif other not in flow:
				queue.append(other)
				flow[other] = true

func _lights(i: int) -> void:
	for j in w*h:
		if absi(i%w-j%w)+absi(i/w-j/w)<=1:
			digits[j] = 1-int(digits[j])

func _store() -> void:
	history.append(digits.duplicate())
	if history.size()>120:
		history.pop_front()
	moves += 1

func reset() -> void:
	digits = start.duplicate()
	from = -1
	moves = 0
	history.clear()
	note = ""
	update_flow()

func undo() -> void:
	from = -1
	note = ""
	if not history.is_empty():
		digits = history.pop_back()
		moves = maxi(moves-1,0)
	update_flow()

func assembled() -> bool:
	return mode==Mode.WINCH and digits.slice(0,3)==solution.slice(0,3)

func set_beads(row: int,count: int) -> void:
	if mode!=Mode.ABACUS or row<0 or row>=digits.size():
		return
	selected = row
	var value := clampi(count,0,9)
	if value==digits[row]:
		return
	_store()
	digits[row] = value
	audio_cue = "switch"

func _pump(i: int) -> void:
	if valid():
		return
	_store()
	if i==0:
		digits[0] = 1-digits[0]
		digits[1] += 2 if digits[0]==1 else 1
		audio_cue = "water_drip" if digits[0]==1 else "switch"
		if digits[1]>8:
			digits[1] = 0
			digits[0] = 0
			audio_cue = "rattle"
			note = "safety"
	elif digits[1]==5 and digits[0]==1:
		digits[2] = 1
		audio_cue = "bolt"
	else:
		digits[1] = 0
		digits[0] = 0
		note = "pressure"
		audio_cue = "rattle"

func _mount(i:int,dir:int) -> void:
	if i==6:
		from = -1
		if not assembled():
			note = "incomplete"
			audio_cue = "rattle"
			return
		var n := clampi(digits[3]+dir,0,12)
		if n!=digits[3]:
			_store()
			digits[3] = n
			audio_cue = "bolt" if n==12 else "switch"
		return
	if i<3:
		if i+1 in digits.slice(0,3):
			return
		from = -1 if i==from else i
		return
	if from<0 or from+1!=solution[i-3]:
		audio_cue = "rattle"
		note = "mismatch"
		return
	_store()
	digits[i-3] = from+1
	audio_cue = "reload"
	from = -1

func press(i: int,dir := 1) -> void:
	if i<0 or i>=w*h:
		return
	selected = i
	note = ""
	audio_cue = "switch"
	match mode:
		Mode.ABACUS:
			set_beads(i,int(digits[i])+dir)
		Mode.PUMP:
			_pump(i)
		Mode.WINCH:
			_mount(i,dir)
		Mode.DIAL,Mode.TUNER,Mode.GEAR:
			_store()
			digits[i] = posmod(int(digits[i])+dir,limit[i])
			if mode==Mode.GEAR and i+1<digits.size():
				var ratio := 2 if id=="generator" else (-1 if id=="well" else 1)
				digits[i+1] = posmod(int(digits[i+1])+dir*ratio,limit[i+1])
		Mode.ORDER,Mode.SAMPLES,Mode.POUR:
			if from<0:
				from = i
				return
			if from!=i:
				if mode in [Mode.ORDER,Mode.SAMPLES]:
					_store()
					var value: int = digits[i]
					digits[i] = digits[from]
					digits[from] = value
					audio_cue = "paper"
				else:
					var pour := mini(digits[from],int(CAPACITY[i])-digits[i])
					if pour>0:
						_store()
						digits[from] -= pour
						digits[i] += pour
						audio_cue = "water_drip"
			from = -1
		Mode.LEDGER:
			audio_cue = "paper"
			if from<0 or from%2!=i%2:
				from = i
			else:
				if from!=i:
					_store()
					var a: int = digits[from]
					digits[from] = digits[i]
					digits[i] = a
				from = -1
		Mode.THREAD:
			if dir<0:
				undo()
			elif i in digits:
				_store()
				digits.resize(digits.find(i))
			else:
				_store()
				digits.append(i)
		Mode.PRINT:
			audio_cue = "paper"
			if dir<0 and picture.style=="turn":
				_store()
				picture.rotate(digits,i)
				from = -1
			elif from<0:
				from = i
			else:
				if from!=i:
					_store()
					picture.swap(digits,from,i)
				from = -1
		Mode.SPLICE:
			if dir<0:
				_store()
				reel.flip(digits,i)
				from = -1
				audio_cue = "switch"
			elif from<0:
				from = i
			else:
				if from!=i:
					_store()
					reel.join(digits,from,i)
					audio_cue = "reload"
				from = -1
		Mode.AUDIO:
			_store()
			if digits.size()==4:
				digits.clear()
			digits.append(i)
			audio_cue = SOUNDS[i]
		Mode.PIPE:
			_store()
			digits[i] = rotated_mask(digits[i],dir)
			update_flow()
		Mode.LIGHTS:
			_store()
			_lights(i)

func valid() -> bool:
	if mode==Mode.PIPE:
		return flow.size()==w*h and not leaking and (int(digits.back()) & 2)!=0
	if mode==Mode.POUR:
		return digits[0]==4 and (digits[0]+digits[1]+digits[2])==8
	return solution==digits

func clarity() -> float:
	var error := 0.
	for i in digits.size():
		var diff := absf(float(digits[i])-solution[i])
		var count := float(limit[i])
		error += minf(diff,count-diff)/(count*.5)
	return clampf(1.-error/digits.size(),0.,1.)

func token(index: int) -> String:
	if archive:
		return reel.label(digits[index])
	if mode==Mode.POUR:
		return str(digits[index])+" L"
	if mode==Mode.AUDIO:
		return ["Sino","Pássaro","Chuva","Trem"][index] if GameOptions.values.pt else ["Bell","Bird","Rain","Train"][index]
	if mode==Mode.SAMPLES:
		return labels[digits[index]]+" mm"
	if mode==Mode.ORDER:
		return ["Lucas","Clara","Helena","Henrique"][digits[index]]
	if id=="radio" and index==0:
		return str(87+digits[0])
	return str(digits[index])

func guide() -> String:
	if mode==Mode.WINCH and assembled():
		return GameOptions.text("Take up the slack. Drag the handle clockwise for one full turn, or select the drum and press E for each notch.","Retire a folga da corda. Arraste a manopla uma volta no sentido horário ou selecione o tambor e aperte E a cada entalhe.")
	if ledger:
		return ledger.guide(help)
	if picture:
		return picture.guide(help)
	if archive:
		return reel.guide(help,digits)
	if help>=2:
		if mode==Mode.PIPE:
			for i in digits.size():
				if digits[i]!=solution[i]:
					return GameOptions.text("Rotate row %d, column %d. Use the fine gold line as a guide.","Gire a peça da linha %d, coluna %d. Siga o traço fino dourado.")%[i/w+1,i%w+1]
		return CaseFile.choose(ANSWERS[id])
	if help==1:
		return CaseFile.choose(HINTS[id])
	return CaseFile.choose(INSTRUCTIONS[id])

const INSTRUCTIONS := {
	"rig":["Fit the three parts from Helena’s note. Drag a piece to its matching socket or select the two in turn.","Encaixe as três peças do bilhete de Helena. Arraste cada uma até o encaixe correspondente ou selecione as duas em sequência."],
	"prime":["Pump the lever down and up. Close the handwheel when the needle reaches the green band. The safety valve releases excess pressure.","Baixe e levante a alavanca. Feche o registro quando a agulha entrar na faixa verde. A válvula de segurança alivia o excesso."],
	"measure":["Drag the collector tubes into order, from least rain to most. The brass scale shows millimetres.","Arraste os tubos do menor para o maior volume de chuva. A escala de latão indica os milímetros."],
	"abacus":["Slide each row of beads to show the result of the sum. The beads on the left count.","Arraste as contas de cada fileira até obter o resultado da operação. Conte as bolinhas à esquerda."],
	"radio":["The envelope in the trunk mentions a frequency and a gain mark. Tune in, then lock the signal.","O envelope no porta-malas menciona uma frequência e uma marca de ganho. Sintonize e fixe o sinal."],
	"chapel":["Recreate Clara’s four remembered sounds in order. You can play the old tape again.","Repita na ordem os quatro sons que Clara guardou. Você pode ouvir de novo a fita antiga."],
	"wash":["Rotate the elbows. Get water from the left inlet to the low right drain through every pipe.","Gire os cotovelos. Leve a água da entrada esquerda até a saída à direita, embaixo, usando todos os canos."],
	"stop":["The bus passed at 06:10, then every 150 minutes. Enter the next to last departure before service ended at 18:40.","O ônibus passava às 06h10 e depois a cada 150 minutos. Digite o penúltimo horário antes do fim do serviço às 18h40."],
	"gate":["Turn the combination wheels. Antônio wrote three words on the last page of his ledger.","Gire os discos do cadeado. Antônio escreveu os números na última página do diário da guarita."],
	"east":["Recover the three readings from the school. Turning a wheel also advances the next one.","Recupere as três leituras da escola. Girar um disco também avança o seguinte."],
	"north":["Turn on every lamp. A tap changes that lamp and its immediate neighbours above, below and to either side.","Acenda todas as lâmpadas. Cada toque inverte o estado da lâmpada e das vizinhas na horizontal e na vertical."],
	"west":["Use every segment to lead pressure through the entire pump line. No pipe can be left open.","Use todos os segmentos para levar a pressão por toda a linha da bomba. Não deixe uma ponta aberta."],
	"ceramic":["Read the brass digits released by the three line relays. The log on the bench gives the order.","Use os dígitos de latão liberados pelos três relés. O manual sobre a bancada dá a ordem."],
	"fuel":["Leave exactly four litres in the largest can. Choose a source and a destination. Pour until one empties or the other fills.","Deixe quatro litros na maior lata. Escolha a origem e o destino. O líquido corre até uma esvaziar ou a outra encher."],
	"generator":["Set the plate rating of 220 volts and 5 amps. The next wheel moves two places for every turn.","Regule a potência da placa em 220 volts e 5 ampères. O disco seguinte anda duas casas a cada giro."],
	"well":["Ease the jammed winch. Align all four winding marks at zero. The next drum turns the other way.","Destrave o guincho. Alinhe as quatro marcas no zero. O carretel seguinte gira no sentido contrário."],
	"clock":["The brass hatch opens at the time on the dial. Read the hands, then put the four digits on the wheels.","A tampa de latão abre na hora do mostrador. Leia os ponteiros e ajuste os quatro dígitos."],
	"seating":["Select two cards to exchange them. The kitchen is above. The window is to the left. Follow Helena’s note.","Escolha dois cartões para trocá-los. A cozinha fica em cima. A janela, à esquerda. Siga o bilhete de Helena."],
	"tin":["Insert the winder. Helena hid the six numbers in the recipe book and on the staircase.","Encaixe a chavinha. Helena deixou os seis números entre o livro de receitas e a escada."],
	"recorder":["Find the three track offsets on the bills, the typewriter and the press cutting. Read left to right.","Encontre os três ajustes nas contas, na máquina de escrever e nos recortes. Leia da esquerda para a direita."],
	"breaker":["Both fuses are in place. Connect all of the contacts in a single return line between the two terminals.","Os dois fusíveis estão encaixados. Ligue todos os contatos em um único caminho entre os dois terminais."],
	"tv":["The reel in the study has four settings for this old VHS deck. Bring the image into focus.","O rolo do escritório contém quatro ajustes para esse aparelho de VHS. Estabilize a imagem."],
}
const HINTS := {
	"rig":["The round support at the top is for the pulley. Wind the cord on its drum.","O suporte redondo no alto recebe a roldana. A corda se enrola no tambor."],
	"prime":["Pushing down adds two divisions. Lifting adds one more. Five divisions seal the pipe.","Baixar soma duas divisões. Subir acrescenta uma. O cano veda com cinco divisões."],
	"measure":["The first tube holds 16 mm. The tube with 42 mm stays in the middle.","A primeira amostra tem 16 mm. A de 42 mm fica no centro."],
	"abacus":["Read the signs carefully. Add in the top row, subtract in the middle and multiply in the last.","Leia os sinais. Some na primeira linha, subtraia na segunda e multiplique na última."],
	"radio":["The first two wheels are the whole frequency and its decimal. Start at 93 MHz. The third is the sixth mark.","O primeiro disco é a frequência inteira. O segundo é o decimal. Comece em 93 MHz. O terceiro é a sexta marca."],
	"chapel":["Start with the bell and the bird. Rain is before the train.","Comece com o sino e o passarinho. A chuva vem antes do trem."],
	"wash":["Follow a snake across the grid. The first row has water flowing all the way to the right.","Faça um caminho em zigue-zague. Na primeira linha a água vai toda para a direita."],
	"stop":["Count back 2 hours and 30 minutes from the last departure.","Volte duas horas e trinta minutos a partir do último horário."],
	"gate":["His message to Helena says four, seven, two. Read from left to right.","Na mensagem a Helena, ele escreveu quatro, sete, dois. Leia da esquerda para a direita."],
	"east":["Start on the left. The sum is 4 and the difference is 7. Leave the multiplication until last.","Comece à esquerda. A soma dá 4 e a diferença dá 7. Deixe a multiplicação por último."],
	"north":["Start at the top corners. A second press undoes a first press. The order of presses is irrelevant.","Comece nos cantos superiores. Apertar duas vezes anula a mudança. A ordem dos toques não importa."],
	"west":["Go down to the bottom of the first column, then all the way up the second. Snake through the remainder.","Desça a primeira coluna inteira. Suba toda a segunda. Faça um zigue-zague no restante."],
	"ceramic":["Start with the digit from the school line. Rain follows. Finish with the pump.","Comece com o dígito da linha da escola. Depois a chuva. Termine com a bomba."],
	"fuel":["Fill the 5 and pour it into the 3. Return the 3 to the large can. Move the remaining 2 into the small can.","Encha a de 5, despeje na de 3. Devolva os 3 à maior. Passe os 2 que sobraram para a menor."],
	"generator":["Each wheel affects only the one next to it on the right. Set them one at a time, from left to right.","Cada disco afeta apenas o vizinho à direita. Faça um de cada vez, da esquerda pra direita."],
	"well":["The first drum cannot be moved by any other drum. Secure it, then adjust the next.","Nenhum outro carretel move o primeiro. Acerte o primeiro, depois o seguinte."],
	"clock":["The short hand has just passed two. The minute hand is one notch before three.","O ponteiro curto passou do dois. Falta um risco pro ponteiro dos minutos chegar no três."],
	"seating":["Put Helena at the top left and her daughter below. Henrique must face Helena.","Helena fica no alto à esquerda. A filha se senta abaixo. Henrique deve ficar de frente para Helena."],
	"tin":["Start with the hall clock. Add the last two digits of 2006.","Comece pelo relógio do hall. Acrescente os dois últimos dígitos de 2006."],
	"recorder":["The final notice is the first digit. The carbon is the middle. Finish with the paper bearing the red pin.","O aviso de corte dá o primeiro dígito. O carbono dá o do meio. Termine com o papel do alfinete vermelho."],
	"breaker":["Trace a path around the lower left corner first. Every live tile is marked in blue.","Passe pelo canto inferior esquerdo primeiro. Os contatos que já conduzem aparecem em azul."],
	"tv":["Channel, horizontal, vertical, then tracking. The first is seven and the last is four.","Canal, horizontal, vertical e rastreio. O primeiro é sete e o último é quatro."],
}
const ANSWERS := {
	"rig":["Pulley at the top, cord on the left, crank on the right. Then rotate the drum.","Roldana em cima, corda à esquerda, manivela à direita. Depois gire o tambor."],
	"prime":["Reset. Down, up, down. Close the handwheel on the right.","Reinicie. Baixe, levante e baixe. Feche o registro à direita."],
	"measure":["The readings run 16, 27, 42, 57 and 73 mm.","As medidas são 16, 27, 42, 57 e 73 mm."],
	"abacus":["Set 4, 7 and 8 beads on the left, from the top down.","De cima para baixo, deixe 4, 7 e 8 contas à esquerda."],
	"radio":["Tune to 93.7 MHz with the RF gain on 6.","Ajuste em 93,7 MHz e ganho RF em 6."],
	"chapel":["Bell, bird, rain, train. Confirm after the fourth sound.","Sino, pássaro, chuva e trem. Confirme após o quarto som."],
	"wash":["All pipes connected. Confirm the line.","Encaixes completos. Confirme a ligação."],
	"stop":["The second to last bus was at 16:10. Enter 1, 6, 1, 0.","O penúltimo ônibus saiu às 16h10. Digite 1, 6, 1, 0."],
	"gate":["Set the lock to 4, 7, 2.","Ajuste o cadeado em 4, 7, 2."],
	"east":["Set 4, then 7, then 8. Fix the wheels in order, starting at the left.","Acerte 4, depois 7, depois 8. Gire na ordem, da esquerda para a direita."],
	"north":["Reset. Count 1 to 9 by rows. Tap 1, 3, 4, 6, 8 and 9 once.","Reinicie. Conte de 1 a 9 por linhas. Toque uma vez em 1, 3, 4, 6, 8 e 9."],
	"west":["The entire west line is sealed. Confirm.","A linha oeste está fechada. Confirme."],
	"ceramic":["East 6. North 1. West 8.","Leste 6. Norte 1. Oeste 8."],
	"fuel":["Reset. Pour 8 to 5, 5 to 3, 3 to 8, 5 to 3, 8 to 5, 5 to 3 and 3 to 8.","Reinicie. Passe 8 para 5, 5 para 3, 3 para 8, 5 para 3, 8 para 5, 5 para 3 e 3 para 8."],
	"generator":["Set 2, 2, 0, 5 from the left. Use the right mouse button to turn back.","Acerte 2, 2, 0, 5 a partir da esquerda. O botão direito gira para trás."],
	"well":["Reset. Turn I forward twice, skip II, turn III forward three times, then IV forward twice.","Reinicie. Gire I duas vezes, pule II, gire III três vezes e IV duas vezes, sempre para frente."],
	"clock":["Set 0, 2, 1 and 4.","Acerte 0, 2, 1 e 4."],
	"seating":["Top row, Helena and Henrique. Bottom row, Clara and Lucas.","Em cima, Helena e Henrique. Embaixo, Clara e Lucas."],
	"tin":["Set 0, 2, 1, 4, 0 and 6.","Acerte 0, 2, 1, 4, 0 e 6."],
	"recorder":["West 3, centre 8, east 5.","Oeste 3, centro 8, leste 5."],
	"breaker":["The circuit is closed. Throw the switch.","Circuito fechado. Ligue a chave."],
	"tv":["Set 7, 2, 6 and 4.","Acerte 7, 2, 6 e 4."],
}
