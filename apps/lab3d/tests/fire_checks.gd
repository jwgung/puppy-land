## 불이 타려면 (#165, 2026-12-02; Curie Island's tenth spot):
## - the data: a valid definition, a curie island lab, the three condition buttons (code-drawn pictures, one row on every
##   stage), the cup and the bottle dragged towards the candle (the guide's end the candle's side), the wick a tap; the
##   question's pictures and Dugi's card are code drawn;
## - the Korean lines are docs/islands/curie-lines.md section 10 word for word (야옹이 worried, Puppy's clue, Dugi's caution
##   with the "(주의) " lead and his three-things line with its card, the question, the riddle, the three stages with their
##   wrong-button lines); the mission doc's section 10 has the same conditions and the long wick's danger; Puppy's lines
##   are short with no science words, digits or symbols; every Korean line is 반말; English has every line;
## - the model: deterministic; the textbook (the oxygen a cup's air gives the flame: the small cup 3.2 s, the big one 2.5
##   times as long, a long wick twice as fast; the gas puts it out once it covers the wick);
## - the judging (MissionRound on the real lab): out under the small cup, longer under the big one, out under the gas, the
##   long wick a miss; the wrong button says Puppy's line; the conditions locked while the candle is being covered;
## - the hand (the shell's Manipulator): the cup dragged over the candle comes down on it, short of it goes back; the
##   bottle dragged towards the candle is tipped and pours; a tap on the wick flares the flame;
## - only the picked cup or the bottle on the table (one at a time, a new pick grows in);
## - the motion (the plan's criteria): the flame always flickers, it shrinks under the cup from the moment it is down, the big
##   cup keeps it longer, the smoke puffs within their budget, the carried cup leans and bounces, the gas pools and climbs,
##   the bottle's liquid stays level and its bubbles rise; the cat cheers, steps back from the flare and holds the bottle
##   whenever it is off the table;
## - the finished round, the draw and MultiMesh budgets, no number on the screen, the screen's buttons, what matters in view
##   on the phone, the desktop and the tablet, the spot, the pictures, the opening, the piece in the glass box.
extends RefCounted

const ID := "fire"
const LINES_PATH := "res://../../docs/islands/curie-lines.md"
const MISSIONS_PATH := "res://../../docs/islands/curie-missions.md"
const VIEW_3D := "res://scripts/shell/view_3d.gd"
const UI_THEME := "res://scripts/app/ui_theme.gd"
const EXPERIMENT_SCREEN := "res://scripts/shell/experiment_screen.gd"
const WARNING := "(주의) "
const VIEW_SIZE := Vector2(1152, 720)
const PHONE := Vector2(1560, 720)
const TABLET := Vector2(1152, 720)
const DESKTOP := Vector2(1280, 720)
const EDGE := 0.03
const BOTTOM_FREE := 0.8
const TOP_FREE := 0.38
const LEFT_BAND := 680.0
const LINE_MAX := 24
const STEP := 1.0 / 60.0
## Seconds to play after a cup is let go over the candle / the bottle tipped before the flame must be out (the cup's fall,
## its air, the gas's climb), and before it must not be yet.
const SMALL_OUT_S := 5.0
const BIG_OUT_S := 11.0
const GAS_OUT_S := 9.0
const EARLY_S := 2.0
## The budgets: the lab's draws (art-direction.md 8 asks 16; a lab with the bread cat and a piece game is over it: this one 21 with
## a cup, 23 with the bottle, the bubble lab's 24; only the picked cup is drawn, one draw fewer than both cups), the smoke and
## gas and bottle-bubble MultiMesh instances, the props' own vertices.
const DRAWS_MAX := 23
const CUP_DRAWS_MAX := 21
const INSTANCES_MAX := 50
const PROP_VERTICES_MAX := 15000
## The flame's biggest change in one frame while it shrinks (share of its size) and how much a still flame flickers at
## least (its scale between two moments).
const FLAME_STEP_MAX := 0.05
const FLICKER_MIN := 0.002
## Seconds after the cup is down by which the flame must already be smaller.
const SHRINK_FROM_S := 0.3

var tree: SceneTree
var expect: Callable


func _init(scene_tree: SceneTree, expect_fn: Callable) -> void:
	tree = scene_tree
	expect = expect_fn


func run() -> void:
	var store := ProgressStore.path
	ProgressStore.path = ProgressStore.TEST_PATH   # the checks delete the store: never the child's
	var lang := Locale.lang
	if lang != "ko":
		Locale.set_language("ko")
	check_data()
	check_doc_lines()
	check_missions_doc()
	check_result_lines()
	check_banmal()
	check_model()
	check_textbook()
	await check_judging()
	await check_lock()
	await check_hand()
	await check_one_thing()
	await check_motion()
	await check_longer()
	await check_bottle()
	await check_cat()
	await check_finish()
	await check_budget()
	await check_no_numbers()
	await check_screen()
	await check_in_view()
	check_spot()
	await check_pictures()
	check_opening()
	await check_piece()
	if Locale.lang != lang:
		Locale.set_language(lang)
	DirAccess.remove_absolute(ProgressStore.path)
	ProgressStore.path = store


func _definition() -> Dictionary:
	return ExperimentRegistry.find(ID)


func _lab() -> FireLab:
	var lab := FireLab.new()
	lab.definition = ExperimentDefinition.new(_definition())
	return lab


## A lab in the tree at stage `stage` (0..2) with condition `cond`, the run reset.
func _lab_at(stage: int, cond: String) -> FireLab:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	_at(lab, stage, cond)
	return lab


static func _m(lab: FireLab) -> FireModel:
	return lab.model as FireModel


static func _at(lab: FireLab, stage: int, cond: String) -> void:
	lab.set_game_stage(stage, stage, false)
	lab.set_control(FireLab.COND_CONTROL, cond)
	lab.reset_run()


## Plays `lab` for `seconds` by hand: its physics step and its frame, one fixed step at a time (no engine frames pass).
static func _play(lab: FireLab, seconds: float) -> void:
	for k in int(round(seconds / STEP)):
		lab._physics_process(STEP)
		lab._process(STEP)


## The child's drag of the cup to `x` (held a moment there, then let go), through the lab's manipulation calls.
static func _drag_cup(lab: FireLab, x: float) -> void:
	lab.manipulation_started(FireLab.CUP_ID)
	var knob: StaticBody3D = lab.knobs[FireLab.CUP_ID]
	knob.global_position = Vector3(x, knob.global_position.y, knob.global_position.z)
	_play(lab, 0.8)
	lab.manipulation_placed(FireLab.CUP_ID, knob.global_transform)


## The child's drag of the bottle `share` of its way towards the candle, then let go.
static func _drag_bottle(lab: FireLab, share: float) -> void:
	lab.manipulation_started(FireLab.BOTTLE_ID)
	var knob: StaticBody3D = lab.knobs[FireLab.BOTTLE_ID]
	knob.global_position = Vector3(FireProps.BOTTLE_REST.x - FireLab.TIP_REACH * share, knob.global_position.y, knob.global_position.z)
	_play(lab, 0.5)
	lab.manipulation_placed(FireLab.BOTTLE_ID, knob.global_transform)


## What the child does in a judging case: "cover" (the cup over the candle), "tip" (the bottle), "wick" (a tap on it).
static func _act(lab: FireLab, action: String) -> void:
	match action:
		"cover":
			_drag_cup(lab, FireProps.CANDLE_AT.x)
		"tip":
			_drag_bottle(lab, 1.0)
		"wick":
			lab.hold_started(FireLab.WICK_ID)
			lab.hold_ended(FireLab.WICK_ID)


# --- the data -------------------------------------------------------------------------------------

func check_data() -> void:
	var definition := _definition()
	var problems := []
	if definition.is_empty():
		expect.call(false, "fire: the definition loads", "not found")
		return
	problems.append_array(ExperimentRegistry.validate(definition))
	var island := ExperimentRegistry.island_labs("curie").map(func(d: Dictionary) -> String: return str(d.id))
	if not ID in island or ExperimentRegistry.island_of(ID) != "curie":
		problems.append("curie's labs %s" % str(island))
	if ExperimentRegistry.load_all().any(func(d: Dictionary) -> bool: return d.id == ID):
		problems.append("listed with the first island's labs")
	var picks: Array = definition.kid.picks.cond
	if picks.map(func(p: Dictionary) -> String: return str(p.value)) != ["small", "big", "bottle"] \
			or picks.map(func(p: Dictionary) -> String: return str(p.label)) != ["작은 컵", "큰 컵", "거품 병"] \
			or picks.map(func(p: Dictionary) -> String: return str(p.picture)) != FirePictures.COND_KINDS \
			or picks.any(func(p: Dictionary) -> bool: return not p.picture in PickPictures.KINDS):
		problems.append("the condition buttons %s" % str(picks))
	var objects: Array = definition.manipulation.objects
	var ids: Array = objects.map(func(o: Dictionary) -> String: return str(o.id))
	if ids != [FireLab.CUP_ID, FireLab.BOTTLE_ID, FireLab.WICK_ID] or objects[0].get("hold", false) or objects[1].get("hold", false) \
			or objects[0].get("guide_to", "") != "min" or objects[1].get("guide_to", "") != "min" \
			or not objects[2].get("hold", false) or objects[2].get("guide", "") != "tap":
		problems.append("the hand: %s" % str(objects))
	for choice: Dictionary in definition.predict.choices:
		if not choice.picture in PredictPictures.KINDS or not choice.picture in FirePictures.PREDICT_KINDS:
			problems.append("question picture %s" % choice.picture)
	if not "fire_triangle" in ExplainPictures.KINDS:
		problems.append("Dugi's card is not an explain picture")
	if PieceArt.of_experiment(ID) != PieceArt.of_island("curie"):
		problems.append("its piece is %s" % PieceArt.of_experiment(ID))
	for stage in 3:
		var groups := ConditionPicks.groups(definition, stage)
		if groups.size() != 1 or groups[0].control != FireLab.COND_CONTROL or (groups[0].presets as Array).size() != 3:
			problems.append("stage %d shows %s" % [stage + 1, str(groups.map(func(g: Dictionary) -> String: return g.control))])
	expect.call(problems.is_empty(), "fire: a valid definition, a curie island lab, the three condition buttons (작은 컵 / 큰 컵 / 거품 병, code-drawn pictures, one row on every stage), the cup and the bottle dragged to the candle, the wick a tap; code-drawn question pictures and card; the island's lens piece",
		"; ".join(problems))


## The section "## 10. 불이 타려면" of the lines doc: its numbered lines [who, face, text, picture], the question, the riddle
## and the stage table's rows (cells).
func _doc_section() -> Dictionary:
	var text := FileAccess.get_file_as_string(LINES_PATH)
	var start := text.find("## 10. 불이 타려면")
	var end := text.find("\n## ", start + 4)
	var out := {"lines": [], "rows": [], "question": {}, "text": ""}
	if start < 0:
		return out
	out.text = text.substr(start, end - start)
	var said := RegEx.create_from_string("^\\d+\\. (\\S+)\\((\\S+)\\): (.+)$")
	var asked := RegEx.create_from_string("^\\d+\\. 질문\\((\\S+), (\\S+)\\): (.+)$")
	for raw in str(out.text).split("\n"):
		var line := raw.strip_edges()
		var q := asked.search(line)
		if q != null:
			out.question = {"who": q.get_string(1), "face": q.get_string(2), "text": q.get_string(3)}
			continue
		var m := said.search(line)
		if m != null:
			var words := m.get_string(3)
			var cut := words.find(" [그림:")
			out.lines.append([m.get_string(1), m.get_string(2), words.substr(0, cut) if cut >= 0 else words, cut >= 0])
		elif line.begins_with("- 고르기:"):
			out.question.choices = Array(line.trim_prefix("- 고르기:").split("/")).map(func(c: String) -> String: return c.strip_edges().replace("**", ""))
			out.question.answer = Array(line.trim_prefix("- 고르기:").split("/")).find_custom(func(c: String) -> bool: return c.contains("**"))
		elif line.begins_with("- 이유:"):
			out.question.reason = line.trim_prefix("- 이유:").strip_edges()
		elif line.begins_with("- 다리:"):
			out.question.bridge = line.trim_prefix("- 다리:").strip_edges()
		elif line.begins_with("- 지도 수수께끼(퍼피):"):
			out.riddle = line.trim_prefix("- 지도 수수께끼(퍼피):").strip_edges()
		elif line.begins_with("| ") and line.substr(2, 1).is_valid_int():
			out.rows.append(Array(line.split("|")).slice(1, -1).map(func(c: String) -> String: return c.strip_edges()))
	return out


func check_doc_lines() -> void:
	var doc := _doc_section()
	var definition := _definition()
	var problems := []
	var faces := {"걱정": "worried", "생각": "thinking", "설명": "explain", "주의": "explain", "기쁨": "happy", "놀람": "surprised"}
	var who := {"야옹이": "yaongi", "빵고양이": "cat", "퍼피": "puppy", "두기두기": "dugi"}
	var opening: Array = MissionRound.first_visit_lines(definition) + MissionRound.intro_lines(definition)
	if doc.lines.size() != 4 or opening.size() != 4:
		problems.append("%d doc lines, %d opening lines" % [doc.lines.size(), opening.size()])
	else:
		for i in 4:
			var want: Array = doc.lines[i]
			var got: Dictionary = opening[i]
			var text: String = (WARNING if want[1] == "주의" else "") + str(want[2])
			var picture := str(got.get("picture", ""))
			if got.speaker != who.get(want[0], "?") or got.face != faces.get(want[1], "?") or got.text != text or (picture != "") != want[3] \
					or (want[3] and picture != "fire_triangle"):
				problems.append("line %d: %s/%s '%s' %s (doc %s)" % [i + 1, got.speaker, got.face, got.text, picture, str(want)])
	var predict := MissionRound.predict(definition)
	var q: Dictionary = doc.question
	var labels: Array = predict.choices.map(func(c: Dictionary) -> String: return str(c.label))
	var answer: int = predict.choices.map(func(c: Dictionary) -> String: return str(c.id)).find(str(predict.answer))
	if predict.question != q.get("text") or predict.get("question_face") != faces.get(q.get("face")) or labels != q.get("choices") \
			or predict.reason != q.get("reason") or predict.bridge != q.get("bridge") or answer != q.get("answer"):
		problems.append("the question %s (doc %s)" % [str(predict), str(q)])
	if Story.map_clue(definition) != doc.get("riddle"):
		problems.append("the riddle '%s' (doc '%s')" % [Story.map_clue(definition), doc.get("riddle")])
	var stages: Array = definition.missions.stages
	if doc.rows.size() != 3:
		problems.append("%d doc rows" % doc.rows.size())
	else:
		for i in 3:
			var stage: Dictionary = stages[i]
			var got := [str(i + 1), stage.text, stage.say, stage.win, stage.miss, stage.miss_conditions]
			if got != doc.rows[i]:
				problems.append("stage %d %s (doc %s)" % [i + 1, str(got), str(doc.rows[i])])
	expect.call(problems.is_empty(), "fire: the Korean lines are curie-lines.md 10 word for word (야옹이 worried, Puppy's clue, Dugi's caution with the \"(주의) \" lead, his three-things line with its card, the question, the riddle, the three stages with their wrong-button lines) with its faces",
		"; ".join(problems))


## curie-missions.md 10: the conditions as the buttons' words (작은 컵 / 큰 컵 / 거품 병), the long wick's danger, no bold
## science word (the section names none).
func check_missions_doc() -> void:
	var text := FileAccess.get_file_as_string(MISSIONS_PATH)
	var start := text.find("### 10. 불이 타려면")
	var section := text.substr(start, text.find("\n### ", start + 4) - start)
	var rows := []
	for raw in section.split("\n"):
		var line := raw.strip_edges()
		if line.begins_with("| ") and line.substr(2, 1).is_valid_int():
			rows.append(Array(line.split("|")).slice(1, -1).map(func(c: String) -> String: return c.strip_edges()))
	var labels := {}
	for p: Dictionary in _definition().kid.picks.cond:
		labels[str(p.value)] = str(p.label)
	var stages: Array = _definition().missions.stages
	var got_conditions: Array = stages.map(func(s: Dictionary) -> String: return labels.get(str(s.conditions.cond), "?"))
	var intro := str(_definition().kid.intro)
	var marks := RegEx.create_from_string("\\*\\*([^*]+)\\*\\*").search_all(intro)
	expect.call(start >= 0 and section.contains("**조건 단추**: 작은 컵 / 큰 컵 / 거품 병") and section.contains("심지가 너무 길면 불이 확 커지는 실패") \
			and rows.size() == 3 and rows.map(func(r: Array) -> String: return str(r[1])) == got_conditions \
			and got_conditions == ["작은 컵", "큰 컵", "거품 병"] and marks.is_empty() and not section.contains("과학 낱말"),
		"fire: curie-missions.md 10 has the conditions 작은 컵, 큰 컵, 거품 병 (the three buttons) and the long wick's danger; no bold science word",
		"%s / %s, marks %d" % [str(rows), str(got_conditions), marks.size()])


func check_result_lines() -> void:
	var problems := []
	var science := Story.science_words()
	var symbols := RegEx.create_from_string("[0-9%=+×/<>]")
	var definition := _definition()
	for stage: Dictionary in definition.missions.stages:
		for key: String in ["win", "miss", "miss_conditions"]:
			var line := str(stage.get(key, ""))
			if line == "" or line.length() > LINE_MAX or symbols.search(line) != null or science.any(func(w: String) -> bool: return line.contains(w)):
				problems.append("%s '%s'" % [key, line])
	for line: String in [Story.clue(definition), Story.map_clue(definition)]:
		if science.any(func(w: String) -> bool: return line.contains(w)):
			problems.append("science word in '%s'" % line)
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/experiments/fire.json"))
	Locale.lang = "en"
	var english: Dictionary = Locale.words("experiments/fire.json")
	var en: Dictionary = Locale.overlay(raw, english)
	var en_words := _word_keys().map(func(k: String) -> String: return Locale.t("fire." + k))
	Locale.lang = "ko"
	if english.is_empty() or en.story.get("keeper", "") == "" or en.story.get("clue", "") == "" \
			or en.missions.stages.any(func(s: Dictionary) -> bool: return ["text", "say", "win", "miss", "miss_conditions"].any(func(k: String) -> bool: return str(s.get(k, "")) == "")) \
			or en_words.any(func(w: String) -> bool: return w == "" or w.begins_with("fire.")) or not ExperimentRegistry.validate(en).is_empty():
		problems.append("English lines missing or invalid: %s" % str(ExperimentRegistry.validate(en)))
	expect.call(problems.is_empty(), "fire: Puppy's lines short (<= %d) with no science words, digits or symbols; English has every line" % LINE_MAX, "; ".join(problems))


static func _word_keys() -> Array:
	return ["flame.burning", "flame.shrinking", "flame.out", "flame.flared", "cover.none", "cover.small", "cover.big", "cover.gas",
		"time.wait", "time.short", "time.long", "time.gas"]


func check_banmal() -> void:
	var polite := RegEx.create_from_string("(요|세요|니다)([.!?…,*\\s]|$)")
	var found := []
	var walk := func(walk: Callable, where: String, value: Variant) -> void:
		if value is String:
			if polite.search(value) != null:
				found.append("%s: %s" % [where, value])
		elif value is Dictionary:
			for key in value:
				walk.call(walk, where + "." + str(key), value[key])
		elif value is Array:
			for i in value.size():
				walk.call(walk, "%s[%d]" % [where, i], value[i])
	walk.call(walk, ID, JSON.parse_string(FileAccess.get_file_as_string("res://content/locale/ko/experiments/fire.json")))
	for key: String in _word_keys():
		walk.call(walk, key, Locale.t("fire." + key))
	expect.call(found.is_empty(), "fire: every Korean line is 반말 (no 요 / 세요 / 니다)", "; ".join(found))


# --- the model ------------------------------------------------------------------------------------

static func _model(cond: float) -> FireModel:
	var m := FireModel.new()
	m.set_condition(cond)
	m.reset()
	return m


## Steps `m` until its flame is out (at most `limit` s); returns the seconds it took (INF when it never went out).
static func _until_out(m: FireModel, limit: float) -> float:
	var t := 0.0
	while not m.is_out() and t < limit:
		m.step(STEP)
		t += STEP
	return t if m.is_out() else INF


## The same run stepped the same way gives the same state; reset keeps the condition and lights the candle again.
func check_model() -> void:
	var problems := []
	var runs := []
	for k in 2:
		var m := _model(FireModel.SMALL)
		m.cover()
		for i in 120:
			m.step(STEP)
		runs.append([m.air(), m.burned(), m.status()])
	if runs[0] != runs[1]:
		problems.append("not deterministic: %s vs %s" % [str(runs[0]), str(runs[1])])
	var m := _model(FireModel.BIG)
	if m.status() != FireModel.READY or m.animating():
		problems.append("at the start: %s, animating %s" % [m.status(), m.animating()])
	m.set_long_wick(true)
	if m.status() != FireModel.FLARED or m.animating():
		problems.append("the long wick: %s" % m.status())
	m.cover()
	if m.status() != FireModel.COVERED or not m.animating():
		problems.append("covered: %s" % m.status())
	_until_out(m, 30.0)
	m.reset()
	if m.condition() != FireModel.BIG or m.is_out() or m.covered() or m.long_wick() or m.air() != 1.0 or m.status() != FireModel.READY:
		problems.append("reset: condition %s, out %s, covered %s" % [m.condition(), m.is_out(), m.covered()])
	var gas := _model(FireModel.BOTTLE)
	gas.set_pouring(true)
	if gas.status() != FireModel.POURING or not gas.animating():
		problems.append("pouring: %s" % gas.status())
	for cond: float in [FireModel.SMALL, FireModel.BIG, FireModel.BOTTLE]:
		var done := _model(cond)
		done.finish()
		var want: String = [FireModel.OUT, FireModel.LASTED, FireModel.SMOTHERED][int(cond)]
		if done.status() != want or done.animating():
			problems.append("finish %s: %s" % [cond, done.status()])
	expect.call(problems.is_empty(), "fire model: deterministic; ready -> flared (long wick) -> covered -> out; reset keeps the condition and lights the candle; pouring; the finished looks (out / lasted / smothered)", "; ".join(problems))


## The textbook: a cup's usable oxygen (21 % down to 16 %) over the flame's 5 ml a second: the small cup (0.32 l) 3.2 s,
## the big (0.8 l) 8 s, in proportion to the air; a long wick twice as fast; uncovered it never goes out; the gas puts it
## out once the pool covers the wick, not before; the air under the cup falls without a jump.
func check_textbook() -> void:
	var problems := []
	var small := _model(FireModel.SMALL)
	small.cover()
	var small_s := _until_out(small, 30.0)
	var big := _model(FireModel.BIG)
	big.cover()
	var worst := 0.0
	var last := big.air()
	var t := 0.0
	while not big.is_out() and t < 30.0:
		big.step(STEP)
		t += STEP
		worst = maxf(worst, last - big.air())
		last = big.air()
	var big_s := t
	if absf(small_s - 3.2) > 0.05 or absf(big_s - 8.0) > 0.05 or absf(big_s / small_s - float(FireModel.CUP_LITRES[1]) / float(FireModel.CUP_LITRES[0])) > 0.05:
		problems.append("out after %.2f s (small) and %.2f s (big)" % [small_s, big_s])
	if worst > STEP / 7.0:
		problems.append("the air fell by %.4f in one step" % worst)
	if small.status() != FireModel.OUT or big.status() != FireModel.LASTED:
		problems.append("statuses %s / %s" % [small.status(), big.status()])
	var long := _model(FireModel.SMALL)
	long.set_long_wick(true)
	long.cover()
	var long_s := _until_out(long, 30.0)
	if absf(long_s - small_s / FireModel.LONG_WICK_DRAW) > 0.05:
		problems.append("the long wick: out after %.2f s" % long_s)
	var open := _model(FireModel.SMALL)
	for i in 1200:
		open.step(STEP)
	if open.is_out() or open.air() != 1.0:
		problems.append("uncovered it went out")
	var gas := _model(FireModel.BOTTLE)
	gas.set_pouring(true)
	var gas_s := _until_out(gas, 30.0)
	var covered_at := (FireModel.WICK_TOP + FireModel.POOL_HIGH) / FireModel.POOL_RATE
	if absf(gas_s - covered_at) > 0.1 or FireModel.air_over_gas(FireModel.WICK_TOP - FireModel.POOL_LOW - 0.01) != 1.0 or gas.status() != FireModel.SMOTHERED:
		problems.append("the gas: out after %.2f s (the pool covers the wick after %.2f s), %s" % [gas_s, covered_at, gas.status()])
	expect.call(problems.is_empty(), "fire textbook: the small cup's air keeps the flame %.1f s, the big cup's %.1f s (2.5 times the air), a long wick twice as fast, uncovered it burns on, the gas puts it out once it covers the wick" % [small_s, big_s],
		"; ".join(problems))


# --- the judging ----------------------------------------------------------------------------------

func check_judging() -> void:
	var definition := _definition()
	var lab := await _lab_at(0, "small")
	var problems := []
	# [stage, condition, what the child does, play seconds after it, hit, missed]
	var cases := [
		[0, "small", "cover", SMALL_OUT_S, true, false], [0, "small", "cover", EARLY_S, false, false], [0, "big", "cover", BIG_OUT_S, false, true],
		[0, "small", "wick", 1.0, false, true], [0, "bottle", "tip", GAS_OUT_S, false, true],
		[1, "big", "cover", BIG_OUT_S, true, false], [1, "big", "cover", SMALL_OUT_S, false, false], [1, "small", "cover", SMALL_OUT_S, false, true],
		[1, "big", "wick", 1.0, false, true],
		[2, "bottle", "tip", GAS_OUT_S, true, false], [2, "bottle", "tip", EARLY_S, false, false], [2, "small", "cover", SMALL_OUT_S, false, true],
		[2, "bottle", "wick", 1.0, false, true],
	]
	for case: Array in cases:
		var stage := int(case[0])
		_at(lab, stage, case[1])
		_act(lab, case[2])
		_play(lab, float(case[3]))
		var status := lab.status()
		var stamps := MissionRound.judge(definition, stage, status, lab, lab.observations())
		var missed := MissionRound.missed(definition, stage, status, lab.observations()) and lab.settled()
		if (stamps == stage + 1) != bool(case[4]) or missed != bool(case[5]):
			problems.append("stage %d %s (%s, settled %s): stamps %d missed %s" % [stage + 1, str(case), status, lab.settled(), stamps, missed])
	var line_wrong := MissionRound.result_line(definition, 0, false, true)
	var line_other := MissionRound.result_line(definition, 0, false, false)
	if line_wrong[0] != "작은 컵을 골라 봐!" or line_other[0] != "컵을 촛불 위에 덮어 봐!":
		problems.append("the miss lines %s / %s" % [str(line_wrong), str(line_other)])
	expect.call(problems.is_empty(), "fire judging: out under the small cup (stage 1), longer under the big cup (stage 2), out under the bubble gas (stage 3); the long wick and the wrong condition say Puppy's lines; not before the flame is out",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## The three buttons are locked from the cup coming down until the flame is out; free again after, and after 다시.
func check_lock() -> void:
	var lab := await _lab_at(0, "small")
	var problems := []
	if lab.conditions_locked():
		problems.append("locked at the start")
	lab.manipulation_started(FireLab.CUP_ID)
	lab.manipulation_placed(FireLab.CUP_ID, Transform3D(Basis(), FireProps.CANDLE_AT))
	_play(lab, 0.1)
	if not lab.conditions_locked():
		problems.append("not locked while the cup comes down")
	_play(lab, 1.5)
	if not lab.conditions_locked() or not _m(lab).covered():
		problems.append("not locked under the cup (%s)" % lab.status())
	_play(lab, SMALL_OUT_S)
	if lab.conditions_locked() or not lab.settled():
		problems.append("locked after the result (%s)" % lab.status())
	lab.reset_run()
	if lab.conditions_locked():
		problems.append("locked after 다시")
	expect.call(problems.is_empty(), "fire lock: the conditions are locked from the cup coming down until the flame is out, free after the result and after 다시", "; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the hand -------------------------------------------------------------------------------------

## The shell's Manipulator on the real lab: the guide drags the cup towards the candle; a drag over the candle puts it
## down over it (covered, the flame out), a short drag sends it back; the bottle's guide and drag tip it and pour; a press
## on the wick flares the flame.
func check_hand() -> void:
	var host := Control.new()
	host.size = VIEW_SIZE
	tree.root.add_child(host)
	var view: View3D = load(VIEW_3D).new()
	view.size = VIEW_SIZE
	host.add_child(view)
	var lab := _lab()
	view.set_world(lab)
	view.rig.configure(_definition().camera)
	var m := Manipulator.new()
	view.viewport.add_child(m)
	m.setup(view, lab)
	for i in 3:
		await tree.physics_frame
	await tree.process_frame
	var per_unit := Vector2(view.viewport.size) / view.size
	var screen := func(world: Vector3) -> Vector2: return view.rig.unproject_position(world) / per_unit
	var problems := []
	var guide := m.guide()
	if guide.get("kind", "") != "drag" or guide.get("id", "") != FireLab.CUP_ID or (guide.get("to", Vector3.INF) as Vector3).x >= lab.props.cup_x:
		problems.append("hand guide %s" % str(guide))
	# A drag that stops short: the cup goes back.
	var knob: Vector3 = lab.knobs[FireLab.CUP_ID].global_position
	var short := knob + Vector3(-0.4, 0.0, 0.0)
	m.handle_pointer("press", screen.call(knob))
	for k in 6:
		m.handle_pointer("move", screen.call(knob.lerp(short, (k + 1) / 6.0)))
		await tree.process_frame
	m.handle_pointer("release", screen.call(short))
	for i in 90:
		await tree.physics_frame
	if _m(lab).covered() or absf(lab.props.cup_x - float(FireProps.CUPS[0][2])) > 0.01 or lab.props.cup_state != FireProps.Cup.REST:
		problems.append("a short drag: covered %s, cup at %.2f (%s)" % [_m(lab).covered(), lab.props.cup_x, lab.props.cup_state])
	# A drag over the candle: down over it, the flame out.
	knob = lab.knobs[FireLab.CUP_ID].global_position
	var over := Vector3(FireProps.CANDLE_AT.x, knob.y, knob.z)
	m.handle_pointer("press", screen.call(knob))
	for k in 8:
		m.handle_pointer("move", screen.call(knob.lerp(over, (k + 1) / 8.0)))
		await tree.process_frame
	if lab.props.cup_up < 0.2:
		problems.append("the held cup is not lifted (%.2f m)" % lab.props.cup_up)
	m.handle_pointer("release", screen.call(over))
	for i in 360:
		await tree.physics_frame
	if lab.status() != FireModel.OUT or not lab.settled():
		problems.append("over the candle: %s, settled %s" % [lab.status(), lab.settled()])
	# The bottle (stage 3's condition): the guide is the bottle's; a drag towards the candle tips it and pours.
	lab.set_control(FireLab.COND_CONTROL, "bottle")
	await tree.physics_frame
	guide = m.guide()
	if guide.get("id", "") != FireLab.BOTTLE_ID or lab.manipulation_body(FireLab.CUP_ID) != null:
		problems.append("the bottle's guide %s" % str(guide))
	knob = lab.knobs[FireLab.BOTTLE_ID].global_position
	var tipped := knob + Vector3(-FireLab.TIP_REACH, 0.0, 0.0)
	m.handle_pointer("press", screen.call(knob))
	for k in 8:
		m.handle_pointer("move", screen.call(knob.lerp(tipped, (k + 1) / 8.0)))
		await tree.process_frame
	m.handle_pointer("release", screen.call(tipped))
	for i in 600:
		await tree.physics_frame
	if lab.status() != FireModel.SMOTHERED:
		problems.append("the bottle tipped: %s (tip %.2f, pool %.2f)" % [lab.status(), lab.props.tip, _m(lab).pool()])
	# The wick: a press flares the flame (a hold object shown as nothing by the guide).
	lab.set_control(FireLab.COND_CONTROL, "small")
	await tree.physics_frame
	await tree.process_frame
	var wick: Vector3 = lab.knobs[FireLab.WICK_ID].global_position
	m.handle_pointer("press", screen.call(wick))
	m.handle_pointer("release", screen.call(wick))
	if lab.status() != FireModel.FLARED or m.guide().get("id", "") != FireLab.CUP_ID:
		problems.append("a tap on the wick: %s" % lab.status())
	expect.call(problems.is_empty(), "fire hand: the guide drags the cup towards the candle; a short drag sends the cup back, a drag over the candle lifts it, puts it down over it and the flame goes out; the bottle's drag tips it and its gas puts the flame out; a tap on the wick flares it",
		"; ".join(problems))
	host.queue_free()
	await tree.process_frame


# --- one thing on the table -----------------------------------------------------------------------

## The table shows only what the button picked: on each stage with its condition exactly one thing at the right (the small
## cup, the big cup, the bottle), never a cup beside the bottle; a new pick takes the old one away at once and grows in;
## while the cup covers the candle and after, still that one alone.
func check_one_thing() -> void:
	var lab := await _lab_at(0, "small")
	var props: FireProps = lab.props
	var problems := []
	var names := func() -> Array: return props.shown_things().map(func(n: Node3D) -> String: return str(n.name))
	var expected := {"small": ["Cup0"], "big": ["Cup1"], "bottle": ["BubbleBottle"]}
	for case: Array in [[0, "small"], [1, "big"], [2, "bottle"]]:
		_at(lab, int(case[0]), case[1])
		_play(lab, 0.5)
		if names.call() != expected[case[1]]:
			problems.append("stage %d (%s): %s" % [int(case[0]) + 1, case[1], str(names.call())])
	# Switching the button: the one before gone on the same frame, the new one alone, growing in to its full size.
	_at(lab, 0, "small")
	_play(lab, 0.5)
	for cond: String in ["big", "bottle", "small", "bottle", "big"]:
		lab.set_control(FireLab.COND_CONTROL, cond)
		if names.call() != expected[cond]:
			problems.append("switched to %s: %s" % [cond, str(names.call())])
		var thing: Node3D = props.shown_things()[0]
		var full := FireProps.BOTTLE_SCALE if cond == "bottle" else 1.0
		_play(lab, STEP)
		var small_at_first := thing.scale.y < full * 0.6
		var grows := true
		var was := thing.scale.y
		for k in int(FireProps.SWAP_S / STEP) + 2:
			_play(lab, STEP)
			grows = grows and absf(thing.scale.y - was) <= full * 0.35
			was = thing.scale.y
		if not small_at_first or not grows or absf(thing.scale.y - full) > 1e-3 or names.call() != expected[cond]:
			problems.append("switched to %s: grows in %s/%s, at %.3f of %.3f, shown %s" % [cond, small_at_first, grows, thing.scale.y, full, str(names.call())])
	# Covering and after: still the small cup alone.
	_at(lab, 0, "small")
	_drag_cup(lab, FireProps.CANDLE_AT.x)
	var alone := true
	for k in int(SMALL_OUT_S / STEP):
		_play(lab, STEP)
		alone = alone and names.call() == ["Cup0"]
	if not alone or lab.status() != FireModel.OUT:
		problems.append("covering: the small cup alone %s (%s)" % [alone, lab.status()])
	expect.call(problems.is_empty(), "fire table: only the picked thing at the right (the small cup, the big cup or the bubble bottle, never two, never a cup beside the bottle); a new pick takes the old one away at once and grows in; still alone while it covers the candle",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the motion -----------------------------------------------------------------------------------

## The flame always flickers (its scale and the shader's clock move with nothing done); under the small cup it is smaller
## every frame from the moment the cup is down (already within SHRINK_FROM_S, no frame's step above FLAME_STEP_MAX of its
## size) until its last ember has died away to nothing; the carried cup leans and bounces on landing; the
## smoke puffs come once it is out and stay within their MultiMesh.
func check_motion() -> void:
	var lab := await _lab_at(0, "small")
	var props: FireProps = lab.props
	var problems := []
	_play(lab, 0.5)
	var a := props.flame.scale
	var phase_a: float = props.flame_material.get_shader_parameter("phase")
	_play(lab, 0.3)
	if a.distance_to(props.flame.scale) < FLICKER_MIN or is_equal_approx(phase_a, props.flame_material.get_shader_parameter("phase")):
		problems.append("the idle flame does not flicker (%s -> %s)" % [str(a), str(props.flame.scale)])
	# Carried: lifted, leaning the way it goes.
	lab.manipulation_started(FireLab.CUP_ID)
	var knob: StaticBody3D = lab.knobs[FireLab.CUP_ID]
	var lean_most := 0.0
	for k in 40:
		knob.global_position.x = lerpf(float(FireProps.CUPS[0][2]), FireProps.CANDLE_AT.x, (k + 1) / 40.0)
		_play(lab, STEP)
		lean_most = maxf(lean_most, props.shown_lean)
	_play(lab, 0.5)
	if lean_most < 0.03 or props.cup_up < FireProps.CUP_HIGH * 0.8:
		problems.append("the carried cup: lean %.3f, up %.2f" % [lean_most, props.cup_up])
	lab.manipulation_placed(FireLab.CUP_ID, knob.global_transform)
	var squashed := false
	var sizes := []
	var max_step := 0.0
	var growing := 0
	var last := props.flame.scale.y
	var covered_at := -1
	var first_y := 0.0
	var early_y := INF
	var last_shown := INF
	var puffs_most := 0
	for k in int(8.0 / STEP):
		_play(lab, STEP)
		squashed = squashed or absf(props.cups[0].scale.y - 1.0) > 0.01
		var y := props.flame.scale.y if props.flame.visible else 0.0
		if covered_at < 0 and _m(lab).covered():
			covered_at = k
			first_y = last
		if covered_at >= 0 and last > 0.0:
			# From the cup down until nothing is left: every frame a little smaller (out included: no cut).
			max_step = maxf(max_step, absf(y - last) / FireProps.FLAME_SCALE)
			if y > last + 1e-6:
				growing += 1
			if (k - covered_at) * STEP <= SHRINK_FROM_S:
				early_y = y
			if (k - covered_at) % 30 == 0:
				sizes.append(y)
			if y == 0.0:
				last_shown = last
		last = y
		puffs_most = maxi(puffs_most, props.shown_puffs)
	if covered_at < 0 or growing > 0 or max_step > FLAME_STEP_MAX or early_y >= first_y * 0.99 or last_shown > FireProps.FLAME_SCALE * FLAME_STEP_MAX:
		problems.append("under the cup the flame %s, the biggest frame step %.3f, growing on %d frames, %.3f -> %.3f in the first %.1f s, its last size %.3f" % [
			str(sizes.map(func(s: float) -> String: return "%.2f" % s)), max_step, growing, first_y, early_y, SHRINK_FROM_S, last_shown])
	if not squashed:
		problems.append("the cup lands without a bounce")
	if lab.status() != FireModel.OUT or props.flame.visible:
		problems.append("after 8 s: %s, flame shown %s" % [lab.status(), props.flame.visible])
	if puffs_most < FireProps.PUFFS / 2 or puffs_most > FireProps.PUFFS or props.smoke.multimesh.instance_count != FireProps.PUFFS:
		problems.append("smoke puffs at most %d of %d" % [puffs_most, FireProps.PUFFS])
	expect.call(problems.is_empty(), "fire motion: the flame flickers with nothing done; the carried cup lifts and leans, lands with a bounce; from the moment it is down the flame is smaller every frame (already within %.1f s, no frame's step over %d%% of its size) and its last ember dies away to nothing (no cut); the smoke rises in at most %d puffs" % [SHRINK_FROM_S, int(FLAME_STEP_MAX * 100.0), FireProps.PUFFS],
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## The big cup keeps the flame longer than the small one, both let go over the candle the same way (the screen's real step).
func check_longer() -> void:
	var lab := await _lab_at(0, "small")
	var problems := []
	var times := []
	for cond: String in ["small", "big"]:
		_at(lab, 0, cond)
		_drag_cup(lab, FireProps.CANDLE_AT.x)
		var t := 0.0
		while not _m(lab).is_out() and t < 20.0:
			_play(lab, STEP)
			t += STEP
		times.append(t)
	if times[1] <= times[0] + 3.0:
		problems.append("out after %.2f s (small) and %.2f s (big)" % times)
	expect.call(problems.is_empty(), "fire: the big cup keeps the flame longer than the small one (%.1f s against %.1f s after the cup is let go)" % [times[1], times[0]],
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## The bubble bottle: BubbleProps' glass without the balloon's band; its bubbles always rise and stay under the liquid's
## level; tipped the liquid stays level (its line lower than the upright one and under the mouth), the gas falls and the pool
## climbs without a jump to the wick; a tip let go short goes back upright and pours nothing.
func check_bottle() -> void:
	var lab := await _lab_at(2, "bottle")
	var props: FireProps = lab.props
	var problems := []
	var shell: MeshInstance3D = props.bottle.get_node("Shell")
	var banded := ArtKit.instance(BubbleProps.shell_mesh(true))
	if shell.mesh.get_faces().size() >= banded.mesh.get_faces().size():
		problems.append("the bottle has the balloon's band")
	banded.free()
	_play(lab, 0.3)
	var a := props.shown_bubble
	_play(lab, 0.4)
	if a.is_equal_approx(props.shown_bubble) or props.shown_bubble_top == -INF:
		problems.append("the bottle's bubbles stand still")
	var upright_level := props.shown_level - props.bottle.position.y
	_drag_bottle(lab, 0.3)
	_play(lab, 1.5)
	if props.tip > 1e-3 or _m(lab).pouring() or _m(lab).pool() > 0.0:
		problems.append("a short tip: tip %.2f, pouring %s" % [props.tip, _m(lab).pouring()])
	_drag_bottle(lab, 1.0)
	var pool_step := 0.0
	var last := _m(lab).pool()
	var level_ok := true
	var bubbles_ok := true
	for k in int(GAS_OUT_S / STEP):
		_play(lab, STEP)
		pool_step = maxf(pool_step, _m(lab).pool() - last)
		last = _m(lab).pool()
		level_ok = level_ok and props.shown_level < props.mouth().y and props.shown_level - props.bottle.position.y <= upright_level + 1e-4
		bubbles_ok = bubbles_ok and props.shown_bubble_top <= props.shown_level
	if lab.status() != FireModel.SMOTHERED or props.shown_pool < 0.3 or pool_step > FireModel.POOL_RATE * STEP * 1.01:
		problems.append("the gas: %s, pool shown %.2f, the biggest step %.4f" % [lab.status(), props.shown_pool, pool_step])
	if not level_ok or not bubbles_ok:
		problems.append("the liquid's level (%s) or the bubbles over it (%s)" % [level_ok, bubbles_ok])
	expect.call(problems.is_empty(), "fire bottle: the bubble lab's glass without the band, its bubbles rise under a level liquid; a short tip pours nothing; tipped, the liquid stays level under the mouth, the gas pools and climbs without a jump and puts the flame out",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## The bread cat: it cheers twice when the flame goes out under a cup; it steps back from the long wick's flare (away from
## the candle) and comes back when the wick is short again; in stage 3 it holds the bottle in both paws whenever the bottle
## is off the table, puts it back down and then cheers.
func check_cat() -> void:
	var lab := await _lab_at(0, "small")
	var cat: CatActor = lab.props.cat
	var problems := []
	var cheers := cat.cheers
	_drag_cup(lab, FireProps.CANDLE_AT.x)
	_play(lab, SMALL_OUT_S)
	if cat.cheers != cheers + 1:
		problems.append("out under the cup: %d cheer(s)" % (cat.cheers - cheers))
	lab.reset_run()
	var home := cat.global_position
	lab.hold_started(FireLab.WICK_ID)
	_play(lab, 1.5)
	var back := cat.global_position
	if lab.props.stepped_back < 1.0 or absf(back.x - FireProps.CANDLE_AT.x) <= absf(home.x - FireProps.CANDLE_AT.x) + 0.2:
		problems.append("the flare: stepped back %.2f, from x %.2f to %.2f" % [lab.props.stepped_back, home.x, back.x])
	lab.hold_started(FireLab.WICK_ID)
	_play(lab, 1.5)
	if lab.props.stepped_back > 0.0 or cat.global_position.distance_to(home) > 0.01:
		problems.append("the short wick again: the cat at %s" % str(cat.global_position))
	_at(lab, 2, "bottle")
	var cheers2 := cat.cheers
	_drag_bottle(lab, 1.0)
	var held_ok := true
	var held_seen := false
	var put_back := false
	for k in int((GAS_OUT_S + 4.0) / STEP):
		_play(lab, STEP)
		var off := lab.props.bottle.position.y > FireProps.BOTTLE_REST.y + 1e-3
		held_seen = held_seen or (off and cat.mode == "grab")
		if off and cat.mode != "grab":
			held_ok = false
		if cat.cheers > cheers2 and not put_back:
			put_back = not off
	if not held_ok or not held_seen or cat.cheers != cheers2 + 1 or not put_back:
		problems.append("the bottle: held whenever off the table %s (seen %s), cheers %d, put down first %s" % [held_ok, held_seen, cat.cheers - cheers2, put_back])
	expect.call(problems.is_empty(), "fire cat: it cheers when the flame goes out; it steps back from the flared flame and comes back; it holds the bottle in its paws whenever the bottle is off the table, puts it down and cheers",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the finished round -------------------------------------------------------------------------------

func check_finish() -> void:
	var lab := await _lab_at(2, "bottle")
	var problems := []
	_drag_bottle(lab, 1.0)
	_play(lab, GAS_OUT_S)
	# The round done just now: the result stays through the next reset (more play after the card).
	lab.set_game_stage(-1, 3, true)
	lab.reset_run()
	if lab.status() != FireModel.SMOTHERED or lab.observations().flame != Locale.t("fire.flame.out"):
		problems.append("after the round: %s '%s'" % [lab.status(), lab.observations().flame])
	lab.reset_run()
	if lab.status() != FireModel.READY:
		problems.append("다시 after the round: %s" % lab.status())
	# A finished spot opened again shows the flame out, not the bare start; a condition starts it over.
	lab.set_game_stage(-1, 3, false)
	if lab.status() != FireModel.SMOTHERED or lab.props.flame.visible or lab.props.tip != 0.0 or lab.conditions_locked() or not lab.settled():
		problems.append("a finished spot: %s, flame %s, tip %.2f, settled %s" % [lab.status(), lab.props.flame.visible, lab.props.tip, lab.settled()])
	lab.set_control(FireLab.COND_CONTROL, "small")
	if lab.status() != FireModel.READY or not lab.props.flame.visible:
		problems.append("a condition after the round: %s" % lab.status())
	expect.call(problems.is_empty(), "fire finish: a finished round shows the flame out under the gas (꺼졌어) through the card's reset, until 다시 or a condition",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the budget -------------------------------------------------------------------------------------

## The draws (visible mesh surfaces and MultiMeshes) of the lab with its cast and its piece game, the MultiMesh instances
## (smoke, gas, the bottle's bubbles), and the props' own vertices.
static func _tally(node: Node, out: Dictionary) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null and (node as MeshInstance3D).is_visible_in_tree():
		var mesh := (node as MeshInstance3D).mesh
		out.draws += mesh.get_surface_count()
		var verts := 0
		for s in mesh.get_surface_count():
			verts += (mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var own := true
		var up: Node = node
		while up != null:
			if str(up.name) in ["Island", "Kitchen", "Cat", "Piece"]:
				own = false
				break
			up = up.get_parent()
		if own:
			out.own_vertices += verts
	elif node is MultiMeshInstance3D and (node as MultiMeshInstance3D).is_visible_in_tree():
		out.draws += 1
		out.instances += (node as MultiMeshInstance3D).multimesh.instance_count
		out.multimeshes += 1
	for child in node.get_children():
		_tally(child, out)


func check_budget() -> void:
	var problems := []
	var seen := []
	for case: Array in [[0, "small"], [1, "big"], [2, "bottle"]]:
		var lab := await _lab_at(int(case[0]), case[1])
		var out := {"draws": 0, "instances": 0, "multimeshes": 0, "own_vertices": 0}
		_tally(lab, out)
		var draws_max := DRAWS_MAX if case[1] == "bottle" else CUP_DRAWS_MAX
		if out.draws > draws_max or out.instances > INSTANCES_MAX or out.multimeshes > 3 or out.own_vertices > PROP_VERTICES_MAX:
			problems.append("stage %d: %d draws, %d MultiMesh instances in %d MultiMeshes, %d prop vertices" % [int(case[0]) + 1, out.draws, out.instances, out.multimeshes, out.own_vertices])
		seen.append("stage %d: %d draws, %d instances, %d prop vertices" % [int(case[0]) + 1, out.draws, out.instances, out.own_vertices])
		lab.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "fire budget: at most %d draws in the lab with a cup (only the picked cup drawn) and %d with the bottle (art-direction.md 8 asks 16: the bread cat and the piece game are over it, the bubble lab has 24), at most %d MultiMesh instances in at most three MultiMeshes (smoke, gas, the bottle's bubbles: no particles), at most %d vertices in the props themselves" % [CUP_DRAWS_MAX, DRAWS_MAX, INSTANCES_MAX, PROP_VERTICES_MAX],
		"; ".join(problems) if not problems.is_empty() else "; ".join(seen))


# --- no numbers -----------------------------------------------------------------------------------

func check_no_numbers() -> void:
	var definition := _definition()
	var lab := await _lab_at(0, "small")
	var problems := []
	var digits := RegEx.create_from_string("[0-9]")
	for o: Dictionary in definition.observations:
		if str(o.get("unit", "")) != "" or o.has("digits"):
			problems.append("observation %s has a unit" % o.id)
	var cards := {-1: ["flame"], 0: ["flame"], 1: ["time"], 2: ["flame"]}
	for stage: int in cards:
		if ExperimentRegistry.shown_cards(definition, stage) != cards[stage]:
			problems.append("cards %s on stage %d" % [str(ExperimentRegistry.shown_cards(definition, stage)), stage])
	var seen := {}
	for s: Array in [["small", 0, "", 0.0], ["small", 0, "cover", 2.5], ["small", 0, "cover", SMALL_OUT_S], ["big", 1, "cover", BIG_OUT_S],
			["small", 0, "wick", 0.5], ["bottle", 2, "tip", 2.0], ["bottle", 2, "tip", GAS_OUT_S]]:
		_at(lab, int(s[1]), s[0])
		if str(s[2]) != "":
			_act(lab, s[2])
			_play(lab, float(s[3]))
		var obs := lab.observations()
		for key: String in obs:
			seen[obs[key]] = true
			if not obs[key] is String or str(obs[key]) == "" or digits.search(str(obs[key])) != null or str(obs[key]).begins_with("fire."):
				problems.append("%s: %s" % [key, str(obs[key])])
	if seen.size() < 10:
		problems.append("only %d different words" % seen.size())
	expect.call(problems.is_empty(), "fire: no number on the screen (the observations are words, no units; the card is the flame, how long it burned on stage 2)", "; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## On the real screen: the three buttons on every stage, dimmed and not taking taps while the cup covers the burning candle,
## free after.
func check_screen() -> void:
	DirAccess.remove_absolute(ProgressStore.path)
	var host := Control.new()
	host.theme = load(UI_THEME).build()
	host.size = TABLET
	tree.root.add_child(host)
	var screen: Control = load(EXPERIMENT_SCREEN).new()
	screen.setup(_definition(), {})
	host.add_child(screen)
	await tree.process_frame
	await tree.physics_frame
	for i in 3:
		await tree.process_frame
	screen.mission_round.end_question()
	screen._show_stamps(0)
	await tree.process_frame
	var problems := []
	var lab: FireLab = screen.experiment
	for stamps in 3:
		screen._show_stamps(stamps)
		await tree.process_frame
		var buttons: Array = screen.pick_buttons()
		if buttons.size() != 3 or screen.picks_locked():
			problems.append("stage %d: %d buttons, locked %s" % [stamps + 1, buttons.size(), screen.picks_locked()])
	screen._show_stamps(0)
	await tree.process_frame
	var buttons: Array = screen.pick_buttons()
	lab.manipulation_started(FireLab.CUP_ID)
	lab.manipulation_placed(FireLab.CUP_ID, Transform3D(Basis(), FireProps.CANDLE_AT))
	for i in 60:
		await tree.process_frame
	if not screen.picks_locked() or not buttons.all(func(p: Dictionary) -> bool: return (p.button as Button).disabled):
		problems.append("under the cup: locked %s" % screen.picks_locked())
	var was: Variant = lab.control_value(FireLab.COND_CONTROL)
	screen._set_control(FireLab.COND_CONTROL, "big")
	if lab.control_value(FireLab.COND_CONTROL) != was:
		problems.append("a locked tap changed the condition")
	var frames := 0
	while not lab.settled() and frames < 900:
		await tree.physics_frame
		frames += 1
	await tree.process_frame
	if screen.picks_locked() or buttons.any(func(p: Dictionary) -> bool: return (p.button as Button).disabled):
		problems.append("after the result: still locked (%s after %d frames)" % [lab.status(), frames])
	expect.call(problems.is_empty(), "fire screen: the three condition buttons on every stage, dimmed and not taking taps while the cup covers the burning candle, free again once the flame is out",
		"; ".join(problems))
	host.queue_free()
	await tree.process_frame
	DirAccess.remove_absolute(ProgressStore.path)


# --- in view --------------------------------------------------------------------------------------

func check_in_view() -> void:
	var problems := []
	for size: Vector2 in [PHONE, DESKTOP, TABLET]:
		var host := Control.new()
		host.size = size
		tree.root.add_child(host)
		var view: View3D = load(VIEW_3D).new()
		view.size = size
		host.add_child(view)
		var lab := _lab()
		view.set_world(lab)
		view.rig.configure(_definition().camera)
		for i in 2:
			await tree.process_frame
		var per_unit := Vector2(view.viewport.size) / view.size
		var at := func(world: Vector3) -> Vector2: return view.rig.unproject_position(world) / per_unit / size
		var edges := func(p: Vector2, what: String) -> void:
			if p.x < EDGE or p.x > 1.0 - EDGE or p.y < EDGE or p.y > BOTTOM_FREE:
				problems.append("%s: %s at %s" % [str(size), what, str(p)])
		var inside := func(p: Vector2, what: String) -> void:
			edges.call(p, what)
			if p.x * size.x < LEFT_BAND and p.y < TOP_FREE:
				problems.append("%s: %s at %s is in the mission text's band" % [str(size), what, str(p)])
		var props: FireProps = lab.props
		inside.call(at.call(FireProps.CANDLE_AT), "the saucer")
		inside.call(at.call(props.wick_top() + Vector3.UP * FireProps.LONG_SCALE * FireProps.FLAME_QUAD.y * 0.7), "the flared flame's tip")
		for i in FireProps.CUPS.size():
			var rest := Vector3(float(FireProps.CUPS[i][2]), FireProps.CANDLE_AT.y, FireProps.CUP_Z)
			edges.call(at.call(rest + Vector3(float(FireProps.CUPS[i][0]), float(FireProps.CUPS[i][1]), 0.0)), "cup %d's top right" % i)
			edges.call(at.call(FireProps.CANDLE_AT + Vector3(0.0, FireProps.CUP_HIGH + float(FireProps.CUPS[i][1]), 0.0)), "cup %d carried over the candle" % i)
		edges.call(at.call(FireProps.BOTTLE_REST + Vector3.UP * BubbleProps.MOUTH_Y * FireProps.BOTTLE_SCALE), "the bottle's mouth")
		for cond in [0, 2]:
			props.set_condition(cond)
			props.cat.advance(0.0)
			var b := props.cat.bounds()
			inside.call(at.call(b.position + Vector3(b.size.x * 0.5, b.size.y, b.size.z * 0.5)), "condition %d: the cat's head" % cond)
		inside.call(at.call(FireGame.inside() + Vector3.UP * FireGame.BOX_SIZE.y), "the glass box's top")
		inside.call(at.call(FireGame.inside() + Vector3.UP * (FireGame.RISE + 0.3)), "the piece risen from the box")
		host.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "fire in view: the candle and the flared flame, both cups (at rest and carried over the candle), the bottle, the glass box and the piece over it, the bread cat's head on both sides between the top band and the bottom %.0f%% (phone, desktop and tablet)" % ((1.0 - BOTTOM_FREE) * 100.0),
		"; ".join(problems.slice(0, 6)))


# --- the spot, the pictures, the opening, the piece -----------------------------------------------

func check_spot() -> void:
	var curie := Island.by_id("curie")
	var problems := []
	if str(curie.order[9]) != ID or ExperimentRegistry.find(ID).is_empty():
		problems.append("fire is not curie's tenth spot as an experiment")
	var own := ArtKit.builder()
	MapLandmarks.add(own, ID, Transform3D())
	var other := ArtKit.builder()
	MapLandmarks.add(other, "no-such-spot", Transform3D())
	if own.vertex_count() <= other.vertex_count():
		problems.append("the map shows the unknown spot's ball on a post")
	expect.call(problems.is_empty(), "fire: the curie island's tenth spot is an experiment with its own map landmark (the candle hut)", "; ".join(problems))


func check_pictures() -> void:
	var canvas := Control.new()
	canvas.size = Vector2(190.0, 100.0)
	tree.root.add_child(canvas)
	var drawn := []
	var kinds := []
	for kind: String in FirePictures.PREDICT_KINDS:
		kinds.append(["predict", kind])
	for kind: String in FirePictures.COND_KINDS:
		kinds.append(["pick", kind])
	for kind: Array in kinds:
		var draw := func() -> void:
			match str(kind[0]):
				"predict":
					PredictPictures.draw(canvas, kind[1])
				"pick":
					PickPictures.draw(canvas, kind[1])
			drawn.append(kind[1])
		canvas.draw.connect(draw)
		canvas.queue_redraw()
		await tree.process_frame
		canvas.draw.disconnect(draw)
	canvas.queue_free()
	var listed := kinds.all(func(k: Array) -> bool: return k[1] in (PredictPictures.KINDS if k[0] == "predict" else PickPictures.KINDS))
	expect.call(listed and kinds.size() == 5 and drawn == kinds.map(func(k: Array) -> String: return k[1]),
		"fire pictures: the question's candle under a cup (out / burning) and the condition buttons (small cup / big cup / bubble bottle) are listed (once, in FirePictures) and draw", str(drawn))


func check_opening() -> void:
	var definition := _definition()
	var was := Story.enabled
	Story.enabled = true
	var store := MissionRound.MemoryProgress.new()
	var round := MissionRound.new(definition, store)
	round.start()
	round.open(true)
	var told := []
	while round.phase() == MissionRound.Phase.CLUE and told.size() < 8:
		var line := round.clue_to_open()
		told.append([line.speaker, line.face, str(line.get("picture", "")), str(line.text).begins_with(WARNING)])
		round.clue_opened()
		round.clue_read()
	Story.enabled = was
	expect.call(told == [["yaongi", "worried", "", false], ["puppy", "thinking", "", false], ["dugi", "explain", "", true], ["dugi", "explain", "fire_triangle", false]] \
			and round.phase() == MissionRound.Phase.ASKING,
		"fire opening: first visit 야옹이 (worried), Puppy's clue, Dugi's caution (\"(주의) …\"), Dugi's three things with the card, then the question", str(told))


## The piece: in the glass box behind the candle from the start (a lamp a stamp, the box hopping); the last stamp opens the
## lid and the piece rises and jumps onto the table in front of the bread cat; a finished spot has no piece.
func check_piece() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var game: FireGame = lab.game
	var problems := []
	await tree.process_frame
	if game.piece_state != "held" or not game.piece.visible or game.piece.global_position.distance_to(FireGame.inside()) > 1e-3 or absf(game.lid.rotation.x) > 1e-3:
		problems.append("not in the closed box at the start")
	game.show_stage(1, 1, true)
	for i in 50:
		await tree.process_frame
	game.show_stage(2, 2, true)
	if game._lamps_lit != 2 or absf(game.lid.rotation.x) > 1e-3:
		problems.append("lamps %d after two stamps, lid turned %.2f" % [game._lamps_lit, game.lid.rotation.x])
	game.show_stage(-1, 3, true)
	var frames := 0
	while game.piece_state != "out" and frames < 600:
		await tree.process_frame
		frames += 1
	if game.piece_state != "out" or game.piece.global_position.distance_to(lab.props.cat.global_position) > 2.2 or absf(game.lid.rotation.x + FireGame.LID_OPEN) > 1e-3:
		problems.append("after the last stamp: %s at %s, lid turned %.2f" % [game.piece_state, str(game.piece.global_position), game.lid.rotation.x])
	if not game.take_piece() is Vector3:
		problems.append("not taken")
	game.show_stage(-1, 3, false)
	if game.piece_state != "taken":
		problems.append("a finished spot keeps a piece (%s)" % game.piece_state)
	expect.call(problems.is_empty(), "fire piece: in the glass box behind the candle from the start (a lamp a stamp), the last stamp opens the lid and the piece jumps onto the table in front of the bread cat",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame
