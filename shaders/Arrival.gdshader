shader_type canvas_item;
render_mode unshaded;
uniform bool portrait = false;
uniform float elapsed = 0.0;
uniform float darkness = 0.0;
uniform float movement = 1.0;
uniform float aspect = 1.777;
uniform float source_aspect = 1.777;

float random_at(vec2 p) {
	vec3 h = fract(vec3(p.xyx) * vec3(0.1031,0.1137,0.1373));
	h += dot(h,h.yzx + 19.19);
	return fract((h.x+h.z)*h.y);
}

float streaks(vec2 uv, float density, float speed) {
	uv.x += uv.y*.265;
	uv *= vec2(density, density*.055);
	float column = floor(uv.x);
	float k = random_at(vec2(column,density));
	uv.y -= elapsed*speed*(0.78+.48*k);
	vec2 id = floor(uv);
	vec2 q = fract(uv);
	float drop = random_at(id);
	float line = 1.0-smoothstep(.005,.084,abs(q.x-.16-.72*drop));
	line *= smoothstep(.55,.95,q.y)*(1.0-smoothstep(.97,1.0,q.y));
	return line * step(.72,k) * drop;
}

void fragment(){
	vec2 uv = UV;
	vec2 crop = vec2(min(1.0,aspect/source_aspect),min(1.0,source_aspect/aspect));
	vec2 tex_uv = .5+(uv-.5)*crop;
	tex_uv = .5+(tex_uv-.5)*(1.0-movement*.005*(1.0+sin(elapsed*.18)));
	vec3 base = texture(TEXTURE,tex_uv).rgb;
	vec2 q = vec2(uv.x*aspect,uv.y);
	float rain = .24*streaks(q,169.,4.0) + .14*streaks(q,283.,6.8);
	base += vec3(.72,.84,1.) * rain * movement;
	float shade = 1.0-.56*(1.-smoothstep(.04,.52,uv.x));
	if(portrait) {
		shade = .94-.53*smoothstep(.1,.51,abs(uv.y-.42));
		shade *= .67+.33*smoothstep(.22,.48,uv.y);
	}
	shade *= 1.0-.70*smoothstep(.67,1.05,uv.y);
	shade *= 1.0-.67*smoothstep(.27,.82,length(uv-.5));
	base = mix(vec3(.003,.012,.017),base,shade*(1.0-darkness));
	base += (random_at(FRAGCOORD.xy+floor(elapsed*13.)*movement)-.5)*.011;
	COLOR = vec4(base,1.);
}
