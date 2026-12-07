## 산과 염기 (#162, 2026-12-01; Curie Island's seventh spot, docs/islands/curie-missions.md 7 and curie-lines.md 7): the
## spring village's cabbage field, a table with a glass of purple red-cabbage water and the dropper over it (the ink
## spot's: DiffusionLab's hold object and tap hand guide, no new input), and two nameless bottles. The condition button
## (왼쪽 아래) shows both things, 식초 and 비눗물, in every stage (2026-12-07 user: keep the two choices; the child picks, stage 1
## asks 식초, stages 2 and 3 비눗물, a wrong pick clears nothing) and the child presses the dropper's red bulb: the bread
## cat squeezes it and one drop of it goes into the water, which goes the colour the model says (red for an acid, green
## for a base, purple again when a base neutralises an acid just right).
##
## The cup changes with the stage (like the ink spot's table): stages 1 and 2 a fresh purple cup, stage 3 (the RED site) a
## cup of water already gone red that soapy water is to bring back to purple, a drop at a time; too much goes green and
## 다시 (reset) brings the red cup back. A stage just cleared keeps its cup on show until the next press or reset, which
## start the new stage's cup (the run of the new stage has not begun: status "ready").
##
## Every press adds to what is in the cup: the water is never emptied by a press. Picking another thing starts over.
##
## Model: CabbageModel (the water's pH from its acid and base; the colour from the pH). The lab only draws it (EarthLab):
## the stages are judged on its status ("red", "green", "purple"; the misses on the other colours it settles to), never on
## a number on the screen.
class_name CabbageLab
extends EarthLab

const KNOB_ID := DiffusionLab.KNOB_ID
const SUBSTANCE_CONTROL := "substance"
## The knob: a box this big round the dropper's bulb (m: big for a finger on a phone).
const KNOB_BOX := DiffusionLab.KNOB_BOX
## The graph (자세히): the water's pH against the play time, a point every GRAPH_STEP s.
const GRAPH_STEP := 0.25
const GRAPH_MAX := 40.0
## The stage played on the red cup (0-based).
const RED_STAGE := 2

var props := CabbageProps.new()
## The finger presses the dropper now.
var pressing := false
var _site_due := -1.0         # a cup to take at the next reset (a stage just cleared), -1 none
var _clock := 0.0             # play seconds since the last reset (the graph's x)
var _trace := PackedVector2Array()
var _graph_key := Vector2.INF
var _graph_revision := 0


func _init() -> void:
	model = CabbageModel.new()


func _build_world() -> void:
	var cast: Variant = definition.raw.get("cast", {})
	var puppy: Variant = cast.get("puppy", {}).get("at") if cast is Dictionary and cast.get("puppy") is Dictionary else null
	props.build(self, puppy)
	add_knob(KNOB_ID, "DropperKnob", KNOB_BOX)
	game = CabbageGame.new(self)
	add_child(game)
	game.build()


## 식초 / 비눗물: the model's picked thing (kept across 다시).
func _apply_control(id: String, value: Variant) -> void:
	if id == SUBSTANCE_CONTROL:
		(model as CabbageModel).set_substance(float(maxi(CabbageModel.IDS.find(str(value)), 0)))


## A pick starts a fresh cup over, except while a cleared stage's cup is on show (the screen sets the next stage's thing
## then): it stays until the next press or reset starts the new cup.
func _restart() -> void:
	if _batch == 0 and _site_due >= 0.0:
		_show()
		_update_status(true)
		return
	super()


## "ready" while a cleared stage's cup is only on show (the new stage's run has not begun), else the model's.
func status() -> String:
	return "ready" if _site_due >= 0.0 else super()


# --- the cup (the stage) --------------------------------------------------------------------------

## The stage changed: its cup. A stage just cleared keeps its result until the next press or reset (which start a new
## cup, also of the same kind); opened or jumped to, the cup is set at once.
func set_game_stage(stage: int, stamps: int, just_cleared: bool) -> void:
	super(stage, stamps, just_cleared)
	var site := site_of(stage)
	if just_cleared and (model as CabbageModel).dropped():
		_site_due = site
		_update_status(true)
	else:
		_set_site(site)


## The cup of stage `stage` (-1: the round is done, the fresh purple water).
static func site_of(stage: int) -> float:
	return CabbageModel.RED if stage == RED_STAGE else CabbageModel.FRESH


## Cup `site` from now on; a new cup starts the run over (nothing dropped in it yet). `fresh`: also when it is the same
## kind of cup (a cleared stage's cup is replaced).
func _set_site(site: float, fresh := false) -> void:
	_site_due = -1.0
	if site == model.input("site") and not fresh:
		return
	(model as CabbageModel).set_site(site)
	model.reset()
	_clock = 0.0
	_trace.clear()
	if is_inside_tree():
		_show()
	_update_status(true)


func reset_run() -> void:
	if _site_due >= 0.0:
		_set_site(_site_due, true)
	pressing = false
	props.press(false)
	_clock = 0.0
	_trace.clear()
	super()


# --- the hand -------------------------------------------------------------------------------------

## The knob stays on the dropper's bulb over the glass.
func _knob_pose(_id: String) -> Transform3D:
	return Transform3D(Basis(), DiffusionProps.bulb_point(DiffusionProps.cup_point(DiffusionModel.SINGLE)))


## A press: one drop of the picked thing (a cup still showing the last stage's result changes first).
func hold_started(id: String) -> void:
	if id != KNOB_ID:
		return
	if _site_due >= 0.0:
		_set_site(_site_due, true)
	pressing = true
	(model as CabbageModel).drop()
	if game != null:
		game.run_reset()
	props.new_drop()
	_show()
	props.press(true)
	_update_status(true)


func hold_ended(id: String) -> void:
	if id != KNOB_ID:
		return
	pressing = false
	props.press(false)
	_show()
	_update_status()


## Judged whenever no finger presses the dropper and the colour has settled.
func settled() -> bool:
	return not pressing and holding == "" and not model.animating()


func _process(delta: float) -> void:
	super(delta)
	props.advance(delta)
	_record(delta)


# --- what the panels and the cast read ------------------------------------------------------------

func _redraw() -> void:
	props.show(model as CabbageModel)


## Words only (no number on the screen): the water's colour now, what was put in, the thing picked.
func observations() -> Dictionary:
	var m := model as CabbageModel
	var added := Locale.t("cabbage.added.none")
	var acid := m.input("acid") > 0.0
	var base := m.input("base") > 0.0
	if acid and base:
		added = Locale.t("cabbage.added.both")
	elif acid:
		added = Locale.t("cabbage.added.acid")
	elif base:
		added = Locale.t("cabbage.added.base")
	return {
		"water": water_word(CabbageModel.band_of(m.ph_shown())),
		"added": added,
		"pick": pick_word(str(CabbageModel.IDS[int(m.substance())])),
	}


## The card's words (ui.json) for the water's colour name ("red" .. "green") and for the picked thing's id.
static func water_word(band: String) -> String:
	match band:
		"red":
			return Locale.t("cabbage.water.red")
		"pink":
			return Locale.t("cabbage.water.pink")
		"blue":
			return Locale.t("cabbage.water.blue")
		"green":
			return Locale.t("cabbage.water.green")
	return Locale.t("cabbage.water.purple")


static func pick_word(thing: String) -> String:
	if thing == "soap":
		return Locale.t("cabbage.pick.soap")
	return Locale.t("cabbage.pick.vinegar")


## The water's pH against the play time (자세히: the units are only there), the neutral line, and where the run is now.
func graph_series() -> Dictionary:
	var m := model as CabbageModel
	var neutral := PackedVector2Array([Vector2(0.0, 7.0), Vector2(GRAPH_MAX, 7.0)])
	return {"neutral": neutral, "trace": _trace, "now": PackedVector2Array([Vector2(minf(_clock, GRAPH_MAX), m.ph_shown())])}


func graph_revision() -> int:
	var m := model as CabbageModel
	var key := Vector2(snappedf(_clock, GRAPH_STEP), snappedf(m.ph_shown(), 0.1) + 100.0 * m.input("drops"))
	if key != _graph_key:
		_graph_key = key
		_graph_revision += 1
	return _graph_revision


## A point every GRAPH_STEP s of play time since the last reset.
func _record(delta: float) -> void:
	_clock += delta
	if _clock > GRAPH_MAX:
		return
	if _trace.is_empty() or _clock - _trace[_trace.size() - 1].x >= GRAPH_STEP:
		_trace.append(Vector2(_clock, (model as CabbageModel).ph_shown()))


## Dugi points at the glass (the water in it changing colour).
func explain_point() -> Vector3:
	return props.cup.global_position + Vector3.UP * DiffusionProps.CUP_FILL * 0.6


## The camera follows the table's middle.
func follow_point() -> Vector3:
	return Vector3(0.0, KitchenSet.TABLE_TOP + 0.8, KitchenSet.TABLE_AT.z)
