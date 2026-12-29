shader_type spatial;
render_mode specular_disabled;

uniform sampler2D sheet : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 crop = vec4(0.0, 0.0, 1.0, 1.0);

void fragment() {
	vec3 fibre = texture(sheet, crop.xy + UV * crop.zw).rgb;
	ALBEDO = fibre * vec3(0.875, 0.801, 0.735);
	ROUGHNESS = 0.94;
}

void light() {
	// Keep fine graphite and type legible in the centre of a close spot.
	// Directional storm light still affects paper like the other props.
	vec3 lambert = LIGHT_COLOR * (ATTENUATION * max(dot(LIGHT, NORMAL), 0.0) / PI);
	if (!LIGHT_IS_DIRECTIONAL) {
		float peak = max(lambert.r, max(lambert.g, lambert.b));
		lambert *= inversesqrt(1.0 + 0.86 * peak * peak);
	}
	DIFFUSE_LIGHT += lambert;
}
