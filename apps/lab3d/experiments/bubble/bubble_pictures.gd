## The 거품 풍선 spot's drawings (#164, 2026-12-02), called from PickPictures and PredictPictures: the three condition buttons
## (a bottle of vinegar with a full balloon and bubbles = 식초와 소다; a bottle of vinegar with a limp balloon = 식초만; a bottle
## of water with a white cloud of soda and a limp balloon = 소다와 물) and the question's two pictures (a bottle with a full
## balloon and bubbles, or a bottle with a limp balloon). Drawn with the canvas's 2D calls (no textures, no words) in the
## storybook colours.
class_name BubblePictures
extends RefCounted

const GLASS := Color("eaf6ff")
const GLASS_EDGE := Color("7c93a8")
const VINEGAR := Color("e6b85a")
const WATER := Color("8fd0f2")
const BUBBLE := Color("fffbe8")
const SODA := Color("ffffff")
const BALLOON := Color("ff5d86")
const BALLOON_EDGE := Color("b3224f")
const OUTLINE := Color("8a6a46")


## A bottle (its foot's middle at `foot`, `half` its half width, `tall` high: the body, a shoulder and a neck) filled to
## `fill` of the body with `liquid`; bubbles in it when `fizz`. Returns the neck's top middle (where the balloon goes).
static func bottle(canvas: Control, foot: Vector2, half: float, tall: float, liquid: Color, fill: float, fizz: bool) -> Vector2:
	var body_h := tall * 0.62
	var neck_half := half * 0.34
	var neck_top := foot + Vector2(0.0, -tall)
	var shoulder := foot + Vector2(0.0, -body_h)
	var outline := PackedVector2Array([
		neck_top + Vector2(-neck_half, 0.0), shoulder + Vector2(-neck_half, -tall * 0.12), shoulder + Vector2(-half, 0.0),
		foot + Vector2(-half, 0.0), foot + Vector2(half, 0.0), shoulder + Vector2(half, 0.0),
		shoulder + Vector2(neck_half, -tall * 0.12), neck_top + Vector2(neck_half, 0.0)])
	canvas.draw_colored_polygon(outline, GLASS)
	var top := foot.y - body_h * fill
	canvas.draw_rect(Rect2(Vector2(foot.x - half + 1.5, top), Vector2(half * 2.0 - 3.0, foot.y - top - 1.5)), liquid)
	if fizz:
		for k in 5:
			canvas.draw_circle(Vector2(foot.x + (k - 2) * half * 0.34, foot.y - body_h * (0.18 + 0.15 * ((k * 3) % 5))), 2.4 + (k % 2), BUBBLE)
	canvas.draw_polyline(outline, GLASS_EDGE, 3.0, true)
	return neck_top


## A balloon on the neck top `mouth`: limp (a small drop) or full (round and big).
static func balloon(canvas: Control, mouth: Vector2, size: float, full: bool) -> void:
	var r := size * (0.5 if full else 0.2)
	var centre := mouth + Vector2(0.0, -r * (1.05 if full else 1.3))
	var points := PackedVector2Array()
	for k in 28:
		var a := TAU * k / 28.0
		var squeeze := 1.0 if full else 0.8
		points.append(centre + Vector2(cos(a) * r * squeeze, sin(a) * r * (1.0 if full else 1.25)))
	canvas.draw_colored_polygon(points, BALLOON)
	var closed := points.duplicate()
	closed.append(points[0])
	canvas.draw_polyline(closed, BALLOON_EDGE, 2.0, true)
	canvas.draw_line(mouth + Vector2(-4.0, 0.0), mouth + Vector2(4.0, 0.0), BALLOON_EDGE, 5.0)
	if full:
		canvas.draw_circle(centre + Vector2(-r * 0.35, -r * 0.35), maxf(2.5, r * 0.14), Color(1, 1, 1, 0.7))


## A cloud of soda that sinks through the water (soda in water: it only dissolves).
static func cloud(canvas: Control, at: Vector2, half: float) -> void:
	for k in 4:
		canvas.draw_circle(at + Vector2((k - 1.5) * half * 0.5, (k % 2) * half * 0.35), half * (0.38 - 0.04 * (k % 2)), Color(1, 1, 1, 0.8))


## The condition button's picture: `kind` 0 vinegar and soda (full balloon, bubbles), 1 vinegar only (limp balloon),
## 2 soda in water (limp balloon, a cloud of soda in the water).
static func cond_button(canvas: Control, r: Rect2, kind: int) -> void:
	var tall := r.size.y * 0.55
	var half := minf(r.size.x * 0.2, tall * 0.34)
	var foot := Vector2(r.get_center().x, r.end.y - 2.0)
	var mouth := bottle(canvas, foot, half, tall, WATER if kind == 2 else VINEGAR, 0.7, kind == 0)
	if kind == 2:
		cloud(canvas, foot + Vector2(0.0, -tall * 0.28), half * 0.8)
	balloon(canvas, mouth, r.size.y * 0.4, kind == 0)


## The question's picture: a bottle of vinegar with a full balloon and bubbles (`fizz`) or a limp balloon and no bubbles. The
## result is the one the choice says (orange, thick), the other pale.
static func predict(canvas: Control, r: Rect2, fizz: bool, strong: Color, pale: Color) -> void:
	canvas.draw_line(Vector2(r.position.x, r.end.y), r.end, OUTLINE, 3.0)
	var tall := r.size.y * 0.55
	var half := minf(r.size.x * 0.17, tall * 0.34)
	var foot := Vector2(r.get_center().x, r.end.y - 2.0)
	var mouth := bottle(canvas, foot, half, tall, VINEGAR, 0.7, fizz)
	balloon(canvas, mouth, r.size.y * 0.4, fizz)
	var box := Rect2(Vector2(foot.x - r.size.x * 0.3, r.position.y + 2.0), Vector2(r.size.x * 0.6, r.size.y - 4.0))
	canvas.draw_rect(box, strong if fizz else pale, false, 4.0)
