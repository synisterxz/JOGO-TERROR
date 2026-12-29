shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, diffuse_burley;
uniform int mode = 0;
uniform float sunlight = 0.;
uniform sampler2D paper : source_color,filter_linear_mipmap;
uniform sampler2D paper_normal : hint_normal,filter_linear_mipmap;
uniform sampler2D flecks : filter_linear_mipmap;
uniform vec3 beam_origin;
uniform vec3 beam_dir = vec3(0.,0.,-1.);
uniform float beam_energy = 0.;
varying float angle;
varying float beam;
varying float strength;
void vertex(){
	float phase = INSTANCE_CUSTOM.x;
	float age = INSTANCE_CUSTOM.y;
	vec3 p = MODEL_MATRIX[3].xyz;
	vec3 diff = p - beam_origin;
	beam = smoothstep(.90,.99,dot(normalize(diff),beam_dir))*(1.-smoothstep(2.,14.,length(diff)))*beam_energy;
	angle = phase+TIME*.19;
	strength = COLOR.a;
	VERTEX *= INSTANCE_CUSTOM.z;
	if(mode == 5) {
		float a = phase + age*21.;
		float b = a*.52;
		VERTEX.z += .042*cos(32.*VERTEX.x + b);
		VERTEX.yz = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*VERTEX.yz;
		VERTEX.xz = mat2(vec2(cos(b),sin(b)),vec2(-sin(b),cos(b)))*VERTEX.xz;
		NORMAL = normalize(vec3(sin(b)*cos(a),-sin(a),cos(b)*cos(a)));
	} else {
		mat4 bill = mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
		MODELVIEW_MATRIX = VIEW_MATRIX*bill;
		if (mode==0) VERTEX.x -= VERTEX.y*(.143+.02*sin(phase));
		if (mode==2) VERTEX.x += .42*sin(phase+age*2.9);
	}
}
void fragment(){
	vec2 p=UV*2.-1.;
	float fade = clamp(strength,0.,1.);
	vec3 blue = vec3(.28,.36,.46);
	float lum = .28 + sunlight*.52 + beam*1.2;
	float r = length(p);
	ALBEDO = blue;
	ROUGHNESS = .38;
	if (mode==0 || mode==6) {
		float mask = (1.-smoothstep(.31,1.,abs(p.x)))*(1.-smoothstep(.16,1.,abs(p.y)));
		ALPHA = fade * mask * (mode==0 ? .38 : .80);
		EMISSION = vec3(.5,.61,.77)*lum;
	} else if(mode==1) {
		ALPHA = fade * (1.-smoothstep(.34,1.,r))*.46;
		EMISSION = blue*lum;
	} else if(mode==2) {
		float m = texture(flecks,UV*.42+angle*.006).r;
		ALPHA = fade*(1.-smoothstep(.05,1.,r))*.092*clamp(m*1.8,.18,1.0);
		EMISSION = vec3(.105,.15,.18)*(.42+sunlight);
	} else if(mode==5) {
		vec4 page=texture(paper,UV);
		ALBEDO=page.rgb*vec3(.81,.72,.58);
		ROUGHNESS=.86;
		NORMAL_MAP=texture(paper_normal,UV).xyz;
		ALPHA=fade;
	} else {
		float fall=1.-smoothstep(.06,1.,r);
		ALBEDO = (mode==4) ? vec3(.93,.49,.12) : vec3(.64,.71,.68);
		EMISSION=ALBEDO*(mode==4 ? 1.03 : .046+beam*1.25);
		ALPHA=fall*fade*(mode==4 ? .91 : .43+.46*beam);
	}
}
