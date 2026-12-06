## The 비누로 손 씻기 lab's props (#161, 2026-12-01; the approved mockup "퀴리섬 6·7·8번 장면 목업" 6): meshes
## only, posed from the model by SoapLab._redraw(). Not the kitchen (no KitchenSet): the spring village's
## washing place, seen from the front, close (ArtKit.add_world). The washing place stands right of the
## view's middle (AT_X): the bread cat's head is then clear of the top-left chips, so the camera can come
## close to its paws (2026-12-01):
## - a waist-high stone wash basin with water in it (as high as the bagged cat's chest: its front hides the
##   bag's lower half), a wooden spout on its right pouring a thin stream into it;
## - the bread cat (the app's actor in every lab: 2026-12-01 user "할거면 빵고양이지"), in its bag like
##   every lab's cat (BreadCat.new(true, CAT_SIZE): the whole cat and its bag CAT_SIZE times as big, every
##   part alike; 2026-12-01 user: the cat at size 1 was too small, then arms alone made bigger broke its
##   proportions, "배율이 이상한데"; 2026-12-06 user: out of its bag, its belly and feet showing, it looked
##   wrong, "빵고양이가 봉투를 벗고 나와있잖아"), stands on the ground right behind the basin, facing the
##   front, and rubs its two front paws together out over its bag's front rim, over the water
##   (CatActor.grab: the right arm to the right paw's point, the left arm to the left one's, never crossed; 2026-12-01 user:
##   crossed arms read as one cream lump). The paws stand side by side, pad to pad, a small gap between
##   them so each reads on its own. The hands knob is the point between them: the finger drags it left
##   and right and both paws go exactly where the finger is (the knob's line is as long as the paws
##   reach); as they go, the left paw rises and the right one sinks (and back), so they rub up and down
##   against each other, and the cat turns a little with them. A blue double arrow under them shows the
##   way until the first rub;
## - on the cat's own paws (their cream, under CatLook's hand nodes) what the stage put there: a big
##   soft flat blotch or two and a tiny speck or two on each, SMEAR_LIFT over the fur (no lumps, no dots
##   all over: 2026-12-01, those read as chocolate beans and cookies), their rims fading into the cream:
##   middle brown soil (stage 1) or pale shiny yellow butter (stage 2), nothing to see (stage 3: the germs
##   are too small); they get fewer, smaller and paler as the dirt comes off;
## - the soap on a wooden dish at the basin's left end (bubbles on it when 비누 is picked), white lather
##   round the paws while washing with soap, small bubbles rising while rubbing;
## - stage 3: the magnifier window up in the sky over the soap box, right of the cat's head, big and
##   clear of everything (2026-12-06 user: low behind the box, the box and its crate hid the germs): the
##   germs (faceless green rods and lilac balls, CleanWaterProps', paler as they go) drawn bigger in it;
## - a crate behind the basin's right end for the soap box (SoapGame).
## Visual only: no body, nothing the model or the mission reads.
class_name SoapProps
extends RefCounted

const WORLD_CENTER := Vector3(0.4, 0.0, -0.6)
## How far right of the view's middle the washing place (the basin, the cat, its paws) stands (m).
const AT_X := 1.0
## The basin (its foot's middle), its outer size and its walls' thickness, its water's height: as high as
## the bagged cat's chest, a little under its paws, so they wash over the water (2026-12-06; low, 0.32 m,
## it suited the cat out of its bag).
const BASIN_AT := Vector3(AT_X, 0.0, -0.14)
const BASIN := Vector3(2.2, 0.85, 0.6)
const BASIN_WALL := 0.1
const BASIN_WATER_Y := 0.78
const STONE := Color("9aa3b0")
const STONE_TOP := Color("b5bdc8")
const WATER := Color("8fd0f2")
const WOOD := Color("8a5a34")
const WOOD_LIGHT := Color("b07a48")
## The hands knob's line: its middle (between the paws' fronts at rest: an arm out in front of the cat's
## shoulders and a little above them, just over its bag's front rim, over the basin's water; 2026-12-01
## user: arms hanging down read as standing at attention) and how far either way the finger takes it (m:
## the paws go as far, under the finger).
const UPPER_AT := Vector3(AT_X, 1.12, -0.39)
const RUB_HALF := 0.25
## The bread cat: its size (its bag too, all of it alike), where it stands (its bag's bottom on the
## ground, right behind the basin's back wall: its bag clear of it, its arms reach forward over it to the
## water), how far each paw's front is to its side of the knob (m: the paws side by side, a small gap
## between them, never crossing to an X), how far the left paw rises and the right one sinks at the
## knob's ends (m), how much the cat turns with them (rad per m: little, so its bag stays clear of the
## basin's back wall), how far it steps along with them (share of the knob's way: its arms then stretch
## little, 0.96 .. 1.04, at the rub's ends) and leans at most (deg).
const CAT_SIZE := 1.4
const CAT_AT := Vector3(AT_X, 0.0, -0.84)
const PAW_GAP := 0.085
const PAW_SLIDE := 0.047
const CAT_TURN := 0.2
const CAT_SWAY := 0.4
const CAT_LEAN_MAX := 25.0
## The paw's round end's middle in the right arm mesh's model space (bread_cat.glb's ArmR: +z along the
## arm to the paw's tip, +y its top with the painted toe lines; the left arm is its mirror in x).
const PAW_MID := Vector3(0.003, 0.1, 0.235)
## The smears (2026-12-01 user: round dark dots read as a chocolate-chip cookie, 3D lumps as chocolate
## beans): on each paw one or two big soft blotches, long, fading at the rim into the paw's cream, and a
## tiny speck or two; soil a middle brown (not black: it shows on the cream), butter a pale yellow with a
## paler shine; paler towards the cream as the dirt goes.
const SOIL := Color("7a5530")
const BUTTER := Color("ffe680")
const BUTTER_SHINE := Color("fffbe0")
const CREAM := Color("fff3dc")
## How far out its inner, full-coloured part reaches (share of the blotch).
const SMEAR_EDGE := 0.45
## The right paw's blotches ([where: the direction (x, 1, y) from the paw's middle, model space; the long
## radius at full dirt (model space: times CAT_SIZE in the world, 0.045 .. 0.059 m on a paw 0.21 m wide);
## short radius / long; turn (rad)]): over its top and down its front towards its tip (2026-12-06: the
## paws reach out over the bag's rim, so their fronts face the camera; on their tops the smears were seen
## edge on), on its outer side; the specks ([where, radius]); the left paw's are mirrored.
const BLOTCHES := [[Vector2(0.15, 0.8), 0.042, 0.6, 0.5], [Vector2(-0.4, 0.4), 0.032, 0.55, 1.9]]
const SPECKS := [[Vector2(0.5, 1.1), 0.006], [Vector2(-0.3, 1.25), 0.005]]
## How far the smears lie over the fur (m, world).
const SMEAR_LIFT := 0.003
## The smears are redrawn each time the dirt left changes by this much (0..1: 20 steps from dirty to clean).
const SMEAR_STEP := 0.05
## The spout (its pipe's tip, world: right of the cat's head, so the cat is not hidden; the pipe runs
## off to the right), the stream from it.
const SPOUT_TIP := Vector3(AT_X + 0.62, 1.02, -0.14)
const SPOUT_FROM := Vector3(AT_X + 1.35, 1.02, -0.14)
const STREAM_R := 0.035
## The soap: its dish at the basin's left end (world), the bar on it.
const DISH_AT := Vector3(AT_X - 0.8, BASIN.y, BASIN_AT.z + 0.16)
const SOAP_BAR := Color("ffb3d6")
const SOAP_EDGE := Color("e07aac")
## The lather: white balls round the paws, how many at most.
const FOAM := 10
const FOAM_COLOR := Color("fbfdff")
## Bubbles rising from the paws while rubbing with soap.
const BUBBLES := 5
const BUBBLE_RISE := 0.7
## The rub arrow (under the paws, in front), its half length.
const ARROW_AT := Vector3(AT_X, BASIN.y + 0.03, BASIN_AT.z + 0.24)
const ARROW_HALF := 0.33
const ARROW := Color("2a3bb0")
## Stage 3: the magnifier window (world: up in the sky behind the soap box, right of the cat's head and
## over 야옹이's, its bottom above the box's top on the screen, so nothing is in front of it while the germs
## are there; 2026-12-06, low behind the box, the box, its crate and the cat's head hid a third of it),
## its size (radius LENS_R, the node LENS_SCALE times as big: 0.25 of the view high), its handle (the way
## it points from the middle, right and a little down: clear of 야옹이 and the top edge; how long past the
## rim) and how much bigger the germs are drawn in it (CleanWaterProps' germs: still inside the glass).
const LENS_AT := Vector3(2.92, 2.09, -1.9)
const LENS_R := 0.62
const LENS_SCALE := 0.88
const LENS_HANDLE := Vector2(0.906, -0.423)
const LENS_HANDLE_LONG := 0.3
const LENS_FRAME := Color("6b4423")
const GERM_SCALE := 1.18
## The soap box's crate (its foot's middle, behind the basin's right end, and size).
const CRATE_AT := Vector3(AT_X + 1.0, 0.0, -1.25)
const CRATE := Vector3(0.95, 0.7, 0.85)

var cat: CatActor
## The lather and the bubbles' middle: between the paws.
var lather: Node3D
var foam: Array[MeshInstance3D] = []
var bubbles: Array[MeshInstance3D] = []
var bar_bubbles: Node3D
var arrow: MeshInstance3D
var lens: Node3D
var lens_inside: MeshInstance3D
## The smears on the cat's paws ([right, left]: under its hand nodes, in their arm's model space).
var smears: Array[MeshInstance3D] = []
## What is shown now (tests): the knob's place along its line (m), the dirt left on the paws (0..1),
## what is on them, the lather (0..1), the germs' strength in the window.
var hand_x := 0.0
var shown_left := 1.0
var shown_hand := -1.0
var shown_foam := 0.0
var _rubbing := false
var _soap := false
var _t := 0.0
var _lens_key := -1.0
var _smears_key := []
## The arm meshes' triangles (model space, [right, left]), for laying the smears on the paws' fur.
static var _tris: Array = []


func build(lab: Node3D) -> void:
	ArtKit.add_world(lab, WORLD_CENTER, null, 0.0)
	var still := ArtKit.instance(_still_mesh())
	still.name = "WashPlace"
	lab.add_child(still)
	cat = CatActor.new(BreadCat.new(true, CAT_SIZE))
	cat.name = "Cat"
	lab.add_child(cat)
	cat.upright_paws = true   # its paws' tops up about their arms, not tipped in (CatActor.upright_paws)
	for i in 2:
		# Under the hand node, moved back to the arm's origin: the smears are in the arm mesh's space.
		var hand := cat.hands[i]
		var mi := ArtKit.instance(ArrayMesh.new())
		mi.name = "Smears"
		mi.position = -hand.position
		hand.add_child(mi)
		smears.append(mi)
	lather = Node3D.new()
	lather.name = "Lather"
	lab.add_child(lather)
	var foam_mesh := _ball_mesh(1.0, FOAM_COLOR)
	for i in FOAM:
		var ball := ArtKit.instance(foam_mesh)
		ball.name = "Foam%d" % i
		var a := TAU * i / FOAM
		ball.position = Vector3(cos(a) * 0.18, 0.07 * sin(a * 2.0) + 0.025 * (i % 3), sin(a) * 0.09 + 0.05)
		ball.scale = Vector3.ONE * (0.045 + 0.017 * (i % 3))
		ball.visible = false
		lather.add_child(ball)
		foam.append(ball)
	for i in BUBBLES:
		var bubble := ArtKit.instance(_bubble_mesh(0.035 + 0.012 * (i % 2)))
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
	lens.scale = Vector3.ONE * LENS_SCALE
	lens.visible = false
	lab.add_child(lens)
	lens.add_child(ArtKit.instance(_lens_mesh()))
	lens_inside = ArtKit.instance(ArrayMesh.new())
	lens_inside.name = "LensInside"
	lens_inside.position = Vector3(0.0, 0.0, 0.09)
	lens_inside.scale = Vector3(GERM_SCALE, GERM_SCALE, 1.0)
	lens.add_child(lens_inside)
	_pose_cat()


# --- where things are -----------------------------------------------------------------------------

## The hands knob with it `x` m along its line (world): between the paws' fronts, under the finger.
static func upper_point(x: float) -> Vector3:
	return UPPER_AT + Vector3(clampf(x, -RUB_HALF, RUB_HALF), 0.0, 0.0)


## Where the cat's paws' fronts are ([right, left], world) with the knob `x` m along its line: each on
## its own side of the knob (the right paw at -x, as its arm; never crossed), the left one higher and
## the right one lower the farther right the knob is (lower and higher to the left).
static func paw_points(x: float) -> Array[Vector3]:
	var at := upper_point(x)
	var slide := clampf(x, -RUB_HALF, RUB_HALF) / RUB_HALF * PAW_SLIDE
	return [at + Vector3(-PAW_GAP, -slide, 0.0), at + Vector3(PAW_GAP, slide, 0.0)] as Array[Vector3]


## Where the cat stands (its feet, world) with the knob `x` m along its line: stepped CAT_SWAY of the
## way along with its paws.
static func cat_point(x: float) -> Vector3:
	return CAT_AT + Vector3(clampf(x, -RUB_HALF, RUB_HALF) * CAT_SWAY, 0.0, 0.0)


## The cat's turn (rad about +y) with the knob `x` m along its line: a little towards the paws.
static func cat_yaw(x: float) -> float:
	return clampf(x, -RUB_HALF, RUB_HALF) * CAT_TURN


# --- posing ---------------------------------------------------------------------------------------

## Poses everything for the model now and the knob at `x` (m along its line); `show_arrow`: the rub
## arrow (before the first rub).
func show(m: SoapModel, x: float, show_arrow: bool) -> void:
	hand_x = clampf(x, -RUB_HALF, RUB_HALF)
	_pose_cat()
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


## The cat behind the basin, its paws' fronts on paw_points(hand_x); the lather on them.
func _pose_cat() -> void:
	cat.grab(cat_point(hand_x), cat_yaw(hand_x), paw_points(hand_x), 0.0, CAT_LEAN_MAX)
	cat.advance(0.0)
	lather.position = upper_point(hand_x)


func _draw_smears(kind: float, share: float) -> void:
	var key := [kind, snappedf(share, SMEAR_STEP)]
	if key == _smears_key:
		return
	_smears_key = key
	# Drawn at the snapped share it is keyed on (2026-12-06: drawn at the share of the frame it changed
	# on, a faint smear from 0.02 left stayed on the clean paws, the key 0 never changing again).
	for i in 2:
		smears[i].mesh = smears_mesh(i, kind, key[1])


func _draw_lens(germs: float) -> void:
	var g := snappedf(germs, 0.05)
	if g == _lens_key:
		return
	_lens_key = g
	lens_inside.mesh = CleanWaterProps._germs_mesh(g)


## Moves what moves (`delta` s): the bubbles rising while the paws are rubbed with soap.
func advance(delta: float) -> void:
	_t += delta
	var on := _rubbing and _soap
	for i in bubbles.size():
		bubbles[i].visible = on
		if on:
			var f := fposmod(_t * 0.8 + i / float(BUBBLES), 1.0)
			bubbles[i].position = lather.position + Vector3((i - 2) * 0.09 + 0.04 * sin(_t * 2.0 + i), 0.08 + f * BUBBLE_RISE, 0.1)
			bubbles[i].scale = Vector3.ONE * (1.0 - 0.4 * f)


# --- the smears on the paws ------------------------------------------------------------------------

## The arm `side`'s mesh triangles (model space; 0 the right arm ArmR, 1 the left ArmL), read once.
static func triangles(side: int) -> PackedVector3Array:
	if _tris.is_empty():
		var model: Node3D = BreadCat.SCENE.instantiate()
		for name: String in ["ArmR", "ArmL"]:
			var mesh := (model.get_node("BreadCat/Body/" + name) as MeshInstance3D).mesh
			var a := mesh.surface_get_arrays(0)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var index: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			var tris := PackedVector3Array()
			for k in index:
				tris.append(v[k])
			_tris.append(tris)
		model.free()
	return _tris[side]


## The middle of paw `side`'s round end (model space).
static func paw_mid(side: int) -> Vector3:
	return Vector3(PAW_MID.x * (1.0 if side == 0 else -1.0), PAW_MID.y, PAW_MID.z)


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


## The point on paw `side`'s fur towards `p` (model space) from its middle, `lift` out along that way.
static func _on_fur(side: int, p: Vector3, lift: float) -> Vector3:
	var on: Vector3 = surface(side, p - paw_mid(side))[0]
	return on + (on - paw_mid(side)).normalized() * lift


## A thin soft blotch lying on paw `side`'s fur round where `at` points (the direction (at.x, 1, at.y) from
## its middle, model space: over its top, -x .. +x across it, from the wrist (-y) to its tip (+y)): an
## oval of long radius `radius`, its short radius `long_k` of it, turned `turn`, its edge gently wavy
## (no points); its inner part (to SMEAR_EDGE of the way out) `color`, its rim fading into the paw's
## cream; every corner on the fur, `lift` (model space) over it.
static func _blotch(b: ArtMeshBuilder, side: int, at: Vector2, radius: float, long_k: float, turn: float, seed_k: int, color: Color, lift: float) -> void:
	var points := 16
	var hit: Array = surface(side, Vector3(at.x, 1.0, at.y))
	var centre: Vector3 = hit[0]
	var n: Vector3 = hit[1]
	var t1 := n.cross(Vector3(0.0, 0.0, 1.0) if absf(n.z) < 0.9 else Vector3.RIGHT).normalized().rotated(n, turn)
	var t2 := n.cross(t1)
	var inner: Array[Vector3] = []
	var outer: Array[Vector3] = []
	for k in points:
		var a := TAU * k / points
		var wave := 1.0 + 0.12 * sin(2.0 * a + seed_k * 1.7) + 0.07 * sin(3.0 * a + seed_k * 2.9)
		var off := (t1 * cos(a) + t2 * sin(a) * long_k) * radius * wave
		inner.append(_on_fur(side, centre + off * SMEAR_EDGE, lift))
		outer.append(_on_fur(side, centre + off, lift))
	var c := _on_fur(side, centre, lift)
	for k in points:
		var k2 := (k + 1) % points
		b.add_triangle([c, inner[k], inner[k2]], [color, color, color], n)
		b.add_triangle([inner[k], outer[k], outer[k2]], [color, CREAM, CREAM], n)
		b.add_triangle([inner[k], outer[k2], inner[k2]], [color, CREAM, color], n)


## The smears on paw `side` (model space) at share `share` (1 all .. 0 gone) of `kind`: soil, one or two
## soft middle-brown blotches and a tiny speck or two, or butter, soft pale yellow blotches with a
## paler shine in each; the fewer, smaller and paler (towards the cream) the less is left; nothing for
## the germs (too small to see) or a clean paw. The left paw's are the right one's mirrored.
static func smears_mesh(side: int, kind: float, share: float) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	if share <= 0.0 or kind == SoapModel.GERMS:
		ArtKit.flat_disc(b, paw_mid(side), 0.0005, CREAM, 3)
		return b.commit()
	var lift := SMEAR_LIFT / CAT_SIZE
	var fade := 0.6 * (1.0 - share)
	var size := 0.5 + 0.5 * sqrt(share)
	var mirror := Vector2(1.0 if side == 0 else -1.0, 1.0)
	var n := BLOTCHES.size()
	for i in n:
		# Blotch i stays while more than its share of the dirt is left (the first one goes last).
		if share <= float(i) / n * 0.9:
			continue
		var blotch: Array = BLOTCHES[i]
		var at := (blotch[0] as Vector2) * mirror
		var turn: float = blotch[3] * mirror.x
		var r: float = blotch[1] * size
		if kind == SoapModel.BUTTER:
			_blotch(b, side, at, r * 1.1, blotch[2], turn, i + side * 7, BUTTER.lerp(CREAM, fade), lift)
			_blotch(b, side, at + Vector2(-0.1, 0.1) * mirror, r * 0.4, 0.35, turn, i + 10, BUTTER_SHINE, lift * 2.0)
			continue
		_blotch(b, side, at, r, blotch[2], turn, i + side * 7, SOIL.lerp(CREAM, fade), lift)
	if kind == SoapModel.SOIL:
		for k in SPECKS.size():
			if share <= 0.5 + 0.2 * k:
				continue
			var speck: Array = SPECKS[k]
			_blotch(b, side, (speck[0] as Vector2) * mirror, speck[1] * size, 0.8, k * 1.3, k + 30, SOIL.lerp(CREAM, fade), lift)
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
	# The joints between its stone blocks on its front: two rows, the upper row's joints between the
	# lower one's (so the tall front reads as built stone, not one grey slab).
	var front := BASIN_AT.z + BASIN.z * 0.5 + 0.004
	var joint := STONE.darkened(0.25)
	var row := BASIN.y * 0.5
	b.add_rounded_box(Transform3D(Basis(), Vector3(BASIN_AT.x, row, front)), Vector3(BASIN.x - 0.06, 0.025, 0.01), 0.0, 1, joint)
	for x: float in [-0.37, 0.37]:
		b.add_rounded_box(Transform3D(Basis(), Vector3(BASIN_AT.x + x, (row + BASIN.y - 0.04) * 0.5, front)), Vector3(0.025, BASIN.y - row - 0.04, 0.01), 0.0, 1, joint)
	for x: float in [-0.73, 0.0, 0.73]:
		b.add_rounded_box(Transform3D(Basis(), Vector3(BASIN_AT.x + x, (row + 0.04) * 0.5, front)), Vector3(0.025, row - 0.04, 0.01), 0.0, 1, joint)
	# The spout: a wooden pipe on two posts behind it, the stream down into the basin.
	var along := SPOUT_TIP - SPOUT_FROM
	var way := signf(along.x)   # the tip's side of the pipe (-1: the pipe runs off to the right)
	# (A cylinder grows along its +y; turned a quarter about +z it grows along -x: from the tip back.)
	b.add_cylinder(Transform3D(Basis(Vector3.BACK, PI * 0.5 * way), SPOUT_TIP), 0.07, 0.07, along.length(), 10, WOOD, true, WOOD_LIGHT)
	for x: float in [SPOUT_FROM.x + 0.1 * way, SPOUT_FROM.x + 0.6 * way]:
		b.add_rounded_box(Transform3D(Basis(), Vector3(x, SPOUT_TIP.y * 0.5, SPOUT_TIP.z - 0.4)), Vector3(0.08, SPOUT_TIP.y, 0.08), 0.02, 1, WOOD, WOOD_LIGHT)
		b.add_rounded_box(Transform3D(Basis(), Vector3(x, SPOUT_TIP.y, SPOUT_TIP.z - 0.2)), Vector3(0.08, 0.08, 0.4), 0.02, 1, WOOD, WOOD_LIGHT)
	var fall := BASIN_WATER_Y
	b.add_cylinder(Transform3D(Basis(), Vector3(SPOUT_TIP.x + 0.05 * way, fall, SPOUT_TIP.z)), STREAM_R, STREAM_R * 1.3, SPOUT_TIP.y - fall, 8, WATER.lightened(0.2), false)
	# The soap dish and the bar.
	b.add_cylinder(Transform3D(Basis(), DISH_AT), 0.26, 0.3, 0.05, 14, WOOD, true, WOOD_LIGHT)
	b.add_rounded_box(Transform3D(Basis(), DISH_AT + Vector3(0.0, 0.12, 0.0)), Vector3(0.36, 0.15, 0.22), 0.06, 2, SOAP_BAR.darkened(0.08), SOAP_BAR)
	# The crate the soap box stands on.
	b.add_rounded_box(Transform3D(Basis(), CRATE_AT + Vector3(0.0, CRATE.y * 0.5, 0.0)), CRATE, 0.03, 1, WOOD, WOOD_LIGHT)
	for y: float in [0.22, 0.48]:
		b.add_rounded_box(Transform3D(Basis(), CRATE_AT + Vector3(0.0, y, CRATE.z * 0.5 + 0.01)), Vector3(CRATE.x - 0.06, 0.06, 0.02), 0.01, 1, WOOD.darkened(0.15))
	return b.commit()


## The magnifier window (in its node's space): a wooden ring round pale glass and a handle out of its
## rim (LENS_HANDLE); nothing else round it.
static func _lens_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	var flat := Basis(Vector3.RIGHT, PI * 0.5)
	b.add_cylinder(Transform3D(flat, Vector3.ZERO), LENS_R, LENS_R, 0.07, 24, LENS_FRAME, true, LENS_FRAME)
	b.add_cylinder(Transform3D(flat, Vector3.ZERO), LENS_R - 0.07, LENS_R - 0.07, 0.085, 24, CleanWaterProps.LENS_GLASS, true, CleanWaterProps.LENS_GLASS)
	var way := Vector3(LENS_HANDLE.x, LENS_HANDLE.y, 0.0).normalized()
	var turn := Basis(Vector3.BACK, Vector3.UP.signed_angle_to(way, Vector3.BACK))
	b.add_rounded_box(Transform3D(turn, way * (LENS_R + LENS_HANDLE_LONG * 0.5 - 0.02)), Vector3(0.12, LENS_HANDLE_LONG + 0.04, 0.1), 0.03, 1, LENS_FRAME)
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
