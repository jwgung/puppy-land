## The 비누로 손 씻기 lab's props (#161, 2026-12-01; the approved mockup "퀴리섬 6·7·8번 장면 목업" 6): meshes
## only, posed from the model by SoapLab._redraw(). Not the kitchen (no KitchenSet): the spring village's
## washing place, seen from the front and a little from above, close (ArtKit.add_world):
## - in the middle a low stone wash basin with water in it, a wooden spout on the left pouring a thin
##   stream into it;
## - over the water one big cat front paw: the bread cat's own (2026-12-01 user: a paw drawn here,
##   orange toes and pink pads, "원래 저렇게 안 생겼잖아"; procedural paws and pairs of paws all looked
##   wrong): its right arm mesh (bread_cat.glb's ArmR, what the hand guide's picture shows) cut from
##   PAW_CUT along it, the cream round paw with its three painted toe lines and a stump of orange arm, in
##   the cat's storybook material (its atlas, the brown outline), PAW_SCALE times as big. It is raised,
##   its tip up and leaning back PAW_LEAN so the paw's top (the cream, the toe lines) faces the camera; the
##   arm stump goes down into the water. The paw IS the hands knob: the finger drags it left and right
##   and it goes exactly where the finger is (RUB_HALF either way), rolling up to PAW_ROLL the way it
##   goes, as if rubbing. A blue double arrow in front of it shows the way until the first rub;
## - on the paw's cream what the stage put there: a few big soft blotches lying on it (SMEAR_LIFT over
##   it: no lumps; their rims fade into the cream), middle brown soil with two or three tiny specks
##   (stage 1) or pale shiny yellow butter (stage 2), nothing to see (stage 3: the germs are too small);
##   they get fewer, smaller and paler as the dirt comes off;
## - the soap on a wooden dish at the basin's right end (bubbles on it when 비누 is picked), white lather
##   round the paw while washing with soap (more the longer it is rubbed), small bubbles rising round it
##   while rubbing;
## - stage 3: the magnifier window (the germs: small faceless green rods and lilac balls,
##   CleanWaterProps', paler as they go);
## - the bread cat in its bag, small (CAT_SCALE), in front of the basin's right end, watching the paw (CatActor, as in every
##   lab); a crate behind the basin's right end for the soap box (SoapGame).
## Visual only: no body, nothing the model or the mission reads.
class_name SoapProps
extends RefCounted

const WORLD_CENTER := Vector3(0.4, 0.0, -0.6)
## The basin (its foot's middle), its outer size and its walls' thickness, its water's height: low (the
## camera looks down into it, the paw floats over its water).
const BASIN_AT := Vector3(0.0, 0.0, -0.08)
const BASIN := Vector3(2.2, 0.32, 1.3)
const BASIN_WALL := 0.1
const BASIN_WATER_Y := 0.25
const STONE := Color("9aa3b0")
const STONE_TOP := Color("b5bdc8")
const WATER := Color("8fd0f2")
const WOOD := Color("8a5a34")
const WOOD_LIGHT := Color("b07a48")
## The hands knob's line: its middle (the paw's middle at rest, over the basin's water) and how far either
## way the finger takes it (m: the paw goes as far, under the finger).
const UPPER_AT := Vector3(0.0, 0.85, -0.12)
const RUB_HALF := 0.25
## The paw: the arm mesh's model space (m; +z along the arm to the paw's tip, +y the paw's top with its
## toe lines, the shoulder at the origin; BreadCat's glb) cut at PAW_CUT along the arm (the paw from
## about z 0.17 to 0.29, 0.15 wide; the stump of arm before it), its round end's middle PAW_MID, made
## PAW_SCALE times as big (the paw about 0.63 m wide: over a quarter of the basin's 2.2 m).
const PAW_CUT := 0.06
const PAW_MID := Vector3(0.003, 0.1, 0.235)
const PAW_SCALE := 4.2
## The paw's pose: raised (the arm along +y, its top to the camera, +z), leaning back PAW_LEAN (rad: its
## top turns up to face the front camera that looks down 15 deg; the stump goes down and a little
## forward into the water), and how far it rolls at the knob's ends (rad, the way it goes).
const PAW_LEAN := deg_to_rad(25.0)
const PAW_ROLL := deg_to_rad(8.0)
## The smears (2026-12-01 user: round dark dots read as a chocolate-chip cookie): a few big blotches,
## long and soft, each fading at its edge into the paw's cream, and two or three tiny specks; soil a
## middle brown (not black), butter a pale yellow with a paler shine; paler towards the cream as the
## dirt goes.
const SOIL := Color("7a5530")
const SOIL_EDGE_SHARE := 0.45
const BUTTER := Color("ffe680")
const BUTTER_SHINE := Color("fffbe0")
const CREAM := Color("fff3dc")
## The blotches ([where on the paw: the direction from its middle, (x, z) with y 1, model space: its top,
## from the wrist (-z) to the tip (+z); their long radius at full dirt (model space: times PAW_SCALE in
## the world, 0.13 .. 0.16 m), how long they are (short radius / long), their turn (rad)]): over the
## paw's top, its left side, towards its tip on the right and on the left; the specks ([where, radius]).
const BLOTCHES := [[Vector2(0.05, 0.25), 0.038, 0.55, 0.5], [Vector2(-0.55, -0.1), 0.034, 0.5, 1.9],
	[Vector2(0.5, 0.45), 0.032, 0.55, 1.2], [Vector2(-0.25, 0.8), 0.03, 0.6, 0.2]]
const SPECKS := [[Vector2(0.6, -0.15), 0.005], [Vector2(-0.6, 0.45), 0.004], [Vector2(0.15, 0.95), 0.0045]]
## How far the smears lie over the paw (m, world).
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
const ARROW_AT := Vector3(0.0, 0.4, 0.52)
const ARROW_HALF := 0.33
const ARROW := Color("2a3bb0")
## Stage 3: the magnifier window (world; its size is MeltCookProps' lens).
const LENS_AT := Vector3(1.5, 1.0, 0.45)
const LENS_R := 0.62
## The bread cat in its bag (its foot, world) and its size here (2026-12-01 user: full size in front it
## was too big and hid Dugi): small, in front of the basin's right end, watching.
const CAT_AT := Vector3(1.1, 0.0, 0.9)
const CAT_SCALE := 0.5
## The soap box's crate (its foot's middle, behind the basin's right end, and size).
const CRATE_AT := Vector3(0.95, 0.0, -1.2)
const CRATE := Vector3(0.95, 0.7, 0.85)

var cat: CatActor
## The paw (its node at the knob, rolled; its child Model holds the paw mesh and its smears in the arm's
## model space, posed PAW_POSE) and its smears.
var paw: Node3D
var smears: MeshInstance3D
## The paw pieces' triangles (model space), for laying the smears on its fur.
static var _tris := PackedVector3Array()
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
	var model := Node3D.new()
	model.name = "Model"
	model.transform = model_transform()
	paw.add_child(model)
	model.add_child(paw_mesh())
	smears = ArtKit.instance(ArrayMesh.new())
	smears.name = "Smears"
	model.add_child(smears)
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
	cat.scale = Vector3.ONE * CAT_SCALE
	cat.look_target = paw
	cat.stand(CAT_AT)
	cat.advance(0.0)
	_pose_paw()


# --- where things are -----------------------------------------------------------------------------

## The hands knob with it `x` m along its line (world): the paw's middle, under the finger.
static func upper_point(x: float) -> Vector3:
	return UPPER_AT + Vector3(clampf(x, -RUB_HALF, RUB_HALF), 0.0, 0.0)


## The paw's pose with the knob `x` m along its line (world): at the knob, rolled the way it goes (to
## the right: its top to the right, up to PAW_ROLL).
static func paw_transform(x: float) -> Transform3D:
	var s := clampf(x, -RUB_HALF, RUB_HALF)
	return Transform3D(Basis(Vector3.BACK, -s / RUB_HALF * PAW_ROLL), upper_point(s))


## The arm's model space -> the paw node's (unscaled turn): raised (model +z along world +y), its top
## (model +y) to the camera (+z), leaning back PAW_LEAN.
static func paw_pose() -> Basis:
	return Basis(Vector3.RIGHT, -PAW_LEAN) * Basis(Vector3(-1.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0), Vector3(0.0, 1.0, 0.0))


## The Model node's transform under the paw node: posed and PAW_SCALE big, the paw's middle at the
## paw node's origin.
static func model_transform() -> Transform3D:
	var basis := paw_pose().scaled(Vector3.ONE * PAW_SCALE)
	return Transform3D(basis, -(basis * PAW_MID))


## The paw's outermost points with the knob at `x` (world): its sides, its tip, its top's middle.
static func paw_points(x: float) -> Array[Vector3]:
	var xf := paw_transform(x) * model_transform()
	var out: Array[Vector3] = []
	for d: Vector3 in [Vector3(1.0, 0.0, 0.0), Vector3(-1.0, 0.0, 0.0), Vector3(0.0, 0.3, 1.0), Vector3(0.0, 1.0, 0.0)]:
		out.append(xf * (surface(d)[0] as Vector3))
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

## The paw (model space, unposed): the bread cat's right arm mesh from PAW_CUT along it (the paw and a
## stump of arm), in the cat's storybook material (its atlas, the brown outline).
static func paw_mesh() -> MeshInstance3D:
	var model: Node3D = BreadCat.SCENE.instantiate()
	var body := model.get_node("BreadCat/Body") as MeshInstance3D
	var mi := MeshInstance3D.new()
	mi.name = "Paw"
	mi.mesh = _cut((body.get_node("ArmR") as MeshInstance3D).mesh)
	mi.material_override = ArtKit.toon_material((body.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.free()
	return mi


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


## The paw's triangles (model space), read once from the model.
static func triangles() -> PackedVector3Array:
	if _tris.is_empty():
		var mi := paw_mesh()
		_tris = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		mi.free()
	return _tris


## Where a ray from the paw's middle along `dir` leaves its fur, and the fur's outward normal there
## ([point, normal], model space; the ray's farthest crossing).
static func surface(dir: Vector3) -> Array:
	var d := dir.normalized()
	var tris := triangles()
	var best := -1.0
	var normal := d
	for t in range(0, tris.size(), 3):
		var hit: Variant = Geometry3D.segment_intersects_triangle(PAW_MID, PAW_MID + d, tris[t], tris[t + 1], tris[t + 2])
		if hit == null:
			continue
		var k := (hit as Vector3).distance_to(PAW_MID)
		if k > best:
			best = k
			var face := (tris[t + 1] - tris[t]).cross(tris[t + 2] - tris[t]).normalized()
			normal = face if face.dot(d) > 0.0 else -face
	if best < 0.0:
		return [PAW_MID + d * 0.06, d]
	return [PAW_MID + d * best, normal]


## The point on the paw's fur along `dir` from its middle, `lift` (model space) out along the ray.
static func _on_fur(dir: Vector3, lift: float) -> Vector3:
	var p: Vector3 = surface(dir)[0]
	return p + (p - PAW_MID).normalized() * lift


## A thin soft blotch lying on the paw's fur round where `at` points (model space: the direction (at.x, 1,
## at.y) from its middle, over its top): an oval of long radius `radius`, its short radius `long_k` of it,
## turned `turn`, its edge gently wavy (no points); its inner part (to SOIL_EDGE_SHARE of the way out)
## `color`, its rim fading into the paw's cream; every corner on the fur, `lift` (model space) over it.
static func _blotch(b: ArtMeshBuilder, at: Vector2, radius: float, long_k: float, turn: float, seed_k: int, color: Color, lift: float) -> void:
	var points := 16
	var hit: Array = surface(Vector3(at.x, 1.0, at.y))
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
		inner.append(_on_fur(centre + off * SOIL_EDGE_SHARE - PAW_MID, lift))
		outer.append(_on_fur(centre + off - PAW_MID, lift))
	var c := _on_fur(centre - PAW_MID, lift)
	var rim := CREAM
	for k in points:
		var k2 := (k + 1) % points
		b.add_triangle([c, inner[k], inner[k2]], [color, color, color], n)
		b.add_triangle([inner[k], outer[k], outer[k2]], [color, rim, rim], n)
		b.add_triangle([inner[k], outer[k2], inner[k2]], [color, rim, color], n)


## The smears (model space) at share `share` (1 all .. 0 gone) of `kind`: soil, a few soft middle-brown
## blotches and tiny specks, or butter, soft pale yellow blotches with a paler shine in each; the fewer,
## smaller and paler (towards the cream) the less is left; nothing for the germs (too small to see) or a
## clean paw.
static func smears_mesh(kind: float, share: float) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	if share <= 0.0 or kind == SoapModel.GERMS:
		ArtKit.flat_disc(b, PAW_MID, 0.0005, CREAM, 3)
		return b.commit()
	var lift := SMEAR_LIFT / PAW_SCALE
	var fade := 0.6 * (1.0 - share)
	var size := 0.5 + 0.5 * sqrt(share)
	var n := BLOTCHES.size()
	for i in n:
		# Blotch i stays while more than its share of the dirt is left (the first ones go last).
		if share <= float(i) / n * 0.9:
			continue
		var blotch: Array = BLOTCHES[i]
		var r: float = blotch[1] * size
		if kind == SoapModel.BUTTER:
			_blotch(b, blotch[0], r * 1.1, blotch[2], blotch[3], i, BUTTER.lerp(CREAM, fade), lift)
			_blotch(b, (blotch[0] as Vector2) + Vector2(-0.08, 0.06), r * 0.4, 0.35, blotch[3], i + 10, BUTTER_SHINE, lift * 2.0)
			continue
		_blotch(b, blotch[0], r, blotch[2], blotch[3], i, SOIL.lerp(CREAM, fade), lift)
	if kind == SoapModel.SOIL:
		for k in SPECKS.size():
			if share <= 0.5 + 0.15 * k:
				continue
			var speck: Array = SPECKS[k]
			_blotch(b, speck[0], speck[1] * size, 0.8, k * 1.3, k + 30, SOIL.lerp(CREAM, fade), lift)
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
