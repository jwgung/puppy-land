## The 이 지키기 spot's drawings (#163, 2026-12-01), called from PickPictures and PredictPictures: the cup buttons
## (a glass of vinegar or of a sour drink, both bubbling), the toothpaste buttons (an eggshell bare or in a
## white coat with blue sparkles) and the question's two pictures (an eggshell in a cup of vinegar: gone
## soft and sagging with bubbles, or still round and firm). Drawn with the canvas's 2D calls (no
## textures, no words) in the storybook colours.
class_name ToothPictures
extends RefCounted

const GLASS := Color("eaf6ff")
const GLASS_EDGE := Color("7c93a8")
const VINEGAR := Color("e6cf86")
const DRINK := Color("f5883a")
const BUBBLE := Color("fffbe8")
const SHELL := Color("f6ebd3")
const SHELL_EDGE := Color("8a6a46")
const SOFT := Color("f0dfa0")
const COAT := Color("ffffff")
const SPARKLE := Color("4aa8f5")
const OUTLINE := Color("8a6a46")


## A glass (its foot's middle at `foot`, `half` its half width at the top, `tall` high) filled to `fill` of
## its height with `liquid`; bubbles rise in it when `fizz`.
static func cup(canvas: Control, foot: Vector2, half: float, tall: float, liquid: Color, fill: float, fizz: bool) -> Rect2:
	var top_l := foot + Vector2(-half, -tall)
	var top_r := foot + Vector2(half, -tall)
	var low := half * 0.78
	canvas.draw_colored_polygon(PackedVector2Array([top_l, top_r, foot + Vector2(low, 0.0), foot + Vector2(-low, 0.0)]), GLASS)
	var level := tall * (1.0 - fill)
	var at := lerpf(low, half, 1.0 - level / tall)
	canvas.draw_colored_polygon(PackedVector2Array([foot + Vector2(-at, -tall + level), foot + Vector2(at, -tall + level), foot + Vector2(low, 0.0), foot + Vector2(-low, 0.0)]), liquid)
	if fizz:
		for k in 5:
			var x := foot.x + (k - 2) * half * 0.34
			canvas.draw_circle(Vector2(x, foot.y - tall * (0.2 + 0.13 * ((k * 3) % 5))), 2.5 + (k % 2), BUBBLE)
	var outline := PackedVector2Array([top_l, foot + Vector2(-low, 0.0), foot + Vector2(low, 0.0), top_r])
	canvas.draw_polyline(outline, GLASS_EDGE, 3.0, true)
	canvas.draw_line(top_l, top_r, GLASS_EDGE, 3.0, true)
	return Rect2(top_l, Vector2(half * 2.0, tall))


## An eggshell's half (its middle at `at`, `half` its half width): round and cream, or (`soft`) flatter and
## pale; in a white coat with blue sparkles when `coat`.
static func shell(canvas: Control, at: Vector2, half: float, soft: bool, coat: bool) -> void:
	var rx := half * (1.2 if soft else 1.0)
	var ry := half * (0.62 if soft else 1.18)
	var points := PackedVector2Array()
	for k in 28:
		var a := TAU * k / 28.0
		points.append(at + Vector2(cos(a) * rx, sin(a) * ry))
	canvas.draw_colored_polygon(points, SOFT if soft else SHELL)
	if coat:
		var wide := PackedVector2Array()
		for k in 28:
			var a := TAU * k / 28.0
			wide.append(at + Vector2(cos(a) * rx * 1.12, sin(a) * ry * 1.1))
		canvas.draw_colored_polygon(wide, COAT)
		for k in 4:
			canvas.draw_circle(at + Vector2((k - 1.5) * rx * 0.45, -ry * 0.25 + (k % 2) * ry * 0.45), maxf(2.5, half * 0.1), SPARKLE)
		canvas.draw_polyline(_closed(wide), OUTLINE, 2.0, true)
	else:
		canvas.draw_polyline(_closed(points), SHELL_EDGE, 2.0, true)
		if not soft:
			canvas.draw_circle(at + Vector2(-rx * 0.4, -ry * 0.2), maxf(2.0, half * 0.07), Color("c49a5a"))
			canvas.draw_circle(at + Vector2(rx * 0.3, ry * 0.15), maxf(2.0, half * 0.06), Color("c49a5a"))


static func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var out := points.duplicate()
	out.append(points[0])
	return out


## The cup button's picture: a glass of vinegar (`drink` false) or of the sour drink, bubbling.
static func cup_button(canvas: Control, r: Rect2, drink: bool) -> void:
	var tall := r.size.y * 0.86
	cup(canvas, Vector2(r.get_center().x, r.end.y - 2.0), minf(r.size.x * 0.28, tall * 0.4), tall, DRINK if drink else VINEGAR, 0.72, true)


## The toothpaste button's picture: the shell, bare or in a white coat.
static func paste_button(canvas: Control, r: Rect2, coated: bool) -> void:
	shell(canvas, r.get_center() + Vector2(0.0, r.size.y * 0.04), minf(r.size.x * 0.26, r.size.y * 0.34), false, coated)


## The question's picture: the shell in a glass of vinegar, gone soft with bubbles (`soft`) or still round
## and firm. The result is the one the choice says (orange, thick), the glass pale.
static func predict(canvas: Control, r: Rect2, soft: bool, strong: Color, pale: Color) -> void:
	canvas.draw_line(Vector2(r.position.x, r.end.y), r.end, OUTLINE, 3.0)
	var tall := r.size.y * 0.8
	var half := minf(r.size.x * 0.26, tall * 0.42)
	var foot := Vector2(r.get_center().x, r.end.y - 2.0)
	var box := cup(canvas, foot, half, tall, VINEGAR, 0.78, soft)
	shell(canvas, foot + Vector2(0.0, -tall * 0.2), half * 0.5, soft, false)
	canvas.draw_rect(box.grow(2.0), strong if soft else pale, false, 4.0)
