## The 녹슨 쇠 spot's drawings (#166, 2026-12-02), called from PickPictures and PredictPictures: the bowl buttons (a dry
## bowl, a bowl of water, a bowl of salt water with white grains at its bottom), the nail buttons (a bare silver nail, a
## nail with a gold gloss of oil and a drop) and the question's two pictures (a nail in a dry bowl, still shining, or in a
## bowl of water, spotted with red rust). Drawn with the canvas's 2D calls (no textures, no words) in the storybook
## colours. The kinds the two screens list are PICK_KINDS and PREDICT_KINDS: they are the only list of them.
class_name RustPictures
extends RefCounted

const BOWL_DRY := "rust_bowl_dry"
const BOWL_WATER := "rust_bowl_water"
const BOWL_SALT := "rust_bowl_salt"
const NAIL_BARE := "rust_nail_bare"
const NAIL_OIL := "rust_nail_oil"
const PICK_KINDS := [BOWL_DRY, BOWL_WATER, BOWL_SALT, NAIL_BARE, NAIL_OIL]
const PREDICT_DRY := "rust_dry_bowl"
const PREDICT_WET := "rust_water_bowl"
const PREDICT_KINDS := [PREDICT_DRY, PREDICT_WET]
## The bowl's content: what a bowl picture shows, and the bowl button kinds' content.
enum Fill { DRY, WATER, SALT }
const FILLS := {BOWL_DRY: Fill.DRY, BOWL_WATER: Fill.WATER, BOWL_SALT: Fill.SALT}

const GLASS := Color("eaf6ff")
const GLASS_EDGE := Color("7c93a8")
const WATER := Color("8fd0f2")
const SALT_WATER := Color("d7f0e6")
const GRAIN := Color("ffffff")
const DRY_FLOOR := Color("d9a56a")
const METAL := Color("aab3bd")
const METAL_HEAD := Color("c9d0d8")
const RUST := Color("e0701f")
const RUST_DARK := Color("8a3a14")
const OIL := Color("ffd24a")
const GLINT := Color("fffbe8")
const OUTLINE := Color("8a6a46")
## The nail's proportions against its length: the shaft's half width, the head's half width and thickness, the point.
const SHAFT := 0.05
const HEAD_HALF := 0.15
const HEAD_THICK := 0.07
const POINT := 0.16
## A bowl's walls lean in to this share of its width at the foot, and its water fills this much of its height.
const FOOT_SHARE := 0.7
const WATER_LEVEL := 0.62
## How many rust spots the rusty nail wears, and how many grains lie in the salt water.
const SPOTS := 7
const GRAINS := 6


## A bowl (its foot's middle at `foot`, `half` its half width at the top, `tall` high) with `fill` in it. Returns the bowl's
## rectangle.
static func bowl(canvas: Control, foot: Vector2, half: float, tall: float, fill: Fill) -> Rect2:
	var low := half * FOOT_SHARE
	var top_l := foot + Vector2(-half, -tall)
	var top_r := foot + Vector2(half, -tall)
	canvas.draw_colored_polygon(PackedVector2Array([top_l, top_r, foot + Vector2(low, 0.0), foot + Vector2(-low, 0.0)]), GLASS)
	if fill == Fill.DRY:
		canvas.draw_rect(Rect2(foot + Vector2(-low + 2.0, -4.0), Vector2(low * 2.0 - 4.0, 3.0)), DRY_FLOOR)
	else:
		var level := tall * (1.0 - WATER_LEVEL)
		var at := lerpf(low, half, WATER_LEVEL)
		canvas.draw_colored_polygon(PackedVector2Array([foot + Vector2(-at, -tall + level), foot + Vector2(at, -tall + level), foot + Vector2(low, 0.0), foot + Vector2(-low, 0.0)]), WATER if fill == Fill.WATER else SALT_WATER)
		if fill == Fill.SALT:
			for k in GRAINS:
				canvas.draw_circle(foot + Vector2((k - (GRAINS - 1) * 0.5) * low * 0.28, -3.0 - (k % 2) * 3.0), 2.2, GRAIN)
	canvas.draw_polyline(PackedVector2Array([top_l, foot + Vector2(-low, 0.0), foot + Vector2(low, 0.0), top_r]), GLASS_EDGE, 3.0, true)
	canvas.draw_line(top_l, top_r, GLASS_EDGE, 3.0, true)
	return Rect2(top_l, Vector2(half * 2.0, tall))


## A nail from `head` to its point (the nail's `length` along that way): silver, or with rust spots (`rusty`), or with a
## gold gloss and a glint (`oiled`).
static func nail(canvas: Control, head: Vector2, point: Vector2, rusty: bool, oiled: bool) -> void:
	var along := (point - head).normalized()
	var across := along.orthogonal()
	var length := head.distance_to(point)
	var shaft := length * SHAFT
	var head_half := length * HEAD_HALF
	var base := head + along * length * HEAD_THICK
	var tip := point - along * length * POINT
	if oiled:
		canvas.draw_line(head + along * length * HEAD_THICK * 0.5, point - along * 2.0, OIL, shaft * 2.0 + 5.0, true)
	canvas.draw_colored_polygon(PackedVector2Array([base + across * shaft, tip + across * shaft, point, tip - across * shaft, base - across * shaft]), METAL)
	canvas.draw_colored_polygon(PackedVector2Array([head + across * head_half, head - across * head_half, base - across * head_half, base + across * head_half]), METAL_HEAD)
	if rusty:
		for k in SPOTS:
			var spot := head + along * length * (0.16 + 0.7 * fposmod(k * 0.618, 1.0)) + across * shaft * ((k % 3) - 1.0) * 0.6
			canvas.draw_circle(spot, shaft * (0.9 + 0.5 * (k % 2)), RUST if k % 3 else RUST_DARK)
		canvas.draw_circle(head + along * length * HEAD_THICK * 0.4 + across * head_half * 0.4, head_half * 0.35, RUST)
	if oiled:
		canvas.draw_circle(head + along * length * 0.3 - across * shaft * 0.3, shaft * 0.6, GLINT)
		canvas.draw_circle(head + along * length * 0.62 - across * shaft * 0.3, shaft * 0.45, GLINT)


## The pick button's picture for `kind` (one of PICK_KINDS): a bowl, or a nail lying slanted.
static func pick(canvas: Control, r: Rect2, kind: String) -> void:
	if FILLS.has(kind):
		var tall := r.size.y * 0.62
		bowl(canvas, Vector2(r.get_center().x, r.end.y - 4.0), minf(r.size.x * 0.34, tall * 0.95), tall, FILLS[kind])
		return
	var length := minf(r.size.x * 0.8, r.size.y * 1.1)
	var from := r.get_center() + Vector2(-0.3, -0.4) * length * 0.5
	nail(canvas, from, from + Vector2(0.6, 0.8) * length * 0.62, false, kind == NAIL_OIL)


## The question's picture (`kind` one of PREDICT_KINDS): a nail in a dry bowl, still shining, or in a bowl of water,
## spotted with rust. The one the choice says (the water bowl) is thick orange (`strong`), the other pale.
static func predict(canvas: Control, r: Rect2, kind: String, strong: Color, pale: Color) -> void:
	var wet := kind == PREDICT_WET
	canvas.draw_line(Vector2(r.position.x, r.end.y), r.end, OUTLINE, 3.0)
	var tall := r.size.y * 0.55
	var half := minf(r.size.x * 0.26, tall * 0.9)
	var foot := Vector2(r.get_center().x, r.end.y - 2.0)
	var box := bowl(canvas, foot, half, tall, Fill.WATER if wet else Fill.DRY)
	nail(canvas, foot + Vector2(half * 0.25, -tall * 1.3), foot + Vector2(-half * 0.15, -tall * 0.1), wet, false)
	canvas.draw_rect(Rect2(box.position - Vector2(2.0, tall * 0.5), box.size + Vector2(4.0, tall * 0.5 + 2.0)), strong if wet else pale, false, 4.0)
