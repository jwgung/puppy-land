## The 비누로 손 씻기 lab's props (#161, 2026-12-01; the approved mockup "퀴리섬 6·7·8번 장면 목업" 6): meshes
## only, posed from the model by SoapLab._redraw(). Not the kitchen (no KitchenSet): the spring village's
## washing place, seen from the front and a little from above, close (ArtKit.add_world):
## - in the middle a low stone wash basin with water in it, a wooden spout on the left pouring a thin
##   stream into it;
## - over the water one big cat front paw, palm to the camera (2026-12-01 user: every pair of paws put
##   together in 3D looked wrong, "구려"; a paw print's shape, as on Puppy's flag, reads at once): made
##   here of simple round shapes (paw_mesh): a chubby palm, four round toes along an arc above it, a
##   round ankle under it, a brown outline hull round the fur (StarArt's), a big pink rounded-triangle
##   pad on the palm and a pink bean on each toe. It leans back PAW_TILT so its palm faces the camera,
##   floating over the water (no arm). The paw IS the hands knob: the finger drags it left and right and
##   it goes exactly where the finger is (RUB_HALF either way), rolling up to PAW_ROLL the way it goes,
##   as if rubbing. A blue double arrow in front of it shows the way until the first rub;
## - on its palm and toes what the stage put there: thin uneven flat smears lying on the fur and the pads
##   (SMEAR_LIFT over them: no lumps), dark brown soil (stage 1) or pale shiny yellow butter (stage 2),
##   nothing to see (stage 3: the germs are too small); they get fewer, smaller and paler as the dirt
##   comes off;
## - the soap on a wooden dish at the basin's right end (bubbles on it when 비누 is picked), white lather
##   round the paw while washing with soap (more the longer it is rubbed), small bubbles rising round it
##   while rubbing;
## - stage 3: the magnifier window (the germs: small faceless green rods and lilac balls,
##   CleanWaterProps', paler as they go);
## - the bread cat in its bag in front of the basin's left end, watching the paw (CatActor, as in every
##   lab); a crate behind the basin's right end for the soap box (SoapGame).
## Visual only: no body, nothing the model or the mission reads.
class_name SoapProps
extends RefCounted

const WORLD_CENTER := Vector3(0.4, 0.0, -0.6)
## The basin (its foot's middle), its outer size and its walls' thickness, its water's height: low (the
## camera looks down into it, the paw floats over its water).
const BASIN_AT := Vector3(0.0, 0.0, -0.08)
const BASIN := Vector3(2.2, 0.32, 1.06)
const BASIN_WALL := 0.1
const BASIN_WATER_Y := 0.25
const STONE := Color("9aa3b0")
const STONE_TOP := Color("b5bdc8")
const WATER := Color("8fd0f2")
const WOOD := Color("8a5a34")
const WOOD_LIGHT := Color("b07a48")
## The hands knob's line: its middle (the paw's middle at rest, over the basin's water) and how far either
## way the finger takes it (m: the paw goes as far, under the finger).
const UPPER_AT := Vector3(0.0, 0.8, -0.05)
const RUB_HALF := 0.25
## The paw's pose: how far it leans back (rad: its palm, local +z, turns up to face the front camera that
## looks down 15 deg) and how far it rolls at the knob's ends (rad, the way it goes).
const PAW_TILT := deg_to_rad(30.0)
const PAW_ROLL := deg_to_rad(8.0)
## The paw's shapes (local: m, x right, y up along the toes, z out of the palm; each an ellipsoid
## [middle, radii]). Its width is about a third of the basin's (toe to toe 0.72 m).
## - the palm: a chubby flattened ball, 0.6 wide, 0.52 tall, 0.28 thick;
const PALM := [Vector3(0.0, 0.0, 0.0), Vector3(0.3, 0.26, 0.14)]
## - the ankle: a round end under the palm (no arm), 0.34 wide;
const ANKLE := [Vector3(0.0, -0.24, -0.03), Vector3(0.17, 0.12, 0.11)]
## - the four toes: round, 0.2 wide, 0.22 tall, along an arc of radius TOE_ARC about TOE_FROM at these
##   angles from straight up (deg; the outer two lower: x +-0.26 y 0.17, the inner two x +-0.10 y 0.28);
const TOE_FROM := Vector3(0.0, -0.02, 0.02)
const TOE_ARC := 0.32
const TOE_ANGLES := [-54.0, -18.0, 18.0, 54.0]
const TOE_R := Vector3(0.1, 0.11, 0.1)
## - the main pad: a rounded triangle, wide at the bottom: a top lobe (0.24 wide) and two bottom lobes
##   (0.19 wide each, 0.17 apart), flat (0.06-0.07 thick), standing 0.02 out of the palm's front;
const PAD_TOP := [Vector3(0.0, -0.03, 0.125), Vector3(0.12, 0.09, 0.035)]
const PAD_LOBES := [[Vector3(-0.085, -0.1, 0.115), Vector3(0.095, 0.075, 0.03)], [Vector3(0.085, -0.1, 0.115), Vector3(0.095, 0.075, 0.03)]]
## - a bean on each toe's front: 0.1 wide, 0.11 tall, 0.05 thick, its middle this far from the toe's.
const BEAN_FROM := Vector3(0.0, -0.01, 0.09)
const BEAN_R := Vector3(0.05, 0.055, 0.025)
## The fur hull's growth (m) for the brown outline (StarArt.outline_material: ArtPalette.OUTLINE).
const OUTLINE_W := 0.012
## Colours: the palm and toes the bread cat's light fur, the ankle its fur (art_src/characters/
## bread_cat.py's palette), the pads its pink.
const FUR := Color("ffd77a")
const FUR_DARK := Color("ffbf4d")
const PAD := Color("ff8fa8")
## The smears: soil (a dark brown patch and a darker blot in it), butter (a pale yellow patch and a
## shine); paler towards the fur as the dirt goes.
const SOIL := Color("5e3a1e")
const SOIL_DARK := Color("3a2210")
const BUTTER := Color("ffe680")
const BUTTER_SHINE := Color("fffbe0")
## The smears' places on the palm side (local x, y): on the main pad, round it on the palm's fur, on two
## toes; their radius at full dirt (m) and how far they lie over the paw (m).
const SPOTS := [Vector2(0.0, -0.06), Vector2(-0.2, 0.05), Vector2(0.2, -0.07), Vector2(0.1, 0.28),
	Vector2(-0.26, 0.17), Vector2(0.17, 0.12), Vector2(-0.13, -0.19), Vector2(-0.03, 0.12)]
const SPOT_R := 0.05
const SMEAR_LIFT := 0.003
## The spout (its pipe's tip, world: above and beside the paw's way), the stream from it.
const SPOUT_TIP := Vector3(-0.86, 1.2, -0.3)
const SPOUT_FROM := Vector3(-1.5, 1.2, -0.3)
const STREAM_R := 0.035
## The soap: its dish at the basin's right end (world), the bar on it.
const DISH_AT := Vector3(0.85, 0.32, 0.12)
const SOAP_BAR := Color("ffb3d6")
const SOAP_EDGE := Color("e07aac")
## The lather: white balls round the paw, how many at most.
const FOAM := 14
const FOAM_COLOR := Color("fbfdff")
## Bubbles rising round the paw while rubbing with soap.
const BUBBLES := 6
const BUBBLE_RISE := 0.8
## The rub arrow (in front of the paw, low over the water), its half length.
const ARROW_AT := Vector3(0.0, 0.4, 0.4)
const ARROW_HALF := 0.33
const ARROW := Color("2a3bb0")
## Stage 3: the magnifier window (world; its size is MeltCookProps' lens).
const LENS_AT := Vector3(1.5, 1.0, 0.45)
const LENS_R := 0.62
## The bread cat in its bag (its foot, world): in front of the basin's left end, watching.
const CAT_AT := Vector3(-1.65, 0.0, 0.4)
## The soap box's crate (its foot's middle, behind the basin's right end, and size).
const CRATE_AT := Vector3(0.95, 0.0, -1.05)
const CRATE := Vector3(0.95, 0.7, 0.85)

var cat: CatActor
## The paw (its node at the knob; children Fur, Outline, Pads, Smears) and its smears.
var paw: Node3D
var smears: MeshInstance3D
## The lather and the bubbles' middle: the paw.
var lather: Node3D
var foam: Array[MeshInstance3D] = []
var bubbles: Array[MeshInstance3D] = []
var bar_bubbles: Node3D
var arrow: MeshInstance3D
var lens: Node3D
var lens_inside: MeshInstance3D
## What is shown now (tests): the knob's place along its line (m), the dirt left on the paw (0..1), what
## is on it, the lather (0..1), the germs' strength in the window.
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


func build(lab: Node3D) -> void:
	ArtKit.add_world(lab, WORLD_CENTER, null, 0.0)
	var still := ArtKit.instance(_still_mesh())
	still.name = "WashPlace"
	lab.add_child(still)
	paw = Node3D.new()
	paw.name = "Paw"
	lab.add_child(paw)
	var fur := ArtKit.instance(fur_mesh(0.0))
	fur.name = "Fur"
	paw.add_child(fur)
	var outline := ArtKit.instance(fur_mesh(OUTLINE_W), StarArt.outline_material())
	outline.name = "Outline"
	paw.add_child(outline)
	var pads := ArtKit.instance(pads_mesh())
	pads.name = "Pads"
	paw.add_child(pads)
	smears = ArtKit.instance(ArrayMesh.new())
	smears.name = "Smears"
	paw.add_child(smears)
	lather = Node3D.new()
	lather.name = "Lather"
	lab.add_child(lather)
	var foam_mesh := _ball_mesh(1.0, FOAM_COLOR)
	for i in FOAM:
		var ball := ArtKit.instance(foam_mesh)
		ball.name = "Foam%d" % i
		# Round the paw's rim and in front of its ankle, low ones first (the lather grows upwards).
		var a := -PI * 0.5 + TAU * (i / 2) / (FOAM / 2) * (1.0 if i % 2 == 0 else -1.0)
		ball.position = Vector3(cos(a) * 0.4, sin(a) * 0.32 - 0.05, 0.12 + 0.04 * (i % 3))
		ball.scale = Vector3.ONE * (0.06 + 0.025 * (i % 3))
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
	cat.look_target = paw
	cat.stand(CAT_AT)
	cat.advance(0.0)
	_pose_paw()


# --- where things are -----------------------------------------------------------------------------

## The hands knob with it `x` m along its line (world): the paw's middle, under the finger.
static func upper_point(x: float) -> Vector3:
	return UPPER_AT + Vector3(clampf(x, -RUB_HALF, RUB_HALF), 0.0, 0.0)


## The paw's pose with the knob `x` m along its line (world): at the knob, leaning back PAW_TILT (its
## palm to the camera), rolled the way it goes (to the right: its top to the right, up to PAW_ROLL).
static func paw_transform(x: float) -> Transform3D:
	var s := clampf(x, -RUB_HALF, RUB_HALF)
	var basis := Basis(Vector3.BACK, -s / RUB_HALF * PAW_ROLL) * Basis(Vector3.RIGHT, -PAW_TILT)
	return Transform3D(basis, upper_point(s))


## The paw's outermost points with the knob at `x` (world): the outer toes' sides, the top toes' tops,
## the ankle's bottom.
static func paw_points(x: float) -> Array[Vector3]:
	var xf := paw_transform(x)
	var toes := toe_shapes()
	var out: Array[Vector3] = []
	for t: Array in [toes[0], toes[3]]:
		var c: Vector3 = t[0]
		out.append(xf * (c + Vector3(signf(c.x) * TOE_R.x, 0.0, 0.0)))
	out.append(xf * ((toes[1][0] as Vector3) + Vector3(0.0, TOE_R.y, 0.0)))
	out.append(xf * ((ANKLE[0] as Vector3) - Vector3(0.0, (ANKLE[1] as Vector3).y, 0.0)))
	return out


# --- posing ---------------------------------------------------------------------------------------

## Poses everything for the model now and the knob at `x` (m along its line); `show_arrow`: the rub
## arrow (before the first rub).
func show(m: SoapModel, x: float, show_arrow: bool) -> void:
	hand_x = clampf(x, -RUB_HALF, RUB_HALF)
	_pose_paw()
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


## The paw at the knob, the lather with it.
func _pose_paw() -> void:
	paw.transform = paw_transform(hand_x)
	lather.transform = paw.transform


func _draw_smears(kind: float, share: float) -> void:
	var key := [kind, snappedf(share, 0.05)]
	if key == _smears_key:
		return
	_smears_key = key
	smears.mesh = smears_mesh(kind, share)


func _draw_lens(germs: float) -> void:
	var g := snappedf(germs, 0.05)
	if g == _lens_key:
		return
	_lens_key = g
	shown_germs = g
	lens_inside.mesh = CleanWaterProps._germs_mesh(g)


## Moves what moves (`delta` s): the bubbles rising round the paw while it is rubbed with soap.
func advance(delta: float) -> void:
	_t += delta
	var on := _rubbing and _soap
	for i in bubbles.size():
		bubbles[i].visible = on
		if on:
			var f := fposmod(_t * 0.8 + i / float(BUBBLES), 1.0)
			var side := -1.0 if i % 2 == 0 else 1.0
			bubbles[i].position = paw.position + Vector3(side * (0.3 + 0.06 * (i % 3)) + 0.04 * sin(_t * 2.0 + i), -0.1 + f * BUBBLE_RISE, 0.3)
			bubbles[i].scale = Vector3.ONE * (1.0 - 0.4 * f)


# --- the paw --------------------------------------------------------------------------------------

## The four toes' shapes ([middle, radii], local), left to right.
static func toe_shapes() -> Array:
	var out := []
	for deg: float in TOE_ANGLES:
		var a := deg_to_rad(deg)
		out.append([TOE_FROM + Vector3(sin(a), cos(a), 0.0) * TOE_ARC, TOE_R])
	return out


## The fur's shapes ([middle, radii], local): the palm, the ankle, the four toes.
static func fur_shapes() -> Array:
	return [PALM, ANKLE] + toe_shapes()


## The pads' shapes ([middle, radii], local): the main pad's three lobes, a bean on each toe.
static func pad_shapes() -> Array:
	var out := [PAD_TOP] + PAD_LOBES
	for t: Array in toe_shapes():
		out.append([(t[0] as Vector3) + BEAN_FROM, BEAN_R])
	return out


## The fur (local), smooth: the palm, the ankle and the toes; `grow` > 0: the outline hull instead (every
## radius `grow` bigger).
static func fur_mesh(grow: float) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 0.9
	b.ao_height = 0.6
	var g := Vector3.ONE * grow
	_ellipsoid(b, PALM, g, 10, 18, FUR)
	_ellipsoid(b, ANKLE, g, 7, 14, FUR_DARK)
	for t: Array in toe_shapes():
		_ellipsoid(b, t, g, 7, 14, FUR)
	return b.commit()


## The pink pads (local): the main pad's lobes and the four beans, each standing out of the fur's front.
static func pads_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	for p: Array in pad_shapes():
		_ellipsoid(b, p, Vector3.ZERO, 6, 14, PAD)
	return b.commit()


static func _ellipsoid(b: ArtMeshBuilder, shape: Array, grow: Vector3, rings: int, sides: int, color: Color) -> void:
	b.add_sphere(Transform3D(Basis.from_scale((shape[1] as Vector3) + grow), shape[0]), 1.0, rings, sides, color)


## The paw's front (its palm side, local) over (x, y): the highest z of `shapes` there and the normal of
## that shape there ([point, normal]; null off them all).
static func front_of(shapes: Array, x: float, y: float) -> Variant:
	var best: Variant = null
	for shape: Array in shapes:
		var c: Vector3 = shape[0]
		var r: Vector3 = shape[1]
		var t := 1.0 - pow((x - c.x) / r.x, 2.0) - pow((y - c.y) / r.y, 2.0)
		if t <= 0.0:
			continue
		var p := Vector3(x, y, c.z + r.z * sqrt(t))
		if best == null or p.z > ((best as Array)[0] as Vector3).z:
			var d := p - c
			best = [p, Vector3(d.x / (r.x * r.x), d.y / (r.y * r.y), d.z / (r.z * r.z)).normalized()]
	return best


## The paw's front over (x, y), the pads included (local; the palm's middle if off the paw).
static func front(x: float, y: float) -> Array:
	var hit: Variant = front_of(fur_shapes() + pad_shapes(), x, y)
	return hit if hit != null else [Vector3(x, y, 0.0), Vector3.BACK]


## A thin uneven flat patch lying on the paw's front round (x, y) (local): `points` corners at radii
## `radius` times 0.7..1.0 (uneven), `squash` its height, turned `turn`, each corner on the front and
## `lift` in front of it (a skin following the fur and pads: no lump).
static func _patch(b: ArtMeshBuilder, at: Vector2, radius: float, turn: float, squash: float, points: int, seed_k: int, color: Color, lift := SMEAR_LIFT) -> void:
	var centre: Array = front(at.x, at.y)
	var ring: Array[Vector3] = []
	for k in points:
		var a := TAU * k / points
		var r := radius * (0.7 + 0.3 * fposmod(sin((seed_k + 1) * 12.9898 + k * 78.233) * 43758.5453, 1.0))
		var off := Vector2(cos(a), sin(a) * squash).rotated(turn) * r
		var on: Array = front(at.x + off.x, at.y + off.y)
		ring.append((on[0] as Vector3) + Vector3(0.0, 0.0, lift))
	var c: Vector3 = (centre[0] as Vector3) + Vector3(0.0, 0.0, lift)
	for k in points:
		b.add_triangle([c, ring[k], ring[(k + 1) % points]], [color, color, color], centre[1])


## The smears (local) at share `share` (1 all .. 0 gone) of `kind`: soil, a dark brown patch with a darker
## blot in it, or butter, a pale yellow patch with a shine; the fewer, smaller and paler (towards the fur)
## the less is left; nothing for the germs (too small to see) or a clean paw.
static func smears_mesh(kind: float, share: float) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	if share <= 0.0 or kind == SoapModel.GERMS:
		ArtKit.flat_disc(b, Vector3(0.0, 0.0, -0.05), 0.0005, FUR, 3)
		return b.commit()
	var fade := 0.6 * (1.0 - share)
	var n := SPOTS.size()
	for i in n:
		# Spot i stays while more than its share of the dirt is left (the last ones go last).
		if share <= float(i) / n * 0.9:
			continue
		var at: Vector2 = SPOTS[i]
		var r := SPOT_R * (0.5 + 0.5 * sqrt(share)) * (0.85 + 0.1 * (i % 3))
		var turn := i * 2.39996
		if kind == SoapModel.BUTTER:
			_patch(b, at, r * 1.2, turn, 0.7, 12, i, BUTTER.lerp(FUR, fade))
			_patch(b, at + Vector2(-0.3, 0.3) * r, r * 0.4, turn, 0.4, 8, i + 20, BUTTER_SHINE, SMEAR_LIFT * 2.0)
			continue
		_patch(b, at, r, turn, 0.75, 12, i, SOIL.lerp(FUR, fade))
		_patch(b, at + Vector2(0.2, -0.1) * r, r * 0.5, turn + 1.3, 0.6, 9, i + 40, SOIL_DARK.lerp(FUR, fade), SMEAR_LIFT * 2.0)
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


## The double arrow in front of the paw: left and right.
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
