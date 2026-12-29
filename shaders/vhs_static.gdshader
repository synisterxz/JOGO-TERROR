shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform float power : hint_range(0.,1.) = 0.;
uniform float sync : hint_range(0.,1.) = 0.;
uniform bool calm = false;
uniform sampler2D oxidized : source_color, filter_linear_mipmap, repeat_enable;

float grain(vec2 p) {
	vec3 c = fract(vec3(p.xyx) * .1031);
	c += dot(c, c.yzx + 33.33);
	return fract((c.x+c.y)*c.z);
}
void fragment(){
	vec2 q = UV * 2. - 1.;
	vec2 tube = q * (1. + dot(q,q)*.077);
	vec2 uv = .5 + tube*.5;
	float time = TIME * (calm ? .34 : 1.);
	float frame = floor(time*29.97);
	float row = floor(uv.y*281.);
	float band = smoothstep(.111,0.,abs(fract(uv.y-time*.18)-.5));
	float track = grain(vec2(row,frame))-.5;
	uv.x += band*track*.094 + track*.004;
	float snow = grain(floor(uv*vec2(464.,283.))+frame*vec2(69.,17.));
	float lines = .76+.22*sin(uv.y*1642.);
	float trace = pow(clamp(1.-abs(fract(uv.y+time*.025)-.533)*18.,0.,1.),2.);
	vec3 color = mix(vec3(.025,.057,.073),vec3(.91,.956,1.),pow(snow,2.2));
	color *= .79+trace*.22+band*.36;
	float sync_line = smoothstep(.026,.0,abs(uv.y-.47-.043*sin(uv.x*57.+frame*.12)));
	color = mix(color,vec3(.039,.139,.173)+sync_line*vec3(.69,1.07,.96),sync*.87);
	float edge = 1.-smoothstep(.994,1.076,max(abs(tube.x),abs(tube.y)));
	float halo = 1.0-dot(q,q)*.29;
	vec3 dust = texture(oxidized,UV*.61).rgb;
	ALBEDO = vec3(.027,.052,.063)+dust*.065;
	ROUGHNESS = .182;
	METALLIC = .25;
	CLEARCOAT = .78;
	CLEARCOAT_ROUGHNESS = .18;
	EMISSION = power * color * (1.-dust*.19) * halo * edge * lines * (calm ? 1.26 : 3.75);
}
