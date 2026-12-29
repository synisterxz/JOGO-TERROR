class_name LogSheet
extends RefCounted
## Two independent columns of loose labels, one printed index. Every clue set
## admits one assignment. The house map instead lays a thread through pins.
const ROUTE := ["station","front","gate","well","chapel","school","shed"]
const THREAD := [5,6,3,0,4,2,1]
const TABLES := {
	"mail":{
		"heading":[["STOP","PARADA"],["PARCEL","ENTREGA"]],
		"rows":["01","02","03","04"],
		"labels":[
			[["Chapel","Capela"],["Lodge","Guarita"],["Washhouse","Lavanderia"],["Bus stop","Ponto"]],
			[["Dress","Vestido"],["Payment","Pagamento"],["Tickets","Passagens"],["Donation","Doação"]]
		],
		"answer":[3,2,0,3,2,0,1,1],
		"clue":["The three stamped stops came before the return to the lodge. The tickets go to the bus stop, the first visit. The chapel follows it. Payment was collected last. The dress never went to the chapel.","As três entregas com carimbo vieram antes da volta à guarita. As passagens vão para o ponto, a primeira parada. A capela vem em seguida. O pagamento ficou por último. O vestido não passou pela capela."],
		"hint":["Put the dress on the washhouse row. The lodge is last and has no stamp. Only the first three numbers open the gate.","O vestido fica na linha da lavanderia. A guarita é a última e não tem carimbo. Só os três primeiros números abrem o portão."]
	},
	"survey":{
		"heading":[["CIRCUIT","CIRCUITO"],["CURRENT","CORRENTE"]],
		"rows":["18h10","18h25","18h40","18h55","19h10"],
		"labels":[
			[["Lamps","Postes"],["Workshop","Oficina"],["Pump","Bomba"],["Well","Poço"],["Aerial","Antena"]],
			[["5 A","5 A"],["12 A","12 A"],["8 A","8 A"],["3 A","3 A"],["1 A","1 A"]]
		],
		"answer":[4,3,2,2,1,1,0,4,3,0],
		"clue":["The aerial was tested first, the well last. The workshop came just after the pump and right before the lamps. The workshop drew the most current, the lamps the least. The pump drew exactly 5 A more than the aerial.","Primeiro testei a antena. Por último, o poço. A oficina veio logo após a bomba e logo antes dos postes. A oficina consumiu mais corrente que todas as outras. Os postes, menos. A bomba marcou 5 A a mais que a antena."],
		"hint":["Put 12 A at the workshop and 1 A at the lamps. Which two remaining readings differ by five? The lower one belongs to the aerial.","Marque 12 A na oficina e 1 A nos postes. Entre os outros valores, quais têm diferença de cinco? O menor desse par vai na antena."]
	},
	"pantry":{
		"heading":[["TIN","LATA"],["NAME","NOME"]],
		"rows":["01","02","03","04"],
		"labels":[
			[["Cinnamon","Canela"],["Cloves","Cravo"],["Flour","Farinha"],["Sugar","Açúcar"]],
			[["Henrique","Henrique"],["Lucas","Lucas"],["Clara","Clara"],["Helena","Helena"]]
		],
		"answer":[1,3,3,0,2,2,0,1],
		"clue":["Read the four shelves from the top down. My tin of cinnamon was at the bottom. Flour rested immediately above. Cloves sat higher than sugar. The two adult names were above both children’s names. Mum’s label was on top.","Leia as quatro prateleiras de cima para baixo. Minha lata de canela ficava na base. A farinha vinha logo acima. O cravo ficava mais alto que o açúcar. Os dois adultos vinham acima das crianças. A etiqueta da mãe estava no topo."],
		"hint":["My name is Lucas. Find my tin on the lowest shelf. Put Clara above it, then Henrique, then Helena.","Sou Lucas. Minha lata fica na prateleira mais baixa. Acima, Clara, depois Henrique, depois Helena."]
	}
}
var key := ""
var table := {}
var count := 0

func _init(id: String) -> void:
	key = id
	if key!="map":
		table = TABLES[key]
		count = table.rows.size()

func label(value: int, col: int) -> String:
	if key=="map":
		return SitePlan.PLACES[ROUTE[value]][2 if GameOptions.values.pt else 3]
	return CaseFile.choose(table.labels[col][value])

func initial() -> Array:
	var index := range(count*2)
	for i in index.size():
		index[i] = (i/2+1+(i%2)*2)%count
	return index

func guide(level: int) -> String:
	if key=="map":
		if level==0:
			return GameOptions.text("Join all seven pins in order. The photos in the kitchen and far corridor give the endpoints. The shed was second. The well and platform were consecutive. The chapel and gate were the two stops before the last, in that order.","Ligue os sete alfinetes na ordem do fio. As fotos da cozinha e do fundo do corredor dão as pontas. O galpão foi o segundo. Poço e plataforma ficaram juntos. A capela e o portão vieram nessa ordem, logo antes da última parada.")
		if level==1:
			return GameOptions.text("Start at the school and finish at the house. There’s a note on the back of the train picture. It says the well came before the platform.","Comece na escola e termine na casa. No verso da foto do trem há uma pista. O poço veio antes da plataforma.")
		var pins := PackedStringArray()
		for item in THREAD:
			pins.append(label(item,0))
		return "   /   ".join(pins)
	if level==2:
		var rows := PackedStringArray()
		for i in count:
			rows.append(str(table.rows[i])+"    "+label(table.answer[i*2],0)+"   •   "+label(table.answer[i*2+1],1))
		return "\n".join(rows)
	return CaseFile.choose(table.hint if level==1 else table.clue)

