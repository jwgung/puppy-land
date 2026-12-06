## 녹슨 쇠 (#166, 2026-12-02; Curie Island's eleventh spot) and the two condition rows it brings to the screen (bowl: 마른
## 그릇 / 물 / 소금물, nail: 그대로 / 기름 바름; Experiment.conditions_locked locks both):
## - the data: a valid definition, a curie island lab, the two button rows (code-drawn pictures; the stage asks one factor at a
##   time: the bowl on stages 1-2, the oil on stage 3), the nail dragged towards the bowl (guide_to min); the question's
##   pictures are code drawn;
## - the Korean lines are docs/islands/curie-lines.md section 11 word for word (야옹이 thinking, Puppy's clue, Dugi's
##   introduction, the question, the riddle, the three stages with their wrong-button lines); the mission doc's section 11 has the
##   same missions and conditions; Puppy's lines are short with no science words, digits or symbols; every Korean line is 반말;
##   English has every line;
## - the model: deterministic; the textbook values (no rust in a dry bowl, rust through in two days in water, in one in salt water
##   (faster), oil leaves six hundredths of the rate and less, a day six play seconds, the nights);
## - the lock: the conditions locked while the time flows and while the nail is held in the middle of it, free once the result is in
##   and after 다시; the screen dims every button of the row it shows;
## - the judging (MissionRound on the real lab): rusty in water / quick in salt water / clean with the oiled nail in salt water; the
##   wrong bowl and nail say Puppy's lines; nothing while a finger holds the nail;
## - the hand (the nail's Manipulator): the nail dragged over the bowl drops in and runs the time; picked up again the time stops,
##   put in it goes on; let go short it goes back; the hand guide drags it towards the bowl;
## - the motion (the plan's criteria): the rust changes continuously with the time (the spots grow, the nail and the water take the
##   colour) and is none in a dry bowl, salt water goes faster than water, oil holds it back, the nail sways when dragged and
##   presses down when let go, drops into the water with ripples and bubbles, bobs and rings the water when nothing is done, the cat
##   cheers on a rust (and on the nail that stayed shining) and tilts its head when nothing came, the night;
## - the look, the finished round, the budgets, no number on the screen, what matters in view on the phone, the desktop and the
##   tablet, the ring on the table and clear of the cast, the spot, the pictures, the opening, the piece in the tool chest.
extends RefCounted

const ID := "rust"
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
## The budgets: the lab's draws (art-direction.md 8 says 16; the bubble lab has 24 and the tooth lab 26, the same cast and a piece
## game), the MultiMesh instances (grains, bubbles, rust, glints), the props' own vertices (without the island, the cast and the piece).
const DRAWS_MAX := 29
const MULTIMESHES := 5
const INSTANCES_MAX := 280
const PROP_VERTICES_MAX := 15000
## The motion's bounds: the most the rust, the nail's colour and one spot may change in a frame of a whole run; the nail's lean
## (rad) that counts as swaying and as settled; the press (scale) that counts as pressed and as settled.
const RUST_STEP_MAX := 0.004
const TINT_STEP_MAX := 0.004
const SPOT_STEP_MAX := 0.01
const SWAY_SEEN := 0.05
const SWAY_SETTLED := 0.01
const PRESS_SEEN := 0.01
const PRESS_SETTLED := 0.001
const SETTLE_S := 3.0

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
	check_note()
	check_model()
	check_textbook()
	check_lock()
	await check_judging()
	await check_drag()
	await check_night()
	await check_look()
	await check_continuous()
	await check_climb()
	await check_nail_moves()
	await check_water_moves()
	await check_cat()
	await check_finish()
	await check_budget()
	await check_no_numbers()
	await check_screen_lock()
	await check_in_view()
	await check_ring_on_table()
	await check_ring_clear_of_cast()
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


func _lab() -> RustLab:
	var lab := RustLab.new()
	lab.definition = ExperimentDefinition.new(_definition())
	return lab


## A lab in the tree at stage `stage` (0..2) with the conditions `bowl` and `oil` (definition ids), the run reset.
func _lab_at(stage: int, bowl: String, oil: String) -> RustLab:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	lab.set_game_stage(stage, stage, false)
	lab.set_control(RustLab.BOWL_CONTROL, bowl)
	lab.set_control(RustLab.OIL_CONTROL, oil)
	lab.reset_run()
	return lab


## Plays `lab` for `seconds` by hand: its physics step and its frame, one fixed step at a time (no engine frames pass).
static func _play(lab: RustLab, seconds: float) -> void:
	for k in int(round(seconds / STEP)):
		lab._physics_process(STEP)
		lab._process(STEP)


## Puts the nail in the lab's bowl by hand (picked up, held over the bowl for a frame and let go).
static func _put_in(lab: RustLab) -> void:
	lab.manipulation_started(RustLab.NAIL_ID)
	lab.knobs[RustLab.NAIL_ID].global_position = RustProps.carried_point(RustProps.BOWL_X)
	lab._redraw()
	lab.manipulation_placed(RustLab.NAIL_ID, Transform3D(Basis(), RustProps.nail_in_bowl()))


## Steps `model` until its clock stops (at most `limit` play seconds); returns the seconds stepped.
static func _run_out(model: RustModel, limit := 60.0) -> float:
	var t := 0.0
	while model.clock.running and t < limit:
		model.step(STEP)
		t += STEP
	return t


static func _model(bowl: float, oiled: bool) -> RustModel:
	var m := RustModel.new()
	m.set_bowl(bowl)
	m.set_oil(oiled)
	m.reset()
	return m


# --- the data -------------------------------------------------------------------------------------

func check_data() -> void:
	var definition := _definition()
	var problems := []
	if definition.is_empty():
		expect.call(false, "rust: the definition loads", "not found")
		return
	problems.append_array(ExperimentRegistry.validate(definition))
	var island := ExperimentRegistry.island_labs("curie").map(func(d: Dictionary) -> String: return str(d.id))
	if not ID in island or ExperimentRegistry.island_of(ID) != "curie":
		problems.append("curie's labs %s" % str(island))
	if ExperimentRegistry.load_all().any(func(d: Dictionary) -> bool: return d.id == ID):
		problems.append("listed with the first island's labs")
	var rows := {RustLab.BOWL_CONTROL: [["dry", "water", "salt"], ["마른 그릇", "물", "소금물"]], RustLab.OIL_CONTROL: [["plain", RustLab.OIL_ON], ["그대로", "기름 바름"]]}
	for control: String in rows:
		var picks: Array = definition.kid.picks[control]
		if picks.map(func(p: Dictionary) -> String: return str(p.value)) != rows[control][0] or picks.map(func(p: Dictionary) -> String: return str(p.label)) != rows[control][1] \
				or picks.any(func(p: Dictionary) -> bool: return not p.picture in PickPictures.KINDS):
			problems.append("the %s buttons %s" % [control, str(picks)])
	var objects: Array = definition.manipulation.objects
	if objects.size() != 1 or objects[0].id != RustLab.NAIL_ID or objects[0].surface != RustLab.NAIL_SURFACE or objects[0].get("guide_to", "") != "min" or objects[0].get("hold", false):
		problems.append("the nail %s" % str(objects))
	for choice: Dictionary in definition.predict.choices:
		if not choice.picture in PredictPictures.KINDS:
			problems.append("question picture %s" % choice.picture)
	if PieceArt.of_experiment(ID) != PieceArt.of_island("curie"):
		problems.append("its piece is %s" % PieceArt.of_experiment(ID))
	# One factor at a time: the bowl on stages 1-2 (it changes there), the oil on stage 3.
	var shown := [0, 1, 2].map(func(stage: int) -> Array: return ConditionPicks.groups(definition, stage).map(func(g: Dictionary) -> String: return g.control))
	if shown != [[RustLab.BOWL_CONTROL], [RustLab.BOWL_CONTROL], [RustLab.OIL_CONTROL]]:
		problems.append("the rows shown per stage %s" % str(shown))
	var sizes := [0, 1, 2].map(func(stage: int) -> int: return (ConditionPicks.groups(definition, stage)[0].presets as Array).size())
	if sizes != [3, 3, 2]:
		problems.append("the buttons a row has per stage %s" % str(sizes))
	for id: String in RustLab.BOWL_VALUES:
		if not rows[RustLab.BOWL_CONTROL][0].has(id):
			problems.append("bowl value %s has no button" % id)
	expect.call(problems.is_empty(), "rust: a valid definition, a curie island lab, the bowl (마른 그릇 / 물 / 소금물) and nail (그대로 / 기름 바름) buttons with code-drawn pictures (the bowl on stages 1-2, the oil on stage 3), the nail dragged towards the bowl; code-drawn question pictures; the island's lens piece",
		"; ".join(problems))


## The section "## 11. 녹슨 쇠" of the lines doc: its numbered lines [who, face, text, picture], the question, the riddle
## and the stage table's rows (cells).
func _doc_section() -> Dictionary:
	var text := FileAccess.get_file_as_string(LINES_PATH)
	var start := text.find("## 11. 녹슨 쇠")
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
	if doc.lines.size() != 3 or opening.size() != 3:
		problems.append("%d doc lines, %d opening lines" % [doc.lines.size(), opening.size()])
	else:
		for i in 3:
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
	expect.call(problems.is_empty(), "rust: the Korean lines are curie-lines.md 11 word for word (야옹이 thinking, Puppy surprised, Dugi, the question, the riddle, the three stages with their wrong-button lines; stage 2's win is Puppy's 렌즈 테 line) with its faces",
		"; ".join(problems))


## curie-missions.md 11: the conditions as the buttons' words (물 / 소금물 / 소금물, 기름 바름), the lines doc's missions of stages 1
## and 2 (the missions doc words stage 3 "기름 바른 못은 소금물에서도 녹슬까?", the lines doc "기름 바른 못은 녹슬까?": the lines doc is the
## one the app says word for word, check_doc_lines), the bold word 녹 in Dugi's introduction (and none in the stages' lines).
func check_missions_doc() -> void:
	var text := FileAccess.get_file_as_string(MISSIONS_PATH)
	var start := text.find("### 11. 녹슨 쇠")
	var section := text.substr(start, text.find("\n### ", start + 4) - start)
	var rows := []
	for raw in section.split("\n"):
		var line := raw.strip_edges()
		if line.begins_with("| ") and line.substr(2, 1).is_valid_int():
			rows.append(Array(line.split("|")).slice(1, -1).map(func(c: String) -> String: return c.strip_edges()))
	var labels := {}
	for control: String in _definition().kid.picks:
		for p: Dictionary in _definition().kid.picks[control]:
			labels[control + ":" + str(p.value)] = p.label
	var stages: Array = _definition().missions.stages
	var got_conditions: Array = stages.map(func(s: Dictionary) -> String:
		var words := [labels.get("bowl:" + str(s.conditions.bowl), "?")]
		if s.conditions.oil == RustLab.OIL_ON:
			words.append(labels.get("oil:" + str(s.conditions.oil), "?"))
		return ", ".join(words))
	var got_texts: Array = stages.slice(0, 2).map(func(s: Dictionary) -> String: return str(s.text))
	var intro := str(_definition().kid.intro)
	var marks := RegEx.create_from_string("\\*\\*([^*]+)\\*\\*").search_all(intro).map(func(m: RegExMatch) -> String: return m.get_string(1))
	var says := " ".join(stages.map(func(s: Dictionary) -> String: return str(s.say)))
	expect.call(start >= 0 and section.contains("**조건 단추**: 그릇 — 마른 그릇 / 물 / 소금물, 못 — 그대로 / 기름 바름") \
			and rows.map(func(r: Array) -> String: return str(r[1])) == got_conditions and rows.slice(0, 2).map(func(r: Array) -> String: return str(r[2])) == got_texts \
			and got_conditions == ["물", "소금물", "소금물, 기름 바름"] and marks == ["녹"] and not says.contains("**"),
		"rust: curie-missions.md 11 has the lines doc's missions of stages 1-2 and the conditions 물, 소금물, 소금물·기름 바름; the one bold word is 녹",
		"%s / %s %s, marks %s" % [str(rows), str(got_conditions), str(got_texts), str(marks)])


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
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/experiments/rust.json"))
	Locale.lang = "en"
	var english: Dictionary = Locale.words("experiments/rust.json")
	var en: Dictionary = Locale.overlay(raw, english)
	var en_words := _word_keys().map(func(k: String) -> String: return Locale.t("rust." + k))
	Locale.lang = "ko"
	if english.is_empty() or en.story.get("keeper", "") == "" or en.story.get("clue", "") == "" \
			or en.missions.stages.any(func(s: Dictionary) -> bool: return ["text", "say", "win", "miss", "miss_conditions"].any(func(k: String) -> bool: return str(s.get(k, "")) == "")) \
			or en_words.any(func(w: String) -> bool: return w == "" or w.begins_with("rust.")) or not ExperimentRegistry.validate(en).is_empty():
		problems.append("English lines missing or invalid: %s" % str(ExperimentRegistry.validate(en)))
	expect.call(problems.is_empty(), "rust: Puppy's lines short (<= %d) with no science words, digits or symbols; English has every line" % LINE_MAX, "; ".join(problems))


static func _word_keys() -> Array:
	return ["nail.ready", "nail.soaking", "nail.rusty", "nail.quick", "nail.clean", "bowl.dry", "bowl.water", "bowl.salt", "oil.none", "oil.oiled"]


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
	walk.call(walk, ID, JSON.parse_string(FileAccess.get_file_as_string("res://content/locale/ko/experiments/rust.json")))
	for key: String in _word_keys():
		walk.call(walk, key, Locale.t("rust." + key))
	expect.call(found.is_empty(), "rust: every Korean line is 반말 (no 요 / 세요 / 니다)", "; ".join(found))


## The guardian's note (ko rust.json note.learn) quotes the same days and oil share the model keeps as constants.
func check_note() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/locale/ko/experiments/rust.json"))
	var learn := str(raw["note"]["learn"]) if raw is Dictionary and raw.has("note") else ""
	var formula := str(raw["note"]["formula"]) if raw is Dictionary and raw.has("note") else ""
	var ok := RustModel.WATER_DAYS == 2.0 and RustModel.SALT_DAYS == 1.0 and absf(RustModel.OIL_LEFT - 0.06) < 1e-9 \
		and learn.contains("물에서 이틀, 소금물에서 하루") and learn.contains("100분의 6") and formula.contains("물 2일, 소금물 1일") and formula.contains("100분의 6")
	expect.call(ok, "rust note: the guardian's note quotes the model's days (water 2, salt water 1) and the oil's share (6 %)", "")


# --- the model ------------------------------------------------------------------------------------

## The same placing stepped the same way gives the same state; reset keeps the bowl and the oil and puts the nail back on
## the table with the clock at the first morning.
func check_model() -> void:
	var problems := []
	var runs := []
	for k in 2:
		var m := _model(RustModel.WATER, false)
		m.place_in()
		var seen := []
		for i in 400:
			m.step(STEP)
			if i == 100:
				m.lift()
				m.place_in()
			if i % 25 == 0:
				seen.append([m.status(), m.rust, m.clock.days])
		runs.append(seen)
	if runs[0] != runs[1]:
		problems.append("two runs differ")
	var m := _model(RustModel.WATER, false)
	if m.status() != RustModel.READY or m.animating() or m.rust != 0.0:
		problems.append("before the nail is put in: %s" % m.status())
	m.place_in()
	m.step(STEP)
	if m.status() != RustModel.SOAKING or not m.animating() or m.rust <= 0.0:
		problems.append("in the bowl: %s, %.4f" % [m.status(), m.rust])
	_run_out(m)
	if m.status() != RustModel.RUSTY or m.rust != 1.0:
		problems.append("run out: %s, %.4f" % [m.status(), m.rust])
	m.set_oil(true)
	m.set_bowl(RustModel.SALT)
	m.reset()
	if m.in_bowl() or m.status() != RustModel.READY or not m.oiled() or m.bowl() != RustModel.SALT or m.clock.days != 0.0 or m.rust != 0.0:
		problems.append("reset lost the bowl or the oil or kept the run")
	m.place_out()
	if m.clock.running:
		problems.append("the time runs on the table")
	expect.call(problems.is_empty(), "rust model: deterministic, ready until the nail is in the bowl, soaking in it, rusty at the end; reset keeps the bowl and the oil and puts the nail back; no time on the table",
		"; ".join(problems))


## The values: no rust in a dry bowl however long, a bare nail rusts through in two days in water (two moon stamps) and in one in
## salt water (one stamp: the faster one), oil leaves OIL_LEFT of the rate, a day is DAY_S play seconds.
func check_textbook() -> void:
	var problems := []
	var water := _model(RustModel.WATER, false)
	water.place_in()
	var seconds := _run_out(water)
	if absf(water.clock.days - RustModel.WATER_DAYS) > 0.01 or water.status() != RustModel.RUSTY or water.clock.nights() != 2 or absf(water.rust - 1.0) > 1e-3 \
			or absf(seconds - RustModel.WATER_DAYS * RustModel.DAY_S) > 0.05:
		problems.append("water: %.3f days, %s, %d nights, rust %.3f, %.2f s" % [water.clock.days, water.status(), water.clock.nights(), water.rust, seconds])
	var salt := _model(RustModel.SALT, false)
	salt.place_in()
	seconds = _run_out(salt)
	if absf(salt.clock.days - RustModel.SALT_DAYS) > 0.01 or salt.status() != RustModel.QUICK or salt.clock.nights() != 1 or absf(salt.rust - 1.0) > 1e-3 \
			or absf(seconds - RustModel.SALT_DAYS * RustModel.DAY_S) > 0.05:
		problems.append("salt water: %.3f days, %s, %d nights, rust %.3f, %.2f s" % [salt.clock.days, salt.status(), salt.clock.nights(), salt.rust, seconds])
	# The same time, the salt water is further on than the water (about twice).
	var a := _model(RustModel.WATER, false)
	var b := _model(RustModel.SALT, false)
	a.place_in()
	b.place_in()
	for i in int(round(RustModel.DAY_S * 0.5 / STEP)):
		a.step(STEP)
		b.step(STEP)
	if b.rust < a.rust * 1.9 or a.rust <= 0.0:
		problems.append("after half a day: water %.3f, salt water %.3f" % [a.rust, b.rust])
	# The dry bowl: no rust at any step, through the whole time the water takes; nothing happened.
	var dry := _model(RustModel.DRY, false)
	dry.place_in()
	var most := 0.0
	while dry.clock.running:
		dry.step(STEP)
		most = maxf(most, dry.rust)
	if most != 0.0 or dry.status() != RustModel.CLEAN or absf(dry.clock.days - RustModel.WATER_DAYS) > 0.01:
		problems.append("dry bowl: rust up to %.4f, %s after %.3f days" % [most, dry.status(), dry.clock.days])
	# The oil: a bare nail's rate times OIL_LEFT in the same time, in salt water and in water.
	for bowl: float in [RustModel.SALT, RustModel.WATER]:
		var oiled := _model(bowl, true)
		oiled.place_in()
		_run_out(oiled)
		var want := RustModel.OIL_LEFT
		if oiled.status() != RustModel.CLEAN or absf(oiled.rust - want * oiled.clock.days / RustModel.rust_days(bowl)) > 1e-3 or oiled.rust >= RustModel.RUSTY_FROM:
			problems.append("oiled in %.0f: %s, rust %.4f" % [bowl, oiled.status(), oiled.rust])
	expect.call(problems.is_empty(), "rust textbook: no rust in a dry bowl (watched as long as the water takes), a bare nail rusts through in %.0f days in water (two moon stamps) and in %.0f in salt water (one stamp, about twice as fast), an oiled nail at a sixteenth of the rate or less stays clean; a day %.0f play seconds" % [RustModel.WATER_DAYS, RustModel.SALT_DAYS, RustModel.DAY_S],
		"; ".join(problems))


## The lock: free before the time runs, locked while it runs and while the nail is held in the middle of it, free once the result
## is in and after a reset.
func check_lock() -> void:
	var problems := []
	var m := _model(RustModel.WATER, false)
	if m.clock.locks_conditions():
		problems.append("locked before")
	m.place_in()
	m.step(STEP)
	if not m.clock.locks_conditions():
		problems.append("free while running")
	m.lift()
	if not m.clock.locks_conditions():
		problems.append("free while held in the middle")
	m.place_in()
	_run_out(m)
	if m.clock.locks_conditions() or m.status() != RustModel.RUSTY:
		problems.append("locked after the result (%s)" % m.status())
	m.place_in()
	m.step(STEP)
	m.reset()
	if m.clock.locks_conditions():
		problems.append("locked after reset")
	var lab := _lab()
	if lab.conditions_locked():
		problems.append("the lab locked at the start")
	lab.free()
	expect.call(problems.is_empty(), "rust lock: the conditions locked while the time runs (also while the nail is held in the middle), free once the result is in and after 다시",
		"; ".join(problems))


# --- the judging ----------------------------------------------------------------------------------

func check_judging() -> void:
	var definition := _definition()
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var problems := []
	var model := lab.model as RustModel
	# [stage, bowl, oil, play seconds (-1: run out), hit, missed]
	var cases := [
		[0, "water", "plain", -1.0, true, false], [0, "salt", "plain", -1.0, false, true], [0, "dry", "plain", -1.0, false, true],
		[0, "water", "oiled", -1.0, false, true], [0, "water", "plain", 3.0, false, false],
		[1, "salt", "plain", -1.0, true, false], [1, "water", "plain", -1.0, false, true], [1, "dry", "plain", -1.0, false, true],
		[1, "salt", "plain", 2.0, false, false], [1, "salt", "oiled", -1.0, false, true],
		[2, "salt", "oiled", -1.0, true, false], [2, "salt", "plain", -1.0, false, true], [2, "water", "oiled", -1.0, false, false],
		[2, "salt", "oiled", 2.0, false, false],
	]
	for case: Array in cases:
		var stage := int(case[0])
		lab.set_game_stage(stage, stage, false)
		lab.set_control(RustLab.BOWL_CONTROL, case[1])
		lab.set_control(RustLab.OIL_CONTROL, case[2])
		lab.reset_run()
		model.place_in()
		if float(case[3]) < 0.0:
			_run_out(model)
		else:
			for i in int(round(float(case[3]) / STEP)):
				model.step(STEP)
		var status := lab.status()
		var stamps := MissionRound.judge(definition, stage, status, lab, lab.observations())
		var missed := MissionRound.missed(definition, stage, status, lab.observations()) and lab.settled()
		if (stamps == stage + 1) != bool(case[4]) or missed != bool(case[5]):
			problems.append("stage %d %s (%s, settled %s): stamps %d missed %s" % [stage + 1, str(case), status, lab.settled(), stamps, missed])
	lab.set_game_stage(0, 0, false)
	lab.set_control(RustLab.BOWL_CONTROL, "water")
	lab.set_control(RustLab.OIL_CONTROL, "plain")
	lab.reset_run()
	model.place_in()
	_run_out(model)
	lab.manipulation_started(RustLab.NAIL_ID)
	if lab.settled():
		problems.append("settled while the finger holds the nail")
	lab.manipulation_placed(RustLab.NAIL_ID, Transform3D(Basis(), RustProps.nail_in_bowl()))
	if not lab.settled() or MissionRound.judge(definition, 0, lab.status(), lab, lab.observations()) != 1:
		problems.append("not judged after the let-go (%s)" % lab.status())
	expect.call(problems.is_empty(), "rust judging: rusty in water / quick in salt water / clean with the oiled nail in salt water; the wrong bowl (dry bowl, salt water for water, water for salt water) and the wrong nail say Puppy's lines; not while it soaks; not while the finger holds the nail",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the hand -------------------------------------------------------------------------------------

func _hand(size := VIEW_SIZE) -> Dictionary:
	var host := Control.new()
	host.size = size
	tree.root.add_child(host)
	var view: View3D = load(VIEW_3D).new()
	view.size = size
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
	return {"host": host, "view": view, "lab": lab, "m": m, "per_unit": Vector2(view.viewport.size) / view.size}


## The nail's finger drags the nail from `from` to `to` (world) and lets go.
func _drag(h: Dictionary, from: Vector3, to: Vector3) -> void:
	var view: View3D = h.view
	var m: Manipulator = h.m
	var at := func(world: Vector3) -> Vector2: return view.rig.unproject_position(world) / h.per_unit
	m.handle_pointer("press", at.call(from))
	for k in range(1, 7):
		m.handle_pointer("move", at.call(from.lerp(to, k / 6.0)))
		await tree.process_frame
	m.handle_pointer("release", at.call(to))
	await tree.process_frame


func check_drag() -> void:
	var h: Dictionary = await _hand()
	var lab: RustLab = h.lab
	var m: Manipulator = h.m
	var model := lab.model as RustModel
	var props: RustProps = lab.props
	var problems := []
	var guide := m.guide()
	if guide.get("kind", "") != "drag" or guide.get("id", "") != RustLab.NAIL_ID or (guide.get("to", Vector3.ZERO) as Vector3).x >= (guide.get("from", Vector3.ZERO) as Vector3).x:
		problems.append("hand guide %s" % str(guide))
	if not props.ring.visible or props.shown_in_bowl:
		problems.append("at the start: ring %s, in the bowl %s" % [props.ring.visible, props.shown_in_bowl])
	var start := RustProps.nail_on_table()
	# Let go short of the bowl: back on the table, no time.
	await _drag(h, start, KitchenSet.table_point(0.4, RustProps.NAIL_Z) + Vector3.UP * RustProps.LIE_Y)
	if model.in_bowl() or model.clock.started or props.nail.position.distance_to(RustProps.nail_on_table()) > 1e-2:
		problems.append("let go short: in the bowl %s, started %s, the nail at %s" % [model.in_bowl(), model.clock.started, str(props.nail.position)])
	# Over the bowl: it drops in, the time runs, the bubbles rise.
	await _drag(h, start, RustProps.nail_in_bowl())
	if not model.in_bowl() or not model.clock.running or not props.sign.lamp.visible or props.ring.visible:
		problems.append("over the bowl: in %s, running %s, ring %s" % [model.in_bowl(), model.clock.running, props.ring.visible])
	var frames := 0
	while props.nail.position.distance_to(RustProps.nail_in_bowl()) > RustProps.BOB * 2.0 and frames < 60:
		await tree.process_frame
		frames += 1
	if props.nail.position.distance_to(RustProps.nail_in_bowl()) > RustProps.BOB * 2.0:
		problems.append("the nail did not settle in the bowl (%s)" % str(props.nail.position))
	if lab.knobs[RustLab.NAIL_ID].global_position.distance_to(RustProps.nail_in_bowl()) > 1e-3:
		problems.append("the knob is not on the nail in the bowl")
	# Picked up in the bowl in the middle of the run: the time stops; let go short of the bowl it goes back in.
	await tree.physics_frame
	var view: View3D = h.view
	var per_unit: Vector2 = h.per_unit
	var inside := RustProps.nail_in_bowl()
	m.handle_pointer("press", view.rig.unproject_position(inside) / per_unit)
	await tree.process_frame
	var held_days := model.clock.days
	for i in 10:
		await tree.physics_frame
	if lab.holding != RustLab.NAIL_ID or model.clock.running or model.clock.days != held_days or not model.clock.locks_conditions():
		problems.append("held in the bowl: holding '%s', running %s" % [lab.holding, model.clock.running])
	var away := KitchenSet.table_point(1.0, RustProps.NAIL_Z) + Vector3.UP * RustProps.LIE_Y
	for k in range(1, 7):
		m.handle_pointer("move", view.rig.unproject_position(inside.lerp(away, k / 6.0)) / per_unit)
		await tree.process_frame
	m.handle_pointer("release", view.rig.unproject_position(away) / per_unit)
	await tree.process_frame
	if not model.in_bowl() or not model.clock.running:
		problems.append("let go away from the bowl: in the bowl %s, running %s" % [model.in_bowl(), model.clock.running])
	frames = 0
	while model.clock.running and frames < 900:
		await tree.physics_frame
		frames += 1
	if model.status() != RustModel.RUSTY or props.shown_rust < 0.99 or model.clock.locks_conditions():
		problems.append("after: %s, rust %.2f" % [model.status(), props.shown_rust])
	expect.call(problems.is_empty(), "rust hand: the nail let go short of the bowl goes back; over the bowl it drops in (the time runs, the bubbles rise); picked up there the time stops, let go away from the bowl it goes back in and the time goes on to rusty; the hand guide drags it to the bowl",
		"; ".join(problems))
	(h.host as Control).queue_free()
	await tree.process_frame


## Two days in water: the scene goes dark at night and morning comes back with a moon stamp a night; the nail has rusted.
func check_night() -> void:
	var lab := await _lab_at(0, "water", "plain")
	var model := lab.model as RustModel
	var props: RustProps = lab.props
	_put_in(lab)
	var darkest := 0.0
	var seconds := 0.0
	while model.clock.running and seconds < 30.0:
		_play(lab, STEP)
		seconds += STEP
		darkest = maxf(darkest, props.shown_night)
	var ok := darkest > 0.99 and props.shown_night < 0.01 and props.sign.shown_nights == 2 and not props.sign.lamp.visible \
		and props.shown_rust == 1.0 and model.status() == RustModel.RUSTY
	expect.call(ok, "rust night: two days in water go dark at night (stars, the tint), morning comes back with two moon stamps, the nail rusted",
		"darkest %.2f, now %.2f, %d stamps, rust %.2f, %s after %.1f s" % [darkest, props.shown_night, props.sign.shown_nights, props.shown_rust, model.status(), seconds])
	lab.queue_free()
	await tree.process_frame


# --- the look -------------------------------------------------------------------------------------

## What the bowl and the nail look like: the bowl's content per button (dry floor / water / salt water with grains), the oiled nail's
## sheen and glints, the lens rim from stage 2 on.
func check_look() -> void:
	var lab := await _lab_at(0, "water", "plain")
	var props: RustProps = lab.props
	var problems := []
	if not props.bowl.water.visible or props.dry_floor.visible or props.grains.visible or props.shown_sheen or props.glints.visible or props.blobs.visible or props.lens.visible:
		problems.append("the start: water %s, dry floor %s, grains %s, sheen %s, spots %s, lens %s" % [props.bowl.water.visible, props.dry_floor.visible, props.grains.visible, props.shown_sheen, props.blobs.visible, props.lens.visible])
	lab.set_control(RustLab.BOWL_CONTROL, "dry")
	if props.bowl.water.visible or not props.dry_floor.visible or props.grains.visible:
		problems.append("dry bowl: water %s, floor %s" % [props.bowl.water.visible, props.dry_floor.visible])
	lab.set_control(RustLab.BOWL_CONTROL, "salt")
	if not props.bowl.water.visible or props.dry_floor.visible or not props.grains.visible or props.bowl.water_material.albedo_color.is_equal_approx(Color.WHITE):
		problems.append("salt water: water %s, grains %s, tint %s" % [props.bowl.water.visible, props.grains.visible, str(props.bowl.water_material.albedo_color)])
	lab.set_control(RustLab.OIL_CONTROL, RustLab.OIL_ON)
	if not props.shown_sheen or not props.glints.visible:
		problems.append("oiled: sheen %s, glints %s" % [props.shown_sheen, props.glints.visible])
	lab.set_control(RustLab.OIL_CONTROL, "plain")
	lab.set_game_stage(1, 1, false)
	if not props.lens.visible:
		problems.append("the lens rim is not on the table on stage 2")
	lab.set_game_stage(0, 0, false)
	if props.lens.visible:
		problems.append("the lens rim on stage 1")
	expect.call(problems.is_empty(), "rust look: the dry bowl's floor, the water, the salt water with its grains, the oiled nail's sheen and glints follow the buttons; the lens rim with its red powder stands from stage 2 on",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the motion -----------------------------------------------------------------------------------

## The sum of the spots' sizes now (RustProps.shown_spots: a headless MultiMesh keeps no transforms) and how many are big enough to see.
static func _spots(props: RustProps) -> Vector2:
	var sum := 0.0
	var seen := 0
	for size: float in props.shown_spots:
		sum += size
		if size > 0.01:
			seen += 1
	return Vector2(sum, seen)


## The rust follows the time without a jump: through a whole run in water, in salt water and an oiled one, frame by frame, the
## rust, the nail's colour, the water's tint and every spot's size change by a little, never go back, and grow all the way.
## A dry bowl changes nothing; salt water is further on than water at the same time; the oiled nail stays shining.
func check_continuous() -> void:
	var problems := []
	var ends := {}
	var halfway := {}
	for case: Array in [["water", "plain"], ["salt", "plain"], ["salt", "oiled"], ["dry", "plain"]]:
		var lab := await _lab_at(0, case[0], case[1])
		var props: RustProps = lab.props
		var model := lab.model as RustModel
		_put_in(lab)
		_play(lab, 1.0)   # (it has dropped in)
		var last_rust := props.shown_rust
		var last_tint := (props.nail_material.get_shader_parameter("tint") as Color).g
		var last_water := props.bowl.water_material.albedo_color.b
		var last_spots := _spots(props)
		var worst := Vector3.ZERO
		var back := false
		var seconds := 1.0
		var half := RustModel.SALT_DAYS * RustModel.DAY_S * 0.5   # (half the salt water's time: it is half through, the water a quarter)
		while model.clock.running and seconds < 30.0:
			_play(lab, STEP)
			seconds += STEP
			var tint := (props.nail_material.get_shader_parameter("tint") as Color).g
			var spots := _spots(props)
			worst.x = maxf(worst.x, absf(props.shown_rust - last_rust))
			worst.y = maxf(worst.y, absf(tint - last_tint))
			worst.z = maxf(worst.z, absf(spots.x - last_spots.x) / RustProps.BLOBS)
			back = back or props.shown_rust < last_rust - 1e-9 or props.bowl.water_material.albedo_color.b > last_water + 1e-9 and case[0] != "dry"
			last_rust = props.shown_rust
			last_tint = tint
			last_water = props.bowl.water_material.albedo_color.b
			last_spots = spots
			if not halfway.has(case.hash()) and seconds >= half:
				halfway[case.hash()] = props.shown_rust
		ends[case.hash()] = [props.shown_rust, props.blobs.visible, last_spots.y, props.shown_sheen, last_tint]
		if worst.x > RUST_STEP_MAX or worst.y > TINT_STEP_MAX or worst.z > SPOT_STEP_MAX or back:
			problems.append("%s/%s: a frame changed the rust by %.4f, the colour by %.4f, a spot by %.4f, went back %s" % [case[0], case[1], worst.x, worst.y, worst.z, back])
		lab.queue_free()
		await tree.process_frame
	var water: Array = ends[["water", "plain"].hash()]
	var salt: Array = ends[["salt", "plain"].hash()]
	var oiled: Array = ends[["salt", "oiled"].hash()]
	var dry: Array = ends[["dry", "plain"].hash()]
	if water[0] < 0.99 or not water[1] or water[2] < RustProps.BLOBS * 0.9 or salt[0] < 0.99 or not salt[1]:
		problems.append("the bare nails did not rust through: water %s, salt water %s" % [str(water), str(salt)])
	if halfway[["salt", "plain"].hash()] < halfway[["water", "plain"].hash()] * 1.9:
		problems.append("at the same time salt water is not about twice as far: %.3f against water's %.3f" % [halfway[["salt", "plain"].hash()], halfway[["water", "plain"].hash()]])
	if oiled[0] > RustModel.OIL_LEFT + 1e-3 or not oiled[3] or oiled[2] > RustProps.BLOBS * 0.2:
		problems.append("the oiled nail: %s" % str(oiled))
	if dry[0] != 0.0 or dry[1] or dry[4] != 1.0:
		problems.append("the dry bowl changed the nail: %s" % str(dry))
	expect.call(problems.is_empty(), "rust motion: the rust follows the time without a jump (a frame changes the rust by at most %.3f, the nail's colour %.3f, a spot %.2f of its size; nothing goes back), grows all the way in water and salt water, salt water is about twice as far at the same time, the oiled nail stays shining, the dry bowl changes nothing" % [RUST_STEP_MAX, TINT_STEP_MAX, SPOT_STEP_MAX],
		"; ".join(problems))


## The rust climbs the nail from the water: in water the blots under the surface (and near it) are the first and the biggest, the
## ones above them follow and the head's come last; every blot darkens (young orange to old red brown) a little each frame, the
## rust's colour going deeper with the time, never lighter.
func check_climb() -> void:
	var problems := []
	var lab := await _lab_at(0, "water", "plain")
	var props: RustProps = lab.props
	var model := lab.model as RustModel
	_put_in(lab)
	_play(lab, 1.0)
	var wet := RustProps.water_line()
	var checked := {}
	var last_age := 0.0
	var worst_age := 0.0
	var age_back := false
	var seconds := 1.0
	while model.clock.running and seconds < 30.0:
		_play(lab, STEP)
		seconds += STEP
		var age := _mean_age(props)
		worst_age = maxf(worst_age, absf(age - last_age))
		age_back = age_back or age < last_age - 1e-9
		last_age = age
		for at: float in [0.2, 0.35, 0.55]:
			if not checked.has(at) and props.shown_rust >= at:
				var under := _mean_size(props, -1.0, wet)
				var above := _mean_size(props, wet, RustProps.LENGTH - 0.35)
				var top := _mean_size(props, RustProps.LENGTH - 0.35, RustProps.LENGTH + 0.1)
				checked[at] = [under, above, top]
	if checked.size() != 3:
		problems.append("the rust did not reach every stage: %s" % str(checked.keys()))
	else:
		var early: Array = checked[0.2]
		var mid: Array = checked[0.35]
		var late: Array = checked[0.55]
		if early[0] < 0.004 or early[0] < early[1] * 2.0 or early[2] > early[0] * 0.25:
			problems.append("at 20%% rust the water's part is not first (under %.3f, above %.3f, head %.3f)" % [early[0], early[1], early[2]])
		if not (mid[0] > mid[1] and mid[1] > mid[2]) or mid[2] > mid[0] * 0.6:
			problems.append("at 35%% rust the rust does not climb (under %.3f, above %.3f, head %.3f)" % [mid[0], mid[1], mid[2]])
		if not (late[0] >= late[1] and late[1] > late[2]) or late[2] <= mid[2]:
			problems.append("at 55%% rust the head is not catching up last (under %.3f, above %.3f, head %.3f)" % [late[0], late[1], late[2]])
	if worst_age > 0.004 or age_back or last_age < 0.5:
		problems.append("the rust's colour: a frame changed it by %.4f, went back %s, only %.2f deep at the end" % [worst_age, age_back, last_age])
	expect.call(problems.is_empty(), "rust climb: the rust starts in the water and climbs the nail to its head (the part under the surface first and biggest, the head last) and every blot goes from orange to dark red brown a little each frame (at most %.3f) and never lighter" % 0.004,
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## The mean size of the spots between `from` and `to` m up the nail.
static func _mean_size(props: RustProps, from: float, to: float) -> float:
	var sum := 0.0
	var n := 0
	for i in RustProps.BLOBS:
		var along := RustProps.blob_along(i)
		if along >= from and along < to:
			sum += props.shown_spots[i]
			n += 1
	return sum / maxf(n, 1)


## The mean age of all the spots (those not on yet are young, 0).
static func _mean_age(props: RustProps) -> float:
	var sum := 0.0
	for i in RustProps.BLOBS:
		sum += props.shown_ages[i]
	return sum / RustProps.BLOBS


## The nail answers the hand: dragged it sways against its way (a pendulum) and hangs still again when held still; let go on the
## table it presses down and springs back; let go over the bowl it drops, one frame lower than the one before.
func check_nail_moves() -> void:
	var lab := await _lab_at(0, "water", "plain")
	var props: RustProps = lab.props
	var clock := FastClock.new()
	var problems := []
	var tilt := -deg_to_rad(RustProps.CARRY_TILT_DEG)
	var most := 0.0
	for k in 90:
		var x := lerpf(RustProps.START_X, RustProps.BOWL_X, smoothstep(0.0, 1.0, k / 90.0))
		props.show(RustModel.WATER, false, false, x, 0.0, clock, false)
		props.advance(STEP)
		most = maxf(most, absf(props.nail.rotation.z - tilt))
	if most < SWAY_SEEN:
		problems.append("the nail did not sway when dragged (%.3f rad)" % most)
	for k in int(SETTLE_S / STEP):
		props.show(RustModel.WATER, false, false, RustProps.BOWL_X, 0.0, clock, false)
		props.advance(STEP)
	if absf(props.nail.rotation.z - tilt) > SWAY_SETTLED:
		problems.append("the nail still swings when held still (%.3f rad)" % absf(props.nail.rotation.z - tilt))
	# Let go on the table: it presses down and settles.
	var pressed := 0.0
	for k in int(SETTLE_S / STEP):
		props.show(RustModel.WATER, false, false, NAN, 0.0, clock, false)
		props.advance(STEP)
		pressed = maxf(pressed, absf(props.nail.scale.y - 1.0))
	if pressed < PRESS_SEEN or absf(props.nail.scale.y - 1.0) > PRESS_SETTLED:
		problems.append("the press on the table: most %.3f, settled %.4f" % [pressed, absf(props.nail.scale.y - 1.0)])
	# Let go over the bowl: it falls (each frame no higher than the one before) and lands on its place.
	for k in 10:
		props.show(RustModel.WATER, false, false, RustProps.BOWL_X, 0.0, clock, false)
		props.advance(STEP)
	props.show(RustModel.WATER, false, true, NAN, 0.0, clock, false)
	var high := props.nail.position.y
	var fell := true
	var last := high
	for k in int(SETTLE_S / STEP):
		props.advance(STEP)
		props.show(RustModel.WATER, false, true, NAN, 0.0, clock, false)
		if k < int(RustProps.FALL / RustProps.FALL_SPEED / STEP) - 1 and props.nail.position.y > last + 1e-6:
			fell = false
		last = props.nail.position.y
	if not fell or high < RustProps.nail_in_bowl().y + RustProps.FALL * 0.9 or absf(last - RustProps.nail_in_bowl().y) > RustProps.BOB * 1.5:
		problems.append("the drop: from %.3f, fell %s, ends at %.3f (rest %.3f)" % [high, fell, last, RustProps.nail_in_bowl().y])
	expect.call(problems.is_empty(), "rust motion: the dragged nail sways against its way and hangs still again; let go on the table it presses down and springs back; let go over the bowl it falls to its place",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## The water answers and never stands still: the splash makes rings and bubbles in water (none in a dry bowl) that fade, the
## nail bobs and a ring spreads now and then with nothing done, the time sign moves.
func check_water_moves() -> void:
	var problems := []
	for bowl: float in [RustModel.WATER, RustModel.DRY]:
		var lab := await _lab_at(0, "water" if bowl == RustModel.WATER else "dry", "plain")
		var props: RustProps = lab.props
		_put_in(lab)
		var rings := 0
		var bubbles := 0
		for k in int(0.8 / STEP):
			_play(lab, STEP)
			rings = maxi(rings, props.shown_ripples)
			bubbles = maxi(bubbles, props.bubbles.multimesh.visible_instance_count if props.bubbles.visible else 0)
		if bowl == RustModel.WATER and (rings < 2 or bubbles < RustProps.BUBBLES - 1):
			problems.append("the splash: %d rings, %d bubbles" % [rings, bubbles])
		if bowl == RustModel.DRY and (rings > 0 or bubbles > 0):
			problems.append("the dry bowl: %d rings, %d bubbles" % [rings, bubbles])
		_play(lab, SETTLE_S + 4.0)
		var low := INF
		var highest := -INF
		var idle_rings := 0
		var share := props.sign.shown_share
		for k in int((RustProps.IDLE_RIPPLE_S + 2.0) / STEP):
			_play(lab, STEP)
			low = minf(low, props.nail.position.y)
			highest = maxf(highest, props.nail.position.y)
			idle_rings = maxi(idle_rings, props.shown_ripples)
		if highest - low < RustProps.BOB * 0.5:
			problems.append("the nail does not bob (%.4f)" % (highest - low))
		if bowl == RustModel.WATER and idle_rings < 1:
			problems.append("no ring on the water with nothing done")
		if props.sign.shown_share == share and lab.model.clock.running:
			problems.append("the time sign did not move")
		lab.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "rust motion: the splash makes rings and bubbles in water (none in a dry bowl); the nail bobs and a ring spreads now and then with nothing done, the time sign moves",
		"; ".join(problems))


## The cat: it cheers when the rust is on and when the oiled nail stays shining, tilts its head when nothing came in the dry bowl
## (and not before), and its head comes back.
func check_cat() -> void:
	var problems := []
	for case: Array in [["water", "plain", true], ["salt", "plain", true], ["salt", "oiled", true], ["dry", "plain", false]]:
		var lab := await _lab_at(0, case[0], case[1])
		var props: RustProps = lab.props
		_put_in(lab)
		var before := props.cat.cheers
		var tilt_before := 0.0
		_play(lab, 1.0)
		tilt_before = props.cat.head_tilt
		while lab.model.clock.running:
			_play(lab, STEP)
		_play(lab, 1.5)
		var cheered: bool = props.cat.cheers > before
		if cheered != bool(case[2]) or tilt_before != 0.0:
			problems.append("%s/%s: cheered %s, tilt while it ran %.2f" % [case[0], case[1], cheered, tilt_before])
		if case[0] == "dry":
			if props.cat.head_tilt < RustLab.PUZZLE_TILT * 0.5:
				problems.append("the cat did not tilt its head when nothing came (%.2f)" % props.cat.head_tilt)
			_play(lab, RustLab.PUZZLE_S + 2.0)
			if absf(props.cat.head_tilt) > 0.05:
				problems.append("the head did not come back (%.2f)" % props.cat.head_tilt)
		elif absf(props.cat.head_tilt) > 0.01:
			problems.append("%s/%s: the head tilted (%.2f)" % [case[0], case[1], props.cat.head_tilt])
		lab.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "rust motion: the bread cat cheers when the rust is on (water, salt water) and when the oiled nail stays shining, tilts its head when nothing came in the dry bowl and the head comes back",
		"; ".join(problems))


# --- the finished round ---------------------------------------------------------------------------

func check_finish() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var props: RustProps = lab.props
	var model := lab.model as RustModel
	var problems := []
	lab.set_game_stage(2, 2, false)
	lab.set_control(RustLab.BOWL_CONTROL, "salt")
	lab.set_control(RustLab.OIL_CONTROL, RustLab.OIL_ON)
	lab.reset_run()
	model.place_in()
	_run_out(model)
	# The round done just now: the result stays through the next reset (more play after the card).
	lab.set_game_stage(-1, 3, true)
	lab.reset_run()
	if lab.status() != RustModel.CLEAN or lab.observations().nail != Locale.t("rust.nail.clean"):
		problems.append("after the round: %s '%s'" % [lab.status(), lab.observations().nail])
	lab.reset_run()
	if lab.status() != RustModel.READY:
		problems.append("다시 after the round: %s" % lab.status())
	# A finished spot opened again shows the nail that stayed shining in the salt water, not the bare start; a condition starts it over.
	lab.set_game_stage(-1, 3, false)
	if lab.status() != RustModel.CLEAN or not model.in_bowl() or not props.shown_oiled or props.shown_rust > RustModel.OIL_LEFT + 1e-3 or lab.conditions_locked() or not props.lens.visible:
		problems.append("a finished spot: %s, in the bowl %s, rust %.2f, lens %s" % [lab.status(), model.in_bowl(), props.shown_rust, props.lens.visible])
	lab.set_control(RustLab.OIL_CONTROL, "plain")
	if lab.status() != RustModel.READY or model.oiled() or model.in_bowl():
		problems.append("그대로 after the round: %s" % lab.status())
	lab.set_control(RustLab.OIL_CONTROL, RustLab.OIL_ON)
	expect.call(problems.is_empty(), "rust finish: a finished round shows the oiled nail still shining in the salt water (그대로야) through the card's reset, until 다시 or a condition; the nail condition starts it over",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the budgets ----------------------------------------------------------------------------------

## The draws (visible mesh surfaces and MultiMeshes) of the lab with its cast and its piece game, the MultiMesh instances (grains,
## bubbles, rust, glints), and the props' own vertices.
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


## The worst case: the nail in a bowl of salt water, rusted, every ripple and the splash's bubbles out, the lens rim on the table.
func check_budget() -> void:
	var problems := []
	var worst := {"draws": 0, "instances": 0, "multimeshes": 0, "own_vertices": 0}
	for case: Array in [[0, "water", "plain"], [1, "salt", "plain"], [2, "salt", "oiled"], [0, "dry", "plain"]]:
		var lab := await _lab_at(int(case[0]), case[1], case[2])
		_put_in(lab)
		_play(lab, 0.8)   # (the splash)
		var out := {"draws": 0, "instances": 0, "multimeshes": 0, "own_vertices": 0}
		_tally(lab, out)
		if out.draws > DRAWS_MAX or out.instances > INSTANCES_MAX or out.multimeshes > MULTIMESHES or out.own_vertices > PROP_VERTICES_MAX:
			problems.append("%s: %d draws, %d MultiMesh instances in %d MultiMeshes, %d prop vertices" % [str(case), out.draws, out.instances, out.multimeshes, out.own_vertices])
		for key: String in worst:
			worst[key] = maxi(worst[key], out[key])
		lab.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "rust budget: at most %d draws in the lab (the bubble lab's 24 and the tooth lab's 26 are the same cast and a piece game), at most %d MultiMesh instances in at most %d MultiMeshes (grains, bubbles, rust, glints: no particles), at most %d vertices in the props themselves" % [DRAWS_MAX, INSTANCES_MAX, MULTIMESHES, PROP_VERTICES_MAX],
		"; ".join(problems) if not problems.is_empty() else "worst %d draws, %d instances in %d MultiMeshes, %d prop vertices" % [worst.draws, worst.instances, worst.multimeshes, worst.own_vertices])


# --- no numbers -----------------------------------------------------------------------------------

func check_no_numbers() -> void:
	var definition := _definition()
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var problems := []
	var digits := RegEx.create_from_string("[0-9]")
	for o: Dictionary in definition.observations:
		if str(o.get("unit", "")) != "" or o.has("digits"):
			problems.append("observation %s has a unit" % o.id)
	for stage in [-1, 0, 1, 2]:
		if ExperimentRegistry.shown_cards(definition, stage) != ["nail"]:
			problems.append("cards %s on stage %d" % [str(ExperimentRegistry.shown_cards(definition, stage)), stage])
	var model := lab.model as RustModel
	var seen := {}
	for s: Array in [["water", "plain", 0, 0.0], ["water", "plain", 0, 0.5], ["water", "plain", 0, -1.0], ["salt", "plain", 1, -1.0],
			["dry", "plain", 0, -1.0], ["salt", "oiled", 2, 0.5], ["salt", "oiled", 2, -1.0]]:
		lab.set_game_stage(int(s[2]), int(s[2]), false)
		lab.set_control(RustLab.BOWL_CONTROL, s[0])
		lab.set_control(RustLab.OIL_CONTROL, s[1])
		lab.reset_run()
		if float(s[3]) != 0.0:
			model.place_in()
		if float(s[3]) < 0.0:
			_run_out(model)
		else:
			for i in int(round(float(s[3]) / STEP)):
				model.step(STEP)
		var obs := lab.observations()
		for key: String in obs:
			seen[obs[key]] = true
			if not obs[key] is String or str(obs[key]) == "" or digits.search(str(obs[key])) != null or str(obs[key]).begins_with("rust."):
				problems.append("%s: %s" % [key, str(obs[key])])
	if seen.size() < 8:
		problems.append("only %d different words" % seen.size())
	lab.set_control(RustLab.BOWL_CONTROL, "water")
	lab.set_control(RustLab.OIL_CONTROL, "plain")
	expect.call(problems.is_empty(), "rust: no number on the screen (the observations are words, no units; the card is the nail on every stage)",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the screen's lock ----------------------------------------------------------------------------

## On the real screen: the bowl's buttons (stage 1) and the nail's (stage 3) dimmed and not taking taps while the time runs, a tap on
## a locked condition changes nothing, the buttons free again once the result is in.
func check_screen_lock() -> void:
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
	var lab: RustLab = screen.experiment
	var buttons: Array = screen.pick_buttons()
	var controls: Array = buttons.map(func(p: Dictionary) -> String: return str(p.control))
	if controls != [RustLab.BOWL_CONTROL, RustLab.BOWL_CONTROL, RustLab.BOWL_CONTROL] or screen.picks_locked() or buttons.any(func(p: Dictionary) -> bool: return (p.button as Button).disabled):
		problems.append("stage 1 before: %s, locked %s" % [str(controls), screen.picks_locked()])
	screen._set_control(RustLab.BOWL_CONTROL, "salt")   # (stage 2 was played: the bowl is the salt water)
	screen._show_stamps(2)
	await tree.process_frame
	buttons = screen.pick_buttons()
	controls = buttons.map(func(p: Dictionary) -> String: return str(p.control))
	if controls != [RustLab.OIL_CONTROL, RustLab.OIL_CONTROL] or screen.picks_locked():
		problems.append("stage 3 before: %s, locked %s" % [str(controls), screen.picks_locked()])
	_put_in(lab)
	await tree.process_frame
	await tree.process_frame
	var row: Control = screen._picks_row
	if not screen.picks_locked() or not buttons.all(func(p: Dictionary) -> bool: return (p.button as Button).disabled) or row == null or row.modulate.a > 0.5:
		problems.append("while the time runs: locked %s, row alpha %.2f" % [screen.picks_locked(), row.modulate.a if row != null else -1.0])
	var resets := lab.reset_count
	var oil_was: Variant = lab.control_value(RustLab.OIL_CONTROL)
	var bowl_was: Variant = lab.control_value(RustLab.BOWL_CONTROL)
	screen._set_control(RustLab.OIL_CONTROL, "plain")
	screen._set_control(RustLab.BOWL_CONTROL, "dry")
	if lab.control_value(RustLab.OIL_CONTROL) != oil_was or lab.control_value(RustLab.BOWL_CONTROL) != bowl_was or lab.reset_count != resets or not lab.model.clock.running:
		problems.append("a locked tap changed the nail (%s) or the bowl (%s) or reset the run" % [str(lab.control_value(RustLab.OIL_CONTROL)), str(lab.control_value(RustLab.BOWL_CONTROL))])
	var frames := 0
	while lab.model.clock.running and frames < 900:
		await tree.physics_frame
		frames += 1
	await tree.process_frame
	if screen.picks_locked() or buttons.any(func(p: Dictionary) -> bool: return (p.button as Button).disabled) or (row != null and row.modulate.a < 0.99):
		problems.append("after the result: still locked")
	expect.call(problems.is_empty(), "rust screen lock: the bowl's buttons (stage 1) and the nail's (stage 3) dimmed and not taking taps while the time runs, a tap on a locked condition changes nothing, free again once the result is in",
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
		var inside := func(p: Vector2, what: String) -> void:
			var band := p.x * size.x < LEFT_BAND and p.y < TOP_FREE
			if p.x < EDGE or p.x > 1.0 - EDGE or p.y < EDGE or p.y > BOTTOM_FREE or band:
				problems.append("%s: %s at %s" % [str(size), what, str(p)])
		var props: RustProps = lab.props
		var game: RustGame = lab.game
		props.cat.advance(0.0)
		var b := props.cat.bounds()
		inside.call(at.call(b.position + Vector3(b.size.x * 0.5, b.size.y, b.size.z * 0.5)), "the cat's head")
		inside.call(at.call(props.bowl.global_position + Vector3.UP * RustProps.BOWL_HEIGHT), "the bowl's rim")
		inside.call(at.call(props.bowl.global_position), "the bowl's foot")
		for end: float in [-0.5, 0.5]:
			inside.call(at.call(RustProps.nail_on_table() + Vector3(end * RustProps.LENGTH, 0.0, 0.0)), "the nail on the table")
		inside.call(at.call(RustProps.nail_in_bowl() + RustProps.lean_dir() * RustProps.LENGTH * 0.5), "the nail's head in the bowl")
		inside.call(at.call(RustProps.carried_point(RustProps.BOWL_X) + Vector3.UP * RustProps.LENGTH * 0.5), "the nail carried over the bowl")
		inside.call(at.call(props.lens.global_position + Vector3.UP * (RustProps.LENS_R * 2.0 + 0.3)), "the lens rim's top")
		inside.call(at.call(props.lens.global_position + Vector3(0.0, 0.0, 0.3)), "the powder heap")
		inside.call(at.call(game.box_at() + Vector3.UP * RustGame.BOX_SIZE.y), "the tool chest")
		inside.call(at.call(game.box_at() + Vector3(0.0, RustGame.BOX_SIZE.y, -RustGame.BOX_SIZE.z)), "the chest's opened lid")
		for dx: float in [-0.5, 0.5]:
			inside.call(at.call(RustProps.SIGN_AT + Vector3(dx * (TimeSign.BAR.x + 0.8), 0.0, 0.0)), "the time sign")
		props.sign.show_time(0.5, 3, true)
		inside.call(at.call(props.sign.global_position + props.sign.lamp.position), "the sign's lamp")
		inside.call(at.call(props.sign.global_position + props.sign.stamps.position), "the moon stamps")
		host.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "rust in view: the bowl, the nail (on the table, in the bowl, carried over the bowl), the lens rim and its powder, the tool chest, the bread cat's head and the time sign (its lamp and stamps) between the top band and the bottom %.0f%% (phone, desktop and tablet)" % ((1.0 - BOTTOM_FREE) * 100.0),
		"; ".join(problems.slice(0, 6)))


## The ring (the place to let the nail go) lies wholly on the table's top: in the world every point of its outline inside the top's
## rectangle, and on the phone, the desktop and the tablet inside the top's four corners as drawn; a let-go is caught just inside
## the ring, not just outside it.
func check_ring_on_table() -> void:
	var problems := []
	var half := KitchenSet.TABLE_SIZE * 0.5
	var lo := Vector2(KitchenSet.TABLE_AT.x - half.x, KitchenSet.TABLE_AT.z - half.z)
	var hi := Vector2(KitchenSet.TABLE_AT.x + half.x, KitchenSet.TABLE_AT.z + half.z)
	var ring := KitchenSet.table_point(RustProps.BOWL_X, RustProps.BOWL_Z)
	for p: Vector3 in RustProps.ring_outline(ring):
		if p.x < lo.x or p.x > hi.x or p.z < lo.y or p.z > hi.y:
			problems.append("the ring at %s past the table" % str(p))
			break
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
		var at := func(world: Vector3) -> Vector2: return view.rig.unproject_position(world)
		var y := KitchenSet.TABLE_TOP
		var top := PackedVector2Array([at.call(Vector3(lo.x, y, lo.y)), at.call(Vector3(hi.x, y, lo.y)), at.call(Vector3(hi.x, y, hi.y)), at.call(Vector3(lo.x, y, hi.y))])
		for p: Vector3 in RustProps.ring_outline(ring):
			if not Geometry2D.is_point_in_polygon(at.call(p), top):
				problems.append("%s: the ring drawn past the table's top" % str(size))
				break
		host.queue_free()
		await tree.process_frame
	var x: float = ring.x
	if not RustProps.in_bowl_at(x + RustProps.RING_R * 0.95) or not RustProps.in_bowl_at(x - RustProps.RING_R * 0.95) \
			or RustProps.in_bowl_at(x + RustProps.RING_R * 1.1) or RustProps.in_bowl_at(x - RustProps.RING_R * 1.1):
		problems.append("the ring does not catch what it shows")
	expect.call(problems.is_empty(), "rust ring: the ring round the bowl lies wholly on the table's top (the world and as drawn on the phone, the desktop and the tablet); a let-go is caught just inside it, not just outside",
		"; ".join(problems.slice(0, 6)))


## The ring stays clear of the cast as drawn on the phone, the desktop and the tablet: its screen rectangle overlaps neither Puppy
## (his flag's pole and cloth included), nor 야옹이, nor Dugi.
func check_ring_clear_of_cast() -> void:
	var problems := []
	var ring := KitchenSet.table_point(RustProps.BOWL_X, RustProps.BOWL_Z)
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
		var cast := IslandCast.create(_definition(), lab)
		lab.add_child(cast)
		for i in 2:
			await tree.process_frame
		var at := func(world: Vector3) -> Vector2: return view.rig.unproject_position(world)
		var rect_of := func(points: Array) -> Rect2:
			var r := Rect2(at.call(points[0]), Vector2.ZERO)
			for p: Vector3 in points:
				r = r.expand(at.call(p))
			return r
		var box_rect := func(b: AABB) -> Rect2:
			var corners := []
			for k in 8:
				corners.append(b.get_endpoint(k))
			return rect_of.call(corners)
		var people := {"Puppy and his flag": cast.puppy.bounds(), "야옹이": IslandCast.drawn_bounds(cast.yaongi), "Dugi": IslandCast.drawn_bounds(cast.dugi)}
		var rect: Rect2 = rect_of.call(Array(RustProps.ring_outline(ring)))
		for who: String in people:
			var other: Rect2 = box_rect.call(people[who])
			if rect.intersects(other):
				problems.append("%s: the ring %s under %s %s" % [str(size), rect, who, str(other)])
		host.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "rust ring clear of the cast: not under Puppy (his flag's pole and cloth), 야옹이 or Dugi on the phone, the desktop and the tablet",
		"; ".join(problems.slice(0, 4)))


# --- the spot, the pictures, the opening, the piece ------------------------------------------------

func check_spot() -> void:
	var curie := Island.by_id("curie")
	var problems := []
	if str(curie.order[10]) != ID or ExperimentRegistry.find(ID).is_empty():
		problems.append("rust is not curie's eleventh spot as an experiment")
	var own := ArtKit.builder()
	MapLandmarks.add(own, ID, Transform3D())
	var other := ArtKit.builder()
	MapLandmarks.add(other, "no-such-spot", Transform3D())
	if own.vertex_count() <= other.vertex_count():
		problems.append("the map shows the unknown spot's ball on a post")
	expect.call(problems.is_empty(), "rust: the curie island's eleventh spot is an experiment with its own map landmark (the bowl with the rusty nail, a nail beside it, the shed sign)", "; ".join(problems))


func check_pictures() -> void:
	var canvas := Control.new()
	canvas.size = Vector2(190.0, 100.0)
	tree.root.add_child(canvas)
	var drawn := []
	var kinds := RustPictures.PREDICT_KINDS.map(func(k: String) -> Array: return ["predict", k]) + RustPictures.PICK_KINDS.map(func(k: String) -> Array: return ["pick", k])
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
		"rust pictures: the question's nail in a dry bowl / in water, the bowl buttons (dry / water / salt water) and the nail buttons (bare / oiled) are listed (once, in RustPictures) and draw", str(drawn))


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
	expect.call(told == [["yaongi", "thinking", ""], ["puppy", "surprised", ""], ["dugi", "explain", ""]] and round.phase() == MissionRound.Phase.ASKING,
		"rust opening: first visit 야옹이 (thinking), Puppy's clue (surprised), Dugi (no picture card), then the question", str(told))


## The piece: hidden in the tool chest from the start (a lamp a stamp, the chest hopping); the last stamp opens the lid, the piece
## pops up out of it and jumps down in front of the bread cat; a finished spot has no piece.
func check_piece() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var game: RustGame = lab.game
	var problems := []
	await tree.process_frame
	if game.piece_state != "held" or not game.piece.visible or game.piece.global_position.distance_to(RustGame.box_at()) > 1e-3 or game.lid.rotation.x != 0.0:
		problems.append("not in the closed chest at the start")
	game.show_stage(1, 1, true)
	var hopped := 0.0
	for i in 50:
		await tree.process_frame
		hopped = maxf(hopped, game.box.position.y - RustGame.box_at().y)
	if hopped < RustGame.HOP * 0.5:
		problems.append("the chest did not hop at a stamp (%.3f)" % hopped)
	game.show_stage(2, 2, true)
	if game._lamps_lit != 2 or game.lid.rotation.x != 0.0:
		problems.append("lamps %d after two stamps, lid turned %.2f" % [game._lamps_lit, game.lid.rotation.x])
	game.show_stage(-1, 3, true)
	var frames := 0
	while game.piece_state != "out" and frames < 600:
		await tree.process_frame
		frames += 1
	if game.piece_state != "out" or game.piece.global_position.distance_to(lab.props.cat.global_position) > 2.2 or absf(game.lid.rotation.x + RustGame.LID_OPEN) > 1e-3:
		problems.append("after the last stamp: %s at %s, lid turned %.2f" % [game.piece_state, str(game.piece.global_position), game.lid.rotation.x])
	if not game.take_piece() is Vector3:
		problems.append("not taken")
	game.show_stage(-1, 3, false)
	if game.piece_state != "taken":
		problems.append("a finished spot keeps a piece (%s)" % game.piece_state)
	expect.call(problems.is_empty(), "rust piece: hidden in the tool chest from the start (a lamp a stamp, the chest hops), the last stamp opens its lid and the piece pops out and jumps down in front of the bread cat",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame
