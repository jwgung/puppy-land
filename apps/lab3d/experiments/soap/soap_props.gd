## The 비누로 손 씻기 lab's props (#161, 2026-12-01; the approved mockup "퀴리섬 6·7·8번 장면 목업" 6): meshes
## only, posed from the model by SoapLab._redraw(). Not the kitchen (no KitchenSet): the spring village's
## washing place, seen from the front and a little low (ArtKit.add_world):
## - in the middle a stone wash basin with water in it, a wooden spout on the left pouring a thin stream;
## - over the basin a pair of hands: the lower one (palm up, its fingers to the left, its sleeve on the
##   right) stays, the upper one (palm down, its fingers to the right, its sleeve on the left) is what the
##   child rubs left and right with one finger; a faint blue double arrow under them shows the way until
##   the first rub;
## - on the hands what the stage put there: brown soil spots (stage 1), yellow butter smears (stage 2),
##   nothing to see (stage 3: the germs are too small); they shrink and go as the dirt comes off;
## - the soap on a wooden dish at the basin's right end (bubbles on it when 비누 is picked), white lather
##   on the hands while washing with soap, small bubbles rising while rubbing;
## - stage 3: the magnifier window over the hands (the germs: small faceless green rods and lilac balls,
##   CleanWaterProps', paler as they go);
## - the bread cat on the left of the basin, a crate on the right for the soap box (SoapGame).
## Visual only: no body, nothing the model or the mission reads.
class_name SoapProps
extends RefCounted

const WORLD_CENTER := Vector3(0.4, 0.0, -0.6)
## The basin (its foot's middle), its outer size, its water's height.
const BASIN_AT := Vector3(0.0, 0.0, 0.0)
const BASIN := Vector3(3.2, 0.95, 1.3)
const BASIN_WATER_Y := 0.8
const STONE := Color("9aa3b0")
const STONE_TOP := Color("b5bdc8")
const WATER := Color("8fd0f2")
const WOOD := Color("8a5a34")
const WOOD_LIGHT := Color("b07a48")
## The hands: the still lower one's and the rubbed upper one's middle (world, the upper one at the middle
## of its stroke), how far either way the upper one goes (m).
const LOWER_AT := Vector3(0.0, 1.45, 0.25)
const UPPER_AT := Vector3(0.0, 1.66, 0.32)
const RUB_HALF := 0.9
const SKIN := Color("f2c8a0")
const SKIN_TOP := Color("f7d6b4")
const SLEEVE_UP := Color("4d8fe0")
const SLEEVE_LOW := Color("e8577f")
const PALM := Vector3(0.42, 0.12, 0.34)
## What is on the hands: soil, butter.
const SOIL := Color("7a5230")
const BUTTER := Color("ffd84a")
const BUTTER_SHINE := Color("fff3b0")
## Spots on the hands (local to each hand: x along the fingers, z across), their radius at full dirt.
const SPOTS := [Vector3(-0.15, 0.0, -0.12), Vector3(0.12, 0.0, 0.1), Vector3(0.5, 0.0, -0.07), Vector3(0.45, 0.0, 0.2),
	Vector3(-0.05, 0.0, 0.2), Vector3(0.62, 0.0, -0.21), Vector3(0.25, 0.0, -0.2)]
const SPOT_R := 0.1
## The spout (its pipe's tip, world), the stream from it onto the hands.
const SPOUT_TIP := Vector3(-0.75, 2.45, 0.25)
const SPOUT_FROM := Vector3(-2.1, 2.45, 0.25)
const STREAM_R := 0.05
## The soap: its dish at the basin's right end (world), the bar on it.
const DISH_AT := Vector3(1.25, 0.95, 0.38)
const SOAP_BAR := Color("ffb3d6")
const SOAP_EDGE := Color("e07aac")
## The lather: white balls round the upper hand, how many at most.
const FOAM := 10
const FOAM_COLOR := Color("fbfdff")
## Bubbles rising from the hands while rubbing with soap.
const BUBBLES := 5
const BUBBLE_RISE := 1.1
## The rub arrow (under the hands, in front).
const ARROW_AT := Vector3(0.0, 1.12, 0.95)
const ARROW := Color("2a3bb0")
## Stage 3: the magnifier window (world).
const LENS_AT := Vector3(2.4, 3.1, 0.4)
const LENS_R := 0.62
## The bread cat by the basin (its foot), the soap box's crate (its foot's middle and size).
const CAT_AT := Vector3(-2.95, 0.0, 0.55)
const CRATE_AT := Vector3(2.75, 0.0, -0.35)
const CRATE := Vector3(0.95, 0.7, 0.85)

var cat: CatActor
var upper: Node3D
var lower: Node3D
var upper_spots: MeshInstance3D
var lower_spots: MeshInstance3D
var foam: Array[MeshInstance3D] = []
var bubbles: Array[MeshInstance3D] = []
var bar_bubbles: Node3D
var arrow: MeshInstance3D
var lens: Node3D
var lens_inside: MeshInstance3D
## What is shown now (tests): the upper hand's place along its stroke (m), the dirt left on the hands
## (0..1), what is on them, the lather (0..1), the germs' strength in the window.
var hand_x := 0.0
var shown_left := 1.0
var shown_hand := -1.0
var shown_foam := 0.0
var shown_germs := 1.0
var _rubbing := false
var _soap := false
var _t := 0.0
var _spots_key := []
var _lens_key := -1.0


func build(lab: Node3D) -> void:
	ArtKit.add_world(lab, WORLD_CENTER, null, 0.0)
	var still := ArtKit.instance(_still_mesh())
	still.name = "WashPlace"
	lab.add_child(still)
	lower = Node3D.new()
	lower.name = "LowerHand"
	lower.position = LOWER_AT
	lower.rotation.y = PI
	lab.add_child(lower)
	lower.add_child(ArtKit.instance(_hand_mesh(SLEEVE_LOW)))
	lower_spots = ArtKit.instance(ArrayMesh.new())
	lower_spots.name = "Spots"
	lower.add_child(lower_spots)
	upper = Node3D.new()
	upper.name = "UpperHand"
	upper.position = UPPER_AT
	lab.add_child(upper)
	upper.add_child(ArtKit.instance(_hand_mesh(SLEEVE_UP)))
	upper_spots = ArtKit.instance(ArrayMesh.new())
	upper_spots.name = "Spots"
	upper.add_child(upper_spots)
	var foam_mesh := _ball_mesh(1.0, FOAM_COLOR)
	for i in FOAM:
		var ball := ArtKit.instance(foam_mesh)
		ball.name = "Foam%d" % i
		var a := TAU * i / FOAM
		ball.position = Vector3(cos(a) * 0.45 + 0.15, PALM.y * 0.8 + 0.04 * (i % 3), sin(a) * 0.3)
		ball.scale = Vector3.ONE * (0.09 + 0.03 * (i % 3))
		ball.visible = false
		upper.add_child(ball)
		foam.append(ball)
	for i in BUBBLES:
		var bubble := ArtKit.instance(_bubble_mesh(0.06 + 0.02 * (i % 2)))
		bubble.name = "Bubble%d" % i
		bubble.visible = false
		lab.add_child(bubble)
		bubbles.append(bubble)
	bar_bubbles = Node3D.new()
	bar_bubbles.name = "BarBubbles"
	bar_bubbles.visible = false
	lab.add_child(bar_bubbles)
	for k in 3:
		var b := ArtKit.instance(_bubble_mesh(0.07 + 0.03 * k))
		b.position = DISH_AT + Vector3(-0.15 + 0.15 * k, 0.32 + 0.12 * (k % 2), 0.0)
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
	cat.stand(CAT_AT)
	cat.advance(0.0)


# --- where things are -----------------------------------------------------------------------------

## The upper hand's middle with it `x` m along its stroke (world).
static func upper_point(x: float) -> Vector3:
	return UPPER_AT + Vector3(clampf(x, -RUB_HALF, RUB_HALF), 0.0, 0.0)


# --- posing ---------------------------------------------------------------------------------------

## Poses everything for the model now and the upper hand at `x` (m along its stroke); `show_arrow`: the
## rub arrow (before the first rub).
func show(m: SoapModel, x: float, show_arrow: bool) -> void:
	hand_x = clampf(x, -RUB_HALF, RUB_HALF)
	upper.position = upper_point(hand_x)
	_rubbing = m.rubbing()
	_soap = m.soap()
	arrow.visible = show_arrow
	bar_bubbles.visible = _soap
	var kind := m.hand()
	shown_hand = kind
	shown_left = m.left()
	_draw_spots(kind, shown_left)
	shown_foam = clampf(0.3 + m.input("scrub") / SoapModel.GERM_S, 0.0, 1.0) if _soap and m.touched() else 0.0
	for i in foam.size():
		foam[i].visible = i < int(round(shown_foam * FOAM))
	lens.visible = kind == SoapModel.GERMS
	_draw_lens(m.input("germs"))


func _draw_spots(kind: float, share: float) -> void:
	var key := [kind, snappedf(share, 0.05)]
	if key == _spots_key:
		return
	_spots_key = key
	upper_spots.mesh = _spots_mesh(kind, share, 0.0)
	lower_spots.mesh = _spots_mesh(kind, share, 3.0)


func _draw_lens(germs: float) -> void:
	var g := snappedf(germs, 0.05)
	if g == _lens_key:
		return
	_lens_key = g
	shown_germs = g
	lens_inside.mesh = CleanWaterProps._germs_mesh(g)


## Moves what moves (`delta` s): the bubbles rising while the hands are rubbed with soap.
func advance(delta: float) -> void:
	_t += delta
	var on := _rubbing and _soap
	for i in bubbles.size():
		bubbles[i].visible = on
		if on:
			var f := fposmod(_t * 0.8 + i / float(BUBBLES), 1.0)
			bubbles[i].position = upper.position + Vector3((i - 2) * 0.22 + 0.08 * sin(_t * 2.0 + i), 0.2 + f * BUBBLE_RISE, 0.15)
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
	b.add_rounded_box(Transform3D(Basis(), BASIN_AT + Vector3(0.0, 0.25, 0.0)), Vector3(BASIN.x, 0.5, BASIN.z), 0.04, 1, STONE, STONE_TOP)
	for side: float in [-1.0, 1.0]:
		b.add_rounded_box(Transform3D(Basis(), mid + Vector3(side * (BASIN.x - 0.16) * 0.5, 0.0, 0.0)), Vector3(0.16, BASIN.y, BASIN.z), 0.03, 1, STONE, STONE_TOP)
		b.add_rounded_box(Transform3D(Basis(), mid + Vector3(0.0, 0.0, side * (BASIN.z - 0.16) * 0.5)), Vector3(BASIN.x, BASIN.y, 0.16), 0.03, 1, STONE, STONE_TOP)
	b.ao_min = 1.0
	b.add_rounded_box(Transform3D(Basis(), Vector3(0.0, BASIN_WATER_Y, 0.0)), Vector3(BASIN.x - 0.3, 0.02, BASIN.z - 0.3), 0.0, 1, WATER, WATER.lightened(0.15))
	# The spout: a wooden pipe on two posts, the stream down onto the hands.
	var along := SPOUT_TIP - SPOUT_FROM
	# (A cylinder grows along its +y; turned a quarter about +z it grows along -x: from the tip back.)
	b.add_cylinder(Transform3D(Basis(Vector3.BACK, PI * 0.5), SPOUT_TIP), 0.1, 0.1, along.length(), 10, WOOD, true, WOOD_LIGHT)
	# Its posts stand behind the hands' way (the upper hand's sleeve passes in front of them).
	for x: float in [SPOUT_FROM.x + 0.1, SPOUT_FROM.x + 0.7]:
		b.add_rounded_box(Transform3D(Basis(), Vector3(x, SPOUT_TIP.y * 0.5, SPOUT_TIP.z - 0.5)), Vector3(0.1, SPOUT_TIP.y, 0.1), 0.02, 1, WOOD, WOOD_LIGHT)
		b.add_rounded_box(Transform3D(Basis(), Vector3(x, SPOUT_TIP.y, SPOUT_TIP.z - 0.25)), Vector3(0.1, 0.1, 0.5), 0.02, 1, WOOD, WOOD_LIGHT)
	var fall := UPPER_AT.y + 0.12
	b.add_cylinder(Transform3D(Basis(), Vector3(SPOUT_TIP.x + 0.08, fall, SPOUT_TIP.z)), STREAM_R, STREAM_R * 1.3, SPOUT_TIP.y - fall, 8, WATER.lightened(0.2), false)
	# The soap dish and the bar.
	b.add_cylinder(Transform3D(Basis(), DISH_AT), 0.32, 0.36, 0.06, 14, WOOD, true, WOOD_LIGHT)
	b.add_rounded_box(Transform3D(Basis(), DISH_AT + Vector3(0.0, 0.15, 0.0)), Vector3(0.44, 0.18, 0.28), 0.07, 2, SOAP_BAR.darkened(0.08), SOAP_BAR)
	# The crate the soap box stands on.
	b.add_rounded_box(Transform3D(Basis(), CRATE_AT + Vector3(0.0, CRATE.y * 0.5, 0.0)), CRATE, 0.03, 1, WOOD, WOOD_LIGHT)
	for y: float in [0.22, 0.48]:
		b.add_rounded_box(Transform3D(Basis(), CRATE_AT + Vector3(0.0, y, CRATE.z * 0.5 + 0.01)), Vector3(CRATE.x - 0.06, 0.06, 0.02), 0.01, 1, WOOD.darkened(0.15))
	return b.commit()


## A hand (local: its palm at the origin, the fingers along +x, the thumb towards +z, the sleeve along -x).
static func _hand_mesh(sleeve: Color) -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.9
	b.ao_height = PALM.y * 2.0
	b.add_sphere(Transform3D(Basis.from_scale(PALM), Vector3.ZERO), 1.0, 4, 12, SKIN)
	b.ao_min = 1.0
	for k in 4:
		var z := -0.2 + k * 0.133
		var length := 0.36 if k == 0 else (0.44 if k == 2 else 0.4)
		b.add_rounded_box(Transform3D(Basis(), Vector3(PALM.x * 0.75 + length * 0.5, 0.0, z)), Vector3(length, 0.1, 0.11), 0.045, 2, SKIN, SKIN_TOP)
	b.add_rounded_box(Transform3D(Basis(Vector3.UP, deg_to_rad(-40.0)), Vector3(0.12, 0.0, PALM.z + 0.06)), Vector3(0.3, 0.1, 0.12), 0.045, 2, SKIN, SKIN_TOP)
	# The wrist and the sleeve.
	b.add_cylinder(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-PALM.x - 0.05, 0.0, 0.0)), 0.16, 0.16, 0.2, 12, SKIN, true, SKIN_TOP)
	b.add_cylinder(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-PALM.x - 0.2, 0.0, 0.0)), 0.21, 0.23, 0.75, 12, sleeve, true, sleeve.lightened(0.15))
	return b.commit()


## The dirt on a hand (local to it) at share `share` (1 all .. 0 gone): soil spots or butter smears, the
## smaller and the fewer the less is left; `turn` shifts which spots a hand has (the two hands differ).
static func _spots_mesh(kind: float, share: float, turn: float) -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	if share <= 0.0 or kind == SoapModel.GERMS:
		ArtKit.flat_disc(b, Vector3(0.0, -1.0, 0.0), 0.001, SKIN, 3)
		return b.commit()
	var n := SPOTS.size()
	for i in n:
		# Spot i stays while more than its share of the dirt is left (the last ones go last).
		if share <= float(i) / n * 0.9:
			continue
		var at: Vector3 = SPOTS[(i + int(turn)) % n]
		var r := SPOT_R * (0.5 + 0.5 * sqrt(share)) * (0.8 + 0.1 * (i % 3))
		var top := Vector3(at.x, PALM.y * 0.82 if at.x < PALM.x * 0.8 else 0.055, at.z)
		if kind == SoapModel.BUTTER:
			b.add_sphere(Transform3D(Basis.from_scale(Vector3(r * 1.5, r * 0.45, r)), top), 1.0, 3, 10, BUTTER)
			b.add_sphere(Transform3D(Basis.from_scale(Vector3(r * 0.5, r * 0.2, r * 0.35)), top + Vector3(-r * 0.3, r * 0.3, -r * 0.2)), 1.0, 2, 6, BUTTER_SHINE)
		else:
			b.add_sphere(Transform3D(Basis.from_scale(Vector3(r, r * 0.35, r * 0.85)), top), 1.0, 3, 8, SOIL)
	return b.commit()


## The double arrow under the hands: left and right.
static func _arrow_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.add_rounded_box(Transform3D(Basis(), ARROW_AT), Vector3(RUB_HALF * 2.0 - 0.3, 0.06, 0.04), 0.02, 1, ARROW)
	for side: float in [-1.0, 1.0]:
		var tip := ARROW_AT + Vector3(side * RUB_HALF, 0.0, 0.0)
		var back := tip - Vector3(side * 0.24, 0.0, 0.0)
		b.add_triangle([tip, back + Vector3(0.0, 0.15, 0.0), back + Vector3(0.0, -0.15, 0.0)], [ARROW, ARROW, ARROW], Vector3.BACK)
		b.add_triangle([tip, back + Vector3(0.0, -0.15, 0.0), back + Vector3(0.0, 0.15, 0.0)], [ARROW, ARROW, ARROW], Vector3.FORWARD)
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
