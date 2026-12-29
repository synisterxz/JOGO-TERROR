shader_type sky;
uniform vec3 moon = vec3(0.225, 0.376, -0.899);
uniform vec3 strike_dir = vec3(-0.68, 0.18, -0.71);
uniform float flash_energy = 0.0;
uniform float cloud_phase = 0.0;
float hash(vec2 p) {
	vec3 a = fract(vec3(p.xyx) * vec3(.1031,.103,.0973));
	a += dot(a, a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
float fbm(vec2 p) {
	float a = .51;
	float s = 0.;
	for (int i=0; i<6; i++){
		s += a*n(p);
		a *= .51;
		p = mat2(vec2(1.65,1.27),vec2(-1.27,1.65))*p+7.37;
	}
	return s;
}
void sky(){
	vec3 v = EYEDIR;
	float y = max(.02, v.y);
	vec2 p = 1.77*v.xz/(.17+y) + vec2(cloud_phase, .23*cloud_phase);
	float clouds = fbm(p+1.7*fbm(p*.5));
	float d = length(v-normalize(moon));
	float haze = exp(-d*5.45);
	float disc = 1.-smoothstep(.031,.034,d);
	float veil = smoothstep(.22,.76,clouds);
	vec3 top = vec3(.011,.026,.05);
	vec3 horizon = vec3(.085,.144,.195);
	vec3 sky_light = mix(horizon,top,smoothstep(.0,.72,y));
	sky_light *= .44 + .96*(1.-veil);
	sky_light += vec3(.59,.78,.96)*haze*(.25+1.37*(1.-veil));
	sky_light += vec3(2.15,2.08,1.87)*disc*(1.-.53*veil);
	vec3 cold = vec3(.56,.71,1.);
	float cloud_light = pow(max(dot(v,normalize(strike_dir)),0.),5.);
	sky_light += cold*flash_energy*(.038+cloud_light*(.18+1.43*clouds));
	COLOR = mix(vec3(.014,.019,.023),sky_light,smoothstep(-.095,.01,v.y));
}
