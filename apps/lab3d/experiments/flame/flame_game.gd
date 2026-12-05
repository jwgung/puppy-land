## The 불꽃 색 piece game (#167; curie-missions.md 12: "노랑·초록·빨강이 차례로 → 수정 렌즈가 맞춰지고 등대가 켜짐"; the
## approved mockup): the rainbow lighthouse's crystal lens stands behind the fire, its eleven wedges (LensArt, the pieces
## of spots 1-11) apart and a little crooked, bobbing, dim. Each stamp draws them a step closer together (and the lens gives
## a little hop); the last one fits them into the whole lens, which lights: a soft halo, eleven rainbow beams and a slow
## turn. The island's last piece, the lighthouse's flame (PieceArt: it never flies on the map), waits small behind the lens's
## middle; once the lens is lit it comes out in front, grows and jumps down onto the deck in front of the bread cat, and the screen hands it to
## the cat. The wedges are one mesh and their outlines another (flame_lens.gdshader puts each wedge in its place), the
## beams one mesh (flame_beam.gdshader): four draws for the whole lens. Visual only.
class_name FlameGame
extends LabGame

const LENS_SHADER := preload("res://experiments/flame/flame_lens.gdshader")
const BEAM_SHADER := preload("res://experiments/flame/flame_beam.gdshader")

## The lens: its middle (world, behind the fire), a wedge's size (m, LensArt.make's), how far a loose wedge stands out
## from its place (m) and bobs (m), how crooked the loose wedges are at most (rad).
const LENS_AT := Vector3(0.0, 2.15, -1.1)
const LENS_SIZE := 0.52
const APART := 0.16
const BOB := 0.03
const TWIST_MAX := 0.12
## How dim the unlit lens is (a grey the wedges' colours are multiplied by; 1 lit) and a little blue in it.
const DIM := 0.62
const DIM_BLUE := 1.04
## The colour-alpha scale that holds a wedge's or a beam's index (the shaders' INDEX_SCALE).
const INDEX_SCALE := 16.0
## A stamp's hop of the lens (m, s), the wedges' move a step closer (s), the light coming up once they are together (s),
## the lit lens's turn (rad/s), the piece's wait in the lit lens before it jumps (s) and its jump to the deck in front of
## the cat (s; where it lands from the cat's feet).
const HOP := 0.08
const HOP_S := 0.45
const MOVE_S := 1.0
const LIGHT_FROM := 0.9
const LIGHT_S := 0.6
const TURN_RATE := 0.25
const PIECE_WAIT := 0.4
const FLIGHT_S := 1.4
const LAND_FROM_CAT := Vector3(0.6, 0.0, 0.9)
const HIGHLIGHT_R := 1.4
## The piece hides small just behind the lens's middle (m behind it: the dim wedges cover it, and it is not taken for one of
## the fire's tongues), and comes out this far in front of it before it jumps (m).
const HIDDEN_SIZE := 0.16
const PIECE_BACK := 0.15
const PIECE_FRONT := 0.12
## The halo (its size, how far behind the lens, how much it breathes) and the beams (where they start from the middle,
## their length and width, how far in front of the lens).
const HALO := Vector3(2.2, 2.2, 0.3)
const HALO_BACK := 0.35
const HALO_BREATHE := 0.04
const BEAM_FROM := 1.25
const BEAM_LEN := 8.0
const BEAM_W := 0.75
const BEAM_FRONT := 0.25

var lens: Node3D
var body_material: ShaderMaterial
var outline_material: ShaderMaterial
var halo: MeshInstance3D
var halo_material: ShaderMaterial
var beams: MeshInstance3D
var beam_material: ShaderMaterial
## What is shown now (tests): how loose the wedges are (1 apart .. 0 fitted), the lens's light (0..1), its turn (rad).
var loose := 1.0
var shown_light := 0.0
var spin := 0.0
var _loose_from := 1.0
var _move_at := NEVER
var _hop_at := NEVER
var _light_at := NEVER
var _jump_at := NEVER
var _twist := PackedFloat32Array()   # each wedge's crookedness when loose (rad)
static var _wedges: Array[ArrayMesh] = []   # wedge_meshes(), built once
var _posed_loose := -1.0


## Where the piece waits (world): small behind the lens's middle.
static func inside() -> Vector3:
	return LENS_AT + Vector3.FORWARD * PIECE_BACK


func build() -> void:
	lens = Node3D.new()
	lens.name = "Lens"
	lens.position = LENS_AT
	add_child(lens)
	halo_material = SoftCloud.material(Color.WHITE, 0.0, 0)
	halo = ArtKit.instance(SoftCloud.mesh(), halo_material)
	halo.name = "Halo"
	halo.position = Vector3.FORWARD * HALO_BACK
	halo.visible = false
	lens.add_child(halo)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in LensArt.PIECES:
		_twist.append(rng.randf_range(-TWIST_MAX, TWIST_MAX))
	var meshes := wedge_meshes()
	body_material = _lens_material(false)
	outline_material = _lens_material(true)
	for k in 2:
		var mi := ArtKit.instance(meshes[k], outline_material if k == 1 else body_material)
		mi.name = "Outlines" if k == 1 else "Wedges"
		# The vertex stage moves the wedges: the box covers the whole lens however they stand.
		mi.custom_aabb = AABB(Vector3(-2.0, -2.0, -0.5), Vector3(4.0, 4.0, 1.0))
		lens.add_child(mi)
	beam_material = ShaderMaterial.new()
	beam_material.shader = BEAM_SHADER
	beam_material.render_priority = 2
	beams = ArtKit.instance(beam_mesh(), beam_material)
	beams.name = "Beams"
	beams.visible = false
	lens.add_child(beams)
	make_piece(inside(), HIDDEN_SIZE)
	_jump(0)


static func _lens_material(outline: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = LENS_SHADER
	m.set_shader_parameter("outline", outline)
	m.set_shader_parameter("outline_color", ArtPalette.OUTLINE)
	m.set_shader_parameter("reach", LENS_SIZE)
	return m


## [the eleven wedges' bodies, their outlines] as two meshes (built once): each wedge at LENS_SIZE, upright on its point at
## the middle (the shader turns it to its place), its index in its colours' alpha. The wedges' own meshes repeat a vertex
## for every triangle; here the same place and colour is one vertex (the material is unshaded: no normals), a third as many.
static func wedge_meshes() -> Array[ArrayMesh]:
	if not _wedges.is_empty():
		return _wedges
	for k in 2:
		var points := PackedVector3Array()
		var colors := PackedColorArray()
		var indices := PackedInt32Array()
		for i in LensArt.PIECES:
			var arrays := (LensArt.piece_meshes(i)[k] as Mesh).surface_get_arrays(0)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var cols: Variant = arrays[Mesh.ARRAY_COLOR]
			var idx: Variant = arrays[Mesh.ARRAY_INDEX]
			var order: PackedInt32Array = idx if idx is PackedInt32Array and not (idx as PackedInt32Array).is_empty() else PackedInt32Array(range(verts.size()))
			var seen := {}
			for n: int in order:
				var c: Color = cols[n] if cols is PackedColorArray else Color.WHITE
				c.a = (i + 0.5) / INDEX_SCALE
				var key := [verts[n], c]
				if not seen.has(key):
					seen[key] = points.size()
					points.append(verts[n] * LENS_SIZE)
					colors.append(c)
				indices.append(seen[key])
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_INDEX] = indices
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		_wedges.append(mesh)
	return _wedges


## The eleven beams as one mesh: a quad a wedge, out from the lens's rim between two wedges, in the wedge's colour (its
## index in the alpha); UV.y 0 at the lens, 1 far out.
static func beam_mesh() -> ArrayMesh:
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for i in LensArt.PIECES:
		var turn := Basis(Vector3.BACK, -(i + 0.5) * TAU / LensArt.PIECES)
		var c: Color = LensArt.RAINBOW[i]
		c.a = (i + 0.5) / INDEX_SCALE
		var at := points.size()
		for corner: Vector2 in [Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0)]:
			points.append(turn * Vector3((corner.x - 0.5) * BEAM_W, BEAM_FROM + corner.y * BEAM_LEN, BEAM_FRONT))
			colors.append(c)
			uvs.append(corner)
		indices.append_array([at, at + 1, at + 2, at, at + 2, at + 3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## How loose the wedges are after `stamps` stamps (1 apart .. 0 fitted).
func loose_after(stamps: int) -> float:
	return 1.0 - clampf(float(stamps) / stages, 0.0, 1.0)


## The lens after `stamps` stamps: the wedges a step closer a stamp, fitted and lit once the round is done.
func _jump(stamps: int) -> void:
	_hop_at = NEVER
	_move_at = NEVER
	_jump_at = NEVER
	loose = loose_after(stamps)
	_loose_from = loose
	_light_at = NEVER
	shown_light = 1.0 if stamps >= stages else 0.0
	if piece != null and piece_state == "held":
		piece.position = inside()
	_pose_lens()


func _cleared(_stage_index: int, last: bool) -> void:
	cheer_cat(last)
	SoundBoard.play(&"glint")
	_hop_at = _t
	_loose_from = loose
	_move_at = _t
	if last:
		_light_at = _t + MOVE_S * LIGHT_FROM


func highlight_spots() -> Array:
	return [{"at": LENS_AT, "radius": HIGHLIGHT_R}]


## The lens's light now (0 dark .. 1 lit): the lab turns the fire rainbow with it.
func light() -> float:
	return shown_light


func _process(delta: float) -> void:
	super(delta)
	if lens == null:
		return
	if running(_move_at):
		loose = lerpf(_loose_from, loose_after(cleared), 1.0 - pow(1.0 - progress(_move_at, MOVE_S), 3.0))
		if progress(_move_at, MOVE_S) >= 1.0:
			_move_at = NEVER
	if running(_light_at) and _t >= _light_at:
		shown_light = clampf((_t - _light_at) / LIGHT_S, 0.0, 1.0)
		if shown_light >= 1.0:
			_light_at = NEVER
			_jump_at = _t + PIECE_WAIT
	if running(_hop_at) and progress(_hop_at, HOP_S) >= 1.0:
		_hop_at = NEVER
	spin -= TURN_RATE * shown_light * delta
	_pose_lens()
	if piece == null or piece_state != "held":
		return
	piece.position = inside() + lens.position - LENS_AT
	if running(_jump_at) and _t >= _jump_at:
		_jump_at = NEVER
		# Out of the lit lens: down onto the deck in front of the bread cat, growing on the way.
		piece.position = LENS_AT + Vector3.BACK * PIECE_FRONT
		var at := cat_spot(Vector3.ZERO)
		launch_to(Vector3(at.x, 0.0, at.z) + LAND_FROM_CAT, FLIGHT_S, 0.0, true)


## The wedges as loose as `loose` (pushed out, crooked, bobbing), the lens's dim or lit look, its hop and turn, the halo and
## the beams with the light.
func _pose_lens() -> void:
	lens.position = LENS_AT + Vector3.UP * HOP * pulse(_hop_at, HOP_S)
	lens.rotation.z = spin
	var now := PackedFloat32Array()
	if loose != _posed_loose:
		for tw in _twist:
			now.append(tw * loose)
	for m: ShaderMaterial in [body_material, outline_material]:
		m.set_shader_parameter("phase", _t)
		if loose != _posed_loose:
			m.set_shader_parameter("apart", APART * loose)
			m.set_shader_parameter("bob", BOB * loose)
			m.set_shader_parameter("twist", now)
	_posed_loose = loose
	var g := lerpf(DIM, 1.0, shown_light)
	body_material.set_shader_parameter("tint", Color(g, g, minf(1.0, g * DIM_BLUE)))
	halo.visible = shown_light > 0.0
	SoftCloud.set_look(halo_material, Color(1.0, 0.97, 0.88), 0.85 * shown_light)
	halo.scale = HALO * (1.0 + HALO_BREATHE * sin(_t * 3.0)) * lerpf(0.6, 1.0, shown_light)
	beams.visible = shown_light > 0.0
	beam_material.set_shader_parameter("power", shown_light)
	beam_material.set_shader_parameter("phase", _t)
