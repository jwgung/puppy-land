## 산과 염기 (#162, 2026-12-01; Curie Island's seventh spot; 2026-12-06 산 / 염기 and one thing a child knows per stage):
## - the data: a valid definition of the curie island; the dropper is the ink spot's (a hold object shown as a tap), the
##   condition buttons are two nameless bottles in every stage (vinegar and soapy water, the child picks), code-drawn question
##   and button pictures; no lemon or baking soda anywhere in the spot and no '신 것' / '미끈한 것'; its Korean lines are
##   docs/islands/curie-lines.md 7 word for word (야옹이's two, Puppy's clue, Dugi's introduction with its bold pair 산 and
##   염기 and his "(주의) " warning, the question, the riddle, every stage's lines) with the doc's faces; the conditions are
##   curie-missions.md 7's; Puppy's result lines short with no science words, digits or symbols; 반말; English has every line;
## - the model against the textbook: the pH of vinegar and soapy water, the colours' bands, soapy water neutralising the red
##   water's acid (purple at the fourth drop, green past it), deterministic;
## - the judging (MissionRound on the real lab): each stage's hit and misses, the wrong thing's line, too much soapy water
##   going green and 다시 (reset) bringing the red water back; a press on the dropper through the shell's Manipulator is a drop;
## - the bread cat squeezes the bulb, the picked bottle stands raised and its colour is the dropper's, the water's colour and
##   the drop's own colour in the cloud (every drop shows, the first one into the red water too);
## - the cups: a fresh one for stages 1 and 2 and the red one for stage 3, a cleared stage's cup on show until the next press;
##   the real screen: both buttons every stage, picked by the child, the hand guide on the dropper; no number on the screen; what
##   matters in view (phone, desktop, tablet);
## - the spot (curie's seventh, its own map landmark), the opening and the piece.
extends RefCounted

const ID := "cabbage"
const LINES_PATH := "res://../../docs/islands/curie-lines.md"
const MISSIONS_PATH := "res://../../docs/islands/curie-missions.md"
const VIEW_3D := "res://scripts/shell/view_3d.gd"
const VIEW_SIZE := Vector2(1152, 720)
const PHONE := Vector2(1560, 720)
const TABLET := Vector2(1152, 720)
const DESKTOP := Vector2(1280, 720)
const EDGE := 0.03
const BOTTOM_FREE := 0.8
const TOP_FREE := 0.38
const LEFT_BAND := 680.0
const LINE_MAX := 24
const GLASS_MIN := 0.148
const PAW_GAP := 0.02
const STRETCH_MAX := 1.05
const STEP := 1.0 / 60.0
const WARNING := "(주의) "
const UI_THEME := "res://scripts/app/ui_theme.gd"
const EXPERIMENT_SCREEN := "res://scripts/shell/experiment_screen.gd"
## Words that left the spot on 2026-12-06 (the user: '신 것' / '미끈한 것' unclear; lemon and baking soda not things a child
## knows here, baking soda first comes at the ninth spot).
const GONE_KO := ["미끈", "신 것", "신 걸", "레몬", "베이킹소다", "소다"]
const GONE_EN := ["slippery", "lemon", "baking soda", "soda"]

var tree: SceneTree
var expect: Callable


func _init(scene_tree: SceneTree, expect_fn: Callable) -> void:
	tree = scene_tree
	expect = expect_fn


func run() -> void:
	var lang := Locale.lang
	if lang != "ko":
		Locale.set_language("ko")
	check_data()
	check_doc_lines()
	check_missions_doc()
	check_one_thing()
	check_result_lines()
	check_banmal()
	check_model()
	check_textbook()
	await check_judging()
	await check_hold()
	await check_cat_press()
	await check_picks()
	await check_cups()
	await check_screen()
	await check_look()
	await check_no_numbers()
	await check_in_view()
	check_spot()
	await check_pictures()
	check_opening()
	await check_piece()
	if Locale.lang != lang:
		Locale.set_language(lang)


func _definition() -> Dictionary:
	return ExperimentRegistry.find(ID)


func _lab() -> CabbageLab:
	var lab := CabbageLab.new()
	lab.definition = ExperimentDefinition.new(_definition())
	return lab


static func _run(model: CabbageModel, seconds: float) -> void:
	for k in int(round(seconds / STEP)):
		model.step(STEP)


## `count` presses of the picked thing on `lab`, each let go and let settle.
static func _press(lab: CabbageLab, count: int) -> void:
	for i in count:
		lab.hold_started(CabbageLab.KNOB_ID)
		lab.hold_ended(CabbageLab.KNOB_ID)
		_run(lab.model as CabbageModel, CabbageModel.MIX_S + 0.2)


# --- the data -------------------------------------------------------------------------------------

func check_data() -> void:
	var definition := _definition()
	var problems := []
	if definition.is_empty():
		expect.call(false, "cabbage: the definition loads", "not found")
		return
	problems.append_array(ExperimentRegistry.validate(definition))
	var island := ExperimentRegistry.island_labs("curie").map(func(d: Dictionary) -> String: return str(d.id))
	if not ID in island or ExperimentRegistry.island_of(ID) != "curie":
		problems.append("curie's labs %s" % str(island))
	if ExperimentRegistry.load_all().any(func(d: Dictionary) -> bool: return d.id == ID):
		problems.append("listed with the first island's labs")
	var objects: Array = definition.manipulation.objects
	if objects.size() != 1 or objects[0].id != CabbageLab.KNOB_ID or not objects[0].get("hold", false) or objects[0].get("guide", "") != "tap":
		problems.append("the dropper is not a hold object shown as a tap: %s" % str(objects))
	for choice: Dictionary in definition.predict.choices:
		if not choice.picture in PredictPictures.KINDS:
			problems.append("question picture %s" % choice.picture)
	var picks: Array = definition.kid.picks.substance
	if picks.map(func(p: Dictionary) -> String: return str(p.value)) != CabbageModel.IDS \
			or picks.any(func(p: Dictionary) -> bool: return not p.picture in PickPictures.KINDS):
		problems.append("the thing buttons %s" % str(picks))
	if PieceArt.of_experiment(ID) != PieceArt.of_island("curie"):
		problems.append("its piece is %s, not the curie island's" % PieceArt.of_experiment(ID))
	expect.call(problems.is_empty(), "cabbage: a valid definition, the curie island's seventh lab (index.json islands.curie), not the first island's; the dropper is the ink spot's (a pressed tap); code-drawn question and thing pictures; the island's lens piece",
		"; ".join(problems))


## The section "## 7. 산과 염기" of the lines doc: its numbered lines [who, face, text], the question, the riddle and
## the stage table's rows (cells).
func _doc_section() -> Dictionary:
	var text := FileAccess.get_file_as_string(LINES_PATH)
	var start := text.find("## 7. 산과 염기")
	var end := text.find("\n## ", start + 4)
	var out := {"lines": [], "rows": [], "question": {}}
	if start < 0:
		return out
	var said := RegEx.create_from_string("^\\d+\\. (\\S+)\\((\\S+)\\): (.+)$")
	var asked := RegEx.create_from_string("^\\d+\\. 질문\\((\\S+), (\\S+)\\): (.+)$")
	for raw in text.substr(start, end - start).split("\n"):
		var line := raw.strip_edges()
		var q := asked.search(line)
		if q != null:
			out.question = {"who": q.get_string(1), "face": q.get_string(2), "text": q.get_string(3)}
			continue
		var m := said.search(line)
		if m != null:
			out.lines.append([m.get_string(1), m.get_string(2), m.get_string(3)])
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
	if doc.lines.size() != 5 or opening.size() != 5:
		problems.append("%d doc lines, %d opening lines" % [doc.lines.size(), opening.size()])
	else:
		for i in 5:
			var want: Array = doc.lines[i]
			var got: Dictionary = opening[i]
			var text: String = (WARNING if want[1] == "주의" else "") + str(want[2])
			if got.speaker != who.get(want[0], "?") or got.face != faces.get(want[1], "?") or got.text != text:
				problems.append("line %d: %s/%s '%s' (doc %s)" % [i + 1, got.speaker, got.face, got.text, str(want)])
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
	expect.call(problems.is_empty(), "cabbage: the Korean lines are curie-lines.md 7 word for word (야옹이's two, Puppy's clue, Dugi's introduction and his detergent warning with the \"(주의) \" lead the screen adds, the question, the riddle, the three stages with their wrong-thing lines) with its faces",
		"; ".join(problems))


## curie-missions.md 7: the conditions 식초 / 비눗물 / 비눗물, the buttons 식초 / 비눗물, the science words 산 and 염기 (a
## pair: Dugi's introduction marks them, and only it).
func check_missions_doc() -> void:
	var text := FileAccess.get_file_as_string(MISSIONS_PATH)
	var start := text.find("### 7. 산과 염기")
	var section := text.substr(start, text.find("\n### ", start + 4) - start)
	var labels := {}
	for p: Dictionary in _definition().kid.picks.substance:
		labels[p.value] = p.label
	var got: Array = _definition().missions.stages.map(func(s: Dictionary) -> Array: return (s.conditions.substance as Array).map(func(v: String) -> String: return str(labels.get(v, "?"))))
	var intro := str(_definition().kid.intro)
	var marks := RegEx.create_from_string("\\*\\*([^*]+)\\*\\*").search_all(intro).map(func(m: RegExMatch) -> String: return m.get_string(1))
	var bold := []
	var walk := func(walk: Callable, value: Variant) -> void:
		if value is String and str(value).contains("**"):
			bold.append(value)
		elif value is Dictionary:
			for key in value:
				walk.call(walk, value[key])
		elif value is Array:
			for item in value:
				walk.call(walk, item)
	walk.call(walk, JSON.parse_string(FileAccess.get_file_as_string("res://content/locale/ko/experiments/%s.json" % ID)))
	var button_words: Array = labels.values()
	expect.call(start >= 0 and section.contains("**조건 단추**: 식초 / 비눗물") and section.contains("**과학 낱말**: **산**, **염기**") \
			and section.contains("| 1 | 식초 |") and section.contains("| 2 | 비눗물 |") and section.contains("| 3 | 비눗물 |") \
			and button_words == ["식초", "비눗물"] and got == [["식초"], ["비눗물"], ["비눗물"]] \
			and marks == ["산", "염기"] and bold == [intro],
		"cabbage: the stages' conditions are curie-missions.md 7's (식초, 비눗물, 비눗물; the buttons 식초 / 비눗물); the bold science words are the pair 산 and 염기, in Dugi's introduction only",
		"%s / %s, marks %s, bold %s" % [str(button_words), str(got), str(marks), str(bold)])


## One thing a child knows per stage (2026-12-06): the control, the buttons and the model hold vinegar and soapy water
## only; every stage shows both buttons and asks one of them (the child picks); no lemon, baking soda,
## '신 것' or '미끈한 것' in the spot's Korean (its locale file, its ui words, the lines and missions docs' section 7) and
## no lemon, baking soda or "slippery" in its English.
func check_one_thing() -> void:
	var definition := _definition()
	var problems := []
	var options: Array = definition.controls[0].options.map(func(o: Dictionary) -> String: return str(o.id))
	if options != ["vinegar", "soap"] or CabbageModel.IDS != ["vinegar", "soap"] or CabbageModel.DOSES.size() != 2:
		problems.append("the things %s / %s" % [str(options), str(CabbageModel.IDS)])
	if ConditionPicks.one_pick(definition) or ConditionPicks.sets_conditions(definition) or ConditionPicks.auto(definition):
		problems.append("the screen sets the thing for the child (one_pick / auto_conditions)")
	# Two buttons (식초, 비눗물) in every stage, one that fits and one that does not: only the fitting one clears the stage.
	var wants := ["vinegar", "soap", "soap"]
	for i in 3:
		var groups := ConditionPicks.groups(definition, i)
		var shown: Array = groups[0].presets.map(func(p: Dictionary) -> String: return str(p.value)) if groups.size() == 1 else []
		if shown != ["vinegar", "soap"] or not ConditionPicks.auto_values(definition, i).is_empty():
			problems.append("stage %d shows %s, auto sets %s" % [i + 1, str(shown), str(ConditionPicks.auto_values(definition, i))])
		var fits: Array = ["vinegar", "soap"].filter(func(v: String) -> bool: return MissionRound.condition_holds(definition.missions.stages[i].conditions.substance, v))
		if fits != [wants[i]]:
			problems.append("stage %d: the fitting buttons are %s" % [i + 1, str(fits)])
	if not ConditionPicks.validate(definition).is_empty():
		problems.append("validate: %s" % str(ConditionPicks.validate(definition)))
	# A stage where both buttons fit leaves the child nothing to choose: validate says so.
	var two: Dictionary = definition.duplicate(true)
	two.missions.stages[0].conditions.substance = ["vinegar", "soap"]
	if not Array(ConditionPicks.validate(two)).any(func(p: String) -> bool: return p.contains("one that fits and one that does not")):
		problems.append("a stage with two fitting buttons passes")
	# `missions.one_pick` stays a feature of ConditionPicks (unused here now): turned on, a stage shows its one fitting button.
	var single: Dictionary = definition.duplicate(true)
	single.missions["one_pick"] = true
	var only: Array = ConditionPicks.groups(single, 1)[0].presets.map(func(p: Dictionary) -> String: return str(p.value))
	if only != ["soap"] or ConditionPicks.auto_values(single, 0) != {"substance": "vinegar"}:
		problems.append("one_pick turned on shows %s" % str(only))
	var ko := FileAccess.get_file_as_string("res://content/locale/ko/experiments/%s.json" % ID)
	for key in ["added.none", "added.acid", "added.base", "added.both", "pick.vinegar", "pick.soap"]:
		ko += Locale.t("cabbage." + key)
	for path in [LINES_PATH, MISSIONS_PATH]:
		var text := FileAccess.get_file_as_string(path)
		var start := text.find("7. 산과 염기")
		var section := text.substr(start, text.find("\n#", start) - start)
		# (the dated note quotes the user's own words: leave it out)
		ko += "\n".join(Array(section.split("\n")).filter(func(l: String) -> bool: return not l.contains("2026-12-06")))
	var en := FileAccess.get_file_as_string("res://content/locale/en/experiments/%s.json" % ID).to_lower()
	for word: String in GONE_KO:
		if ko.contains(word):
			problems.append("Korean has '%s'" % word)
	for word: String in GONE_EN:
		if en.contains(word):
			problems.append("English has '%s'" % word)
	if "sub_lemon" in PickPictures.KINDS or "sub_soda" in PickPictures.KINDS:
		problems.append("the lemon / soda button pictures are still listed")
	expect.call(problems.is_empty(), "cabbage one thing a stage: vinegar and soapy water only (control, buttons, model); every stage shows both buttons, stage 1 asks 식초, stages 2 and 3 비눗물 (the child picks, exactly one fitting button); no lemon, baking soda, '신 것' or '미끈한 것' in the Korean, no lemon, baking soda or slippery in the English",
		"; ".join(problems))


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
	var told: Array = [Story.clue(definition), Story.map_clue(definition)]
	for line: String in told:
		if science.any(func(w: String) -> bool: return line.contains(w)):
			problems.append("science word in '%s'" % line)
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/experiments/%s.json" % ID))
	Locale.lang = "en"
	var english: Dictionary = Locale.words("experiments/%s.json" % ID)
	var en: Dictionary = Locale.overlay(raw, english)
	Locale.lang = "ko"
	if english.is_empty() or en.story.get("keeper", "") == "" or en.story.get("clue", "") == "" or Story.before(en).size() != 1 or en.kid.intro_more.size() != 1 \
			or en.missions.stages.any(func(s: Dictionary) -> bool: return ["text", "say", "win", "miss", "miss_conditions"].any(func(k: String) -> bool: return str(s.get(k, "")) == "")) \
			or en.kid.picks.substance.any(func(p: Dictionary) -> bool: return str(p.get("label", "")) == "") or not ExperimentRegistry.validate(en).is_empty():
		problems.append("English lines missing or invalid: %s" % str(ExperimentRegistry.validate(en)))
	expect.call(problems.is_empty(), "cabbage: Puppy's lines short (<= %d) with no science words, digits or symbols; English has every line" % LINE_MAX, "; ".join(problems))


## Every Korean text of the spot (its locale file and its ui words) is 반말: no sentence ends in 요 / 세요 / 니다.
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
	walk.call(walk, ID, JSON.parse_string(FileAccess.get_file_as_string("res://content/locale/ko/experiments/%s.json" % ID)))
	for key in ["added.none", "added.acid", "added.base", "added.both", "water.red", "water.pink", "water.purple", "water.blue", "water.green",
			"pick.vinegar", "pick.soap"]:
		walk.call(walk, key, Locale.t("cabbage." + key))
	expect.call(found.is_empty(), "cabbage: every Korean line is 반말 (no 요 / 세요 / 니다)", "; ".join(found))


# --- the model ------------------------------------------------------------------------------------

## The same presses stepped the same way give the same state; a press starts a colour; reset keeps the picked thing and the cup.
func check_model() -> void:
	var problems := []
	var runs := []
	for k in 2:
		var m := CabbageModel.new()
		var seen := []
		m.set_substance(CabbageModel.SOAP)
		for i in 300:
			if i % 100 == 0:
				m.drop()
			m.step(STEP)
			if i % 20 == 0:
				seen.append([m.status(), snappedf(m.ph_shown(), 0.001)])
		runs.append(seen)
	if runs[0] != runs[1]:
		problems.append("two runs differ")
	var m := CabbageModel.new()
	if m.status() != "ready" or m.animating() or m.band() != "purple":
		problems.append("before a press: %s" % m.status())
	m.set_substance(CabbageModel.SOAP)
	m.set_site(CabbageModel.RED)
	m.drop()
	if m.status() != "mixing" or not m.animating():
		problems.append("right after a press: %s" % m.status())
	_run(m, 3.0)
	m.reset()
	if m.status() != "ready" or m.substance() != CabbageModel.SOAP or m.site() != CabbageModel.RED or m.band_of_now() != "red" or m.dropped():
		problems.append("reset: %s, %s" % [m.status(), m.band_of_now()])
	# A press while the colour is still on its way starts from the colour shown, not from a jump.
	var quick := CabbageModel.new()
	quick.set_substance(CabbageModel.SOAP)
	quick.drop()
	_run(quick, 0.5)
	var shown := quick.ph_shown()
	quick.set_substance(CabbageModel.VINEGAR)
	quick.drop()
	if absf(quick.ph_shown() - shown) > 1e-6:
		problems.append("a second press jumped from %.2f to %.2f" % [shown, quick.ph_shown()])
	expect.call(problems.is_empty(), "cabbage model: deterministic; a press starts a colour that settles after %.1f s; reset keeps the picked thing and the cup; a second press starts from the colour shown" % CabbageModel.MIX_S,
		"; ".join(problems))


## Textbook (red cabbage juice, anthocyanin): 5 % vinegar about pH 2.4 undiluted (a drop in a cup 3.4), soapy water about
## 10, pure water 7; red below pH 4.5, purple 5.5 to 7.5, green from 8.2; soapy water (a strong base) neutralises the red
## water's acetic acid (a weak acid) a drop at a time: red, pink, then purple at the fourth drop, past the equivalence point
## green; a drop's own colour (where it lands) is red for vinegar and green for soapy water.
func check_textbook() -> void:
	var problems := []
	var ph := func(acetic: float, soap: float) -> float: return CabbageModel.ph_of(acetic, soap)
	var want := {
		"water": [ph.call(0.0, 0.0), 6.95, 7.05], "vinegar": [ph.call(0.83, 0.0), 3.2, 3.7], "soap": [ph.call(0.0, 0.01), 9.8, 10.2],
		"the red cup": [ph.call(CabbageModel.RED_START_ACETIC, 0.0), 3.5, 4.3],
	}
	for what: String in want:
		var w: Array = want[what]
		if float(w[0]) < float(w[1]) or float(w[0]) > float(w[2]):
			problems.append("%s pH %.2f not in %.1f..%.1f" % [what, float(w[0]), float(w[1]), float(w[2])])
	# The bands.
	var bands := {2.0: "red", 3.4: "red", 4.7: "pink", 5.6: "purple", 7.0: "purple", 7.8: "blue", 8.3: "green", 10.0: "green"}
	for p: float in bands:
		if CabbageModel.band_of(p) != bands[p]:
			problems.append("pH %.1f is %s, not %s" % [p, CabbageModel.band_of(p), bands[p]])
	# Soapy water into the red water: the pH climbs every drop, purple at the fourth, green past it, never beyond soap's own.
	var seen := []
	var phs := []
	for n in 8:
		var p: float = ph.call(CabbageModel.RED_START_ACETIC, CabbageModel.DOSES[CabbageModel.SOAP].soap * n)
		seen.append(CabbageModel.band_of(p))
		phs.append(p)
	var climbs := true
	for n in range(1, phs.size()):
		climbs = climbs and float(phs[n]) > float(phs[n - 1]) + 0.05
	if seen != ["red", "red", "pink", "pink", "purple", "green", "green", "green"] or float(phs.max()) > 10.6 or not climbs:
		problems.append("soapy water into the red water: %s, pH %s" % [str(seen), str(phs.map(func(v: float) -> float: return snappedf(v, 0.01)))])
	if CabbageModel.band_of(CabbageModel.drop_ph(CabbageModel.VINEGAR)) != "red" or CabbageModel.band_of(CabbageModel.drop_ph(CabbageModel.SOAP)) != "green":
		problems.append("a drop's own colour: vinegar %.2f, soap %.2f" % [CabbageModel.drop_ph(CabbageModel.VINEGAR), CabbageModel.drop_ph(CabbageModel.SOAP)])
	# The colours: red, purple and green for the three bands, each clearly its own hue.
	var red := CabbageModel.colour_of(3.4)
	var purple := CabbageModel.colour_of(7.0)
	var green := CabbageModel.colour_of(10.0)
	if not (red.r > 0.7 and red.g < 0.4 and purple.b > purple.g and purple.r > purple.g and green.g > green.r and green.g > green.b - 0.05):
		problems.append("colours %s / %s / %s" % [red.to_html(), purple.to_html(), green.to_html()])
	expect.call(problems.is_empty(), "cabbage textbook: vinegar pH 3.4 in a cup (red below 4.5), soapy water 10 (green from 8.2), pure water 7 (purple from 5.5 to 7.5); soapy water neutralises the red cup's acid a drop at a time, purple at the fourth, green past it (%s); a drop's own colour red for vinegar, green for soapy water" % ", ".join(seen),
		"; ".join(problems))


# --- the judging ----------------------------------------------------------------------------------

func check_judging() -> void:
	var definition := _definition()
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var problems := []
	# [stage, thing, presses, hit, missed]
	var cases := [
		[0, "vinegar", 1, true, false], [0, "soap", 1, false, true], [0, "vinegar", 0, false, false],
		[1, "soap", 1, true, false], [1, "vinegar", 1, false, true],
		[2, "soap", 4, true, false], [2, "soap", 1, false, false], [2, "soap", 3, false, false], [2, "soap", 5, false, true], [2, "vinegar", 1, false, false],
	]
	for case: Array in cases:
		var stage := int(case[0])
		lab.set_game_stage(stage, stage, false)
		lab.set_control("substance", case[1])
		_press(lab, int(case[2]))
		var status := lab.status()
		var stamps := MissionRound.judge(definition, stage, status, lab, lab.observations())
		var missed := MissionRound.missed(definition, stage, status, lab.observations()) and lab.settled()
		if (stamps == stage + 1) != bool(case[3]) or missed != bool(case[4]):
			problems.append("stage %d %s x%d (%s, settled %s): stamps %d missed %s" % [stage + 1, case[1], int(case[2]), status, lab.settled(), stamps, missed])
		lab.reset_run()
	# Too much soapy water goes green (a miss); 다시 (reset) brings the red water back and four drops make it purple.
	lab.set_game_stage(2, 2, false)
	lab.set_control("substance", "soap")
	_press(lab, 5)
	var over := lab.status()
	var over_missed := MissionRound.missed(definition, 2, over, lab.observations())
	lab.reset_run()
	var again := lab.status()
	var again_red := (lab.model as CabbageModel).band_of_now() == "red"
	_press(lab, 4)
	var fixed := lab.status()
	if over != "green" or not over_missed or again != "ready" or not again_red or fixed != "purple" \
			or MissionRound.judge(definition, 2, fixed, lab, lab.observations()) != 3:
		problems.append("too much soapy water, 처음으로, four drops: %s (missed %s), %s (red %s), %s" % [over, over_missed, again, again_red, fixed])
	lab.reset_run()
	var wants := [["soap", "식초를 골라 봐!"], ["vinegar", "비눗물을 골라 봐!"], ["vinegar", "비눗물을 골라 봐!"]]
	for i in 3:
		lab.set_control("substance", wants[i][0])
		var off := not MissionRound.conditions_met(definition.missions.stages[i].conditions, lab)
		var line := MissionRound.result_line(definition, i, false, off)
		if line[0] != wants[i][1] or not off:
			problems.append("stage %d wrong thing says '%s'" % [i + 1, line[0]])
	var told := [MissionRound.result_line(definition, 0, false, false)[0], MissionRound.result_line(definition, 1, false, false)[0], MissionRound.result_line(definition, 2, false, false)[0]]
	if told != ["식초를 떨어뜨려 봐!", "비눗물을 넣어 봐!", "다시 해서 한 방울씩 넣어 봐!"]:
		problems.append("the miss lines %s" % str(told))
	# Not judged while the finger is on the dropper or the colour is on its way.
	lab.set_game_stage(0, 0, false)
	lab.set_control("substance", "vinegar")
	lab.hold_started(CabbageLab.KNOB_ID)
	_run(lab.model as CabbageModel, 3.0)
	if lab.settled() or MissionRound.judge(definition, 0, lab.status(), lab, lab.observations()) != 0:
		problems.append("judged while the finger is on the dropper")
	lab.hold_ended(CabbageLab.KNOB_ID)
	if not lab.settled() or MissionRound.judge(definition, 0, lab.status(), lab, lab.observations()) != 1:
		problems.append("not judged after the let-go")
	lab.reset_run()
	lab.hold_started(CabbageLab.KNOB_ID)
	lab.hold_ended(CabbageLab.KNOB_ID)
	_run(lab.model as CabbageModel, 0.3)
	if lab.settled() or lab.status() != "mixing":
		problems.append("settled while the colour is on its way (%s)" % lab.status())
	_run(lab.model as CabbageModel, CabbageModel.MIX_S)
	if not lab.settled() or MissionRound.judge(definition, 0, lab.status(), lab, lab.observations()) != 1:
		problems.append("not judged after the colour settled")
	expect.call(problems.is_empty(), "cabbage judging: vinegar turns it red (stage 1), soapy water green (stage 2), four drops of soapy water into the red water purple (stage 3); the wrong thing says the doc's \"…을 골라 봐!\" line; too much soapy water goes green (a miss: \"다시 해서 한 방울씩 넣어 봐!\") and 다시 (reset) brings the red water back; not judged while the finger presses or the colour moves",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the hand -------------------------------------------------------------------------------------

## A press on the dropper's bulb through the shell's Manipulator is a hold (the knob never moves) and a drop of the picked
## thing; the colour changes after the let-go; the hand guide taps the bulb.
func check_hold() -> void:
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
	if guide.get("kind", "") != "tap" or guide.get("id", "") != CabbageLab.KNOB_ID:
		problems.append("hand guide %s" % str(guide))
	var bulb: Vector3 = lab.props.dropper.global_position
	var at := view.rig.unproject_position(bulb + Vector3(DiffusionProps.BULB * 0.7, 0.0, 0.0)) / per_unit
	var knob: Vector3 = lab.knobs[CabbageLab.KNOB_ID].global_position
	m.handle_pointer("press", at)
	var model := lab.model as CabbageModel
	if m.mode != "hold" or not lab.pressing or not model.dropped() or lab.settled():
		problems.append("press on the bulb: mode '%s', pressing %s, dropped %s" % [m.mode, lab.pressing, model.dropped()])
	m.handle_pointer("release", at)
	if m.mode != "" or lab.pressing or lab.knobs[CabbageLab.KNOB_ID].global_position != knob:
		problems.append("let go: mode '%s', pressing %s" % [m.mode, lab.pressing])
	for i in int(ceil((CabbageModel.MIX_S + 0.3) * 60.0)):
		await tree.physics_frame
	if not lab.settled() or lab.status() != "red":
		problems.append("%.1f s after the drop of vinegar: %s, settled %s" % [CabbageModel.MIX_S + 0.3, lab.status(), lab.settled()])
	expect.call(problems.is_empty(), "cabbage hand: a press on the dropper's bulb is a drop of the picked thing (the knob never moves), the water goes red after the let-go; the hand guide taps the bulb",
		"; ".join(problems))
	host.queue_free()
	await tree.process_frame


# --- the bread cat -------------------------------------------------------------------------------

## The bread cat stands on its crates left of the glass; a press puts both its paws on the bulb's sides (where the squeezed bulb
## is, the arms not stretched past STRETCH_MAX), pressing; the let-go takes its paws off and it stands back up. The crates
## stand on the table's top, inside its end, clear of the glass, the bottles, the box and the cast.
func check_cat_press() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var props: CabbageProps = lab.props
	var cat := props.cat
	var cast: Dictionary = _definition().cast
	var problems := []
	var crates := props.base.cat_stand
	var half := (crates.footprint + Vector2.ONE * CatCrates.CRATE_RIM) * 0.5
	var span := Vector2(cat.global_position.x - half.x, cat.global_position.x + half.x)
	var foot := props.cup.global_position
	if not crates.visible or absf(crates.global_position.y - KitchenSet.TABLE_TOP) > 1e-4 or absf(crates.scale.y - (cat.global_position.y - KitchenSet.TABLE_TOP)) > 1e-4:
		problems.append("the crates are not from the table's top up to the cat")
	if span.x < KitchenSet.TABLE_AT.x - KitchenSet.TABLE_SIZE.x * 0.5 or span.y > foot.x - DiffusionProps.CUP_TOP:
		problems.append("the crates at x %s" % str(span))
	var others := {"the box": [CabbageGame.BOX_AT.x, CabbageGame.BOX_SIZE.x * 0.5]}
	for who: String in cast:
		others[who] = [float(cast[who].at[0]), 0.5]
	for what: String in others:
		var o: Array = others[what]
		if absf(float(o[0]) - cat.global_position.x) < float(o[1]) + half.x:
			problems.append("the cat's crates on %s" % what)
	lab.hold_started(CabbageLab.KNOB_ID)
	for i in 30:
		await tree.process_frame
	var bulb: Vector3 = props.dropper.global_position
	var paws := DiffusionProps.paw_points(bulb, cat.global_position, props.base.shown_squeeze)
	var gap := maxf(cat.hand_point(0).distance_to(paws[0]), cat.hand_point(1).distance_to(paws[1]))
	var reach := maxf(cat.stretch(0), cat.stretch(1))
	if cat.mode != "grab" or props.base.shown_effort <= 0.0 or props.base.shown_squeeze <= 0.0 or gap > PAW_GAP or reach > STRETCH_MAX:
		problems.append("pressing: mode %s, effort %.2f, squeeze %.2f, paws %.3f m off the bulb, arms %.2f" % [cat.mode, props.base.shown_effort, props.base.shown_squeeze, gap, reach])
	lab.hold_ended(CabbageLab.KNOB_ID)
	if cat.attached() or props.base.shown_effort != 0.0:
		problems.append("let go: mode %s, effort %.2f" % [cat.mode, props.base.shown_effort])
	for i in 40:
		await tree.process_frame
	if cat.mode != "free" or cat.lean() != 0.0 or props.base.shown_squeeze != 0.0:
		problems.append("after the let-go: mode %s, squeeze %.2f" % [cat.mode, props.base.shown_squeeze])
	# Every press squeezes again, also the second one in a row.
	lab.hold_started(CabbageLab.KNOB_ID)
	for i in 20:
		await tree.process_frame
	if props.base.shown_squeeze <= 0.0:
		problems.append("the second press did not squeeze the bulb")
	lab.hold_ended(CabbageLab.KNOB_ID)
	expect.call(problems.is_empty(), "cabbage bread cat: on its crates beside the glass, both paws squeeze the dropper's bulb while the finger presses (the arms not stretched), off with the let-go; every press squeezes again; its crates clear of the glass, the box and the cast",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the thing buttons ----------------------------------------------------------------------------

func check_picks() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var problems := []
	var model := lab.model as CabbageModel
	if lab.control_value("substance") != "vinegar" or model.substance() != CabbageModel.VINEGAR:
		problems.append("the start is not vinegar")
	# Another pick starts over with a fresh cup (stage 1) and with the red cup (stage 3).
	lab.set_game_stage(0, 0, false)
	_press(lab, 1)
	var resets := lab.reset_count
	lab.set_control("substance", "soap")
	if model.substance() != CabbageModel.SOAP or lab.reset_count != resets + 1 or model.dropped() or lab.status() != "ready":
		problems.append("a pick on the fresh cup: soap %s, resets %d, dropped %s" % [model.substance(), lab.reset_count - resets, model.dropped()])
	lab.set_game_stage(2, 2, false)
	_press(lab, 5)
	resets = lab.reset_count
	lab.set_control("substance", "vinegar")
	if lab.reset_count != resets + 1 or model.dropped() or model.band_of_now() != "red":
		problems.append("a pick on the red cup: resets %d, dropped %s, %s" % [lab.reset_count - resets, model.dropped(), model.band_of_now()])
	lab.set_control("substance", "soap")
	_press(lab, 2)
	lab.reset_run()
	if model.substance() != CabbageModel.SOAP or lab.status() != "ready" or model.band_of_now() != "red":
		problems.append("다시 lost the thing or the red water: %s" % lab.status())
	expect.call(problems.is_empty(), "cabbage picks: vinegar at the start; another pick starts the cup over (fresh or red); 다시 keeps the thing and the red water",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the cups -------------------------------------------------------------------------------------

func check_cups() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var problems := []
	var model := lab.model as CabbageModel
	var want := {0: CabbageModel.FRESH, 1: CabbageModel.FRESH, 2: CabbageModel.RED, -1: CabbageModel.FRESH}
	for stage: int in want:
		lab.set_game_stage(stage, maxi(stage, 0) if stage >= 0 else 3, false)
		var band := "red" if want[stage] == CabbageModel.RED else "purple"
		if model.input("site") != want[stage] or CabbageModel.band_of(model.ph_shown()) != band or CabbageLab.site_of(stage) != want[stage]:
			problems.append("stage %d: site %.0f, %s" % [stage, model.input("site"), CabbageModel.band_of(model.ph_shown())])
	# A stage just cleared keeps its cup (and its result) on show until the next reset; the new stage has not begun.
	lab.set_game_stage(1, 1, false)
	lab.set_control("substance", "soap")
	_press(lab, 1)
	lab.set_game_stage(2, 2, true)
	if model.input("site") != CabbageModel.FRESH or lab.status() != "ready" or lab.observations().water != CabbageLab.water_word("green"):
		problems.append("the cleared stage's cup changed at once (%s, %s)" % [lab.status(), lab.observations().water])
	lab.reset_run()
	if model.input("site") != CabbageModel.RED or lab.status() != "ready" or CabbageModel.band_of(model.ph_shown()) != "red":
		problems.append("the next stage's cup did not come with the reset (%s)" % lab.status())
	# The same kind of cup (stage 1 to 2): the red result stays on show while the screen sets soapy water; the next press
	# starts a fresh purple cup, so the drop turns it green.
	lab.set_game_stage(0, 0, false)
	lab.set_control("substance", "vinegar")
	_press(lab, 1)
	lab.set_game_stage(1, 1, true)
	var resets := lab.reset_count
	lab.set_control("substance", "soap")
	var kept := lab.reset_count == resets and model.band_of_now() == "red" and lab.status() == "ready" and model.substance() == CabbageModel.SOAP
	_press(lab, 1)
	if not kept or lab.status() != "green" or model.input("acetic") != 0.0:
		problems.append("stage 1 to 2: kept %s, then %s (acid %.2f)" % [kept, lab.status(), model.input("acetic")])
	expect.call(problems.is_empty(), "cabbage cups: stages 1 and 2 and a finished round the fresh purple water, stage 3 the red water; a stage just cleared keeps its cup on show (status ready) until the next press or reset, which start the new stage's cup (also a fresh one of the same kind)",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the screen -----------------------------------------------------------------------------------

## On the real screen: both buttons every stage (식초, 비눗물), the child's pick pressed, the hand guide taps
## the dropper; a cleared stage 1 (red) keeps its red water on show while the screen sets 비눗물 for stage 2, and the next
## press turns a fresh cup green.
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
	if screen.mission_round.asking():
		screen.mission_round.end_question()
	var problems := []
	var lab: CabbageLab = screen.experiment
	var shown := func() -> Array:
		return screen.pick_buttons().map(func(p: Dictionary) -> String: return "%s%s" % [p.preset.value, "*" if (p.button as Button).button_pressed else ""])
	var tap := func(thing: String) -> void:
		for pick: Dictionary in screen.pick_buttons():
			if str(pick.preset.value) == thing:
				(pick.button as Button).pressed.emit()
	screen._show_stamps(0)
	await tree.process_frame
	if shown.call() != ["vinegar*", "soap"] or lab.control_value("substance") != "vinegar":
		problems.append("stage 1: %s" % str(shown.call()))
	var guide: Dictionary = screen.manipulator.guide() if screen.manipulator != null else {}
	if guide.get("kind", "") != "tap" or guide.get("id", "") != CabbageLab.KNOB_ID:
		problems.append("hand guide %s" % str(guide))
	# The wrong button (soapy water in stage 1) clears nothing: the screen does not change it back and the stage is not stamped.
	var model := lab.model as CabbageModel
	tap.call("soap")
	_press(lab, 1)
	screen._judge()
	screen._apply_auto_conditions()
	await tree.process_frame
	if screen.mission_round.stamps != 0 or shown.call() != ["vinegar", "soap*"] or model.substance() != CabbageModel.SOAP:
		problems.append("stage 1 with soapy water: stamps %d, %s, substance %d" % [screen.mission_round.stamps, str(shown.call()), model.substance()])
	# The right button wins it through the screen's own judging (the stamp: the strip, then the lab).
	tap.call("vinegar")
	_press(lab, 1)
	screen._judge()
	screen._apply_auto_conditions()
	await tree.process_frame
	if screen.mission_round.stamps != 1 or shown.call() != ["vinegar*", "soap"] or model.band_of_now() != "red":
		problems.append("stage 2 after the win: stamps %d, %s, %s water" % [screen.mission_round.stamps, str(shown.call()), model.band_of_now()])
	screen.mission_round.go_on()
	# Stage 2: both buttons, the screen leaves vinegar in the dropper; vinegar again is no win, the child picks 비눗물.
	_press(lab, 1)
	screen._judge()
	await tree.process_frame
	if screen.mission_round.stamps != 1 or shown.call() != ["vinegar*", "soap"]:
		problems.append("stage 2 with vinegar: stamps %d, %s" % [screen.mission_round.stamps, str(shown.call())])
	tap.call("soap")
	_press(lab, 1)
	if lab.status() != "green" or shown.call() != ["vinegar", "soap*"]:
		problems.append("stage 2's first drop: %s, %s" % [lab.status(), str(shown.call())])
	screen._judge()
	screen._apply_auto_conditions()
	await tree.process_frame
	screen.mission_round.go_on()
	if screen.mission_round.stamps != 2 or shown.call() != ["vinegar", "soap*"]:
		problems.append("stage 3: stamps %d, %s" % [screen.mission_round.stamps, str(shown.call())])
	_press(lab, 1)
	if model.input("site") != CabbageModel.RED or lab.status() != "red":
		problems.append("stage 3's first drop is not into the red water (%s)" % lab.status())
	expect.call(problems.is_empty(), "cabbage screen: both buttons every stage (식초, 비눗물), the child picks; the wrong one clears no stage and is not put right by the screen; the hand guide taps the dropper; a cleared stage's red water stays on show, and the next drop of 비눗물 turns a fresh cup green",
		"; ".join(problems))
	host.queue_free()
	await tree.process_frame
	DirAccess.remove_absolute(ProgressStore.path)


# --- the look -------------------------------------------------------------------------------------

## The water's colour on the screen is the model's (red, purple, green), the cloud of the new colour goes through it; the
## picked bottle stands raised and its colour is the dropper's tube and drop; the first picture is a purple cup.
func check_look() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var props: CabbageProps = lab.props
	var problems := []
	var colour := func() -> Color: return props.cup.water_material.albedo_color
	var near := func(a: Color, b: Color) -> bool: return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) < 0.12
	if not near.call(colour.call(), CabbageModel.colour_of(7.0)) or props.cup.cloud.visible:
		problems.append("the first water is not plain purple: %s" % colour.call().to_html())
	var seen := {}
	for thing: String in ["vinegar", "soap"]:
		lab.set_game_stage(0, 0, false)
		lab.set_control("substance", thing)
		lab.hold_started(CabbageLab.KNOB_ID)
		_run(lab.model as CabbageModel, 0.4)
		lab._show()
		if not props.cup.cloud.visible or props.shown_mix <= 0.0 or props.shown_mix >= 1.0:
			problems.append("%s: the cloud is not on its way (%.2f)" % [thing, props.shown_mix])
		lab.hold_ended(CabbageLab.KNOB_ID)
		_run(lab.model as CabbageModel, 2.0)
		lab._show()
		seen[thing] = colour.call()
	if not near.call(seen.vinegar, CabbageModel.colour_of(3.4)) or not near.call(seen.soap, CabbageModel.colour_of(10.0)):
		problems.append("the water after vinegar %s and soapy water %s" % [seen.vinegar.to_html(), seen.soap.to_html()])
	# The first drop of soapy water into the red water (it moves the water's colour only a little): the cloud starts green
	# where it lands, far from the red water, and turns into the water's own colour as it spreads.
	lab.set_game_stage(2, 2, false)
	lab.set_control("substance", "soap")
	lab.hold_started(CabbageLab.KNOB_ID)
	lab.hold_ended(CabbageLab.KNOB_ID)
	var gap := func() -> float:
		var a: Color = props.shown_cloud
		var b: Color = props.shown_colour
		return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)
	_run(lab.model as CabbageModel, CabbageModel.MIX_S * 0.25)
	lab._show()
	var early: float = gap.call()
	var greenish: bool = props.shown_cloud.g > props.shown_cloud.r and props.cup.cloud.visible
	_run(lab.model as CabbageModel, CabbageModel.MIX_S)
	lab._show()
	var late: float = gap.call()
	var settled_change := CabbageModel.colour_of(CabbageModel.ph_of(CabbageModel.RED_START_ACETIC, 0.0)).to_html() != props.shown_colour.to_html()
	if early < 0.6 or not greenish or late > 0.05 or not settled_change:
		problems.append("the first drop into the red water: cloud %.2f off the water early (green %s), %.2f at the end, water changed %s" % [early, greenish, late, settled_change])
	# The bottles and the dropper's liquid.
	for i in CabbageModel.IDS.size():
		lab.set_control("substance", CabbageModel.IDS[i])
		var raised := props.bottles.map(func(b: Node3D) -> bool: return b.position.y > KitchenSet.TABLE_TOP + CabbageProps.LIFT * 0.5)
		if raised.count(true) != 1 or not raised[i] or not near.call(props.drop_material.albedo_color, CabbageProps.LIQUIDS[i]) or props.liquid.mesh == null:
			problems.append("%s: raised %s" % [CabbageModel.IDS[i], str(raised)])
	var row := props.bottles.map(func(b: Node3D) -> float: return b.global_position.x)
	var xs_ok := true
	for i in row.size():
		xs_ok = xs_ok and absf(float(row[i]) - float(CabbageProps.ROW_X[i])) < 1e-4 and absf(float(row[i])) < KitchenSet.TABLE_SIZE.x * 0.5 - 0.2
	if props.bottles.size() != 2 or not xs_ok:
		problems.append("the bottle row %s" % str(row))
	expect.call(problems.is_empty(), "cabbage look: the water is plain purple at first and goes the model's red after vinegar and green after soapy water with a cloud on its way; the first drop of soapy water into the red water shows (a green cloud that turns into the water's colour); the picked bottle (of two on the table) stands raised and its colour is the dropper's liquid and drop",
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
	if ExperimentRegistry.shown_cards(definition, -1) != ["water"] or ExperimentRegistry.shown_cards(definition, 2) != ["water"]:
		problems.append("cards %s / %s" % [str(ExperimentRegistry.shown_cards(definition, -1)), str(ExperimentRegistry.shown_cards(definition, 2))])
	var seen := {}
	for thing: String in ["vinegar", "soap"]:
		lab.set_game_stage(0, 0, false)
		lab.set_control("substance", thing)
		for t: float in [0.0, 0.5, 3.0]:
			if t == 0.0:
				lab.hold_started(CabbageLab.KNOB_ID)
				lab.hold_ended(CabbageLab.KNOB_ID)
			_run(lab.model as CabbageModel, t)
			lab._show()
			for key: String in lab.observations():
				var value: Variant = lab.observations()[key]
				seen[value] = true
				if not value is String or str(value) == "" or digits.search(str(value)) != null:
					problems.append("%s at %.1f s: %s" % [key, t, str(value)])
	for band: String in ["red", "pink", "purple", "blue", "green"]:
		var word := CabbageLab.water_word(band)
		if word == "" or word.begins_with("cabbage.") or digits.search(word) != null:
			problems.append("the %s word '%s'" % [band, word])
	if seen.size() < 6:
		problems.append("only %d different words" % seen.size())
	expect.call(problems.is_empty(), "cabbage: no number on the screen (the observations are words, no units; the card is the water's colour)",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the view -------------------------------------------------------------------------------------

func check_in_view() -> void:
	var problems := []
	var seen := []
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
		var props: CabbageProps = lab.props
		for stage in [0, 2]:
			lab.set_game_stage(stage, stage, false)
			var bulb: Vector3 = props.dropper.global_position
			inside.call(at.call(bulb + Vector3.UP * DiffusionProps.BULB * 1.3), "stage %d the bulb's top" % (stage + 1))
			for press: bool in [false, true]:
				if press:
					lab.hold_started(CabbageLab.KNOB_ID)
				props.cat.advance(0.0)
				var b := props.cat.bounds()
				inside.call(at.call(b.position + Vector3(b.size.x * 0.5, b.size.y, b.size.z * 0.5)), "stage %d the cat's head%s" % [stage + 1, " pressing" if press else ""])
				if press:
					lab.hold_ended(CabbageLab.KNOB_ID)
					props.cat.stand(props.cat.position)
		var glass := props.cup
		for corner: Vector3 in [Vector3(-glass.radius_top, glass.height, 0.0), Vector3(glass.radius_top, glass.height, 0.0), Vector3(-glass.radius_bottom, 0.0, 0.0), Vector3(glass.radius_bottom, 0.0, 0.0)]:
			inside.call(at.call(glass.global_position + corner), "the glass")
		for i in props.bottles.size():
			inside.call(at.call(props.bottles[i].global_position + Vector3.UP * 0.3), "bottle %d" % i)
		inside.call(at.call(props.base.nose), "Puppy's nose")
		inside.call(at.call(lab.game.box.global_position + Vector3.UP * CabbageGame.BOX_SIZE.y * 0.5), "the piece's box")
		var glass_share: float = (at.call(glass.global_position) as Vector2).y - (at.call(glass.global_position + Vector3.UP * glass.height) as Vector2).y
		if glass_share < GLASS_MIN:
			problems.append("%s: the glass is %.3f of the height" % [str(size), glass_share])
		seen.append("%s glass %.3f of the height" % [str(size), glass_share])
		host.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "cabbage in view: the dropper's bulb, the glass (at least %.1f%% of the height), the bread cat's head, the four bottles, Puppy's nose and the piece's box between the top band and the bottom %.0f%% (phone, desktop and tablet)" % [GLASS_MIN * 100.0, (1.0 - BOTTOM_FREE) * 100.0],
		"; ".join(problems.slice(0, 5) + seen))


# --- the pictures ---------------------------------------------------------------------------------

func check_pictures() -> void:
	var canvas := Control.new()
	canvas.size = Vector2(190.0, 100.0)
	tree.root.add_child(canvas)
	var drawn := []
	var predict_kinds := ["cabbage_red", "cabbage_green"]
	var pick_kinds := ["sub_vinegar", "sub_soap"]
	for kind: String in predict_kinds + pick_kinds:
		var draw := func() -> void:
			if kind in predict_kinds:
				PredictPictures.draw(canvas, kind)
			else:
				PickPictures.draw(canvas, kind)
			drawn.append(kind)
		canvas.draw.connect(draw)
		canvas.queue_redraw()
		await tree.process_frame
		canvas.draw.disconnect(draw)
	canvas.queue_free()
	var listed := predict_kinds.all(func(k: String) -> bool: return k in PredictPictures.KINDS) \
			and pick_kinds.all(func(k: String) -> bool: return k in PickPictures.KINDS)
	expect.call(listed and drawn == predict_kinds + pick_kinds,
		"cabbage pictures: the question's cups (PredictPictures) and the two thing buttons (PickPictures) are listed and draw",
		str(drawn))


# --- the spot -------------------------------------------------------------------------------------

func check_spot() -> void:
	var curie := Island.by_id("curie")
	var problems := []
	if not ID in curie.order or ExperimentRegistry.find(ID).is_empty():
		problems.append("cabbage is not one of curie's spots as an experiment")
	var own := ArtKit.builder()
	MapLandmarks.add(own, ID, Transform3D())
	var other := ArtKit.builder()
	MapLandmarks.add(other, "no-such-spot", Transform3D())
	if own.vertex_count() <= other.vertex_count():
		problems.append("the map shows the unknown spot's ball on a post")
	expect.call(problems.is_empty(), "cabbage: a curie island spot with its own map landmark (a cup of purple water, a dropper, a cabbage)", "; ".join(problems))


# --- the opening ----------------------------------------------------------------------------------

func check_opening() -> void:
	var definition := _definition()
	var was := Story.enabled
	Story.enabled = true
	var store := MissionRound.MemoryProgress.new()
	var round := MissionRound.new(definition, store)
	round.start()
	round.open(true)
	var told := []
	while round.phase() == MissionRound.Phase.CLUE and told.size() < 10:
		var line := round.clue_to_open()
		told.append([line.speaker, line.face, str(line.text).begins_with(WARNING)])
		round.clue_opened()
		round.clue_read()
	var first_ok := told == [["yaongi", "worried", false], ["yaongi", "thinking", false], ["puppy", "thinking", false], ["dugi", "explain", false], ["dugi", "explain", true]] \
		and round.phase() == MissionRound.Phase.ASKING and Story.keeper_of(definition) == "yaongi"
	var again := MissionRound.new(definition, store)
	again.start()
	again.open(true)
	var later := []
	while again.phase() == MissionRound.Phase.CLUE and later.size() < 10:
		later.append(again.clue_to_open().speaker)
		again.clue_opened()
		again.clue_read()
	Story.enabled = was
	expect.call(first_ok and later == ["dugi", "dugi"],
		"cabbage opening: first visit 야옹이's two lines, Puppy's clue, Dugi's introduction and his detergent warning, then the question; later visits Dugi's two lines",
		"%s / %s" % [str(told), str(later)])


# --- the piece ------------------------------------------------------------------------------------

func check_piece() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var game: CabbageGame = lab.game
	var problems := []
	if game.piece_state != "held" or game.piece.global_position.distance_to(CabbageGame.BOX_AT) > 0.05 or game.lid.rotation.x != 0.0:
		problems.append("not shut in the box at the start")
	game.show_stage(1, 1, true)
	game.show_stage(2, 2, true)
	for i in 30:
		await tree.process_frame
	if game.piece_state != "held" or game.lid.rotation.x != 0.0 or game._lamps_lit != 2:
		problems.append("after two stamps: %s, lamps %d" % [game.piece_state, game._lamps_lit])
	game.show_stage(-1, 3, true)
	var frames := 0
	while game.piece_state != "out" and frames < 500:
		await tree.process_frame
		frames += 1
	var rest: Vector3 = game.piece.global_position
	if game.piece_state != "out" or game.lid.rotation.x > -1.0 or rest.distance_to(lab.props.cat.global_position) > 2.0:
		problems.append("after the last stamp: %s at %s, lid %.2f" % [game.piece_state, str(rest), game.lid.rotation.x])
	if not game.take_piece() is Vector3:
		problems.append("not taken")
	var again := _lab()
	tree.root.add_child(again)
	await tree.process_frame
	again.game.show_stage(-1, 3, false)
	if (again.game as CabbageGame).take_piece() != null or (again.game as CabbageGame).lid.rotation.x > -1.0:
		problems.append("a finished spot: a piece, or the box shut")
	expect.call(problems.is_empty(), "cabbage piece: shut in the box at the end of the bottle row (a lamp a stamp) until the last stamp, then the lid opens and the piece jumps down onto the table in front of the bread cat; a finished spot shows the box open, no piece",
		"; ".join(problems))
	lab.queue_free()
	again.queue_free()
	await tree.process_frame
