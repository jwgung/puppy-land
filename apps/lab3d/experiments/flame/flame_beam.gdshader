// The lit lighthouse's rainbow beams (#167, 불꽃 색; the approved mockup): eleven quads out from the lens's rim as ONE mesh,
// each in its wedge's colour (the vertex colour, sRGB; its alpha holds the beam's index / INDEX_SCALE). UV.y is 0 at the
// lens and 1 far out: a beam is brightest near the lens and fades out along its length and to its sides; `power` (0..1)
// brings it up as the lighthouse lights, each beam flickering a little on `phase`. Added to what is behind it.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, specular_disabled;

const float INDEX_SCALE = 16.0;

uniform float power = 0.0;
uniform float phase = 0.0;

global uniform vec3 story_tint;

varying float beam;

void vertex() {
	beam = floor(COLOR.a * INDEX_SCALE);
}

void fragment() {
	float along = UV.y;
	float across = abs(UV.x - 0.5) * 2.0;
	float a = (1.0 - smoothstep(0.1, 1.0, across)) * (1.0 - smoothstep(0.15, 1.0, along)) * smoothstep(0.0, 0.04, along);
	vec3 c = COLOR.rgb * story_tint;
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(c, vec3(0.0)), vec3(2.2));
	ALPHA = a * power * (0.8 + 0.2 * sin(phase * 4.0 + beam)) * 0.85;
}
