## The 녹슨 쇠 piece game (#166; curie-lines.md 11: "반짝반짝 그대로! 조각!"): the piece is shut in a little tool chest
## standing on the table's back right, three lamps on its front. Each stamp lights a lamp and the chest gives a little
## hop (the bread cat cheers); the last one (the oiled nail stayed shining in the salt water) opens its lid, the piece pops
## up out of it and jumps down onto the table in front of the bread cat; the screen then flies it to the cat. Visual only.
class_name RustGame
extends LabGame

## The chest's foot on the table (x, z), its outer size (m).
const CHEST_X := 2.75
const CHEST_Z := -0.35
const BOX_SIZE := Vector3(0.64, 0.46, 0.42)
## A stamp's hop (m, s), the lid's opening (rad, s), the piece's rise (m, s) and its jump to the table in front of the
## cat (s; where it lands from the cat's feet).
const HOP := 0.12
const HOP_S := 0.45
const LID_OPEN := 1.9
const LID_S := 0.6
const RISE := 0.5
const RISE_S := 0.5
const FLIGHT_S := 1.4
const LAND_FROM_CAT := Vector3(0.0, 0.0, 0.8)
const HIGHLIGHT_R := 0.7
## The lamps on the chest's front: how far down from its middle and out in front (m), their spacing and radius.
const LAMPS_DOWN := 0.02
const LAMPS_OUT := 0.06
const LAMP_SPACING := 0.18
const LAMP_R := 0.06
## The piece hides small inside the chest (and grows on its way out).
const HIDDEN_SIZE := 0.14

var box: Node3D
var lid: Node3D
var lamps: MeshInstance3D
var _lamps_lit := -1
var _hop_at := NEVER
var _open_at := NEVER
var _rise_at := NEVER


## Where the chest stands (its middle, world).
static func box_at() -> Vector3:
	return KitchenSet.table_point(CHEST_X, CHEST_Z) + Vector3.UP * BOX_SIZE.y * 0.5


func build() -> void:
	box = Node3D.new()
	box.name = "PrizeChest"
	box.position = box_at()
	add_child(box)
	box.add_child(ArtKit.instance(chest_mesh(BOX_SIZE, false)))
	lid = Node3D.new()
	lid.name = "Lid"
	lid.position = Vector3(0.0, BOX_SIZE.y * 0.2, -BOX_SIZE.z * 0.5)
	box.add_child(lid)
	lid.add_child(ArtKit.instance(chest_lid_mesh(BOX_SIZE)))
	lamps = MeshInstance3D.new()
	lamps.name = "Lamps"
	lamps.material_override = ArtKit.lit_material()
	box.add_child(lamps)
	make_piece(box_at(), HIDDEN_SIZE)
	_jump(0)


func _show_lamps(lit: int) -> void:
	if lit == _lamps_lit:
		return
	_lamps_lit = lit
	var b := ArtKit.builder()
	add_lamps(b, Vector3(0.0, -LAMPS_DOWN, BOX_SIZE.z * 0.5 + LAMPS_OUT), lit, LAMP_SPACING, LAMP_R)
	lamps.mesh = b.commit()


## The chest after `stamps` stamps: its lamps lit, the lid shut (open once the round is done).
func _jump(stamps: int) -> void:
	_hop_at = NEVER
	_open_at = NEVER
	_rise_at = NEVER
	_show_lamps(stamps)
	box.position = box_at()
	lid.rotation.x = -LID_OPEN if stamps >= stages else 0.0
	if piece != null and piece_state == "held":
		piece.position = box_at()


func _cleared(_stage_index: int, last: bool) -> void:
	cheer_cat(last)
	SoundBoard.play(&"glint")
	_show_lamps(cleared)
	_hop_at = _t
	if last:
		_open_at = _t


func highlight_spots() -> Array:
	return [{"at": box_at(), "radius": HIGHLIGHT_R}]


func _process(delta: float) -> void:
	super(delta)
	if box == null:
		return
	box.position = box_at() + Vector3.UP * HOP * pulse(_hop_at, HOP_S)
	if running(_hop_at) and progress(_hop_at, HOP_S) >= 1.0:
		_hop_at = NEVER
	if running(_open_at):
		lid.rotation.x = -LID_OPEN * eased(_open_at, LID_S)
		if progress(_open_at, LID_S) >= 1.0:
			_open_at = NEVER
			_rise_at = _t
	if piece == null or piece_state != "held":
		return
	if running(_rise_at):
		piece.position = box_at() + Vector3.UP * RISE * eased(_rise_at, RISE_S)
		if progress(_rise_at, RISE_S) >= 1.0:
			_rise_at = NEVER
			# Out of the chest: down onto the table in front of the bread cat (up on its crates), growing on the way.
			var at := cat_spot(Vector3.ZERO)
			launch_to(Vector3(at.x, KitchenSet.TABLE_TOP, at.z) + LAND_FROM_CAT, FLIGHT_S, KitchenSet.TABLE_TOP, true)
