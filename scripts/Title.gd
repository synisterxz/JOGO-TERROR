class_name EstateTitle
extends Control
const L := preload("res://scripts/Letterpress.gd")
const R := preload("res://scripts/RelicArt.gd")
var progress := -1.0
var failed := false

func metrics() -> Vector3:
	var portrait := size.x < size.y*1.02
	if portrait:
		return Vector3(size.x*.5,size.y*.2,minf(size.x/900,size.y/1850))
	var s := minf(size.y/1080,size.x/1610)
	return Vector3(maxf(407*s,size.x*.247),size.y*.332,s)

func button_line() -> float:
	return size.y*.664 if size.x < size.y*1.02 else size.y*.61

func _draw() -> void:
	var m := metrics()
	var portrait := size.x < size.y*1.02
	var gold := Color("f2ce90")
	var brass := Color("dcb87e")
	var edge := Rect2(Vector2.ONE*28*m.z,size-Vector2.ONE*56*m.z)
	draw_rect(edge,Color(brass,.33),false,1.12*m.z,true)
	R.corners(self,edge,Color(gold,.74),34.*m.z)
	draw_set_transform(Vector2(m.x,m.y),0,Vector2.ONE*m.z)
	R.shade(self,Rect2(-527,-392,1080,1016),Color("03080b91"))
	R.shade(self,Rect2(-179,-309,358,166),Color("edb75819"))
	R.locket(self,Vector2(0,-239),1.03,gold)
	var prefix := GameOptions.text("ECHOES OF","ECOS DE")
	var width := L.line(self,Vector2(5,-142),prefix,32,gold,L.TITLE,535,11)
	L.bookend(self,Vector2(0,-152),width*.5+26.,96.,Color(gold,.98),false)
	# Offset register and low glint evoke lettering pressed into a book cover.
	for row in 2:
		var label := "SANTA" if row==0 else "MÔNICA"
		var base := Vector2(2,130*row)
		var spacing := 6 if row==0 else 1
		L.line(self,base+Vector2(0,2.3),label,133,Color("8a683e"),L.TITLE,450,spacing)
		L.line(self,base+Vector2(0,-.7),label,133,Color("f9efd8"),L.TITLE,450,spacing,HORIZONTAL_ALIGNMENT_CENTER,false)
	var act := GameOptions.text("ACT I     •     THE HOMECOMING","ATO I     •     A VOLTA PARA CASA")
	L.line(self,Vector2(2,193),act,18,Color("ead6b3"),L.BODY,620,4)
	R.flourish(self,Vector2(0,223),141.,Color(gold,.76))
	var hint := GameOptions.text("Headphones recommended","Use fones de ouvido para uma melhor experiência")
	var start := Vector2(78*m.z,size.y-73*m.z)
	draw_set_transform(start,0,Vector2.ONE*m.z)
	if not portrait:
		draw_arc(Vector2.ZERO,10,PI,TAU,24,L.CREAM,2.2,true)
		for side in [-1,1]:
			draw_rect(Rect2(side*9-2,0,4,8),L.CREAM,false,1.5,true)
		L.line(self,Vector2(30,6),hint,17,L.FOG,L.BODY,540,0,HORIZONTAL_ALIGNMENT_LEFT)
	if progress >= 0:
		draw_set_transform(Vector2(m.x,button_line()+63*m.z),0,Vector2.ONE*m.z)
		var caption := GameOptions.text("LOADING","CARREGANDO")
		L.line(self,Vector2(0,0),caption,20,gold,L.BODY,600,6)
		var full := clampf(progress,0.,1.)
		draw_line(Vector2(-166,38),Vector2(166,38),Color(L.CREAM,.24),1.5,true)
		draw_line(Vector2(-166,38),Vector2(-166+332*full,38),gold,2.3,true)
		L.diamond(self,Vector2(-166+332*full,38),5.,gold,true)
		L.line(self,Vector2(0,83),"%02d  %%"%roundi(full*100),18,L.CREAM,R.TYPE,610,1)
	elif failed:
		draw_set_transform(Vector2(m.x,button_line()-48*m.z),0,Vector2.ONE*m.z)
		L.line(self,Vector2.ZERO,GameOptions.text("Could not load the estate.","Não foi possível carregar o sítio."),25,L.GOLD)
