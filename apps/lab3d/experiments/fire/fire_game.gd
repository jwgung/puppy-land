## The 불이 타려면 piece game (#165; curie-lines.md 10: "유리 상자 안에 조각이 있어! 촛불이 꺼져야 열린대." …
## "컵 없이 꺼졌어! 조각!"): the piece waits small inside a glass box on a wooden foot behind the candle, three lamps on the
## foot's front. Each stamp lights a lamp and the box gives a little hop; the last one (the flame out under the gas) opens
## the glass lid, the piece rises out of the box and jumps onto the table in front of the bread cat; the screen then flies
## it to the cat. Visual only.
class_name FireGame
extends LabGame

## The box: its middle (world, on the table behind the candle and left of it) and its size (m), the wooden foot's height.
const BOX_AT := Vector3(-0.55, KitchenSet.TABLE_TOP, -0.45)
const BOX_SIZE := Vector3(0.5, 0.42, 0.4)
const FOOT_H := 0.08
const GLASS := Color(0.86, 0.95, 1.0, 0.28)
const FRAME := Color("c98d4f")
## A stamp's hop (m, s), the lid's opening (rad, s), the piece's rise (m, s) and its jump to the table in front of the
## cat (s; where it lands from the cat's feet).
const HOP := 0.1
const HOP_S := 0.45
const LID_OPEN := 1.9
const LID_S := 0.6
const RISE := 0.55
const RISE_S := 0.5
const FLIGHT_S := 1.4
const LAND_FROM_CAT := Vector3(0.0, 0.0, 0.8)
const HIGHLIGHT_R := 0.6
## The piece waits small inside the box (and grows on its way out).
const HIDDEN_SIZE := 0.13

var box: Node3D
var lid: Node3D
var lamps: MeshInstance3D
var _lamps_lit := -1
var _hop_at := NEVER
var _open_at := NEVER
var _rise_at := NEVER


## The piece's place inside the box (world).
static func inside() -> Vector3:
	return BOX_AT + Vector3.UP * (FOOT_H + BOX_SIZE.y * 0.45)


func build() -> void:
	box = Node3D.new()
	box.name = "GlassBox"
	box.position = BOX_AT
	add_child(box)
	box.add_child(ArtKit.instance(_foot_mesh()))
	box.add_child(ArtKit.instance(_glass_mesh(), BubbleProps.see_through(2)))
	lid = Node3D.new()
	lid.name = "Lid"
	lid.position = Vector3(0.0, FOOT_H + BOX_SIZE.y, -BOX_SIZE.z * 0.5)
	box.add_child(lid)
	lid.add_child(ArtKit.instance(_lid_mesh(), BubbleProps.see_through(2)))
	lamps = MeshInstance3D.new()
	lamps.name = "Lamps"
	lamps.material_override = ArtKit.lit_material()
	box.add_child(lamps)
	make_piece(inside(), HIDDEN_SIZE)
	_jump(0)


func _show_lamps(lit: int) -> void:
	if lit == _lamps_lit:
		return
	_lamps_lit = lit
	var b := ArtKit.builder()
	add_lamps(b, Vector3(0.0, FOOT_H * 0.5, BOX_SIZE.z * 0.5 + 0.04), lit, 0.13, 0.035)
	lamps.mesh = b.commit()


## The box after `stamps` stamps: its lamps lit, the lid shut (open once the round is done).
func _jump(stamps: int) -> void:
	_hop_at = NEVER
	_open_at = NEVER
	_rise_at = NEVER
	_show_lamps(stamps)
	box.position = BOX_AT
	lid.rotation.x = -LID_OPEN if stamps >= stages else 0.0
	if piece != null and piece_state == "held":
		piece.position = inside()


func _cleared(_stage_index: int, last: bool) -> void:
	cheer_cat(last)
	SoundBoard.play(&"glint")
	_show_lamps(cleared)
	_hop_at = _t
	if last:
		_open_at = _t


func highlight_spots() -> Array:
	return [{"at": inside(), "radius": HIGHLIGHT_R}]


func _process(delta: float) -> void:
	super(delta)
	if box == null:
		return
	var hop := Vector3.UP * HOP * pulse(_hop_at, HOP_S)
	box.position = BOX_AT + hop
	if running(_hop_at) and progress(_hop_at, HOP_S) >= 1.0:
		_hop_at = NEVER
	if running(_open_at):
		lid.rotation.x = -LID_OPEN * eased(_open_at, LID_S)
		if progress(_open_at, LID_S) >= 1.0:
			_open_at = NEVER
			_rise_at = _t
	if piece == null or piece_state != "held":
		return
	piece.position = inside() + hop
	if running(_rise_at):
		piece.position = inside() + Vector3.UP * RISE * eased(_rise_at, RISE_S)
		if progress(_rise_at, RISE_S) >= 1.0:
			_rise_at = NEVER
			# Out of the box: down onto the table in front of the bread cat, growing on the way.
			var at := cat_spot(Vector3.ZERO)
			launch_to(Vector3(at.x, KitchenSet.TABLE_TOP, at.z) + LAND_FROM_CAT, FLIGHT_S, KitchenSet.TABLE_TOP, true)


## The wooden foot (local: its bottom middle at the origin) with the glass box's thin wooden edges on it.
static func _foot_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.9
	b.add_rounded_box(Transform3D(Basis(), Vector3(0.0, FOOT_H * 0.5, 0.0)), Vector3(BOX_SIZE.x + 0.08, FOOT_H, BOX_SIZE.z + 0.08), 0.02, 1, FRAME, FRAME.lightened(0.15))
	var half := BOX_SIZE * 0.5
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			b.add_rounded_box(Transform3D(Basis(), Vector3(sx * half.x, FOOT_H + half.y, sz * half.z)), Vector3(0.03, BOX_SIZE.y, 0.03), 0.0, 0, FRAME.darkened(0.15))
	return b.commit()


## The glass walls (local: on the foot), see-through.
static func _glass_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	var half := BOX_SIZE * 0.5
	var y0 := FOOT_H
	var y1 := FOOT_H + BOX_SIZE.y
	var corners := [Vector3(-half.x, 0.0, half.z), Vector3(half.x, 0.0, half.z), Vector3(half.x, 0.0, -half.z), Vector3(-half.x, 0.0, -half.z)]
	for i in 4:
		var a: Vector3 = corners[i]
		var c: Vector3 = corners[(i + 1) % 4]
		var n := (a + c).normalized()
		var quad := [a + Vector3.UP * y0, c + Vector3.UP * y0, c + Vector3.UP * y1, a + Vector3.UP * y1]
		b.add_triangle([quad[0], quad[1], quad[2]], [GLASS, GLASS, GLASS], n)
		b.add_triangle([quad[0], quad[2], quad[3]], [GLASS, GLASS, GLASS], n)
	return b.commit()


## The glass lid (local: hinged at the box's back top edge, lying forward) with a small gold knob at its front.
static func _lid_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.add_rounded_box(Transform3D(Basis(), Vector3(0.0, 0.015, BOX_SIZE.z * 0.5)), Vector3(BOX_SIZE.x + 0.02, 0.03, BOX_SIZE.z + 0.02), 0.0, 0, GLASS)
	b.add_rounded_box(Transform3D(Basis(), Vector3(0.0, 0.04, BOX_SIZE.z * 0.92)), Vector3(0.08, 0.04, 0.04), 0.01, 1, CHEST_GOLD, CHEST_GOLD.lightened(0.2))
	return b.commit()
