class_name SitePlan
extends RefCounted
## Survey coordinates in metres. The front threshold is the local origin.
## The trail mesh and the paper map both use these control points.
const BOUNDS := 150
const WELL := Vector2(-22,43)
const SHED := Vector2(81,7)
const CAR := Vector2(6.4,136)
const BOOTH := Vector2(-10,80)
const GATE := Vector2(-2.184,63)
const ROUTES := [
	[[8,155],[6,136],[5,124],[0,113],[-4,103],[-4,84],[-2,63],[-1,51],[-3,36],[-4.4,23],[-3.5,15],[0,7],[0,2]],
	[[4,130],[-4,125],[-5,120],[0,113],[13,117],[21,129],[43,139],[74,134],[95,121],[102,105],[92,88],[73,84],[52,92],[25,90],[12,81],[-3,81],[-10,82],[-43,91],[-67,83],[-91,80],[-115,94],[-121,115],[-101,136],[-78,131],[-63,113],[-36,110],[-21,116],[-4,103]],
	[[-101,136],[-56,140],[-24,134],[-4,125]],
	[[102,105],[125,103],[136,84],[124,73],[74,75],[52,92]],
	[[-1,52],[17,46],[30,36],[47,38],[62,27],[75,25],[81,12],[87,10],[113,17],[132,7],[136,-22],[127,-42],[104,-49],[81,-39],[66,-39],[36,-56],[21,-35],[0,-26],[-24,-23],[-45,-33],[-49,-58],[-74,-65],[-106,-57],[-124,-27],[-131,5],[-121,21],[-96,27],[-71,24],[-52,40],[-34,46],[-22,43],[-13,47],[-1,52]],
	[[81,12],[65,11],[50,16],[32,8],[17,8],[7,5],[0,6],[-8,5],[-18,15],[-24,28],[-22,43]],
	[[-18,15],[-45,6],[-60,14],[-71,24],[-85,-1],[-124,-27],[-134,-62],[-124,-107],[-105,-125],[-79,-96],[-69,-82],[-49,-58],[-26,-73],[8,-69],[36,-56],[53,-82],[73,-97],[80,-124],[112,-117],[132,-115],[136,-81],[127,-42]],
	[[-79,-96],[-65,-121],[-47,-135],[-15,-135],[18,-116],[38,-131],[60,-132],[80,-124]],
	[[18,-116],[9,-95],[8,-69],[1,-49],[0,-26]],
	[[73,-97],[85,-76],[104,-49],[95,-17],[81,10]],
	[[-24,-23],[-46,-9],[-45,6]],
	[[0,-26],[11,-18],[17,8]],[[0,-26],[-14,-17],[-18,15]],
	[[113,17],[114,34],[102,47],[78,49],[62,27]],
	[[-121,21],[-115,42],[-96,47],[-71,24]],
	[[-67,83],[-63,113]],[[-4,103],[22,106],[25,90]],
	[[132,-115],[123,-134],[86,-139],[60,-132]]
]
const PLACES := {
	"radio":[6.4,136,"Carro","Car"], "book":[-10,80,"Guarita","Lodge"],
	"chapel":[-115,94,"Capela","Chapel"],"wash":[43,139,"Lavanderia","Washhouse"],
	"stop":[102,105,"Ponto","Bus stop"],"gate":[-2.184,63,"Portão","Gate"],
	"front":[0,0,"Casa","House"],"well":[-22,43,"Poço","Well"],
	"shed":[81,7,"Galpão","Shed"],"generator":[87,10,"Gerador","Generator"],
	"east":[127,-42,"Linha leste","East line"],"north":[18,-116,"Linha norte","North line"],
	"west":[-124,-27,"Linha oeste","West line"],
	"rain":[-79,-96,"Pluviômetro","Rain gauge"],"pump":[-96,27,"Bomba","Pump"],
	"station":[-15,-135,"Plataforma","Platform"],"school":[112,-117,"Escola","School"],
	"camp":[36,-56,"Fogueira","Campfire"],"glass":[-49,-58,"Estufa","Greenhouse"],
	"bridge":[-63,113,"Ponte","Bridge"], "hive":[-105,-125,"Apiário","Apiary"],
	"wreck":[-115,42,"Trator","Tractor"],"beacon":[136,84,"Antena","Aerial"],
	"pier":[102,47,"Represa","Reservoir"],"mill":[80,-124,"Moinho","Windmill"],
	"kiln":[-45,6,"Olaria","Kiln"],"cross":[-24,134,"Cruzeiro","Wayside cross"]
}
const HEIGHTS := {"east":1.9,"north":3.8,"west":-1.7,"rain":2.0,"pump":-1.55,
	"station":3.1,"school":2.8,"camp":1.6,"glass":-.8,"chapel":1.7,"stop":.4,
	"wash":-.9,"bridge":-.85,"hive":3.2,"wreck":-.3,"beacon":1.45,"pier":-1.25,
	"mill":4.3,"kiln":-.9,"cross":.8}

static func point(id: String) -> Vector3:
	var place: Array = PLACES[id]
	return Vector3(place[0],float(HEIGHTS.get(id,0.0)),place[1])

static func curves() -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	for route in ROUTES:
		var poly := PackedVector2Array()
		var pts := PackedVector2Array()
		for coord in route:
			pts.append(Vector2(coord[0],coord[1]))
		for i in pts.size()-1:
			var a := pts[i]
			var b := pts[i+1]
			for j in 6:
				poly.append(a.cubic_interpolate(b,pts[maxi(i-1,0)],pts[mini(i+2,pts.size()-1)],j/6.))
		poly.append(pts[-1])
		result.append(poly)
	return result

static func room(p: Vector3) -> String:
	if p.z > -.22:
		return "porch"
	if p.y>3.28:
		if p.x< -6.813:
			return "darkroom" if p.z< -13.489 else "piano"
		if p.x>6.813:
			return "switch" if p.x>9.93 and p.z> -14.113 else "study_east"
		if p.z< -14.17:
			if absf(p.x)<4.54:
				return "loft"
			return "west_return" if p.x<0. else "east_return"
		if p.z< -9.571:
			return "gallery"
		if absf(p.x)<2.896:
			return "landing"
		return "clara" if p.x>0. else "parents"
	if p.x< -6.813:
		return "winter" if p.z> -11. else "laundry"
	if p.x>6.813:
		return "switch" if p.x>9.93 and p.z> -14.113 else "boiler"
	if p.x < (-2.598 if p.z< -3.819 and p.z> -6.1 else -2.2):
		return "living" if p.z > -6.1 else ("dining" if p.z > -11 else "kitchen")
	if p.x > 2.2:
		return "office" if p.z > -6.3 else ("bath" if p.z > -10.6 else "service")
	return "hall" if p.z > -4.2 else "passage"

static func in_shed(p: Vector3) -> bool:
	return absf(p.x-SHED.x)<2.66 and absf(p.z-SHED.y)<2.49

static func in_booth(p: Vector3) -> bool:
	return absf(p.x-BOOTH.x)<2.01 and absf(p.z-BOOTH.y)<1.96
