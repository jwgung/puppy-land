// The 거품 병's liquid (#165, 불이 타려면): the bubble lab's see-through liquid (BubbleProps.liquid_mesh filling the whole
// body) cut at a level line in the world, so it stays level while the bread cat tips the bottle: everything above `level`
// (world y) is not drawn. Both faces are drawn, so the far wall shows the liquid where the cut leaves it open.
// Unshaded; `tint` is sRGB with its alpha (BubbleProps.VINEGAR_COLOR).
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, specular_disabled, shadows_disabled;

uniform vec4 tint : source_color = vec4(1.0);
uniform float level = 0.0;

global uniform vec3 story_tint;

varying float world_y;

void vertex() {
	world_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	if (world_y > level) {
		discard;
	}
	vec3 c = tint.rgb * COLOR.rgb * story_tint;
	ALBEDO = c;
	ALPHA = tint.a;
}
