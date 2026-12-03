// The rainbow lighthouse's crystal lens (#167, 불꽃 색; the approved mockup): LensArt's eleven wedges (#154) as ONE mesh
// (the bodies, and with `outline` the outline hulls: two draws instead of twenty-two). Each vertex's colour alpha holds
// its wedge's index ((index + 0.5) / INDEX_SCALE); the vertex stage puts the wedge in its place round the middle: turned
// about its own point by `twist` (rad) and pushed out from the middle by `apart` (m), bobbing by `bob` (m) on `phase`, then
// turned to its place on the wheel (an eleventh of a turn per index). `tint` multiplies the bodies' colours (dim until the
// lighthouse is lit). Unshaded; the outline shows only its back faces (as StarArt's outline material: front faces culled).
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, specular_disabled;

const float INDEX_SCALE = 16.0;
const int PIECES = 11;

uniform bool outline = false;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 outline_color : source_color = vec4(0.431, 0.275, 0.188, 1.0);
// The wedge's place: its point this far up from the middle (m) before it is turned to its place.
uniform float reach = 0.5;
uniform float apart = 0.0;
uniform float bob = 0.0;
uniform float phase = 0.0;
uniform float twist[PIECES];

void vertex() {
	int i = clamp(int(COLOR.a * INDEX_SCALE), 0, PIECES - 1);
	float tw = twist[i];
	vec2 p = mat2(vec2(cos(tw), sin(tw)), vec2(-sin(tw), cos(tw))) * VERTEX.xy;
	p.y += reach + apart + bob * sin(phase * 1.3 + float(i));
	float a = -float(i) * TAU / float(PIECES);
	VERTEX.xy = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p;
}

void fragment() {
	if (outline && FRONT_FACING) {
		discard;
	}
	ALBEDO = outline ? outline_color.rgb : COLOR.rgb * tint.rgb;
}
