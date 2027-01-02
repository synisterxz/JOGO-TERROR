shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform int part = 0;
uniform float damp : hint_range(0.0, 1.0) = .43;
varying vec3 tissue;
// The pattern lives in model space. No sliding when the arm follows the camera.
void vertex(){
	tissue = VERTEX * 1000.0;
}
vec3 hash3(vec3 p){
	p = fract(p * vec3(.1031, .11369, .13787));
	p += dot(p, p.yxz + 19.19);
	return fract((p.xxy + p.yzz) * p.zyx);
}
vec3 fibre(vec3 p){
	vec3 i=floor(p);
	vec3 w=fract(p);
	w *= w*(3.-2.*w);
	return mix(mix(mix(hash3(i),hash3(i+vec3(1,0,0)),w.x),
	mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),w.x),w.y),
	mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),w.x),
	mix(hash3(i+vec3(0,1,1)),hash3(i+vec3(1,1,1)),w.x),w.y),w.z);
}
void fragment(){
	vec3 tone = COLOR.rgb;
	CLEARCOAT = 0.;
	CLEARCOAT_ROUGHNESS = .35;
	SPECULAR = .36;
	METALLIC = 0.;
	vec3 patina = fibre(tissue*.35);
	float strength = clamp((1.41-length(fwidth(tissue)))*1.57,.0,1.);
	vec3 micro = (fibre(tissue * 2.04)-.5)*strength;
	float pits = smoothstep(.26,.5,micro.z);
	vec3 n = NORMAL;

	float r = .64;
	if(part==0){
		float soot = smoothstep(.55,.95,patina.g)*.145+smoothstep(.77,.96,patina.r)*.14;
		float film = smoothstep(.47,.78,fibre(tissue*.079).r)*damp;
		ALBEDO = tone*(.92-soot+micro.x*.072-pits*.123);
		ALBEDO.r += .009*(patina.b-.4);
		r = .574 + micro.y*.102 + patina.r*.083-film*.141;
		CLEARCOAT = film*.184;
		CLEARCOAT_ROUGHNESS = .28;
		SPECULAR = .34;
		n += (mat3(VIEW_MATRIX*MODEL_MATRIX) * (micro*.139 + (patina-.5)*.039));
	}else if(part==1){
		float ridge = sin(dot(tissue,vec3(24.6,8.57,3.1))+.6*patina.x)*strength;
		ALBEDO = tone*(.98+.031*ridge-.055*smoothstep(.55,.95,patina.g));
		r = .357 + ridge*.057;
		CLEARCOAT = .29;
		CLEARCOAT_ROUGHNESS = .27;
		SPECULAR = .31;
	}else if(part==2){
		ALBEDO=tone*(.85+.21*patina.g+.31*micro.y);
		r=.43;
		METALLIC=.71;
	}else{
		float warp = sin(dot(tissue,vec3(9,6,-5)))*cos(dot(tissue,vec3(-4,3,10)))*strength;
		ALBEDO = tone*(.87+.26*patina.z+.148*warp);
		n += mat3(VIEW_MATRIX*MODEL_MATRIX)*(vec3(.06)*warp+micro*.25);
		r = .74 + micro.x*.17;
	}
	NORMAL=normalize(n);
	ROUGHNESS=clamp(r,.13,1.);
}
