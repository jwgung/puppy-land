## 녹슨 쇠 (#166, 2026-12-02; Curie Island's eleventh spot, docs/islands/curie-missions.md 11 and
## curie-lines.md 11; the approved mockup scene): the lighthouse hill's tool shed, Curie Island's kitchen table
## (KitchenSet) with a see-through bowl in its middle left (dry, with water or with salt water) and an iron nail
## lying at its right. The child drags the nail over the bowl and lets it go; it drops in and the time runs by
## itself (FastClock, the plan's decision 1, 안 A: the time sign's marker goes from the sun to the moon, the scene
## goes dark at night, a moon stamp a night) and stops once the result is in. Picking the nail up again stops the
## time; put in again it goes on (as the tooth's shell). The condition buttons (왼쪽 아래, a row at a time, the
## stage asks one factor at a time): 마른 그릇 / 물 / 소금물, 그대로 / 기름 바름; they are locked while the
## time flows (conditions_locked: the screen dims every button).
##
## Model: RustModel (rules: no rust in a dry bowl, rust in water, about twice as fast in salt water, oil holds it
## back to a tenth and less). The lab only draws it (EarthLab): the stages are judged on its status ("rusty"
## stage 1, "quick" stage 2, "clean" stage 3; the misses with the wrong bowl or nail), never on a number on the
## screen.
##
## The hand: one knob ("nail"), a box on the nail where it is drawn (on the table, in the bowl: picked up where
## it is drawn, #157's lesson), dragged along a line over the table from the table's right to the bowl. Let go
## inside the bowl's ring it drops in and the time runs; anywhere else it goes back to where it was picked up
## (and the time goes on if it was running there). Nothing is kept by placements(): putting the nail in is an
## event.
##
## The lens rim with its red powder stands on the table from stage 2 on (its hint: "렌즈 테도 이렇게 녹슬었구나!").
## A finished round shows the result, not the bare start (#157's lesson): the oiled nail in the salt water after
## its night, still shining, until 다시 or a condition.
class_name RustLab
extends EarthLab

const NAIL_ID := "nail"
const NAIL_SURFACE := "table"
const BOWL_CONTROL := "bowl"
const OIL_CONTROL := "oil"
## The conditions' values (definition ids) and what they stand for in the model.
const BOWL_VALUES := {"dry": RustModel.DRY, "water": RustModel.WATER, "salt": RustModel.SALT}
const OIL_ON := "oiled"
## The knob: the nail's box (m) and how far past the two places the nail may be dragged (m).
const NAIL_KNOB := 1.0
const REACH := 0.4
## The stage (0-based) from which the lens rim stands on the table.
const LENS_FROM_STAGE := 1
## The cat's head tilt when nothing rusts (rad), for how long (s) and how fast it goes (rad/s).
const PUZZLE_TILT := 0.5
const PUZZLE_S := 3.0
const PUZZLE_RATE := 2.6
## The tilt eases in over PUZZLE_EASE_S and wobbles by PUZZLE_WOBBLE of itself at PUZZLE_WOBBLE_RATE rad/s.
const PUZZLE_EASE_S := 0.35
const PUZZLE_WOBBLE := 0.2
const PUZZLE_WOBBLE_RATE := 3.0
## The graph (자세히): the rust against the days since the nail was put in the bowl.
const GRAPH_STEP := 0.05
const GRAPH_DAYS := 2.0
const GRAPH_WATER := "water"
const GRAPH_SALT := "salt"
const GRAPH_OILED := "oiled"

var props := RustProps.new()
var _from_in := false           # the nail was in the bowl when it was picked up
var _from_done := false         # the run had its result when the nail was picked up
var _keep_result := false       # the next reset keeps the finished round's result (more play after the card)
var _lens_on := false
var _cheered := false
var _puzzled_at := -1.0
var _clock := 0.0
var _roll := 0.0
var _surface: ManipSurface
var _graph_key := Vector3.INF
var _graph_revision := 0
var _lines := {}


func _init() -> void:
	model = RustModel.new()


func _build_world() -> void:
	props.build(self)
	add_knob(NAIL_ID, "NailKnob", NAIL_KNOB)
	var origin := KitchenSet.table_point(0.0, RustProps.NAIL_Z) + Vector3.UP * RustProps.LIE_Y
	_surface = ManipSurface.new(Transform3D(Basis(), origin), Vector2(RustProps.BOWL_X - REACH, 0.0), Vector2(RustProps.START_X + REACH, 0.0))
	game = RustGame.new(self)
	add_child(game)
	game.build()


func _exit_tree() -> void:
	props.night.clear()   # the tint is global: never leave the night on


## The bowl (dry / water / salt water) and the oil (bare / oiled): the model's, kept across 다시; the run starts
## over (EarthLab._restart).
func _apply_control(id: String, value: Variant) -> void:
	var m := model as RustModel
	if id == BOWL_CONTROL:
		_keep_result = false
		m.set_bowl(BOWL_VALUES.get(str(value), RustModel.WATER))
	elif id == OIL_CONTROL:
		_keep_result = false
		m.set_oil(str(value) == OIL_ON)


## Both condition rows are locked while the time flows (and while the nail is held in the middle of it), free again
## once the result is in or after 다시 (FastClock.locks_conditions). The screen dims every button of the row(s) it shows.
func conditions_locked() -> bool:
	return (model as RustModel).clock.locks_conditions()


# --- the round --------------------------------------------------------------------------------------

## The stage changed. The lens rim stands from stage 2 on; a finished round shows the result (the oiled nail in the
## salt water).
func set_game_stage(stage: int, stamps: int, just_cleared: bool) -> void:
	super(stage, stamps, just_cleared)
	_lens_on = stage < 0 or stage >= LENS_FROM_STAGE
	if stage < 0:
		_keep_result = true
		if not just_cleared:
			_finish()
		return
	_keep_result = false
	if is_inside_tree():
		_show()


## The finished round's look: the oiled nail after its night in the salt water, still shining.
func _finish() -> void:
	(model as RustModel).finish_pose()
	_cheered = true
	if is_inside_tree():
		_show()
	_update_status(true)


func reset_run() -> void:
	_cheered = false
	_puzzled_at = -1.0
	if _keep_result:
		# More play after the round's card: the result stays until 다시 or a condition (the next reset).
		_keep_result = false
		reset_count += 1
		_finish()
		if game != null:
			game.run_reset()
		return
	super()
	if game != null:
		game.run_reset()


# --- the hand -------------------------------------------------------------------------------------

func manipulation_surface(_surface_id: String) -> ManipSurface:
	return _surface


## The knob sits on the nail where it is drawn (on the table or in the bowl).
func _knob_pose(_id: String) -> Transform3D:
	return Transform3D(Basis(), RustProps.nail_in_bowl() if (model as RustModel).in_bowl() else RustProps.nail_on_table())


## Picked up: the time stops where it is.
func manipulation_started(id: String) -> void:
	var m := model as RustModel
	_from_in = m.in_bowl()
	_from_done = m.finished()
	m.lift()
	super(id)


## The nail only moves while held (its place is read in _redraw).
func _knob_inputs(_id: String, _xf: Transform3D) -> Dictionary:
	return {}


## Let go inside the bowl's ring: it drops in and the time runs; anywhere else it goes back to where it was picked up
## (the time goes on there, unless the result was in already).
func manipulation_placed(id: String, transform: Transform3D) -> void:
	if RustProps.in_bowl_at(transform.origin.x):
		(model as RustModel).place_in()
	else:
		_put_back()
	super(id, transform)


## The nail back where it was picked up by the nail's cancel.
func manipulation_cancelled(id: String) -> void:
	_put_back()
	super(id)


## The nail back where it was picked up: the time goes on there if it was running.
func _put_back() -> void:
	var m := model as RustModel
	m.set_input("spot", RustModel.IN if _from_in else RustModel.OUT)
	if not _from_done and _from_in:
		m.clock.start()   # (on to the same stop: `until` is kept while held)


## Putting the nail in is an event, not a place.
func placements() -> Dictionary:
	return {}


func _process(delta: float) -> void:
	super(delta)
	props.advance(delta)
	var m := model as RustModel
	_clock += delta
	var status := m.status()
	var kept := status == RustModel.CLEAN and m.oiled()
	if (status in [RustModel.RUSTY, RustModel.QUICK] or kept) and not _cheered:
		_cheered = true
		props.cat.cheer(true, 2)
	if status == RustModel.CLEAN and not m.oiled() and _puzzled_at < 0.0:
		_puzzled_at = _clock
	var want := 0.0
	if _puzzled_at >= 0.0 and _clock - _puzzled_at < PUZZLE_S:
		var k := _clock - _puzzled_at
		want = PUZZLE_TILT * smoothstep(0.0, PUZZLE_EASE_S, k) * (1.0 + PUZZLE_WOBBLE * sin(k * PUZZLE_WOBBLE_RATE))
	_roll = lerpf(_roll, want, clampf(delta * PUZZLE_RATE, 0.0, 1.0))
	# The cat poses itself in its own _process (after this one): the tilt is read there (CatActor.head_tilt, 갸웃).
	props.cat.head_tilt = _roll


# --- what the panels and the cast read ------------------------------------------------------------

func _redraw() -> void:
	var m := model as RustModel
	var carried := NAN
	if holding == NAIL_ID:
		carried = knobs[NAIL_ID].global_position.x
	props.show(m.bowl(), m.oiled(), m.in_bowl(), carried, m.rust, m.clock, _lens_on)


## Words only (no number on the screen): the nail, the bowl, the oil.
func observations() -> Dictionary:
	var m := model as RustModel
	return {
		"nail": _nail_word(m.status()),
		"bowl": _bowl_word(m.bowl()),
		"oil": Locale.t("rust.oil.oiled") if m.oiled() else Locale.t("rust.oil.none"),
	}


## The nail card's word for status `status`.
static func _nail_word(status: String) -> String:
	match status:
		RustModel.SOAKING:
			return Locale.t("rust.nail.soaking")
		RustModel.RUSTY:
			return Locale.t("rust.nail.rusty")
		RustModel.QUICK:
			return Locale.t("rust.nail.quick")
		RustModel.CLEAN:
			return Locale.t("rust.nail.clean")
	return Locale.t("rust.nail.ready")


## The bowl card's word for what the bowl holds (RustModel.DRY / WATER / SALT).
static func _bowl_word(bowl_now: float) -> String:
	if bowl_now == RustModel.DRY:
		return Locale.t("rust.bowl.dry")
	return Locale.t("rust.bowl.salt") if bowl_now == RustModel.SALT else Locale.t("rust.bowl.water")


## How rusty the nail is (% of rusted through) against the days since it was put in the bowl (자세히: the units are
## only there): in water, in salt water and an oiled nail in salt water; where the run is now.
func graph_series() -> Dictionary:
	var m := model as RustModel
	if _lines.is_empty():
		var rates := {GRAPH_WATER: 1.0 / RustModel.WATER_DAYS, GRAPH_SALT: 1.0 / RustModel.SALT_DAYS, GRAPH_OILED: RustModel.OIL_LEFT / RustModel.SALT_DAYS}
		for id: String in rates:
			var line := PackedVector2Array()
			var d := 0.0
			while d <= GRAPH_DAYS + 1e-9:
				line.append(Vector2(d, 100.0 * minf(d * float(rates[id]), 1.0)))
				d += GRAPH_STEP
			_lines[id] = line
	var now := PackedVector2Array()
	if m.clock.started:
		now.append(Vector2(minf(m.clock.days, GRAPH_DAYS), 100.0 * m.rust))
	return {GRAPH_WATER: _lines[GRAPH_WATER], GRAPH_SALT: _lines[GRAPH_SALT], GRAPH_OILED: _lines[GRAPH_OILED], "now": now}


func graph_revision() -> int:
	var m := model as RustModel
	var key := Vector3(snappedf(m.clock.days, 0.002), m.input("bowl") + 10.0 * m.input("oil") + 100.0 * m.input("spot"), snappedf(m.rust, 0.01))
	if key != _graph_key:
		_graph_key = key
		_graph_revision += 1
	return _graph_revision


## Puppy's result bubble keeps clear of the bowl (and the nail over it).
func keep_in_sight() -> Array[AABB]:
	var at := props.bowl.global_position
	var r := RustProps.BOWL_TOP
	return [AABB(at - Vector3(r, 0.0, r), Vector3(r * 2.0, RustProps.BOWL_HEIGHT + RustProps.LENGTH, r * 2.0))]


## Dugi points at the bowl's rim.
func explain_point() -> Vector3:
	return props.bowl.global_position + Vector3.UP * RustProps.BOWL_HEIGHT


## The camera follows the table's middle.
func follow_point() -> Vector3:
	return Vector3(0.0, KitchenSet.TABLE_TOP + 0.8, KitchenSet.TABLE_AT.z)
