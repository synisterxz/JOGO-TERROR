extends "res://tools/Props.gd"
## Local forward of a creature is +Z. Articulated pieces are baked independently
## so the live poses can place hands, feet, masks and jaws on the terrain.
const BONE := 80
const TAR := 81
const COAT := 82
const STEEL := 83
const VOID := 84
const AMBER := 85
const ICE := 86
const RAD := 87
const LAMP := 88
const LINER := 89
const RED := Color("9c3728")
const TEA := Color("936e4d")
const WORN := Color("d6b789")
const BRONZE := Color("d2ad68")
const COAL := Color("312c2c")

func prepare(title:String) -> void:
	begin(title)
	props()
	rng.seed = 14112006
	var names := ["bisque","marsh","wax","blueing"]
	for j in names.size():
		var surface := ORMMaterial3D.new()
		var path:String = "res://assets/night/"+names[j]+"_"
		surface.resource_name = names[j]
		surface.albedo_texture = load(path+"albedo.png")
		surface.orm_texture = load(path+"orm.png")
		surface.normal_enabled = true
		surface.normal_texture = load(path+"normal.png")
		surface.normal_scale = [.94,.83,.65,.54][j]
		surface.vertex_color_use_as_albedo = true
		surface.ao_enabled = true
		surface.ao_light_affect = .37
		surface.clearcoat_enabled = true
		surface.clearcoat = [.44,.91,.39,.46][j]
		surface.clearcoat_roughness = [.33,.15,.41,.36][j]
		surface.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		surface.cull_mode = BaseMaterial3D.CULL_DISABLED
		mats[BONE+j] = surface
	for j in 6:
		var m := StandardMaterial3D.new()
		var dye:Color = [Color("0e0808"),Color("ffb75d"),Color("97ede9"),Color("85f4ba"),Color("ffe4ad"),Color("541916")][j]
		m.vertex_color_use_as_albedo = true
		m.albedo_color = dye
		m.roughness = .36 if j!=0 else .88
		if j in [1,2,3,4]:
			m.emission_enabled = true
			m.emission = dye
			m.emission_energy_multiplier = [0.,6.,4.2,1.6,9.6,0.][j]
		mats[VOID+j] = m

func pivot(title:String,where:Vector3,parent:Node3D=null) -> Node3D:
	return group(title,where,0.,parent,9)

func strand(k:int,pts:Array,thick:Array,tint:Color=W,n:=7) -> void:
	for j in pts.size()-1:
		tube(k,pts[j],pts[j+1],thick[j],thick[j+1],tint,n,false)
		if j>0:
			orb(k,pts[j],Vector3.ONE*float(thick[j])*1.025,tint,n,5)

func cord(k:int,a:Vector3,b:Vector3,slack:float,w:float,tint:=W,steps:=13) -> void:
	var last := a
	for i in range(1,steps+1):
		var f := float(i)/steps
		var p := a.lerp(b,f)-U*(sin(f*PI)*slack)
		tube(k,last,p,w,w,tint,7,false)
		last = p

func teeth(row:Vector3,span:float,curve:float,sign_y:float,count:int,length:float,girth:float) -> void:
	for i in count:
		var f := (float(i)/(count-1))*2.-1.
		var a := row+Vector3(f*span,.004*sin(f*12.),-f*f*curve)
		var h := length*rand(.54,1.15)
		if i==1 or i==count-2:
			h *= 1.65
		var b := a+Vector3(-f*.004,h*sign_y*.7,.003)
		var c := a+Vector3(-f*.008,h*sign_y,-.004)
		tube(BONE,a,b,girth*rand(.79,1.04),girth*.56,Color("c19a77"),8)
		tube(BONE,b,c,girth*.57,.0008,Color("efdec0"),8)

func form(k:int,profile:Array,col:Color=W,sides:=28,flutes:=0,amount:=0.,ragged:=0.,warp:=false,opening:=0.) -> void:
	# (height, width radius, depth radius, forward offset), bottom to top.
	# The biased UV seam sits on the back, out of sight from the front.
	var rings:Array[PackedVector3Array] = []
	var colors:Array[PackedColorArray] = []
	for j in profile.size():
		var row := PackedVector3Array()
		var shade := PackedColorArray()
		var layer:Vector4 = profile[j]
		var v := float(j)/(profile.size()-1)
		for i in sides:
			var t := (float(i)/sides-.5)*TAU
			if opening>0.:
				var split := opening*(1.-smoothstep(.37,.94,v))
				if i==sides/2:
					split = 0.
				t = signf(t)*split+t*(1.-split/PI)
			var rib := 0.
			if flutes>0:
				rib = amount*(sin(t*flutes+v*.97)+.42*sin(t*(flutes+4)-v*1.32)+.24*sin(t*3+v*4.))
			var a := Vector3(sin(t)*(layer.y+rib),layer.x,cos(t)*(layer.z+rib)+layer.w)
			var dye := col*(1.+rib*2.7)
			if ragged>0.:
				var torn := absf(sin(t*11.19+.82)*.48+sin(t*37.74)*.26+sin(t*4.2)*.26)
				if j==0:
					a.y += ragged*(torn+(.97*pow(maxf(0.,cos(t)),5.) if opening==0. else 0.))
				elif j==1:
					a.y += ragged*.4*torn
				dye = col.lerp(TEA,.62*pow(1.-v,5.)*torn)
			if warp:
				var eye := Vector2((absf(a.x)-.065)/.052,(a.y-.018-absf(a.x)*.16)/.044)
				var depression := exp(-eye.length_squared()*1.58)*smoothstep(.03,.105,a.z)
				var ridge := exp(-pow(a.x/.026,2.)-pow((a.y+.011)/.057,2.))*smoothstep(.04,.15,a.z)
				a.z += ridge*.047-depression*.064
				dye = dye.lerp(Color("170d0b"),minf(1.,depression*1.51))
				if a.z>.1 and a.y<.016:
					var tear := maxf(0.,1.-absf(absf(a.x)-.066-.008*sin(a.y*43.))/.009)
					dye = dye.lerp(Color("5c2019"),tear*.92)
			dye.a=1.
			row.append(a)
			shade.append(dye)
		rings.append(row)
		colors.append(shade)
	var surf := _surface(k)
	for j in range(rings.size()-1):
		for i in sides:
			if opening>0. and i in [sides/2-1,sides/2]:
				continue
			for idx in [0,2,1,0,3,2]:
				var jj := j+int(idx>1)
				var raw := i+int(idx==2 or idx==1)
				var ii := raw%sides
				var dx := rings[jj][(ii+1)%sides]-rings[jj][posmod(ii-1,sides)]
				var dy := rings[mini(jj+1,rings.size()-1)][ii]-rings[maxi(jj-1,0)][ii]
				var normal := dx.cross(dy).normalized()
				var uv := Vector2(float(raw)/sides,1.-float(jj)/(rings.size()-1))
				_point(surf,rings[jj][ii],normal,uv,colors[jj][ii])

func band(k:int,p:Vector3,rx:float,rz:float,w:float,col:=W,n:=24) -> void:
	var last := p+F*rz
	for j in range(1,n+1):
		var angle := TAU*j/n
		var pt := p+Vector3(rx*sin(angle),0,rz*cos(angle))
		tube(k,last,pt,w,w,col,6,false)
		last=pt

func rivet(p:Vector3,w:float) -> void:
	tube(19,p-F*.002,p+F*w*.37,w,w*.85,BRONZE,10)
	beam(VOID,p+Vector3(-w*.6,-w*.25,w*.39),p+Vector3(w*.6,w*.25,w*.39),w*.23,w*.12)

func prong(side:float,base:Vector3,scale_factor:float,turn:float) -> void:
	push(base,turn)
	var last := O
	var path := [O,Vector3(.064,.077,-.054),Vector3(.158,.158,-.136),Vector3(.196,.289,-.158),Vector3(.18,.394,-.098),Vector3(.209,.486,-.083)]
	for j in range(1,path.size()):
		var p:Vector3=path[j]*Vector3(side,1.,1.)*scale_factor
		var w := scale_factor*(.047-j*.00752)
		tube(BONE,last,p,w,w*.65,TEA.lerp(WORN,j*.157),9)
		if j<5:
			orb(BONE,p,Vector3.ONE*w*.79,TEA.lerp(WORN,j*.17),9,5)
		if j in [2,3,4]:
			var s := -1. if j==4 else 1.
			var a := last.lerp(p,.65)
			strand(BONE,[a,a+Vector3(s*side*.089,.053,.04)*scale_factor,a+Vector3(s*side*.144,.14,.054)*scale_factor],[w*.82,w*.48,.001],WORN)
		last=p
	pop()
