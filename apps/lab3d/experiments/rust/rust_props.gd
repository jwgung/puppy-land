## The 녹슨 쇠 lab's props (#166, 2026-12-02; the approved mockup of "11. 녹슨 쇠"): meshes only, posed by show().
## Curie Island's kitchen (KitchenSet) with:
## - a see-through bowl in the table's middle left: dry, water, or salt water (milky, with salt grains
##   at the bottom and a slow ripple that never stops);
## - an iron nail (a round head, a long shaft, a pointed tip) lying on the table at its right: dragged over
##   the bowl and let go, it drops in and the time runs. Carried it sways like a pendulum (a spring on
##   the drag's speed); let go it presses down (ArtJuice's spring constants), and entering the water it
##   makes ripples and a few bubbles;
## - the rust: it spreads over the nail as orange spots that grow into each other and darken (silver ->
##   orange spots -> red brown), and the water takes a rusty tint; an oiled nail keeps its sheen (a gold
##   glaze and blinking glints) and its silver;
## - the time sign behind the table (TimeSign) and the night over the scene (SceneNight), FastClock as the
##   tooth and the dough use them (not changed);
## - the 2nd stage's hint: a lens rim with red powder on it, standing at the table's right;
## - the bread cat on its crates behind, watching the bowl (it cheers when the rust is on).
## Visual only: no body, nothing the model or the mission reads.
class_name RustProps
extends RefCounted

## The bowl: its place on the table (x, z), its bottom and top radius, height and how full of water (m).
const BOWL_X := -0.8
const BOWL_Z := 0.5
const BOWL_BOTTOM := 0.7
const BOWL_TOP := 1.0
const BOWL_HEIGHT := 0.55
const BOWL_FILL := 0.36
const SALT_WATER := Color(0.9, 1.0, 0.9, 1.0)
## The water takes this much of the rusty orange once the nail is rusted through.
const WATER_RUSTY := Color(1.0, 0.72, 0.46, 1.0)
const WATER_TAKES := 0.85
const SALT_GRAINS := 22
const GRAIN := Color("ffffff")
const DRY_FLOOR := Color("d9a56a")
## The nail: length, shaft radius, head radius and height, tip length (m).
const LENGTH := 1.3
const SHAFT_R := 0.085
const HEAD_R := 0.23
const HEAD_H := 0.09
const TIP := 0.3
const METAL := Color("aab3bd")
const METAL_HEAD := Color("c9d0d8")
const METAL_GLINT := Color("f1f5f9")
## The rust: its blobs, the colour of a young blot and of an old one, the whole nail's rusty tint.
const BLOBS := 230
## Each blot grows over GROW_SPAN of the rust (their onsets spread over ONSET_SPREAD): wide windows, so the spots run into
## each other and the nail darkens evenly instead of in separate pieces. The nail's own wash starts at WASH_FROM.
const BLOB_GROWN := 1.3
const GROW_SPAN := 0.5
const ONSET_SPREAD := 0.55
const WASH_FROM := 0.05
## The rust starts where the water is and climbs: the blots under the water's surface start in the first
## SUBMERGED_SHARE of the onsets (nearest the tip first), the ones above it follow up to the head; a little
## jitter keeps the front from being a straight line. How much of the nail's own tint (the whole nail's
## colour, the same everywhere) is on: the rest of the rusty look is the blots'.
const SUBMERGED_SHARE := 0.3
const ONSET_JITTER := 0.05
const WASH_SHARE := 0.55
## A blot ages from young orange to old red brown over this much rust after its onset.
const AGE_SPAN := 0.6
const BLOB_YOUNG := Color(0.96, 0.56, 0.18)
const BLOB_OLD := Color(0.5, 0.17, 0.07)
const BASE_RUSTY := Vector3(0.7, 0.33, 0.16)
const OIL_TINT := Vector3(1.14, 1.03, 0.8)
const SHEEN := Color(1.0, 0.97, 0.85)
const GLINTS := 4
## The oiled nail shines (sheen, glints) while it is rusted less than this.
const GLINTS_UNTIL := 0.5
## Where the nail starts on the table (x) and how far past the places it can be dragged.
const START_X := 1.4
const NAIL_Z := 0.5
const LIE_Y := HEAD_R   # (lying on the table: its middle this high)
const CARRY_UP := 0.3
## It leans in the bowl this many degrees off the vertical, its tip this far from the bowl's middle (x).
const LEAN_DEG := 28.0
const TIP_OFF := -0.3
## The ring round the bowl (the place to let go) as the tooth's cup ring.
const RING_R := 1.05
const RING_DEPTH := 0.6
const DASH := Vector2(0.2, 0.05)
const RING_POINTS := 48
const CATCH := RING_R
const RING := Color("4dabf7")
const LIFT := 0.72
const LIFT_FROM := 1.4
const FALL := 0.72
const FALL_SPEED := 3.5
## The spring of the press and the sway (ArtJuice's SPRING_K / SPRING_DAMP).
const SPRING_K := 260.0
const SPRING_DAMP := 11.0
const SWAY_K := 60.0
const SWAY_DAMP := 5.5
const SWAY_PER_SPEED := 0.22
## The nail is pushed by this share of the drag's speed (m/s) into a lean, at most SWAY_MAX (rad); it is held tilted
## CARRY_TILT_DEG; the drag's speed is smoothed by SPEED_BLEND a frame.
const SWAY_SHARE := 0.5
const SWAY_MAX := 0.9
const CARRY_TILT_DEG := 18.0
const SPEED_BLEND := 0.3
## The press's pushes (down on the spring: let go on the table, dropping in the bowl, landing), the rock against the bowl's side
## when it lands, how much the press squashes the nail's size and sinks it (m).
const PRESS_LET_GO := 3.0
const PRESS_LAND := 4.0
const LAND_ROCK := 1.4
const SQUASH_WIDTH := 0.5
const SQUASH_SINK := 0.12
## In the water the nail bobs (m, rad/s); the splash's bubbles fade at BUBBLE_FADE a second; a ring spreads every IDLE_RIPPLE_S
## seconds in water (it never stops).
const BOB := 0.012
const BOB_RATE := 1.8
const BUBBLE_FADE := 0.28
const IDLE_RIPPLE_S := 2.6
## The lens rim: its place on the table (x, z), radius, and its colours.
const LENS_AT := Vector2(2.25, 0.75)
const LENS_R := 0.38
const LENS_RIM := Color("c3b29a")
const LENS_RUST := Color(0.9, 0.34, 0.12)
## The time sign and the cat.
const SIGN_AT := Vector3(1.1, 2.4, -0.55)
const CAT_AT := Vector3(-2.35, KitchenSet.TABLE_TOP + 0.78, -0.55)
## Ripples: how many rings, how long one lives (s), how far it spreads (m).
const RIPPLES := 3
## A ripple's first alpha, and the size of a ring that is not there (its MultiMesh slot is shrunk to nothing).
const RIPPLE_ALPHA := 0.85
const GONE := 0.0001
const RIPPLE_LIFE := 1.6
const RIPPLE_REACH := 0.9
const BUBBLES := 10
## A ripple ring (radius 1) is this many flat dashes, each this long (m): long enough to run into the next.
const RIPPLE_DASHES := 20
const RIPPLE_DASH := 0.42

var cat: CatActor
var cat_stand: CatCrates
var bowl: GlassCup
var nail: Node3D
var nail_body: MeshInstance3D
var nail_material: ShaderMaterial
var blobs: MultiMeshInstance3D
var glints: MultiMeshInstance3D
var grains: MultiMeshInstance3D
var dry_floor: MeshInstance3D
var nail_plain: Mesh
var nail_shiny: Mesh
var bubbles: MultiMeshInstance3D
var ripples: MultiMeshInstance3D
var ripple_age: Array[float] = []
var ripple_at: Array[Vector3] = []
var ring: MeshInstance3D
var sign: TimeSign
var lens: Node3D
var night := SceneNight.new()
## What is shown now (tests): the rust, the condition, the oil, the nail's place.
var shown_rust := 0.0
var shown_bowl := RustModel.WATER
var shown_oiled := false
var shown_in_bowl := false
var shown_night := 0.0
var shown_ripples := 0
var shown_sheen := false
var shown_spots := PackedFloat32Array()   # (each rust spot's size now)
var shown_ages := PackedFloat32Array()   # (each rust spot's age now, 0 young orange .. 1 old red brown)
var _t := 0.0
var _fall := 0.0
var _was_carried := false
var _carried_x := NAN
var _last_x := NAN
var _speed := 0.0
var _sway := 0.0
var _sway_v := 0.0
var _squash := 0.0
var _squash_v := 0.0
var _fizz := 0.0
var _idle := 0.0
var _splashed := false


func build(lab: Node3D) -> void:
	KitchenSet.build(lab)
	night.attach(lab)
	bowl = GlassCup.new(BOWL_BOTTOM, BOWL_TOP, BOWL_HEIGHT, BOWL_FILL)
	bowl.name = "Bowl"
	bowl.position = KitchenSet.table_point(BOWL_X, BOWL_Z)
	lab.add_child(bowl)
	var floor_b := ArtKit.builder()
	floor_b.ao_min = 1.0
	floor_b.add_cylinder(Transform3D(Basis(), Vector3(0.0, 0.05, 0.0)), BOWL_BOTTOM + 0.025, BOWL_BOTTOM + 0.025, 0.03, 24, DRY_FLOOR, true)
	dry_floor = ArtKit.instance(floor_b.commit())
	dry_floor.name = "DryFloor"
	bowl.add_child(dry_floor)
	grains = MultiMeshInstance3D.new()
	grains.name = "SaltGrains"
	grains.multimesh = MultiMesh.new()
	grains.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	grains.multimesh.mesh = _grain_mesh()
	grains.multimesh.instance_count = SALT_GRAINS
	grains.material_override = ArtKit.lit_material()
	grains.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bowl.add_child(grains)
	for i in SALT_GRAINS:
		var a := TAU * fposmod(i * 0.618034, 1.0)
		var d := (BOWL_BOTTOM - 0.2) * (0.15 + 0.8 * fposmod(i * 0.37 + 0.1, 1.0))
		grains.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a).scaled(Vector3(1, 0.7, 1)), Vector3(cos(a) * d, 0.09, sin(a) * d * 0.7)))
	bubbles = MultiMeshInstance3D.new()
	bubbles.name = "Bubbles"
	bubbles.multimesh = MultiMesh.new()
	bubbles.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	bubbles.multimesh.mesh = _bubble_mesh()
	bubbles.multimesh.instance_count = BUBBLES
	bubbles.material_override = ArtKit.lit_material()
	bubbles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bowl.add_child(bubbles)
	ripples = MultiMeshInstance3D.new()
	ripples.name = "Ripples"
	ripples.multimesh = MultiMesh.new()
	ripples.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	ripples.multimesh.use_colors = true
	ripples.multimesh.mesh = _ripple_mesh()
	ripples.multimesh.instance_count = RIPPLES
	ripples.material_override = GlassCup._see_through(GlassCup.CLOUD_PRIORITY + 1)
	ripples.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ripples.visible = false
	bowl.add_child(ripples)
	for i in RIPPLES:
		ripple_age.append(-1.0)
		ripple_at.append(Vector3.ZERO)
		ripples.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * GONE), Vector3.ZERO))
	ring = ArtKit.instance(_ring_mesh())
	ring.name = "BowlRing"
	ring.position = KitchenSet.table_point(BOWL_X, BOWL_Z) + Vector3.UP * 0.012
	lab.add_child(ring)
	nail = Node3D.new()
	nail.name = "Nail"
	lab.add_child(nail)
	nail_material = ArtKit.lit_material().duplicate()
	nail_plain = _nail_mesh(false)
	nail_shiny = _nail_mesh(true)
	nail_body = ArtKit.instance(nail_plain, nail_material)
	nail_body.name = "NailBody"
	nail.add_child(nail_body)
	blobs = MultiMeshInstance3D.new()
	blobs.name = "Rust"
	blobs.multimesh = MultiMesh.new()
	blobs.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	blobs.multimesh.use_colors = true
	blobs.multimesh.mesh = _blob_mesh()
	blobs.multimesh.instance_count = BLOBS
	blobs.material_override = ArtKit.lit_material()
	blobs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nail.add_child(blobs)
	glints = MultiMeshInstance3D.new()
	glints.name = "Glints"
	glints.multimesh = MultiMesh.new()
	glints.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	glints.multimesh.mesh = _glint_mesh()
	glints.multimesh.instance_count = GLINTS
	glints.material_override = ArtKit.lit_material()
	glints.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glints.visible = false
	nail.add_child(glints)
	sign = TimeSign.new(SIGN_AT.y - KitchenSet.TABLE_TOP)
	sign.position = SIGN_AT
	lab.add_child(sign)
	lens = Node3D.new()
	lens.name = "LensRim"
	lens.position = KitchenSet.table_point(LENS_AT.x, LENS_AT.y)
	lens.visible = false
	lab.add_child(lens)
	lens.add_child(ArtKit.instance(_lens_mesh()))
	cat = CatActor.new(BreadCat.new())
	cat.name = "Cat"
	lab.add_child(cat)
	cat.look_target = nail
	var side := maxf(cat.look.footprint.x, cat.look.footprint.y)
	cat_stand = CatCrates.new(Vector2(side, side))
	lab.add_child(cat_stand)
	cat.stand(CAT_AT)
	cat.advance(0.0)
	cat_stand.fit(cat, KitchenSet.TABLE_TOP)


## Where the nail's tip is (world) in the bowl, and its middle.
static func tip_point() -> Vector3:
	return KitchenSet.table_point(BOWL_X + TIP_OFF, BOWL_Z) + Vector3.UP * 0.1


static func lean_dir() -> Vector3:
	var a := deg_to_rad(LEAN_DEG)
	return Vector3(sin(a), cos(a), 0.0)


static func nail_in_bowl() -> Vector3:
	return tip_point() + lean_dir() * (LENGTH * 0.5)


static func nail_on_table() -> Vector3:
	return KitchenSet.table_point(START_X, NAIL_Z) + Vector3.UP * LIE_Y


static func carried_point(x: float) -> Vector3:
	var near := clampf(1.0 - (absf(x - BOWL_X) - CATCH) / LIFT_FROM, 0.0, 1.0)
	return KitchenSet.table_point(x, NAIL_Z) + Vector3.UP * (LIE_Y + CARRY_UP + LIFT * smoothstep(0.0, 1.0, near))


static func in_bowl_at(x: float) -> bool:
	return absf(x - BOWL_X) <= CATCH


## Poses everything: the bowl's content (RustModel.DRY / WATER / SALT), the oil, whether the nail is in the bowl. `carried_x` is the table x where the nail is held (NAN not held), `rust` 0..1.
func show(bowl_now: float, oiled: bool, in_bowl: bool, carried_x: float, rust: float, clock: FastClock, lens_on: bool) -> void:
	var carried := not is_nan(carried_x)
	if carried:
		_fall = 0.0
		_splashed = false
	elif in_bowl and _was_carried:
		_fall = FALL
		_squash_v -= PRESS_LET_GO
	elif not in_bowl and _was_carried:
		_squash_v -= PRESS_LET_GO   # (let go on the table: it presses down)
	_was_carried = carried
	_carried_x = carried_x
	shown_in_bowl = in_bowl and not carried
	shown_bowl = bowl_now
	shown_oiled = oiled
	shown_rust = clampf(rust, 0.0, 1.0)
	var wet := bowl_now != RustModel.DRY
	bowl.water.visible = wet
	var tint := SALT_WATER if bowl_now == RustModel.SALT else Color.WHITE
	bowl.water_material.albedo_color = tint.lerp(WATER_RUSTY, shown_rust * WATER_TAKES if wet else 0.0)
	grains.visible = bowl_now == RustModel.SALT
	dry_floor.visible = not wet
	shown_sheen = oiled and shown_rust < GLINTS_UNTIL
	nail_body.mesh = nail_shiny if shown_sheen else nail_plain
	ring.visible = carried or not in_bowl
	lens.visible = lens_on
	shown_night = clock.night()
	night.set_amount(shown_night)
	sign.show_clock(clock)
	_pose_nail()
	_pose_rust()
	_pose_glints()


func _pose_nail() -> void:
	var s := Vector3(1.0 - _squash * SQUASH_WIDTH, 1.0 + _squash, 1.0 - _squash * SQUASH_WIDTH)
	if not is_nan(_carried_x):
		nail.position = carried_point(_carried_x)
		nail.rotation = Vector3(0.0, 0.0, -deg_to_rad(CARRY_TILT_DEG) + _sway)
		nail.scale = Vector3.ONE
	elif shown_in_bowl or _fall > 0.0:
		nail.position = nail_in_bowl() + Vector3.UP * _fall
		var bob := BOB * sin(_t * BOB_RATE) if _fall <= 0.0 else 0.0
		nail.position.y += bob
		nail.rotation = Vector3(0.0, 0.0, -deg_to_rad(LEAN_DEG) + _sway)
		nail.scale = Vector3.ONE
	else:
		nail.position = nail_on_table() + Vector3.UP * (-_squash * SQUASH_SINK)
		nail.rotation = Vector3(0.0, 0.0, -PI * 0.5)
		nail.scale = s
	nail.rotation.y = 0.0
	var iron_tint := Vector3.ONE.lerp(BASE_RUSTY, WASH_SHARE * smoothstep(WASH_FROM, 1.0, shown_rust))
	if shown_oiled:
		iron_tint = iron_tint * OIL_TINT
	nail_material.set_shader_parameter("tint", Color(iron_tint.x, iron_tint.y, iron_tint.z, 1.0))


## How far up the nail (m from its tip) the water's surface stands while it is in the bowl.
static func water_line() -> float:
	return (BOWL_FILL - 0.1) / lean_dir().y


## When (as a share of ONSET_SPREAD) a blot `along` m from the tip starts: the ones in the water first, from the tip
## up to the surface, then the ones above it up to the head (a blot's own jitter `jitter` 0..1 moves it a little).
static func onset_share(along: float, jitter: float) -> float:
	var wet := water_line()
	var s := SUBMERGED_SHARE * along / wet if along < wet else SUBMERGED_SHARE + (1.0 - SUBMERGED_SHARE) * (along - wet) / (LENGTH - wet)
	return clampf(s + ONSET_JITTER * (jitter - 0.5), 0.0, 1.0)


## How far up the nail (m from its tip) blot `i` sits (a few are on the head's face: the very top).
static func blob_along(i: int) -> float:
	if i % 11 == 0:
		return LENGTH
	var u := fposmod(i * 0.618034, 1.0)
	return lerpf(0.05, LENGTH - HEAD_H - 0.04, u)


## Each blob grows from its own onset (the rust climbs the nail from the tip: the part in the water first, up to
## the head), its colour from a young orange to an old red brown as the blot ages (rust since its onset).
func _pose_rust() -> void:
	shown_spots.resize(BLOBS)
	shown_ages.resize(BLOBS)
	for i in BLOBS:
		var v := fposmod(i * 0.381966 + 0.13, 1.0)
		var y := blob_along(i) - LENGTH * 0.5
		var onset := ONSET_SPREAD * onset_share(blob_along(i), fposmod(i * 0.7548776662, 1.0))
		var grow := smoothstep(onset, onset + GROW_SPAN, shown_rust)
		var a := -1.9 + 3.8 * v
		var r := SHAFT_R * 0.78
		var size := (0.03 + 0.04 * fposmod(i * 0.29, 1.0)) * BLOB_GROWN * grow   # (from nothing: a spot never pops in)
		var at := Vector3(sin(a) * r, y, cos(a) * r)
		var basis := Basis(Vector3.UP, a) * Basis.from_scale(Vector3(size * 1.2, size * 1.1, size * 0.45))
		if i % 11 == 0:   # (a few on the head's face)
			at = Vector3(cos(a) * HEAD_R * 0.7 * fposmod(i * 0.41, 1.0), LENGTH * 0.5 - HEAD_H * 0.4, sin(a) * HEAD_R * 0.7)
			basis = Basis.from_scale(Vector3(size * 1.3, size * 0.6, size * 1.3))
		if grow <= 0.001:
			basis = Basis.from_scale(Vector3.ONE * 0.0001)
		blobs.multimesh.set_instance_transform(i, Transform3D(basis, at))
		shown_spots[i] = basis.get_scale().x
		var shade := fposmod(i * 0.43, 1.0)
		var age := smoothstep(0.0, AGE_SPAN, shown_rust - onset)
		shown_ages[i] = age
		var c := BLOB_YOUNG.lerp(BLOB_OLD, clampf(age * 0.9 + (shade - 0.5) * 0.25 * age, 0.0, 1.0))
		blobs.multimesh.set_instance_color(i, c)
	blobs.visible = shown_rust > 0.01


## Glints on the oiled nail (blinking), none on a bare one.
func _pose_glints() -> void:
	glints.visible = shown_oiled and shown_rust < GLINTS_UNTIL
	for i in GLINTS:
		var phase := fposmod(_t * 0.9 + i * 0.37, 1.0)
		var k := sin(phase * PI)
		var y := lerpf(-LENGTH * 0.3, LENGTH * 0.3, fposmod(i * 0.618, 1.0))
		glints.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (0.3 + 0.9 * k * k)), Vector3(0.0, y, SHAFT_R + 0.02)))


## The props' clock: the sway and the press settle, the nail drops in, ripples and bubbles, the
## cat watches.
func advance(delta: float) -> void:
	_t += delta
	var carried := not is_nan(_carried_x)
	if carried:
		if not is_nan(_last_x) and delta > 0.0:
			var v := (_carried_x - _last_x) / delta
			_speed = lerpf(_speed, v, SPEED_BLEND)
		_last_x = _carried_x
	else:
		_speed = 0.0
		_last_x = NAN
	# The pendulum: pushed by the drag's speed, it trails behind (head swings against the way it goes).
	var target := clampf(_speed * SWAY_PER_SPEED * SWAY_SHARE, -SWAY_MAX, SWAY_MAX) if carried else 0.0
	_sway_v += (-SWAY_K * (_sway - target) - SWAY_DAMP * _sway_v) * delta
	_sway += _sway_v * delta
	_squash_v += (-SPRING_K * _squash - SPRING_DAMP * _squash_v) * delta
	_squash += _squash_v * delta
	if _fall > 0.0:
		_fall = maxf(_fall - delta * FALL_SPEED, 0.0)
		if _fall <= 0.0 and not _splashed:
			_splashed = true
			_squash_v -= PRESS_LAND
			_sway_v += LAND_ROCK   # (it settles against the bowl's side: a little rock)
			_fizz = 1.0
			if shown_bowl != RustModel.DRY:
				_ripple()
				_ripple()
	_fizz = maxf(_fizz - delta * BUBBLE_FADE, 0.0)
	# A ripple never stops in water: a slow ring now and then.
	if shown_in_bowl and shown_bowl != RustModel.DRY:
		_idle += delta
		if _idle > IDLE_RIPPLE_S:
			_idle = 0.0
			_ripple()
	shown_ripples = 0
	for i in RIPPLES:
		if ripple_age[i] < 0.0:
			continue
		ripple_age[i] += delta
		var k := ripple_age[i] / RIPPLE_LIFE
		if k >= 1.0:
			ripple_age[i] = -1.0
			ripples.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * GONE), Vector3.ZERO))
			continue
		shown_ripples += 1
		var reach := RIPPLE_REACH * sqrt(k) + 0.05
		ripples.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(reach, 1.0, reach * 0.9)), ripple_at[i]))
		ripples.multimesh.set_instance_color(i, Color(1, 1, 1, (1.0 - k) * RIPPLE_ALPHA))
	ripples.visible = shown_ripples > 0
	_move_bubbles()


## A ring spreads from where the nail meets the water.
func _ripple() -> void:
	for i in RIPPLES:
		if ripple_age[i] < 0.0:
			ripple_age[i] = 0.0
			var at := tip_point() - bowl.position + lean_dir() * ((BOWL_FILL - 0.1) / lean_dir().y)
			ripple_at[i] = Vector3(at.x, BOWL_FILL + 0.004, at.z)
			return


func _move_bubbles() -> void:
	var n := ceili(_fizz * BUBBLES) if shown_in_bowl and shown_bowl != RustModel.DRY else 0
	bubbles.multimesh.visible_instance_count = n
	bubbles.visible = n > 0
	if n == 0:
		return
	var base := tip_point() - bowl.position
	var dir := lean_dir()
	for i in BUBBLES:
		var u := fposmod(i * 0.618034, 1.0)
		var phase := fposmod(_t * (0.5 + 0.3 * fposmod(i * 0.37, 1.0)) + i * 0.173, 1.0)
		var along := LENGTH * 0.12 + u * (BOWL_FILL - 0.1) / dir.y * 0.8
		var p := base + dir * along
		var rise := phase * (BOWL_FILL - 0.08 - p.y)
		var size := 0.035 + 0.03 * fposmod(i * 0.29, 1.0)
		bubbles.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size),
			Vector3(p.x + 0.05 + 0.025 * sin(_t * 3.0 + i), p.y + rise, p.z + 0.04)))


# --- meshes -------------------------------------------------------------------------------------------

## The nail (its middle at the origin, head up): a flat round head, a shaft and a pointed tip; `shiny`: with the oil's sheen on it
## (a long pale streak down the shaft's front and a short one on the head).
static func _nail_mesh(shiny: bool) -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.85
	b.ao_height = 0.5
	var top := LENGTH * 0.5
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, top - HEAD_H, 0.0)), HEAD_R, HEAD_R * 0.93, HEAD_H, 18, METAL_HEAD, true, METAL_GLINT)
	b.ao_min = 0.9
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, -top + TIP, 0.0)), SHAFT_R, SHAFT_R, LENGTH - TIP - HEAD_H, 10, METAL)
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, -top, 0.0)), 0.012, SHAFT_R, TIP, 10, METAL)
	if shiny:
		b.ao_min = 1.0
		b.add_rounded_box(Transform3D(Basis(), Vector3(-SHAFT_R * 0.35, -0.05, SHAFT_R * 0.97)), Vector3(0.022, LENGTH * 0.62, 0.01), 0.0, 1, SHEEN)
		b.add_rounded_box(Transform3D(Basis(), Vector3(-SHAFT_R * 0.35, 0.36, SHAFT_R * 0.97)), Vector3(0.022, 0.12, 0.01), 0.0, 1, SHEEN)
		b.add_rounded_box(Transform3D(Basis(), Vector3(-HEAD_R * 0.45, LENGTH * 0.5 - 0.005, HEAD_R * 0.3)), Vector3(0.1, 0.012, 0.05), 0.0, 1, SHEEN)
	return b.commit()


## A rust blot (unit size, flattened by the instance): a pale ball the instance colours.
static func _blob_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.add_sphere(Transform3D(), 1.0, 4, 10, Color.WHITE)
	return b.commit()


static func _bubble_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.add_sphere(Transform3D(), 1.0, 3, 8, Color("fffbe8"))
	return b.commit()


static func _grain_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.add_rounded_box(Transform3D(), Vector3(0.12, 0.08, 0.12), 0.0, 1, GRAIN)
	return b.commit()


## A glint: a four-point star standing on the nail's front (two thin crossed bars).
static func _glint_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.add_rounded_box(Transform3D(), Vector3(0.13, 0.02, 0.012), 0.0, 1, Color.WHITE)
	b.add_rounded_box(Transform3D(), Vector3(0.02, 0.13, 0.012), 0.0, 1, Color.WHITE)
	b.add_sphere(Transform3D(Basis(), Vector3(0.0, 0.0, 0.004)), 0.035, 2, 6, Color.WHITE)
	return b.commit()


## The ring round the bowl as a closed outline of points (world), `at` its middle (the dashes' reach included).
static func ring_outline(at: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	var reach := DASH.length() * 0.5
	for k in RING_POINTS:
		var a := TAU * k / RING_POINTS
		out.append(at + Vector3(cos(a) * (RING_R + reach), 0.0, sin(a) * (RING_R * RING_DEPTH + reach)))
	return out


## One thin ring of radius 1 on the water (a ripple): many short flat dashes close together, white.
static func _ripple_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.flat = false
	for k in RIPPLE_DASHES:
		var a := TAU * k / RIPPLE_DASHES
		b.add_rounded_box(Transform3D(Basis(Vector3.UP, -a + PI * 0.5), Vector3(cos(a), 0.0, sin(a))), Vector3(RIPPLE_DASH, 0.008, 0.05), 0.0, 0, Color.WHITE)
	return b.commit()


static func _ring_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	var dashes := 18
	for k in dashes:
		var a := TAU * k / dashes
		var at := Vector3(cos(a) * RING_R, 0.0, sin(a) * RING_R * RING_DEPTH)
		b.add_rounded_box(Transform3D(Basis(Vector3.UP, -a + PI * 0.5), at), Vector3(DASH.x, 0.012, DASH.y), 0.0, 0, RING)
	return b.commit()


## The lens rim (its foot at the origin, facing +z): a ring of short bars on a little stand, red powder blots
## on it and a small heap of the powder on the table under it.
static func _lens_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.85
	var mid := Vector3(0.0, LENS_R + 0.14, 0.0)
	var n := 22
	for k in n:
		var a := TAU * k / n
		var at := mid + Vector3(cos(a) * LENS_R, sin(a) * LENS_R, 0.0)
		b.add_rounded_box(Transform3D(Basis(Vector3.BACK, a + PI * 0.5), at), Vector3(0.2, 0.075, 0.1), 0.0, 0, LENS_RIM)
	b.add_rounded_box(Transform3D(Basis(), Vector3(0.0, 0.07, 0.0)), Vector3(0.6, 0.14, 0.3), 0.0, 0, Color("8a6a4a"))
	b.ao_min = 1.0
	for k in 15:   # the red powder
		var a := 0.4 + k * 0.9
		var at := mid + Vector3(cos(a) * LENS_R, sin(a) * LENS_R, 0.065)
		var s := 0.035 + 0.03 * fposmod(k * 0.37, 1.0)
		b.add_sphere(Transform3D(Basis.from_scale(Vector3(s * 1.4, s * 1.0, s * 0.6)), at), 1.0, 3, 6, LENS_RUST.lerp(Color(0.6, 0.2, 0.08), fposmod(k * 0.41, 1.0) * 0.6))
	for k in 7:    # (the heap under it)
		var at := Vector3(-0.2 + 0.07 * k, 0.03 + 0.02 * (k % 2), 0.28 + 0.06 * sin(k * 1.7))
		b.add_sphere(Transform3D(Basis.from_scale(Vector3(1.3, 0.8, 1.0)), at), 0.05, 3, 6, LENS_RUST.lerp(Color(0.6, 0.2, 0.08), fposmod(k * 0.3, 1.0) * 0.5))
	return b.commit()
