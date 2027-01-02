extends RefCounted
## Tiny ornaments follow the notebook's existing engraving, paper and foil.
const L := preload("res://scripts/Letterpress.gd")
const R := preload("res://scripts/RelicArt.gd")
const KIT := preload("res://scripts/FieldKit.gd")
const PALE := Color("f4eddc")
const GREEN := Color("bfe6bc")
const RED := Color("f59d79")
const SMOKE := Color(.005,.013,.018,.88)

static func prompt(c:Control,h:NightHunt,alpha:float) -> void:
	if h.opportunity=="" or h.opportunity!=h.player.focus:
		return
	var line := GameOptions.text("Hold X   /   Force it   ·   Makes noise",
		"Segure X   /   Forçar   ·   Faz barulho")
	if h.exposing:
		line = GameOptions.text("Hold X   /   Expose the print","Segure X   /   Revelar com a luz")
		if not h.beam_aligned:
			line = GameOptions.text("F   /   Shine the light on the print","F   /   Ilumine a fotografia")
			if h.player.lamp.charge<.032:
				line = GameOptions.text("B   /   Replace the battery","B   /   Trocar a pilha")
	var f := h.force_time
	var tint := L.GOLD.lerp(GREEN if h.exposing else RED,smoothstep(.09,.74,f))
	R.ribbon(c,Rect2(-188,106,376,44),Color(SMOKE,.71*alpha))
	L.line(c,Vector2(0,134),line,18,Color(tint,alpha),L.BODY,590)
	if f>0.:
		c.draw_line(Vector2(-162,145),Vector2(162,145),Color(PALE,.35*alpha),1.71,true)
		c.draw_line(Vector2(-162,145),Vector2(-162+324*f,145),tint,2.11,true)
		c.draw_arc(Vector2.ZERO,31.,-PI*.5,TAU*f-PI*.5,48,tint,2.5,true)

static func reticle(c:Control,h:NightHunt) -> void:
	var weapon := h.gun
	if h.token.aim or weapon==null or not weapon.drawn() or not h.player.enabled:
		return
	if weapon.hit_time>0.:
		var alpha := smoothstep(0.,.113,weapon.hit_time)
		var tint := Color(L.GOLD if weapon.lethal else PALE,alpha)
		for i in 4:
			var q := Vector2.RIGHT.rotated(PI*.25+i*PI*.5)
			c.draw_line(q*9.,q*(21. if weapon.lethal else 16.),tint,2.03,true)
		if weapon.lethal:
			L.diamond(c,Vector2.ZERO,6.,tint,false)
	elif h.player.focus=="" and weapon.aim<.92 and weapon.reloading<=0.:
		var a := .73*(1.-weapon.aim)
		var r := 10.+12.*weapon.kick+3.3*h.player.rig.strength
		for i in 4:
			var q := Vector2.RIGHT.rotated(i*PI*.5)
			c.draw_line(q*r,q*(r+6.),Color(Color.BLACK,a*.6),3.2,true)
			c.draw_line(q*r,q*(r+6.),Color(PALE,a),1.44,true)

static func rounds(c:Control,h:NightHunt) -> void:
	var gun := h.gun
	var left:int = h.state.sidearm.rounds
	var reserve:int = h.state.sidearm.reserve
	var tint := RED if left<3 else L.GOLD
	R.shade(c,Rect2(-77,-46,260,86),SMOKE)
	for j in Sidearm.SIZE:
		var x := -25.+10.36*j
		var dye := Color(tint,1. if j<left else .24)
		c.draw_rect(Rect2(x,-5,6.,13.),dye)
		c.draw_arc(Vector2(x+3.,-6.),2.1,PI,TAU,10,dye,1.59,true)
		c.draw_line(Vector2(x,10),Vector2(x+6,10),dye,1.4)
	L.line(c,Vector2(74,11),"%02d"%left,30,tint,L.BODY,640)
	c.draw_line(Vector2(104,-12),Vector2(97,11),Color(L.GOLD,.61),1.44,true)
	L.line(c,Vector2(127,8),"%02d"%reserve,20,PALE,L.BODY,570)
	if gun.reloading>0.:
		var progress := 1.-gun.reloading/Sidearm.LOAD
		c.draw_line(Vector2(-25,19),Vector2(145,19),Color(PALE,.37),1.54,true)
		c.draw_line(Vector2(-25,19),Vector2(-25.+progress*170.,19),L.GOLD,2.08,true)
	elif left<3 and reserve>0:
		R.keycap(c,Vector2(-49,0),"R",1.,15)

static func status(c:Control,h:NightHunt,center:Vector2,unit:float,over_battery:bool) -> void:
	if not h.active or not h.player.enabled:
		return
	var width := c.size.x
	var height := c.size.y
	if h.roaming() and (h.lock.chasing or h.recharge>.0 or h.lock.remaining>0. or h.lock.distance<7.46):
		_discharge(c,h,unit,over_battery)
	if h.state.has("token"):
		_trajectory(c,h,unit)
		_pocket(c,h,unit)
	if h.gun.drawn():
		c.draw_set_transform(Vector2(width-198*unit,height-(125. if over_battery else 65.)*unit),0,Vector2.ONE*unit)
		rounds(c,h)
	if h.wounds>0 or h.warmth>.05:
		c.draw_set_transform(Vector2(68.*unit,height-109.*unit),0,Vector2.ONE*unit)
		R.shade(c,Rect2(-54,-41,291,79),Color(SMOKE,maxf(.87*h.warmth,.71 if h.wounds>0 else 0.)))
		for i in 3:
			var x := 6.+i*19.
			var lit := i<3-h.wounds
			var a := 1. if h.wounds>0 else h.warmth
			var tint := RED if not lit else (GREEN if h.safe else L.GOLD)
			L.diamond(c,Vector2(x,0),6.71,Color(tint,a),lit)
		if h.warmth>.05:
			L.line(c,Vector2(68,6),GameOptions.text("REFUGE","REFÚGIO") if h.state.indoors() else GameOptions.text("IN THE LIGHT","SOB A LUZ"),17,
				Color(GREEN,h.warmth),L.BODY,670,2,HORIZONTAL_ALIGNMENT_LEFT)
	if h.warn_time>0. and h.warning!="":
		c.draw_set_transform(Vector2(center.x,height-62.*unit),0,Vector2.ONE*unit)
		var a := smoothstep(0.,.39,h.warn_time)
		var size := 21
		var w := L.face(L.BODY,560,0).get_string_size(h.warning,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x+64.
		if w>width/unit*.71:
			size = 18
			w = L.face(L.BODY,560,0).get_string_size(h.warning,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x+37.
		R.ribbon(c,Rect2(-w*.5,-29,w,58),Color(SMOKE,.84*a))
		L.line(c,Vector2(0,7),h.warning,size,Color(L.GOLD,a),L.BODY,560)

static func _discharge(c:Control,h:NightHunt,unit:float,over_battery:bool) -> void:
	var space := (58. if over_battery else 0.)+(78. if h.gun.drawn() else 0.)
	c.draw_set_transform(Vector2(c.size.x-193.*unit,c.size.y-(66.+space)*unit),0,Vector2.ONE*unit)
	var ready := h.recharge<=0.
	var progress := 1.-h.recharge/NightHunt.RECHARGE
	var ink := L.GOLD if ready else PALE
	var label := GameOptions.text("FLASH","CLARÃO") if ready else "%d s"%ceili(h.recharge)
	R.shade(c,Rect2(-56,-39,248,78),Color(SMOKE,.78))
	R.keycap(c,Vector2(-18.,0.),"V",1. if ready else .53,16)
	L.line(c,Vector2(16.,6.),label,17,ink,L.BODY,640,1,HORIZONTAL_ALIGNMENT_LEFT)
	c.draw_arc(Vector2(126.,0),15.,0.,TAU,32,Color(ink,.19),1.4,true)
	if progress>.001:
		c.draw_arc(Vector2(126.,0),15.,-PI*.5,progress*TAU-PI*.5,32,ink,1.94,true)
	L.diamond(c,Vector2(126.,0),5.4,ink,ready)

static func _trajectory(c:Control,h:NightHunt,unit:float) -> void:
	var t := h.token
	if not t.aim and t.pulse<=.0:
		return
	var lens := h.player.lens
	var undo := c.get_global_transform_with_canvas().affine_inverse()
	c.draw_set_transform(Vector2.ZERO)
	var page := Rect2(Vector2.ZERO,c.size)
	if t.aim:
		var last := Vector2.INF
		for i in t.path.size():
			var q := t.path[i]
			if lens.is_position_behind(q) or not q.is_finite():
				continue
			var at:Vector2 = undo*lens.unproject_position(q)
			if not page.has_point(at) or at.distance_to(last)<7.*unit:
				continue
			if last.is_finite() and at.distance_to(last)<127.*unit:
				c.draw_line(last,at,Color(L.GOLD,.24),1.3*unit,true)
			last = at
			c.draw_circle(at,3.47*unit,Color(SMOKE,.57),true,-1.,true)
			c.draw_circle(at,1.92*unit,Color(PALE,.91),true,-1.,true)
	var goal := t.prediction if t.aim else t.landed_at
	if not goal.is_finite() or lens.is_position_behind(goal):
		return
	var mark:Vector2 = undo*lens.unproject_position(goal)
	if not page.has_point(mark):
		return
	c.draw_set_transform(mark,0.,Vector2.ONE*unit)
	if t.aim:
		var rim := RED if lens.global_position.distance_to(goal)<.34 else L.GOLD
		c.draw_arc(Vector2.ZERO,14.,0.,TAU,36,Color(SMOKE,.69),4.53,true)
		c.draw_arc(Vector2.ZERO,14.,0.,TAU,36,rim,1.6,true)
		L.diamond(c,Vector2.ZERO,5.3,rim,true)
		for j in 4:
			var d := Vector2.RIGHT.rotated(j*PI*.5)
			c.draw_line(d*17.,d*21.,rim,1.7,true)
	else:
		for j in 2:
			var radius := 9.+(1.-t.pulse)*39.-j*13.
			if radius>4.:
				c.draw_arc(Vector2.ZERO,radius,0.,TAU,40,Color(L.GOLD,t.pulse*.96),1.73,true)

static func _pocket(c:Control,h:NightHunt,unit:float) -> void:
	var t := h.token
	var ear:EchoHunter
	for foe in h.foes:
		if is_instance_valid(foe) and foe.listener and foe.mode!=EchoHunter.Mode.FALL:
			ear = foe
			break
	var a := 1. if t.aim or ear or h.hunting() else smoothstep(0.,.45,t.show_time)
	if a<=0.:
		return
	var wide := c.size.x/unit>1200.
	var o := Vector2(79.*unit,c.size.y-(181. if wide else 238.)*unit)
	c.draw_set_transform(o,0.,Vector2.ONE*unit)
	var color := Color(RED if t.jammed>0. else L.GOLD,a)
	var ready := t.cooldown<=0.
	var text := GameOptions.text("TOSS","JOGAR")
	if t.jammed>0.:
		text = GameOptions.text("TOO CLOSE","PERTO DEMAIS")
	elif not ready:
		text = "%d s"%ceili(t.cooldown)
	elif t.aim:
		text = GameOptions.text("RELEASE","SOLTE")
	var visible_sound := is_instance_valid(ear)
	var height := 127. if visible_sound else 84.
	R.shade(c,Rect2(-61,44.-height,308,height),Color(SMOKE,.81*a))
	KIT.icon(c,"token",Vector2.ZERO,38.,Color(color,a*(1. if ready else .47)))
	var charge := 1.-t.cooldown/TokenFlight.WAIT if not ready else (t.held/.71 if t.aim else 1.)
	c.draw_arc(Vector2.ZERO,22.,0.,TAU,48,Color(PALE,.18*a),1.17,true)
	if charge>.004:
		c.draw_arc(Vector2.ZERO,22.,-PI*.5,minf(charge,1.)*TAU-PI*.5,48,
				Color(color,a*(1. if t.aim or not ready else .4)),2.03,true)
	R.keycap(c,Vector2(48,0),"G",a*(1. if ready else .51),16)
	L.line(c,Vector2(75,6),text,16,Color(PALE,a),L.BODY,630,1,HORIZONTAL_ALIGNMENT_LEFT)
	if not visible_sound:
		return
	var drawn_away := ear.diverted>0.
	var loud := ear.seen or ear.mode in [EchoHunter.Mode.TELL,EchoHunter.Mode.RUSH]
	var tint := GREEN if drawn_away else (RED if loud or h.noise>.25 else PALE)
	var hint := GameOptions.text("QUIET","SILÊNCIO")
	if drawn_away:
		hint = GameOptions.text("DISTRACTED","DISTRAÍDA")
	elif loud:
		hint = GameOptions.text("SHE HEARD","ELA OUVIU")
	elif h.noise>.25:
		hint = GameOptions.text("NOISE","BARULHO")
	for i in 9:
		var x := i*5.-20.
		var phase := (sin(float(i)*1.53+h._clock*19.3) if GameOptions.values.motion else sin(i*1.53))
		var amp := 1.41+h.noise*(.62+.36*phase)*(13.-absf(x)*.426)
		c.draw_line(Vector2(x,-45.-amp),Vector2(x,-45.+amp),tint,2.27,true)
	L.line(c,Vector2(36,-39),hint,16,tint,L.BODY,640,1,HORIZONTAL_ALIGNMENT_LEFT)
