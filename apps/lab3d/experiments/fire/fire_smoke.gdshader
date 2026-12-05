// The candle's smoke (#165; mockup): the strand's puffs (one MultiMesh of balls, each its own colour and alpha) whose
// edges fade away where they turn from the eye (SoftCloud's soft edge), so overlapping puffs read as one soft strand.
// Unshaded; the instance colour is sRGB.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, specular_disabled;

uniform float edge = 1.4;

global uniform vec3 story_tint;

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	vec3 c = COLOR.rgb * story_tint;
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(c, vec3(0.0)), vec3(2.2));
	ALPHA = COLOR.a * pow(facing, edge);
}
