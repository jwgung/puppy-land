// The candle's flame (#165, 불이 타려면; mockup): one upright billboard (it turns about +y only, so the flame stays
// standing) whose fragment draws a drop: round at the bottom, pointed at the top (width ~ sqrt(s) * (1 - s), s the
// height share), a pale yellow core inside a yellow body with an orange rim, a little blue at the foot and a soft
// warm glow round it. It always flickers: the height breathes, the tip sways and wavers (two sines a frequency, set by
// `phase`, the lab's clock). `starve` (0 healthy .. 1 nearly out) makes it redder, thinner and dimmer; `wild` (the
// long wick) makes it ragged and tall. The node's scale sets its size. Unshaded; colours are sRGB.
//
// The 불꽃 색 lab (#167) gives it its colours as two palettes (rim, mid, core, glow: `_a` the old, `_b` the new): the new
// one climbs from the foot to the tip as `spread` goes 0 -> 1 (a powder lands at the foot and its colour rises through
// the flame). `flare` (1 as the powder lands, dying away) makes it taller, wider, more ragged and its glow bigger;
// `glow_k` scales the glow. Its five tongues are one MultiMesh (`per_instance`): each instance's custom data is its
// clock's offset (x), its glow share (y) and how much faster its clock runs (z). The defaults (the candle's colours,
// spread 1, flare 0, glow_k 1, no instance data) draw the candle's flame exactly as before.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, specular_disabled;

uniform float phase = 0.0;
uniform float starve = 0.0;
uniform float wild = 0.0;
uniform float fade = 1.0;
// The quad's width over its height (QuadMesh size), so the drop keeps its shape.
uniform float aspect = 0.6;
uniform float spread = 1.0;
uniform float flare = 0.0;
uniform float glow_k = 1.0;
uniform bool per_instance = false;
uniform vec3 rim_a = vec3(1.0, 0.50, 0.08);
uniform vec3 mid_a = vec3(1.0, 0.80, 0.22);
uniform vec3 core_a = vec3(1.0, 0.97, 0.78);
uniform vec3 glow_a = vec3(1.0, 0.72, 0.30);
uniform vec3 rim_b = vec3(1.0, 0.50, 0.08);
uniform vec3 mid_b = vec3(1.0, 0.80, 0.22);
uniform vec3 core_b = vec3(1.0, 0.97, 0.78);
uniform vec3 glow_b = vec3(1.0, 0.72, 0.30);

global uniform vec3 story_tint;

varying vec3 inst;

void vertex() {
	inst = per_instance ? INSTANCE_CUSTOM.xyz : vec3(0.0, 1.0, 0.0);
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz));
	vec3 front = normalize(cross(side, vec3(0.0, 1.0, 0.0)));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(side * sc.x, 0.0), vec4(0.0, sc.y, 0.0, 0.0), vec4(front * sc.z, 0.0), MODEL_MATRIX[3]);
}

vec3 to_out(vec3 c) {
	// c is sRGB: give it as the renderer wants it.
	vec3 lin = pow(max(c, vec3(0.0)), vec3(2.2)) * story_tint;
	if (OUTPUT_IS_SRGB) {
		return mix(1.055 * pow(max(lin, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055, lin * 12.92, lessThan(lin, vec3(0.0031308)));
	}
	return lin;
}

// The drop's half width at height share s (0 foot .. 1 tip), its widest ~1 at s = 1/3.
float drop(float s) {
	if (s <= 0.0 || s >= 1.0) {
		return 0.0;
	}
	return 2.6 * sqrt(s) * pow(1.0 - s, 0.9);
}

void fragment() {
	float y = 1.0 - UV.y;                 // 0 bottom .. 1 top of the quad
	float x = (UV.x - 0.5) * aspect;      // the same units as y
	float t = phase * (1.0 + inst.z) + inst.x;
	float foot = 0.1;
	float breathe = 1.0 + 0.07 * sin(t * 10.3) + 0.045 * sin(t * 23.1 + 1.7) + wild * 0.12 * sin(t * 6.1) + 0.06 * flare * sin(t * 31.0);
	float h = (0.62 + 0.05 * wild) * breathe * (1.0 - 0.25 * starve) * (1.0 + 0.32 * flare);
	float s = (y - foot) / h;
	float sway = (0.045 + 0.04 * starve + 0.08 * wild + 0.06 * flare) * sin(t * 5.7) + 0.025 * sin(t * 14.9 + 0.6) + (wild * 0.05 + flare * 0.04) * sin(t * 21.0);
	float cx = sway * s * s;
	float halfw = 0.105 * (1.0 - 0.3 * starve) * (1.0 + 0.6 * wild) * (1.0 + 0.3 * flare) * drop(s);
	// A wavering edge, more near the tip (and much more when wild or flaring).
	halfw *= 1.0 + (0.05 + 0.25 * wild + 0.25 * flare) * s * sin(t * 17.0 + s * 9.0);
	float d = abs(x - cx) / max(halfw, 1e-4);
	float body = (1.0 - smoothstep(0.82, 1.0, d)) * step(0.0, s) * step(s, 1.0);
	// The core: a smaller drop in the lower half.
	float hc = h * 0.58;
	float sc2 = (y - foot - 0.012) / hc;
	float cw = 0.105 * 0.5 * drop(sc2) * (1.0 - 0.5 * starve);
	float dc = abs(x - cx * 0.6) / max(cw, 1e-4);
	float core = (1.0 - smoothstep(0.55, 1.0, dc)) * step(0.0, sc2) * step(sc2, 1.0);
	// The new palette where the flame is below the climbing front (a soft edge), all of it at spread 1.
	float front_s = spread * 1.3;
	float k = 1.0 - smoothstep(front_s - 0.3, front_s, s);
	vec3 rim = mix(mix(rim_a, rim_b, k), vec3(0.92, 0.22, 0.06), starve);
	vec3 mid = mix(mix(mid_a, mid_b, k), vec3(1.0, 0.52, 0.12), starve);
	vec3 pale = mix(core_a, core_b, k);
	vec3 col = mix(rim, mid, 1.0 - smoothstep(0.35, 0.95, d));
	col = mix(col, rim, smoothstep(0.55, 1.0, s) * 0.6);
	col = mix(col, pale, core * (1.0 - 0.6 * starve));
	// The blue foot (thin, at the bottom edge only).
	float blue = (1.0 - smoothstep(0.0, 0.16, s)) * smoothstep(0.3, 0.9, d) * (1.0 - wild) * clamp(1.0 - flare, 0.0, 1.0);
	col = mix(col, vec3(0.35, 0.55, 1.0), blue * 0.8);
	float a = body * mix(1.0, 0.75, starve);
	// A soft glow round the body's middle.
	vec2 g = vec2(x - cx * 0.4, (y - foot - h * 0.38) * 0.75);
	float glow = exp(-dot(g, g) / (0.03 * (1.0 + 2.0 * wild) * (1.0 + 1.5 * flare))) * 0.38 * (1.0 - 0.6 * starve) * glow_k * inst.y * (1.0 + 0.8 * flare);
	vec3 gcol = mix(glow_a, glow_b, clamp(spread * 1.2, 0.0, 1.0));
	// The glow fades out before the quad's edges (no visible box).
	glow *= smoothstep(0.0, 0.2, UV.x) * smoothstep(1.0, 0.8, UV.x) * smoothstep(0.0, 0.08, UV.y) * smoothstep(1.0, 0.85, UV.y);
	glow = min(glow, 0.9);
	float total = a + glow * (1.0 - a);
	vec3 outc = (col * a + gcol * glow * (1.0 - a)) / max(total, 1e-4);
	ALBEDO = to_out(outc);
	ALPHA = clamp(total, 0.0, 1.0) * fade;
}
