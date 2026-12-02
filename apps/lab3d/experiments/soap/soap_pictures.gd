## The 비누로 손 씻기 spot's drawings (#161, 2026-12-01), called from PickPictures, PredictPictures and
## ExplainPictures: the wash buttons (water running from a tap, or a pink soap bar with bubbles, as the
## mockup's buttons), the question's two pictures (the bread cat's buttery paw under the water, then a clean
## paw, or the soap it needs) and Dugi's explanation card (curie-lines.md 6, "[그림: 비누 알갱이의 한쪽 끝은 기름 방울에,
## 다른 끝은 물 쪽에 붙은 모양]"). Drawn with the canvas's 2D calls (no textures, no words) in the storybook
## colours.
class_name SoapPictures
extends RefCounted

## The bread cat's paw (art_src/characters/bread_cat.py's palette): orange fur and its stripes, the cream
## paw, the pink pads, the storybook outline.
const FUR := Color("ffbf4d")
const FUR_STRIPE := Color("f08a1e")
const PAW_CREAM := Color("fff3dc")
const PAD := Color("ff8fa8")
const FUR_EDGE := Color("6e4630")
const BUTTER := Color("ffd84a")
const BUTTER_EDGE := Color("d9a400")
const WATER := Color("7fc4ee")
const TAP := Color("9aa7b0")
const TAP_DARK := Color("6b7680")
const SOAP := Color("ffb3d6")
const SOAP_EDGE := Color("c0568f")
const BUBBLE := Color("e6f4ff")
const BUBBLE_EDGE := Color("8fb3cc")
const OUTLINE := Color("8a6a46")


## The wash button's picture filling `r`: water running from a tap (`soap` false), or a soap bar with
## bubbles.
static func wash(canvas: Control, r: Rect2, soap: bool) -> void:
	var c := r.get_center()
	var s := minf(r.size.x * 0.5, r.size.y) * 0.5
	if soap:
		bar(canvas, c + Vector2(0.0, s * 0.35), s * 1.1)
		for b: Array in [[Vector2(-0.45, -0.55), 0.22], [Vector2(0.15, -0.8), 0.28], [Vector2(0.6, -0.45), 0.18]]:
			bubble(canvas, c + b[0] * s, s * b[1])
		return
	var spout := c + Vector2(-s * 0.2, -s * 0.75)
	canvas.draw_rect(Rect2(spout - Vector2(s * 0.9, s * 0.18), Vector2(s * 0.9, s * 0.36)), TAP)
	canvas.draw_rect(Rect2(spout - Vector2(s * 0.12, s * 0.18), Vector2(s * 0.36, s * 0.5)), TAP_DARK)
	var mouth := spout + Vector2(s * 0.06, s * 0.32)
	canvas.draw_line(mouth, mouth + Vector2(0.0, s * 1.05), WATER, maxf(3.0, s * 0.16), true)
	for k in 3:
		canvas.draw_circle(mouth + Vector2(-s * 0.35 + s * 0.35 * k, s * 1.25), maxf(2.0, s * 0.08), WATER)


## A soap bar of width `w` centred at `c`.
static func bar(canvas: Control, c: Vector2, w: float) -> void:
	var body := Rect2(c - Vector2(w, w * 0.5) * 0.5, Vector2(w, w * 0.5))
	canvas.draw_rect(body, SOAP)
	canvas.draw_rect(Rect2(body.position + Vector2(w * 0.12, w * 0.08), Vector2(w * 0.4, w * 0.08)), Color(1, 1, 1, 0.7))
	canvas.draw_rect(body, SOAP_EDGE, false, 2.0)


static func bubble(canvas: Control, c: Vector2, radius: float) -> void:
	canvas.draw_circle(c, radius, BUBBLE)
	canvas.draw_arc(c, radius, 0.0, TAU, 24, BUBBLE_EDGE, 1.5, true)
	canvas.draw_circle(c + Vector2(-0.35, -0.35) * radius, radius * 0.25, Color.WHITE)


## The bread cat's front paw held up (its pads to us) of height `h` standing on `foot`: an orange striped
## arm, a round cream paw on it with a pink main pad and four pink toe beans, all in an outline of colour
## `edge` (`width` px); butter smears on it (`butter`).
static func hand(canvas: Control, foot: Vector2, h: float, butter: bool, edge := FUR_EDGE, width := 2.0) -> void:
	var paw := foot + Vector2(0.0, -h * 0.64)
	var r := h * 0.27
	var arm_w := h * 0.36
	var toes: Array[Vector2] = []
	for k in 4:
		var a := deg_to_rad(-142.0 + 34.0 * k)
		toes.append(paw + Vector2(cos(a), sin(a)) * r * 0.98)
	# The outline first (wider), then the fur over it.
	canvas.draw_line(foot, paw, edge, arm_w + width * 2.0)
	canvas.draw_circle(paw, r + width, edge)
	for t in toes:
		canvas.draw_circle(t, r * 0.36 + width, edge)
	canvas.draw_line(foot, paw, FUR, arm_w)
	for k in 2:
		var y := paw.y + r * 0.9 + (foot.y - paw.y - r) * (0.3 + 0.35 * k)
		canvas.draw_line(Vector2(foot.x - arm_w * 0.5, y), Vector2(foot.x + arm_w * 0.5, y - h * 0.04), FUR_STRIPE, maxf(2.0, h * 0.05))
	canvas.draw_circle(paw, r, PAW_CREAM)
	for t in toes:
		canvas.draw_circle(t, r * 0.36, PAW_CREAM)
	# The pads: a wide main pad low on the paw, a bean under each toe.
	_ellipse(canvas, paw + Vector2(0.0, r * 0.22), Vector2(r * 0.55, r * 0.42), PAD)
	for t in toes:
		_ellipse(canvas, paw + (t - paw) * 0.86, Vector2(r * 0.17, r * 0.2), PAD)
	if butter:
		for spot: Array in [[Vector2(-0.45, -0.1), 0.42], [Vector2(0.5, 0.35), 0.34], [Vector2(0.1, 0.75), 0.28]]:
			var at: Vector2 = paw + (spot[0] as Vector2) * r
			var rr: float = r * float(spot[1])
			canvas.draw_circle(at, rr, BUTTER)
			canvas.draw_arc(at, rr, 0.0, TAU, 20, BUTTER_EDGE, 1.5, true)
			canvas.draw_circle(at + Vector2(-0.3, -0.3) * rr, rr * 0.3, Color.WHITE)


static func _ellipse(canvas: Control, c: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for k in 16:
		var a := TAU * k / 16.0
		points.append(c + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	canvas.draw_colored_polygon(points, color)


## The question's picture: a buttery paw under the water (pale), an arrow, then a clean paw (`soap`
## false: "응, 지워져") or a soap bar with bubbles ("아니, 비누가 있어야 해"). The result is the one the choice
## says (orange, thick), the start pale.
static func predict(canvas: Control, r: Rect2, soap: bool, strong: Color, pale: Color) -> void:
	canvas.draw_line(Vector2(r.position.x, r.end.y), r.end, OUTLINE, 3.0)
	var base := r.end.y - 2.0
	var h := r.size.y * 0.62
	var left := Vector2(r.position.x + r.size.x * 0.2, base)
	canvas.draw_line(left + Vector2(h * 0.05, -r.size.y * 0.98), left + Vector2(h * 0.05, -h * 1.08), WATER, 4.0, true)
	hand(canvas, left, h, true, pale)
	PredictPictures._arrow(canvas, Vector2(r.position.x + r.size.x * 0.4, base - r.size.y * 0.4), Vector2(r.position.x + r.size.x * 0.56, base - r.size.y * 0.4), pale, 3.0)
	var right := Vector2(r.position.x + r.size.x * 0.76, base)
	if soap:
		bar(canvas, right + Vector2(0.0, -h * 0.35), h * 0.8)
		canvas.draw_rect(Rect2(right + Vector2(-h * 0.4, -h * 0.55), Vector2(h * 0.8, h * 0.4)), strong, false, 4.0)
		for b: Array in [[Vector2(-0.3, -0.85), 0.12], [Vector2(0.1, -1.0), 0.15], [Vector2(0.35, -0.75), 0.1]]:
			bubble(canvas, right + (b[0] as Vector2) * h, h * float(b[1]))
	else:
		hand(canvas, right, h, false, strong, 3.0)


## Dugi's card (ExplainPictures "soap_grain"): water all round, a big yellow oil drop in the middle, soap
## grains round it: each a little round head out in the water (pink) and a zigzag tail stuck into the oil;
## a few loose grains in the water. No letters.
static func explain(p: ExplainPictures.Pen) -> void:
	p.sky(Color8(206, 236, 255), Color8(150, 206, 244))
	var rng := RandomNumberGenerator.new()
	rng.seed = 161
	for i in 7:
		var at := Vector2(rng.randf_range(40, 392), rng.randf_range(30, 250))
		p.ellipse(at, 6.0, 6.0, Color(1, 1, 1, 0.35))
		p.ring(at, 6.0, 6.0, Color(1, 1, 1, 0.7), 1.5)
	var c := Vector2(216, 140)
	var drop := ExplainPictures.blob(c, 74, 62, 161, 18, 0.12)
	p.fill(drop, Color8(255, 216, 74))
	p.ring_points(drop, Color8(217, 164, 0), 3.0)
	p.ellipse(c + Vector2(-28, -24), 16, 10, Color(1, 1, 1, 0.6))
	var count := 12
	for i in count:
		var a := TAU * i / count + 0.2
		var dir := Vector2.from_angle(a)
		var head := c + Vector2(dir.x * 112.0, dir.y * 96.0)
		_grain(p, head, c + Vector2(dir.x * 46.0, dir.y * 38.0))
	for loose: Array in [[Vector2(52, 56), Vector2(80, 70)], [Vector2(380, 230), Vector2(352, 214)], [Vector2(372, 50), Vector2(350, 72)]]:
		_grain(p, loose[0], loose[1])


## One soap grain: its tail from `tail_end` to the head at `head` (a zigzag), the round head over it.
static func _grain(p: ExplainPictures.Pen, head: Vector2, tail_end: Vector2) -> void:
	var along := tail_end - head
	var n := along.normalized().orthogonal() * 5.0
	var zig := PackedVector2Array()
	for k in 7:
		zig.append(head + along * (k / 6.0) + (n if k % 2 == 1 else -n if k > 0 else Vector2.ZERO))
	p.line(zig, Color8(120, 90, 60), 3.0)
	p.ellipse(head, 11.0, 11.0, Color8(236, 98, 150))
	p.ring(head, 11.0, 11.0, Color8(176, 60, 110), 2.0)
	p.ellipse(head + Vector2(-3.5, -3.5), 3.0, 3.0, Color(1, 1, 1, 0.85))
