## The 이 지키기 piece game (#163; curie-lines.md 8: "달걀 껍데기 속에 조각이 있어! 껍데기가 단단해야 꺼낼
## 수 있대."): the piece lies inside a whole egg standing in a little egg cup on the table's back right
## (its lid is the egg's upper half), three lamps on the table in front of it. Each stamp lights a lamp (and
## the bread cat cheers, the egg wobbles); the last one (the shell held against the acid) cracks the egg
## open: its lid hops off to the side and the piece, which hid small inside, jumps out and down onto the
## table in front of the bread cat; the screen then flies it to the cat. Visual only.
class_name ToothGame
extends LabGame

## The egg's foot (world, on the table), its parts (the lower half's rings: radius from, to, height; the
## lid's), the little cup under it.
const EGG_AT := Vector3(2.55, KitchenSet.TABLE_TOP, -0.1)
const CUP_H := 0.06
const LOWER := [[0.15, 0.27, 0.16], [0.27, 0.31, 0.16]]
const LID := [[0.31, 0.25, 0.14], [0.25, 0.1, 0.12]]
const EGG_COLOR := Color("f6ebd3")
const EGG_SHADE := Color("e3d2ad")
const INSIDE := Color("f3d58a")
const HOLDER := Color("c98d4f")
## The piece hides small inside the egg and grows on its way out; the lamps in front, the lid's hop (m, s)
## and its place lying beside the egg, the jump to the table in front of the cat (s; from the cat's feet).
const HIDDEN_SIZE := 0.16
const LAMPS_FROM := Vector3(0.0, 0.06, 0.62)
const LID_HOP := 0.7
const LID_S := 0.7
const LID_BESIDE := Vector3(0.75, -0.08, 0.1)
const LID_TURN := -1.15
const WOBBLE_S := 0.6
const WOBBLE := 0.12
const FLIGHT_S := 1.2
const LAND_FROM_CAT := Vector3(0.0, 0.0, 0.8)
const HIGHLIGHT_R := 0.7

var egg: Node3D
var lid: Node3D
var lamps: MeshInstance3D
var _lamps_lit := -1
var _open_at := NEVER
var _wobble_at := NEVER
var _opened := false


func build() -> void:
	egg = Node3D.new()
	egg.name = "Egg"
	egg.position = EGG_AT
	add_child(egg)
	egg.add_child(ArtKit.instance(_lower_mesh()))
	lid = Node3D.new()
	lid.name = "EggLid"
	lid.position = Vector3(0.0, lid_base(), 0.0)
	egg.add_child(lid)
	lid.add_child(ArtKit.instance(_lid_mesh()))
	lamps = MeshInstance3D.new()
	lamps.name = "EggLamps"
	lamps.material_override = ArtKit.lit_material()
	lamps.position = EGG_AT + LAMPS_FROM
	add_child(lamps)
	make_piece(rest_point(), HIDDEN_SIZE)
	_jump(0)


## Height (local to the egg) where the lid's base is: the lower half's top.
static func lid_base() -> float:
	var y := CUP_H
	for ring: Array in LOWER:
		y += float(ring[2])
	return y


## Where the piece lies in the egg (its middle, world): just under the lid.
func rest_point() -> Vector3:
	return EGG_AT + Vector3(0.0, lid_base() + 0.04, 0.0)


func _show_lamps(lit: int) -> void:
	if lit == _lamps_lit:
		return
	_lamps_lit = lit
	var b := ArtKit.builder()
	add_lamps(b, Vector3.ZERO, lit, 0.2, 0.06)
	lamps.mesh = b.commit()


func _jump(stamps: int) -> void:
	_open_at = NEVER
	_wobble_at = NEVER
	_opened = stamps >= stages
	_show_lamps(stamps)
	_pose_lid(1.0 if _opened else 0.0)
	egg.rotation.z = 0.0
	if piece != null and piece_state == "held":
		piece.position = rest_point()


func _cleared(_stage_index: int, last: bool) -> void:
	cheer_cat(last)
	SoundBoard.play(&"glint")
	_show_lamps(cleared)
	if last:
		_open_at = _t
		_opened = true
	else:
		_wobble_at = _t


## The lid at `k` (0 on the egg .. 1 lying beside it): hops up and over, turning as it goes.
func _pose_lid(k: float) -> void:
	lid.position = Vector3(0.0, lid_base(), 0.0) + LID_BESIDE * k + Vector3.UP * LID_HOP * sin(PI * k)
	lid.rotation.z = LID_TURN * k


## The clue: the egg with the piece.
func highlight_spots() -> Array:
	return [{"at": rest_point(), "radius": HIGHLIGHT_R}]


func _process(delta: float) -> void:
	super(delta)
	if running(_wobble_at):
		egg.rotation.z = wobble(_t, _wobble_at, WOBBLE, WOBBLE_S)
		if progress(_wobble_at, WOBBLE_S) >= 1.0:
			_wobble_at = NEVER
			egg.rotation.z = 0.0
	if not running(_open_at):
		return
	var k := minf(progress(_open_at, LID_S), 1.0)
	_pose_lid(smooth(k))
	if k >= 1.0:
		_open_at = NEVER
		# The piece jumps out: down onto the table in front of the bread cat (up on its crates).
		var at := cat_spot(Vector3.ZERO)
		launch_to(Vector3(at.x, KitchenSet.TABLE_TOP, at.z) + LAND_FROM_CAT, FLIGHT_S, KitchenSet.TABLE_TOP, true)


# --- meshes -------------------------------------------------------------------------------------------

## The egg's lower half and its little wooden cup (local to the foot): rings of a bowl, an open top
## with a zigzag edge, a pale yellow inside.
static func _lower_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.85
	b.ao_height = 0.6
	b.add_cylinder(Transform3D(), 0.2, 0.17, CUP_H, 12, HOLDER, true, HOLDER.lightened(0.15))
	var y := CUP_H
	for ring: Array in LOWER:
		b.add_cylinder(Transform3D(Basis(), Vector3(0.0, y, 0.0)), float(ring[0]), float(ring[1]), float(ring[2]), 14, EGG_COLOR, false)
		y += float(ring[2])
	b.ao_min = 1.0
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, y - 0.03, 0.0)), 0.3, 0.3, 0.01, 14, INSIDE, true)
	_teeth(b, y, 0.31, 1.0)
	return b.commit()


## The lid: the egg's upper half, a closed dome of two rings and a cap (local to its base), with the
## zigzag edge turned down.
static func _lid_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.9
	b.ao_height = 0.4
	var y := 0.0
	for ring: Array in LID:
		b.add_cylinder(Transform3D(Basis(), Vector3(0.0, y, 0.0)), float(ring[0]), float(ring[1]), float(ring[2]), 14, EGG_COLOR, false)
		y += float(ring[2])
	b.add_sphere(Transform3D(Basis.from_scale(Vector3(1.0, 0.8, 1.0)), Vector3(0.0, y, 0.0)), 0.1, 3, 10, EGG_SHADE)
	b.ao_min = 1.0
	_teeth(b, 0.0, 0.31, -1.0)
	return b.commit()


## A ring of little triangles round a rim at height `y` (radius `r`): pointing up (`dir` 1) or down (-1).
static func _teeth(b: ArtMeshBuilder, y: float, r: float, dir: float) -> void:
	var n := 8
	for k in n:
		var a0 := TAU * k / n
		var a1 := TAU * (k + 1) / n
		var am := (a0 + a1) * 0.5
		b.add_triangle([Vector3(cos(a0) * r, y, sin(a0) * r), Vector3(cos(a1) * r, y, sin(a1) * r),
			Vector3(cos(am) * r, y + dir * 0.07, sin(am) * r)], [EGG_COLOR, EGG_COLOR, EGG_COLOR], Vector3(cos(am), 0.0, sin(am)))
