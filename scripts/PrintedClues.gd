class_name PrintedClues
extends RefCounted
## The illustrated paper is a material on the world prop. The original hit
## shapes, cabinet animations, pins and the baked room meshes are left intact.
const SHEET := preload("res://assets/art/objetos.webp")
const PAPER := preload("res://shaders/printed_paper.gdshader")
const FACE_UP := Basis(Vector3.RIGHT,-PI*.5)
const CARD := {"Helena":0,"Henrique":1,"Clara":2,"Lucas":3}
const MAP_SIZE := Vector2(2.594,1.481)
var envelope:MeshInstance3D
var thread:Node3D
var places:Array[MeshInstance3D] = []
var chart:MeshInstance3D
var drawing:MeshInstance3D
var leaves:Array[MeshInstance3D] = []
var _previous := ""
var _papers := {}

func _stock(piece:Rect2) -> ShaderMaterial:
	if _papers.has(piece):
		return _papers[piece]
	var stock := ShaderMaterial.new()
	stock.shader = PAPER
	stock.set_shader_parameter("sheet",SHEET)
	stock.set_shader_parameter("crop",Vector4(piece.position.x,piece.position.y,piece.size.x,piece.size.y)/2048.)
	_papers[piece] = stock
	return stock

func _object(parent:Node3D,label:String,mesh:Mesh,mat:Material,xf:Transform3D) -> MeshInstance3D:
	var prop := MeshInstance3D.new()
	prop.name = label
	prop.mesh = mesh
	prop.material_override = mat
	prop.transform = xf
	prop.layers = 9
	prop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(prop)
	return prop

func _leaf(parent:Node3D,label:String,size:Vector2,piece:Rect2,xf:Transform3D) -> MeshInstance3D:
	var plane := QuadMesh.new()
	plane.size = size
	return _object(parent,label,plane,_stock(piece),xf)

func _diary(parent:Node3D,pos:Vector3,yaw:float,first:int) -> void:
	var book := Transform3D(Basis(Vector3.UP,yaw),pos)
	for j in 2:
		var d := float(j*2-1)
		var leaf := book*Transform3D(Basis(Vector3.BACK,.093*d),Vector3(.102*d,.026,0))
		var frame := leaf*Transform3D(FACE_UP,Vector3(0,.0182,0))
		var region := Rect2(644.+349.*(first+j),1186.,320,456)
		leaves.append(_leaf(parent,"Folio"+str(j),Vector2(.202,.278),region,frame))

func _thread_point(i:int) -> Vector3:
	var place := SitePlan.point(LogSheet.ROUTE[i])
	return Vector3(place.x*.0043,-place.z*.0043,.054)

func _pinboard(board:Node3D) -> void:
	for child in board.get_children():
		if child is Label3D:
			child.hide()
	chart = _leaf(board,"Levantamento",MAP_SIZE,Rect2(2,2,2044,1164),Transform3D(Basis.IDENTITY,Vector3(0,0,.041)))
	thread = Node3D.new()
	thread.name = "FioDeHenrique"
	board.add_child(thread)
	var cotton := StandardMaterial3D.new()
	cotton.albedo_color = Color("ae3125")
	cotton.roughness = .85
	var pins := StandardMaterial3D.new()
	pins.albedo_color = Color("d42e17")
	pins.roughness = .23
	var bead := SphereMesh.new()
	bead.radius = .016
	bead.height = .032
	bead.radial_segments = 12
	bead.rings = 6
	for i in LogSheet.ROUTE.size():
		var pt := _thread_point(i)
		_object(board,"Alfinete"+str(i),bead,pins,Transform3D(Basis.IDENTITY,pt+Vector3.BACK*.012))
	for j in range(1,LogSheet.THREAD.size()):
		var a := _thread_point(LogSheet.THREAD[j-1])
		var b := _thread_point(LogSheet.THREAD[j])
		var delta := b-a
		var strand := CylinderMesh.new()
		strand.height = delta.length()
		strand.top_radius = .0037
		strand.bottom_radius = .0037
		strand.radial_segments = 6
		var xf := Transform3D(Basis(Quaternion(Vector3.UP,delta.normalized())),a.lerp(b,.5))
		_object(thread,"Trecho"+str(j),strand,cotton,xf)
	thread.hide()

func _place_region(person:String) -> Rect2:
	return Rect2(516.+379.*CARD[person],1721.,356.,240.)

func _dinner(room:Node3D) -> void:
	for child in room.get_children():
		if child is Label3D and child.text in ["H","P","C","L"]:
			child.hide()
	for i in 4:
		var side := -1. if i%2==0 else 1.
		var z := -.692 if i<2 else .692
		var center := Vector3(-4.532+.395*side,.828,-8.593+z)
		var dish := Transform3D(Basis(Vector3.UP,PI*.5*side),center)
		var xf := dish*Transform3D(FACE_UP,Vector3(.016,.0574,.002))
		places.append(_leaf(room,"Cartao"+str(i),Vector2(.146,.097),_place_region("Lucas"),xf))

func mount(road:Node3D,house:Node3D) -> void:
	_diary(road.get_node("Lodge"),Vector3(.036,.948,-1.008),-.166,0)
	_diary(house.get_node("Sideboard"),Vector3(-.351,1.176,.044),-.071,2)
	var deck := Transform3D(Basis(Vector3.RIGHT,-PI*.5+.207),Vector3(-.248,.973,2.225))
	envelope = _leaf(road.get_node("Car"),"Envelope",Vector2(.324,.206),Rect2(4.,1184.,605.,384.),deck)
	var refrigerator:Node3D = house.get_node("Refrigerator")
	for child in refrigerator.get_children():
		if child is Label3D and "NOV" in child.text:
			child.hide()
	var door := Transform3D(Basis(Vector3.UP,.639),Vector3(.504,.742,.454))
	drawing = _leaf(refrigerator,"Desenho",Vector2(.302,.396),Rect2(56,1639,399,355),door*Transform3D(Basis.IDENTITY,Vector3(-.52,.281,.073)))
	_dinner(house.get_node("DiningRoom"))
	_pinboard(house.get_node("EstateMap"))

func sync(data:ActState) -> void:
	envelope.visible = not data.has("trunk")
	thread.visible = data.has("map")
	var info:Dictionary = data.boards.get("seating",{})
	var key := str(info.get("values",[]),data.has("seating"))
	if key==_previous:
		return
	_previous = key
	var board := BenchPuzzle.new("seating",info)
	if data.has("seating"):
		board.digits = board.solution.duplicate()
	for i in 4:
		var person := board.token(i)
		places[i].material_override = _stock(_place_region(person))
		places[i].set_meta("place_card",person)

