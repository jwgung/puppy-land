## 거품 풍선 (#164; Curie Island's ninth spot, docs/islands/curie-missions.md 9 and curie-lines.md 9; the approved mockup
## scene): the lighthouse hill's balloon shop, a table with a bottle of vinegar (a balloon on its mouth), the baking-soda
## spoon the bread cat holds and the shop's scale. The child picks what goes in (the condition buttons, 왼쪽 아래:
## 식초와 소다 / 식초만 / 소다와 물) and taps the spoon (a hold object with the tap hand guide, as the ink spot's and the
## cabbage's dropper): the cat tips it over the mouth, the soda falls in and, where the two meet, the bottle fizzes, the foam
## climbs and the balloon fills with a spring's wobble. The cat cheers when the balloon is full and tilts its head when nothing
## comes. Stage 3 stands the closed bottle on the scale with the soda spoon on a stand on the same plate, so the first
## weight has the soda in it (user, 2026-12-07: "소다 무게가 포함된 무게라고 해줘야지"): the soda only moves on the scale from
## the spoon into the bottle, the dial's needle stays on the mark of its first place and the plate shakes a little while
## the bottle fizzes.
##
## Model: BubbleModel (rules; states only). The lab only draws it (EarthLab): the stages are judged on its status
## ("inflated" stage 1, "nothing" stage 2, "weighed" stage 3), never on a number on the screen.
##
## One tap = one pour. A tap after the pour was judged starts over (the run is reset first), a tap during a pour goes on
## with it. The conditions are locked while a pour is under way (the screen dims the three buttons).
class_name BubbleLab
extends EarthLab

const SPOON_ID := "spoon"
const SPOON_CONTROL := "cond"
## The knob: a box this big round the spoon's bowl (m: big for a finger on a phone).
const SPOON_KNOB := 1.4
## The cat's head tilt when nothing comes (rad) and for how long (s), its rate (rad/s).
const PUZZLE_TILT := 0.5
const PUZZLE_S := 3.0
const PUZZLE_RATE := 2.6
## The graph (자세히): the gas made against the seconds since the soda went in.
const GRAPH_STEP := 0.1
const GRAPH_S := 6.0

var props := BubbleProps.new()
## Seconds since the cat started to pour (-1 before), and since the soda went in (-1 before).
var pour_t := -1.0
var since := -1.0
var _cheered := false
var _puzzled_at := -1.0
var _roll := 0.0
var _clock := 0.0
var _site_due := -1          # a site to take at the next reset (a stage just cleared), -1 none
var _keep_result := false    # the next reset keeps the finished round's result (more play after the card)
var _lines := {}
var _graph_key := Vector3.INF
var _graph_revision := 0


func _init() -> void:
	model = BubbleModel.new()


func _build_world() -> void:
	props.build(self)
	add_knob(SPOON_ID, "SpoonKnob", SPOON_KNOB)
	game = BubbleGame.new(self)
	add_child(game)
	game.build()


## 식초와 소다 / 식초만 / 소다와 물 (kept across 다시).
func _apply_control(id: String, value: Variant) -> void:
	if id != SPOON_CONTROL:
		return
	_keep_result = false
	var kind := BubbleModel.BOTH
	match str(value):
		"vinegar":
			kind = BubbleModel.VINEGAR
		"soda_water":
			kind = BubbleModel.SODA_WATER
	(model as BubbleModel).set_condition(kind)
	props.set_condition(kind)


## The three buttons are locked while a pour is under way (from the tap to the result).
func conditions_locked() -> bool:
	return pour_t >= 0.0 and not settled()


# --- the round --------------------------------------------------------------------------------------

## The stage changed: stage 3 (index 2) has the closed bottle on the scale. A stage just cleared keeps its bottle until
## the next reset; a finished round shows the result (the bottle on the scale, the balloon full).
func set_game_stage(stage: int, stamps: int, just_cleared: bool) -> void:
	super(stage, stamps, just_cleared)
	var site := site_of(stage)
	if just_cleared and props.site != site:
		_site_due = site
	else:
		_set_site(site)
	if stage < 0:
		_keep_result = true
		if not just_cleared:
			_finish()
		return
	_keep_result = false


## The bottle's place of stage `stage` (-1: the round is done: on the scale, the last stage's).
static func site_of(stage: int) -> int:
	return 1 if stage == 2 or stage < 0 else 0


func _set_site(site: int) -> void:
	_site_due = -1
	(model as BubbleModel).set_on_scale(site == 1)
	if props.site == site:
		return
	props.set_site(site)
	if is_inside_tree():
		_show()


## The finished round's look: the closed bottle on the scale after the reaction, the balloon full, the needle on its mark.
func _finish() -> void:
	(model as BubbleModel).finish()
	pour_t = BubbleProps.PUT_END + 1.0
	since = BubbleModel.FLAT_S + 1.0
	_cheered = true
	props.settle(1.0)
	if is_inside_tree():
		_show()
	_update_status(true)


func reset_run() -> void:
	if _keep_result:
		# More play after the round's card: the result stays until 다시 or a condition (the next reset).
		_keep_result = false
		reset_count += 1
		_finish()
		if game != null:
			game.run_reset()
		return
	if _site_due >= 0:
		_set_site(_site_due)
	pour_t = -1.0
	since = -1.0
	_cheered = false
	_puzzled_at = -1.0
	super()
	if game != null:
		game.run_reset()


# --- the hand ---------------------------------------------------------------------------------------

## The knob stays on the spoon's bowl wherever the cat holds it.
func _knob_pose(_id: String) -> Transform3D:
	return Transform3D(Basis(), props.spoon.position)


## The tap: the cat tips the spoon. A pour under way goes on; one that was judged starts over first.
func hold_started(id: String) -> void:
	if id != SPOON_ID:
		return
	if pour_t >= 0.0:
		if not settled():
			return
		_keep_result = false
		reset_run()
	pour_t = 0.0
	_update_status(true)


func pour() -> void:
	hold_started(SPOON_ID)


## Judged once the run has its result: the balloon full, or nothing came (BubbleModel.status), no finger on the knob.
func settled() -> bool:
	return holding == "" and pour_t >= 0.0 and since >= 0.0 and (model as BubbleModel).status() in ["inflated", "weighed", "nothing"]


func _process(delta: float) -> void:
	super(delta)
	var m := model as BubbleModel
	if pour_t >= 0.0:
		pour_t += delta
		if not m.poured() and pour_t >= BubbleProps.GRAINS_FROM + BubbleProps.FALL_S:
			m.pour()
			since = 0.0
			_show()
			_update_status(true)
	if since >= 0.0:
		since += delta
	props.advance(delta, pour_t, m.input("gas"), m.reacts(), since)
	(knobs[SPOON_ID] as Node3D).global_position = props.spoon.position
	if m.status() in ["inflated", "weighed"] and not _cheered:
		_cheered = true
		props.cat.cheer(true, 2)
	_clock += delta
	if m.status() == "nothing" and _puzzled_at < 0.0:
		_puzzled_at = _clock
	var puzzled := _puzzled_at >= 0.0 and _clock - _puzzled_at < PUZZLE_S
	var want := 0.0
	if puzzled:
		var k := _clock - _puzzled_at
		want = PUZZLE_TILT * smoothstep(0.0, 0.35, k) * (1.0 + 0.2 * sin(k * 3.0))
	_roll = lerpf(_roll, want, clampf(delta * PUZZLE_RATE, 0.0, 1.0))
	# The cat poses itself in its own _process (after this one): the tilt is read there (CatActor.head_tilt, 갸웃).
	props.cat.head_tilt = _roll


# --- what the panels and the cast read ------------------------------------------------------------

## What stands on the scale's plate now (g; empty off the scale): the closed bottle (its glass, what is in it, the gas in
## its balloon) and the soda still on the spoon on the plate's stand. Pouring moves the soda from one to the other, so the
## sum is always the first weight, the soda in it (the screen shows no number: the needle stays on its mark).
func plate_load() -> Dictionary:
	var m := model as BubbleModel
	if not m.on_scale():
		return {}
	var on_spoon := 0.0 if m.poured() else BubbleModel.SODA_G
	return {"bottle": m.mass() - on_spoon, "spoon": on_spoon}


func _redraw() -> void:
	pass


## Words only (no number on the screen): the balloon, what went into the bottle, the scale.
func observations() -> Dictionary:
	var m := model as BubbleModel
	var status := m.status()
	return {
		"balloon": _balloon_word(status),
		"bottle": _bottle_word(m.condition()),
		"scale": _scale_word(m.on_scale(), status),
	}


## The balloon card's word for status `status`.
static func _balloon_word(status: String) -> String:
	match status:
		"fizzing":
			return Locale.t("bubble.balloon.growing")
		"inflated", "weighed":
			return Locale.t("bubble.balloon.full")
		"nothing":
			return Locale.t("bubble.balloon.same")
	return Locale.t("bubble.balloon.small")


## What went into the bottle (BubbleModel.BOTH / VINEGAR / SODA_WATER).
static func _bottle_word(cond: float) -> String:
	if cond == BubbleModel.VINEGAR:
		return Locale.t("bubble.bottle.vinegar")
	if cond == BubbleModel.SODA_WATER:
		return Locale.t("bubble.bottle.soda_water")
	return Locale.t("bubble.bottle.both")


## The scale card's word: not weighed (the bottle on the table), the first weight, or the same as at first.
static func _scale_word(on_scale: bool, status: String) -> String:
	if not on_scale:
		return Locale.t("bubble.scale.off")
	return Locale.t("bubble.scale.start") if status == "ready" else Locale.t("bubble.scale.same")


## The gas made (% of the most the soda can make) and the closed bottle's weight (% of the first) against the seconds since
## the soda went in (자세히: the units are only there), and where the run is now.
func graph_series() -> Dictionary:
	if _lines.is_empty():
		var gas := PackedVector2Array()
		var weight := PackedVector2Array()
		var t := 0.0
		while t <= GRAPH_S + 1e-9:
			gas.append(Vector2(t, 100.0 * (1.0 - exp(-t / BubbleModel.TAU_S))))
			weight.append(Vector2(t, 100.0))
			t += GRAPH_STEP
		_lines = {"gas": gas, "weight": weight}
	var m := model as BubbleModel
	var now := PackedVector2Array()
	if m.poured() and m.reacts():
		now.append(Vector2(minf(m.input("time"), GRAPH_S), 100.0 * m.input("gas")))
	return {"gas": _lines.gas, "weight": _lines.weight, "now": now}


func graph_revision() -> int:
	var m := model as BubbleModel
	var key := Vector3(snappedf(m.input("time"), GRAPH_STEP), snappedf(m.input("gas"), 0.01), m.input("cond") + 10.0 * m.input("poured"))
	if key != _graph_key:
		_graph_key = key
		_graph_revision += 1
	return _graph_revision


## Puppy's result bubble keeps clear of the bottle and its balloon.
func keep_in_sight() -> Array[AABB]:
	var at := props.bottle_point()
	return [AABB(at - Vector3(0.7, 0.0, 0.7), Vector3(1.4, BubbleProps.MOUTH_Y + 1.6, 1.4))]


## Dugi points at the bottle's mouth (the balloon on it).
func explain_point() -> Vector3:
	return props.bottle_point() + Vector3.UP * (BubbleProps.MOUTH_Y + 0.3)


## The camera follows the bottle.
func follow_point() -> Vector3:
	return Vector3(props.bottle_point().x - 0.5, KitchenSet.TABLE_TOP + 1.3, BubbleProps.BOTTLE_Z)
