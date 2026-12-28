shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

uniform vec4 fill_color : source_color;

void vertex() {
	vec4 view_position = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * view_position;

	// Bring coplanar fill slightly closer while preserving its screen position.
	view_position.z += clamp(-view_position.z * 0.0005, 0.001, 0.02);
	vec4 biased_position = PROJECTION_MATRIX * view_position;
	POSITION.z = biased_position.z / max(biased_position.w, 0.0001) * POSITION.w;
}

void fragment() {
	ALBEDO = fill_color.rgb;
	ALPHA = fill_color.a;
}
