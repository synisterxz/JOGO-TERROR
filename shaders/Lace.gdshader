shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D fabric : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D thread_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D weave : filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color;
uniform float gust = 0.0;
void vertex() {
	float tip = smoothstep(.05, 1., UV.y);
	float wave = sin(TIME*2.0 + VERTEX.x*4.6) + .32*sin(TIME*5.1 + VERTEX.x*11.);
	VERTEX.x += (.049 + gust*.14) * wave * tip;
	VERTEX.z += .009 * tip * wave;
	VERTEX.y += .025 * tip * (1. + wave);
}
void fragment() {
	vec4 cloth = texture(fabric, UV);
	ALBEDO = cloth.rgb * tint * COLOR.rgb;
	NORMAL_MAP = texture(thread_normal, UV).rgb;
	vec3 orm = texture(weave, UV).rgb;
	ROUGHNESS = orm.g;
	METALLIC = orm.b;
	AO = orm.r;
	ALPHA = cloth.a;
	ALPHA_SCISSOR_THRESHOLD = .35;
	if(!FRONT_FACING) NORMAL = -NORMAL;
}
