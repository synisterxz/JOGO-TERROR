shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D mud : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soil : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mud_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soil_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D packed_mud : filter_linear_mipmap_anisotropic, repeat_enable;

void fragment() {
	vec3 stones = texture(gravel, UV * 2.47).rgb;
	vec3 litter = texture(soil, UV * 1.7).rgb;
	float patches = texture(soil, UV * .298).g * 6.3;
	float edge = abs(UV2.x) + (patches - .36) * .78 + (litter.g - .08) * 2.9;
	float verge = smoothstep(1.38, 2.58, edge);
	float track = 1.0 - smoothstep(.08, .49, abs(edge - .91));
	float scatter = clamp((stones.g - .048)*2.46 + patches*.52, 0., 1.) * (1. - track*.95);
	vec3 base = mix(mix(texture(mud, UV).rgb, stones, scatter), litter, verge);
	ALBEDO = COLOR.rgb * base * (.76 + patches*.78) * (1. - track*.4);
	vec3 orm = texture(packed_mud, UV).rgb;
	AO = orm.r;
	ROUGHNESS = mix(clamp(orm.g - track*.29 + scatter*.16, .17, .96), .89, verge);
	METALLIC = orm.b;
	NORMAL_MAP = mix(mix(texture(mud_n, UV).rgb, texture(gravel_n, UV * 2.47).rgb, scatter), texture(soil_n, UV * 1.7).rgb, verge);
	NORMAL_MAP_DEPTH = 1.12 - track*.57;
	CLEARCOAT = .16 + track*.34;
	CLEARCOAT_ROUGHNESS = .27;
}
