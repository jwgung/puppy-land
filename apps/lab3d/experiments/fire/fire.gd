## 불이 타려면 (#165; Curie Island's tenth spot, docs/islands/curie-missions.md 10 and curie-lines.md 10; the approved
## mockup scene): the lighthouse hill's candle table, a candle burning on a saucer, a glass box behind with the piece in
## it. The child picks what covers the candle with the condition buttons (왼쪽 아래: 작은 컵 / 큰 컵 / 거품 병); only the
## picked one stands on the table at the right (the small or the big glass cup upside down, or the bubble bottle), and
## the child drags it to the candle:
## - a cup is lifted and follows the finger; let go over the candle it comes down over it, anywhere else it goes back.
##   Under it the air runs out (FireModel), the flame shrinks and goes out and smoke fills the cup's top. Picking the cup
##   up off a burning candle lets fresh air in; picking it up after the flame went out starts the run over;
## - the bubble bottle (stage 3) is tipped towards the candle as far as the finger drags it: the bread cat takes it in
##   both paws, lifts and tips it; let go tipped far enough it stays tipped and the gas falls out, pools round the candle
##   and puts the flame out, then the cat puts it back down and cheers; let go short of that it goes back upright;
## - a tap on the candle's wick pulls it long (the danger: the flame flares, the cat steps back); a second tap makes it
##   short again. The guide hand never shows it.
##
## Model: FireModel (rules; states only). The lab only draws it (EarthLab): the stages are judged on its status
## (FireModel.OUT stage 1, LASTED stage 2, SMOTHERED stage 3; FLARED is a miss), never on a number on the screen. The
## conditions are locked while the candle is being covered and still burns.
class_name FireLab
extends EarthLab

const CUP_ID := "cup"
const BOTTLE_ID := "bottle"
const WICK_ID := "wick"
const COND_CONTROL := "cond"
## The knobs: the cup's and the bottle's box (m, big for a finger on a phone) and how high over the table they sit, the
## wick's box and how far over the wick's top.
const CUP_KNOB := 1.0
const CUP_KNOB_Y := 0.5
const BOTTLE_KNOB := 1.0
const BOTTLE_KNOB_Y := 0.45
const WICK_KNOB := 0.5
const WICK_KNOB_UP := 0.15
## The cup's line: how far past the candle and past its place it may be dragged (m), and how near the candle's middle
## it must be let go to come down over it (m).
const REACH := 0.4
const COVER_REACH := 0.35
## The bottle's line: the finger's way from its place towards the candle that tips it all the way (m), and the share of
## that way it must be let go past to stay tipped and pour.
const TIP_REACH := 0.7
const POUR_FROM := 0.6
## Where a knob not in use waits (far under the island: nothing picks it there).
const PARKED := Vector3(0.0, -50.0, 0.0)
## The flame's air below which the flame card says it is shrinking.
const SHRINKING_AIR := 0.6
## The graph (자세히): the usable oxygen left against the seconds since the cup went down (the gas: since it began to fall).
const GRAPH_STEP := 0.1
const GRAPH_S := 10.0

var props := FireProps.new()
var _surfaces := {}
var _keep_result := false    # the next reset keeps the finished round's result (more play after the card)
var _pour_t := 0.0           # seconds the gas has been falling (the graph's clock for the gas)
var _lines := {}
var _graph_key := Vector3.INF
var _graph_revision := 0


func _init() -> void:
	model = FireModel.new()


func _build_world() -> void:
	props.build(self)
	add_knob(CUP_ID, "CupKnob", CUP_KNOB)
	add_knob(BOTTLE_ID, "BottleKnob", BOTTLE_KNOB)
	add_knob(WICK_ID, "WickKnob", WICK_KNOB)
	var cup_line := Transform3D(Basis(), Vector3(0.0, KitchenSet.TABLE_TOP + CUP_KNOB_Y, FireProps.CUP_Z))
	var far := float(FireProps.CUPS[FireProps.CUPS.size() - 1][2])
	_surfaces[CUP_ID] = ManipSurface.new(cup_line, Vector2(FireProps.CANDLE_AT.x - REACH, 0.0), Vector2(far + REACH, 0.0))
	var rest := FireProps.BOTTLE_REST
	var bottle_line := Transform3D(Basis(), Vector3(0.0, rest.y + BOTTLE_KNOB_Y, rest.z))
	_surfaces[BOTTLE_ID] = ManipSurface.new(bottle_line, Vector2(rest.x - TIP_REACH, 0.0), Vector2(rest.x, 0.0))
	game = FireGame.new(self)
	add_child(game)
	game.build()


## 작은 컵 / 큰 컵 / 거품 병 (kept across 다시): the run starts over (EarthLab._restart).
func _apply_control(id: String, value: Variant) -> void:
	if id != COND_CONTROL:
		return
	_keep_result = false
	var kind := FireModel.SMALL
	match str(value):
		"big":
			kind = FireModel.BIG
		"bottle":
			kind = FireModel.BOTTLE
	(model as FireModel).set_condition(kind)
	props.set_condition(int(kind))


## The three buttons are locked while the candle is being covered and still burns (a cup coming down or over it, the gas
## falling).
func conditions_locked() -> bool:
	var m := model as FireModel
	return not m.is_out() and (m.covered() or m.pouring() or props.cup_falling())


# --- the round --------------------------------------------------------------------------------------

## A finished round shows the result (the flame out), not the bare start.
func set_game_stage(stage: int, stamps: int, just_cleared: bool) -> void:
	super(stage, stamps, just_cleared)
	if stage < 0:
		_keep_result = true
		if not just_cleared:
			_finish()
		return
	_keep_result = false


## The finished round's look: the flame out by the condition's way.
func _finish() -> void:
	var m := model as FireModel
	m.finish()
	props.finish_pose(m)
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
	props.reset()
	_pour_t = 0.0
	super()
	if game != null:
		game.run_reset()


## The run starts over with the cup or the bottle in the finger (picked up after the flame went out): the model back at
## the start, the flame lit again, what the finger holds stays where it is.
func _start_over_held() -> void:
	reset_count += 1
	model.reset()
	props.relight()
	props.set_long_wick(false)
	_pour_t = 0.0
	if game != null:
		game.run_reset()
	_update_status(true)


# --- the hand ---------------------------------------------------------------------------------------

func manipulation_surface(surface_id: String) -> ManipSurface:
	return _surfaces.get(surface_id)


## The cup for the cups' conditions, the bottle for the bottle's, the wick while nothing covers the candle and it burns.
func manipulation_body(id: String) -> PhysicsBody3D:
	return knobs.get(id) if offered(id) or holding == id else null


func offered(id: String) -> bool:
	var m := model as FireModel
	match id:
		CUP_ID:
			return m.cup_index() >= 0
		BOTTLE_ID:
			return m.cup_index() < 0
		WICK_ID:
			return not m.is_out() and not m.covered() and not m.pouring() and props.cup_state == FireProps.Cup.REST and props.tip == 0.0
	return false


## The cup's knob rides the cup; the bottle's sits on its line where the bottle's tip is; the wick's over the wick's top.
## A knob not offered waits far away.
func _knob_pose(id: String) -> Transform3D:
	if not offered(id):
		return Transform3D(Basis(), PARKED)
	match id:
		CUP_ID:
			return Transform3D(Basis(), Vector3(props.cup_x, KitchenSet.TABLE_TOP + CUP_KNOB_Y, FireProps.CUP_Z))
		BOTTLE_ID:
			var rest := FireProps.BOTTLE_REST
			return Transform3D(Basis(), Vector3(rest.x - TIP_REACH * props.tip_goal, rest.y + BOTTLE_KNOB_Y, rest.z))
	return Transform3D(Basis(), props.wick_top() + Vector3.UP * WICK_KNOB_UP)


## Picked up: the cup lets fresh air in (or, the flame out, the run starts over); the bottle likewise.
func manipulation_started(id: String) -> void:
	var m := model as FireModel
	if m.is_out():
		_start_over_held()
	elif id == CUP_ID and m.covered():
		m.uncover()
	super(id)


## Nothing in the model follows the knob while it is held (the props read it in _process).
func _knob_inputs(_id: String, _xf: Transform3D) -> Dictionary:
	return {}


## Let go: the cup over the candle comes down on it, anywhere else it goes back; the bottle tipped far enough stays tipped
## (the gas falls out), short of that it goes back upright.
func manipulation_placed(id: String, transform: Transform3D) -> void:
	match id:
		CUP_ID:
			if absf(transform.origin.x - FireProps.CANDLE_AT.x) <= COVER_REACH:
				props.put_over()
			else:
				props.put_back()
		BOTTLE_ID:
			props.hold_tip(1.0 if _tip_of(transform.origin.x) >= POUR_FROM else 0.0)
	super(id, transform)


func manipulation_cancelled(id: String) -> void:
	match id:
		CUP_ID:
			props.put_back()
		BOTTLE_ID:
			props.hold_tip(0.0)
	super(id)


## Putting a cup down or tipping the bottle is an event, not a place.
func placements() -> Dictionary:
	return {}


## The bottle's tip (0..1) for its knob at `x` on its line.
static func _tip_of(x: float) -> float:
	return clampf((FireProps.BOTTLE_REST.x - x) / TIP_REACH, 0.0, 1.0)


## The tap on the wick: long, or short again.
func hold_started(id: String) -> void:
	if id != WICK_ID or not offered(WICK_ID):
		return
	var m := model as FireModel
	m.set_long_wick(not m.long_wick())
	props.set_long_wick(m.long_wick())
	_update_status(true)


## Judged when no finger holds anything and the flame is out, or it flared.
func settled() -> bool:
	var status := model.status()
	return holding == "" and (status in FireModel.GONE_OUT or status == FireModel.FLARED)


func _process(delta: float) -> void:
	super(delta)
	var m := model as FireModel
	if holding == CUP_ID:
		props.carry(knobs[CUP_ID].global_position.x)
	elif holding == BOTTLE_ID:
		props.hold_tip(_tip_of(knobs[BOTTLE_ID].global_position.x))
	if props.cup_landed() and not m.covered() and holding == "":
		m.cover()
		_update_status(true)
	if not m.is_out() and m.pouring() != props.flowing():
		m.set_pouring(props.flowing())
		_update_status(true)
	if m.pouring() and not m.is_out():
		_pour_t += delta
	props.advance(delta, m)
	_show()


# --- what the panels and the cast read ------------------------------------------------------------

func _redraw() -> void:
	pass


## Words only (no number on the screen): the flame, what covers the candle, how long it burned.
func observations() -> Dictionary:
	var m := model as FireModel
	var status := m.status()
	return {
		"flame": _flame_word(status, m.air()),
		"cover": _cover_word(m),
		"time": _time_word(status),
	}


static func _flame_word(status: String, air: float) -> String:
	if status in FireModel.GONE_OUT:
		return Locale.t("fire.flame.out")
	if status == FireModel.FLARED:
		return Locale.t("fire.flame.flared")
	if status in [FireModel.COVERED, FireModel.POURING] and air < SHRINKING_AIR:
		return Locale.t("fire.flame.shrinking")
	return Locale.t("fire.flame.burning")


static func _cover_word(m: FireModel) -> String:
	if m.pool() > 0.0:
		return Locale.t("fire.cover.gas")
	if not m.covered():
		return Locale.t("fire.cover.none")
	return Locale.t("fire.cover.big") if m.cup_index() == 1 else Locale.t("fire.cover.small")


static func _time_word(status: String) -> String:
	match status:
		FireModel.OUT:
			return Locale.t("fire.time.short")
		FireModel.LASTED:
			return Locale.t("fire.time.long")
		FireModel.SMOTHERED:
			return Locale.t("fire.time.gas")
	return Locale.t("fire.time.wait")


## The usable oxygen left (% of what fresh air gives the flame) against the seconds since the small or the big cup went
## down, and the flame's air over the gas against the seconds since it began to fall (자세히: the units are only there);
## where the run is now.
func graph_series() -> Dictionary:
	if _lines.is_empty():
		for id: String in ["small", "big", "gas"]:
			var line := PackedVector2Array()
			var t := 0.0
			while t <= GRAPH_S + 1e-9:
				var air := FireModel.air_over_gas(FireModel.POOL_RATE * t) if id == "gas" \
					else maxf(0.0, 1.0 - t / FireModel.burn_seconds(FireModel.CUP_LITRES[0 if id == "small" else 1]))
				line.append(Vector2(t, 100.0 * air))
				t += GRAPH_STEP
			_lines[id] = line
	var m := model as FireModel
	var now := PackedVector2Array()
	if m.covered():
		now.append(Vector2(minf(m.burned(), GRAPH_S), 100.0 * m.air()))
	elif m.pool() > 0.0:
		now.append(Vector2(minf(_pour_t, GRAPH_S), 100.0 * m.air()))
	return {"small": _lines.small, "big": _lines.big, "gas": _lines.gas, "now": now}


func graph_revision() -> int:
	var m := model as FireModel
	var key := Vector3(snappedf(m.burned() + _pour_t, GRAPH_STEP), snappedf(m.air(), 0.01), m.condition() + 10.0 * m.input("cover"))
	if key != _graph_key:
		_graph_key = key
		_graph_revision += 1
	return _graph_revision


## Puppy's result bubble keeps clear of the candle and the big cup over it.
func keep_in_sight() -> Array[AABB]:
	var r := float(FireProps.CUPS[1][0])
	var tall := float(FireProps.CUPS[1][1]) + FireProps.CUP_HIGH
	return [AABB(FireProps.CANDLE_AT - Vector3(r, 0.0, r), Vector3(r * 2.0, tall, r * 2.0))]


## Dugi points at the flame.
func explain_point() -> Vector3:
	return props.wick_top() + Vector3.UP * WICK_KNOB_UP


## The camera follows the candle.
func follow_point() -> Vector3:
	return FireProps.CANDLE_AT + Vector3.UP * FireProps.CUP_HIGH
