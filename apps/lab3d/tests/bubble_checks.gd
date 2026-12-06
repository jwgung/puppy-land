## 거품 풍선 (#164, 2026-12-02; Curie Island's ninth spot):
## - the data: a valid definition, a curie island lab, the three condition buttons (code-drawn pictures, one row on every
##   stage), the spoon a hold object shown as a tap; the question's pictures are code drawn;
## - the Korean lines are docs/islands/curie-lines.md section 9 word for word (야옹이 thinking, Dugi twice, Puppy's clue,
##   the question, the riddle, the three stages with their wrong-button lines); the mission doc's section 9 has the same
##   conditions; Puppy's lines are short with no science words, digits or symbols; every Korean line is 반말; English has
##   every line;
## - the model: deterministic; the textbook (the gas curve, the carbon dioxide's mass and volume, the closed bottle's weight the
##   same at every moment and in every condition, gas only where both meet);
## - the judging (MissionRound on the real lab): the balloon full / nothing comes / the weight stays on the scale; the
##   wrong button and a pour that came to nothing say Puppy's lines; the conditions locked while a pour is under way;
## - the hand (the shell's Manipulator): a press on the spoon is the tap that starts the pour (the knob never moves), a tap
##   during a pour goes on with it, a tap after the result starts over;
## - the motion (the plan's criteria): the bottle and balloon never stand still, the balloon fills continuously and
##   springs, the foam and the bubbles rise and fall with the gas, the spoon tips and is put down, the cat cheers when the
##   balloon is full and tilts its head when nothing comes, the particle and draw budgets;
## - the scale: the needle never moves and the mark is on its line, the plate shakes while the bottle fizzes (enough to see,
##   slowly enough for a 30 fps screen); stage 3 has the soda spoon on a stand on the same plate from the start, so the
##   soda moves on the scale from the spoon into the bottle and what stands on the plate weighs the first weight throughout;
## - the stages' bottle (a stage just cleared keeps its place until the next reset), the finished round, no number on the
##   screen, what matters in view on the phone, the desktop and the tablet, the spot, the pictures, the opening, the piece.
extends RefCounted

const ID := "bubble"
const LINES_PATH := "res://../../docs/islands/curie-lines.md"
const MISSIONS_PATH := "res://../../docs/islands/curie-missions.md"
const VIEW_3D := "res://scripts/shell/view_3d.gd"
const UI_THEME := "res://scripts/app/ui_theme.gd"
const EXPERIMENT_SCREEN := "res://scripts/shell/experiment_screen.gd"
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
## The budgets: the lab's draws (art-direction.md 8: the tooth lab's 26 is the one with the same cast and a piece game),
## the soda/foam/bubble MultiMesh instances, the props' own vertices (without the island, the cast and the piece).
const DRAWS_MAX := 24
const INSTANCES_MAX := 90
const PROP_VERTICES_MAX := 15000
## The plate's shake that the eye sees (m: about 2 % of the bottle's height, a few pixels on a phone) and the most shakes a
## second a 30 fps screen still draws in five frames or more.
const TREMOR_SEEN := 0.03
const TREMOR_HZ_MAX := 6.0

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
	await check_motion()
	await check_cat()
	await check_scale()
	await check_stand()
	await check_site()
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


func _lab() -> BubbleLab:
	var lab := BubbleLab.new()
	lab.definition = ExperimentDefinition.new(_definition())
	return lab


## A lab in the tree at stage `stage` (0..2) with condition `cond`, the run reset.
func _lab_at(stage: int, cond: String) -> BubbleLab:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	lab.set_game_stage(stage, stage, false)
	lab.set_control(BubbleLab.SPOON_CONTROL, cond)
	lab.reset_run()
	return lab


## Plays `lab` for `seconds` by hand: its physics step and its frame, one fixed step at a time (no engine frames pass).
static func _play(lab: BubbleLab, seconds: float) -> void:
	for k in int(round(seconds / STEP)):
		lab._physics_process(STEP)
		lab._process(STEP)


# --- the data -------------------------------------------------------------------------------------

func check_data() -> void:
	var definition := _definition()
	var problems := []
	if definition.is_empty():
		expect.call(false, "bubble: the definition loads", "not found")
		return
	problems.append_array(ExperimentRegistry.validate(definition))
	var island := ExperimentRegistry.island_labs("curie").map(func(d: Dictionary) -> String: return str(d.id))
	if not ID in island or ExperimentRegistry.island_of(ID) != "curie":
		problems.append("curie's labs %s" % str(island))
	if ExperimentRegistry.load_all().any(func(d: Dictionary) -> bool: return d.id == ID):
		problems.append("listed with the first island's labs")
	var picks: Array = definition.kid.picks.cond
	if picks.map(func(p: Dictionary) -> String: return str(p.value)) != ["both", "vinegar", "soda_water"] \
			or picks.map(func(p: Dictionary) -> String: return str(p.label)) != ["식초와 소다", "식초만", "소다와 물"] \
			or picks.any(func(p: Dictionary) -> bool: return not p.picture in PickPictures.KINDS):
		problems.append("the condition buttons %s" % str(picks))
	var objects: Array = definition.manipulation.objects
	if objects.size() != 1 or objects[0].id != BubbleLab.SPOON_ID or not objects[0].get("hold", false) or objects[0].get("guide", "") != "tap":
		problems.append("the spoon is not a hold object shown as a tap: %s" % str(objects))
	for choice: Dictionary in definition.predict.choices:
		if not choice.picture in PredictPictures.KINDS:
			problems.append("question picture %s" % choice.picture)
	if PieceArt.of_experiment(ID) != PieceArt.of_island("curie"):
		problems.append("its piece is %s" % PieceArt.of_experiment(ID))
	# One row of three buttons on every stage.
	for stage in 3:
		var groups := ConditionPicks.groups(definition, stage)
		if groups.size() != 1 or groups[0].control != "cond" or (groups[0].presets as Array).size() != 3:
			problems.append("stage %d shows %s" % [stage + 1, str(groups.map(func(g: Dictionary) -> String: return g.control))])
	expect.call(problems.is_empty(), "bubble: a valid definition, a curie island lab, the three condition buttons (식초와 소다 / 식초만 / 소다와 물, code-drawn pictures, one row on every stage), the spoon a hold object shown as a tap; code-drawn question pictures; the island's lens piece",
		"; ".join(problems))


## The section "## 9. 거품 풍선" of the lines doc: its numbered lines [who, face, text, picture], the question, the riddle and
## the stage table's rows (cells).
func _doc_section() -> Dictionary:
	var text := FileAccess.get_file_as_string(LINES_PATH)
	var start := text.find("## 9. 거품 풍선")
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
	var faces := {"걱정": "worried", "생각": "thinking", "설명": "explain", "기쁨": "happy", "놀람": "surprised"}
	var who := {"야옹이": "yaongi", "빵고양이": "cat", "퍼피": "puppy", "두기두기": "dugi"}
	var opening: Array = MissionRound.first_visit_lines(definition) + MissionRound.intro_lines(definition)
	if doc.lines.size() != 4 or opening.size() != 4:
		problems.append("%d doc lines, %d opening lines" % [doc.lines.size(), opening.size()])
	else:
		for i in 4:
			var want: Array = doc.lines[i]
			var got: Dictionary = opening[i]
			if got.speaker != who.get(want[0], "?") or got.face != faces.get(want[1], "?") or got.text != want[2] or str(got.get("picture", "")) != "" or want[3]:
				problems.append("line %d: %s/%s '%s' %s (doc %s)" % [i + 1, got.speaker, got.face, got.text, str(got.get("picture", "")), str(want)])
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
	expect.call(problems.is_empty(), "bubble: the Korean lines are curie-lines.md 9 word for word (야옹이 thinking, Dugi, Puppy's clue, Dugi's introduction with no picture card, the question, the riddle, the three stages with their wrong-button lines) with its faces",
		"; ".join(problems))


## curie-missions.md 9: the conditions as the buttons' words (식초와 소다 / 식초만·소다와 물 / 식초와 소다), one bold science word in
## Dugi's introduction (반응) that is one of the terms.
func check_missions_doc() -> void:
	var text := FileAccess.get_file_as_string(MISSIONS_PATH)
	var start := text.find("### 9. 거품 풍선")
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
	var got_conditions: Array = stages.map(func(s: Dictionary) -> String: return "·".join(Array(s.conditions.cond if s.conditions.cond is Array else [s.conditions.cond]).map(func(v: String) -> String: return labels.get(v, "?"))))
	var intro := str(_definition().kid.intro)
	var marks := RegEx.create_from_string("\\*\\*([^*]+)\\*\\*").search_all(intro).map(func(m: RegExMatch) -> String: return m.get_string(1))
	var term_names: Array = _definition().terms.map(func(t: Dictionary) -> String: return str(t.name))
	expect.call(start >= 0 and section.contains("**조건 단추**: 넣을 것 — 식초와 소다 / 식초만 / 소다와 물") \
			and rows.size() == 3 and rows.map(func(r: Array) -> String: return str(r[1])) == got_conditions \
			and got_conditions == ["식초와 소다", "식초만·소다와 물", "식초와 소다"] and marks == ["반응"] and "반응" in term_names,
		"bubble: curie-missions.md 9 has the conditions 식초와 소다, 식초만·소다와 물, 식초와 소다 (the three buttons); Dugi's introduction marks one word, 반응, which is a term",
		"%s / %s, marks %s, terms %s" % [str(rows), str(got_conditions), str(marks), str(term_names)])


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
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/experiments/bubble.json"))
	Locale.lang = "en"
	var english: Dictionary = Locale.words("experiments/bubble.json")
	var en: Dictionary = Locale.overlay(raw, english)
	var en_words := _word_keys().map(func(k: String) -> String: return Locale.t("bubble." + k))
	Locale.lang = "ko"
	if english.is_empty() or en.story.get("keeper", "") == "" or en.story.get("clue", "") == "" \
			or en.missions.stages.any(func(s: Dictionary) -> bool: return ["text", "say", "win", "miss", "miss_conditions"].any(func(k: String) -> bool: return str(s.get(k, "")) == "")) \
			or en_words.any(func(w: String) -> bool: return w == "" or w.begins_with("bubble.")) or not ExperimentRegistry.validate(en).is_empty():
		problems.append("English lines missing or invalid: %s" % str(ExperimentRegistry.validate(en)))
	expect.call(problems.is_empty(), "bubble: Puppy's lines short (<= %d) with no science words, digits or symbols; English has every line" % LINE_MAX, "; ".join(problems))


static func _word_keys() -> Array:
	return ["balloon.small", "balloon.growing", "balloon.full", "balloon.same", "bottle.both", "bottle.vinegar", "bottle.soda_water",
		"scale.off", "scale.start", "scale.same"]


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
	walk.call(walk, ID, JSON.parse_string(FileAccess.get_file_as_string("res://content/locale/ko/experiments/bubble.json")))
	for key: String in _word_keys():
		walk.call(walk, key, Locale.t("bubble." + key))
	expect.call(found.is_empty(), "bubble: every Korean line is 반말 (no 요 / 세요 / 니다)", "; ".join(found))


# --- the model ------------------------------------------------------------------------------------

static func _model(cond: float, on_scale := false) -> BubbleModel:
	var m := BubbleModel.new()
	m.set_condition(cond)
	m.set_on_scale(on_scale)
	m.reset()
	return m


static func _run_model(m: BubbleModel, seconds: float) -> void:
	for k in int(round(seconds / STEP)):
		m.step(STEP)


## The same pour stepped the same way gives the same state; reset keeps the condition and the scale and puts the soda back out.
func check_model() -> void:
	var problems := []
	var runs := []
	for k in 2:
		var m := _model(BubbleModel.BOTH)
		m.pour()
		_run_model(m, 2.5)
		runs.append([m.input("gas"), m.input("time"), m.status(), m.mass()])
	if runs[0] != runs[1]:
		problems.append("not deterministic: %s vs %s" % [str(runs[0]), str(runs[1])])
	var m := _model(BubbleModel.SODA_WATER, true)
	m.pour()
	_run_model(m, 1.0)
	m.reset()
	if m.condition() != BubbleModel.SODA_WATER or not m.on_scale() or m.poured() or m.input("gas") != 0.0 or m.status() != "ready":
		problems.append("reset: condition %s, scale %s, poured %s" % [m.condition(), m.on_scale(), m.poured()])
	var both := _model(BubbleModel.BOTH)
	if both.status() != "ready" or both.animating():
		problems.append("before the pour: %s, animating %s" % [both.status(), both.animating()])
	both.pour()
	if both.status() != "fizzing" and both.status() != "ready" or not both.animating():
		problems.append("the pour: %s" % both.status())
	both.finish()
	if both.status() != "inflated" or both.animating():
		problems.append("finish: %s" % both.status())
	var scaled := _model(BubbleModel.BOTH, true)
	scaled.finish()
	if scaled.status() != "weighed":
		problems.append("finish on the scale: %s" % scaled.status())
	expect.call(problems.is_empty(), "bubble model: deterministic; reset keeps the condition and the scale; ready -> fizzing -> inflated (weighed on the scale)", "; ".join(problems))


## The textbook: both meet -> carbon dioxide (95 % after 3 time constants), one only -> no gas; 5 g of soda makes 2.6 g (1.4 l) of
## gas; the closed bottle weighs the same at every moment of every condition, the solution losing what the gas gains.
func check_textbook() -> void:
	var problems := []
	var m := _model(BubbleModel.BOTH)
	m.pour()
	_run_model(m, 3.0 * BubbleModel.TAU_S)
	if absf(m.input("gas") - (1.0 - exp(-3.0))) > 0.002:
		problems.append("gas after 3 time constants %.4f" % m.input("gas"))
	if absf(BubbleModel.gas_g() - 2.62) > 0.01 or absf(BubbleModel.gas_litres() - 1.43) > 0.01:
		problems.append("the soda's gas %.3f g, %.3f l" % [BubbleModel.gas_g(), BubbleModel.gas_litres()])
	for cond: float in [BubbleModel.BOTH, BubbleModel.VINEGAR, BubbleModel.SODA_WATER]:
		for scale in [false, true]:
			var run := _model(cond, scale)
			var worst := absf(run.mass() - BubbleModel.start_mass())
			run.pour()
			var gas_before := run.made_g()
			for k in 600:
				run.step(STEP)
				worst = maxf(worst, absf(run.mass() - BubbleModel.start_mass()))
			if worst > 1e-9:
				problems.append("condition %s scale %s: the weight moved by %.2e g" % [cond, scale, worst])
			if (cond == BubbleModel.BOTH) == (run.made_g() <= gas_before) or (cond != BubbleModel.BOTH and (run.input("gas") != 0.0 or run.made_g() != 0.0)):
				problems.append("condition %s: gas made %.3f g (gas %.3f)" % [cond, run.made_g(), run.input("gas")])
			if (cond == BubbleModel.BOTH) != (run.solution_g() < BubbleModel.VINEGAR_G + BubbleModel.SODA_G - 0.1):
				problems.append("condition %s: the solution weighs %.2f g" % [cond, run.solution_g()])
	var wait := _model(BubbleModel.VINEGAR)
	wait.pour()
	_run_model(wait, BubbleModel.FLAT_S - 0.2)
	var early := wait.status()
	_run_model(wait, 0.4)
	if early != "ready" or wait.status() != "nothing" or wait.animating():
		problems.append("one only: '%s' then '%s'" % [early, wait.status()])
	expect.call(problems.is_empty(), "bubble textbook: gas only where both meet (95 %% after 3 time constants), 5 g of soda -> 2.6 g / 1.4 l of gas, the closed bottle's weight the same at every moment in every condition (on the scale or not), one only says nothing after %.0f s" % BubbleModel.FLAT_S,
		"; ".join(problems))


# --- the judging ----------------------------------------------------------------------------------

func check_judging() -> void:
	var definition := _definition()
	var lab := await _lab_at(0, "both")
	var problems := []
	# [stage, condition, play seconds after the tap, hit, missed]
	var cases := [
		[0, "both", 9.0, true, false], [0, "both", 2.0, false, false], [0, "both", 3.0, false, false],
		[0, "vinegar", 9.0, false, true], [0, "soda_water", 9.0, false, true], [0, "vinegar", 2.0, false, false],
		[1, "vinegar", 9.0, true, false], [1, "soda_water", 9.0, true, false], [1, "vinegar", 2.0, false, false],
		[1, "both", 9.0, false, true],
		[2, "both", 9.0, true, false], [2, "both", 2.0, false, false], [2, "vinegar", 9.0, false, true], [2, "soda_water", 9.0, false, true],
	]
	for case: Array in cases:
		var stage := int(case[0])
		lab.set_game_stage(stage, stage, false)
		lab.set_control(BubbleLab.SPOON_CONTROL, case[1])
		lab.reset_run()
		lab.hold_started(BubbleLab.SPOON_ID)
		lab.hold_ended(BubbleLab.SPOON_ID)
		_play(lab, float(case[2]))
		var status := lab.status()
		var stamps := MissionRound.judge(definition, stage, status, lab, lab.observations())
		var missed := MissionRound.missed(definition, stage, status, lab.observations()) and lab.settled()
		if (stamps == stage + 1) != bool(case[3]) or missed != bool(case[4]):
			problems.append("stage %d %s (%s, settled %s): stamps %d missed %s" % [stage + 1, str(case), status, lab.settled(), stamps, missed])
	# A miss with the wrong button tells the stage's wrong-button line, one with the right one the stage's own.
	var line_wrong := MissionRound.result_line(definition, 0, false, true)
	var line_other := MissionRound.result_line(definition, 0, false, false)
	if line_wrong[0] != "식초와 소다를 골라 봐!" or line_other[0] != "소다를 병에 넣어 봐!":
		problems.append("the miss lines %s / %s" % [str(line_wrong), str(line_other)])
	expect.call(problems.is_empty(), "bubble judging: the balloon full (stage 1), nothing comes with one only (stage 2), the closed bottle on the scale stays (stage 3); the wrong condition says Puppy's line; not before the result is in",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## The three buttons are locked from the tap until the result is in; free again after, and after 다시.
func check_lock() -> void:
	var lab := await _lab_at(0, "both")
	var problems := []
	if lab.conditions_locked():
		problems.append("locked before the tap")
	lab.hold_started(BubbleLab.SPOON_ID)
	_play(lab, 1.0)
	if not lab.conditions_locked():
		problems.append("not locked while the cat pours")
	_play(lab, 9.0)
	if lab.conditions_locked() or not lab.settled():
		problems.append("locked after the result (%s)" % lab.status())
	lab.hold_started(BubbleLab.SPOON_ID)
	_play(lab, 1.0)
	if not lab.conditions_locked():
		problems.append("not locked in the second pour")
	lab.reset_run()
	if lab.conditions_locked():
		problems.append("locked after 다시")
	expect.call(problems.is_empty(), "bubble lock: the conditions are locked from the tap until the result is in, free after the result and after 다시", "; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the hand -------------------------------------------------------------------------------------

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
	var problems := []
	var guide := m.guide()
	if guide.get("kind", "") != "tap" or guide.get("id", "") != BubbleLab.SPOON_ID:
		problems.append("hand guide %s" % str(guide))
	var knob: Vector3 = lab.knobs[BubbleLab.SPOON_ID].global_position
	if knob.distance_to(lab.props.spoon.position) > 1e-4:
		problems.append("the knob %s is not on the spoon %s" % [str(knob), str(lab.props.spoon.position)])
	var at := view.rig.unproject_position(knob) / per_unit
	m.handle_pointer("press", at)
	if m.mode != "hold" or lab.pour_t < 0.0 or lab.model.poured():
		problems.append("press on the spoon: mode '%s', pour %.2f, soda in %s" % [m.mode, lab.pour_t, lab.model.poured()])
	m.handle_pointer("release", at)
	if m.mode != "":
		problems.append("let go: mode '%s'" % m.mode)
	for i in 120:
		await tree.physics_frame
	if lab.status() == "ready" or lab.pour_t < 1.0 or lab.knobs[BubbleLab.SPOON_ID].global_position.distance_to(lab.props.spoon.position) > 1e-3:
		problems.append("2 s after the tap: %s, pour %.2f, knob on spoon" % [lab.status(), lab.pour_t])
	# A tap during the pour goes on with it (no restart).
	var before: float = lab.pour_t
	var resets := lab.reset_count
	lab.hold_started(BubbleLab.SPOON_ID)
	if lab.pour_t < before or lab.reset_count != resets:
		problems.append("a tap during the pour restarted it (pour %.2f -> %.2f)" % [before, lab.pour_t])
	for i in 420:
		await tree.physics_frame
	if lab.status() != "inflated" or not lab.settled():
		problems.append("after 9 s: %s, settled %s" % [lab.status(), lab.settled()])
	# A tap after the result starts over: the run is reset first and the cat pours again.
	lab.hold_started(BubbleLab.SPOON_ID)
	if lab.reset_count != resets + 1 or lab.pour_t != 0.0 or lab.model.poured() or lab.status() != "ready":
		problems.append("a tap after the result: resets %d, pour %.2f, %s" % [lab.reset_count - resets, lab.pour_t, lab.status()])
	expect.call(problems.is_empty(), "bubble hand: a press on the spoon is the tap that starts the pour (the knob rides the spoon, the hand guide taps it), a tap during the pour goes on with it, a tap after the result starts over",
		"; ".join(problems))
	host.queue_free()
	await tree.process_frame


# --- the motion -----------------------------------------------------------------------------------

## Nothing stands still: before any tap the bubbles rise and the balloon sways; when the tap comes the balloon fills
## continuously (no frame's jump above a limit) with the spring's overshoot, the foam climbs and falls back, the bubbles
## quicken, the spoon tips over the mouth and is put down, then everything calms to a few bubbles.
func check_motion() -> void:
	var lab := await _lab_at(0, "both")
	var props: BubbleProps = lab.props
	var problems := []
	# Idle: positions differ between two moments, the calm bubbles are there, the balloon sways.
	_play(lab, 1.0)
	var mm := props.bubbles.multimesh
	var a := props.shown_bubble
	var sway_a := props.balloon_pivot.rotation.z
	_play(lab, 0.4)
	var b := props.shown_bubble
	var calm := mm.visible_instance_count
	if a.is_equal_approx(b) or calm < 5 or calm > 10 or is_equal_approx(sway_a, props.balloon_pivot.rotation.z):
		problems.append("idle: bubble moved %s, %d calm bubbles, sway %.3f -> %.3f" % [not a.is_equal_approx(b), calm, sway_a, props.balloon_pivot.rotation.z])
	# The pour.
	lab.hold_started(BubbleLab.SPOON_ID)
	var radius_before := props.radius
	var max_step := 0.0
	var wobble_max := 0.0
	var tilt_min := 0.0
	var foam_max := 0.0
	var bubbles_max := 0
	var put := false
	var last := props.radius
	for k in int(10.0 / STEP):
		_play(lab, STEP)
		max_step = maxf(max_step, absf(props.radius - last))
		last = props.radius
		wobble_max = maxf(wobble_max, absf(props.balloon.scale.x - 1.0))
		tilt_min = minf(tilt_min, props.shown_tilt)
		foam_max = maxf(foam_max, props.shown_foam)
		bubbles_max = maxi(bubbles_max, mm.visible_instance_count)
		put = put or lab.pour_t > BubbleProps.PUT_END
	if props.radius < BubbleProps.BALLOON_R1 - 0.05 or radius_before > BubbleProps.BALLOON_R0 + 0.01 or max_step > 0.02:
		problems.append("the balloon: r %.2f -> %.2f, the biggest frame step %.4f m" % [radius_before, props.radius, max_step])
	if wobble_max < 0.02:
		problems.append("the balloon does not wobble while it fills (%.4f)" % wobble_max)
	if tilt_min > BubbleProps.TILT * 0.9 or absf(props.shown_tilt) > 1e-4:
		problems.append("the spoon: tipped to %.2f, now %.2f" % [tilt_min, props.shown_tilt])
	if foam_max < 0.5 or props.shown_foam > 0.05:
		problems.append("the foam: most %.2f, at the end %.2f" % [foam_max, props.shown_foam])
	if bubbles_max < BubbleProps.BUBBLES - 6 or not put:
		problems.append("bubbles at most %d of %d, spoon put down %s" % [bubbles_max, BubbleProps.BUBBLES, put])
	var spoon_at: Vector3 = props.spoon.position
	if spoon_at.distance_to(props.spoon_rest()) > 0.02:
		problems.append("the spoon is not put down on the table (%s)" % str(spoon_at))
	_play(lab, 1.5)
	var calm_end := mm.visible_instance_count
	if calm_end < 5 or calm_end > 10:
		problems.append("after the fizz %d bubbles are left (calm is a few)" % calm_end)
	expect.call(problems.is_empty(), "bubble motion: bubbles rise and the balloon sways before any tap; the balloon fills without a jump and wobbles; the foam climbs and falls back, the bubbles quicken then calm; the spoon tips and is put down",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## The bread cat cheers when the balloon is full (twice) and tilts its head when nothing comes: the tilt comes from
## CatActor.head_tilt (a roll of the head, no per-frame hack) and eases back; with no tilt the head is the actor's own.
func check_cat() -> void:
	var lab := await _lab_at(0, "both")
	var cat: CatActor = lab.props.cat
	var problems := []
	var cheers := cat.cheers
	lab.hold_started(BubbleLab.SPOON_ID)
	_play(lab, 9.0)
	if cat.cheers != cheers + 1 or absf(cat.head_tilt) > 1e-3:
		problems.append("the full balloon: %d cheer(s), tilt %.3f" % [cat.cheers - cheers, cat.head_tilt])
	lab.set_control(BubbleLab.SPOON_CONTROL, "vinegar")
	lab.reset_run()
	lab.hold_started(BubbleLab.SPOON_ID)
	var tilt_max := 0.0
	var cheers2 := cat.cheers
	for k in int(10.0 / STEP):
		_play(lab, STEP)
		tilt_max = maxf(tilt_max, cat.head_tilt)
	if tilt_max < BubbleLab.PUZZLE_TILT * 0.7 or absf(cat.head_tilt) > 0.02 or cat.cheers != cheers2:
		problems.append("nothing comes: the head tilts to %.2f (want about %.2f), %.3f later, %d cheer(s)" % [tilt_max, BubbleLab.PUZZLE_TILT, cat.head_tilt, cat.cheers - cheers2])
	# The tilt is the actor's: the head's basis carries the roll about the world's z (and none when it is 0).
	cat.head_tilt = 0.0
	for k in 60:
		cat.advance(0.0)   # (the head's turn eases to where it looks: let it settle)
	var level := cat.head.basis
	cat.head_tilt = 0.4
	cat.advance(0.0)
	var tilted := cat.head.basis
	var roll := (tilted * level.inverse()).get_euler().z
	if absf(roll - 0.4) > 0.02:
		problems.append("CatActor.head_tilt rolled the head by %.3f, not 0.4" % roll)
	expect.call(problems.is_empty(), "bubble cat: it cheers when the balloon is full, tilts its head (CatActor.head_tilt) when nothing comes and eases back; the tilt is a roll about the world's z only",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the scale ------------------------------------------------------------------------------------

## The needle never moves (it is part of the scale's mesh) and the mark stands on its line; the plate and the bottle on it shiver
## while the bottle fizzes (never off the scale, never before the soda), the dial's mesh stays put.
func check_scale() -> void:
	var problems := []
	var r := BubbleProps.needle_angle()
	var needle_dir := Vector2(-sin(r), cos(r))
	var mark_dir := Vector2(sin(BubbleProps.mark_angle()), cos(BubbleProps.mark_angle()))
	if needle_dir.distance_to(mark_dir) > 1e-6:
		problems.append("the mark %s is not on the needle's line %s" % [str(mark_dir), str(needle_dir)])
	var lab := await _lab_at(2, "both")
	var props: BubbleProps = lab.props
	if props.site != 1 or not lab.model.on_scale() or props.plate.get_parent().get_child_count() != 2:
		problems.append("stage 3: site %d, on the scale %s" % [props.site, lab.model.on_scale()])
	var body: Node3D = props.scale_node.get_child(0)
	var body_at := body.global_transform
	var scale_at := props.scale_node.global_transform
	var bottle_foot := props.bottle.position
	var plate_home := props.plate.position
	_play(lab, 0.5)
	if props.shown_tremor != 0.0 or props.plate.position != plate_home:
		problems.append("the plate shivers before the soda (%.5f)" % props.shown_tremor)
	lab.hold_started(BubbleLab.SPOON_ID)
	var most := 0.0
	var moved := false
	var needle_same := true
	for k in int(9.0 / STEP):
		_play(lab, STEP)
		most = maxf(most, props.shown_tremor)
		moved = moved or props.plate.position != plate_home
		needle_same = needle_same and body.global_transform == body_at and props.scale_node.global_transform == scale_at and BubbleProps.needle_angle() == r
		if props.shown_tremor > 0.0 and props.bottle.position.distance_to(bottle_foot) > BubbleProps.TREMOR * 1.5:
			problems.append("the bottle shook %.4f m" % props.bottle.position.distance_to(bottle_foot))
			break
	if most < maxf(BubbleProps.TREMOR * 0.3, TREMOR_SEEN) or most > BubbleProps.TREMOR * 1.2 or not moved:
		problems.append("the plate's shake %.4f m (at most %.4f, seen from %.3f)" % [most, BubbleProps.TREMOR, TREMOR_SEEN])
	if maxf(BubbleProps.TREMOR_RATE.x, BubbleProps.TREMOR_RATE.y) > TAU * TREMOR_HZ_MAX:
		problems.append("the plate shakes %.1f times a second (a 30 fps screen needs at most %.0f)" % [maxf(BubbleProps.TREMOR_RATE.x, BubbleProps.TREMOR_RATE.y) / TAU, TREMOR_HZ_MAX])
	if not needle_same:
		problems.append("the dial or its needle moved")
	if props.shown_tremor > 1e-3 or lab.status() != "weighed":
		problems.append("after the fizz: shiver %.5f, %s" % [props.shown_tremor, lab.status()])
	# Off the scale (stage 1) the bottle stands still on the table.
	lab.set_game_stage(0, 0, false)
	lab.reset_run()
	lab.hold_started(BubbleLab.SPOON_ID)
	var table_most := 0.0
	for k in int(6.0 / STEP):
		_play(lab, STEP)
		table_most = maxf(table_most, props.shown_tremor)
	if table_most != 0.0 or props.site != 0:
		problems.append("on the table: shiver %.5f, site %d" % [table_most, props.site])
	expect.call(problems.is_empty(), "bubble scale: the needle is part of the dial's mesh and never moves, the mark stands on its line; the plate and the bottle on it shake (%.0f mm at most, %.0f mm and more seen, at most %.0f shakes a second) while the bottle fizzes on the scale, calm before and after, never on the table" % [BubbleProps.TREMOR * 1000.0, TREMOR_SEEN * 1000.0, TREMOR_HZ_MAX],
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## Stage 3 (user, 2026-12-07: "소다 무게가 포함된 무게라고 해줘야지"): from the start the soda spoon hangs, its heap on it, on a
## stand on the scale's plate beside the closed bottle (the cat does not hold it), so what stands on the plate (BubbleLab.
## plate_load) is the first weight with the soda in it. The tap: the cat tips the spoon on its stand, the soda moves from the
## spoon into the bottle (the heap goes as it leaves, the bottle has it once poured), the cat lets go and the spoon swings
## back on its stand; at every frame the plate holds the first weight, the spoon's hinge stays on the plate's stand and the
## needle on its mark. Stage 1's spoon is the cat's (no stand).
func check_stand() -> void:
	var lab := await _lab_at(2, "both")
	var props: BubbleProps = lab.props
	var problems := []
	var first := BubbleModel.start_mass()
	var hinge_of := func() -> Vector3: return props.spoon.position - props.spoon.basis * Vector3(BubbleProps.STAND_REACH, 0.0, 0.0)
	var plate_box := AABB(BubbleProps._plate_point() + BubbleProps.PLATE_MID - BubbleProps.PLATE_SIZE * 0.5, BubbleProps.PLATE_SIZE)
	var foot := BubbleProps.stand_hinge()
	var needle := BubbleProps.needle_angle()
	_play(lab, 0.3)
	var load: Dictionary = lab.plate_load()
	if props.site != 1 or absf(load.get("spoon", 0.0) - BubbleModel.SODA_G) > 1e-9 or absf(load.get("bottle", 0.0) + load.get("spoon", 0.0) - first) > 1e-9:
		problems.append("stage 3 start: site %d, on the plate %s" % [props.site, str(load)])
	if props.shown_heap < 0.999 or props.cat.attached() or (hinge_of.call() as Vector3).distance_to(foot) > 1e-3:
		problems.append("stage 3 start: heap %.2f, cat holds %s, hinge %s (stand %s)" % [props.shown_heap, props.cat.attached(), str(hinge_of.call()), str(foot)])
	if foot.x < plate_box.position.x or foot.x > plate_box.end.x or foot.z < plate_box.position.z or foot.z > plate_box.end.z:
		problems.append("the stand %s is not on the plate %s" % [str(foot), str(plate_box)])
	var hinge_from_plate: Vector3 = hinge_of.call() - props.plate.position
	lab.hold_started(BubbleLab.SPOON_ID)
	var tilt_min := 0.0
	var held_late := false
	var held_ever := false
	var worst := 0.0
	for k in int(9.0 / STEP):
		_play(lab, STEP)
		load = lab.plate_load()
		worst = maxf(worst, absf(load.bottle + load.spoon - first))
		var off: Vector3 = hinge_of.call() - props.plate.position
		if off.distance_to(hinge_from_plate) > 1e-3:
			problems.append("%.2f s: the spoon's hinge left the plate's stand by %.4f m" % [lab.pour_t, off.distance_to(hinge_from_plate)])
			break
		if (props.shown_heap > 0.0 and load.spoon <= 0.0) or (lab.model.poured() and props.shown_heap > 0.0):
			problems.append("%.2f s: heap %.2f but %.1f g on the spoon" % [lab.pour_t, props.shown_heap, load.spoon])
			break
		if BubbleProps.needle_angle() != needle:
			problems.append("%.2f s: the needle moved" % lab.pour_t)
			break
		tilt_min = minf(tilt_min, props.shown_tilt)
		held_ever = held_ever or props.cat.attached()
		held_late = held_late or (props.cat.attached() and lab.pour_t > BubbleProps.STAND_SWING_S.x + 0.1)
	if worst > 1e-9:
		problems.append("the plate's load moved by %.2e g" % worst)
	if absf(load.spoon) > 1e-9 or absf(load.bottle - first) > 1e-9 or lab.status() != "weighed":
		problems.append("after: on the plate %s, %s" % [str(load), lab.status()])
	if tilt_min > BubbleProps.STAND_TILT * 0.9 or absf(props.shown_tilt) > 1e-4 or props.spoon.position.distance_to(props.spoon_rest()) > 0.02:
		problems.append("the spoon on its stand: tipped to %.2f, now %.2f at %s (rest %s)" % [tilt_min, props.shown_tilt, str(props.spoon.position), str(props.spoon_rest())])
	if not held_ever or held_late:
		problems.append("the cat tips the spoon %s, still holds it after the swing %s" % [held_ever, held_late])
	# Swung back, the bowl is out of the full balloon's reach (and the stand's post too).
	var axis := props.bottle_point()
	var bowl_from_axis := Vector2(props.spoon.position.x - axis.x, props.spoon.position.z - axis.z).length()
	var post_from_axis := Vector2(BubbleProps.STAND_HINGE.x, BubbleProps.STAND_HINGE.z).length()
	if bowl_from_axis < BubbleProps.BALLOON_R1 + 0.3 or post_from_axis < BubbleProps.BALLOON_R1 * 1.1:
		problems.append("the swung spoon %.2f m, the post %.2f m from the bottle's axis" % [bowl_from_axis, post_from_axis])
	# Stage 1: the cat's spoon, no stand.
	lab.set_game_stage(0, 0, false)
	lab.reset_run()
	_play(lab, 0.2)
	if not lab.plate_load().is_empty() or not props.cat.attached() or props.spoon.position.distance_to(props.spoon_pivot()) > 1e-3:
		problems.append("stage 1: on the plate %s, the cat holds %s" % [str(lab.plate_load()), props.cat.attached()])
	expect.call(problems.is_empty(), "bubble stand: stage 3 starts with the soda spoon (its heap on) on a stand on the scale's plate beside the closed bottle, so the first weight has the soda in it; the cat tips it, the soda moves on the plate from the spoon into the bottle, the plate holds the first weight at every frame, the spoon stays on its stand and swings back out of the balloon's way; the needle stays",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the stages' bottle and the finished round ------------------------------------------------------

## The bottle stands on the table for stages 1-2 and on the scale for stage 3; a stage just cleared keeps its bottle until the
## next reset (the result stays in view).
func check_site() -> void:
	var lab := await _lab_at(0, "both")
	var props: BubbleProps = lab.props
	var model := lab.model as BubbleModel
	var problems := []
	if props.site != 0 or model.on_scale() or absf(props.bottle.position.x - float(BubbleProps.SITE_X[0])) > 1e-4:
		problems.append("stage 1: site %d" % props.site)
	lab.set_game_stage(1, 1, true)
	if props.site != 0:
		problems.append("stage 2 after a clear: site %d" % props.site)
	lab.set_game_stage(2, 2, true)
	if props.site != 0 or model.on_scale():
		problems.append("stage 3 just cleared into: moved at once (site %d)" % props.site)
	lab.reset_run()
	if props.site != 1 or not model.on_scale() or absf(props.bottle.position.x - float(BubbleProps.SITE_X[1])) > 0.02:
		problems.append("stage 3 after the reset: site %d, bottle x %.2f" % [props.site, props.bottle.position.x])
	var cat_x := props.cat.global_position.x
	lab.set_game_stage(0, 0, false)
	if props.site != 0 or props.cat.global_position.x >= cat_x:
		problems.append("back to stage 1: site %d" % props.site)
	expect.call(problems.is_empty(), "bubble site: the bottle stands on the table for stages 1-2 and moves onto the scale for stage 3 (at the next reset when a stage was just cleared), the cat with it",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


func check_finish() -> void:
	var lab := await _lab_at(2, "both")
	var props: BubbleProps = lab.props
	var problems := []
	lab.hold_started(BubbleLab.SPOON_ID)
	_play(lab, 9.0)
	# The round done just now: the result stays through the next reset (more play after the card).
	lab.set_game_stage(-1, 3, true)
	lab.reset_run()
	if lab.status() != "weighed" or lab.observations().balloon != Locale.t("bubble.balloon.full") or lab.observations().scale != Locale.t("bubble.scale.same"):
		problems.append("after the round: %s '%s' '%s'" % [lab.status(), lab.observations().balloon, lab.observations().scale])
	lab.reset_run()
	if lab.status() != "ready":
		problems.append("다시 after the round: %s" % lab.status())
	# A finished spot opened again shows the full balloon on the scale, not the bare start; a condition starts it over.
	lab.set_game_stage(-1, 3, false)
	if lab.status() != "weighed" or props.site != 1 or absf(props.radius - BubbleProps.BALLOON_R1) > 0.01 or lab.conditions_locked() or not lab.settled():
		problems.append("a finished spot: %s, site %d, balloon %.2f, settled %s" % [lab.status(), props.site, props.radius, lab.settled()])
	lab.set_control(BubbleLab.SPOON_CONTROL, "vinegar")
	if lab.status() != "ready" or lab.model.poured():
		problems.append("a condition after the round: %s" % lab.status())
	lab.set_control(BubbleLab.SPOON_CONTROL, "both")
	expect.call(problems.is_empty(), "bubble finish: a finished round shows the full balloon on the scale (빵빵해졌어, 처음과 같아) through the card's reset, until 다시 or a condition",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the budget -------------------------------------------------------------------------------------

## The draws (visible mesh surfaces and MultiMeshes) of the lab with its cast and its piece game, the MultiMesh instances
## (bubbles, foam, the soda), and the props' own vertices.
static func _tally(node: Node, out: Dictionary) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null and (node as MeshInstance3D).is_visible_in_tree():
		var mesh := (node as MeshInstance3D).mesh
		out.draws += mesh.get_surface_count()
		var verts := 0
		for s in mesh.get_surface_count():
			verts += (mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var path := str(node.name)
		out.rows.append([path, verts])
		var own := true
		var up: Node = node
		while up != null:
			if str(up.name) in ["Island", "Kitchen", "Cat", "CatCrates", "Piece"]:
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
	var worst := {}
	for stage in 3:
		var lab := await _lab_at(stage, "both")
		var out := {"draws": 0, "instances": 0, "multimeshes": 0, "own_vertices": 0, "rows": []}
		_tally(lab, out)
		if out.draws > DRAWS_MAX or out.instances > INSTANCES_MAX or out.multimeshes > 3 or out.own_vertices > PROP_VERTICES_MAX:
			problems.append("stage %d: %d draws, %d MultiMesh instances in %d MultiMeshes, %d prop vertices" % [stage + 1, out.draws, out.instances, out.multimeshes, out.own_vertices])
		worst = out
		lab.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "bubble budget: at most %d draws in the lab (the tooth lab's 26 is the same cast and a piece game), at most %d MultiMesh instances in three MultiMeshes (bubbles, foam, soda: no particles), at most %d vertices in the props themselves" % [DRAWS_MAX, INSTANCES_MAX, PROP_VERTICES_MAX],
		"; ".join(problems) if not problems.is_empty() else "%d draws, %d instances, %d prop vertices" % [worst.draws, worst.instances, worst.own_vertices])


# --- no numbers -----------------------------------------------------------------------------------

func check_no_numbers() -> void:
	var definition := _definition()
	var lab := await _lab_at(0, "both")
	var problems := []
	var digits := RegEx.create_from_string("[0-9]")
	for o: Dictionary in definition.observations:
		if str(o.get("unit", "")) != "" or o.has("digits"):
			problems.append("observation %s has a unit" % o.id)
	var cards := {-1: ["balloon"], 0: ["balloon"], 1: ["balloon"], 2: ["scale"]}
	for stage: int in cards:
		if ExperimentRegistry.shown_cards(definition, stage) != cards[stage]:
			problems.append("cards %s on stage %d" % [str(ExperimentRegistry.shown_cards(definition, stage)), stage])
	var seen := {}
	for s: Array in [["both", 0, 0.0], ["both", 0, 2.0], ["both", 0, 9.0], ["vinegar", 1, 9.0], ["soda_water", 1, 9.0], ["both", 2, 0.0], ["both", 2, 9.0]]:
		lab.set_game_stage(int(s[1]), int(s[1]), false)
		lab.set_control(BubbleLab.SPOON_CONTROL, s[0])
		lab.reset_run()
		if float(s[2]) > 0.0:
			lab.hold_started(BubbleLab.SPOON_ID)
			_play(lab, float(s[2]))
		var obs := lab.observations()
		for key: String in obs:
			seen[obs[key]] = true
			if not obs[key] is String or str(obs[key]) == "" or digits.search(str(obs[key])) != null or str(obs[key]).begins_with("bubble."):
				problems.append("%s: %s" % [key, str(obs[key])])
	if seen.size() < 8:
		problems.append("only %d different words" % seen.size())
	expect.call(problems.is_empty(), "bubble: no number on the screen (the observations are words, no units; the card is the balloon, the scale on stage 3)", "; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## On the real screen: the three buttons on every stage, dimmed and not taking taps while a pour is under way, free after.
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
	var lab: BubbleLab = screen.experiment
	for stamps in 3:
		screen._show_stamps(stamps)
		await tree.process_frame
		var buttons: Array = screen.pick_buttons()
		if buttons.size() != 3 or screen.picks_locked():
			problems.append("stage %d: %d buttons, locked %s" % [stamps + 1, buttons.size(), screen.picks_locked()])
	screen._show_stamps(0)
	await tree.process_frame
	var buttons: Array = screen.pick_buttons()
	lab.hold_started(BubbleLab.SPOON_ID)
	for i in 30:
		await tree.process_frame
	if not screen.picks_locked() or not buttons.all(func(p: Dictionary) -> bool: return (p.button as Button).disabled):
		problems.append("while the cat pours: locked %s" % screen.picks_locked())
	var was: Variant = lab.control_value(BubbleLab.SPOON_CONTROL)
	screen._set_control(BubbleLab.SPOON_CONTROL, "vinegar")
	if lab.control_value(BubbleLab.SPOON_CONTROL) != was:
		problems.append("a locked tap changed the condition")
	var frames := 0
	while not lab.settled() and frames < 900:
		await tree.physics_frame
		frames += 1
	await tree.process_frame
	if screen.picks_locked() or buttons.any(func(p: Dictionary) -> bool: return (p.button as Button).disabled):
		problems.append("after the result: still locked (%s after %d frames)" % [lab.status(), frames])
	expect.call(problems.is_empty(), "bubble screen: the three condition buttons on every stage, dimmed and not taking taps while the cat pours, free again once the result is in",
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
		var props: BubbleProps = lab.props
		var game: BubbleGame = lab.game
		for site in [0, 1]:
			props.set_site(site)
			props.cat.advance(0.0)
			var b := props.cat.bounds()
			inside.call(at.call(b.position + Vector3(b.size.x * 0.5, b.size.y, b.size.z * 0.5)), "site %d: the cat's head" % site)
			var foot := props.bottle_point()
			inside.call(at.call(foot), "site %d: the bottle's foot" % site)
			inside.call(at.call(foot + Vector3.UP * BubbleProps.MOUTH_Y), "site %d: the bottle's mouth" % site)
			edges.call(at.call(foot + Vector3.UP * (BubbleProps.MOUTH_Y + 1.7)), "site %d: the full balloon's top" % site)
			edges.call(at.call(foot + Vector3(BubbleProps.BALLOON_R1, BubbleProps.MOUTH_Y + 1.0, 0.0)), "site %d: the full balloon's right" % site)
			edges.call(at.call(foot + Vector3(-BubbleProps.BALLOON_R1, BubbleProps.MOUTH_Y + 1.0, 0.0)), "site %d: the full balloon's left" % site)
			if site == 0:
				inside.call(at.call(props.spoon_pivot()), "site 0: the spoon held")
				inside.call(at.call(props.spoon_pivot() + BubbleProps.PULL_BACK), "site 0: the spoon pulled back")
			else:
				inside.call(at.call(BubbleProps.stand_pose(-1.0).origin), "site 1: the spoon on its stand")
				inside.call(at.call(BubbleProps.stand_pose(BubbleProps.TIP_S.y).origin), "site 1: the spoon tipped")
				inside.call(at.call(BubbleProps.stand_hinge() + Vector3.UP * 0.1), "site 1: the stand's top")
			inside.call(at.call(props.spoon_rest()), "site %d: the spoon put down" % site)
		inside.call(at.call(BubbleProps.tower_top() + Vector3.UP * (BubbleGame.BOX_SIZE.y + 0.4)), "the chest's top")
		inside.call(at.call(BubbleProps.tower_top() + Vector3(0.45, 0.0, 0.0)), "the dial tower's right")
		inside.call(at.call(BubbleGame.box_at() + Vector3.UP * 0.9), "the piece risen from the chest")
		host.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "bubble in view: the bottle (on the table and on the scale), the full balloon, the spoon (held, pulled back, put down; on its stand, tipped, swung back), the scale's dial tower with the prize chest and the bread cat's head between the top band and the bottom %.0f%% (phone, desktop and tablet)" % ((1.0 - BOTTOM_FREE) * 100.0),
		"; ".join(problems.slice(0, 6)))


# --- the spot, the pictures, the opening, the piece -----------------------------------------------

func check_spot() -> void:
	var curie := Island.by_id("curie")
	var problems := []
	if str(curie.order[8]) != ID or ExperimentRegistry.find(ID).is_empty():
		problems.append("bubble is not curie's ninth spot as an experiment")
	var own := ArtKit.builder()
	MapLandmarks.add(own, ID, Transform3D())
	var other := ArtKit.builder()
	MapLandmarks.add(other, "no-such-spot", Transform3D())
	if own.vertex_count() <= other.vertex_count():
		problems.append("the map shows the unknown spot's ball on a post")
	expect.call(problems.is_empty(), "bubble: the curie island's ninth spot is an experiment with its own map landmark (the bottle with its balloon, a floating balloon, the shop sign)", "; ".join(problems))


func check_pictures() -> void:
	var canvas := Control.new()
	canvas.size = Vector2(190.0, 100.0)
	tree.root.add_child(canvas)
	var drawn := []
	var kinds := [["predict", "bubble_fizz"], ["predict", "bubble_none"], ["pick", "bubble_both"], ["pick", "bubble_vinegar"], ["pick", "bubble_soda_water"]]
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
	expect.call(listed and drawn == kinds.map(func(k: Array) -> String: return k[1]),
		"bubble pictures: the question's bottle (full balloon with bubbles / limp balloon) and the condition buttons (vinegar and soda / vinegar only / soda in water) are listed and draw", str(drawn))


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
		told.append([line.speaker, line.face, str(line.get("picture", ""))])
		round.clue_opened()
		round.clue_read()
	Story.enabled = was
	expect.call(told == [["yaongi", "thinking", ""], ["dugi", "explain", ""], ["puppy", "thinking", ""], ["dugi", "explain", ""]] and round.phase() == MissionRound.Phase.ASKING,
		"bubble opening: first visit 야옹이 (thinking), Dugi, Puppy's clue, Dugi (no picture card), then the question", str(told))


## The piece: hidden in the chest on the scale's tower from the start (a lamp a stamp, the chest hopping); the last stamp opens
## the lid and the piece rises and jumps down onto the table in front of the bread cat; a finished spot has no piece.
func check_piece() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var game: BubbleGame = lab.game
	var problems := []
	await tree.process_frame
	if game.piece_state != "held" or not game.piece.visible or game.piece.global_position.distance_to(BubbleGame.box_at()) > 1e-3 or absf(game.lid.rotation.x) > 1e-3:
		problems.append("not in the closed chest at the start")
	if BubbleGame.box_at().distance_to(BubbleProps.tower_top()) > BubbleGame.BOX_SIZE.y:
		problems.append("the chest is not on the dial tower")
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
	if game.piece_state != "out" or game.piece.global_position.distance_to(lab.props.cat.global_position) > 2.2 or absf(game.lid.rotation.x + BubbleGame.LID_OPEN) > 1e-3:
		problems.append("after the last stamp: %s at %s, lid turned %.2f" % [game.piece_state, str(game.piece.global_position), game.lid.rotation.x])
	if not game.take_piece() is Vector3:
		problems.append("not taken")
	game.show_stage(-1, 3, false)
	if game.piece_state != "taken":
		problems.append("a finished spot keeps a piece (%s)" % game.piece_state)
	expect.call(problems.is_empty(), "bubble piece: hidden in the chest on the scale's tower from the start (a lamp a stamp), the last stamp opens the lid and the piece jumps down onto the table in front of the bread cat",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame
