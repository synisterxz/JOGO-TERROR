shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform float revealed : hint_range(0.,1.) = 0.;
uniform int plate = 0;
uniform float aspect = 1.44;
uniform vec4 phosphor : source_color = vec4(.66, .99, .92, 1.);

float grain(vec2 p) {
	vec3 u = fract(vec3(p.xyx) * .1031);
	u += dot(u, u.yzx + 33.33);
	return fract((u.x + u.y) * u.z);
}

float stroke(vec2 p, vec2 a, vec2 b, float r) {
	vec2 u=p-a;
	vec2 v=b-a;
	return length(u-v*clamp(dot(u,v)/dot(v,v),0.,1.))-r;
}

float palm(vec2 p) {
	vec2 q = vec2(.963*p.x+.267*p.y,.963*p.y-.267*p.x);
	float d = length((q - vec2(0.,.071))*vec2(1.04,.884))-.16;
	d = min(d,stroke(q,vec2(-.105,.085),vec2(-.236,-.015),.041));
	d = min(d,stroke(q,vec2(-.119,-.051),vec2(-.169,-.259),.031));
	d = min(d,stroke(q,vec2(-.042,-.066),vec2(-.045,-.347),.036));
	d = min(d,stroke(q,vec2(.043,-.049),vec2(.079,-.303),.034));
	d = min(d,stroke(q,vec2(.123,-.009),vec2(.185,-.208),.029));
	d = min(d,stroke(q,vec2(.046,.194),vec2(.065,.317),.069));
	return d;
}

float stairs(vec2 p) {
	float d = stroke(p,vec2(-.229,-.298),vec2(-.229,.31),.009);
	d = min(d,stroke(p,vec2(.211,-.298),vec2(.211,.31),.009));
	d = min(d,stroke(p,vec2(-.229,-.298),vec2(.211,-.298),.009));
	d = min(d,stroke(p,vec2(-.315,-.093),vec2(.299,-.079),.014));
	d = min(d,length(p-vec2(.156,.041))-.024);
	for(int j=0; j<5; j++) {
		float f = float(j)/5.;
		vec2 k = vec2(-.215 + f*.328,.296-f*.196);
		d = min(d,stroke(p,k,k+vec2(.068,0.),.006));
		d = min(d,stroke(p,k+vec2(.068,0.),k+vec2(.068,-.041),.006));
	}
	return d;
}

void fragment() {
	vec2 p = (UV-.5)*vec2(aspect,1.);
	float n = grain(floor(UV*vec2(381.,236.)));
	float blot = grain(floor(UV*vec2(63.,48.)));
	float m = clamp(revealed,0.,1.);
	float sweep = 1.-smoothstep(m*1.37-.24,m*1.37-.067,UV.y+.084*blot);
	float paper = .52+.48*n;
	vec2 hand_at = vec2(plate==1 || plate==3 ? -.204 : .21, .024);
	float mark = palm((p-hand_at)*1.018);
	float scratches = abs(fract(length(p-hand_at+vec2(.045,-.029))*58.+.076*n)-.54);
	float fingers = 1.-smoothstep(-.011,.006,mark+.019*(blot-.5));
	fingers *= .64+.36*smoothstep(.02,.204,scratches);
	float sketch = stairs((p+hand_at)*1.32);
	float line = 1.-smoothstep(.0,.007,sketch+.007*(n-.49));
	float gash=1.;
	for(int j=0;j<4;j++) {
		float a=float(j);
		vec2 from = hand_at+vec2(.087*a-.129,.093);
		vec2 to = from+vec2(.024+.021*a,.211-.041*sin(1.7*a+float(plate)));
		gash = min(gash,stroke(p,from,to,.0033));
	}
	float drips=1.-smoothstep(.0,.005,gash+.004*(blot-.5));
	float image=max(drips*.82,max(fingers,line));
	float gleam = smoothstep(.497,.81,m);
	float edge = 1.-smoothstep(.42,.5,length(p-hand_at));
	float lit = smoothstep(.0,.075,m);
	ALBEDO = vec3(.004,.016,.019);
	EMISSION = phosphor.rgb*(image*paper*(1.06+gleam*1.99)+.025);
	ALPHA = lit*clamp(sweep*(.47 + image*paper*.64) + .206*edge,0.,.949);
}
