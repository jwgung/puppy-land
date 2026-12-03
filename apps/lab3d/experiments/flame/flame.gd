## 불꽃 색 (#167; Curie Island's twelfth spot, the big scene, docs/islands/curie-missions.md 12 and curie-lines.md 12; the
## approved mockup scene): the rainbow lighthouse's lantern deck, the fire in its brass brazier, the crystal lens behind it,
## the powder jars at its right and the bread cat on its crates at its left holding the long spoon over the fire. The child
## picks the powder (the condition buttons, 왼쪽 아래: 소금 / 구리 가루 / 불꽃놀이 가루, pictures only) and taps the spoon (a
## hold object with the tap hand guide, as the bubble lab's): the cat tips it, the powder falls in grains into the fire's
## foot, the flame takes the powder's colour from the foot up, flares and throws sparks.
## - Stage 1: the orange fire turns yellow with salt.
## - Stage 2: the fire burns green (a hidden powder); the child pours the powder that makes it green (copper).
## - Stage 3: yellow, green, red in turn (picking each powder in between keeps the order: the lanterns under the roof
##   light one by one); a wrong one starts the order again from yellow. All three fit the lens and light the lighthouse
##   (FlameGame), and the fire turns rainbow.
##
## Model: FlameModel (rules; states only). The lab only draws it (EarthLab): the stages are judged on its status ("yellow"
## stage 1, "matched" stage 2, "lit" stage 3), never on a number on the screen. One tap = one pour; the conditions are
## locked while a pour is under way.
class_name FlameLab
extends EarthLab

const SPOON_ID := "spoon"
const COND_CONTROL := "cond"
## The knob: a box this big round the spoon's bowl (m: big for a finger on a phone).
const SPOON_KNOB := 1.4
## The condition buttons' option ids and their powders.
const POWDER_OF := {"salt": FlameModel.SALT, "copper": FlameModel.COPPER, "firework": FlameModel.FIREWORK}
## The graph (자세히): each powder's light (a line at its wavelength, nm, up to the brightest's 100 %) and the flame's now.
const GRAPH_TOP := 100.0

var props := FlameProps.new()
## Seconds since the cat started to pour (-1: no pour under way).
var pour_t := -1.0
var _landed := false
var _task_due := -1.0        # a task to take at the next reset (a stage just cleared), -1 none
var _keep_result := false    # the next reset keeps the finished round's result (more play after the card)
var _keep_order := false     # the next reset (a powder picked in stage 3's order) keeps the order so far
var _graph_key := Vector3.INF
var _graph_revision := 0


func _init() -> void:
	model = FlameModel.new()


func _build_world() -> void:
	props.build(self)
	add_knob(SPOON_ID, "SpoonKnob", SPOON_KNOB)
	game = FlameGame.new(self)
	add_child(game)
	game.build()


## 소금 / 구리 가루 / 불꽃놀이 가루 (kept across 다시). In stage 3's order a new powder goes on with the order so far.
func _apply_control(id: String, value: Variant) -> void:
	if id != COND_CONTROL:
		return
	_keep_result = false
	var m := model as FlameModel
	_keep_order = m.task() == FlameModel.ORDER and m.poured() and m.status() != FlameModel.LIT and is_inside_tree()
	m.set_condition(float(POWDER_OF.get(str(value), FlameModel.SALT)))
	props.set_powder(m.condition())


## The three buttons are locked while a pour is under way (from the tap until the spoon is level again).
func conditions_locked() -> bool:
	return (model as FlameModel).pouring()


# --- the round --------------------------------------------------------------------------------------

## The stage changed: its task (stage 1 a change of colour, 2 the mystery flame, 3 the order). A stage just cleared keeps
## its look until the next reset; a finished round shows the result (the lit lighthouse).
func set_game_stage(stage: int, stamps: int, just_cleared: bool) -> void:
	super(stage, stamps, just_cleared)
	var task := task_of(stage)
	if just_cleared and (model as FlameModel).task() != task:
		_task_due = task
	else:
		_set_task(task)
	if stage < 0:
		_keep_result = true
		if not just_cleared:
			_finish()
		return
	_keep_result = false


## The task of stage `stage` (-1: the round is done: the last stage's).
static func task_of(stage: int) -> float:
	match stage:
		0:
			return FlameModel.CHANGE
		1:
			return FlameModel.GUESS
	return FlameModel.ORDER


func _set_task(task: float) -> void:
	_task_due = -1.0
	var m := model as FlameModel
	if m.task() == task:
		return
	m.set_task(task)
	m.reset()
	props.reset(m)
	if is_inside_tree():
		_show()


## The finished round's look: the three powders in order, the lighthouse lit, the fire rainbow.
func _finish() -> void:
	var m := model as FlameModel
	m.finish()
	pour_t = -1.0
	_landed = false
	props.finish_pose(m)
	if is_inside_tree():
		_show()
	_update_status(true)


func reset_run() -> void:
	if _keep_result:
		# More play after the round's card: the result stays until 다시 or a powder (the next reset).
		_keep_result = false
		reset_count += 1
		_finish()
		if game != null:
			game.run_reset()
		return
	if _keep_order:
		# Stage 3: the next powder picked; the order so far stays, the spoon is filled with the new powder.
		_keep_order = false
		reset_count += 1
		props.refill()
		_update_status(true)
		return
	if _task_due >= 0.0:
		_set_task(_task_due)
	pour_t = -1.0
	_landed = false
	super()
	props.reset(model as FlameModel)
	if game != null:
		game.run_reset()


# --- the hand ---------------------------------------------------------------------------------------

## The knob stays on the spoon's bowl wherever the cat holds it.
func _knob_pose(_id: String) -> Transform3D:
	return Transform3D(Basis(), props.spoon.position)


## The tap: the cat tips the spoon (a pour under way goes on; a finished round's look starts over first).
func hold_started(id: String) -> void:
	if id != SPOON_ID or (model as FlameModel).pouring():
		return
	if (model as FlameModel).status() == FlameModel.LIT:
		_keep_result = false
		_keep_order = false
		reset_run()
	pour_t = 0.0
	_landed = false
	(model as FlameModel).set_pouring(true)
	props.refill()
	_update_status(true)


func pour() -> void:
	hold_started(SPOON_ID)


## Judged once the powder is in and the spoon level again (FlameModel.RESULTS), no finger on the knob.
func settled() -> bool:
	var m := model as FlameModel
	return holding == "" and not m.pouring() and m.status() in FlameModel.RESULTS


func _process(delta: float) -> void:
	super(delta)
	var m := model as FlameModel
	if m.pouring():
		pour_t += delta
		if not _landed and pour_t >= FlameProps.land_s():
			_landed = true
			m.land()
			props.land(m.hue())
			_update_status(true)
		if pour_t >= FlameProps.pour_end_s():
			m.set_pouring(false)
			_update_status(true)
	props.advance(delta, pour_t if m.pouring() else -1.0, m, (game as FlameGame).light() if game != null else 0.0)
	(knobs[SPOON_ID] as Node3D).global_position = props.spoon.position


# --- what the panels and the cast read ------------------------------------------------------------

func _redraw() -> void:
	pass


## Words only (no number on the screen): the flame's colour, the powder on the spoon, how far the order has come.
func observations() -> Dictionary:
	var m := model as FlameModel
	return {
		"flame": _flame_word(m, props.rainbow),
		"powder": _powder_word(m.condition()),
		"order": _order_word(m),
	}


static func _flame_word(m: FlameModel, rainbow: bool) -> String:
	if rainbow or m.status() == FlameModel.LIT:
		return Locale.t("flame.flame.rainbow")
	match m.hue():
		FlameModel.Hue.YELLOW:
			return Locale.t("flame.flame.yellow")
		FlameModel.Hue.GREEN:
			return Locale.t("flame.flame.green")
		FlameModel.Hue.RED:
			return Locale.t("flame.flame.red")
	return Locale.t("flame.flame.orange")


static func _powder_word(powder: float) -> String:
	match powder:
		FlameModel.COPPER:
			return Locale.t("flame.powder.copper")
		FlameModel.FIREWORK:
			return Locale.t("flame.powder.firework")
	return Locale.t("flame.powder.salt")


static func _order_word(m: FlameModel) -> String:
	if m.task() == FlameModel.ORDER:
		if m.status() == FlameModel.WRONG:
			return Locale.t("flame.order.again")
		if m.step_count() >= FlameModel.SEQUENCE.size():
			return Locale.t("flame.order.done")
		match m.step_count():
			1:
				return Locale.t("flame.order.step1")
			2:
				return Locale.t("flame.order.step2")
	return Locale.t("flame.order.none")


## Each powder's light: a line at its wavelength (nm) up to 100 % (자세히: the units are only there); the flame's light
## now (none for the wood fire's orange).
func graph_series() -> Dictionary:
	var out := {}
	for id: String in POWDER_OF:
		var nm := float(FlameModel.LINE_NM[POWDER_OF[id]])
		out[id] = PackedVector2Array([Vector2(nm, 0.0), Vector2(nm, GRAPH_TOP)])
	var m := model as FlameModel
	var now := PackedVector2Array()
	if m.poured() or m.task() == FlameModel.GUESS:
		for id: String in POWDER_OF:
			if FlameModel.hue_of(POWDER_OF[id]) == m.hue():
				now.append(Vector2(float(FlameModel.LINE_NM[POWDER_OF[id]]), GRAPH_TOP))
	out["now"] = now
	return out


func graph_revision() -> int:
	var m := model as FlameModel
	var key := Vector3(m.hue(), m.input("poured") + 10.0 * m.task(), m.step_count())
	if key != _graph_key:
		_graph_key = key
		_graph_revision += 1
	return _graph_revision


## Puppy's result bubble keeps clear of the fire and the lens behind it.
func keep_in_sight() -> Array[AABB]:
	var r := FlameGame.LENS_SIZE * SundialArt.SPAN + FlameGame.APART
	var top := FlameGame.LENS_AT.y + r
	return [AABB(Vector3(-r, 0.0, FlameGame.LENS_AT.z), Vector3(r * 2.0, top, FlameGame.LENS_AT.z * -2.0))]


## Dugi points at the fire.
func explain_point() -> Vector3:
	return props.flame_mark.position


## The camera follows the fire.
func follow_point() -> Vector3:
	return props.flame_mark.position
