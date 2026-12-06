## 이 지키기 (#163, 2026-12-01; Curie Island's eighth spot) and the two condition rows it brings to the
## screen (cup: 식초 / 신 음료, toothpaste: 안 바름 / 불소 치약; Experiment.conditions_locked locks both):
## - the data: a valid definition, a curie island lab, the two button rows (code-drawn pictures), the
##   shell dragged towards the cup (guide_to min); the question's pictures are code drawn; the buttons a
##   stage shows (one factor at a time: the cup on stages 1-2, both rows on stage 3);
## - the Korean lines are docs/islands/curie-lines.md section 8 word for word (야옹이 worried, the bread
##   cat worried, Puppy's clue, Dugi's introduction without a picture card, the question, the riddle, the three
##   stages with their wrong-button lines; stages 1-2's miss "밤이 …", not "하루"); the mission doc's
##   section 8 has the same missions and conditions; Puppy's lines are short with no science words,
##   digits or symbols; every Korean line is 반말; English has every line;
## - the model: deterministic; the textbook values: vinegar softens the shell in a day (one moon stamp),
##   the weaker sour drink in two (two stamps), fluoride toothpaste holds the same day back to a tenth;
##   the pace (a day eight play seconds);
## - the lock: the conditions locked while the time flows and while the shell is held in the middle of
##   it, free once the result is in and after 다시; the screen dims every button of both rows;
## - the judging (MissionRound on the real lab): soft in vinegar / soft in the drink / firm with fluoride;
##   the wrong button and the watching day say Puppy's lines; nothing while a finger holds the shell;
## - the hand (the shell's Manipulator): the shell dragged over the cup drops in and runs the time (the
##   bubbles, the sign's lamp); picked up again the time stops, put in it goes on; let go short it goes
##   back; the hand guide drags it towards the cup;
## - the night, the look (bubbles, foam, sag, coat), the finished round, no number on the screen, what
##   matters in view on the phone, the desktop and the tablet, the ring on the table, the spot, the
##   pictures, the opening and the piece (inside an egg that cracks open at the last stamp).
extends RefCounted

const ID := "tooth"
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
	check_note_ph()
	check_model()
	check_textbook()
	check_lock()
	await check_judging()
	await check_drag()
	await check_night()
	await check_look()
	await check_smooth()
	await check_finish()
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


func _lab() -> ToothLab:
	var lab := ToothLab.new()
	lab.definition = ExperimentDefinition.new(_definition())
	return lab


## Steps `model` until its clock stops (at most `limit` play seconds); returns the seconds stepped.
static func _run_out(model: ToothModel, limit := 60.0) -> float:
	var t := 0.0
	while model.clock.running and t < limit:
		model.step(STEP)
		t += STEP
	return t


static func _model(acid: float, paste: bool) -> ToothModel:
	var m := ToothModel.new()
	m.set_acid(acid)
	m.set_paste(paste)
	m.reset()
	return m


# --- the data -------------------------------------------------------------------------------------

func check_data() -> void:
	var definition := _definition()
	var problems := []
	if definition.is_empty():
		expect.call(false, "tooth: the definition loads", "not found")
		return
	problems.append_array(ExperimentRegistry.validate(definition))
	var island := ExperimentRegistry.island_labs("curie").map(func(d: Dictionary) -> String: return str(d.id))
	if not ID in island or ExperimentRegistry.island_of(ID) != "curie":
		problems.append("curie's labs %s" % str(island))
	if ExperimentRegistry.load_all().any(func(d: Dictionary) -> bool: return d.id == ID):
		problems.append("listed with the first island's labs")
	var rows := {"acid": [["vinegar", "drink"], ["식초", "신 음료"]], "paste": [["none", "fluoride"], ["안 바름", "불소 치약"]]}
	for control: String in rows:
		var picks: Array = definition.kid.picks[control]
		if picks.map(func(p: Dictionary) -> String: return str(p.value)) != rows[control][0] or picks.map(func(p: Dictionary) -> String: return str(p.label)) != rows[control][1] \
				or picks.any(func(p: Dictionary) -> bool: return not p.picture in PickPictures.KINDS):
			problems.append("the %s buttons %s" % [control, str(picks)])
	var objects: Array = definition.manipulation.objects
	if objects.size() != 1 or objects[0].id != ToothLab.SHELL_ID or objects[0].surface != ToothLab.SHELL_SURFACE or objects[0].get("guide_to", "") != "min" or objects[0].get("hold", false):
		problems.append("the shell %s" % str(objects))
	for choice: Dictionary in definition.predict.choices:
		if not choice.picture in PredictPictures.KINDS:
			problems.append("question picture %s" % choice.picture)
	if PieceArt.of_experiment(ID) != PieceArt.of_island("curie"):
		problems.append("its piece is %s" % PieceArt.of_experiment(ID))
	# One factor at a time: the cup on stages 1-2, both rows on stage 3.
	var shown := [0, 1, 2].map(func(stage: int) -> Array: return ConditionPicks.groups(definition, stage).map(func(g: Dictionary) -> String: return g.control))
	if shown != [["acid"], ["acid"], ["acid", "paste"]]:
		problems.append("the rows shown per stage %s" % str(shown))
	if ConditionPicks.groups(definition, 2).any(func(g: Dictionary) -> bool: return (g.presets as Array).size() != 2):
		problems.append("stage 3 does not show two buttons a row")
	expect.call(problems.is_empty(), "tooth: a valid definition, a curie island lab, the cup (식초 / 신 음료) and toothpaste (안 바름 / 불소 치약) buttons with code-drawn pictures (the cup alone on stages 1-2, both rows on stage 3), the shell dragged towards the cup; code-drawn question pictures; the island's lens piece",
		"; ".join(problems))


## The section "## 8. 이 지키기" of the lines doc: its numbered lines [who, face, text, picture],
## the question, the riddle and the stage table's rows (cells).
func _doc_section() -> Dictionary:
	var text := FileAccess.get_file_as_string(LINES_PATH)
	var start := text.find("## 8. 이 지키기")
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
		if str(stages[0].miss) != "밤이 지날 때까지 봐!" or str(stages[1].miss) != "밤이 지날 때까지 봐!" or str(stages[0].miss).contains("하루") or str(doc.rows[0][4]).contains("하루") or str(doc.rows[1][4]).contains("하루"):
			problems.append("stages 1-2's miss is not '밤이 지날 때까지 봐!' (like the dough's)")
	expect.call(problems.is_empty(), "tooth: the Korean lines are curie-lines.md 8 word for word (야옹이 worried, the bread cat worried, Puppy, Dugi with no picture card, the question, the riddle, the three stages with their wrong-button lines; stages 1-2's miss 밤이 지날 때까지, not 하루) with its faces",
		"; ".join(problems))


## curie-missions.md 8: the conditions as the buttons' words (식초 안 바름 / 신 음료 안 바름 / 식초 불소 치약),
## the lines doc's three missions, and no bold science word (Dugi's introduction marks none).
func check_missions_doc() -> void:
	var text := FileAccess.get_file_as_string(MISSIONS_PATH)
	var start := text.find("### 8. 이 지키기")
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
	var got_conditions: Array = stages.map(func(s: Dictionary) -> String: return "%s, %s" % [labels.get("acid:" + str(s.conditions.acid), "?"), labels.get("paste:" + str(s.conditions.paste), "?")])
	var got_texts: Array = stages.map(func(s: Dictionary) -> String: return str(s.text))
	var intro := str(_definition().kid.intro)
	var marks := RegEx.create_from_string("\\*\\*([^*]+)\\*\\*").search_all(intro).map(func(m: RegExMatch) -> String: return m.get_string(1))
	var says := " ".join(stages.map(func(s: Dictionary) -> String: return str(s.say)))
	expect.call(start >= 0 and section.contains("**조건 단추**: 컵 — 식초 / 신 음료(주스·탄산), 치약 — 안 바름 / 불소 치약") \
			and rows.map(func(r: Array) -> String: return str(r[1])) == got_conditions and rows.map(func(r: Array) -> String: return str(r[2])) == got_texts \
			and got_conditions == ["식초, 안 바름", "신 음료, 안 바름", "식초, 불소 치약"] and marks.is_empty() and not says.contains("**"),
		"tooth: curie-missions.md 8 has the lines doc's three missions and the conditions 식초·안 바름, 신 음료·안 바름, 식초·불소 치약; no bold science word",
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
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/experiments/tooth.json"))
	Locale.lang = "en"
	var english: Dictionary = Locale.words("experiments/tooth.json")
	var en: Dictionary = Locale.overlay(raw, english)
	var en_words := _word_keys().map(func(k: String) -> String: return Locale.t("tooth." + k))
	Locale.lang = "ko"
	if english.is_empty() or en.story.get("keeper", "") == "" or en.story.get("clue", "") == "" \
			or en.missions.stages.any(func(s: Dictionary) -> bool: return ["text", "say", "win", "miss", "miss_conditions"].any(func(k: String) -> bool: return str(s.get(k, "")) == "")) \
			or en_words.any(func(w: String) -> bool: return w == "" or w.begins_with("tooth.")) or not ExperimentRegistry.validate(en).is_empty():
		problems.append("English lines missing or invalid: %s" % str(ExperimentRegistry.validate(en)))
	expect.call(problems.is_empty(), "tooth: Puppy's lines short (<= %d) with no science words, digits or symbols; English has every line" % LINE_MAX, "; ".join(problems))


static func _word_keys() -> Array:
	return ["shell.ready", "shell.soaking", "shell.soft", "shell.firm", "cup.vinegar", "cup.drink", "paste.none", "paste.fluoride"]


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
	walk.call(walk, ID, JSON.parse_string(FileAccess.get_file_as_string("res://content/locale/ko/experiments/tooth.json")))
	for key: String in _word_keys():
		walk.call(walk, key, Locale.t("tooth." + key))
	expect.call(found.is_empty(), "tooth: every Korean line is 반말 (no 요 / 세요 / 니다)", "; ".join(found))


# --- the model ------------------------------------------------------------------------------------

## The guardian's note (ko tooth.json note.learn) quotes the same pH values the model keeps as constants.
func check_note_ph() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/locale/ko/experiments/tooth.json"))
	var learn := str(raw["note"]["learn"]) if raw is Dictionary and raw.has("note") else ""
	var ok := learn.contains("pH %s쯤" % ToothModel.VINEGAR_PH) and learn.contains("pH 2.5~3.5쯤") \
		and absf(ToothModel.DRINK_PH - 3.0) < 0.001 and learn.contains("pH %s쯤" % ToothModel.CRITICAL_PH)
	expect.call(ok, "tooth note: the guardian's note quotes the pH constants (vinegar 2.4, drinks 2.5~3.5 around DRINK_PH 3.0, enamel 5.5)", "")


## The same placing stepped the same way gives the same state; reset keeps the cup and the toothpaste
## and puts the shell back on the table with the clock at the first morning.
func check_model() -> void:
	var problems := []
	var runs := []
	for k in 2:
		var m := _model(ToothModel.VINEGAR, false)
		m.place_in()
		var seen := []
		for i in 400:
			m.step(STEP)
			if i == 100:
				m.lift()
				m.place_in()
			if i % 25 == 0:
				seen.append([m.status(), m.soft, m.clock.days])
		runs.append(seen)
	if runs[0] != runs[1]:
		problems.append("two runs differ")
	var m := _model(ToothModel.VINEGAR, false)
	if m.status() != "ready" or m.animating() or m.soft != 0.0:
		problems.append("before the shell is put in: %s" % m.status())
	m.place_in()
	m.step(STEP)
	if m.status() != "soaking" or not m.animating() or m.soft <= 0.0 or m.fizz() < 0.99:
		problems.append("in the cup: %s, %.3f, fizz %.2f" % [m.status(), m.soft, m.fizz()])
	_run_out(m)
	if m.status() != "soft" or m.soft != 1.0 or m.fizz() != 0.0:
		problems.append("run out: %s, %.4f, fizz %.2f" % [m.status(), m.soft, m.fizz()])
	m.set_paste(true)
	m.set_acid(ToothModel.DRINK)
	m.reset()
	if m.in_cup() or m.status() != "ready" or not m.has_paste() or m.acid() != ToothModel.DRINK or m.clock.days != 0.0 or m.soft != 0.0:
		problems.append("reset lost the cup or the toothpaste or kept the run")
	m.place_out()
	if m.clock.running:
		problems.append("the time runs on the table")
	expect.call(problems.is_empty(), "tooth model: deterministic, ready until the shell is in the cup, soaking in it, soft at the end; reset keeps the cup and the toothpaste and puts the shell back; no time on the table",
		"; ".join(problems))


## Textbook values: vinegar (pH about 2.4) softens a shell in about a day, a sour drink (pH about
## 2.5-3.5) is weaker and takes about two days, fluoride toothpaste holds the same day back to a tenth
## (the shell is still firm); a day is eight play seconds and one moon stamp, the drink's two days two.
func check_textbook() -> void:
	var problems := []
	var vinegar := _model(ToothModel.VINEGAR, false)
	vinegar.place_in()
	var seconds := _run_out(vinegar)
	if absf(vinegar.clock.days - 1.0) > 0.01 or vinegar.status() != "soft" or vinegar.clock.nights() != 1 or absf(seconds - ToothModel.DAY_S) > 0.05:
		problems.append("vinegar: %.3f days, %s, %d nights, %.2f s" % [vinegar.clock.days, vinegar.status(), vinegar.clock.nights(), seconds])
	var drink := _model(ToothModel.DRINK, false)
	drink.place_in()
	_run_out(drink)
	if absf(drink.clock.days - 2.0) > 0.01 or drink.status() != "soft" or drink.clock.nights() != 2:
		problems.append("drink: %.3f days, %s, %d nights" % [drink.clock.days, drink.status(), drink.clock.nights()])
	var half := _model(ToothModel.DRINK, false)
	half.place_in()
	for i in int(round(ToothModel.DAY_S / STEP)):
		half.step(STEP)
	if absf(half.soft - 0.5) > 0.01 or ToothModel.SOFT_DAYS_DRINK <= ToothModel.SOFT_DAYS_VINEGAR:
		problems.append("the drink after a day is %.3f soft (the weaker acid is slower)" % half.soft)
	var fluoride := _model(ToothModel.VINEGAR, true)
	fluoride.place_in()
	_run_out(fluoride)
	if fluoride.status() != "firm" or absf(fluoride.soft - ToothModel.FLUORIDE_LEFT) > 1e-3 or absf(fluoride.clock.days - 1.0) > 0.01:
		problems.append("fluoride in vinegar: %s, %.3f soft, %.3f days" % [fluoride.status(), fluoride.soft, fluoride.clock.days])
	var both := _model(ToothModel.DRINK, true)
	both.place_in()
	_run_out(both)
	if both.status() != "firm":
		problems.append("fluoride in the drink: %s" % both.status())
	if fluoride.fizz() != 0.0 or _fizz_during(true) >= _fizz_during(false) * 0.5 or _fizz_during(false) <= 0.0:
		problems.append("fizz: with fluoride %.2f, without %.2f" % [_fizz_during(true), _fizz_during(false)])
	var drink_fizz := _model(ToothModel.DRINK, false)
	drink_fizz.place_in()
	drink_fizz.step(STEP)
	if drink_fizz.fizz() >= _fizz_during(false):
		problems.append("the weaker acid bubbles as hard as vinegar")
	expect.call(problems.is_empty(), "tooth textbook: vinegar softens the shell in a day (one moon stamp, %.0f play seconds), the weaker sour drink in two (two stamps), fluoride toothpaste holds the same day back to a tenth (still firm); fluoride and the weaker drink bubble less; a day eight play seconds" % ToothModel.DAY_S,
		"; ".join(problems))


static func _fizz_during(paste: bool) -> float:
	var m := _model(ToothModel.VINEGAR, paste)
	m.place_in()
	m.step(STEP)
	return m.fizz()


## The lock: free before the time runs, locked while it runs and while the shell is held in the middle
## of it, free once the result is in and after a reset.
func check_lock() -> void:
	var problems := []
	var m := _model(ToothModel.VINEGAR, false)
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
	if m.clock.locks_conditions() or m.status() != "soft":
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
	expect.call(problems.is_empty(), "tooth lock: the conditions locked while the time runs (also while the shell is held in the middle), free once the result is in and after 다시",
		"; ".join(problems))


# --- the judging ----------------------------------------------------------------------------------

func check_judging() -> void:
	var definition := _definition()
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var problems := []
	var model := lab.model as ToothModel
	# [stage, cup, toothpaste, play seconds (-1: run out), hit, missed]
	var cases := [
		[0, "vinegar", "none", -1.0, true, false], [0, "vinegar", "fluoride", -1.0, false, true],
		[0, "vinegar", "none", 0.5, false, false], [0, "vinegar", "none", 3.0, false, true],
		[0, "drink", "none", -1.0, false, false],
		[1, "drink", "none", -1.0, true, false], [1, "drink", "none", 2.0, false, false],
		[1, "drink", "none", 6.0, false, true], [1, "drink", "fluoride", -1.0, false, true],
		[1, "vinegar", "none", -1.0, false, false],
		[2, "vinegar", "fluoride", -1.0, true, false], [2, "vinegar", "fluoride", 3.0, false, false],
		[2, "vinegar", "none", -1.0, false, true], [2, "drink", "fluoride", -1.0, false, false],
	]
	for case: Array in cases:
		var stage := int(case[0])
		lab.set_game_stage(stage, stage, false)
		lab.set_control(ToothLab.ACID_CONTROL, case[1])
		lab.set_control(ToothLab.PASTE_CONTROL, case[2])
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
	lab.set_control(ToothLab.ACID_CONTROL, "vinegar")
	lab.set_control(ToothLab.PASTE_CONTROL, "none")
	lab.reset_run()
	model.place_in()
	_run_out(model)
	lab.manipulation_started(ToothLab.SHELL_ID)
	if lab.settled():
		problems.append("settled while the finger holds the shell")
	lab.manipulation_placed(ToothLab.SHELL_ID, Transform3D(Basis(), ToothProps.shell_point(true)))
	if not lab.settled() or MissionRound.judge(definition, 0, lab.status(), lab, lab.observations()) != 1:
		problems.append("not judged after the let-go (%s)" % lab.status())
	expect.call(problems.is_empty(), "tooth judging: soft in vinegar / soft in the drink / firm with fluoride in vinegar; fluoride, the wrong cup and the watching day (after %.1f days) say Puppy's lines; not while it soaks; not while the finger holds the shell" % ToothModel.HINT_DAYS,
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


## The shell's finger drags the shell from `from` to `to` (world) and lets go.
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
	var lab: ToothLab = h.lab
	var m: Manipulator = h.m
	var model := lab.model as ToothModel
	var props: ToothProps = lab.props
	var problems := []
	var guide := m.guide()
	if guide.get("kind", "") != "drag" or guide.get("id", "") != ToothLab.SHELL_ID or (guide.get("to", Vector3.ZERO) as Vector3).x >= (guide.get("from", Vector3.ZERO) as Vector3).x:
		problems.append("hand guide %s" % str(guide))
	if not props.shown_ring or props.shown_in_cup:
		problems.append("at the start: ring %s, in the cup %s" % [props.shown_ring, props.shown_in_cup])
	var start := ToothProps.shell_point(false)
	var up := Vector3.UP * ToothProps.KNOB_UP
	# Let go short of the cup: back on the table, no time.
	await _drag(h, start, KitchenSet.table_point(0.4, ToothProps.SHELL_Z) + up)
	if model.in_cup() or model.clock.started or props.shell.position.distance_to(ToothProps.shell_point(false)) > 1e-3:
		problems.append("let go short: in the cup %s, started %s, the shell at %s" % [model.in_cup(), model.clock.started, str(props.shell.position)])
	# Over the cup: it drops in, the time runs, the bubbles rise.
	await _drag(h, start, ToothProps.shell_point(true))
	if not model.in_cup() or not model.clock.running or not props.sign.lamp.visible or props.shown_ring:
		problems.append("over the cup: in %s, running %s, ring %s" % [model.in_cup(), model.clock.running, props.shown_ring])
	var frames := 0
	while props.shell.position.distance_to(ToothProps.shell_point(true)) > 1e-3 and frames < 60:
		await tree.process_frame
		frames += 1
	if props.shell.position.distance_to(ToothProps.shell_point(true)) > 1e-3 or not props.bubbles.visible:
		problems.append("the shell did not settle in the cup (%s), bubbles %s" % [str(props.shell.position), props.bubbles.visible])
	if lab.knobs[ToothLab.SHELL_ID].global_position.distance_to(ToothProps.shell_point(true)) > 1e-3:
		problems.append("the knob is not on the shell in the cup")
	# Picked up in the cup in the middle of the run: the time stops; let go short of the cup it goes back in.
	await tree.physics_frame
	var view: View3D = h.view
	var per_unit: Vector2 = h.per_unit
	var inside := ToothProps.shell_point(true)
	m.handle_pointer("press", view.rig.unproject_position(inside) / per_unit)
	await tree.process_frame
	var held_days := model.clock.days
	for i in 10:
		await tree.physics_frame
	if lab.holding != ToothLab.SHELL_ID or model.clock.running or model.clock.days != held_days or not model.clock.locks_conditions():
		problems.append("held in the cup: holding '%s', running %s" % [lab.holding, model.clock.running])
	var away := KitchenSet.table_point(1.0, ToothProps.SHELL_Z) + up
	for k in range(1, 7):
		m.handle_pointer("move", view.rig.unproject_position(inside.lerp(away, k / 6.0)) / per_unit)
		await tree.process_frame
	m.handle_pointer("release", view.rig.unproject_position(away) / per_unit)
	await tree.process_frame
	if not model.in_cup() or not model.clock.running:
		problems.append("let go away from the cup: in the cup %s, running %s" % [model.in_cup(), model.clock.running])
	frames = 0
	while model.clock.running and frames < 700:
		await tree.physics_frame
		frames += 1
	if model.status() != "soft" or props.shown_soft < 0.99 or model.clock.locks_conditions():
		problems.append("after: %s, softness %.2f" % [model.status(), props.shown_soft])
	expect.call(problems.is_empty(), "tooth hand: the shell let go short of the cup goes back; over the cup it drops in (the time runs, the bubbles rise); picked up there the time stops, let go away from the cup it goes back in and the time goes on to soft; the hand guide drags it to the cup",
		"; ".join(problems))
	(h.host as Control).queue_free()
	await tree.process_frame


## A day in vinegar: the scene goes dark at night and morning comes back with one moon stamp; the shell
## has gone soft.
func check_night() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var model := lab.model as ToothModel
	var props: ToothProps = lab.props
	lab.set_game_stage(0, 0, false)
	lab.manipulation_started(ToothLab.SHELL_ID)
	lab.manipulation_placed(ToothLab.SHELL_ID, Transform3D(Basis(), ToothProps.shell_point(true)))
	var darkest := 0.0
	var frames := 0
	while model.clock.running and frames < 1200:
		await tree.physics_frame
		frames += 1
		darkest = maxf(darkest, props.shown_night)
	await tree.process_frame
	var ok := darkest > 0.99 and props.shown_night < 0.01 and props.sign.shown_nights == 1 and not props.sign.lamp.visible \
		and props.shown_soft == 1.0 and model.status() == "soft" and props.shell_soft.visible and not props.shell_hard.visible
	expect.call(ok, "tooth night: a day in vinegar goes dark at night (stars, the tint), morning comes back with one moon stamp, the shell soft (sagging, pale jelly)",
		"darkest %.2f, now %.2f, %d stamps, softness %.2f, %s after %d frames" % [darkest, props.shown_night, props.sign.shown_nights, props.shown_soft, model.status(), frames])
	lab.queue_free()
	await tree.process_frame


## What the cup and the shell look like: the liquid per cup, the bubbles and foam while the acid works
## (none before, none once soft, fewer with fluoride or in the weaker drink), the sag, the coat and the
## open tube with its paste ribbon under the fluoride button.
func check_look() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var props: ToothProps = lab.props
	var model := lab.model as ToothModel
	var problems := []
	lab.reset_run()
	if not props.liquid_vinegar.visible or props.liquid_drink.visible or props.bubbles.visible or props.shell_coat.visible or props.shown_paste or not props.cap.visible or props.shell.scale.y != 1.0:
		problems.append("the start: vinegar %s, bubbles %s, coat %s" % [props.liquid_vinegar.visible, props.bubbles.visible, props.shell_coat.visible])
	lab.set_control(ToothLab.ACID_CONTROL, "drink")
	if not props.liquid_drink.visible or props.liquid_vinegar.visible:
		problems.append("the drink's colour is not shown")
	lab.set_control(ToothLab.ACID_CONTROL, "vinegar")
	lab.set_control(ToothLab.PASTE_CONTROL, "fluoride")
	if not props.shell_coat.visible or not props.paste.visible or props.cap.visible:
		problems.append("fluoride: coat %s, paste ribbon %s, cap %s" % [props.shell_coat.visible, props.paste.visible, props.cap.visible])
	lab.set_control(ToothLab.PASTE_CONTROL, "none")
	lab.manipulation_started(ToothLab.SHELL_ID)
	lab.manipulation_placed(ToothLab.SHELL_ID, Transform3D(Basis(), ToothProps.shell_point(true)))
	for i in 30:
		await tree.physics_frame
	var plain_bubbles := props.bubbles.multimesh.visible_instance_count
	if plain_bubbles < ToothProps.BUBBLES - 1 or not props.foam.visible or props.shown_soft <= 0.0 or props.shell.scale.y >= 1.0 or props.shell.scale.x <= 1.0:
		problems.append("soaking: %d bubbles, foam %s, softness %.3f, scale %s" % [plain_bubbles, props.foam.visible, props.shown_soft, str(props.shell.scale)])
	var frames := 0
	while model.clock.running and frames < 700:
		await tree.physics_frame
		frames += 1
	if props.bubbles.visible or props.foam.visible or props.shell.scale.y > 1.0 - ToothProps.SAG.y + 1e-3:
		problems.append("soft: bubbles %s, foam %s, scale %s" % [props.bubbles.visible, props.foam.visible, str(props.shell.scale)])
	lab.set_control(ToothLab.PASTE_CONTROL, "fluoride")
	lab.manipulation_started(ToothLab.SHELL_ID)
	lab.manipulation_placed(ToothLab.SHELL_ID, Transform3D(Basis(), ToothProps.shell_point(true)))
	for i in 30:
		await tree.physics_frame
	if props.bubbles.multimesh.visible_instance_count > ceili(ToothModel.FLUORIDE_LEFT * ToothProps.BUBBLES) or not props.shell_coat.visible:
		problems.append("with fluoride: %d bubbles, coat %s" % [props.bubbles.multimesh.visible_instance_count, props.shell_coat.visible])
	expect.call(problems.is_empty(), "tooth look: the cup's liquid follows the button, the open tube and its ribbon and the shell's white coat follow the fluoride button, bubbles and foam while the acid works (a tenth as many under fluoride), none once soft; the soft shell sags",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## Plays `lab` for `seconds` by hand (its physics step and its frame, one fixed step at a time) and returns what the
## shell and the bubbles showed after each step: [shell tint, coat tint, bubbles' strength, biggest bubble, biggest
## foam, shell scale y].
static func _trace(lab: ToothLab, seconds: float) -> Array:
	var props: ToothProps = lab.props
	var out := []
	for k in int(round(seconds / STEP)):
		lab._physics_process(STEP)
		lab._process(STEP)
		out.append([props.shown_shell_tint, props.shown_coat_tint, props.shown_strength, props.shown_bubble_size, props.shown_foam_size, props.shell.scale.y])
	return out


## The biggest frame to frame step of column `col` of a trace (the value `of` takes of each row) and whether it never rose
## (`falling`) or never fell (not falling) by more than a rounding error.
static func _steps(trace: Array, of: Callable) -> Dictionary:
	var biggest := 0.0
	var up := 0.0
	var down := 0.0
	for i in range(1, trace.size()):
		var d: float = of.call(trace[i]) - of.call(trace[i - 1])
		biggest = maxf(biggest, absf(d))
		up = maxf(up, d)
		down = maxf(down, -d)
	return {"step": biggest, "up": up, "down": down}


## Nothing changes in one frame: dropped into vinegar the shell turns from cream to pale yellow jelly and sags with the softness
## (the tint a little every frame, never back), the bubbles and the foam die down a bubble at a time (the last one shrinking
## away) from the first bubble to none, with no frame's jump above a limit; under fluoride the coat wears from white to a dull
## blue grey the same way while the shell stays firm.
func check_smooth() -> void:
	var problems := []
	for fluoride in [false, true]:
		var lab := _lab()
		tree.root.add_child(lab)
		await tree.process_frame
		var props: ToothProps = lab.props
		lab.reset_run()
		lab.set_control(ToothLab.PASTE_CONTROL, "fluoride" if fluoride else "none")
		lab.manipulation_started(ToothLab.SHELL_ID)
		lab.manipulation_placed(ToothLab.SHELL_ID, Transform3D(Basis(), ToothProps.shell_point(true)))
		var trace := _trace(lab, ToothModel.DAY_S + 1.0)
		var tag := "fluoride" if fluoride else "plain"
		var blue := _steps(trace, func(r: Array) -> float: return (r[0] as Color).b)
		var coat := _steps(trace, func(r: Array) -> float: return (r[1] as Color).r)
		var strength := _steps(trace, func(r: Array) -> float: return r[2])
		var settled := trace.slice(int(0.6 / STEP))   # (after the bubbles swelled as the shell dropped in)
		var bubble := _steps(settled, func(r: Array) -> float: return r[3])
		var foam := _steps(settled, func(r: Array) -> float: return r[4])
		var sag := _steps(trace, func(r: Array) -> float: return r[5])
		var last: Array = trace[trace.size() - 1]
		if blue.step > 0.004 or blue.up > 1e-6 or coat.step > 0.012 or coat.up > 1e-6:
			problems.append("%s: the tint jumps or turns back (shell %.4f, coat %.4f a frame)" % [tag, blue.step, coat.step])
		if strength.step > 0.04 or bubble.step > 0.004 or foam.step > 0.004 or sag.step > 0.004:
			problems.append("%s: a frame's jump in the bubbles (strength %.3f, bubble %.4f, foam %.4f) or the sag (%.4f)" % [tag, strength.step, bubble.step, foam.step, sag.step])
		if not fluoride:
			var first: Array = trace[int(0.5 / STEP)]
			if (last[0] as Color).b > 1.0 - 0.4 or (first[0] as Color).b < 0.9 or (last[3] as float) > 0.0 or (last[4] as float) > 0.0 or (last[2] as float) > 0.0:
				problems.append("plain: shell blue %.2f after half a second, %.2f at the end; the bubbles %.3f / foam %.3f / strength %.3f left" % [(first[0] as Color).b, (last[0] as Color).b, last[3], last[4], last[2]])
			# The bubbles die down for the whole day, not in its last moments: well fed half way, thin at the end.
			var half: Array = trace[int(ToothModel.DAY_S * 0.5 / STEP)]
			var near_end: Array = trace[int(ToothModel.DAY_S * 0.9 / STEP)]
			if (half[2] as float) < 0.3 or (half[2] as float) > 0.7 or (near_end[2] as float) > 0.2 or (near_end[2] as float) <= 0.0:
				problems.append("plain: strength %.2f half way and %.2f near the end (a steady die-down)" % [half[2], near_end[2]])
		else:
			if (last[1] as Color).r > 1.0 - 0.3 or (last[0] as Color).b < 0.9:
				problems.append("fluoride: coat red %.2f at the end (it wears a little), shell blue %.2f (it stays cream)" % [(last[1] as Color).r, (last[0] as Color).b])
			if absf((last[5] as float) - 1.0) > ToothProps.SAG.y * ToothModel.FLUORIDE_LEFT + 1e-3:
				problems.append("fluoride: the shell sagged to %.3f" % last[5])
		lab.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "tooth smooth: in vinegar the shell's colour turns from cream to jelly yellow a little every frame and the bubbles and foam die down all day, a bubble at a time, to none (no frame's jump); under fluoride the coat wears from white to dull blue grey while the shell stays firm",
		"; ".join(problems))


# --- the finished round ---------------------------------------------------------------------------

func check_finish() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var props: ToothProps = lab.props
	var model := lab.model as ToothModel
	var problems := []
	lab.set_game_stage(2, 2, false)
	lab.set_control(ToothLab.ACID_CONTROL, "vinegar")
	lab.set_control(ToothLab.PASTE_CONTROL, "fluoride")
	lab.reset_run()
	model.place_in()
	_run_out(model)
	# The round done just now: the result stays through the next reset (more play after the card).
	lab.set_game_stage(-1, 3, true)
	lab.reset_run()
	if lab.status() != "firm" or lab.observations().shell != Locale.t("tooth.shell.firm"):
		problems.append("after the round: %s '%s'" % [lab.status(), lab.observations().shell])
	lab.reset_run()
	if lab.status() != "ready":
		problems.append("다시 after the round: %s" % lab.status())
	# A finished spot opened again shows the held-firm shell in the cup, not the bare start; a condition starts it over.
	lab.set_game_stage(-1, 3, false)
	if lab.status() != "firm" or not model.in_cup() or not props.shell_coat.visible or props.shown_soft > 0.2 or lab.conditions_locked():
		problems.append("a finished spot: %s, in the cup %s, softness %.2f" % [lab.status(), model.in_cup(), props.shown_soft])
	lab.set_control(ToothLab.PASTE_CONTROL, "none")
	if lab.status() != "ready" or model.has_paste() or model.in_cup():
		problems.append("안 바름 after the round: %s" % lab.status())
	lab.set_control(ToothLab.PASTE_CONTROL, "fluoride")
	expect.call(problems.is_empty(), "tooth finish: a finished round shows the shell held firm in the cup (단단히 버텼어) through the card's reset, until 다시 or a condition; the toothpaste condition starts it over",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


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
		if ExperimentRegistry.shown_cards(definition, stage) != ["shell"]:
			problems.append("cards %s on stage %d" % [str(ExperimentRegistry.shown_cards(definition, stage)), stage])
	var model := lab.model as ToothModel
	var seen := {}
	for s: Array in [["vinegar", "none", 0, 0.0], ["vinegar", "none", 0, 0.5], ["vinegar", "none", 0, -1.0], ["drink", "none", 1, -1.0],
			["vinegar", "fluoride", 2, 0.5], ["vinegar", "fluoride", 2, -1.0]]:
		lab.set_game_stage(int(s[2]), int(s[2]), false)
		lab.set_control(ToothLab.ACID_CONTROL, s[0])
		lab.set_control(ToothLab.PASTE_CONTROL, s[1])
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
			if not obs[key] is String or str(obs[key]) == "" or digits.search(str(obs[key])) != null or str(obs[key]).begins_with("tooth."):
				problems.append("%s: %s" % [key, str(obs[key])])
	if seen.size() < 7:
		problems.append("only %d different words" % seen.size())
	lab.set_control(ToothLab.ACID_CONTROL, "vinegar")
	lab.set_control(ToothLab.PASTE_CONTROL, "none")
	expect.call(problems.is_empty(), "tooth: no number on the screen (the observations are words, no units; the card is the shell on every stage)",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the screen's lock ----------------------------------------------------------------------------

## On the real screen: the cup's buttons (stage 1) and both rows (stage 3) dimmed and not taking taps
## while the time runs, a tap on a locked condition changes nothing, the buttons free again once the
## result is in.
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
	var lab: ToothLab = screen.experiment
	var buttons: Array = screen.pick_buttons()
	if buttons.size() != 2 or screen.picks_locked() or buttons.any(func(p: Dictionary) -> bool: return (p.button as Button).disabled):
		problems.append("stage 1 before: %d buttons, locked %s" % [buttons.size(), screen.picks_locked()])
	screen._show_stamps(2)
	await tree.process_frame
	buttons = screen.pick_buttons()
	var controls: Array = buttons.map(func(p: Dictionary) -> String: return str(p.control))
	if buttons.size() != 4 or controls.count("acid") != 2 or controls.count("paste") != 2 or screen.picks_locked():
		problems.append("stage 3 before: %s, locked %s" % [str(controls), screen.picks_locked()])
	lab.manipulation_started(ToothLab.SHELL_ID)
	lab.manipulation_placed(ToothLab.SHELL_ID, Transform3D(Basis(), ToothProps.shell_point(true)))
	await tree.process_frame
	await tree.process_frame
	var row: Control = screen._picks_row
	if not screen.picks_locked() or not buttons.all(func(p: Dictionary) -> bool: return (p.button as Button).disabled) or row == null or row.modulate.a > 0.5:
		problems.append("while the time runs: locked %s, row alpha %.2f" % [screen.picks_locked(), row.modulate.a if row != null else -1.0])
	var resets := lab.reset_count
	var cup_was: Variant = lab.control_value(ToothLab.ACID_CONTROL)
	var paste_was: Variant = lab.control_value(ToothLab.PASTE_CONTROL)
	screen._set_control(ToothLab.ACID_CONTROL, "drink")
	screen._set_control(ToothLab.PASTE_CONTROL, "none")
	if lab.control_value(ToothLab.ACID_CONTROL) != cup_was or lab.control_value(ToothLab.PASTE_CONTROL) != paste_was or lab.reset_count != resets or not lab.model.clock.running:
		problems.append("a locked tap changed the cup (%s) or the toothpaste (%s) or reset the run" % [str(lab.control_value(ToothLab.ACID_CONTROL)), str(lab.control_value(ToothLab.PASTE_CONTROL))])
	var frames := 0
	while lab.model.clock.running and frames < 700:
		await tree.physics_frame
		frames += 1
	await tree.process_frame
	if screen.picks_locked() or buttons.any(func(p: Dictionary) -> bool: return (p.button as Button).disabled) or (row != null and row.modulate.a < 0.99):
		problems.append("after the result: still locked")
	expect.call(problems.is_empty(), "tooth screen lock: the cup's buttons (stage 1) and both rows (stage 3) dimmed and not taking taps while the time runs, a tap on a locked condition changes nothing, free again once the result is in",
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
		var props: ToothProps = lab.props
		var game: ToothGame = lab.game
		props.cat.advance(0.0)
		var b := props.cat.bounds()
		inside.call(at.call(b.position + Vector3(b.size.x * 0.5, b.size.y, b.size.z * 0.5)), "the cat's head")
		inside.call(at.call(props.cup.global_position + Vector3.UP * ToothProps.CUP_HEIGHT), "the cup's rim")
		inside.call(at.call(props.cup.global_position), "the cup's foot")
		inside.call(at.call(ToothProps.shell_point(false)), "the shell on the table")
		inside.call(at.call(ToothProps.shell_point(true)), "the shell in the cup")
		inside.call(at.call(ToothProps.carried_point(ToothProps.CUP_X) + Vector3.UP * ToothProps.SHELL_R.y), "the shell carried over the cup")
		for end: float in [-0.5, 0.5]:
			inside.call(at.call(props.tube.global_position + Vector3(end * ToothProps.TUBE_LENGTH, 0.0, 0.0)), "the tube")
		inside.call(at.call(props.tube.global_position + props.paste.position + Vector3(0.3, 0.1, 0.2)), "the paste ribbon")
		inside.call(at.call(game.rest_point() + Vector3.UP * 0.4), "the egg's top")
		inside.call(at.call(ToothGame.EGG_AT + ToothGame.LID_BESIDE + Vector3(0.3, 0.3, 0.0)), "the opened lid")
		for dx: float in [-0.5, 0.5]:
			inside.call(at.call(ToothProps.SIGN_AT + Vector3(dx * (TimeSign.BAR.x + 0.8), 0.0, 0.0)), "the time sign")
		props.sign.show_time(0.5, 3, true)
		inside.call(at.call(props.sign.global_position + props.sign.lamp.position), "the sign's lamp")
		inside.call(at.call(props.sign.global_position + props.sign.stamps.position), "the moon stamps")
		host.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "tooth in view: the cup, the shell (on the table, in the cup, carried over the cup), the tube and its paste, the egg (closed and its lid opened), the bread cat's head and the time sign (its lamp and stamps) between the top band and the bottom %.0f%% (phone, desktop and tablet)" % ((1.0 - BOTTOM_FREE) * 100.0),
		"; ".join(problems.slice(0, 6)))


## The ring (the place to let the shell go) lies wholly on the table's top: in the world every point of
## its outline inside the top's rectangle, and on the phone, the desktop and the tablet inside the
## top's four corners as drawn; a let-go is caught just inside the ring, not just outside it.
func check_ring_on_table() -> void:
	var problems := []
	var half := KitchenSet.TABLE_SIZE * 0.5
	var lo := Vector2(KitchenSet.TABLE_AT.x - half.x, KitchenSet.TABLE_AT.z - half.z)
	var hi := Vector2(KitchenSet.TABLE_AT.x + half.x, KitchenSet.TABLE_AT.z + half.z)
	var ring := KitchenSet.table_point(ToothProps.CUP_X, ToothProps.CUP_Z)
	for p: Vector3 in ToothProps.ring_outline(ring):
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
		for p: Vector3 in ToothProps.ring_outline(ring):
			if not Geometry2D.is_point_in_polygon(at.call(p), top):
				problems.append("%s: the ring drawn past the table's top" % str(size))
				break
		host.queue_free()
		await tree.process_frame
	var x: float = ring.x
	if not ToothProps.in_cup_at(x + ToothProps.RING_R * 0.95) or not ToothProps.in_cup_at(x - ToothProps.RING_R * 0.95) \
			or ToothProps.in_cup_at(x + ToothProps.RING_R * 1.1) or ToothProps.in_cup_at(x - ToothProps.RING_R * 1.1):
		problems.append("the ring does not catch what it shows")
	expect.call(problems.is_empty(), "tooth ring: the ring round the cup lies wholly on the table's top (the world and as drawn on the phone, the desktop and the tablet); a let-go is caught just inside it, not just outside",
		"; ".join(problems.slice(0, 6)))


## The ring stays clear of the cast as drawn on the phone, the desktop and the tablet: its screen rectangle
## overlaps neither Puppy (his flag's pole and cloth included), nor 야옹이, nor Dugi.
func check_ring_clear_of_cast() -> void:
	var problems := []
	var ring := KitchenSet.table_point(ToothProps.CUP_X, ToothProps.CUP_Z)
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
		var rect: Rect2 = rect_of.call(Array(ToothProps.ring_outline(ring)))
		for who: String in people:
			var other: Rect2 = box_rect.call(people[who])
			if rect.intersects(other):
				problems.append("%s: the ring %s under %s %s" % [str(size), str(rect), who, str(other)])
		host.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "tooth ring clear of the cast: not under Puppy (his flag's pole and cloth), 야옹이 or Dugi on the phone, the desktop and the tablet",
		"; ".join(problems.slice(0, 4)))


# --- the spot, the pictures, the opening, the piece ------------------------------------------------

func check_spot() -> void:
	var curie := Island.by_id("curie")
	var problems := []
	if str(curie.order[7]) != ID or ExperimentRegistry.find(ID).is_empty():
		problems.append("tooth is not curie's eighth spot as an experiment")
	var own := ArtKit.builder()
	MapLandmarks.add(own, ID, Transform3D())
	var other := ArtKit.builder()
	MapLandmarks.add(other, "no-such-spot", Transform3D())
	if own.vertex_count() <= other.vertex_count():
		problems.append("the map shows the unknown spot's ball on a post")
	expect.call(problems.is_empty(), "tooth: the curie island's eighth spot is an experiment with its own map landmark (the glass with the shell, the toothpaste tube, the shop sign)", "; ".join(problems))


func check_pictures() -> void:
	var canvas := Control.new()
	canvas.size = Vector2(190.0, 100.0)
	tree.root.add_child(canvas)
	var drawn := []
	var kinds := [["predict", "tooth_soft"], ["predict", "tooth_hard"], ["pick", "tooth_vinegar"], ["pick", "tooth_drink"], ["pick", "tooth_bare"], ["pick", "tooth_paste"]]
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
		"tooth pictures: the question's shell in vinegar (soft with bubbles / firm), the cup buttons (vinegar / sour drink) and the toothpaste buttons (bare / coated) are listed and draw", str(drawn))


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
	expect.call(told == [["yaongi", "worried", ""], ["cat", "worried", ""], ["puppy", "thinking", ""], ["dugi", "explain", ""]] and round.phase() == MissionRound.Phase.ASKING,
		"tooth opening: first visit 야옹이 (worried), the bread cat (worried), Puppy's clue, Dugi (no picture card), then the question", str(told))


## The piece: hidden in the egg from the start (a lamp a stamp, the egg wobbling); the last stamp cracks
## the egg open (its lid hops off) and the piece jumps out and down in front of the bread cat; a finished
## spot has no piece.
func check_piece() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var game: ToothGame = lab.game
	var problems := []
	await tree.process_frame
	if game.piece_state != "held" or not game.piece.visible or game.piece.global_position.distance_to(game.rest_point()) > 1e-3 or game.lid.position.y < ToothGame.lid_base() - 1e-3:
		problems.append("not in the closed egg at the start")
	game.show_stage(1, 1, true)
	for i in 50:
		await tree.process_frame
	game.show_stage(2, 2, true)
	if game._lamps_lit != 2 or game.lid.rotation.z != 0.0:
		problems.append("lamps %d after two stamps, lid turned %.2f" % [game._lamps_lit, game.lid.rotation.z])
	game.show_stage(-1, 3, true)
	var frames := 0
	while game.piece_state != "out" and frames < 600:
		await tree.process_frame
		frames += 1
	if game.piece_state != "out" or game.piece.global_position.distance_to(lab.props.cat.global_position) > 2.2 or absf(game.lid.rotation.z - ToothGame.LID_TURN) > 1e-3:
		problems.append("after the last stamp: %s at %s, lid turned %.2f" % [game.piece_state, str(game.piece.global_position), game.lid.rotation.z])
	if not game.take_piece() is Vector3:
		problems.append("not taken")
	game.show_stage(-1, 3, false)
	if game.piece_state != "taken":
		problems.append("a finished spot keeps a piece (%s)" % game.piece_state)
	expect.call(problems.is_empty(), "tooth piece: hidden in the egg from the start (a lamp a stamp), the egg cracks open at the last stamp (the lid hops off) and the piece jumps down in front of the bread cat",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame
