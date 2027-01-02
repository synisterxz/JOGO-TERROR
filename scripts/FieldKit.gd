extends RefCounted
## Consistent line drawings, stamped on the bag, winch and reward slips.
const L := preload("res://scripts/Letterpress.gd")
const A := preload("res://scripts/RelicArt.gd")
const PARTS := ["chapel","wash","stop"]
const LEADS := {
	"braid":["Coil it around the drum.","Enrole no tambor do poço."],
	"bobbin":["Fit beside the bucket.","Monte junto ao balde."],
	"handle":["Turn it at the well.","Gire no cavalete do poço."],
	"reserve":["Independent well circuit.","Alimentação própria do poço."],
	"token":["G  Toss it to draw them away","G  Jogue para distrair"],
	"pistol":["1  Equip   •   Aim for the mask","1  Equipar   •   Mire na máscara"],
	"book":["The postmarks open the gate.","Os carimbos abrem o portão."],
	"helena":["Spare parts upstairs.","Peças de reserva no andar de cima."],
	"east":["First digit of the shed locker.","Primeiro dígito do armário."],
	"north":["Middle digit of the shed locker.","Dígito do meio do armário."],
	"west":["Last digit of the shed locker.","Último dígito do armário."],
	"ceramic":["For the generator fuse holder.","Encaixe no painel do gerador."],
	"survey":["The well load sets the last dial.","A carga do poço dá o último dígito."],
	"album":["Mum left a note in the red book.","A mãe escreveu no livro vermelho."],
	"album_wall":["Check the seats by the kitchen.","Veja os lugares junto à cozinha."],
	"splice_print":["The pin trail starts at school.","O fio do mapa começa na escola."],
	"station_print":["The platform follows the well.","A plataforma vem depois do poço."],
	"pantry":["Look behind the spice jars.","Olhe atrás dos potes de tempero."],
	"tin":["First of two fuses for the hall.","Um dos fusíveis do corredor."],
	"drawer":["Fits the panel by the stairs.","Encaixa no quadro da escada."],
	"map":["The thread leads to the recorder.","O fio leva ao gravador do pai."],
	"recorder":["Use the readings to tune the TV.","Use os números na TV do estar."],
	"breaker":["The television is humming again.","A TV voltou a chiar na sala."],
	"station":["Dad always took the Friday train.","O trem do pai chegava na sexta."],
	"camp":["Our game by the campfire.","Nosso jogo à luz da fogueira."],
	"glass":["Clara’s paper strips are still here.","As tiras da Clara ainda estão aqui."],
	"bridge":["One bike, one sparrow, two bells.","Bicicleta, pardal e dois sinos."],
	"hive":["I knew the hum of the third hive.","Eu conhecia o som da terceira."],
	"wreck":["Dad took the battery out on the 11th.","Dia 11, o pai tirou a bateria."],
	"beacon":["A pencil mark at 93.7 MHz.","Uma marca a lápis em 93,7 MHz."],
	"pier":["North is marked on the screen.","O norte aparece na tela."],
	"mill":["Mum left the recorder running.","A mãe deixou o gravador ligado."],
	"kiln":["We pressed our hands into clay.","Nossas mãos marcadas na argila."],
	"cross":["I promised her every sound here.","Prometi a ela cada som do sítio."],
	"chapel":["Coil on the winch drum.","Enrole no tambor do guincho."],
	"wash":["Fits the upper bearing at the well.","Encaixe no suporte alto do poço."],
	"stop":["Drives the axle at the well.","Gire o eixo do guincho no poço."],
	"mail":["Unlocks the shed east of the house.","Abre o galpão a leste da casa."],
	"gate":["Fits the front door of the house.","Abre a porta da frente da casa."],
	"radio":["The needle points north.","A bússola indica o norte na tela."],
	"clock":["For the field boxes and the tin.","Abre as caixas do bosque e a lata."],
	"rain":["Contacts for the north relay.","Leve ao relé da linha norte."],
	"pump":["Handwheel for the west line.","Instale na linha oeste."],
	"school":["A guide to the east relay.","Calibre o relé da linha leste."],
	"well":["Opens the panel behind the stairs.","Abre o quadro atrás da escada."],
	"office_key":["Fits the study drawer.","Abre a gaveta do escritório."],
	"fuel":["For the generator at the shed.","Abasteça o gerador do galpão."],
	"rig":["Use the well to free its brake.","Use o poço para soltar a trava."],
	"seating":["Check under Lucas’s card.","Procure sob o cartão do Lucas."],
	"generator":["Power has returned to the well.","A energia voltou ao poço."],
	"tv":["Look into the bathroom mirror.","Examine o espelho do banheiro."]
}

static func name_of(id: String) -> String:
	return CaseFile.choose(CaseFile.ITEMS[id]) if id in CaseFile.ITEMS else CaseFile.title(id)

static func use_for(id: String) -> String:
	if id in LEADS:
		return CaseFile.choose(LEADS[id])
	return GameOptions.text("Keep with Lucas’s field notes.","Guarde com as anotações de Lucas.")

class Pen:
	var c:CanvasItem
	var base:Vector2
	var ink:Color
	var f:float
	func _init(target:CanvasItem,center:Vector2,color:Color,size:float) -> void:
		c=target
		base=center
		ink=color
		f=size/100.
	func point(x:float,y:float) -> Vector2:
		return base+Vector2(x,y)*f
	func line(x:float,y:float,u:float,v:float,w:=3.) -> void:
		c.draw_line(point(x,y),point(u,v),ink,maxf(.87,w*f),true)
	func ring(x:float,y:float,r:float,w:=3.) -> void:
		c.draw_circle(point(x,y),r*f,ink,false,maxf(.81,w*f),true)
	func dot(x:float,y:float,r:float) -> void:
		c.draw_circle(point(x,y),r*f,ink,true,-1.,true)
	func rect(x:float,y:float,w:float,h:float,d:=3.) -> void:
		c.draw_rect(Rect2(point(x,y),Vector2(w,h)*f),ink,false,maxf(.85,d*f),true)
	func path(points:Array,w:=3.) -> void:
		var a:=PackedVector2Array()
		for i in range(0,points.size(),2):
			a.append(point(points[i],points[i+1]))
		c.draw_polyline(a,ink,maxf(.9,w*f),true)
	func arc(x:float,y:float,r:float,a:float,b:float,w:=3.) -> void:
		c.draw_arc(point(x,y),r*f,a,b,26,ink,maxf(.9,w*f),true)

static func icon(c:CanvasItem,id:String,p:Vector2,sz:float,ink:Color) -> void:
	var pen:=Pen.new(c,p,ink,sz)
	match id:
		"line":
			pen.path([-42,-12,-42,-21,-35,-30,-21,-34,0,-36,21,-34,35,-30,42,-21,42,-12,25,-10,19,-19,0,-21,-19,-19,-25,-10,-42,-12],5.)
			pen.path([-19,-9,-24,4,-36,18,-36,32,36,32,36,18,24,4,19,-9,-19,-9],4.6)
			pen.ring(0,11,13.,3.5)
			pen.ring(0,11,4.,2.6)
		"token":
			pen.ring(0,0,39,4.)
			pen.ring(0,0,32,2.)
			pen.ring(0,0,7.,3.)
			for i in 7:
				var mark := Vector2.UP.rotated(TAU*i/7.)*21.
				pen.ring(mark.x,mark.y,3.7,2.1)
			for i in 4:
				pen.line(-8.+i*5.,-16.,-9.+i*5.,-11.,1.7)
		"pistol":
			pen.path([-43,-23,-38,-27,37,-27,43,-20,41,-5,31,1,42,31,38,36,16,39,9,19,7,11,-8,12,-17,5,-22,-6,-40,-6,-43,-9,-43,-23],4.)
			pen.line(-41,-13,39,-13,2.)
			pen.line(-37,-27,-37,-31,4.)
			pen.line(31,-28,31,-31,5.)
			pen.path([-20,-6,5,-6,8,12],3.)
			pen.path([-2,-5,-7,0,-4,4],2.8)
			pen.ring(23,10,4.)
			for i in 5:
				pen.line(17+i*4,-24,14+i*4,-16,1.8)
				pen.line(14+i*4,19-i,17+i*4,31-i,1.6)
		"chapel","bridge","map","braid":
			for j in 4:
				pen.ring(-6.,-4.,14.+j*6.4,3.6)
			for i in 4:
				pen.line(-29.+i*7.,-29.-i*2.,-25.+i*7.,-17.-i*2.,2.4)
			pen.path([27,-11,28,7,29,24,24,36,35,41,42,37],4.1)
			pen.path([6,4,0,14,-12,15,-18,10],2.)
		"wash","bobbin":
			pen.ring(0,0,39,4.)
			pen.ring(0,0,31,2.6)
			pen.ring(0,0,11,4.)
			pen.ring(0,0,4,2.)
			for i in 6:
				var v:=Vector2.from_angle(i*PI/3.-.26)
				pen.line(v.x*11,v.y*11,v.x*31,v.y*31,5.)
				pen.dot(v.x*35,v.y*35,1.7)
		"stop","handle":
			pen.ring(-27,20,12,4.)
			pen.rect(-32,15,10,10,2.)
			pen.path([-21,10,3,-25,18,-22],10.)
			pen.path([-21,11,3,-22,19,-20],2.)
			pen.ring(15,-22,6,3.)
			pen.rect(16,-31,23,18,4.)
			pen.line(22,-27,22,-17,2.)
			pen.line(34,-27,34,-17,2.)
			pen.line(-36,29,-40,34,4.)
		"rig":
			pen.path([-36,31,-36,-23,36,-23,36,31],5.)
			pen.rect(-28,-9,54,18)
			pen.line(-40,0,41,0,4.)
			for j in 7:
				pen.line(-22+j*6,-8,-15+j*6,8,2.)
			pen.line(6,9,6,30)
			pen.line(41,0,41,-16,4.)
			pen.path([-45,-22,0,-40,45,-22],3.)
		"gate","mail","well","office_key","clock":
			pen.ring(-22,-20,15,4.5)
			pen.ring(-22,-20,8,2.7)
			pen.line(-11,-10,35,33,6.)
			for j in 3:
				pen.line(11.+j*8,12.+j*7,3.+j*8,20.+j*7,4.)
			if id=="clock":
				pen.ring(-5,-31,10,3.)
			elif id=="well":
				pen.line(-33,-10,-36,28,2.)
				pen.rect(-40,23,13,18,2.)
		"radio","pier":
			pen.ring(0,5,35,3.8)
			pen.ring(0,5,30,1.5)
			pen.ring(0,-37,7,3.)
			pen.path([12,-21,6,9,-12,31,-6,1,12,-21],3.)
			pen.line(12,-21,0,5,5.)
			pen.dot(0,5,4)
			pen.line(-23,5,-10,5,2.)
			pen.line(23,5,10,5,2.)
		"tin","drawer","ceramic":
			pen.rect(-13,-31,26,62)
			for side:float in [-1.,1.]:
				pen.rect(-17,side*29-7,34,14,3.)
				pen.line(-8,side*38,8,side*38,3.)
			pen.path([0,-22,-7,-13,5,0,-7,9,4,16,0,23],2.6)
			pen.line(19,-14,19,12,2.)
		"east","north","west","survey","school":
			pen.rect(-39,-19,78,38,4.)
			for i in 8:
				pen.line(-28.+8*i,-18,-28.+8*i,-7 if i%2 else -2,2.7)
			pen.line(-30,11,30,11,2.)
			pen.dot(31,-3,3.)
		"pump","mill":
			pen.ring(0,0,31,4.)
			pen.ring(0,0,9,4.)
			for i in 8:
				var v:=Vector2.from_angle(i*PI/4.)
				pen.line(v.x*9,v.y*9,v.x*31,v.y*31,3.)
				if id=="mill":
					pen.line(v.x*32,v.y*32,v.x*42,v.y*42,9.)
				else:
					pen.dot(v.x*31,v.y*31,5.)
		"rain":
			for i in 3:
				var x:float=-25.+25.*i
				pen.path([x-8,20,x-8,-20,x-4,-32,x+4,-32,x+8,-20,x+8,20],3.)
				pen.line(x,-30,x,-12,2.)
			pen.rect(-38,18,76,12)
		"fuel":
			pen.path([-32,36,-32,-13,-17,-27,31,-27,31,36,-32,36],4.)
			pen.rect(-10,-36,35,9,3.)
			pen.rect(-36,-24,12,10,3.)
			pen.path([0,-9,11,7,9,16,0,21,-9,16,-11,7,0,-9],3.)
		"generator","camp","reserve":
			pen.ring(0,-9,24,3.)
			pen.path([-18,6,-12,20,12,20,18,6],3.)
			pen.path([-8,17,-11,-8,0,-1,11,-8,8,17],2.)
			for j in 3:
				pen.line(-13,23+6*j,13,23+6*j,4.)
			if id=="camp":
				pen.path([-32,30,-32,-20,0,-43,32,-20,32,30],2.)
		"glass":
			pen.path([-19,11,-13,37,13,37,19,11,-19,11],3.)
			pen.line(0,11,0,-33,3.)
			for i in 3:
				var size := 29.-i*7.
				for d:float in [-1.,1.]:
					pen.path([0,6-14*i,d*size, -12-14*i,d*size*.32,-9-14*i,0,6-14*i],2.9)
		"beacon":
			pen.rect(-35,-17,70,51,3.8)
			pen.line(-29,-17,21,-41,3.)
			pen.ring(-13,11,14,3.)
			for j in 4:
				pen.line(8,5+5*j,27,5+5*j,2.)
			pen.line(-27,-8,26,-8,2.)
		"station","wreck":
			pen.line(-17,17,17,-17,9.)
			pen.ring(23,-23,12,4.)
			pen.ring(-23,23,12,4.)
			if id=="station":
				pen.line(-11,30,29,-11,4.)
		"kiln","hive","breaker":
			pen.path([-24,-27,-30,-13,-28,28,-21,34,21,34,28,28,30,-13,24,-27,-24,-27],3.)
			pen.rect(-27,-35,54,8)
			pen.line(-30,-12,30,-12,2.)
			pen.line(-28,22,28,22,2.)
			L.diamond(c,pen.point(0,5),10.*pen.f,ink,true)
		"cross","tv":
			pen.arc(0,-12,25,-PI*.5,PI*1.5,1.7)
			for i in 12:
				var v:=Vector2.from_angle(i*TAU/12.)
				pen.dot(v.x*25,v.y*25-12,3.)
			if id=="cross":
				pen.line(0,14,0,41,4.)
				pen.line(-10,24,10,24,4.)
			else:
				L.diamond(c,pen.point(0,27),12.*pen.f,ink,false)
		"album","album_wall","station_print","splice_print":
			pen.rect(-39,-31,78,62)
			pen.rect(-33,-25,66,42,2.)
			pen.path([-32,13,-9,-9,8,11,19,0,31,10],3.)
			pen.ring(18,-14,4,2.)
		"book":
			pen.rect(-33,-38,61,75,3.)
			pen.line(-20,-38,-20,36,2.)
			pen.rect(-10,-23,29,18,2.)
			pen.path([5,37,5,22,15,22,15,42,10,37,5,42,5,37],2.)
		_:
			A.etch(c,A.Mark.LETTERS,Rect2(p-Vector2.ONE*sz*.45,Vector2.ONE*sz*.9),ink)
