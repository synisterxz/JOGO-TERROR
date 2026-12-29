extends SceneTree
## Deterministic pulp, foxing and tide marks. Stored as one luminance channel.
## This is an offline tool, no per-frame procedural paper generation.
const W := 1184
const H := 812
var rng := RandomNumberGenerator.new()

func _init() -> void:
	rng.seed = 14112006
	var veins := FastNoiseLite.new()
	veins.seed = 703
	veins.frequency = .0037
	veins.fractal_octaves = 6
	var grain := FastNoiseLite.new()
	grain.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	grain.frequency = .082
	grain.fractal_octaves = 3
	grain.seed = 1411
	var paper := PackedByteArray()
	paper.resize(W*H)
	for y in H:
		for x in W:
			var f := grain.get_noise_2d(x,y)
			var cloud := veins.get_noise_2d(x,y)
			var distance := float(mini(mini(x,W-1-x),mini(y,H-1-y)))+2.7*f+7.*cloud
			var age := 15.*exp(-maxf(0.,distance)*.021) + 39.*exp(-maxf(0.,distance)*.22)
			var tide := 1.-smoothstep(-.57,-.38,cloud+f*.066)
			var dirt := tide*10.+7.*exp(-absf(cloud+.447+f*.097)*106.)
			var light := 234.+rng.randfn(0.,6.9)+12.*cloud+9.*f-age-dirt
			paper[y*W+x] = clampi(roundi(light),20,255)
	for i in 2100:
		var px := rng.randi_range(0,W-1)
		var py := rng.randi_range(0,H-1)
		var edge := mini(mini(px,W-1-px),mini(py,H-1-py))
		var radius := rng.randf_range(.15,1.35) if i%23!=0 else rng.randf_range(2.,7.)
		var depth := rng.randf_range(9.,76.)*(.48 if edge>50 else 1.)
		var r := ceili(radius*1.45)
		for dx in range(-r,r+1):
			for dy in range(-r,r+1):
				var x := px+dx
				var y := py+dy
				if x<0 or y<0 or x>=W or y>=H:
					continue
				var a := 1.-smoothstep(radius*.34,radius*1.4,Vector2(dx,dy*1.13).length()+rng.randf_range(-.4,.4))
				paper[y*W+x] = maxi(0,paper[y*W+x]-roundi(a*depth))
	var image := Image.create_from_data(W,H,false,Image.FORMAT_L8,paper)
	image.generate_mipmaps()
	var status := ResourceSaver.save(ImageTexture.create_from_image(image),"res://assets/art/fibras.res",ResourceSaver.FLAG_COMPRESS)
	print("FIBRES ",W," x ",H," • ",error_string(status))
	quit(status)

