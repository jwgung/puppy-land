## The 불꽃 색 spot's drawings (#167, 2026-12-03), called from PickPictures and PredictPictures: the three powder buttons
## (a glass jar with its powder heaped in it and a wooden lid: salt white, copper powder a 10-won coin's colour, firework
## powder red; the approved mockup's jars, no names: the substances' names are in the guardian's note only) and the
## question's two pictures (salt falling into the brazier's fire, which burns yellow or blue). Drawn with the canvas's 2D
## calls (no textures, no words) in the storybook colours. The kinds the two screens list are PICK_KINDS and PREDICT_KINDS:
## they are the only list of them. Curie-lines.md 12 has no card for Dugi: none is drawn.
class_name FlamePictures
extends RefCounted

## The powder buttons (kid.picks.cond: salt, copper powder, firework powder, the order of FlameModel.SEQUENCE) and the
## question's (yellow, blue).
const PICK_KINDS := ["flame_salt", "flame_copper", "flame_firework"]
const PREDICT_KINDS := ["flame_yellow", "flame_blue"]
const LID := ArtPalette.WOOD_GRAIN
## The blue flame of the question's other answer, as a flame palette (FlameProps: rim, mid, core).
const BLUE_FLAME := [ArtPalette.BLUE, LensArt.RAINBOW[6], ArtPalette.PAPER]
## A jar's width and height (share of the picture's height), its lid's height (share of the jar's), how high the powder
## fills it.
const JAR_W := 0.62
const JAR_H := 0.74
const LID_H := 0.17
const FILL := 0.5


## A powder button: a glass jar with `powder` heaped in it and its lid.
static func pick(canvas: Control, r: Rect2, kind: String) -> void:
	var powder := float(FlameModel.SEQUENCE[PICK_KINDS.find(kind)])
	var h := r.size.y * JAR_H
	var w := r.size.y * JAR_W
	var jar := Rect2(Vector2(r.get_center().x - w * 0.5, r.end.y - h), Vector2(w, h))
	canvas.draw_rect(jar, FirePictures.GLASS)
	var color: Color = FlameProps.POWDERS[powder]
	var top := jar.end.y - h * FILL
	var heap := PackedVector2Array()
	for k in 13:
		var a := PI * k / 12.0
		heap.append(Vector2(jar.get_center().x - cos(a) * (w * 0.5 - 3.0), top + h * 0.12 - sin(a) * h * 0.14))
	heap.append(Vector2(jar.end.x - 3.0, jar.end.y - 3.0))
	heap.append(Vector2(jar.position.x + 3.0, jar.end.y - 3.0))
	canvas.draw_colored_polygon(heap, color)
	canvas.draw_polyline(heap + PackedVector2Array([heap[0]]), color.darkened(0.3), 2.0, true)
	canvas.draw_rect(jar, FirePictures.GLASS_EDGE, false, 3.0)
	canvas.draw_line(jar.position + Vector2(w * 0.18, h * 0.25), jar.position + Vector2(w * 0.18, h * 0.6), Color(1, 1, 1, 0.8), 2.0)
	var lid := Rect2(jar.position + Vector2(-w * 0.08, -h * LID_H * 0.6), Vector2(w * 1.16, h * LID_H))
	canvas.draw_rect(lid, LID)


## The question's picture: salt falling into the brazier's fire, which burns yellow (`yellow`) or blue. The result is the
## one the choice says (orange, thick), the other pale.
static func predict(canvas: Control, r: Rect2, yellow: bool, strong: Color, pale: Color) -> void:
	canvas.draw_line(Vector2(r.position.x, r.end.y), r.end, FirePictures.OUTLINE, 3.0)
	var c := Vector2(r.get_center().x, r.end.y - 2.0)
	var bowl_w := r.size.y * 0.5
	var bowl_h := r.size.y * 0.2
	var stem := PackedVector2Array([c + Vector2(-bowl_w * 0.3, 0.0), c + Vector2(bowl_w * 0.3, 0.0), c + Vector2(bowl_w * 0.15, -bowl_h), c + Vector2(-bowl_w * 0.15, -bowl_h)])
	canvas.draw_colored_polygon(stem, FlameProps.BRASS.darkened(0.12))
	var rim := c + Vector2(0.0, -bowl_h * 2.0)
	var bowl := PackedVector2Array([c + Vector2(-bowl_w * 0.25, -bowl_h), c + Vector2(bowl_w * 0.25, -bowl_h), rim + Vector2(bowl_w * 0.5, 0.0), rim + Vector2(-bowl_w * 0.5, 0.0)])
	canvas.draw_colored_polygon(bowl, FlameProps.BRASS)
	var colors: Array = FlameProps.YELLOW if yellow else BLUE_FLAME
	var size := r.size.y * 0.55
	for k: int in [-1, 1]:
		FirePictures.flame(canvas, rim + Vector2(k * bowl_w * 0.22, 0.0), size * 0.65, colors[1], colors[0], colors[2])
	FirePictures.flame(canvas, rim, size, colors[1], colors[0], colors[2])
	for k in 4:
		canvas.draw_circle(rim + Vector2(-bowl_w * 0.55 + k * 3.0, -size * (0.95 - 0.18 * k)), 2.2, FlameProps.POWDERS[FlameModel.SALT].darkened(0.08))
	var box := Rect2(Vector2(c.x - r.size.x * 0.3, r.position.y + 2.0), Vector2(r.size.x * 0.6, r.size.y - 4.0))
	canvas.draw_rect(box, strong if yellow else pale, false, 4.0)
