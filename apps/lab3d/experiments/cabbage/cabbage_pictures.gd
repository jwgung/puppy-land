## The 신 것과 미끈한 것 spot's drawings (#162, 2026-12-01), called from PickPictures and PredictPictures: the four
## condition buttons (a vinegar bottle, a lemon, a bottle of soapy water, a jar of baking soda: no names on them, as
## the story's torn labels) and the question's two pictures (a cup of purple cabbage water with a drop going in, an arrow, then
## the cup gone red or gone green). Drawn with the canvas's 2D calls (no textures, no words) in the storybook colours.
class_name CabbagePictures
extends RefCounted

const OUTLINE := Color("8a6a46")
const GLASS := Color("eaf6ff")
const GLASS_EDGE := Color("7c93a8")
const VINEGAR := Color("d9a441")
const LEMON := Color("ffd83a")
const LEMON_LEAF := Color("5fb04a")
const SOAP := Color("8fd3ee")
const SOAP_WHITE := Color("f4fbff")
const SODA := Color("f6f6f2")
const LID := Color("6aa9d0")
const CORK := Color("c68b59")
const RED_WATER := Color("e4364e")
const GREEN_WATER := Color("45c45c")
const PURPLE_WATER := Color("8a4fc9")


## The thing's button picture: `kind` 0 vinegar, 1 lemon, 2 soapy water, 3 baking soda, filling `r`.
static func thing(canvas: Control, r: Rect2, kind: int) -> void:
	var c := r.get_center()
	var h := r.size.y * 0.8
	var base := Vector2(c.x, r.end.y - r.size.y * 0.08)
	match kind:
		0:   # a bottle with a cork
			var w := h * 0.34
			canvas.draw_rect(Rect2(base + Vector2(-w * 0.5, -h * 0.62), Vector2(w, h * 0.62)), VINEGAR)
			canvas.draw_rect(Rect2(base + Vector2(-w * 0.2, -h * 0.9), Vector2(w * 0.4, h * 0.3)), VINEGAR)
			canvas.draw_rect(Rect2(base + Vector2(-w * 0.25, -h), Vector2(w * 0.5, h * 0.1)), CORK)
			canvas.draw_rect(Rect2(base + Vector2(-w * 0.5, -h * 0.62), Vector2(w, h * 0.62)), OUTLINE, false, 2.0)
		1:   # a lemon with its two ends
			var rx := h * 0.4
			var ry := h * 0.3
			var middle := base + Vector2(0.0, -ry)
			var body := PackedVector2Array()
			for i in 24:
				var a := TAU * i / 24.0
				body.append(middle + Vector2(cos(a) * rx, sin(a) * ry))
			canvas.draw_colored_polygon(body, LEMON)
			canvas.draw_colored_polygon(PackedVector2Array([middle + Vector2(rx * 0.9, -ry * 0.1), middle + Vector2(rx * 1.2, -ry * 0.25), middle + Vector2(rx * 0.95, ry * 0.2)]), LEMON)
			canvas.draw_colored_polygon(PackedVector2Array([middle + Vector2(-rx * 0.1, -ry * 0.95), middle + Vector2(rx * 0.3, -ry * 1.5), middle + Vector2(rx * 0.55, -ry * 0.8)]), LEMON_LEAF)
			canvas.draw_polyline(body + PackedVector2Array([body[0]]), OUTLINE, 2.0, true)
		2:   # a pump bottle of soapy water
			var w := h * 0.42
			canvas.draw_rect(Rect2(base + Vector2(-w * 0.5, -h * 0.6), Vector2(w, h * 0.6)), SOAP)
			canvas.draw_rect(Rect2(base + Vector2(-w * 0.18, -h * 0.76), Vector2(w * 0.36, h * 0.16)), SOAP_WHITE)
			canvas.draw_rect(Rect2(base + Vector2(-w * 0.1, -h * 0.9), Vector2(w * 0.2, h * 0.14)), SOAP_WHITE)
			canvas.draw_rect(Rect2(base + Vector2(-w * 0.1, -h * 0.94), Vector2(w * 0.55, h * 0.07)), SOAP_WHITE)
			canvas.draw_rect(Rect2(base + Vector2(-w * 0.5, -h * 0.6), Vector2(w, h * 0.6)), OUTLINE, false, 2.0)
			canvas.draw_circle(base + Vector2(w * 0.1, -h * 0.28), h * 0.07, SOAP_WHITE)
			canvas.draw_circle(base + Vector2(-w * 0.15, -h * 0.4), h * 0.045, SOAP_WHITE)
		_:   # a jar of baking soda
			var w := h * 0.62
			canvas.draw_rect(Rect2(base + Vector2(-w * 0.5, -h * 0.55), Vector2(w, h * 0.55)), SODA)
			canvas.draw_rect(Rect2(base + Vector2(-w * 0.56, -h * 0.66), Vector2(w * 1.12, h * 0.13)), LID)
			canvas.draw_rect(Rect2(base + Vector2(-w * 0.5, -h * 0.55), Vector2(w, h * 0.55)), OUTLINE, false, 2.0)
			for k in 4:
				canvas.draw_circle(base + Vector2(-w * 0.3 + k * w * 0.2, -h * (0.18 + 0.1 * (k % 2))), h * 0.025, GLASS_EDGE)


## A cup (a trapezoid, its top at `top`, `width` across there) of water in `water`, drawn in `r`.
static func cup(canvas: Control, top: Vector2, width: float, height: float, water: Color, edge: Color) -> void:
	var shell := PackedVector2Array([top + Vector2(-width * 0.5, 0.0), top + Vector2(width * 0.5, 0.0), top + Vector2(width * 0.38, height), top + Vector2(-width * 0.38, height)])
	canvas.draw_colored_polygon(shell, GLASS)
	canvas.draw_colored_polygon(PackedVector2Array([top + Vector2(-width * 0.47, height * 0.25), top + Vector2(width * 0.47, height * 0.25), top + Vector2(width * 0.38, height), top + Vector2(-width * 0.38, height)]), water)
	var outline := shell.duplicate()
	outline.append(shell[0])
	canvas.draw_polyline(outline, edge, 4.0, true)


## The question's picture: a purple cup, an arrow, then the cup gone red (`green` false) or green. The result is
## the one the choice says (the strong colour's outline, thick), the first cup pale.
static func predict(canvas: Control, r: Rect2, green: bool, strong: Color, pale: Color) -> void:
	canvas.draw_line(Vector2(r.position.x, r.end.y), r.end, OUTLINE, 3.0)
	var base := r.end.y - 2.0
	var w := r.size.x * 0.26
	var h := r.size.y * 0.55
	cup(canvas, Vector2(r.position.x + r.size.x * 0.24, base - h), w, h, PURPLE_WATER, pale)
	# a drop falling into the first cup
	var drop := Vector2(r.position.x + r.size.x * 0.24, base - h - r.size.y * 0.16)
	canvas.draw_circle(drop, r.size.y * 0.05, OUTLINE)
	PredictPictures._arrow(canvas, Vector2(r.position.x + r.size.x * 0.45, base - h * 0.5), Vector2(r.position.x + r.size.x * 0.56, base - h * 0.5), pale, 3.0)
	cup(canvas, Vector2(r.position.x + r.size.x * 0.76, base - h), w, h, GREEN_WATER if green else RED_WATER, strong)
