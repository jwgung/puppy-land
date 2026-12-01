## 이 지키기 (#163, 2026-12-01; Curie Island's eighth spot, docs/islands/curie-missions.md 8 and
## curie-lines.md 8): Curie Island's kitchen (KitchenSet), a see-through cup of vinegar (or a sour drink)
## in the table's middle left, an egg's shell on the table at its right, the tube of toothpaste at its
## left. The child drags the shell over the cup and lets it go; it drops in and the time runs by itself
## (FastClock, the plan's decision 1, 안 A: the time sign's marker goes from the sun to the moon, the
## scene goes dark at night, a moon stamp a night) and stops once the result is in. Picking the shell up
## again stops the time; put in again it goes on (as the dough's bowl). The condition buttons (왼쪽 아래,
## two rows once a stage asks for both): 컵 식초 / 신 음료, 치약 안 바름 / 불소 치약; they are locked
## while the time flows (conditions_locked: the screen dims every button).
##
## Model: ToothModel (rules with textbook values: the acid softens the shell in about a day in
## vinegar and about two in a sour drink, fluoride toothpaste holds that back to a tenth). The lab only
## draws it (EarthLab): the stages are judged on its status ("soft" stages 1-2, "firm" stage 3; the
## misses "soaking" / "firm" with the wrong button), never on a number on the screen.
##
## The hand: one knob ("shell"), a box on the shell where it is drawn (on the table, in the cup: picked
## up where it is drawn, #157's lesson), dragged along a line over the table from the table's right to
## the cup. Let go inside the cup's ring it drops in and the time runs; anywhere else it goes back to where
## it was picked up (and the time goes on if it was running there). Nothing is kept by placements():
## putting the shell in is an event.
##
## A finished round shows the result, not the bare start (#157's lesson: the status card must not read
## "처음" after the last stamp): the fluoride shell in the vinegar after its day, until 다시 or a condition.
class_name ToothLab
extends EarthLab

const SHELL_ID := "shell"
const SHELL_SURFACE := "table"
const ACID_CONTROL := "acid"
const PASTE_CONTROL := "paste"
## The knob: the shell's box (m) and how far past the two places the shell may be dragged (m).
const SHELL_KNOB := 1.0
const REACH := 0.4
## The graph (자세히): the shell's softness against the days since it was put in the cup.
const GRAPH_STEP := 0.05
const GRAPH_DAYS := 2.0

var props := ToothProps.new()
var _from_in := false           # the shell was in the cup when it was picked up
var _from_done := false         # the run had its result when the shell was picked up
var _keep_result := false       # the next reset keeps the finished round's result (more play after the card)
var _surface: ManipSurface
var _graph_key := Vector3.INF
var _graph_revision := 0
var _lines := {}


func _init() -> void:
	model = ToothModel.new()


func _build_world() -> void:
	props.build(self)
	add_knob(SHELL_ID, "ShellKnob", SHELL_KNOB)
	var origin := KitchenSet.table_point(0.0, ToothProps.SHELL_Z) + Vector3.UP * ToothProps.KNOB_UP
	_surface = ManipSurface.new(Transform3D(Basis(), origin), Vector2(ToothProps.CUP_X - REACH, 0.0), Vector2(ToothProps.START_X + REACH, 0.0))
	game = ToothGame.new(self)
	add_child(game)
	game.build()


func _exit_tree() -> void:
	props.night.clear()   # the tint is global: never leave the night on


## The cup (vinegar / a sour drink) and the toothpaste (none / fluoride): the model's, kept across 다시;
## the run starts over (EarthLab._restart).
func _apply_control(id: String, value: Variant) -> void:
	var m := model as ToothModel
	if id == ACID_CONTROL:
		_keep_result = false
		m.set_acid(ToothModel.DRINK if str(value) == "drink" else ToothModel.VINEGAR)
	elif id == PASTE_CONTROL:
		_keep_result = false
		m.set_paste(str(value) == "fluoride")


## Both condition rows are locked while the time flows (and while the shell is held in the middle of it),
## free again once the result is in or after 다시 (FastClock.locks_conditions). The screen dims every
## button of the row(s) it shows.
func conditions_locked() -> bool:
	return (model as ToothModel).clock.locks_conditions()


# --- the round --------------------------------------------------------------------------------------

## The stage changed. A finished round shows the result (the fluoride shell in the vinegar).
func set_game_stage(stage: int, stamps: int, just_cleared: bool) -> void:
	super(stage, stamps, just_cleared)
	if stage < 0:
		_keep_result = true
		if not just_cleared:
			_finish()
		return
	_keep_result = false


## The finished round's look: the fluoride shell after its day in the vinegar, firm.
func _finish() -> void:
	(model as ToothModel).finish_pose()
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
	super()
	if game != null:
		game.run_reset()


# --- the hand -------------------------------------------------------------------------------------

func manipulation_surface(_surface_id: String) -> ManipSurface:
	return _surface


## The knob sits on the shell where it is drawn (on the table or in the cup).
func _knob_pose(_id: String) -> Transform3D:
	return Transform3D(Basis(), ToothProps.shell_point((model as ToothModel).in_cup()))


## Picked up: the time stops where it is.
func manipulation_started(id: String) -> void:
	var m := model as ToothModel
	_from_in = m.in_cup()
	_from_done = m.finished()
	m.lift()
	super(id)


## The shell only moves while held (its place is read in _redraw).
func _knob_inputs(_id: String, _xf: Transform3D) -> Dictionary:
	return {}


## Let go inside the cup's ring: it drops in and the time runs; anywhere else it goes back to where it
## was picked up (the time goes on there, unless the result was in already).
func manipulation_placed(id: String, transform: Transform3D) -> void:
	if ToothProps.in_cup_at(transform.origin.x):
		(model as ToothModel).place_in()
	else:
		_put_back()
	super(id, transform)


## The shell put back where it was picked up by the shell's cancel.
func manipulation_cancelled(id: String) -> void:
	_put_back()
	super(id)


## The shell back where it was picked up: the time goes on there if it was running.
func _put_back() -> void:
	var m := model as ToothModel
	m.set_input("spot", ToothModel.IN if _from_in else ToothModel.OUT)
	if not _from_done and _from_in:
		m.clock.start()   # (on to the same stop: `until` is kept while held)


## Putting the shell in is an event, not a place.
func placements() -> Dictionary:
	return {}


## Judged when no finger holds the shell and the run has had its say (ToothModel.decided).
func settled() -> bool:
	return holding == "" and (not model.animating() or (model as ToothModel).decided())


func _process(delta: float) -> void:
	super(delta)
	props.advance(delta)


# --- what the panels and the cast read ------------------------------------------------------------

func _redraw() -> void:
	var m := model as ToothModel
	var carried := NAN
	if holding == SHELL_ID:
		carried = knobs[SHELL_ID].global_position.x
	props.show(m.in_cup(), carried, m.soft, m.has_paste(), m.acid() == ToothModel.DRINK, m.fizz(), m.clock)


## Words only (no number on the screen): the shell, the cup's liquid, the toothpaste.
func observations() -> Dictionary:
	var m := model as ToothModel
	return {
		"shell": _shell_word(m.status()),
		"cup": Locale.t("tooth.cup.drink") if m.acid() == ToothModel.DRINK else Locale.t("tooth.cup.vinegar"),
		"paste": Locale.t("tooth.paste.fluoride") if m.has_paste() else Locale.t("tooth.paste.none"),
	}


## The shell card's word for status `status`.
static func _shell_word(status: String) -> String:
	match status:
		"soaking":
			return Locale.t("tooth.shell.soaking")
		"soft":
			return Locale.t("tooth.shell.soft")
		"firm":
			return Locale.t("tooth.shell.firm")
	return Locale.t("tooth.shell.ready")


## How soft the shell is (% of the way to soft) against the days gone by (자세히: the units are only
## there): in vinegar, in the sour drink and in vinegar with fluoride toothpaste; where the run is now.
func graph_series() -> Dictionary:
	var m := model as ToothModel
	if _lines.is_empty():
		for id: String in ["vinegar", "drink", "fluoride"]:
			var line := PackedVector2Array()
			var d := 0.0
			while d <= GRAPH_DAYS + 1e-9:
				var per_day := 1.0 / ToothModel.soft_days(ToothModel.DRINK if id == "drink" else ToothModel.VINEGAR)
				if id == "fluoride":
					per_day *= ToothModel.FLUORIDE_LEFT
				line.append(Vector2(d, 100.0 * minf(d * per_day, 1.0)))
				d += GRAPH_STEP
			_lines[id] = line
	var now := PackedVector2Array()
	if m.clock.started:
		now.append(Vector2(minf(m.clock.days, GRAPH_DAYS), 100.0 * m.soft))
	return {"vinegar": _lines.vinegar, "drink": _lines.drink, "fluoride": _lines.fluoride, "now": now}


func graph_revision() -> int:
	var m := model as ToothModel
	var key := Vector3(snappedf(m.clock.days, 0.002), m.input("acid") + 10.0 * m.input("paste") + 100.0 * m.input("spot"), snappedf(m.soft, 0.01))
	if key != _graph_key:
		_graph_key = key
		_graph_revision += 1
	return _graph_revision


## Puppy's result bubble keeps clear of the cup (and the shell over it).
func keep_in_sight() -> Array[AABB]:
	var at := props.cup.global_position
	var r := ToothProps.CUP_TOP
	return [AABB(at - Vector3(r, 0.0, r), Vector3(r * 2.0, ToothProps.CUP_HEIGHT, r * 2.0))]


## Dugi points at the cup's rim.
func explain_point() -> Vector3:
	return props.cup.global_position + Vector3.UP * ToothProps.CUP_HEIGHT


## The camera follows the table's middle.
func follow_point() -> Vector3:
	return Vector3(0.0, KitchenSet.TABLE_TOP + 0.8, KitchenSet.TABLE_AT.z)
