## The 거품 풍선 lab's props (#164; Curie Island's ninth spot, docs/islands/curie-missions.md 9): meshes only,
## posed from the model and the pour's clock by advance(). The open-air table (KitchenSet), and on it:
## - a glass bottle of vinegar (water for the "소다와 물" condition) with a small balloon standing on its mouth
##   until gas comes; the glass, the bottle's rims and the balloon's band are one see-through mesh;
## - tiny bubbles that rise in the liquid all the time (so the bottle is never still), a foam that climbs the bottle and
##   small lumps (one MultiMesh each, no particles: art-direction.md 8);
## - the baking-soda spoon the bread cat holds over the mouth by the handle; it tips (overshoots a little and settles),
##   the soda falls in grains and the spoon is put down on the table (the soda heap is one more instance of the grains'
##   MultiMesh, so the spoon and its soda are two draws); in stage 3 the same spoon hangs from the start on a stand that
##   stands on the scale's plate (the stand is part of the plate's mesh), so the first weight has the soda in it (user,
##   2026-12-07): the cat tips it there, the soda only moves on the scale from the spoon into the bottle, and the spoon
##   swings back on the stand out of the filling balloon's way;
## - the balloon: a spring drives its size to the gas's volume (it overshoots and wobbles), the same shape growing;
## - the bathroom-type scale at the table's right (a flat plate, a dial tower the prize chest stands on): the closed
##   bottle moves onto its plate for stage 3. Its needle never moves: it is part of the scale's mesh, and beside its tip
##   the dial has a mark at the needle's first place, so the child sees it stays on the mark. While the bottle fizzes on
##   the plate the plate (and the bottle and the stand on it) shakes a little, slowly enough to see (a few frames a
##   shake), while the needle stays on its mark: the number does not change.
## The bread cat (CatActor, the app's) stands on crates left of the bottle: it holds the spoon, looks at the balloon,
## cheers when it is full and tilts its head when nothing comes (BubbleLab). No human hand, ever (user feedback).
## Visual only: no body, nothing the model or the mission reads.
class_name BubbleProps
extends RefCounted

# --- the bottle (local: its foot at the origin) -----------------------------------------------------
const BODY_R := 0.5
const BODY_H := 0.8
const SHOULDER_H := 0.24
const NECK_R := 0.17
const NECK_H := 0.4
const MOUTH_Y := BODY_H + SHOULDER_H + NECK_H
const LIQUID_H := 0.5
const LIQUID_R := 0.455
const GLASS := Color(0.86, 0.95, 1.0, 0.26)
const VINEGAR_COLOR := Color(0.88, 0.62, 0.22, 0.66)
const WATER_COLOR := Color(0.62, 0.84, 0.96, 0.62)
const BALLOON_DEEP := Color("e8326a")
const BALLOON_DEEP_LIGHT := Color("ff5c8e")
const SODA_WHITE := Color("fbfbf6")
## Where the bottle stands: x on the table (site 0: stages 1 and 2, site 1: on the scale, stage 3), its z, and the
## scale platform's height.
const SITE_X := [0.3, 1.7]
const BOTTLE_Z := 0.4
const SCALE_H := 0.2
## The scale's dial tower stands this far right of the platform (so the bottle never hides the dial).
const DIAL_DX := 1.15
## The bubbles, the foam lumps and the soda grains (MultiMesh instances); the grains' MultiMesh holds one more instance:
## the heap of soda on the spoon.
const BUBBLES := 28
const FOAM := 40
const GRAINS := 14
## How much the plate (and the closed bottle and the stand on it) shakes while the bottle fizzes (m, at most, up and down;
## sideways a third of it) and how fast (rad/s: 3.8 and 5.3 shakes a second, so a 30 fps screen draws 5 frames and more
## a shake and the eye sees it, about 10 px on a 1600 px wide screen at its most; the first one, 9 mm at 24 and 36 shakes a second, did not show, user 2026-12-07).
const TREMOR := 0.06
const TREMOR_RATE := Vector2(24.0, 33.0)
## The needle's first place (rad about +z, the dial's zero mark up and left) and the mark that shows it.
const NEEDLE_REST := 0.9
const MARK_COLOR := Color("ff8a1f")
## The soda heap on the spoon is a grain scaled up: the grain's and the heap's radius (m).
const GRAIN_R := 0.035
const HEAP_R := 0.21
## The balloon: radius small and full (m), the spring (1/s², 1/s) and how far above the mouth its centre is (share of r).
const BALLOON_R0 := 0.17
const BALLOON_R1 := 0.7
const SPRING_K := 70.0
const SPRING_C := 4.2
## The spoon: its handle's length, the bowl's size, the tilt that pours (rad), where the cat holds it (m along the handle).
## It is held high and to the cat's side of the mouth, so the small balloon on the mouth stays clear of it and of the
## falling soda.
const HANDLE := 0.8
const GRIP := 0.55
const TILT := -1.12
const SPOON_AT := Vector3(-0.53, MOUTH_Y + 0.85, 0.0)
## The pour's clock (s since the cat starts): tip, grains, hold, back, put down.
const TIP_S := Vector2(0.35, 1.15)
const GRAINS_FROM := 0.85
const GRAIN_GAP := 0.03
const FALL_S := 0.4
const HOLD_END := 2.1
const BACK_END := 2.9
const PUT_END := 3.6
## Once the last grain has left, the cat pulls the spoon this far back and up (m), out of the filling balloon's way.
const PULL_BACK := Vector3(-0.6, 0.2, 0.0)
## Stage 3: the spoon hangs on a stand on the scale's plate. The stand's hinge (from the bottle's foot on the plate:
## behind and left of the bottle, out of the full balloon's reach), the spoon's reach from it to the bowl, the arm's turn
## (rad about +y) that points the bowl at the mouth, the tilt that pours (rad about the spoon's +z: the soda leaves the
## rim beside the balloon's neck), the swing back (rad about +y) out of the filling balloon's way and its clock (s), the
## tilt's way back (s), and where the cat's paws tip it (m from the bowl along the handle).
const STAND_HINGE := Vector3(-0.7, MOUTH_Y + 0.9, -0.45)
const STAND_REACH := 0.56
const STAND_TURN := -0.85
const STAND_TILT := -0.82
const STAND_SWING := 2.9
const STAND_SWING_S := Vector2(1.3, 2.0)
const STAND_BACK_S := Vector2(1.7, 2.4)
const STAND_GRIP := 0.4
## On the stand the cat stands nearer the spoon (m left of its paws: far enough that the spoon swung back shows between its head and the stand) and leans less (deg).
const STAND_CAT_FROM := 1.0
const STAND_LEAN_MAX := 25.0
## The scale's plate (its middle from the bottle's axis, its size): it reaches back and left to the stand's foot.
const PLATE_MID := Vector3(-0.095, 0.0, -0.09)
const PLATE_SIZE := Vector3(1.49, 0.06, 1.02)
## The cat: how far left of the spoon's pivot its feet are and how high its crates lift it over the table.
const CAT_FROM := 0.85
const CAT_STAND := 1.6
const CAT_LEAN_MAX := 40.0

var lab: Node3D
var cat: CatActor
var cat_stand: CatCrates
var bottle: Node3D
var liquid: MeshInstance3D
var liquid_material: StandardMaterial3D
var bubbles: MultiMeshInstance3D
var foam: MultiMeshInstance3D
var grains: MultiMeshInstance3D
var cloud: MeshInstance3D
var balloon_pivot: Node3D
var balloon: MeshInstance3D
var spoon: Node3D
var scale_node: Node3D
var plate: MeshInstance3D
## How far the plate is shaken from its place now (m, the lab's tests), and the share of the soda heap still on the spoon.
var shown_tremor := 0.0
var shown_heap := 1.0
## What is shown now (tests): the site, the tilt (rad), the balloon's radius and its spring's speed, the foam's share.
var site := 0
var shown_tilt := 0.0
var radius := BALLOON_R0
var radius_speed := 0.0
var shown_foam := 0.0
## The first bubble's place in the bottle (local) and how many bubbles are drawn (the tests: a MultiMesh keeps no transforms headless).
var shown_bubble := Vector3.ZERO
var _seeds: Array[Vector3] = []     # each bubble's (angle, radius share, phase)
var _foam_seeds: Array[Vector3] = []
var _t := 0.0
var _wobble := 0.0
var _fizz := 0.0
var _has_soda := true
var _shape_u := -1.0
var _shake := Vector3.ZERO


func build(parent: Node3D) -> void:
	lab = parent
	KitchenSet.build(parent)
	bottle = Node3D.new()
	bottle.name = "Bottle"
	parent.add_child(bottle)
	liquid_material = see_through(0)
	liquid_material.albedo_color = Color.WHITE
	liquid = ArtKit.instance(liquid_mesh(), liquid_material)
	liquid.name = "Liquid"
	bottle.add_child(liquid)
	cloud = ArtKit.instance(SoftCloud.mesh(), SoftCloud.material(SODA_WHITE, 0.0, 1))
	cloud.name = "SodaCloud"
	cloud.visible = false
	bottle.add_child(cloud)
	bubbles = multi("Bubbles", sphere_mesh(Color(1, 1, 1, 0.6), 0.05), BUBBLES, bubble_material())
	bottle.add_child(bubbles)
	foam = multi("Foam", sphere_mesh(Color("fff4de"), 1.0), FOAM, ArtKit.lit_material())
	bottle.add_child(foam)
	# The glass, the two rims and the balloon's band in one see-through mesh (one draw).
	var shell := ArtKit.instance(shell_mesh(), see_through(2))
	shell.name = "Shell"
	bottle.add_child(shell)
	balloon_pivot = Node3D.new()
	balloon_pivot.name = "BalloonPivot"
	balloon_pivot.position = Vector3(0.0, MOUTH_Y, 0.0)
	bottle.add_child(balloon_pivot)
	balloon = ArtKit.instance(_balloon_mesh_at(0.0), _balloon_material())
	balloon.name = "Balloon"
	balloon_pivot.add_child(balloon)
	grains = multi("Grains", sphere_mesh(SODA_WHITE, GRAIN_R, 12), GRAINS + 1, ArtKit.lit_material())
	parent.add_child(grains)
	spoon = Node3D.new()
	spoon.name = "Spoon"
	parent.add_child(spoon)
	spoon.add_child(ArtKit.instance(_spoon_mesh()))
	scale_node = Node3D.new()
	scale_node.name = "Scale"
	parent.add_child(scale_node)
	scale_node.add_child(ArtKit.instance(_scale_mesh()))
	plate = ArtKit.instance(_plate_mesh())
	plate.name = "Plate"
	plate.position = _plate_point()
	scale_node.add_child(plate)
	var rng := RandomNumberGenerator.new()
	rng.seed = 164
	for i in BUBBLES:
		_seeds.append(Vector3(rng.randf() * TAU, sqrt(rng.randf()), rng.randf()))
	for i in FOAM:
		_foam_seeds.append(Vector3(rng.randf() * TAU, sqrt(rng.randf()), rng.randf()))
	cat = CatActor.new(BreadCat.new())
	cat.name = "Cat"
	parent.add_child(cat)
	cat.look_target = balloon
	var side := maxf(cat.look.footprint.x, cat.look.footprint.y)
	cat_stand = CatCrates.new(Vector2(side, side))
	parent.add_child(cat_stand)
	set_site(0)


# --- where things stand -----------------------------------------------------------------------------

func bottle_point() -> Vector3:
	return Vector3(float(SITE_X[site]), KitchenSet.TABLE_TOP + (SCALE_H if site == 1 else 0.0), BOTTLE_Z)


func spoon_pivot() -> Vector3:
	return bottle_point() + SPOON_AT


func cat_point() -> Vector3:
	if site == 1:
		var grip := stand_pose(-1.0) * Vector3(-STAND_GRIP, 0.0, 0.0)
		return Vector3(grip.x - STAND_CAT_FROM, KitchenSet.TABLE_TOP + CAT_STAND, BOTTLE_Z)
	return Vector3(spoon_pivot().x - GRIP - CAT_FROM, KitchenSet.TABLE_TOP + CAT_STAND, BOTTLE_Z)


## Where the spoon lies once put down: on the table in front, on the cat's side of the bottle (the growing balloon
## never reaches it, nor the way there). Stage 3: where it rests on its stand, swung back.
func spoon_rest() -> Vector3:
	if site == 1:
		return stand_pose(PUT_END + 1.0).origin
	return Vector3(float(SITE_X[site]) - 0.8, KitchenSet.TABLE_TOP + 0.05, BOTTLE_Z + 0.4)


## The stand's hinge (world): on the scale's plate, where the spoon hangs in stage 3.
static func stand_hinge() -> Vector3:
	return Vector3(float(SITE_X[1]), KitchenSet.TABLE_TOP + SCALE_H, BOTTLE_Z) + STAND_HINGE


## The spoon on its stand `t` s into the pour (< 0 before; the bowl at the origin, the handle to -x ending at the hinge):
## it tips about the hinge towards the mouth, holds, swings back about the stand and comes level.
static func stand_pose(t: float) -> Transform3D:
	var theta := stand_tilt_at(t)
	var k := clampf((t - STAND_SWING_S.x) / (STAND_SWING_S.y - STAND_SWING_S.x), 0.0, 1.0) if t >= 0.0 else 0.0
	var turn := STAND_TURN + STAND_SWING * (1.0 - (1.0 - k) * (1.0 - k))
	var basis := Basis(Vector3.UP, turn) * Basis(Vector3.BACK, theta)
	return Transform3D(basis, stand_hinge() + basis * Vector3(STAND_REACH, 0.0, 0.0))


## The spoon's tilt on its stand (rad, about its own +z) `t` s into the pour: it tips (and wobbles a little), holds while
## the soda falls and the swing begins, then comes level.
static func stand_tilt_at(t: float) -> float:
	if t < TIP_S.x:
		return 0.0
	if t < TIP_S.y:
		return STAND_TILT * smoothstep(TIP_S.x, TIP_S.y, t)
	if t < STAND_BACK_S.x:
		return STAND_TILT + 0.04 * sin((t - TIP_S.y) * 9.0) * exp(-(t - TIP_S.y) * 2.5)
	return STAND_TILT * (1.0 - smoothstep(STAND_BACK_S.x, STAND_BACK_S.y, t))


## The spoon's pose (its bowl at the origin) `t` s into the pour (< 0 before): held over the mouth by the cat and put
## down on the table (site 0), or on its stand on the scale's plate (site 1).
func spoon_pose(t: float) -> Transform3D:
	if site == 1:
		return stand_pose(t)
	var put := smoothstep(BACK_END, PUT_END, t) if t >= 0.0 else 0.0
	var back := smoothstep(GRAINS_FROM + GRAIN_GAP * GRAINS, HOLD_END, t) if t >= 0.0 else 0.0
	var held := spoon_pivot() + PULL_BACK * back
	var turn := Vector3(0.0, 0.0, tilt_at(t)).lerp(Vector3(0.0, 0.25, 0.0), put)
	return Transform3D(Basis.from_euler(turn), held.lerp(spoon_rest(), put))


static func _dial_center() -> Vector3:
	return Vector3(float(SITE_X[1]) + DIAL_DX, KitchenSet.TABLE_TOP + 0.62, BOTTLE_Z + 0.25)


## The plate's middle (world): its top is where the closed bottle's foot stands.
static func _plate_point() -> Vector3:
	return Vector3(float(SITE_X[1]), KitchenSet.TABLE_TOP + SCALE_H - 0.03, BOTTLE_Z)


## The dial tower's top middle (world): the prize chest stands there.
static func tower_top() -> Vector3:
	return Vector3(float(SITE_X[1]) + DIAL_DX, KitchenSet.TABLE_TOP + 0.94, BOTTLE_Z)


## The needle's place now (rad about +z): it is part of the scale's mesh and never moves, so it always is its first place.
static func needle_angle() -> float:
	return NEEDLE_REST


## The dial's mark at the needle's first place, and the needle, as angles round the dial's top the way the ticks are
## (a tick at `a` stands at (sin a, cos a); the needle's `rotation.z = r` points the same way at `-r`).
static func mark_angle() -> float:
	return -NEEDLE_REST


## Site 0: the bottle on the table (stages 1 and 2); site 1: on the scale (stage 3).
func set_site(new_site: int) -> void:
	site = new_site
	bottle.position = bottle_point()
	plate.mesh = _plate_mesh(site == 1)
	_place_cat()


func _place_cat() -> void:
	cat.stand(cat_point())
	cat.advance(0.0)
	cat_stand.fit(cat, KitchenSet.TABLE_TOP)


## The liquid for condition `cond` (BubbleModel.BOTH / VINEGAR / SODA_WATER): vinegar, or plain water; the spoon holds soda
## unless only vinegar goes in.
func set_condition(cond: float) -> void:
	liquid_material.albedo_color = WATER_COLOR if cond == BubbleModel.SODA_WATER else VINEGAR_COLOR
	_has_soda = cond != BubbleModel.VINEGAR


## The balloon at the size of gas share `gas` at once, the spring at rest (a finished round shown, a spot opened again).
func settle(gas: float) -> void:
	radius = balloon_radius_for(gas)
	radius_speed = 0.0


## The balloon's radius (m) that gas share `gas` drives it to (its volume's cube root, a little rounded for looks).
static func balloon_radius_for(gas: float) -> float:
	return BALLOON_R0 + (BALLOON_R1 - BALLOON_R0) * pow(clampf(gas, 0.0, 1.0), 0.6)


# --- one frame --------------------------------------------------------------------------------------

## Poses everything for `delta` s: `pour_t` is the seconds since the cat started to pour (< 0 before), `gas` and `reacts`
## the model's gas (0..1) and whether the two substances meet, `since` the seconds since the soda went in (< 0 before).
func advance(delta: float, pour_t: float, gas: float, reacts: bool, since: float) -> void:
	_t += delta
	var rate := (1.0 - gas) if (reacts and since >= 0.0) else 0.0
	_fizz = lerpf(_fizz, rate, clampf(delta * 6.0, 0.0, 1.0))
	_tremble()
	_spoon(pour_t)
	_bubbles()
	_foam(gas, reacts)
	_cloud(since, reacts)
	_grains(pour_t)
	_balloon(delta, gas)


## The closed bottle on the plate: while the gas is made the plate, the bottle and the stand with its spoon shake (the
## dial and its needle stay put). Off the scale, or when nothing is made, they stand still.
func _tremble() -> void:
	var k := _fizz if site == 1 else 0.0
	_shake = Vector3(0.35 * sin(_t * TREMOR_RATE.y), sin(_t * TREMOR_RATE.x), 0.0) * (TREMOR * k)
	shown_tremor = _shake.length()
	plate.position = _plate_point() + _shake
	bottle.position = bottle_point() + _shake


func _spoon(pour_t: float) -> void:
	var pose := spoon_pose(pour_t)
	shown_tilt = (stand_tilt_at(pour_t) if site == 1 else tilt_at(pour_t)) if pour_t >= 0.0 else 0.0
	spoon.transform = Transform3D(pose.basis, pose.origin + _shake)
	var spill := 0.0 if pour_t < TIP_S.y else clampf((pour_t - TIP_S.y) / 0.9, 0.0, 1.0)
	if site == 1:
		# On the stand the heap goes as the grains leave it (the soda is on the spoon until it is in the bottle).
		spill = clampf((pour_t - GRAINS_FROM) / (GRAIN_GAP * (GRAINS - 1)), 0.0, 1.0) if pour_t >= 0.0 else 0.0
	shown_heap = (1.0 - spill) if _has_soda else 0.0
	# The heap of soda: the grains' last instance, a grain scaled up (flattened) and carried by the spoon.
	var heap := Vector3(1.0 - 0.8 * spill, (1.0 - 0.9 * spill) * 0.7, (1.0 - 0.8 * spill) * 0.85) * (HEAP_R / GRAIN_R)
	if _has_soda and spill < 1.0:
		grains.multimesh.set_instance_transform(GRAINS, Transform3D(spoon.basis * Basis.from_scale(heap), spoon.position + spoon.basis * Vector3(0.0, 0.07, 0.0)))
	else:
		grains.multimesh.set_instance_transform(GRAINS, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
	# The cat holds the spoon on the table all the time and puts it down; on the stand it only tips it (from the tap until
	# the swing back), so before the tap and after nothing but the stand holds the spoon on the scale.
	var held := pour_t >= 0.0 and pour_t < STAND_SWING_S.x if site == 1 else pour_t < BACK_END
	if not held:
		if cat.attached():
			cat.let_go(Vector3.ZERO)
	else:
		var grip := spoon.position + spoon.basis * Vector3(-(STAND_GRIP if site == 1 else GRIP), 0.0, 0.0)
		var root := cat_point()
		var paws := DiffusionProps.paw_points(grip, root, 0.0)
		cat.grab(root, CatActor.facing(root, grip), paws, 0.4, STAND_LEAN_MAX if site == 1 else CAT_LEAN_MAX)


## The spoon's tilt (rad, about +z; 0 flat) `t` s into the pour: it tips with a little overshoot, holds, comes back.
static func tilt_at(t: float) -> float:
	if t < TIP_S.x:
		return 0.0
	if t < TIP_S.y:
		return TILT * _ease_out_back((t - TIP_S.x) / (TIP_S.y - TIP_S.x))
	if t < HOLD_END:
		return TILT + 0.05 * sin((t - TIP_S.y) * 9.0) * exp(-(t - TIP_S.y) * 2.5)
	if t < BACK_END:
		return TILT * (1.0 - smoothstep(HOLD_END, BACK_END, t))
	return 0.0


static func _ease_out_back(x: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	return 1.0 + c3 * pow(x - 1.0, 3.0) + c1 * pow(x - 1.0, 2.0)


## The tiny bubbles always rise (a few and slowly when nothing happens, all of them fast while gas is made): the first
## `active` instances are drawn (visible_instance_count), the rest are not.
func _bubbles() -> void:
	var mm := bubbles.multimesh
	var calm := 7
	var active := calm + int(round(_fizz * (BUBBLES - calm)))
	var speed := 0.13 + 1.1 * _fizz
	var top := _liquid_top()
	mm.visible_instance_count = active
	for i in active:
		var s := _seeds[i]
		var k := fposmod(_t * speed * (0.7 + 0.6 * s.z) + s.z * 7.0, 1.0)
		var y := lerpf(0.1, top - 0.02, k)
		var r := s.y * (LIQUID_R - 0.1)
		var a := s.x + 0.4 * sin(_t * 1.7 + s.z * 9.0) * (0.3 + _fizz)
		var size := (0.5 + 0.6 * s.z) * (0.55 + 0.9 * _fizz) * (0.5 + k * 0.6)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size), Vector3(cos(a) * r, y, sin(a) * r)))
		if i == 0:
			shown_bubble = Vector3(cos(a) * r, y, sin(a) * r)


## The foam: lumps from the liquid's top up to a height that grows with the gas, wobbling.
func _foam(gas: float, reacts: bool) -> void:
	var mm := foam.multimesh
	var want := 0.0
	if reacts:
		want = clampf(sin(PI * clampf(gas * 1.15, 0.0, 1.0)) * 1.05, 0.0, 1.0)
		want = maxf(want, 0.0) if gas < 0.999 else 0.0
	shown_foam = lerpf(shown_foam, want, 0.08)
	var base := _liquid_top()
	var top := lerpf(base, BODY_H + SHOULDER_H * 0.9, shown_foam)
	for i in FOAM:
		var s := _foam_seeds[i]
		if shown_foam < 0.03:
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		var y := lerpf(base - 0.02, top, s.z)
		var room := minf(LIQUID_R, _radius_at(y)) - 0.09
		var a := s.x + 0.15 * sin(_t * 3.0 + s.z * 12.0)
		var size := (0.055 + 0.04 * s.y) * (1.0 + 0.12 * sin(_t * 7.0 + i)) * minf(1.0, shown_foam * 4.0)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size), Vector3(cos(a) * s.y * room, y, sin(a) * s.y * room)))


## Soda in plain water: a white cloud that sinks and dissolves away (nothing is made).
func _cloud(since: float, reacts: bool) -> void:
	var show := since >= 0.0 and not reacts and _has_soda
	cloud.visible = show
	if not show:
		return
	var k := clampf(since / 3.0, 0.0, 1.0)
	cloud.position = Vector3(0.0, lerpf(LIQUID_H - 0.12, 0.2, k), 0.0)
	cloud.scale = Vector3.ONE * lerpf(0.12, 0.34, minf(1.0, k * 2.0))
	SoftCloud.set_look(cloud.material_override, SODA_WHITE, 0.75 * sin(PI * minf(1.0, k * 0.9 + 0.08)) * (1.0 - k * 0.5))


## The soda falls in grains from the spoon's rim: straight down beside the balloon, then in at the mouth beside its
## neck (the balloon's ring hides them there).
func _grains(pour_t: float) -> void:
	var mm := grains.multimesh
	var axis := bottle_point()
	for j in GRAINS:
		var t0 := GRAINS_FROM + GRAIN_GAP * j
		var u := (pour_t - t0) / FALL_S
		if not _has_soda or pour_t < 0.0 or u < 0.0 or u >= 1.0:
			mm.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		var tip := spoon_pose(t0) * Vector3(0.24, 0.0, 0.07 * sin(j * 2.3))
		var y_end := axis.y + MOUTH_Y
		var drop := (tip.y - y_end) * u * u
		var inward := smoothstep(0.75, 1.0, u)
		var x := lerpf(tip.x, axis.x - NECK_R + 0.02, inward)
		var z := lerpf(tip.z, axis.z, inward)
		mm.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3.ONE * (1.0 - 0.3 * u)), Vector3(x, tip.y - drop, z)))


## The balloon's size follows the gas through a spring (it overshoots and wobbles, more as it fills).
func _balloon(delta: float, gas: float) -> void:
	var target := balloon_radius_for(gas)
	var steps := maxi(1, int(ceil(delta / 0.008)))
	var h := delta / steps
	for k in steps:
		radius_speed += (-SPRING_K * (radius - target) - SPRING_C * radius_speed) * h
		radius += radius_speed * h
	var u := clampf((radius - BALLOON_R0) / (BALLOON_R1 - BALLOON_R0), 0.0, 1.0)
	var up := smoothstep(0.15, 0.95, u)
	if absf(u - _shape_u) > 0.004:
		_shape_u = u
		_balloon_mesh_at(u, balloon.mesh as ArrayMesh)
	var over := radius / maxf(target, 0.01)
	var wob := (0.02 + 0.07 * _fizz + 0.9 * absf(radius - target)) * up
	_wobble = lerpf(_wobble, wob, 0.1)
	var ph := sin(_t * 9.0)
	var big := clampf(over, 0.5, 1.4) if u > 0.9 else 1.0
	balloon.scale = Vector3(big * (1.0 + _wobble * ph), big * (1.0 - _wobble * ph), big * (1.0 + 0.5 * _wobble * sin(_t * 9.0 + 1.3)))
	balloon.position = Vector3.ZERO
	var sway := (0.02 + 0.05 * up) * sin(_t * 2.2) + 0.04 * _fizz * sin(_t * 13.0)
	balloon_pivot.rotation = Vector3(0.0, 0.0, sway)


func _liquid_top() -> float:
	return LIQUID_H * (1.0 + 0.02 * sin(_t * 2.0) + 0.04 * _fizz * sin(_t * 17.0))


static func _radius_at(y: float) -> float:
	if y <= BODY_H:
		return BODY_R
	return lerpf(BODY_R, NECK_R, clampf((y - BODY_H) / SHOULDER_H, 0.0, 1.0))


# --- meshes -----------------------------------------------------------------------------------------

static func see_through(priority: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_BACK
	m.render_priority = priority
	return m


static func bubble_material() -> StandardMaterial3D:
	var m := see_through(1)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func multi(node_name: String, mesh: Mesh, count: int, material: Material) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = MultiMesh.new()
	mmi.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	mmi.multimesh.mesh = mesh
	mmi.multimesh.instance_count = count
	mmi.material_override = material
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mmi


static func sphere_mesh(color: Color, radius: float, sides := 8) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	b.add_sphere(Transform3D(), radius, 4, sides, color)
	return b.commit()


## The liquid: a cylinder `height` tall (LIQUID_H: the lab scales nothing, the top wobbles through the bubbles and the foam;
## the 불이 타려면 lab (#165) fills the whole body and cuts it at a level line).
static func liquid_mesh(height := LIQUID_H) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	var c := Color.WHITE
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, 0.05, 0.0)), LIQUID_R, LIQUID_R, height - 0.05, 24, c, true, c.lightened(0.15))
	return b.commit()


## The glass: body, shoulder and neck as one see-through shell with a light stripe on the front left; `band`: the balloon's
## neck band on the mouth (the 불이 타려면 lab's bottle, #165, has its balloon taken off).
static func shell_mesh(band := true) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	b.add_cylinder(Transform3D(), BODY_R, BODY_R, BODY_H, 24, GLASS, false)
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, BODY_H, 0.0)), BODY_R, NECK_R, SHOULDER_H, 24, GLASS, false)
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, BODY_H + SHOULDER_H, 0.0)), NECK_R, NECK_R, NECK_H, 16, GLASS, false)
	var shine := Color(1, 1, 1, 0.5)
	var a := PI * 0.5 - 0.62
	for stripe: Array in [[0.07, 0.1, BODY_H * 0.85], [0.035, 0.1, BODY_H * 0.85]]:
		var w: float = stripe[0]
		var y0: float = stripe[1] * BODY_H
		var y1: float = stripe[2]
		var rr := BODY_R + 0.012
		var p := [Vector3(cos(a - w) * rr, y0, sin(a - w) * rr), Vector3(cos(a + w) * rr, y0, sin(a + w) * rr), Vector3(cos(a + w) * rr, y1, sin(a + w) * rr), Vector3(cos(a - w) * rr, y1, sin(a - w) * rr)]
		b.add_triangle([p[0], p[1], p[2]], [shine, shine, shine], Vector3.BACK)
		b.add_triangle([p[0], p[2], p[3]], [shine, shine, shine], Vector3.BACK)
		a -= 0.22
	# The mouth's rim and the foot's ring (opaque inside the see-through mesh) and the balloon's neck band on the mouth.
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, MOUTH_Y - 0.04, 0.0)), NECK_R + 0.02, NECK_R + 0.02, 0.05, 16, GlassCup.RIM, false)
	b.add_cylinder(Transform3D(), BODY_R + 0.02, BODY_R + 0.01, 0.07, 24, GlassCup.RIM, true, GlassCup.FOOT_TOP)
	if band:
		b.add_cylinder(Transform3D(Basis(), Vector3(0.0, MOUTH_Y - 0.14, 0.0)), NECK_R + 0.065, NECK_R + 0.055, 0.16, 16, BALLOON_DEEP, true, BALLOON_DEEP_LIGHT)
	return b.commit()


## The balloon at inflation `u` (0 small .. 1 full) as one round surface straight up from the mouth, shaped by a
## radius profile: the ring on the bottle's neck, a narrow neck, then the body, a drop that is round and fat at its far
## end. Small (as it starts) it is a little drop about a third of the full one; as it fills the same shape grows into
## the full ball with a pinched neck. Flat colours only (one dark pink, a shade by the side; the material is unshaded,
## so no bands).
static func _balloon_mesh_at(u: float, into: ArrayMesh = null) -> ArrayMesh:
	var ring := NECK_R + 0.06
	var lip := 0.03
	var neck_len := lerpf(0.14, 0.2, u)
	var neck_w := lerpf(0.07, 0.12, u)
	var body_len := lerpf(0.5, 1.48, u)
	var body_w := lerpf(0.24, BALLOON_R1, u)
	var length := neck_len + body_len
	var rings := 48
	var sides := 32
	# One shared vertex a ring and side (the material is unshaded: no normals), two triangles a quad.
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var tints := PackedColorArray()
	for j in sides + 1:
		tints.append(BALLOON_DEEP.lerp(BALLOON_DEEP_LIGHT, 0.5 + 0.5 * sin(TAU * j / sides + 0.6)))
	for i in rings + 1:
		var s := length * i / float(rings)
		var w: float
		if s < lip:
			w = ring
		elif s < neck_len:
			w = lerpf(ring, neck_w, smoothstep(lip, 0.1, s))
		else:
			var g := _drop((s - neck_len) / body_len, 0.5)
			w = sqrt(neck_w * neck_w * (1.0 - g.y) + body_w * body_w * g.x * g.x)
		for j in sides + 1:
			var a := TAU * j / sides
			points.append(Vector3(w * cos(a), s - 0.02, w * sin(a)))
			colors.append(tints[j])
	var indices := PackedInt32Array()
	for i in rings:
		for j in sides:
			var q := i * (sides + 1) + j
			indices.append_array([q, q + sides + 1, q + sides + 2, q, q + sides + 2, q + 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := into if into != null else ArrayMesh.new()
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## The body's outline at `x` (0 at the neck .. 1 at its far end) with its fattest point at `fat`: (share of the full
## width: an ellipse, so the far end is round; how far the neck has given way to the body, 0 .. 1).
static func _drop(x: float, fat: float) -> Vector2:
	if x <= fat:
		var q := (fat - x) / fat
		var r := 1.0 - q * q
		return Vector2(r, smoothstep(0.0, 0.35, x))
	var p := (x - fat) / (1.0 - fat)
	return Vector2(sqrt(maxf(0.0, 1.0 - p * p)), 1.0)


## The balloon's own material: opaque, unshaded, vertex colours (the shade is in them).
static func _balloon_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## The spoon: a long handle towards -x, an oval bowl at the origin (its rim at +x).
static func _spoon_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.95
	var metal := Color("c9d2de")
	b.add_cylinder(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-0.18, 0.0, 0.0)), 0.035, 0.03, HANDLE, 8, metal, true, metal.lightened(0.2))
	b.add_sphere(Transform3D(Basis.from_scale(Vector3(1.0, 0.4, 0.8)), Vector3.ZERO), 0.26, 4, 12, metal.darkened(0.06))
	return b.commit()


## The scale (world places): a base and a dial tower at the table's right (the dial with its needle at the first place and
## the mark beside its tip, a flat top plate is the separate _plate_mesh).
static func _scale_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.85
	var x := float(SITE_X[1])
	var top := KitchenSet.TABLE_TOP
	var body := Color("5d7aa6")
	b.add_rounded_box(Transform3D(Basis(), Vector3(x - 0.05, top + SCALE_H * 0.4, BOTTLE_Z + PLATE_MID.z - 0.01)), Vector3(1.6, SCALE_H * 0.8, PLATE_SIZE.z + 0.18), 0.05, 2, body, body.lightened(0.2))
	b.add_rounded_box(Transform3D(Basis(), Vector3(x + DIAL_DX, top + 0.47, BOTTLE_Z)), Vector3(0.8, 0.94, 0.5), 0.06, 2, body, body.lightened(0.15))
	var face := _dial_center()
	b.add_cylinder(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), face), 0.34, 0.34, 0.02, 24, Color("fbfdff"), true, Color("fbfdff"))
	for k in 9:
		var a := lerpf(-2.3, 2.3, k / 8.0)
		var d := Vector3(sin(a), cos(a), 0.0)
		var long := k % 4 == 0
		b.add_rounded_box(Transform3D(Basis(Vector3.BACK, -a), face + d * 0.27 + Vector3(0.0, 0.0, 0.03)), Vector3(0.03, 0.09 if long else 0.05, 0.012), 0.0, 0, Color("32415a"))
	# The mark at the needle's first place: a wide bar at the dial's edge on the needle's line, a thin line from the dial's
	# middle to it (the needle covers its first part), so the tip stands on the line that ends in the mark.
	var m := mark_angle()
	var along := Vector3(sin(m), cos(m), 0.0)
	var turn := Basis(Vector3.BACK, -m)
	b.add_rounded_box(Transform3D(turn, face + along * 0.3 + Vector3(0.0, 0.0, 0.03)), Vector3(0.075, 0.06, 0.014), 0.0, 0, MARK_COLOR)
	b.add_rounded_box(Transform3D(turn, face + along * 0.15 + Vector3(0.0, 0.0, 0.034)), Vector3(0.012, 0.3, 0.01), 0.0, 0, MARK_COLOR)
	# The needle (it never moves, so it is part of this mesh): a thin bar from the dial's middle up, and its hub.
	var needle := Transform3D(Basis(Vector3.BACK, NEEDLE_REST), face)
	b.ao_min = 1.0
	b.add_rounded_box(needle * Transform3D(Basis(), Vector3(0.0, 0.12, 0.05)), Vector3(0.045, 0.27, 0.02), 0.0, 0, Color("e0483f"))
	b.add_cylinder(needle * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.0, 0.05)), 0.05, 0.05, 0.03, 12, Color("e0483f").darkened(0.2))
	return b.commit()


## The scale's top plate (local: the bottle's axis at the origin, its top 0.03 up; the node stands at _plate_point()) and,
## `stand` (stage 3), the spoon's stand on it: a round foot, a post up to the hinge and the hinge's clamp. It, the closed
## bottle and the spoon shake together.
static func _plate_mesh(stand := false) -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.85
	b.add_rounded_box(Transform3D(Basis(), PLATE_MID), PLATE_SIZE, 0.025, 2, Color("e8eef6"), Color("fbfdff"))
	if stand:
		var metal := Color("8d99ab")
		var foot := Vector3(STAND_HINGE.x, 0.03, STAND_HINGE.z)
		b.add_cylinder(Transform3D(Basis(), foot), 0.11, 0.1, 0.05, 16, metal.darkened(0.1), true, metal)
		b.add_cylinder(Transform3D(Basis(), foot), 0.035, 0.035, STAND_HINGE.y - 0.04, 8, metal, false)
		b.add_rounded_box(Transform3D(Basis(Vector3.UP, STAND_TURN), foot + Vector3.UP * STAND_HINGE.y), Vector3(0.13, 0.11, 0.13), 0.02, 1, metal.darkened(0.15), metal)
	return b.commit()
