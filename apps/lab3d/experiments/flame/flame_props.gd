## The 불꽃 색 lab's props (#167; Curie Island's twelfth spot, the big scene, docs/islands/curie-missions.md 12; the approved
## mockup's scene): meshes only, posed from the model, the pour's clock and the lens's light by advance(). The lab stands
## on the rainbow lighthouse's lantern deck (its floor at y = 0, the island's corner TOWER_H below it):
## - the deck: the tower's rainbow bands down to the island, the railing at the back, two lantern posts and the roof's red
##   rim, a painted ring round the brass brazier and its coal bed (one mesh);
## - the lighthouse fire: five tongues (fire_flame.gdshader, one MultiMesh) that always flicker; a powder landing at their
##   foot turns them to its colour from the foot up (two palettes, `spread`) and flares them (`flare`), sparks fly up
##   (SPARKS) and a few embers always rise (EMBERS): one MultiMesh of balls (flame_spark.gdshader);
## - the powder jars on a stand at the fire's right (salt, copper powder, firework powder; their glass one see-through mesh);
## - the long spoon the bread cat holds over the fire's left from its crates; tapped, it tips (BubbleProps' tilt curve),
##   the powder falls in grains (one MultiMesh, the heap on the spoon one more instance) and lands at the fire's foot;
## - stage 3's order: three lanterns hanging under the roof's rim at the right (yellow, green, red), lit one by one as the
##   powders go in in order, swaying a little all the time.
## The bread cat (CatActor) on crates (CatCrates) holds the spoon by its handle, looks at the fire, cheers a change of
## colour and tilts its head at a mystery flame or a miss. The lens (and the piece) are FlameGame's. No human hand, ever.
## Visual only: nothing the model or the mission reads.
class_name FlameProps
extends RefCounted

const FLAME_SHADER := preload("res://experiments/fire/fire_flame.gdshader")
const SPARK_SHADER := preload("res://experiments/flame/flame_spark.gdshader")

## How far below the deck the island's ground is (m: the lantern deck at the tower's top), the deck's radius, the island's
## corner round this point (on the ground).
const TOWER_H := 7.0
const DECK_R := 4.6
const WORLD_CENTER := Vector3(0.0, 0.0, -2.0)
## The brazier: its coal bed's top over the deck and its radius.
const BED := 1.05
const BED_R := 0.78
const BRASS := Color("e0a93c")
const COAL := Color("3a2418")
const EMBER := Color("ff8a3c")
const BED_TOP := Color("4a2c1c")
const DECK := Color("f7f2e6")
const DECK_TOP := Color("fbf7ee")
## The fire's tongues in the order they are drawn (the tallest last, in front): [x, size, clock offset, glow share,
## how much faster its clock runs]; the quad (width, height: the drop's foot at a tenth of its height).
const TONGUES := [[-0.45, 1.15, 4.1, 0.25, 0.21], [0.46, 1.2, 5.3, 0.25, 0.28], [-0.24, 1.7, 1.3, 0.45, 0.07],
	[0.25, 1.8, 2.7, 0.45, 0.14], [0.0, 2.3, 0.0, 1.0, 0.0]]
const QUAD := Vector2(0.6, 1.0)
## How much the tongues breathe (a share of their size) and how fast (rad/s: their height, their width), and where the cat
## looks (the flame's middle, m over the coal bed).
const TONGUE_BREATHE := 0.05
const TONGUE_RATES := Vector2(3.1, 8.3)
const FLAME_MIDDLE := 0.8
## The flame's palettes (sRGB): rim, mid, core, glow. A wood fire, then each powder's colour, and the lit lighthouse's.
const ORANGE := [Color(0.98, 0.32, 0.04), Color(1.0, 0.56, 0.12), Color(1.0, 0.86, 0.55), Color(1.0, 0.50, 0.18)]
const YELLOW := [Color(1.0, 0.86, 0.0), Color(1.0, 1.0, 0.30), Color(1.0, 1.0, 0.88), Color(1.0, 0.96, 0.30)]
const GREEN := [Color(0.02, 0.70, 0.40), Color(0.30, 0.95, 0.42), Color(0.86, 1.0, 0.80), Color(0.30, 1.0, 0.55)]
const RED := [Color(0.86, 0.04, 0.14), Color(1.0, 0.20, 0.22), Color(1.0, 0.74, 0.64), Color(1.0, 0.26, 0.28)]
const RAINBOW := [Color(0.92, 0.10, 0.18), Color(0.25, 0.92, 0.42), Color(1.0, 0.95, 0.40), Color(1.0, 0.95, 0.85)]
const PALETTES := {FlameModel.Hue.ORANGE: ORANGE, FlameModel.Hue.YELLOW: YELLOW, FlameModel.Hue.GREEN: GREEN, FlameModel.Hue.RED: RED}
const PALETTE_KEYS := ["rim", "mid", "core", "glow"]
## A new colour climbs the flame in SPREAD_S; a landing flares it to 1, dying away at FLARE_DECAY (1/s); the lit lighthouse
## turns the fire rainbow once its light is past RAINBOW_FROM, with a smaller flare.
const SPREAD_S := 0.55
const FLARE_DECAY := 2.2
const RAINBOW_FROM := 0.2
const RAINBOW_FLARE := 0.8
## The powders (the condition buttons' pictures have the same): salt (white), copper powder (a 10-won coin's colour),
## firework powder (red).
const POWDERS := {FlameModel.SALT: BubbleProps.SODA_WHITE, FlameModel.COPPER: Color("c8794a"), FlameModel.FIREWORK: Color("e2333d")}
## The jars' stand (its middle, size), the first jar's x and the gap between them, their z.
const STAND_AT := Vector3(1.85, 0.32, 0.7)
const STAND_SIZE := Vector3(1.35, 0.64, 0.55)
const JAR_X := 1.42
const JAR_GAP := 0.43
const JAR_Z := 0.7
const JAR_GLASS := Color(0.86, 0.95, 1.0, 0.25)
const LID := ArtPalette.WOOD_GRAIN
## The long spoon: its bowl's resting place over the fire's left, the handle's length, where the cat holds it (m along the
## handle), how far left of the grip the cat's feet are; its bob while held (m, rad/s).
const SPOON_AT := Vector3(-0.66, 2.0, 0.25)
const HANDLE := 1.75
const GRIP := 1.25
const CAT_FROM := 0.75
const CAT_LEAN_MAX := 40.0
const SPOON_BOB := 0.03
const SPOON_BOB_RATE := 2.1
## The grains (MultiMesh; one more instance: the heap on the spoon) and their size; the heap's scale (a grain's).
const GRAINS := 14
const GRAIN_R := 0.04
const HEAP := Vector3(5.0, 2.75, 4.0)
## The grain whose landing is the powder's landing: most of the powder is in before the flame changes and the sparks fly,
## so few grains are still falling with them (the drawn balls stay within PARTICLES_MAX).
const LANDING_GRAIN := 10
## The sparks of a landing (each lives SPARK_LIFE s, scaled by its seed) and the embers always rising (EMBER_RATE loops a
## second).
const SPARKS := 18
const EMBERS := 6
const SPARK_LIFE := 1.0
const SPARK_G := 2.6
## A spark's speed out of the fire (m/s: sideways at most, up at least, front-back at most; up to SPARK_RISE more upwards)
## and its size; an ember's size and how high it rises (m) before it is gone.
const SPARK_SPEED := Vector3(2.3, 2.2, 0.9)
const SPARK_RISE := 1.8
const SPARK_SIZE := 0.08
const EMBER_SIZE := 0.035
const EMBER_RISE := 2.4
const EMBER_RATE := 0.55
## The most balls (falling grains, the heap, sparks, embers) drawn at once (the plan's particle budget).
const PARTICLES_MAX := 32
## The cat's cheer and puzzled head tilt (rad) and how fast it eases there (1/s).
const PUZZLE_TILT := 0.28
const TILT_RATE := 2.6
## Stage 3's lanterns: where they hang (their tops under the roof's rim), their string's length, their radius, the gap
## between them, how much and how fast they sway (rad, rad/s), how pale an unlit one is.
const LANTERN_TOP := Vector3(2.35, 4.4, -2.1)
const LANTERN_GAP := 0.55
const LANTERN_STRING := 0.55
const LANTERN_R := 0.17
const LANTERN_SWAY := 0.06
const LANTERN_SWAY_RATE := 1.4
const LANTERN_PALE := 0.65
## A lantern lights up (and goes out) over LANTERN_ON_S (2026-12-06; no one-frame change): its colour rises from the pale one,
## it swells a little on the way (LANTERN_POP, a share of its radius) and a soft halo (LANTERN_HALO times its radius, one
## flat mesh) rises with it.
const LANTERN_ON_S := 0.8
const LANTERN_POP := 0.22
const LANTERN_HALO := 2.6

var lab: Node3D
var cat: CatActor
var crates: CatCrates
var tongues: MultiMeshInstance3D
var flame_material: ShaderMaterial
## Where the cat looks (the flame's middle).
var flame_mark: Node3D
var spoon: Node3D
var grains: MultiMeshInstance3D
var sparks: MultiMeshInstance3D
var lanterns: Node3D
var lantern_mesh: MeshInstance3D
var lantern_halo: MeshInstance3D

## The powder on the spoon; what is shown now (tests): the palettes (old, new), how far the new one has climbed, the flare,
## the spoon's tilt, the tallest tongue's scale, the sparks drawn, the lanterns lit and their sway.
var powder := FlameModel.SALT
var palette_from: Array = ORANGE
var palette_to: Array = ORANGE
var spread := 1.0
var flare := 0.0
var shown_tilt := 0.0
var shown_tongue := Vector3.ONE
var shown_sparks := 0
var shown_grains := 0
var shown_ember := Vector3.ZERO
var shown_lit := -1
var shown_sway := 0.0
## How lit each lantern is now (0 pale .. 1 lit; tests) and where they are going.
var lamps := [0.0, 0.0, 0.0]
var _lamp_to := [0.0, 0.0, 0.0]
var _snap_lamps := true
var _lamps_drawn := ""
var rainbow := false
var _t := 0.0
var _burst_t := -INF
var _burst_color := Color.WHITE
var _seeds: Array[Vector4] = []
var _heap := true
var _cheered := ""
var _tilt := 0.0


func build(parent: Node3D) -> void:
	lab = parent
	parent.add_child(ArtKit.make_environment())
	var ground := Node3D.new()
	ground.name = "Ground"
	ground.position = Vector3.DOWN * TOWER_H
	parent.add_child(ground)
	var definition: Variant = parent.get("definition")
	ArtKit.build_island(ground, WORLD_CENTER, Callable(), definition.id() if definition is ExperimentDefinition else "")
	var deck := ArtKit.instance(_deck_mesh())
	deck.name = "Deck"
	parent.add_child(deck)
	parent.add_child(ArtKit.instance(_jars_mesh()))
	parent.add_child(ArtKit.instance(_jar_glass_mesh(), BubbleProps.see_through(2)))
	flame_material = ShaderMaterial.new()
	flame_material.shader = FLAME_SHADER
	flame_material.render_priority = 1
	flame_material.set_shader_parameter("aspect", QUAD.x / QUAD.y)
	flame_material.set_shader_parameter("per_instance", true)
	var quad := QuadMesh.new()
	quad.size = QUAD
	quad.center_offset = Vector3(0.0, QUAD.y * 0.5, 0.0)
	tongues = BubbleProps.multi("Tongues", quad, 0, flame_material)
	tongues.multimesh.use_custom_data = true   # (before it has instances)
	tongues.multimesh.instance_count = TONGUES.size()
	for i in TONGUES.size():
		var spec: Array = TONGUES[i]
		tongues.multimesh.set_instance_custom_data(i, Color(float(spec[2]), float(spec[3]), float(spec[4]), 0.0))
	parent.add_child(tongues)
	flame_mark = Node3D.new()
	flame_mark.name = "FlameMark"
	flame_mark.position = Vector3(0.0, BED + FLAME_MIDDLE, 0.0)
	parent.add_child(flame_mark)
	sparks = _multi("Sparks", SPARKS + EMBERS, SPARK_SHADER)
	parent.add_child(sparks)
	grains = _multi("Grains", GRAINS + 1, null)
	grains.material_override = ArtKit.lit_material()
	parent.add_child(grains)
	spoon = Node3D.new()
	spoon.name = "Spoon"
	parent.add_child(spoon)
	spoon.add_child(ArtKit.instance(_spoon_mesh()))
	lanterns = Node3D.new()
	lanterns.name = "Lanterns"
	lanterns.position = LANTERN_TOP
	parent.add_child(lanterns)
	lantern_mesh = MeshInstance3D.new()
	lantern_mesh.material_override = ArtKit.lit_material()
	lantern_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lanterns.add_child(lantern_mesh)
	lantern_halo = MeshInstance3D.new()
	lantern_halo.name = "LanternHalo"
	var halo_material := StandardMaterial3D.new()
	halo_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_material.vertex_color_use_as_albedo = true
	halo_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	halo_material.no_depth_test = false
	lantern_halo.material_override = halo_material
	lantern_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lanterns.add_child(lantern_halo)
	var rng := RandomNumberGenerator.new()
	rng.seed = 167
	for i in SPARKS:
		_seeds.append(Vector4(rng.randf_range(-1.0, 1.0), rng.randf_range(0.6, 1.0), rng.randf_range(-1.0, 1.0), rng.randf_range(0.75, 1.25)))
	cat = CatActor.new(BreadCat.new())
	cat.name = "Cat"
	parent.add_child(cat)
	cat.look_target = flame_mark
	var side := maxf(cat.look.footprint.x, cat.look.footprint.y)
	crates = CatCrates.new(Vector2(side, side))
	parent.add_child(crates)
	_show_lanterns(0, false)
	advance(0.0, -1.0, FlameModel.new(), 0.0)


func _multi(node_name: String, count: int, shader: Shader) -> MultiMeshInstance3D:
	var mmi := BubbleProps.multi(node_name, BubbleProps.sphere_mesh(Color.WHITE, 1.0), 0, null)
	mmi.multimesh.use_colors = true   # (before it has instances)
	mmi.multimesh.instance_count = count
	if shader != null:
		var m := ShaderMaterial.new()
		m.shader = shader
		m.render_priority = 3
		mmi.material_override = m
	_hide_all(mmi.multimesh, count)
	return mmi


# --- what the lab says ---------------------------------------------------------------------------

## The powder on the spoon (a condition): the heap on it in its colour.
func set_powder(p: float) -> void:
	powder = p
	_heap = true


## The run's start: the fire in the model's colour at once, the spoon full and level, no sparks, the cat calm.
func reset(m: FlameModel) -> void:
	palette_from = PALETTES[m.hue()]
	palette_to = palette_from
	spread = 1.0
	flare = 0.0
	rainbow = false
	_burst_t = -INF
	_heap = true
	_cheered = ""
	cat.head_tilt = 0.0
	_tilt = 0.0


## The spoon is filled again (the run goes on: stage 3's next powder).
func refill() -> void:
	_heap = true


## The powder lands at the fire's foot: the old colours stay above, the new climb from the foot; sparks fly.
func land(hue: FlameModel.Hue) -> void:
	_new_palette(PALETTES[hue], 1.0)


## The flame's colours now (the old palette with the new one as far as it has climbed: the share at the foot).
func shown_palette() -> Array:
	if spread >= 1.0:
		return palette_to
	var out := []
	for i in PALETTE_KEYS.size():
		out.append((palette_from[i] as Color).lerp(palette_to[i], spread))
	return out


func _new_palette(palette: Array, flare_to: float) -> void:
	palette_from = shown_palette()
	palette_to = palette
	spread = 0.0
	flare = flare_to
	_burst_t = _t
	_burst_color = (palette[1] as Color).lightened(0.1)


## The finished round's look: the rainbow fire, the spoon level and empty, the three lanterns lit.
func finish_pose(m: FlameModel) -> void:
	reset(m)
	palette_from = RAINBOW
	palette_to = RAINBOW
	rainbow = true
	_heap = false
	_cheered = FlameModel.LIT
	_snap_lamps = true
	advance(0.0, -1.0, m, 1.0)


# --- one frame --------------------------------------------------------------------------------------

## Poses everything for `delta` s: `pour_t` the seconds since the cat started to pour (< 0: none), `m` the model, `light`
## the lens's light (0..1: FlameGame).
func advance(delta: float, pour_t: float, m: FlameModel, light: float) -> void:
	_t += delta
	spread = minf(1.0, spread + delta / SPREAD_S)
	flare *= exp(-FLARE_DECAY * delta)
	if light > RAINBOW_FROM and not rainbow:
		rainbow = true
		_new_palette(RAINBOW, RAINBOW_FLARE)
	_spoon(pour_t)
	_grains(pour_t)
	_fire()
	_sparks()
	_lanterns(m, delta)
	_cat(delta, m)


func _fire() -> void:
	var mm := tongues.multimesh
	for i in TONGUES.size():
		var spec: Array = TONGUES[i]
		var k: float = float(spec[1]) * (1.0 + TONGUE_BREATHE * sin(_t * TONGUE_RATES.x + float(spec[2])))
		var size := Vector3(k * (1.0 + TONGUE_BREATHE * sin(_t * TONGUE_RATES.y + float(spec[2]))), k, k)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(size), Vector3(float(spec[0]), BED - 0.1 * k + 0.02, 0.02 * i)))
		if i == TONGUES.size() - 1:
			shown_tongue = size
	flame_material.set_shader_parameter("phase", _t)
	flame_material.set_shader_parameter("spread", spread)
	flame_material.set_shader_parameter("flare", flare)
	for j in PALETTE_KEYS.size():
		flame_material.set_shader_parameter(PALETTE_KEYS[j] + "_a", _rgb(palette_from[j]))
		flame_material.set_shader_parameter(PALETTE_KEYS[j] + "_b", _rgb(palette_to[j]))


static func _rgb(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


## The spoon: held over the fire's left by the cat (a little bob), tipped by the pour's clock; the heap on it shrinks as it
## pours.
func _spoon(pour_t: float) -> void:
	var theta := BubbleProps.tilt_at(pour_t) if pour_t >= 0.0 else 0.0
	shown_tilt = theta
	spoon.position = SPOON_AT + Vector3(0.0, SPOON_BOB * sin(_t * SPOON_BOB_RATE), 0.0)
	spoon.rotation = Vector3(0.0, 0.0, theta)
	var grip := spoon.position + spoon.basis * Vector3(-GRIP, 0.0, 0.0)
	var foot := cat_point()
	cat.grab(foot, CatActor.facing(foot, grip), DiffusionProps.paw_points(grip, foot, 0.0), 0.3, CAT_LEAN_MAX)
	crates.fit(cat, 0.0)
	var spill := 0.0 if pour_t < BubbleProps.TIP_S.y else clampf((pour_t - BubbleProps.TIP_S.y) / (BubbleProps.HOLD_END - BubbleProps.TIP_S.y), 0.0, 1.0)
	if pour_t >= BubbleProps.TIP_S.y and spill >= 1.0:
		_heap = false
	var mm := grains.multimesh
	if _heap:
		var heap := Vector3(1.0 - 0.8 * spill, 1.0 - 0.9 * spill, 1.0 - 0.8 * spill) * HEAP * GRAIN_R
		mm.set_instance_transform(GRAINS, Transform3D(spoon.basis * Basis.from_scale(heap), spoon.position + spoon.basis * Vector3(0.0, 0.07, 0.0)))
		mm.set_instance_color(GRAINS, POWDERS[powder])
	else:
		mm.set_instance_transform(GRAINS, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))


## Where the cat stands (on its crates, left of the spoon's grip).
func cat_point() -> Vector3:
	return Vector3(SPOON_AT.x - GRIP - CAT_FROM, stand_height(), SPOON_AT.z)


## The crates' height: the cat's paws reach the grip as in the bubble lab.
static func stand_height() -> float:
	return SPOON_AT.y - (BubbleProps.SPOON_AT.y - BubbleProps.CAT_STAND)


## Seconds into the pour when the powder lands (its LANDING_GRAIN-th grain reaches the fire's foot).
static func land_s() -> float:
	return BubbleProps.GRAINS_FROM + BubbleProps.GRAIN_GAP * LANDING_GRAIN + BubbleProps.FALL_S


## The pour is over (the spoon back level).
static func pour_end_s() -> float:
	return BubbleProps.BACK_END


## The grains fall from the spoon's rim into the fire's foot, speeding up.
func _grains(pour_t: float) -> void:
	var mm := grains.multimesh
	shown_grains = 1 if _heap else 0
	for j in GRAINS:
		var t0 := BubbleProps.GRAINS_FROM + BubbleProps.GRAIN_GAP * j
		var u := (pour_t - t0) / BubbleProps.FALL_S
		if pour_t < 0.0 or u < 0.0 or u >= 1.0:
			mm.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		shown_grains += 1
		var th := BubbleProps.tilt_at(t0)
		var tip := SPOON_AT + Vector3(0.23 * cos(th), 0.23 * sin(th), 0.07 * sin(j * 2.3))
		var y_end := BED + 0.05
		var y := tip.y - (tip.y - y_end) * u * u
		var x := lerpf(tip.x, -0.18 + 0.05 * sin(j * 1.7), smoothstep(0.5, 1.0, u))
		mm.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3.ONE * GRAIN_R * (1.0 - 0.3 * u)), Vector3(x, y, tip.z)))
		mm.set_instance_color(j, POWDERS[powder])


## The balls drawn now (falling grains, the heap, sparks, embers).
func shown_particles() -> int:
	return shown_grains + shown_sparks + EMBERS


## The burst at a landing (SPARKS flying up and out, falling, shrinking) and a few embers always rising (EMBERS).
func _sparks() -> void:
	var mm := sparks.multimesh
	var base := Vector3(-0.1, BED + 0.15, 0.1)
	var age := _t - _burst_t
	shown_sparks = 0
	for i in SPARKS:
		var s := _seeds[i]
		var life := SPARK_LIFE * s.w
		if age < 0.0 or age > life:
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		var v := Vector3(s.x * SPARK_SPEED.x, SPARK_SPEED.y + SPARK_RISE * s.y, s.z * SPARK_SPEED.z)
		var p := base + Vector3(s.x * 0.25, 0.2 * s.y, 0.0) + v * age + Vector3.DOWN * SPARK_G * age * age
		var k := age / life
		var size := SPARK_SIZE * (1.0 - 0.6 * k)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(size, size * 1.6, size)), p))
		var c := _burst_color
		c.a = 1.0 - smoothstep(0.6, 1.0, k)
		mm.set_instance_color(i, c)
		shown_sparks += 1
	var mid := (shown_palette()[1] as Color).lightened(0.2)
	for e in EMBERS:
		var u := fposmod(_t * EMBER_RATE + e / float(EMBERS), 1.0)
		var p := Vector3(-0.35 + 0.14 * e + 0.12 * sin(_t * 2.0 + e), BED + 0.4 + EMBER_RISE * u, 0.15 + 0.1 * sin(e * 1.9))
		mm.set_instance_transform(SPARKS + e, Transform3D(Basis.from_scale(Vector3.ONE * EMBER_SIZE * (1.0 - u)), p))
		if e == 0:
			shown_ember = p
		var c := mid
		c.a = 0.9 * (1.0 - u)
		mm.set_instance_color(SPARKS + e, c)


## Stage 3's lanterns: shown for the order task, lit as far as the order has come (each rises to lit, or goes out, over
## LANTERN_ON_S), swaying a little.
func _lanterns(m: FlameModel, delta: float) -> void:
	var on := m.task() == FlameModel.ORDER
	lanterns.visible = on
	if not on:
		_snap_lamps = true
		_lamp_to = [0.0, 0.0, 0.0]
		lamps = [0.0, 0.0, 0.0]
		return
	var lit := FlameModel.SEQUENCE.size() if rainbow else m.step_count()
	shown_lit = lit
	for i in lamps.size():
		_lamp_to[i] = 1.0 if i < lit else 0.0
		lamps[i] = _lamp_to[i] if _snap_lamps else move_toward(float(lamps[i]), float(_lamp_to[i]), delta / LANTERN_ON_S)
	_snap_lamps = false
	_draw_lanterns()
	shown_sway = LANTERN_SWAY * sin(_t * LANTERN_SWAY_RATE)
	lanterns.rotation = Vector3(0.0, 0.0, shown_sway)


## The lanterns as `lamps` say, rebuilt only while one is changing.
func _draw_lanterns() -> void:
	var key := str(lamps)
	if key == _lamps_drawn and lantern_mesh.mesh != null:
		return
	_lamps_drawn = key
	var b := ArtKit.builder()
	b.ao_min = 1.0
	var halo := ArtKit.builder()
	halo.ao_min = 1.0
	var any := false
	for i in FlameModel.SEQUENCE.size():
		var full: Color = PALETTES[FlameModel.hue_of(float(FlameModel.SEQUENCE[i]))][1]
		var amount := smoothstep(0.0, 1.0, float(lamps[i]))
		var color := full.lerp(Color.WHITE, LANTERN_PALE).lerp(full, amount).lightened(0.18 * amount)
		var at := Vector3(i * LANTERN_GAP, -LANTERN_STRING, 0.0)
		var pop := 1.0 + LANTERN_POP * sin(PI * amount)
		b.add_cylinder(Transform3D(Basis(), at), 0.008, 0.008, LANTERN_STRING, 4, LID)
		b.add_sphere(Transform3D(Basis(), at), LANTERN_R * pop, 4, 10, color)
		b.add_cylinder(Transform3D(Basis(), at + Vector3.UP * (LANTERN_R - 0.03)), 0.07, 0.07, 0.06, 8, BRASS)
		if amount > 0.0:
			any = true
			var glow := full.lightened(0.35)
			glow.a = 0.7 * amount
			var rim := glow
			rim.a = 0.0
			var centre := at + Vector3(0.0, 0.0, -0.02)
			var reach := LANTERN_R * LANTERN_HALO * (0.6 + 0.4 * amount)
			for k in 16:
				var a0 := TAU * k / 16.0
				var a1 := TAU * (k + 1) / 16.0
				halo.add_triangle([centre, centre + Vector3(cos(a0), sin(a0), 0.0) * reach, centre + Vector3(cos(a1), sin(a1), 0.0) * reach], [glow, rim, rim], Vector3.BACK)
	lantern_mesh.mesh = b.commit()
	lantern_halo.mesh = halo.commit() if any else null


func _show_lanterns(lit: int, on: bool) -> void:
	shown_lit = lit
	_draw_lanterns()
	lanterns.visible = on


## The cat looks at the fire; it cheers once a result is in (bigger for a match or the lit lighthouse) and tilts its head at
## the mystery flame and at a miss.
func _cat(delta: float, m: FlameModel) -> void:
	var status := m.status()
	var want := 0.0
	if status in [FlameModel.UNMATCHED, FlameModel.WRONG] or (status == FlameModel.READY and m.task() == FlameModel.GUESS):
		want = PUZZLE_TILT
	_tilt = lerpf(_tilt, want, clampf(delta * TILT_RATE, 0.0, 1.0))
	cat.head_tilt = _tilt
	if status in FlameModel.RESULTS and status not in [FlameModel.UNMATCHED, FlameModel.WRONG] and status != _cheered:
		_cheered = status
		cat.cheer(true, 3 if status == FlameModel.LIT else (2 if status == FlameModel.MATCHED else 1))
	elif status in [FlameModel.READY, FlameModel.POURING]:
		_cheered = ""


static func _hide_all(mm: MultiMesh, count: int) -> void:
	for i in count:
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
		mm.set_instance_color(i, Color.WHITE)


# --- meshes -----------------------------------------------------------------------------------------

## The tower's rainbow bands down to the island, the deck, the painted ring, the railing at the back (the front open to
## the eye), two lantern posts and the roof's rim high up; the brass brazier with its coal bed.
static func _deck_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.85
	var bands := MapLandmarks.RAINBOW
	var tower := TOWER_H - 0.35
	for k in bands.size():
		var y0 := tower * (1.0 - float(k + 1) / bands.size()) - TOWER_H
		var r0 := lerpf(3.0, 3.6, 1.0 - float(k + 1) / bands.size())
		var r1 := lerpf(3.0, 3.6, 1.0 - float(k) / bands.size())
		b.add_cylinder(Transform3D(Basis(), Vector3(0.0, y0, -0.6)), r0, r1, tower / bands.size(), 24, bands[bands.size() - 1 - k], false)
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, -0.35, -0.6)), DECK_R - 0.1, DECK_R, 0.35, 40, DECK, true, DECK_TOP)
	b.add_cylinder(Transform3D(), 1.35, 1.35, 0.012, 32, ArtPalette.YELLOW_TOP, true, ArtPalette.YELLOW_TOP.lightened(0.2))
	b.add_cylinder(Transform3D(), 1.2, 1.2, 0.016, 32, DECK, true, DECK_TOP)
	var rail := ArtPalette.RED_TOP.lightened(0.1)
	var posts := 25
	for i in posts:
		var a := lerpf(PI * 1.08, PI * 1.92, i / float(posts - 1))
		var p := Vector3(cos(a) * (DECK_R - 0.25), 0.0, -0.6 + sin(a) * (DECK_R - 0.25))
		b.add_cylinder(Transform3D(Basis(), p), 0.045, 0.04, 0.95, 6, DECK_TOP)
		if i < posts - 1:
			var a2 := lerpf(PI * 1.08, PI * 1.92, (i + 1) / float(posts - 1))
			var q := Vector3(cos(a2) * (DECK_R - 0.25), 0.0, -0.6 + sin(a2) * (DECK_R - 0.25))
			var along := (q - p).normalized()
			var basis := Basis(along, Vector3.UP, along.cross(Vector3.UP)).orthonormalized()
			b.add_rounded_box(Transform3D(basis, (p + q) * 0.5 + Vector3.UP * 0.95), Vector3(p.distance_to(q) + 0.05, 0.08, 0.08), 0.0, 0, rail)
	for sx: float in [-1.0, 1.0]:
		b.add_rounded_box(Transform3D(Basis(), Vector3(sx * 3.3, 2.4, -2.4)), Vector3(0.22, 4.8, 0.22), 0.05, 1, DECK_TOP)
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, 4.7, -0.6)), DECK_R + 0.3, 2.0, 1.2, 32, ArtPalette.RED_TOP, true, rail)
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, 4.55, -0.6)), DECK_R + 0.35, DECK_R + 0.35, 0.18, 32, ArtPalette.YELLOW_TOP, false)
	b.add_cylinder(Transform3D(), 0.55, 0.32, 0.6, 16, BRASS.darkened(0.12), true, BRASS)
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, 0.6, 0.0)), 0.36, BED_R + 0.08, BED - 0.6, 20, BRASS, true, BRASS.lightened(0.15))
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, BED - 0.02, 0.0)), BED_R - 0.02, BED_R - 0.02, 0.03, 20, BED_TOP, true, BED_TOP.lightened(0.1))
	for k in 9:
		var a := k * TAU / 9.0 + 0.3
		var r := 0.25 + 0.3 * fposmod(k * 0.37, 1.0)
		b.add_sphere(Transform3D(Basis.from_scale(Vector3(1.0, 0.6, 1.0)), Vector3(cos(a) * r, BED + 0.01, sin(a) * r)), 0.11, 3, 6, EMBER if k % 3 == 0 else COAL)
	return b.commit()


## The jars' stand and the powders in the jars with their lids (salt, copper powder, firework powder; glass separately).
static func _jars_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.85
	b.add_rounded_box(Transform3D(Basis(), STAND_AT), STAND_SIZE, 0.05, 2, ArtPalette.WOOD, ArtPalette.WOOD.lightened(0.15))
	for p: float in FlameModel.SEQUENCE:
		var x := JAR_X + p * JAR_GAP
		var c: Color = POWDERS[p]
		b.add_cylinder(Transform3D(Basis(), Vector3(x, 0.66, JAR_Z)), 0.15, 0.15, 0.2, 14, c, true, c.lightened(0.15))
		b.add_cylinder(Transform3D(Basis(), Vector3(x, 0.98, JAR_Z)), 0.17, 0.17, 0.07, 14, LID, true, LID.lightened(0.15))
	return b.commit()


static func _jar_glass_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	for p: float in FlameModel.SEQUENCE:
		b.add_cylinder(Transform3D(Basis(), Vector3(JAR_X + p * JAR_GAP, 0.64, JAR_Z)), 0.175, 0.175, 0.34, 16, JAR_GLASS, false)
	return b.commit()


## The long spoon: the handle towards -x with a dark grip at its end, an oval metal bowl at the origin (its rim at +x).
static func _spoon_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.95
	b.add_cylinder(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-0.2, 0.0, 0.0)), 0.04, 0.035, HANDLE - 0.2, 8, ArtPalette.WOOD_GRAIN, true, ArtPalette.WOOD)
	b.add_rounded_box(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-HANDLE + 0.25, 0.0, 0.0)), Vector3(0.11, 0.5, 0.11), 0.04, 1, LID)
	b.add_sphere(Transform3D(Basis.from_scale(Vector3(1.0, 0.4, 0.8)), Vector3.ZERO), 0.24, 4, 12, ArtPalette.STEEL_SHINE.darkened(0.12))
	return b.commit()
