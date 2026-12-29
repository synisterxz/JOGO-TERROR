shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D reflected : source_color, filter_linear, repeat_disable;
uniform sampler2D grime : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D stained_glass : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool live = false;
uniform vec2 impact = vec2(.692,.31);

float hash(float x) {
	return fract(sin(x*126.723)*9124.72);
}
float cut(vec2 p, float a, float d, float seed){
	mat2 turn = mat2(vec2(cos(a),-sin(a)),vec2(sin(a),cos(a)));
	vec2 q = turn*p;
	float k = clamp(q.x*18.,0.,20.);
	float bend = mix(hash(floor(k)+seed),hash(ceil(k)+seed),fract(k));
	float damage = (bend-.5)*.015*smoothstep(.0,.036,q.x);
	float jag = abs(q.y + damage + .00135*sin(q.x*221.3+seed));
	float branch = abs(q.y - .52*(q.x-.165) + .006*cos(q.x*48.3));
	branch = max(branch,max(.161-q.x,q.x-min(d,.347)));
	return min(max(jag,max(-q.x,q.x-d)),branch);
}
void fragment() {
	vec2 p=(UV-impact)*vec2(1.372,1.);
	float crack=.3;
	for (int i=0;i<9;i++) {
		float seed=float(i)*3.1;
		float len=.123+hash(seed+3.1)*.681;
		crack=min(crack,cut(p,float(i)*.69813+.369*hash(seed),len,seed));
	}
	float width = max(fwidth(p.x),.00071);
	float broken = 1.-smoothstep(.00051,.00082+width,crack);
	float split = 1.-smoothstep(.00113,.0042+width,crack);
	vec3 metal = texture(grime,UV*.84).rgb;
	vec3 bump = texture(stained_glass,UV*.47).rgb;
	float border = min(min(UV.x,UV.y),min(1.-UV.x,1.-UV.y));
	float rot = (1.-smoothstep(.0,.145,border)) * smoothstep(.012,.226,metal.g);
	float fine = .055+metal.g*.369;
	vec2 offset = .0061*(bump.xy-.5) + split*normalize(p+vec2(.0001))*.0028;
	vec2 uv = vec2(1.-SCREEN_UV.x,SCREEN_UV.y) + offset;
	vec3 silver = vec3(.684,.789,.741);
	vec3 coat = live ? texture(reflected,clamp(uv,vec2(.002),vec2(.998))).rgb : vec3(.021,.033,.04);
	ALBEDO = mix(vec3(.023,.032,.029),metal*(.5+fine),rot)+vec3(.33)*broken;
	EMISSION = silver*coat*(1.-fine)*(1.-.86*rot)*(1.-.67*broken)+split*vec3(.015,.027,.024);
	METALLIC = .22;
	ROUGHNESS = clamp(.183+fine+rot*.34,.143,.92);
	NORMAL_MAP = bump;
	NORMAL_MAP_DEPTH = .19;
	CLEARCOAT = .29;
	CLEARCOAT_ROUGHNESS = .18;
}
