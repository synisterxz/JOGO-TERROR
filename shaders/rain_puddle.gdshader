shader_type spatial;
render_mode cull_back, blend_mix, depth_draw_never, specular_schlick_ggx;
uniform sampler2D reflected : filter_linear, repeat_disable;
uniform sampler2D surface_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool mirror_live = false;
uniform float wetness = 1.0;
uniform float clock = 0.0;
uniform vec4 impacts[4];
varying vec3 xyz;
void vertex(){
	xyz = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
vec2 random2(vec2 p){
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.xx+q.yz)*q.zy);
}
vec2 ring(vec2 p) {
	vec2 seed = random2(floor(p));
	float age = fract(.84*clock+seed.x*17.);
	vec2 r = fract(p)-(.22+.56*seed);
	float radius = length(r);
	float front = radius-.33*age;
	return r/max(radius,.001)*exp(-41.*abs(front))*sin(142.*front)*(1.-age);
}
void fragment(){
	vec2 s = xyz.xz;
	vec2 q = UV*2.-1.;
	float a = atan(q.y,q.x);
	float edge = length(q)+.054*sin(a*7.+.54)+.053*cos(a*5.23)+.034*cos(a*15.-1.2)+.019*sin(s.y*36.+s.x*18.);
	float opacity = 1.-smoothstep(.73,.956,edge);
	if (opacity < .004) discard;
	vec2 slope = texture(surface_normal,.54*s+vec2(.007,.016)*clock).rg*2.-1.;
	vec2 wave = ring(s*2.1)+ring(s*3.16+4.7);
	vec2 wake = vec2(0.);
	for(int i=0;i<4;i++){
		float age = clock-impacts[i].z;
		vec2 r = s-impacts[i].xy;
		float radius = length(r);
		float phase = radius-age*.84;
		wake += impacts[i].w*r/max(.01,radius)*sin(67.*phase)*exp(-17.*abs(phase)-2.6*max(0.,age));
	}
	vec2 offset = clamp(wetness*(.018*slope+.008*wave)+.021*wake,vec2(-.031),vec2(.031));
	vec2 coord = vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+offset;
	vec3 scene = texture(reflected,clamp(coord,vec2(.002),vec2(.998))).rgb;
	float fresnel = .21 + .73*pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	ALBEDO = vec3(.009,.014,.016);
	NORMAL_MAP = vec3(.5+offset*4.,1.);
	METALLIC = .08;
	ROUGHNESS = .14;
	CLEARCOAT = .84;
	CLEARCOAT_ROUGHNESS = .18;
	EMISSION = (mirror_live ? scene*fresnel : vec3(0.)) + vec3(.075,.115,.134)*(wetness*max(0.,wave.x + wave.y)+length(wake));
	ALPHA = opacity*.85;
}
