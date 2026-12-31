shader_type canvas_item;
render_mode unshaded;
uniform float fear : hint_range(0.0, 1.0) = 0.0;
uniform float impact : hint_range(0.0, 1.0) = 0.0;
uniform float wounds : hint_range(0.0, 1.0) = 0.0;
uniform float pulse : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	vec2 xy = abs(UV * 2.0 - 1.0);
	float rim = pow(max(0.0, dot(xy,xy) * 0.68), 1.53);
	float sides = smoothstep(0.73,1.0,max(xy.x,xy.y));
	float vignette = min(1.0,rim + 0.28 * sides);
	float red = clamp(impact + wounds * (0.4 + pulse * 0.14),0.0,1.0);
	vec3 tint = mix(vec3(0.002,0.011,0.019),vec3(0.41,0.047,0.018),red);
	float a = min(0.82,0.24 * fear + 0.48 * red + 0.35 * impact);
	COLOR = vec4(tint, a * vignette);
}
