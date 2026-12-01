## 비누로 손 씻기 (#161, 2026-12-01; Curie Island's sixth spot, docs/islands/curie-missions.md 6 and
## curie-lines.md 6; the approved mockup "퀴리섬 6·7·8번 장면 목업" 6): the spring village's washing place,
## seen from the front a little from above. Two big dirty cat front paws (the hand guide's paw, no
## body) stand pad to pad over a stone basin under a running spout; the child rubs them with one finger:
## the hands knob dragged left and right, the paws rubbing up and down against each other with it
## (SoapProps); the bread cat watches from beside the basin. The condition button
## (왼쪽 아래) picks 물만 / 비누. Stage 1 the hands have soil on them (water is enough), stage 2 butter (its oil
## stays with water only; soap washes it off), stage 3 germs seen only in the magnifier window (soap,
## rubbed long enough: stopping early leaves germs).
##
## The rub is judged here, in the lab (like the dissolving spoon's stir): the hands are a drag knob
## on a line across the view, between the paws (SoapProps: the paws go as far as the finger; the
## shell's Manipulator; a press on it takes the finger, so the
## camera does not pan); every RUB_WINDOW s the lab looks how far the hand went in that time, and the hand is
## "rubbing" while it moves at least RUB_SPEED m/s. View3D, the Manipulator and the camera's input are as
## for every lab.
##
## Model: SoapModel (states only: what is left on the hand). The lab only draws it (EarthLab): the stages
## are judged on its status ("clean", "oil_gone", "germ_free"; the misses "dirty", "greasy", "germy"),
## never on a number on the screen. The hand comes clean while it is still rubbed: that is judged at once
## (settled), a miss only once the finger is up.
class_name SoapLab
extends EarthLab

const HANDS_ID := "hands"
const WASH_CONTROL := "wash"
const SURFACE_ID := "rub"
## The hands knob's touch box (on the paws; m: big for a finger on a phone).
const HANDS_BOX := 0.8
## The rub: how often the lab looks (s) and how fast the hand must go to count as rubbing (m/s: about a
## quarter of the line, SoapProps.RUB_HALF * 2, a second; 2026-12-01 the line went from 1.8 m to the
## paws' 0.5 m and the speed with it, from 0.5).
const RUB_WINDOW := 0.2
const RUB_SPEED := 0.12
## The graph (자세히): the dirt left on the hand against the rubbing time, a point every GRAPH_STEP s.
const GRAPH_STEP := 0.1
const GRAPH_MAX := 8.0
## An upright drag line across the view: its x is right, its normal towards the camera.
const UPRIGHT := Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN)

var props := SoapProps.new()
## The hands knob's place along its line now (m: 0 the middle).
var hand_x := 0.0
var _surface: ManipSurface
var _last_x := NAN
var _travel := 0.0
var _window := 0.0
var _site_due := -1.0
var _trace := PackedVector2Array()
var _graph_key := Vector2.INF
var _graph_revision := 0


func _init() -> void:
	model = SoapModel.new()


func _build_world() -> void:
	props.build(self)
	add_knob(HANDS_ID, "HandsKnob", HANDS_BOX)
	_surface = ManipSurface.new(Transform3D(UPRIGHT, SoapProps.UPPER_AT - Vector3(0.0, 0.0, HANDS_BOX * 0.5)),
		Vector2(-SoapProps.RUB_HALF, 0.0), Vector2(SoapProps.RUB_HALF, 0.0))
	game = SoapGame.new(self)
	add_child(game)
	game.build()


## 물만 / 비누: the wash (kept across 다시).
func _apply_control(id: String, value: Variant) -> void:
	if id == WASH_CONTROL:
		(model as SoapModel).set_wash(SoapModel.SOAP if str(value) == "soap" else SoapModel.WATER)


# --- the place (the stage) ------------------------------------------------------------------------

## The stage changed: what is on the hands. A stage just cleared keeps its clean hands until the next
## reset; opened or jumped to, the hands are set at once.
func set_game_stage(stage: int, stamps: int, just_cleared: bool) -> void:
	super(stage, stamps, just_cleared)
	var site := site_of(stage)
	if just_cleared and model.input("hand") != site:
		_site_due = site
	else:
		_set_site(site)


## What is on the hands on stage `stage` (-1: the round is done, the germs).
static func site_of(stage: int) -> float:
	match stage:
		0:
			return SoapModel.SOIL
		1:
			return SoapModel.BUTTER
	return SoapModel.GERMS


func _set_site(site: float) -> void:
	_site_due = -1.0
	if site == model.input("hand"):
		return
	(model as SoapModel).set_hand(site)
	model.reset()
	if is_inside_tree():
		_show()
	_update_status(true)


func reset_run() -> void:
	if _site_due >= 0.0:
		_set_site(_site_due)
	hand_x = 0.0
	_last_x = NAN
	_travel = 0.0
	_window = 0.0
	super()


# --- the hand -------------------------------------------------------------------------------------

func manipulation_surface(surface_id: String) -> ManipSurface:
	return _surface if surface_id == SURFACE_ID else null


## The hands knob rests where the model's run left it (the middle once let go).
func _knob_pose(_id: String) -> Transform3D:
	return _surface.pose(Vector2(hand_x, 0.0), HANDS_BOX * 0.5)


func manipulation_started(id: String) -> void:
	_last_x = NAN
	_travel = 0.0
	_window = 0.0
	super(id)


## The finger moves the hands knob along its line (the paws follow it, SoapProps); the way it
## went is summed for the rub.
func _knob_inputs(id: String, xf: Transform3D) -> Dictionary:
	if holding != id:
		return {}
	var x := clampf(_surface.to_plane(xf.origin).x, -SoapProps.RUB_HALF, SoapProps.RUB_HALF)
	if not is_nan(_last_x):
		_travel += absf(x - _last_x)
	_last_x = x
	hand_x = x
	return {}


## Let go (or put back): the rubbing stops, the hand goes back to the middle.
func manipulation_placed(id: String, transform: Transform3D) -> void:
	super(id, transform)
	_let_go()


func manipulation_cancelled(id: String) -> void:
	super(id)
	_let_go()


func _let_go() -> void:
	hand_x = 0.0
	_last_x = NAN
	_travel = 0.0
	_window = 0.0
	_set_rubbing(false)
	_show()
	_update_status(true)


## A rub is an event, not a place.
func placements() -> Dictionary:
	return {}


## Judged once the run has its result and the finger is up, or at once when the hand came clean.
func settled() -> bool:
	var m := model as SoapModel
	return m.decided() and (holding == "" or m.clean())


## Every RUB_WINDOW s while the hand is held: rubbing if it went at least RUB_SPEED m/s.
func _physics_process(delta: float) -> void:
	if holding == HANDS_ID:
		_window += delta
		if _window >= RUB_WINDOW - 1e-6:
			_set_rubbing(_travel >= RUB_SPEED * _window)
			_travel = 0.0
			_window = 0.0
	super(delta)


func _set_rubbing(on: bool) -> void:
	var m := model as SoapModel
	if on == m.rubbing():
		return
	m.set_rubbing(on)
	if is_inside_tree():
		_show()
	_update_status(true)


func _process(delta: float) -> void:
	super(delta)
	props.advance(delta)
	_record()


# --- what the panels and the cast read ------------------------------------------------------------

func _redraw() -> void:
	var m := model as SoapModel
	props.show(m, hand_x, not m.touched() and holding == "")


## Words only (no number on the screen): the hands, the germs, the rubbing.
func observations() -> Dictionary:
	var m := model as SoapModel
	var left := m.left()
	var hands := Locale.t("soap.hands.clean")
	match m.hand():
		SoapModel.SOIL:
			if left >= 0.5:
				hands = Locale.t("soap.hands.soil")
			elif left > 0.0:
				hands = Locale.t("soap.hands.soil_little")
		SoapModel.BUTTER:
			if left >= 0.5:
				hands = Locale.t("soap.hands.butter")
			elif left > 0.0:
				hands = Locale.t("soap.hands.butter_little")
		SoapModel.GERMS:
			hands = Locale.t("soap.hands.looks_clean")
	var germs := Locale.t("soap.germs.unknown")
	if m.hand() == SoapModel.GERMS:
		var g := m.input("germs")
		if g <= 0.0:
			germs = Locale.t("soap.germs.gone")
		elif g >= 1.0:
			germs = Locale.t("soap.germs.many")
		else:
			germs = Locale.t("soap.germs.fewer") if m.rubbing() else Locale.t("soap.germs.left")
	var rub := Locale.t("soap.rub.none")
	if m.rubbing():
		rub = Locale.t("soap.rub.now")
	elif m.touched():
		rub = Locale.t("soap.rub.long") if m.input("scrub") >= SoapModel.GERM_S else Locale.t("soap.rub.short")
	return {"hands": hands, "germs": germs, "rub": rub}


## Dugi points at the paws.
func explain_point() -> Vector3:
	return SoapProps.UPPER_AT


## The camera follows the basin's middle.
func follow_point() -> Vector3:
	return Vector3(0.2, 0.86, 0.0)


## The dirt left on the hand (%, 자세히: the units are only there) against the rubbing time, and where
## the run is now.
func graph_series() -> Dictionary:
	var m := model as SoapModel
	return {"left": _trace, "now": PackedVector2Array([Vector2(minf(m.input("time"), GRAPH_MAX), m.left() * 100.0)])}


func graph_revision() -> int:
	var m := model as SoapModel
	var key := Vector2(snappedf(m.input("time"), GRAPH_STEP), snappedf(m.left() * 100.0, 1.0) + 1000.0 * m.hand())
	if key != _graph_key:
		_graph_key = key
		_graph_revision += 1
	return _graph_revision


## A point every GRAPH_STEP s of rubbing; a new run (the time back at 0) starts it over.
func _record() -> void:
	var m := model as SoapModel
	var t := m.input("time")
	if not _trace.is_empty() and t < _trace[_trace.size() - 1].x:
		_trace.clear()
	if (_trace.is_empty() or t - _trace[_trace.size() - 1].x >= GRAPH_STEP) and t <= GRAPH_MAX:
		_trace.append(Vector2(t, m.left() * 100.0))
