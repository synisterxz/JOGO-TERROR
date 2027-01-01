extends SceneTree
## Tileable height fields for the apparitions, oiled wool, lace and blued metal.
## Run before the first NightForge bake. No external artwork is required.
const S := 1024
const PATH := "res://assets/night/"
var seed_value := 1914

func noise(freq:float, cellular:=false) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = seed_value
	seed_value += 3
	n.frequency = freq
	n.fractal_octaves = 3
	n.fractal_gain = .44
	if cellular:
		n.noise_type = FastNoiseLite.TYPE_CELLULAR
		n.fractal_type = FastNoiseLite.FRACTAL_NONE
		n.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN
		n.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	return n

func sample(n:FastNoiseLite,x:float,y:float,u:float,v:float,width:float=1024.,height:float=1024.) -> float:
	return lerpf(lerpf(n.get_noise_2d(x,y),n.get_noise_2d(x-width,y),u),
		lerpf(n.get_noise_2d(x,y-height),n.get_noise_2d(x-width,y-height),u),v)

func bake(kind:String) -> void:
	var field := noise(.006)
	var detail := noise(.039)
	var vein := noise(.011 if kind=="bisque" else .021,true)
	var small := noise(.168)
	var dye := Image.create_empty(S,S,false,Image.FORMAT_RGBA8 if kind=="lace" else Image.FORMAT_RGB8)
	var relief := Image.create_empty(S,S,false,Image.FORMAT_RF)
	var orm := Image.create_empty(S,S,false,Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value+836
	for j in S:
		var y := float(j)
		var v := smoothstep(0.,1.,y/S)
		var warp := sin(y*TAU/S*105.)
		for i in S:
			var x := float(i)
			var u := smoothstep(0.,1.,x/S)
			var a := sample(field,x,y,u,v)
			var b := sample(detail,x,y,u,v)
			var f := sample(small,x,y,u,v)
			var grain := rng.randf()-.5
			var t := sample(vein,x+a*51.+b*3.,y+b*6.+a*31.,u,v)+1.
			var fissure := 1.-smoothstep(.002,.024,t)
			var edge := 1.-smoothstep(.01,.08,t)
			var d := clampf(.53+a*.84+b*.48+grain*.12,0.,1.)
			var spot := smoothstep(.61,.8,f+grain*.64)
			var rough := .6
			var ao := 1.
			var metal := 0.
			var h := .5
			var c := Color.WHITE
			match kind:
				"bisque":
					var stain := smoothstep(.57,.99,d)
					c = Color("f3e7cb").lerp(Color("ad8760"),d*.46)
					c = c.lerp(Color("61402a"),stain*.83)
					c = c.lerp(Color("331d12"),fissure*.92+edge*.083)
					c *= 1.+f*.07+grain*.101-spot*.38
					rough = .31+stain*.41+edge*.21+f*.09
					ao = 1.-edge*.25-spot*.31
					h = .57-.129*fissure-.043*edge+.058*b+.015*grain-.057*spot
				"marsh":
					var muscle := sample(detail,x*1.54+b*5.,y*.18+a*7.,u,v,S*1.54,S*.18)
					var sinew := smoothstep(-.14,.72,muscle-.45*b)
					c = Color("130f19").lerp(Color("6b4940"),sinew*.84+d*.16)
					c = c.lerp(Color("271619"),edge*.75).lerp(Color("988269"),spot*.53)
					c *= 1.+.26*f+.16*grain+.21*a
					rough = .22+.22*d-.096*sinew+edge*.14
					ao = .71+.29*sinew-.23*edge
					h = .34+sinew*.31+b*.12+grain*.035-edge*.114+spot*.053
				"wax":
					var fibre := cos(x*TAU/S*128.+b*.82)
					var nap := absf(warp*.6-fibre*.4)
					var seam := 1.-smoothstep(.3,2.1,absf(fposmod(x+3.*a,256.)-128.))
					var faded := smoothstep(.64,.92,d+f*.117)
					c = Color("191f22").lerp(Color("4c5955"),d)
					c = c.lerp(Color("807156"),faded*.8)*(.78+.31*nap+.19*grain-.24*seam)
					h = .34+.106*nap+.16*d+grain*.04-seam*.095
					rough = .43+.18*d+.16*nap+f*.104
					ao = .91-.24*seam+.081*fibre
				"lace":
					# Woven diamonds and brocade flowers, frayed holes along the hem.
					var ux := TAU*x/S
					var uy := TAU*y/S
					var grid := absf(cos(ux*44.+.88*b)*cos(uy*53.+.63*f))
					var brocade := absf(cos(ux*6.+.32*sin(uy*4.))*cos(uy*8.+.3*sin(ux*12.)))
					var line := 1.-smoothstep(.015,.12,absf(brocade-.39-.044*b))
					var knot := smoothstep(.84,.91,brocade)
					var mesh := smoothstep(.34,.86,grid+grain*.09)
					var thread := clampf(knot+.74*line+.31*mesh,0.,1.)
					var wet := smoothstep(.24,.88,.5+a*.83+b*.48)
					var tear := smoothstep(.64,.76,a+b*.65+f*.25)
					c = Color("261924").lerp(Color("796263"),d)
					c = c.lerp(Color("c79973"),thread*.61)
					c *= (1.01+.17*grain+.14*f)*(1.-wet*.48)
					c.a = clampf(.37+grid+.78*line+.4*knot+f*.22-tear*1.6,.0,1.)
					ao = .87+.14*thread-.316*tear
					rough = .69-.42*wet-.065*line+.08*grain
					h = .28+.13*d+.114*thread+.043*mesh-.062*tear+.032*f
				"blueing":
					var striation := sample(small,x*.04,y*1.75,u,v,S*.04,S*1.75)
					var bare := smoothstep(.56,.84,striation+.32*grain+a*.54)
					var oxide := smoothstep(.67,.93,b*.54+d*.6)
					c = Color("37414b").lerp(Color("a4a698"),bare)
					c = c.lerp(Color("75442c"),oxide*.64)*(.92+striation*.33+grain*.11)
					metal = .87-.23*oxide
					rough = .31+.11*striation+.14*d-.23*bare
					h = .56-.029*bare+striation*.017+.013*grain-.023*spot
			dye.set_pixel(i,j,c)
			orm.set_pixel(i,j,Color(ao,rough,metal))
			relief.set_pixel(i,j,Color(h,0,0))
	var normal := Image.create_empty(S,S,false,Image.FORMAT_RGB8)
	var strength := 3.1 if kind!="wax" else 1.84
	for j in S:
		for i in S:
			var dx := relief.get_pixel((i+S-1)%S,j).r-relief.get_pixel((i+1)%S,j).r
			var dy := relief.get_pixel(i,(j+1)%S).r-relief.get_pixel(i,(j+S-1)%S).r
			var n := Vector3(dx*strength,dy*strength,1.).normalized()
			normal.set_pixel(i,j,Color(.5+.5*n.x,.5+.5*n.y,.5+.5*n.z))
	for item in [["albedo",dye],["normal",normal],["orm",orm]]:
		var path:String = PATH+kind+"_"+item[0]+".png"
		var error:Error = item[1].save_png(path)
		if error!=OK:
			printerr("Cannot save ",path)
			quit(1)
			return
	print("NIGHT PBR ",kind," ",S,"x",S)

func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PATH))
	var requested := OS.get_cmdline_user_args()
	for kind in ["bisque","marsh","wax","blueing","lace"]:
		if requested.is_empty() or kind in requested:
			bake(kind)
		else:
			seed_value += 12
	quit()
