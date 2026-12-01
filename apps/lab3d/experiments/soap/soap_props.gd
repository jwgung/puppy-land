## The 비누로 손 씻기 lab's props (#161, 2026-12-01; the approved mockup "퀴리섬 6·7·8번 장면 목업" 6): meshes
## only, posed from the model by SoapLab._redraw(). Not the kitchen (no KitchenSet): the spring village's
## washing place, seen from the front and a little from above, close (ArtKit.add_world):
## - in the middle a low stone wash basin with water in it, a wooden spout on the left pouring a thin
##   stream into it;
## - over the basin two big cat front paws with no body (2026-12-01 user: the bread cat's own arms
##   reaching its paws together looked wrong; the hand guide's paw is the game's paw): the bread cat's
##   own paw, the hand guide's (HandGuide's picture is this paw: tools/render_guide_paw.gd), cut off its
##   arm mesh (bread_cat.glb's ArmR / ArmL from PAW_CUT along it) in the cat's storybook material, PAW_SCALE
##   times as big, with pink pads drawn on. Each stands up out of the water, its pads to the other's,
##   pad to pad in the middle; the hands knob is the point between them. The finger drags it left and
##   right and both paws go exactly where the finger is (the knob's line is RUB_HALF either way); as
##   they go, the left paw rises and the right one sinks (and back), so they rub up and down against
##   each other. A blue double arrow in front of them shows the way until the first rub;
## - on the paws' fur what the stage put there: thin uneven flat smears lying on the fur (a paw-shaped
##   patch each, its edge on the fur: no lumps), brown soil (stage 1) or shiny yellow butter (stage 2),
##   nothing to see (stage 3: the germs are too small); they get fewer, smaller and paler as the dirt
##   comes off;
## - the soap on a wooden dish at the basin's right end (bubbles on it when 비누 is picked), white lather
##   round the paws while washing with soap, small bubbles rising between them while rubbing;
## - stage 3: the magnifier window (the germs: small faceless green rods and lilac balls,
##   CleanWaterProps', paler as they go);
## - the bread cat in its bag in front of the basin's left end, watching the paws (CatActor, as in every
##   lab); a crate behind the basin's right end for the soap box (SoapGame).
## Visual only: no body, nothing the model or the mission reads.
class_name SoapProps
extends RefCounted

const WORLD_CENTER := Vector3(0.4, 0.0, -0.6)
## The basin (its foot's middle), its outer size and its walls' thickness, its water's height: low (the
## camera looks down into it and the paws stand out of its water).
const BASIN_AT := Vector3(0.0, 0.0, -0.08)
const BASIN := Vector3(2.2, 0.32, 1.06)
const BASIN_WALL := 0.1
const BASIN_WATER_Y := 0.25
const STONE := Color("9aa3b0")
const STONE_TOP := Color("b5bdc8")
const WATER := Color("8fd0f2")
const WOOD := Color("8a5a34")
const WOOD_LIGHT := Color("b07a48")
## The hands knob's line: its middle (between the paws' pads at rest, over the basin's water) and how far
## either way the finger takes it (m: the paws go as far, under the finger).
const UPPER_AT := Vector3(0.0, 0.72, -0.08)
const RUB_HALF := 0.25
## The paws: how much bigger than the bread cat's own (each about a fifth of the basin's width), where
## the arm mesh is cut (m along it, model space: the paw and a stump of forearm that stands in the
## water), how far each paw turns its back a little towards the camera (rad), the gap between the pads
## (m) and how far the left paw rises and the right one sinks at the knob's ends (m).
const PAW_SCALE := 4.0
const PAW_CUT := 0.06
const PAW_TURN := 0.22
const PAW_GAP := 0.01
const PAW_SLIDE := 0.1
## The paw's round end in the arm's model space (the right arm's; the left one is its mirror in x): its
## middle, the direction of its pads (its underside) and of its top.
const PAW_MID := Vector3(0.003, 0.1, 0.235)
const PAD_DIR := Vector3(0.0, -1.0, 0.0)
const PAD := Color("ff8fa8")
## The smears on the paws: soil (a brown patch and a darker blot in it), butter (a yellow patch and a pale
## shine); how much paler they get as the dirt goes (towards the fur's cream).
const SOIL := Color("7a4a26")
const SOIL_DARK := Color("4e2e16")
const BUTTER := Color("ffd84a")
const BUTTER_SHINE := Color("fff6c4")
const FUR := Color("fff3dc")
## The smears' places on a paw's camera side (offsets across the side the camera sees, model space at
## the paw's size, before PAW_SCALE: right, up) and their radius at full dirt (model space).
const SPOTS := [Vector2(0.0, 0.01), Vector2(-0.035, -0.025), Vector2(0.03, 0.035), Vector2(0.04, -0.02),
	Vector2(-0.03, 0.04), Vector2(0.01, -0.045)]
const SPOT_R := 0.022
## How far a smear's edge lies over the fur (model space: thin, it follows the fur).
const SMEAR_LIFT := 0.0025
## The spout (its pipe's tip, world: above and beside the left paw), the stream from it.
const SPOUT_TIP := Vector3(-0.86, 1.12, -0.2)
const SPOUT_FROM := Vector3(-1.5, 1.12, -0.2)
const STREAM_R := 0.035
## The soap: its dish at the basin's right end (world), the bar on it.
const DISH_AT := Vector3(0.8, 0.32, 0.12)
const SOAP_BAR := Color("ffb3d6")
const SOAP_EDGE := Color("e07aac")
## The lather: white balls round the paws, how many at most.
const FOAM := 12
const FOAM_COLOR := Color("fbfdff")
## Bubbles rising from between the paws while rubbing with soap.
const BUBBLES := 6
const BUBBLE_RISE := 0.8
## The rub arrow (in front of the paws, over the basin's front wall), its half length.
const ARROW_AT := Vector3(0.0, 0.42, 0.42)
const ARROW_HALF := 0.33
const ARROW := Color("2a3bb0")
## Stage 3: the magnifier window (world; its size is MeltCookProps' lens).
const LENS_AT := Vector3(1.45, 1.0, 0.45)
const LENS_R := 0.62
## The bread cat in its bag (its foot, world): in front of the basin's left end, watching.
const CAT_AT := Vector3(-1.65, 0.0, 0.4)
## The soap box's crate (its foot's middle, behind the basin's right end, and size).
const CRATE_AT := Vector3(0.95, 0.0, -1.05)
const CRATE := Vector3(0.95, 0.7, 0.85)

var cat: CatActor
## The two paws ([right, left]: the right one on the knob's -x side) and the smears on them.
var paws: Array[Node3D] = []
var smears: Array[MeshInstance3D] = []
## The lather and the bubbles' middle: between the paws.
var lather: Node3D
var foam: Array[MeshInstance3D] = []
var bubbles: Array[MeshInstance3D] = []
var bar_bubbles: Node3D
var arrow: MeshInstance3D
var lens: Node3D
var lens_inside: MeshInstance3D
## What is shown now (tests): the knob's place along its line (m), the dirt left on the paws (0..1),
## what is on them, the lather (0..1), the germs' strength in the window.
var hand_x := 0.0
var shown_left := 1.0
var shown_hand := -1.0
var shown_foam := 0.0
var shown_germs := 1.0
var _rubbing := false
var _soap := false
var _t := 0.0
var _smears_key := []
var _lens_key := -1.0
## The paw pieces' triangles (model space, per side), for laying smears and pads on the fur.
static var _tris: Array = []


func build(lab: Node3D) -> void:
	ArtKit.add_world(lab, WORLD_CENTER, null, 0.0)
	var still := ArtKit.instance(_still_mesh())
	still.name = "WashPlace"
	lab.add_child(still)
	var pieces := paw_meshes()
	for i in 2:
		var paw := Node3D.new()
		paw.name = "PawR" if i == 0 else "PawL"
		lab.add_child(paw)
		paw.add_child(pieces[i])
		var pads := ArtKit.instance(_pads_mesh(i))
		pads.name = "Pads"
		paw.add_child(pads)
		var smear := ArtKit.instance(ArrayMesh.new())
		smear.name = "Smears"
		paw.add_child(smear)
		paws.append(paw)
		smears.append(smear)
	lather = Node3D.new()
	lather.name = "Lather"
	lab.add_child(lather)
	var foam_mesh := _ball_mesh(1.0, FOAM_COLOR)
	for i in FOAM:
		var ball := ArtKit.instance(foam_mesh)
		ball.name = "Foam%d" % i
		var a := TAU * i / FOAM
		ball.position = Vector3(cos(a) * 0.4, -0.2 + 0.12 * sin(a * 2.0) + 0.05 * (i % 3), sin(a) * 0.18 + 0.1)
		ball.scale = Vector3.ONE * (0.07 + 0.03 * (i % 3))
		ball.visible = false
		lather.add_child(ball)
		foam.append(ball)
	for i in BUBBLES:
		var bubble := ArtKit.instance(_bubble_mesh(0.05 + 0.02 * (i % 2)))
		bubble.name = "Bubble%d" % i
		bubble.visible = false
		lab.add_child(bubble)
		bubbles.append(bubble)
	bar_bubbles = Node3D.new()
	bar_bubbles.name = "BarBubbles"
	bar_bubbles.visible = false
	lab.add_child(bar_bubbles)
	for k in 3:
		var b := ArtKit.instance(_bubble_mesh(0.06 + 0.025 * k))
		b.position = DISH_AT + Vector3(-0.13 + 0.13 * k, 0.28 + 0.1 * (k % 2), 0.0)
		bar_bubbles.add_child(b)
	arrow = ArtKit.instance(_arrow_mesh())
	arrow.name = "RubArrow"
	lab.add_child(arrow)
	lens = Node3D.new()
	lens.name = "Lens"
	lens.position = LENS_AT
	lens.visible = false
	lab.add_child(lens)
	lens.add_child(ArtKit.instance(MeltCookProps._lens_mesh()))
	lens_inside = ArtKit.instance(ArrayMesh.new())
	lens_inside.name = "LensInside"
	lens_inside.position = Vector3(0.0, 0.0, 0.09)
	lens.add_child(lens_inside)
	cat = CatActor.new(BreadCat.new())
	cat.name = "Cat"
	lab.add_child(cat)
	cat.look_target = lather
	cat.stand(CAT_AT)
	cat.advance(0.0)
	_pose_paws()


# --- where things are -----------------------------------------------------------------------------

## The hands knob with it `x` m along its line (world): between the paws' pads, under the finger.
static func upper_point(x: float) -> Vector3:
	return UPPER_AT + Vector3(clampf(x, -RUB_HALF, RUB_HALF), 0.0, 0.0)


## Where the paws' pads touch ([right, left], world: the middle of each paw's pad side) with the knob
## `x` m along its line: either side of the knob (the right paw at -x; never crossed), the left one
## higher and the right one lower the farther right the knob is (lower and higher to the left).
static func paw_points(x: float) -> Array[Vector3]:
	var at := upper_point(x)
	var slide := clampf(x, -RUB_HALF, RUB_HALF) / RUB_HALF * PAW_SLIDE
	return [at + Vector3(-PAW_GAP * 0.5, -slide, 0.0), at + Vector3(PAW_GAP * 0.5, slide, 0.0)] as Array[Vector3]


## Paw `side`'s turn (0 the right paw, 1 the left; model space -> world, unscaled): standing up (the
## arm along +y), its pads to the other paw (the right paw's to +x), its back turned PAW_TURN towards
## the camera.
static func paw_basis(side: int) -> Basis:
	if side == 0:
		return Basis(Vector3.UP, PAW_TURN) * Basis(Vector3(0.0, 0.0, -1.0), Vector3(-1.0, 0.0, 0.0), Vector3(0.0, 1.0, 0.0))
	return Basis(Vector3.UP, -PAW_TURN) * Basis(Vector3(0.0, 0.0, 1.0), Vector3(1.0, 0.0, 0.0), Vector3(0.0, 1.0, 0.0))


## The middle of paw `side`'s round end (model space).
static func paw_mid(side: int) -> Vector3:
	return Vector3(PAW_MID.x * (1.0 if side == 0 else -1.0), PAW_MID.y, PAW_MID.z)


## The middle of paw `side`'s pad side, on its fur (model space).
static func pad_point(side: int) -> Vector3:
	return surface(side, PAD_DIR)[0]


## The direction paw `side` is seen from by the front camera, a little from above (model space).
static func view_dir(side: int) -> Vector3:
	return paw_basis(side).inverse() * Vector3(0.0, 0.35, 1.0).normalized()


## Paw `side`'s node transform with its pads' middle at `at` (world).
static func paw_transform(side: int, at: Vector3) -> Transform3D:
	var basis := paw_basis(side).scaled(Vector3.ONE * PAW_SCALE)
	return Transform3D(basis, at - basis * pad_point(side))


# --- posing ---------------------------------------------------------------------------------------

## Poses everything for the model now and the knob at `x` (m along its line); `show_arrow`: the rub
## arrow (before the first rub).
func show(m: SoapModel, x: float, show_arrow: bool) -> void:
	hand_x = clampf(x, -RUB_HALF, RUB_HALF)
	_pose_paws()
	_rubbing = m.rubbing()
	_soap = m.soap()
	arrow.visible = show_arrow
	bar_bubbles.visible = _soap
	var kind := m.hand()
	shown_hand = kind
	shown_left = m.left()
	_draw_smears(kind, shown_left)
	shown_foam = clampf(0.3 + m.input("scrub") / SoapModel.GERM_S, 0.0, 1.0) if _soap and m.touched() else 0.0
	for i in foam.size():
		foam[i].visible = i < int(round(shown_foam * FOAM))
	lens.visible = kind == SoapModel.GERMS
	_draw_lens(m.input("germs"))


## The paws on paw_points(hand_x), the lather between them.
func _pose_paws() -> void:
	var p := paw_points(hand_x)
	for i in 2:
		paws[i].transform = paw_transform(i, p[i])
	lather.position = upper_point(hand_x)


func _draw_smears(kind: float, share: float) -> void:
	var key := [kind, snappedf(share, 0.05)]
	if key == _smears_key:
		return
	_smears_key = key
	for i in 2:
		smears[i].mesh = smears_mesh(i, kind, share)


func _draw_lens(germs: float) -> void:
	var g := snappedf(germs, 0.05)
	if g == _lens_key:
		return
	_lens_key = g
	shown_germs = g
	lens_inside.mesh = CleanWaterProps._germs_mesh(g)


## Moves what moves (`delta` s): the bubbles rising from between the paws while they are rubbed with
## soap.
func advance(delta: float) -> void:
	_t += delta
	var on := _rubbing and _soap
	for i in bubbles.size():
		bubbles[i].visible = on
		if on:
			var f := fposmod(_t * 0.8 + i / float(BUBBLES), 1.0)
			bubbles[i].position = lather.position + Vector3((i - 2.5) * 0.1 + 0.05 * sin(_t * 2.0 + i), 0.1 + f * BUBBLE_RISE, 0.25)
			bubbles[i].scale = Vector3.ONE * (1.0 - 0.4 * f)


# --- the paws -------------------------------------------------------------------------------------

## The two paw pieces ([right, left], model space, unposed): the bread cat's arm meshes from PAW_CUT along
## them (the paw and a stump of forearm), in the cat's storybook material (its atlas, the brown outline).
static func paw_meshes() -> Array[MeshInstance3D]:
	var model: Node3D = BreadCat.SCENE.instantiate()
	var body := model.get_node("BreadCat/Body") as MeshInstance3D
	var material := ArtKit.toon_material((body.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture)
	var out: Array[MeshInstance3D] = []
	for side in 2:
		var arm := body.get_node("ArmR" if side == 0 else "ArmL") as MeshInstance3D
		var mi := MeshInstance3D.new()
		mi.name = "Paw"
		mi.mesh = _cut(arm.mesh)
		mi.material_override = material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		out.append(mi)
	model.free()
	return out


## `mesh`'s triangles that lie wholly beyond PAW_CUT along the arm (its normals and atlas UVs kept).
static func _cut(mesh: Mesh) -> Mesh:
	var a := mesh.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var index: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for t in range(0, index.size(), 3):
		if v[index[t]].z < PAW_CUT or v[index[t + 1]].z < PAW_CUT or v[index[t + 2]].z < PAW_CUT:
			continue
		for k in 3:
			st.set_normal(n[index[t + k]])
			st.set_uv(uv[index[t + k]])
			st.add_vertex(v[index[t + k]])
	return st.commit()


## Paw `side`'s triangles (model space), read once from the model.
static func triangles(side: int) -> PackedVector3Array:
	if _tris.is_empty():
		for mi in paw_meshes():
			_tris.append(mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
			mi.free()
	return _tris[side]


## Where a ray from paw `side`'s middle along `dir` leaves its fur, and the fur's outward normal there
## ([point, normal], model space; the ray's farthest crossing).
static func surface(side: int, dir: Vector3) -> Array:
	var from := paw_mid(side)
	var d := dir.normalized()
	var tris := triangles(side)
	var best := -1.0
	var normal := d
	for t in range(0, tris.size(), 3):
		var hit: Variant = Geometry3D.segment_intersects_triangle(from, from + d, tris[t], tris[t + 1], tris[t + 2])
		if hit == null:
			continue
		var k := (hit as Vector3).distance_to(from)
		if k > best:
			best = k
			var face := (tris[t + 1] - tris[t]).cross(tris[t + 2] - tris[t]).normalized()
			normal = face if face.dot(d) > 0.0 else -face
	if best < 0.0:
		return [from + d * 0.06, d]
	return [from + d * best, normal]


## A flat patch lying on paw `side`'s fur round the point the direction `dir` (from its middle) meets:
## `points` corners round it at radii `radius` times (0.75..1.05, uneven), each laid back on the fur and
## SMEAR_LIFT over it (a thin skin that follows the fur, no lump); `squash` its width across `turn`.
static func _patch(b: ArtMeshBuilder, side: int, dir: Vector3, radius: float, turn: float, squash: float, points: int, seed_k: int, color: Color, lift := SMEAR_LIFT) -> void:
	var hit: Array = surface(side, dir)
	var c: Vector3 = hit[0]
	var n: Vector3 = hit[1]
	var t1 := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized().rotated(n, turn)
	var t2 := n.cross(t1)
	var mid := paw_mid(side)
	var ring: Array[Vector3] = []
	for k in points:
		var a := TAU * k / points
		var r := radius * (0.75 + 0.3 * fposmod(sin((seed_k + 1) * 12.9898 + k * 78.233) * 43758.5453, 1.0))
		var flat := c + (t1 * cos(a) + t2 * sin(a) * squash) * r
		var on: Array = surface(side, flat - mid)
		ring.append((on[0] as Vector3) + (on[1] as Vector3) * lift)
	var centre := c + n * lift
	for k in points:
		b.add_triangle([centre, ring[k], ring[(k + 1) % points]], [color, color, color], n)


## The pink pads on paw `side`'s underside (model space): a wide main pad and four toe beans towards its
## tip, flat on the fur.
static func _pads_mesh(side: int) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	_patch(b, side, PAD_DIR + Vector3(0.0, 0.0, -0.25), 0.03, 0.0, 0.8, 10, 1, PAD, 0.003)
	for k in 4:
		var across := (k - 1.5) * 0.45
		_patch(b, side, PAD_DIR + Vector3(across, 0.2, 0.9 - 0.1 * absf(across)), 0.012, 0.0, 1.0, 8, 2 + k, PAD, 0.003)
	return b.commit()


## The smears on paw `side` at share `share` (1 all .. 0 gone) of `kind`: soil, a brown patch with a darker
## blot inside, or butter, a yellow patch with a pale shine; the fewer, smaller and paler (towards the
## fur's cream) the less is left; nothing for the germs (too small to see) or a clean paw.
static func smears_mesh(side: int, kind: float, share: float) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	if share <= 0.0 or kind == SoapModel.GERMS:
		ArtKit.flat_disc(b, paw_mid(side), 0.0005, FUR, 3)
		return b.commit()
	var view := view_dir(side)
	var back := paw_basis(side).inverse()
	var right := back * Vector3.RIGHT
	right = (right - view * right.dot(view)).normalized()
	var up := view.cross(right).normalized()
	var fade := 0.55 * (1.0 - share)
	var n := SPOTS.size()
	for i in n:
		if share <= float(i) / n * 0.9:
			continue
		var at: Vector2 = SPOTS[(i + side * 2) % n]
		var dir := view * 0.06 + right * at.x + up * at.y
		var r := SPOT_R * (0.5 + 0.5 * sqrt(share)) * (0.85 + 0.1 * (i % 3))
		var turn := (i + side) * 2.39996
		if kind == SoapModel.BUTTER:
			_patch(b, side, dir, r * 1.25, turn, 0.7, 11, i, BUTTER.lerp(FUR, fade))
			_patch(b, side, dir + up * r * 0.3, r * 0.45, turn, 0.35, 7, i + 20, BUTTER_SHINE, SMEAR_LIFT * 2.0)
			continue
		_patch(b, side, dir, r, turn, 0.75, 11, i, SOIL.lerp(FUR, fade))
		_patch(b, side, dir + right * r * 0.2, r * 0.5, turn + 1.3, 0.6, 8, i + 40, SOIL_DARK.lerp(FUR, fade), SMEAR_LIFT * 2.0)
	return b.commit()


# --- meshes ---------------------------------------------------------------------------------------

## What stands still: the basin and its water, the spout on its posts and its stream, the soap dish and
## bar, the soap box's crate.
static func _still_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.8
	b.ao_height = BASIN.y
	var mid := BASIN_AT + Vector3(0.0, BASIN.y * 0.5, 0.0)
	# The basin: a floor and four walls of stone (the water shows between them).
	b.add_rounded_box(Transform3D(Basis(), BASIN_AT + Vector3(0.0, (BASIN_WATER_Y - 0.05) * 0.5, 0.0)), Vector3(BASIN.x, BASIN_WATER_Y - 0.05, BASIN.z), 0.04, 1, STONE, STONE_TOP)
	for side: float in [-1.0, 1.0]:
		b.add_rounded_box(Transform3D(Basis(), mid + Vector3(side * (BASIN.x - BASIN_WALL) * 0.5, 0.0, 0.0)), Vector3(BASIN_WALL, BASIN.y, BASIN.z), 0.03, 1, STONE, STONE_TOP)
		b.add_rounded_box(Transform3D(Basis(), mid + Vector3(0.0, 0.0, side * (BASIN.z - BASIN_WALL) * 0.5)), Vector3(BASIN.x, BASIN.y, BASIN_WALL), 0.03, 1, STONE, STONE_TOP)
	b.ao_min = 1.0
	b.add_rounded_box(Transform3D(Basis(), BASIN_AT + Vector3(0.0, BASIN_WATER_Y, 0.0)), Vector3(BASIN.x - BASIN_WALL * 2.0 + 0.02, 0.02, BASIN.z - BASIN_WALL * 2.0 + 0.02), 0.0, 1, WATER, WATER.lightened(0.15))
	# The spout: a wooden pipe on two posts behind it, the stream down into the basin.
	var along := SPOUT_TIP - SPOUT_FROM
	# (A cylinder grows along its +y; turned a quarter about +z it grows along -x: from the tip back.)
	b.add_cylinder(Transform3D(Basis(Vector3.BACK, PI * 0.5), SPOUT_TIP), 0.07, 0.07, along.length(), 10, WOOD, true, WOOD_LIGHT)
	for x: float in [SPOUT_FROM.x + 0.1, SPOUT_FROM.x + 0.6]:
		b.add_rounded_box(Transform3D(Basis(), Vector3(x, SPOUT_TIP.y * 0.5, SPOUT_TIP.z - 0.6)), Vector3(0.08, SPOUT_TIP.y, 0.08), 0.02, 1, WOOD, WOOD_LIGHT)
		b.add_rounded_box(Transform3D(Basis(), Vector3(x, SPOUT_TIP.y, SPOUT_TIP.z - 0.3)), Vector3(0.08, 0.08, 0.6), 0.02, 1, WOOD, WOOD_LIGHT)
	var fall := BASIN_WATER_Y
	b.add_cylinder(Transform3D(Basis(), Vector3(SPOUT_TIP.x + 0.05, fall, SPOUT_TIP.z)), STREAM_R, STREAM_R * 1.3, SPOUT_TIP.y - fall, 8, WATER.lightened(0.2), false)
	# The soap dish and the bar.
	b.add_cylinder(Transform3D(Basis(), DISH_AT), 0.26, 0.3, 0.05, 14, WOOD, true, WOOD_LIGHT)
	b.add_rounded_box(Transform3D(Basis(), DISH_AT + Vector3(0.0, 0.12, 0.0)), Vector3(0.36, 0.15, 0.22), 0.06, 2, SOAP_BAR.darkened(0.08), SOAP_BAR)
	# The crate the soap box stands on.
	b.add_rounded_box(Transform3D(Basis(), CRATE_AT + Vector3(0.0, CRATE.y * 0.5, 0.0)), CRATE, 0.03, 1, WOOD, WOOD_LIGHT)
	for y: float in [0.22, 0.48]:
		b.add_rounded_box(Transform3D(Basis(), CRATE_AT + Vector3(0.0, y, CRATE.z * 0.5 + 0.01)), Vector3(CRATE.x - 0.06, 0.06, 0.02), 0.01, 1, WOOD.darkened(0.15))
	return b.commit()


## The double arrow under the paws: left and right.
static func _arrow_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.add_rounded_box(Transform3D(Basis(), ARROW_AT), Vector3(ARROW_HALF * 2.0 - 0.2, 0.05, 0.03), 0.015, 1, ARROW)
	for side: float in [-1.0, 1.0]:
		var tip := ARROW_AT + Vector3(side * ARROW_HALF, 0.0, 0.0)
		var back := tip - Vector3(side * 0.18, 0.0, 0.0)
		b.add_triangle([tip, back + Vector3(0.0, 0.11, 0.0), back + Vector3(0.0, -0.11, 0.0)], [ARROW, ARROW, ARROW], Vector3.BACK)
		b.add_triangle([tip, back + Vector3(0.0, -0.11, 0.0), back + Vector3(0.0, 0.11, 0.0)], [ARROW, ARROW, ARROW], Vector3.FORWARD)
	return b.commit()


static func _ball_mesh(radius: float, color: Color) -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.add_sphere(Transform3D(), radius, 4, 10, color)
	return b.commit()


## A soap bubble: a pale see-through-looking ball with a shine.
static func _bubble_mesh(radius: float) -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.add_sphere(Transform3D(), radius, 4, 10, Color("e6f4ff"))
	b.add_sphere(Transform3D(Basis(), Vector3(-0.35, 0.35, 0.6) * radius), radius * 0.28, 2, 6, Color.WHITE)
	return b.commit()
