class_name Correspondence
extends RefCounted
## Catalogue headings belong to Lucas's notebook. Words on the objects have
## their own titles. Versos can only be read after the original item is found.
const NAMES := {
	"mobile":["Clara’s birds","Os pássaros de Clara"],"aria":["Empty record","Disco em branco"],
	"braid":["Henrique’s files","Arquivo de Henrique"],"bobbin":["Two suns","Dois sóis"],
	"handle":["The red room","A luz vermelha"],"reserve":["Standby circuit","Circuito de reserva"],
	"token":["Clara’s coin","Moeda de Clara"],
	"pistol":["Inside the case","O forro do estojo"],
	"cassette":["Unsigned tape","Fita sem remetente"],"radio":["Rádio Serra","Rádio Serra"],
	"trunk":["Brown envelope","Envelope pardo"],"tree":["Fallen tree","Árvore caída"],
	"book":["Antônio’s ledger","Diário de Antônio"],"chapel":["Chapel stub","Canhoto da capela"],
	"wash":["Washhouse receipt","Recibo da lavanderia"],"stop":["Two half fares","Duas meias passagens"],
	"gate":["Key tag","Etiqueta do chaveiro"],"mail":["Henrique’s letter","Carta de Henrique"],
	"schematic":["Maintenance log","Manual de manutenção"],"east":["Eastern line","Linha leste"],
	"north":["Northern line","Linha norte"],"west":["Western line","Linha oeste"],
	"ceramic":["School handkerchief","Lenço de escola"],"fuel":["The petrol can","O galão de combustível"],
	"survey":["Load test","Teste de carga"],"generator":["The generator","O gerador"],
	"well":["The dry well","O poço seco"],"welcome":["Removal receipt","Recibo de mudança"],
	"marks":["Height marks","Marcas de altura"],"clock":["The stopped clock","O relógio parado"],
	"album":["Family portrait","Retrato de família"],"album_wall":["Cinnamon cake","Bolo de canela"],
	"station_print":["The last train","O último trem"],"splice_print":["Green tape","Fita verde"],
	"hearth":["Ash in the grate","Cinzas da lareira"],"helena":["Helena’s note","Bilhete de Helena"],
	"recipe":["Cinnamon biscuits","Biscoitos de canela"],"seating":["Place cards","Cartões de mesa"],
	"sink":["Four letters","Quatro letras"],"fridge":["Clara’s drawing","Desenho de Clara"],
	"pantry":["Pantry shelves","Prateleiras da despensa"],"tin":["Cinnamon tin","Lata de canela"],
	"drawer":["Henrique’s drawer","Gaveta de Henrique"],"bill":["Disconnection notice","Aviso de corte"],
	"typewriter":["Carbon copy","Via carbono"],"press":["Newspaper clippings","Recortes de jornal"],
	"map":["The red thread","O fio vermelho"],"inventory":["Packing list","Lista de mudança"],
	"recorder":["Clara counting","A contagem de Clara"],"breaker":["By the stairs","Junto à escada"],
	"tv":["Between the lines","Entre as linhas"]
}
const STAMPS := {"chapel":"7","wash":"2","stop":"4"}
const TYPED := ["typewriter","bill","schematic","survey","inventory","welcome","east","north","west"]
const SIDES := {
	"trunk":[
		"ON THE BACK OF THE ENVELOPE\n\nLucas,\n\nUse the headphones. On the little speaker you can hear the rain, but you can’t tell how close she was to the microphone.\n\nKeep the yellow tape. It still holds.",
		"NO VERSO DO ENVELOPE\n\nLucas,\n\nPõe os fones. No alto-falante pequeno dá pra ouvir a chuva, mas não dá pra saber como ela estava perto do microfone.\n\nGuarda a fita amarela. Ainda tem cola."],
	"book":[
		"LAST PAGE  /  ROUTE 7\n\nHelena,\n\nI got as far as the bend. I even put the bicycle down on the grass. I stood there thinking about how to get two children and a sack of post onto one seat.\n\nI should have made two trips.\n\nAntônio",
		"ÚLTIMA FOLHA  /  ROTA 7\n\nHelena,\n\nCheguei até a curva. Até deitei a bicicleta no capim. Fiquei ali pensando como é que eu ia levar duas crianças e um saco de cartas numa garupa só.\n\nEra só ter feito duas viagens.\n\nAntônio"],
	"chapel":[
		"LEFT BY THE BELL ROPE\n\nMr. Antônio,\n\nPull the little knot if you want me to come out. If you pull the other one, everybody on the hill can hear it.\n\nClara",
		"JUNTO À CORDA DO SINO\n\nSeu Antônio,\n\nPuxa o nozinho se quiser que eu venha aqui fora. Se puxar o outro, todo mundo lá no alto escuta.\n\nClara"],
	"wash":[
		"PINNED TO THE WHITE DRESS\n\nDona Helena,\n\nI let the hem down a finger’s width. I left a little extra cloth in case she grows again before the school play.\n\nNo charge. She paid me with a song.",
		"ALFINETADO NO VESTIDO BRANCO\n\nDona Helena,\n\nSoltei um dedo da barra. Deixei um pouquinho de pano pra dentro, caso ela cresça de novo até a apresentação da escola.\n\nPode deixar. Ela já me pagou com uma cantiga."],
	"stop":[
		"BETWEEN THE TICKETS\n\nLu,\n\nYou can have the window on the way there. I get it on the way back so I can see our house light come on.\n\nDon’t fold my ticket again.\n\nClara",
		"ENTRE AS PASSAGENS\n\nLu,\n\nNa ida você vai na janela. Na volta sou eu, que é pra eu ver a luz da nossa casa acender.\n\nNão dobra mais a minha passagem.\n\nClara"],
	"mail":[
		"INSIDE THE LINING\n\nReis,\n\nI gave you the shed key. The house key stays with me. Leave the sack at the lodge and wait until I am down there before you go. I will sign for all four of us.\n\nHenrique Mendes",
		"POR DENTRO DO FORRO\n\nReis,\n\nA chave que lhe dei é do galpão. A da casa fica comigo. Deixe a sacola na guarita e espere eu descer antes de ir embora. Eu assino pelos quatro.\n\nHenrique Mendes"],
	"helena":[
		"ON THE OTHER SIDE OF THE NOTE\n\nLu,\n\nYour sister asked why I draw the sun on everything I write to you. I said it was so you’d know which side of the page goes up.\n\nShe laughed. She knows how to read now.\n\nSave her a seat.",
		"DO OUTRO LADO DO BILHETE\n\nLu,\n\nSua irmã perguntou por que eu desenho um sol em tudo que escrevo pra você. Falei que era pra você saber de que lado segurar o papel.\n\nEla deu risada. Já aprendeu a ler.\n\nGuarda o lugar dela."],
	"recipe":[
		"IN THE MARGIN OF THE RECIPE\n\nFor the two of you,\n\nTake the biscuits out as soon as you smell the cinnamon in the hall. Even if they look pale.\n\nThe little one shaped like a moon belongs to whoever washes up.",
		"NA MARGEM DA RECEITA\n\nPara os dois,\n\nTirem os biscoitos assim que der pra sentir o cheiro da canela lá no corredor. Mesmo que pareçam branquinhos.\n\nA meia-lua pequena é de quem lavar a louça."]
}
const SOUND := ["radio","cassette","recorder"]
const FILTERS := [["All","Tudo"],["Letters","Cartas"],["Finds","Achados"],["Photos","Fotos"]]

static func name_for(id:String) -> String:
	if id in NAMES:
		return CaseFile.choose(NAMES[id])
	return CaseFile.title(id)

static func tag(id:String) -> int:
	if id in SIDES:
		return 1
	if id in CaseFile.ARCHIVE or id in SOUND:
		return 2
	if id in PhotoLab.PLATES:
		return 3
	return 0

static func entries(source:Array,group:int) -> Array:
	if group==0:
		return source.duplicate()
	return source.filter(func(id:String)->bool: return tag(id)==group)

static func words(id:String,back:bool,side_b:bool) -> String:
	if back and id in SIDES:
		return CaseFile.choose(SIDES[id])
	if side_b and id in CaseFile.ARCHIVE:
		return GameOptions.text("SIDE B  /  AFTER THE SPLICE","LADO B  /  DEPOIS DA EMENDA")+"\n\n"+ReelArchive.coda(id)
	return CaseFile.entry(id)

static func content(id:String,back:bool,side_b:bool) -> Dictionary:
	var all := words(id,back,side_b)
	var paragraphs := all.split("\n\n",false)
	var header := name_for(id)
	if paragraphs.size()>1 and paragraphs[0].length()<61 and paragraphs[0]==paragraphs[0].to_upper() and not "\n" in paragraphs[0]:
		header = paragraphs[0]
		paragraphs.remove_at(0)
	return {"header":header,"body":paragraphs}
