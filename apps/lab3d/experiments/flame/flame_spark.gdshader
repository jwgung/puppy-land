// The lighthouse fire's sparks and embers (#167, 불꽃 색; the approved mockup): one MultiMesh of small balls, each its own
// colour and alpha (sRGB), added to what is behind them; their edges fade where they turn from the eye.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled, specular_disabled;

global uniform vec3 story_tint;

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	vec3 c = COLOR.rgb * story_tint;
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(c, vec3(0.0)), vec3(2.2));
	ALPHA = COLOR.a * pow(facing, 0.6);
}
