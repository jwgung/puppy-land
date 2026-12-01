## The 비누로 손 씻기 lab's props (#161, 2026-12-01; the approved mockup "퀴리섬 6·7·8번 장면 목업" 6): meshes
## only, posed from the model by SoapLab._redraw(). Not the kitchen (no KitchenSet): the spring village's
## washing place, seen from the front and a little low, close (ArtKit.add_world):
## - in the middle a low stone wash basin with water in it, a wooden spout on the left pouring a thin
##   stream into it;
## - the bread cat (the app's actor in every lab: 2026-12-01 user "할거면 빵고양이지"), out of its bag and
##   whole (BreadCat.new(false, CAT_SIZE): its body on two feet, the whole cat CAT_SIZE times as big,
##   every part alike; 2026-12-01 user: the cat in the bag was too small, then arms alone made bigger
##   broke its proportions, "배율이 이상한데"), stands on a stack of bread crates behind the
##   basin (CatCrates, as the kitchen labs' cat), its whole body above the basin's rim, facing the front,
##   and rubs its two front paws together in front of its chest over the water (CatActor.grab: the
##   right arm to the right paw's point, the left arm to the left one's, never crossed; 2026-12-01 user:
##   crossed arms read as one cream lump). The paws stand side by side, pad to pad, a small gap between
##   them so each reads on its own. The hands knob is the point between them: the finger drags it left
##   and right and both paws go exactly where the finger is (the knob's line is as long as the paws
##   reach); as they go, the left paw rises and the right one sinks (and back), so they rub up and down
##   against each other, and the cat turns a little with them. A blue double arrow under them shows the
##   way until the first rub;
## - its bag (and baguette), small, stands on the ground behind the spout's posts, a prop
##   (BreadCat.bag_prop);
## - the paws are drawn clean for now (2026-12-01: the 3D soil lumps read as chocolate beans; the dirt
##   comes back as flat smears); the hands card says what is on them;
## - the soap on a wooden dish at the basin's right end (bubbles on it when 비누 is picked), white lather
##   round the paws while washing with soap, small bubbles rising while rubbing;
## - stage 3: the magnifier window over the basin (the germs: small faceless green rods and lilac balls,
##   CleanWaterProps', paler as they go);
## - a crate on the right for the soap box (SoapGame).
## Visual only: no body, nothing the model or the mission reads.
class_name SoapProps
extends RefCounted

const WORLD_CENTER := Vector3(0.4, 0.0, -0.6)
## The basin (its foot's middle), its outer size and its walls' thickness, its water's height: low and
## shallow (2026-12-01: the basin took the lower half of the view; low, it leaves room to bring the
## camera close to the cat).
const BASIN_AT := Vector3(0.0, 0.0, -0.08)
const BASIN := Vector3(2.2, 0.32, 0.5)
const BASIN_WALL := 0.1
const BASIN_WATER_Y := 0.25
const STONE := Color("9aa3b0")
const STONE_TOP := Color("b5bdc8")
const WATER := Color("8fd0f2")
const WOOD := Color("8a5a34")
const WOOD_LIGHT := Color("b07a48")
## The hands knob's line: its middle (between the paws' fronts at rest, in front of the cat's chest over
## the basin's back water) and how far either way the finger takes it (m: as far as the paws reach, so
## the paws stay under the finger).
const UPPER_AT := Vector3(0.0, 0.5, -0.28)
const RUB_HALF := 0.25
## The bread cat: its size out of the bag (all of it alike), where it stands (its feet on its crates
## behind the basin: the crates clear of the basin's back wall, its body above the rim, so it leans over
## the wall without touching it), how far each paw's front is to its side of the knob (m: a paw's half width and
## a little, so the paws touch pad to pad with a gap a finger wide between them on the screen), how far
## the left paw rises and the right one sinks at the knob's ends (m), how much the cat turns with them
## (rad per m) and leans at most (deg).
const CAT_SIZE := 1.4
const CAT_AT := Vector3(0.0, 0.1, -0.73)
const PAW_GAP := 0.078
const PAW_SLIDE := 0.047
const CAT_TURN := 1.5
const CAT_LEAN_MAX := 25.0
## The spout (its pipe's tip, world: beside the cat's head, so the cat is not hidden), the stream from it.
const SPOUT_TIP := Vector3(-0.62, 0.95, -0.12)
const SPOUT_FROM := Vector3(-1.35, 0.95, -0.12)
const STREAM_R := 0.035
## The bag prop (its bottom's middle, world; its size): small, on the ground behind the spout's posts
## (2026-12-01 user: the bag in front drew the eye and hid Dugi).
const BAG_AT := Vector3(-1.05, 0.0, -1.35)
const BAG_SCALE := 0.55
## The soap: its dish at the basin's right end (world), the bar on it.
const DISH_AT := Vector3(0.8, 0.32, 0.08)
const SOAP_BAR := Color("ffb3d6")
const SOAP_EDGE := Color("e07aac")
## The lather: white balls round the paws, how many at most.
const FOAM := 10
const FOAM_COLOR := Color("fbfdff")
## Bubbles rising from the paws while rubbing with soap.
const BUBBLES := 5
const BUBBLE_RISE := 0.7
## The rub arrow (under the paws, in front), its half length.
const ARROW_AT := Vector3(0.0, 0.33, 0.05)
const ARROW_HALF := 0.33
const ARROW := Color("2a3bb0")
## Stage 3: the magnifier window (world; its size is MeltCookProps' lens).
const LENS_AT := Vector3(1.15, 1.1, 0.3)
const LENS_R := 0.62
## The soap box's crate (its foot's middle, behind the basin's right end, and size).
const CRATE_AT := Vector3(0.95, 0.0, -1.0)
const CRATE := Vector3(0.95, 0.7, 0.85)

var cat: CatActor
var cat_stand: CatCrates
var bag: Node3D
## The lather and the bubbles' middle: between the paws.
var lather: Node3D
var foam: Array[MeshInstance3D] = []
var bubbles: Array[MeshInstance3D] = []
var bar_bubbles: Node3D
var arrow: MeshInstance3D
var lens: Node3D
var lens_inside: MeshInstance3D
## What is shown now (tests): the knob's place along its line (m), the dirt left on the paws (0..1),
## what is on them (the model's: not drawn on the paws for now), the lather (0..1), the germs' strength in the window.
var hand_x := 0.0
var shown_left := 1.0
var shown_hand := -1.0
var shown_foam := 0.0
var shown_germs := 1.0
var _rubbing := false
var _soap := false
var _t := 0.0
var _lens_key := -1.0


func build(lab: Node3D) -> void:
	ArtKit.add_world(lab, WORLD_CENTER, null, 0.0)
	var still := ArtKit.instance(_still_mesh())
	still.name = "WashPlace"
	lab.add_child(still)
	cat = CatActor.new(BreadCat.new(false, CAT_SIZE))
	cat.name = "Cat"
	lab.add_child(cat)
	cat_stand = CatCrates.new(cat.look.footprint)
	lab.add_child(cat_stand)
	bag = BreadCat.bag_prop()
	bag.position = BAG_AT
	bag.scale = Vector3.ONE * BAG_SCALE
	lab.add_child(bag)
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
	lens.visible = false
	lab.add_child(lens)
	lens.add_child(ArtKit.instance(MeltCookProps._lens_mesh()))
	lens_inside = ArtKit.instance(ArrayMesh.new())
	lens_inside.name = "LensInside"
	lens_inside.position = Vector3(0.0, 0.0, 0.09)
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
	shown_foam = clampf(0.3 + m.input("scrub") / SoapModel.GERM_S, 0.0, 1.0) if _soap and m.touched() else 0.0
	for i in foam.size():
		foam[i].visible = i < int(round(shown_foam * FOAM))
	lens.visible = kind == SoapModel.GERMS
	_draw_lens(m.input("germs"))


## The cat on its crates behind the basin, its paws' fronts on paw_points(hand_x); the lather on them.
func _pose_cat() -> void:
	cat.grab(CAT_AT, cat_yaw(hand_x), paw_points(hand_x), 0.0, CAT_LEAN_MAX)
	cat.advance(0.0)
	cat_stand.fit(cat, 0.0)
	lather.position = upper_point(hand_x)


func _draw_lens(germs: float) -> void:
	var g := snappedf(germs, 0.05)
	if g == _lens_key:
		return
	_lens_key = g
	shown_germs = g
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
		b.add_rounded_box(Transform3D(Basis(), Vector3(x, SPOUT_TIP.y * 0.5, SPOUT_TIP.z - 0.4)), Vector3(0.08, SPOUT_TIP.y, 0.08), 0.02, 1, WOOD, WOOD_LIGHT)
		b.add_rounded_box(Transform3D(Basis(), Vector3(x, SPOUT_TIP.y, SPOUT_TIP.z - 0.2)), Vector3(0.08, 0.08, 0.4), 0.02, 1, WOOD, WOOD_LIGHT)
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
