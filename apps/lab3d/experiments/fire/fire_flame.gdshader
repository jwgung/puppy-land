// The candle's flame (#165, 불이 타려면; mockup): one upright billboard (it turns about +y only, so the flame stays
// standing) whose fragment draws a drop: round at the bottom, pointed at the top (width ~ sqrt(s) * (1 - s), s the
// height share), a pale yellow core inside a yellow body with an orange rim, a little blue at the foot and a soft
// warm glow round it. It always flickers: the height breathes, the tip sways and wavers (two sines a frequency, set by
// `phase`, the lab's clock). `starve` (0 healthy .. 1 nearly out) makes it redder, thinner and dimmer; `wild` (the
// long wick) makes it ragged and tall. The node's scale sets its size. Unshaded; colours are sRGB.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, specular_disabled;

uniform float phase = 0.0;
uniform float starve = 0.0;
uniform float wild = 0.0;
uniform float fade = 1.0;
// The quad's width over its height (QuadMesh size), so the drop keeps its shape.
uniform float aspect = 0.6;

global uniform vec3 story_tint;

void vertex() {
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
	float t = phase;
	float foot = 0.1;
	float breathe = 1.0 + 0.07 * sin(t * 10.3) + 0.045 * sin(t * 23.1 + 1.7) + wild * 0.12 * sin(t * 6.1);
	float h = (0.62 + 0.05 * wild) * breathe * (1.0 - 0.25 * starve);
	float s = (y - foot) / h;
	float sway = (0.045 + 0.04 * starve + 0.08 * wild) * sin(t * 5.7) + 0.025 * sin(t * 14.9 + 0.6) + wild * 0.05 * sin(t * 21.0);
	float cx = sway * s * s;
	float halfw = 0.105 * (1.0 - 0.3 * starve) * (1.0 + 0.6 * wild) * drop(s);
	// A wavering edge, more near the tip (and much more when wild).
	halfw *= 1.0 + (0.05 + 0.25 * wild) * s * sin(t * 17.0 + s * 9.0);
	float d = abs(x - cx) / max(halfw, 1e-4);
	float body = (1.0 - smoothstep(0.82, 1.0, d)) * step(0.0, s) * step(s, 1.0);
	// The core: a smaller drop in the lower half.
	float hc = h * 0.58;
	float sc2 = (y - foot - 0.012) / hc;
	float cw = 0.105 * 0.5 * drop(sc2) * (1.0 - 0.5 * starve);
	float dc = abs(x - cx * 0.6) / max(cw, 1e-4);
	float core = (1.0 - smoothstep(0.55, 1.0, dc)) * step(0.0, sc2) * step(sc2, 1.0);
	vec3 rim = mix(vec3(1.0, 0.50, 0.08), vec3(0.92, 0.22, 0.06), starve);
	vec3 mid = mix(vec3(1.0, 0.80, 0.22), vec3(1.0, 0.52, 0.12), starve);
	vec3 pale = vec3(1.0, 0.97, 0.78);
	vec3 col = mix(rim, mid, 1.0 - smoothstep(0.35, 0.95, d));
	col = mix(col, rim, smoothstep(0.55, 1.0, s) * 0.6);
	col = mix(col, pale, core * (1.0 - 0.6 * starve));
	// The blue foot (thin, at the bottom edge only).
	float blue = (1.0 - smoothstep(0.0, 0.16, s)) * smoothstep(0.3, 0.9, d) * (1.0 - wild);
	col = mix(col, vec3(0.35, 0.55, 1.0), blue * 0.8);
	float a = body * mix(1.0, 0.75, starve);
	// A soft warm glow round the body's middle.
	vec2 g = vec2(x - cx * 0.4, (y - foot - h * 0.38) * 0.75);
	float glow = exp(-dot(g, g) / (0.03 * (1.0 + 2.0 * wild))) * 0.38 * (1.0 - 0.6 * starve);
	vec3 gcol = vec3(1.0, 0.72, 0.3);
	// The glow fades out before the quad's edges (no visible box).
	glow *= smoothstep(0.0, 0.2, UV.x) * smoothstep(1.0, 0.8, UV.x) * smoothstep(0.0, 0.08, UV.y) * smoothstep(1.0, 0.85, UV.y);
	float total = a + glow * (1.0 - a);
	vec3 outc = (col * a + gcol * glow * (1.0 - a)) / max(total, 1e-4);
	ALBEDO = to_out(outc);
	ALPHA = clamp(total, 0.0, 1.0) * fade;
}
