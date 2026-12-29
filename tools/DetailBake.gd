extends SceneTree
## High-frequency PBR bake. Read only the v1 tile masters. Artwork, labels
## and cutout silhouettes are never resampled. Every pass starts from source.
const SOURCE := "res://tools/masters/"
const OUT := "res://assets/materials/"
# Horizontal grain stretch, normal slope, local value contrast, roughness spread.
const SURFACES := {
	"wood": Vector4(9.,.33,.074,.067),
	"plank": Vector4(12.,.32,.080,.081),
	"metal": Vector4(2.,.28,.046,.085),
	"stone": Vector4(1.,.47,.097,.081),
	"bark": Vector4(5.,.53,.125,.089),
	"brass": Vector4(4.,.15,.034,.084),
	"cloth": Vector4(1.,.27,.043,.060),
	"concrete": Vector4(1.,.36,.069,.060),
	"soil": Vector4(1.,.47,.088,.098),
	"gravel": Vector4(1.,.51,.101,.091),
	"brick": Vector4(1.,.42,.048,.061),
	"paper": Vector4(1.34,.14,.032,.042),
	"wallpaper": Vector4(1.61,.23,.049,.058),
	"glass": Vector4(2.,.030,.009,.032),
	"porcelain": Vector4(1.,.052,.016,.037),
	"tile": Vector4(1.,.080,.015,.040),
	"shingle": Vector4(1.,.29,.066,.065),
	"leaf": Vector4(1.2,.19,.033,.044),
	"dirt": Vector4(1.,.47,.075,.093),
	"paint": Vector4(7.,.27,.047,.080)
}
const HERO := ["plank","wood","metal"]
const MAPS := ["albedo","normal","orm"]

func _init() -> void:
	var requested := OS.get_cmdline_user_args()
	for key: String in SURFACES:
		if requested.size() > 0 and not key in requested:
			continue
		if not bake(key,2048 if key in HERO else 1024):
			quit(1)
			return
	quit()

func noise(n: int, factor: float, frequency: float, seed_number: int) -> PackedByteArray:
	var field := FastNoiseLite.new()
	field.seed = seed_number
	field.frequency = frequency
	field.fractal_octaves = 2
	field.fractal_gain = .38
	field.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	var image := field.get_seamless_image(roundi(n/factor),n,false,false,.16)
	image.convert(Image.FORMAT_L8)
	if image.get_width() != n:
		image.resize(n,n,Image.INTERPOLATE_CUBIC)
	return image.get_data()

func bake(key: String, n: int) -> bool:
	var started := Time.get_ticks_msec()
	var tiles: Array[PackedByteArray] = []
	var settings: Vector4 = SURFACES[key]
	for suffix: String in MAPS:
		var src := SOURCE + key + "_" + suffix + ".png"
		var tile := Image.load_from_file(src)
		if tile == null or tile.is_empty():
			push_error("Unreadable tile master "+src)
			return false
		if tile.get_width() >= n:
			print(key," preserved at ",tile.get_width())
			return true
		tile.convert(Image.FORMAT_RGB8)
		tile.resize(n,n,Image.INTERPOLATE_CUBIC)
		tiles.append(tile.get_data())

	var fibre := noise(n,settings.x,.29,hash(key)%99991)
	var grit := noise(n,1.,.43,(hash(key)+869)%99991)
	var height := PackedFloat32Array()
	height.resize(n*n)
	for i in height.size():
		var grain := fibre[i]/127.5-1.
		var pore := grit[i]/127.5-1.
		var micro := grain*.69+pore*.31
		# Pitted metal and gritty masonry have short steep valleys. Timber
		# instead splits along the horizontal growth rings of the source.
		if key in ["metal","stone","concrete","gravel","brick"]:
			micro -= smoothstep(.37,.78,pore)*.54
		elif key in ["wood","plank","bark","paint"]:
			micro -= smoothstep(.32,.76,grain)*.53
		elif key=="cloth":
			var x := i % n
			var y := floori(float(i)/n)
			micro += .23*sin(PI*.5*x)*sin(PI*.5*y)
		height[i] = micro

	var color := tiles[0]
	var normal := tiles[1]
	var packed := tiles[2]
	# A centred periodic derivative keeps the normal field continuous at UV 0/1.
	# The original macro normal, AO and metallic coverage survive the bake.
	for y in n:
		var above := posmod(y-1,n)*n
		var below := ((y+1)%n)*n
		for x in n:
			var i := y*n+x
			var p := i*3
			var dx := height[y*n+posmod(x-1,n)]-height[y*n+((x+1)%n)]
			var dy := height[below+x]-height[above+x]
			var v := Vector3(normal[p]/127.5-1.,normal[p+1]/127.5-1.,maxf(.025,normal[p+2]/127.5-1.))
			v = (v+Vector3(dx,dy,0)*settings.y).normalized()
			normal[p] = clampi(roundi((v.x+1.)*127.5),0,255)
			normal[p+1] = clampi(roundi((v.y+1.)*127.5),0,255)
			normal[p+2] = clampi(roundi((v.z+1.)*127.5),0,255)
			var shade := 1.+height[i]*settings.z
			for c in 3:
				color[p+c] = clampi(roundi(color[p+c]*shade),0,255)
			packed[p] = clampi(roundi(packed[p]*(1.-.048*maxf(0,-height[i]))),0,255)
			packed[p+1] = clampi(roundi(packed[p+1]-height[i]*settings.w*255.),6,255)
	for index in MAPS.size():
		var png := Image.create_from_data(n,n,false,Image.FORMAT_RGB8,tiles[index])
		var target: String = OUT + key + "_" + MAPS[index] + ".png"
		if png.save_png(target) != OK:
			push_error("Failed to save "+target)
			return false
	print(key,"  ",n," px  ",Time.get_ticks_msec()-started," ms")
	return true
