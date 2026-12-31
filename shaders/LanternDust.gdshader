shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 tint : source_color = vec4(1.0,0.65,0.23,1.0);
uniform int kind = 0;
varying float seed;
varying float opacity;
void vertex(){
	// The halo is depth tested against the world. Only wings and ash move.
	seed = 0.0;
	opacity = 1.0;
	mat4 cam = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * cam;
	if (kind != 0) {
		seed = INSTANCE_CUSTOM.x * 35.7 + float(INSTANCE_ID) * 6.043;
		opacity = COLOR.a * (0.86 + 0.14 * sin(seed + TIME * 7.0));
		if(kind == 1){
			VERTEX.x += sin(seed + TIME * 3.7) * 0.107;
			VERTEX.y += cos(seed + TIME * 4.2) * 0.071;
		}
		if(kind == 3) {
			VERTEX.xy = mat2(vec2(cos(seed),sin(seed)),vec2(-sin(seed),cos(seed))) * VERTEX.xy;
		}
	}
}
void fragment(){
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float alpha = 1.0 - smoothstep(0.06, 0.91, r);
	float lum = 1.5;
	if(kind == 0) {
		float falloff = clamp(1.0 - r, 0.0, 1.0);
		float star = exp(-abs(p.y) * 132.0) * pow(falloff, 4.0) * 0.12;
		alpha = 0.22 * pow(falloff, 3.0) + 0.36 * pow(falloff, 12.0) + star;
		lum = 1.06;
	} else if(kind == 1) {
		float wing = 0.1 + abs(sin(seed + TIME * 29.0)) * 0.87;
		vec2 q = vec2(abs(p.x) / wing, p.y);
		q.y += (q.x - 0.5)*0.62;
		float left = length((q-vec2(0.49,0.0))*vec2(1.97,2.27));
		alpha = max(1.0 - smoothstep(0.61, 1.0, left), alpha*0.52);
		lum = 2.15;
	} else if(kind == 3) {
		alpha = (1.0 - smoothstep(0.07, 0.29, abs(p.y))) * (1.0 - smoothstep(0.04, 1.0, abs(p.x)));
		lum = 4.1;
	}
	ALBEDO = vec3(0.);
	EMISSION = tint.rgb * lum;
	ALPHA = alpha * opacity * tint.a;
}
