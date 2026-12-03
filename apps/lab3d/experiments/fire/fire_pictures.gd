## The 불이 타려면 spot's drawings (#165, 2026-12-02), called from PickPictures, PredictPictures and ExplainPictures: the three
## condition buttons (a candle with a small glass cup upside down beside it = 작은 컵; with a big one = 큰 컵; with the bubble
## bottle and its gas = 거품 병), the question's two pictures (a candle under a cup gone out with a wisp of smoke, or still
## burning) and Dugi's card (curie-lines.md 10: "[그림: 심지·공기·불꽃 세 그림이 둥글게 이어진 모양]"). Drawn with the canvas's 2D
## calls (no textures, no words) in the storybook colours.
class_name FirePictures
extends RefCounted

## The condition buttons' pictures (kid.picks.cond: small cup, big cup, the bubble bottle) and the question's (out, burns),
## in the order the drawings take them (PickPictures and PredictPictures list them from here).
const COND_KINDS := ["fire_small", "fire_big", "fire_bottle"]
const PREDICT_KINDS := ["fire_out", "fire_burns"]
const WAX := Color("fff3da")
const WAX_EDGE := Color("c9a46a")
const WICK := Color("3a2a20")
const FLAME := Color("ffc61a")
const FLAME_RIM := Color("ff7a1a")
const FLAME_CORE := Color("fff6c8")
const GLASS := Color(0.86, 0.95, 1.0, 0.55)
const GLASS_EDGE := Color("7c93a8")
const SMOKE := Color(0.5, 0.5, 0.55, 0.8)
const GAS := Color("c9daf2")
const OUTLINE := Color("8a6a46")
## The cups' size in a picture (share of the height): the small and the big one.
const CUP_TALL := [0.42, 0.62]


## A candle (its foot's middle at `foot`, `tall` high) and its wick; returns the wick's top.
static func candle(canvas: Control, foot: Vector2, tall: float) -> Vector2:
	var half := tall * 0.22
	var body := Rect2(foot + Vector2(-half, -tall), Vector2(half * 2.0, tall))
	canvas.draw_rect(body, WAX)
	canvas.draw_rect(body, WAX_EDGE, false, 2.0)
	var top := foot + Vector2(0.0, -tall)
	canvas.draw_line(top, top + Vector2(0.0, -tall * 0.14), WICK, 2.5)
	return top + Vector2(0.0, -tall * 0.14)


## A flame on the wick top `at`, `size` tall: a drop, round below and pointed above, with a pale core; a candle's colours
## unless others are given (the 불꽃 색 spot's pictures, #167).
static func flame(canvas: Control, at: Vector2, size: float, body := FLAME, rim := FLAME_RIM, pale := FLAME_CORE) -> void:
	var points := PackedVector2Array()
	var core := PackedVector2Array()
	for k in 24:
		var s := k / 23.0
		var w := 2.6 * sqrt(s) * pow(1.0 - s, 0.9) * size * 0.2
		points.append(at + Vector2(w, -s * size))
		core.append(at + Vector2(w * 0.45, -s * size * 0.55))
	for k in range(23, -1, -1):
		var p := points[k]
		points.append(Vector2(2.0 * at.x - p.x, p.y))
		var q := core[k]
		core.append(Vector2(2.0 * at.x - q.x, q.y))
	canvas.draw_colored_polygon(points, body)
	canvas.draw_polyline(points, rim, 2.0, true)
	canvas.draw_colored_polygon(core, pale)


## A wavy wisp of smoke rising from `at`, `size` tall.
static func smoke(canvas: Control, at: Vector2, size: float) -> void:
	var wisp := PackedVector2Array()
	for k in 12:
		var s := k / 11.0
		wisp.append(at + Vector2(sin(s * TAU * 1.2) * size * 0.12, -s * size))
	canvas.draw_polyline(wisp, SMOKE, 3.0, true)


## A glass cup upside down (its mouth's middle at `foot`, `half` its half width, `tall` high).
static func cup(canvas: Control, foot: Vector2, half: float, tall: float) -> void:
	var outline := PackedVector2Array([foot + Vector2(-half, 0.0), foot + Vector2(-half * 0.9, -tall), foot + Vector2(half * 0.9, -tall), foot + Vector2(half, 0.0)])
	canvas.draw_colored_polygon(outline, GLASS)
	canvas.draw_polyline(outline, GLASS_EDGE, 2.5, true)
	canvas.draw_line(foot + Vector2(-half * 0.55, -tall * 0.15), foot + Vector2(-half * 0.5, -tall * 0.8), Color(1, 1, 1, 0.8), 2.0)


## The condition button's picture: `kind` 0 the small cup, 1 the big cup (each upside down beside a burning candle), 2 the
## bubble bottle (its vinegar fizzing, no balloon) with its gas.
static func cond_button(canvas: Control, r: Rect2, kind: int) -> void:
	var ground := r.end.y - 2.0
	var candle_foot := Vector2(r.position.x + r.size.x * 0.3, ground)
	flame(canvas, candle(canvas, candle_foot, r.size.y * 0.32), r.size.y * 0.24)
	var right := Vector2(r.position.x + r.size.x * 0.68, ground)
	if kind < 2:
		var cup_tall: float = r.size.y * float(CUP_TALL[kind])
		cup(canvas, right, cup_tall * 0.42, cup_tall)
		return
	var tall := r.size.y * 0.6
	var mouth := BubblePictures.bottle(canvas, right, minf(r.size.x * 0.13, tall * 0.34), tall, BubblePictures.VINEGAR, 0.4, true)
	for k in 3:
		canvas.draw_circle(mouth + Vector2(-6.0 - 7.0 * k, -4.0 + 5.0 * k), 4.0 + k, GAS)


## The question's picture: a candle under a cup, gone out with a wisp of smoke (`out`) or still burning. The result is the
## one the choice says (orange, thick), the other pale.
static func predict(canvas: Control, r: Rect2, out: bool, strong: Color, pale: Color) -> void:
	canvas.draw_line(Vector2(r.position.x, r.end.y), r.end, OUTLINE, 3.0)
	var foot := Vector2(r.get_center().x, r.end.y - 2.0)
	var top := candle(canvas, foot, r.size.y * 0.32)
	if out:
		smoke(canvas, top, r.size.y * 0.4)
	else:
		flame(canvas, top, r.size.y * 0.26)
	var tall := r.size.y * 0.8
	cup(canvas, foot, minf(r.size.x * 0.22, tall * 0.4), tall)
	var box := Rect2(Vector2(foot.x - r.size.x * 0.3, r.position.y + 2.0), Vector2(r.size.x * 0.6, r.size.y - 4.0))
	canvas.draw_rect(box, strong if out else pale, false, 4.0)


## Dugi's card (ExplainPictures "fire_triangle"): three round badges joined in a ring by arrows: the candle's wick (what
## burns, bottom left), the air (blue swirls, bottom right) and the flame's heat (top), on a warm paper sky. No letters.
static func explain(p: ExplainPictures.Pen) -> void:
	p.sky(Color8(255, 240, 214), Color8(250, 226, 190))
	var c := Vector2(216, 150)
	var spots: Array[Vector2] = [c + Vector2(0, -78), c + Vector2(-104, 56), c + Vector2(104, 56)]
	# The ring: three arrows from badge to badge, round the middle.
	for i in 3:
		var a0 := (spots[i] - c).angle() + 0.42
		var a1 := (spots[(i + 1) % 3] - c).angle() - 0.42
		if a1 < a0:
			a1 += TAU
		p.arrow(ExplainPictures.arc_points(c, 118, 100, rad_to_deg(a0), rad_to_deg(a1), 0.0, 24), Color8(226, 104, 60), ExplainPictures.ARROW_WIDTH, Color8(176, 70, 34))
	for at: Vector2 in spots:
		p.soft_shadow(at + Vector2(0, 4), 48, 0.25)
		p.ellipse(at, 48, 48, Color8(255, 251, 240))
		p.ring(at, 48, 48, Color8(201, 141, 79), 3.0)
	# The heat: a flame with a warm glow.
	var top := spots[0]
	p.glow(top + Vector2(0, -2), 34, Color8(255, 198, 26), 0.7)
	var drop := PackedVector2Array()
	for k in 25:
		var s := k / 24.0
		drop.append(top + Vector2(2.6 * sqrt(s) * pow(1.0 - s, 0.9) * 13.0, 26.0 - s * 60.0))
	for k in range(24, -1, -1):
		drop.append(Vector2(2.0 * top.x - drop[k].x, drop[k].y))
	p.fill(drop, Color8(255, 170, 30))
	p.ring_points(drop, Color8(226, 104, 60), 2.5)
	p.ellipse(top + Vector2(0, 12), 7, 12, Color8(255, 246, 200))
	for spark: Vector2 in [Vector2(-22, -18), Vector2(20, -24), Vector2(-14, -38), Vector2(16, -6)]:
		p.ellipse(top + spark, 2.5, 2.5, Color8(255, 198, 26))
	# What burns: a candle and its wick.
	var fuel := spots[1]
	p.ellipse(fuel + Vector2(0, 32), 24, 6, Color8(224, 97, 74))
	p.fill(ExplainPictures.rect_points(Rect2(fuel + Vector2(-14, -16), Vector2(28, 46))), Color8(255, 243, 218))
	p.ring_points(ExplainPictures.rect_points(Rect2(fuel + Vector2(-14, -16), Vector2(28, 46))), Color8(201, 164, 106), 2.0)
	p.line(PackedVector2Array([fuel + Vector2(0, -16), fuel + Vector2(2, -30)]), Color8(58, 42, 32), 4.0)
	# The air: blue swirls.
	var air := spots[2]
	for k in 3:
		var y := -18.0 + k * 16.0
		var swirl := PackedVector2Array()
		for i in 13:
			var s := i / 12.0
			swirl.append(air + Vector2(-28.0 + s * 50.0, y + sin(s * TAU) * 5.0))
		p.line(swirl, Color8(77, 143, 214), 4.0)
