## The 비누로 손 씻기 lab's props (#161, 2026-12-01; the approved mockup "퀴리섬 6·7·8번 장면 목업" 6): meshes
## only, posed from the model by SoapLab._redraw(). Not the kitchen (no KitchenSet): the spring village's
## washing place, seen from the front and a little low (ArtKit.add_world):
## - in the middle a stone wash basin with water in it, a wooden spout on the left pouring a thin stream;
## - over the basin a pair of front paws, 야옹이's (the curie island's keeper, #156; the app's cast are all
##   animals, 2026-12-01 user: "손을 왜 사람손으로 했어"): round white fur paws with pink pads and toe
##   beans, a brown outline, in pink sleeves. The lower one (pads up, tipped a little to the camera, its
##   toes to the left, its sleeve on the right) stays, the upper one (pads down on it, its toes to the
##   right, its sleeve on the left) is what the child rubs left and right with one finger; a faint blue
##   double arrow under them shows the way until the first rub;
## - on the paws what the stage put there: dark brown soil clumps on the fur (stage 1), a shiny yellow
##   butter layer (stage 2), nothing to see (stage 3: the germs are too small); they shrink and go as the
##   dirt comes off;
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
## A paw (local: x along the toes, z across, y up; art_src/characters/yaongi.py's palette): the paw's
## round body (its middle, its radii), the four toes along its front (their middle's x, their radius),
## the furry wrist behind it, the sleeve's turned-back cuff and the sleeve (middle, radii).
const PAW_X := 0.08
const PAW := Vector3(0.34, 0.13, 0.27)
const TOE_X := 0.36
const TOE_R := 0.095
const WRIST := [Vector3(-0.32, 0.0, 0.0), Vector3(0.28, 0.125, 0.2)]
const CUFF := [Vector3(-0.52, 0.0, 0.0), Vector3(0.08, 0.18, 0.24)]
const SLEEVE_AT := [Vector3(-0.88, 0.0, 0.0), Vector3(0.4, 0.165, 0.215)]
## The lower paw tipped towards the camera (rad) so its pads show.
const LOWER_TIP := 0.2
const FUR := Color("f7f4ee")
const FUR_SHADE := Color("e6e0d6")
const PAD := Color("ff8fa3")
const SLEEVE := Color("ffb3ae")
const SLEEVE_CUFF := Color("ffc9c4")
## The outline hull's growth (m) round the fur and the sleeve (StarArt.outline_material: ArtPalette.OUTLINE).
const OUTLINE_W := 0.018
## What is on the paws: soil (dark clumps on a brownish smudge of the fur), butter (a layer and its shine).
const SOIL := Color("5e3d22")
const SOIL_DARK := Color("432a16")
const SOIL_SMUDGE := Color("c9b397")
const BUTTER := Color("ffd84a")
const BUTTER_SHINE := Color("fff3b0")
## Spots on the paws (local to each paw: x along the toes, z across), their radius at full dirt.
const SPOTS := [Vector3(-0.2, 0.0, -0.1), Vector3(0.05, 0.0, 0.1), Vector3(0.28, 0.0, -0.06), Vector3(0.22, 0.0, 0.17),
	Vector3(-0.05, 0.0, -0.16), Vector3(0.36, 0.0, 0.12), Vector3(-0.38, 0.0, 0.08)]
const SPOT_R := 0.09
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
	lower.rotation = Vector3(-LOWER_TIP, PI, 0.0)   # (YXZ: tipped, then turned: its top leans to +z)
	lab.add_child(lower)
	_add_paw(lower, true)
	lower_spots = ArtKit.instance(ArrayMesh.new())
	lower_spots.name = "Spots"
	lower.add_child(lower_spots)
	upper = Node3D.new()
	upper.name = "UpperHand"
	upper.position = UPPER_AT
	lab.add_child(upper)
	_add_paw(upper, false)
	upper_spots = ArtKit.instance(ArrayMesh.new())
	upper_spots.name = "Spots"
	upper.add_child(upper_spots)
	var foam_mesh := _ball_mesh(1.0, FOAM_COLOR)
	for i in FOAM:
		var ball := ArtKit.instance(foam_mesh)
		ball.name = "Foam%d" % i
		var a := TAU * i / FOAM
		ball.position = Vector3(cos(a) * 0.45 + 0.1, PAW.y * 0.8 + 0.04 * (i % 3), sin(a) * 0.3)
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


## Adds a paw's drawn nodes under `hand` (its paw at the origin): the paw and the sleeve ("Paw") and its
## brown outline hull ("Outline"); `pads_up`: the pads on its top (the lower paw) or under it (the upper).
static func _add_paw(hand: Node3D, pads_up: bool) -> void:
	var paw := ArtKit.instance(_paw_mesh(pads_up, 0.0))
	paw.name = "Paw"
	hand.add_child(paw)
	var outline := ArtKit.instance(_paw_mesh(pads_up, OUTLINE_W), StarArt.outline_material())
	outline.name = "Outline"
	hand.add_child(outline)


## The four toes' middles (local), the outer two set a little back.
static func _toes() -> Array[Vector3]:
	var toes: Array[Vector3] = []
	for z: float in [-0.18, -0.06, 0.06, 0.18]:
		toes.append(Vector3(TOE_X - 0.05 * pow(z / 0.18, 2.0), 0.015, z))
	return toes


## A front paw in its sleeve (local: the paw's middle at the origin, the toes along +x, the sleeve along
## -x), smooth and round: the white fur paw with four toes, the furry wrist, the sleeve's cuff and the
## sleeve; the pink pad and toe beans on its top (`pads_up`) or under it. `grow` > 0: the outline hull
## instead (the same fur and sleeve, every radius `grow` bigger, no pads).
static func _paw_mesh(pads_up: bool, grow: float) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 0.9
	b.ao_height = PAW.y * 2.0
	var g := Vector3.ONE * grow
	b.add_sphere(Transform3D(Basis.from_scale(PAW + g), Vector3(PAW_X, 0.0, 0.0)), 1.0, 8, 16, FUR)
	for toe in _toes():
		b.add_sphere(Transform3D(Basis.from_scale(Vector3(TOE_R, TOE_R * 0.85, TOE_R) + g), toe), 1.0, 5, 10, FUR)
	b.add_sphere(Transform3D(Basis.from_scale(WRIST[1] + g), WRIST[0]), 1.0, 6, 14, FUR_SHADE.lerp(FUR, 0.5))
	b.add_sphere(Transform3D(Basis.from_scale(CUFF[1] + g), CUFF[0]), 1.0, 6, 14, SLEEVE_CUFF)
	b.add_sphere(Transform3D(Basis.from_scale(SLEEVE_AT[1] + g), SLEEVE_AT[0]), 1.0, 7, 14, SLEEVE)
	if grow > 0.0:
		return b.commit()
	# The pads: a wide main pad with two lobes behind it, a bean on each toe, a little raised.
	b.ao_min = 1.0
	var s := 1.0 if pads_up else -1.0
	var main := Vector3(PAW_X - 0.02, 0.0, 0.0)
	b.add_sphere(Transform3D(Basis.from_scale(Vector3(0.11, 0.04, 0.14)), main + Vector3(0.0, s * (_paw_height(main.x, 0.0) - 0.014), 0.0)), 1.0, 4, 12, PAD)
	for z: float in [-0.065, 0.065]:
		var lobe := Vector3(PAW_X - 0.12, 0.0, z)
		b.add_sphere(Transform3D(Basis.from_scale(Vector3(0.06, 0.035, 0.06)), lobe + Vector3(0.0, s * (_paw_height(lobe.x, z) - 0.012), 0.0)), 1.0, 3, 10, PAD)
	for toe in _toes():
		b.add_sphere(Transform3D(Basis.from_scale(Vector3(0.045, 0.028, 0.04)), toe + Vector3(0.015, s * (TOE_R * 0.85 - 0.012), 0.0)), 1.0, 3, 10, PAD)
	return b.commit()


## How high the paw's round body is over its middle at (x, z) (local, 0 off it).
static func _paw_height(x: float, z: float) -> float:
	var t := 1.0 - pow((x - PAW_X) / PAW.x, 2.0) - pow(z / PAW.z, 2.0)
	return PAW.y * sqrt(t) if t > 0.0 else 0.0


## The point on the paw's top over (x, z) (local) and the fur's normal there: the highest of its body,
## its toes and its wrist ([point, normal]; the plane y = 0 off them).
static func _top(x: float, z: float) -> Array:
	var best := [Vector3(x, 0.0, z), Vector3.UP]
	var shapes: Array = [[Vector3(PAW_X, 0.0, 0.0), PAW], WRIST]
	for toe in _toes():
		shapes.append([toe, Vector3(TOE_R, TOE_R * 0.85, TOE_R)])
	for shape: Array in shapes:
		var c: Vector3 = shape[0]
		var r: Vector3 = shape[1]
		var t := 1.0 - pow((x - c.x) / r.x, 2.0) - pow((z - c.z) / r.z, 2.0)
		if t <= 0.0:
			continue
		var p := Vector3(x, c.y + r.y * sqrt(t), z)
		if p.y > (best[0] as Vector3).y:
			var d := p - c
			best = [p, Vector3(d.x / (r.x * r.x), d.y / (r.y * r.y), d.z / (r.z * r.z)).normalized()]
	return best


## A small blob lying on the paw's top at (x, z) (local): radii `r` (x along `turn`, y along the fur's
## normal), its middle `lift` of its height above the fur.
static func _blob(b: ArtMeshBuilder, x: float, z: float, r: Vector3, turn: float, lift: float, color: Color) -> void:
	var top: Array = _top(x, z)
	var n: Vector3 = top[1]
	var along := Vector3(cos(turn), 0.0, sin(turn))
	along = (along - n * along.dot(n)).normalized()
	var across := along.cross(n)
	b.add_sphere(Transform3D(Basis(along * r.x, n * r.y, across * r.z), (top[0] as Vector3) + n * r.y * lift), 1.0, 3, 9, color)


## The dirt on a paw (local to it) at share `share` (1 all .. 0 gone): soil clumps or a butter layer,
## the smaller and the fewer the less is left; `turn` shifts which spots a paw has (the two paws differ).
## Soil: on a brownish smudge of the fur, two to four uneven dark clumps (no round chips); butter: wide
## flat yellow smears that run together, each with a pale shine.
static func _spots_mesh(kind: float, share: float, turn: float) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	if share <= 0.0 or kind == SoapModel.GERMS:
		ArtKit.flat_disc(b, Vector3(0.0, -1.0, 0.0), 0.001, FUR, 3)
		return b.commit()
	var n := SPOTS.size()
	for i in n:
		# Spot i stays while more than its share of the dirt is left (the last ones go last).
		if share <= float(i) / n * 0.9:
			continue
		var at: Vector3 = SPOTS[(i + int(turn)) % n]
		var r := SPOT_R * (0.5 + 0.5 * sqrt(share)) * (0.8 + 0.1 * (i % 3))
		var a := (i + turn) * 2.39996
		if kind == SoapModel.BUTTER:
			_blob(b, at.x, at.z, Vector3(r * 1.9, 0.02, r * 1.3), a, 0.2, BUTTER)
			_blob(b, at.x + cos(a + 0.6) * r * 0.4, at.z + sin(a + 0.6) * r * 0.4, Vector3(r * 0.8, 0.012, r * 0.2), a, 1.6, BUTTER_SHINE)
			continue
		_blob(b, at.x, at.z, Vector3(r * 1.35, 0.01, r), a, 0.0, SOIL_SMUDGE)
		for k in 3 + i % 2:
			var d := 0.0 if k == 0 else r * 0.5 * (0.8 + 0.2 * k)
			var ak := a + k * 2.1
			var rk: float = r * [0.62, 0.42, 0.34, 0.28][k]
			_blob(b, at.x + cos(ak) * d, at.z + sin(ak) * d, Vector3(rk * (1.3 - 0.15 * k), rk * 0.4, rk * 0.8), ak + 0.7 * k, 0.15,
				SOIL if k % 2 == 0 else SOIL_DARK)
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
