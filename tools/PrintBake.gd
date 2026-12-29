extends SceneTree
## Offline print run for the three-dimensional props. Rebuild with a graphical
## Godot renderer. The game ships the resulting WebP and needs no extra camera.
const R := preload("res://scripts/RelicArt.gd")
const L := preload("res://scripts/Letterpress.gd")
const GIS := preload("res://scripts/Survey.gd")
const Atlas := preload("res://scripts/PocketAtlas.gd")
const PRINT := preload("res://scripts/Keepsakes.gd")
const C := preload("res://scripts/Correspondence.gd")
const W := 2048
const H := 2048

class Plates extends Node2D:
	func _s(p:Vector2,words:String,px:int,col:Color=R.PEN,font:Font=R.TYPE) -> void:
		L.line(self,p,words,px,col,font,620,0,HORIZONTAL_ALIGNMENT_CENTER,false)

	func _chart() -> void:
		var map := Rect2(0,0,W,1168)
		var center := map.get_center()
		var scale_map := Vector2(W/2.594,1168/1.481)*.0043
		R.paper(self,map,Color("ecdbad"),0,true)
		draw_rect(map.grow(-20.),Color("664329"),false,2.5,true)
		draw_rect(map.grow(-29.),Color("62462b"),false,1.2,true)
		R.corners(self,map.grow(-29.),Color("51331c"),76.)
		for i in 11:
			var x := 122.+i*180.
			draw_line(Vector2(x,37),Vector2(x,1129),Color("69553338"),1.4)
		for i in 6:
			var y := 135.+i*180.
			draw_line(Vector2(40,y),Vector2(2008,y),Color("69553338"),1.4)
		GIS.landscape(self,center,scale_map,1.7)
		_s(Vector2(278,134),"Sítio",52,R.PEN,L.TITLE)
		_s(Vector2(278,198),"Santa Mônica",54,R.PEN,L.TITLE)
		R.flourish(self,Vector2(278,227),154.,R.PEN)
		_s(Vector2(278,270),"LEVANTAMENTO   /   2006",24)
		Atlas.compass(self,Vector2(1809,224),103.)
		R.etch(self,R.Mark.RAVEN,Rect2(92,415,310,291),Color("303326"))
		R.etch(self,R.Mark.LETTERS,Rect2(1615,775,315,269),Color("413525"))
		R.flourish(self,Vector2(1786,1071),157.,R.PEN)
		_s(Vector2(1800,692),"Bosque Sul",52,R.INDIGO,R.HAND)
		R.seal(self,Vector2(306,928),77.,"SM",R.CARMINE,true)
		_s(Vector2(295,1063),"H. Mendes",56,R.INDIGO,R.HAND)
		for id in Atlas.PLATES:
			var anchor := center+GIS.xy(id)*scale_map
			var place:Rect2 = Atlas.PLATES[id][1]
			var box := Rect2(anchor+place.position*1.66,place.size*1.66)
			R.etch(self,Atlas.PLATES[id][0],box,R.PEN)
		for id in SitePlan.PLACES:
			var p := center+GIS.xy(id)*scale_map
			var chosen:bool = id in LogSheet.ROUTE
			draw_circle(p,13. if chosen else 7.,R.CARMINE,false,2.,true)
			if id in Atlas.LABEL_POS or chosen:
				var pos := p+Vector2(Atlas.LABEL_POS.get(id,Vector2(0,-20)))*1.67
				var s:String = SitePlan.PLACES[id][2]
				var face := L.face(L.ITALIC,720,0)
				var point := pos+Vector2(-face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,34).x*.5,12.)
				draw_string_outline(face,point,s,HORIZONTAL_ALIGNMENT_LEFT,-1,34,6,Color("ead8ac"))
				draw_string(face,point,s,HORIZONTAL_ALIGNMENT_LEFT,-1,34,R.PEN)
			if chosen:
				draw_arc(p,26.,.7,6.8,34,Color("8d291bd4"),3.6,true)

	func _booklet(id:String,r:Rect2,side:int) -> void:
		R.paper(self,r,Color("f5e3b9"),0)
		for j in 15:
			var pt := r.position+Vector2(16,66+26*j)
			draw_line(pt,pt+Vector2(291,0),Color("44554b55"),1.4)
		var title := "Antônio Reis" if id=="book" else "Helena"
		if side==1:
			title = "Rota 7" if id=="book" else "Biscoitos"
		_s(r.position+Vector2(160,49),title,32,R.CARMINE,R.HAND)
		var parts:PackedStringArray = C.content(id,false,false).body
		var quote := parts[0] if side==0 else parts[1]
		var face := L.face(R.HAND,610,0)
		var line := ""
		var y := r.position.y+91.
		for atom in quote.split(" "):
			if face.get_string_size(line+" "+atom,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x>278.:
				draw_string(face,Vector2(r.position.x+22.,y),line,HORIZONTAL_ALIGNMENT_LEFT,-1,25,R.INDIGO)
				line = ""
				y += 26.
			line += (" " if line!="" else "")+atom
		draw_string(face,Vector2(r.position.x+22.,y),line,HORIZONTAL_ALIGNMENT_LEFT,-1,25,R.INDIGO)
		if id=="book":
			R.seal(self,r.end-Vector2(68,64),36,"7",R.CARMINE)
		else:
			R.sun(self,r.end-Vector2(63,56),31.,R.CARMINE)

	func _draw() -> void:
		draw_rect(Rect2(0,0,W,H),Color("c9b88f"))
		_chart()
		draw_set_transform(Vector2(1,1182)-Vector2(73,317)*1.6,0,Vector2.ONE*1.6)
		PRINT.envelope(self,"trunk",false)
		draw_set_transform(Vector2.ZERO)
		for i in 4:
			_booklet("book" if i<2 else "recipe",Rect2(642.+349.*i,1184.,324,460),i%2)
		draw_set_transform(Vector2(52,1636)-Vector2(89,277)*1.18,0,Vector2.ONE*1.18)
		PRINT.sketch(self)
		draw_set_transform(Vector2.ZERO)
		for i in 4:
			var r := Rect2(514+i*379,1719,360,244)
			R.paper(self,r,Color("f7e1b9"),0)
			draw_rect(r.grow(-11),R.CARMINE,false,2.5)
			R.corners(self,r.grow(-11),R.CARMINE,32.)
			R.flourish(self,r.get_center()-Vector2(0,45),90.,R.CARMINE)
			_s(r.get_center()+Vector2(0,31),["Helena","Henrique","Clara","Lucas"][i],65,R.INDIGO,R.HAND)
			R.flourish(self,r.get_center()+Vector2(0,71),90.,R.CARMINE)

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		printerr("PrintBake needs a rendering device.")
		quit(2)
		return
	GameOptions.values.pt = true
	var press := SubViewport.new()
	press.size = Vector2i(W,H)
	press.disable_3d = true
	press.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(press)
	press.add_child(Plates.new())
	for i in 3:
		await RenderingServer.frame_post_draw
	var data := press.get_texture().get_image()
	var err := data.save_webp("res://assets/art/objetos.webp",true,.947)
	print("PRINT BAKE • ",data.get_size()," • ",error_string(err))
	quit(err)

