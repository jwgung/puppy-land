## 비누로 손 씻기 (#161, 2026-12-01; Curie Island's sixth spot):
## - the data: a valid definition of the curie island; the hands (the cat's paws) are a drag knob on a line (guide "pump":
##   the paw rubs it left and right); code-drawn question, wash and explanation pictures (the reason's
##   soap-grain card); its Korean lines are docs/islands/curie-lines.md 6 word for word (야옹이, Dugi's
##   line before Puppy's clue, the clue, Dugi's explanation, the question, the riddle, every stage's lines)
##   with the doc's faces; the conditions are curie-missions.md 6's; no bold science word; Puppy's result
##   lines short with no science words, digits or symbols; 반말; English has every line;
## - the model against the textbook: soil comes off with water, oil never with water and with soap, the
##   germs with soap in the WHO / CDC's 20 seconds of rubbing (shown PLAY_FAST times faster) and only half
##   with water; a short rub leaves germs; deterministic;
## - the judging (MissionRound on the real lab, the rub fed through the lab's knob): each stage's hit and
##   misses, the wrong wash's line; a hand that came clean is judged while still held, a miss only once the
##   finger is up; a slow drag or a still finger is no rub;
## - the rub through the shell's Manipulator (a press on the hand takes the finger: the camera does not
##   move) and the hand guide (the paw rubs the hand left and right);
## - the places: soil, butter, germs (the magnifier window) per stage; a stage just cleared keeps its clean
##   hands until the next reset; the dirt left shrinks as it is rubbed; the lather only with soap; the
##   bread cat's paws follow the knob, rubbing up and down against each other;
## - the bread cat (the lab's one cat, no drawn hands) behind the basin, its paws over it side by side
##   (each arm to its own side, never crossed, a gap between the paws);
## - no number on the screen; what matters in view (phone, desktop, tablet);
## - the spot (curie's sixth, its own map landmark), the opening and the piece (in the soap box until the
##   last stamp, then the lid opens and it jumps to the cat).
extends RefCounted

const ID := "soap"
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
const STEP := 1.0 / 60.0
## A rub in the tests: how fast the hand goes (m/s) and how far either way (m).
const RUB_SPEED := 0.5
const RUB_AMP := 0.15
## The soil's smears take at least this long (s of rubbing) to go.
const SOIL_FADE_MIN := 2.0
## The magnifier window: at least this share of the view's height across.
const LENS_MIN_H := 0.22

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
	check_result_lines()
	check_banmal()
	check_model()
	check_textbook()
	await check_judging()
	await check_rub_by_finger()
	await check_places()
	await check_soil_fades()
	await check_cat_paws()
	await check_no_numbers()
	await check_in_view()
	await check_pictures()
	check_spot()
	check_opening()
	await check_piece()
	if Locale.lang != lang:
		Locale.set_language(lang)


func _definition() -> Dictionary:
	return ExperimentRegistry.find(ID)


func _lab() -> SoapLab:
	var lab := SoapLab.new()
	lab.definition = ExperimentDefinition.new(_definition())
	return lab


## The hand's place `t` s into a rub at `speed` m/s between -RUB_AMP and RUB_AMP (a triangle wave).
static func _rub_x(t: float, speed: float) -> float:
	var period := 4.0 * RUB_AMP / speed
	var phase := fposmod(t, period) / period
	return RUB_AMP * (1.0 - 4.0 * absf(phase - 0.5))


## Holds the hands knob and moves it left and right at `speed` m/s for `seconds` (the lab's own knob
## path: the knob moved, the lab follows it, then its physics step); `release`: lets go after.
static func _rub(lab: SoapLab, seconds: float, speed := RUB_SPEED, release := true) -> void:
	var surface := lab.manipulation_surface(SoapLab.SURFACE_ID)
	lab.manipulation_started(SoapLab.HANDS_ID)
	var t := 0.0
	for k in int(round(seconds / STEP)):
		t += STEP
		lab.knobs[SoapLab.HANDS_ID].global_transform = surface.pose(Vector2(_rub_x(t, speed), 0.0), SoapLab.HANDS_BOX * 0.5)
		lab._process(0.0)
		lab._physics_process(STEP)
	if release:
		lab.manipulation_placed(SoapLab.HANDS_ID, lab.knobs[SoapLab.HANDS_ID].global_transform)


# --- the data -------------------------------------------------------------------------------------

func check_data() -> void:
	var definition := _definition()
	var problems := []
	if definition.is_empty():
		expect.call(false, "soap: the definition loads", "not found")
		return
	problems.append_array(ExperimentRegistry.validate(definition))
	var island := ExperimentRegistry.island_labs("curie").map(func(d: Dictionary) -> String: return str(d.id))
	if not ID in island or ExperimentRegistry.island_of(ID) != "curie":
		problems.append("curie's labs %s" % str(island))
	if ExperimentRegistry.load_all().any(func(d: Dictionary) -> bool: return d.id == ID):
		problems.append("listed with the first island's labs")
	var objects: Array = definition.manipulation.objects
	var guides: Array = objects.map(func(o: Dictionary) -> String: return "%s:%s:%s" % [o.id, o.get("guide", "drag"), o.get("surface", "")])
	if guides != ["hands:pump:rub"] or objects.any(func(o: Dictionary) -> bool: return o.get("hold", false)):
		problems.append("the knobs %s" % str(guides))
	for choice: Dictionary in definition.predict.choices:
		if not choice.picture in PredictPictures.KINDS:
			problems.append("question picture %s" % choice.picture)
	if str(definition.predict.get("reason_picture", "")) != "soap_grain" or not "soap_grain" in ExplainPictures.KINDS:
		problems.append("the reason's card %s" % str(definition.predict.get("reason_picture")))
	var picks: Array = definition.kid.picks.wash
	if picks.map(func(p: Dictionary) -> String: return str(p.value)) != ["water", "soap"] \
			or picks.any(func(p: Dictionary) -> bool: return not p.picture in PickPictures.KINDS):
		problems.append("the wash buttons %s" % str(picks))
	if PieceArt.of_experiment(ID) != PieceArt.of_island("curie"):
		problems.append("its piece is not the curie island's")
	expect.call(problems.is_empty(), "soap: a valid curie island lab; the hands (the cat's paws) are a drag knob on a line (the paw rubs it: guide pump); code-drawn question, wash and soap-grain pictures; the island's piece",
		"; ".join(problems))


func _doc_section() -> Dictionary:
	var text := FileAccess.get_file_as_string(LINES_PATH)
	var start := text.find("## 6. 비누로 손 씻기")
	var end := text.find("\n## ", start + 4)
	var out := {"lines": [], "rows": [], "question": {}}
	if start < 0:
		return out
	var said := RegEx.create_from_string("^\\d+\\. (\\S+)\\((\\S+)\\): (.+)$")
	var asked := RegEx.create_from_string("^\\d+\\. 질문\\((\\S+), (\\S+)\\): (.+)$")
	var picture := RegEx.create_from_string("\\s*\\[그림: [^\\]]+\\]$")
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
			var reason := line.trim_prefix("- 이유:").strip_edges()
			out.question.pictured = picture.search(reason) != null
			out.question.reason = picture.sub(reason, "")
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
	var opening: Array = MissionRound.first_visit_lines(definition) + MissionRound.intro_lines(definition) + MissionRound.first_use_lines(definition)
	if doc.lines.size() != 4 or opening.size() != 4:
		problems.append("%d doc lines, %d opening lines" % [doc.lines.size(), opening.size()])
	else:
		for i in 4:
			var want: Array = doc.lines[i]
			var got: Dictionary = opening[i]
			if got.speaker != who.get(want[0], "?") or got.face != faces.get(want[1], "?") or got.text != want[2]:
				problems.append("line %d: %s/%s '%s' (doc %s)" % [i + 1, got.speaker, got.face, got.text, str(want)])
	var predict := MissionRound.predict(definition)
	var q: Dictionary = doc.question
	var labels: Array = predict.choices.map(func(c: Dictionary) -> String: return str(c.label))
	var answer: int = predict.choices.map(func(c: Dictionary) -> String: return str(c.id)).find(str(predict.answer))
	if predict.question != q.get("text") or predict.get("question_face") != faces.get(q.get("face")) or labels != q.get("choices") \
			or predict.reason != q.get("reason") or predict.bridge != q.get("bridge") or answer != q.get("answer") \
			or not q.get("pictured", false) or str(predict.get("reason_picture", "")) != "soap_grain":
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
	expect.call(problems.is_empty(), "soap: the Korean lines are curie-lines.md 6 word for word (야옹이, Dugi before Puppy's clue, the clue, Dugi's explanation, the question with the soap-grain card on its reason, the riddle, the three stages) with its faces",
		"; ".join(problems))


func check_missions_doc() -> void:
	var text := FileAccess.get_file_as_string(MISSIONS_PATH)
	var start := text.find("### 6. 비누로 손 씻기")
	var section := text.substr(start, text.find("\n### ", start + 4) - start)
	var rows := []
	for raw in section.split("\n"):
		var line := raw.strip_edges()
		if line.begins_with("| ") and line.substr(2, 1).is_valid_int():
			rows.append(Array(line.split("|")).slice(1, -1).map(func(c: String) -> String: return c.strip_edges())[1])
	var names := {"water": "물만", "soap": "비누"}
	var got: Array = _definition().missions.stages.map(func(s: Dictionary) -> String: return str(names.get(s.conditions.wash, "?")))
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
	var labels: Array = _definition().kid.picks.wash.map(func(p: Dictionary) -> String: return str(p.label))
	expect.call(start >= 0 and section.contains("**조건 단추**: 물만 / 비누") and section.contains("손을 좌우로 문지르기") and got == rows and labels == ["물만", "비누"] and bold.is_empty(),
		"soap: the rub and the stages' conditions are curie-missions.md 6's (물만, 비누, 비누; the buttons 물만 / 비누); no bold science word",
		"%s / %s, labels %s, bold %s" % [str(rows), str(got), str(labels), str(bold)])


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
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/experiments/%s.json" % ID))
	Locale.lang = "en"
	var english: Dictionary = Locale.words("experiments/%s.json" % ID)
	var en: Dictionary = Locale.overlay(raw, english)
	Locale.lang = "ko"
	if english.is_empty() or en.story.get("keeper", "") == "" or en.story.get("clue", "") == "" or Story.before(en).size() != 1 \
			or str(en.kid.get("intro", "")) == "" \
			or en.missions.stages.any(func(s: Dictionary) -> bool: return ["text", "say", "win", "miss", "miss_conditions"].any(func(k: String) -> bool: return str(s.get(k, "")) == "")) \
			or en.kid.picks.wash.any(func(p: Dictionary) -> bool: return str(p.get("label", "")) == "") or not ExperimentRegistry.validate(en).is_empty():
		problems.append("English lines missing or invalid: %s" % str(ExperimentRegistry.validate(en)))
	expect.call(problems.is_empty(), "soap: Puppy's lines short (<= %d) with no science words, digits or symbols; English has every line" % LINE_MAX, "; ".join(problems))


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
	for key in ["hands.soil", "hands.soil_little", "hands.butter", "hands.butter_little", "hands.clean", "hands.looks_clean",
			"germs.unknown", "germs.many", "germs.fewer", "germs.left", "germs.gone", "rub.none", "rub.now", "rub.short", "rub.long"]:
		var text := Locale.t("soap." + key)
		if text == "soap." + key:
			found.append("no ui word soap.%s" % key)
		walk.call(walk, key, text)
	expect.call(found.is_empty(), "soap: every Korean line is 반말 (no 요 / 세요 / 니다) and every card word is in ui.json", "; ".join(found))


# --- the model ------------------------------------------------------------------------------------

func check_model() -> void:
	var problems := []
	var runs := []
	for k in 2:
		var m := SoapModel.new()
		m.set_hand(SoapModel.GERMS)
		m.set_wash(SoapModel.SOAP)
		var seen := []
		m.set_rubbing(true)
		for i in 300:
			m.step(STEP)
			if i == 200:
				m.set_rubbing(false)
			if i % 20 == 0:
				seen.append([m.status(), m.input("germs"), m.input("scrub")])
		runs.append(seen)
	if runs[0] != runs[1]:
		problems.append("two runs differ")
	var m := SoapModel.new()
	if m.status() != "ready" or m.animating() or m.hand() != SoapModel.SOIL or m.left() != 1.0:
		problems.append("before a rub: %s, hand %d, left %.2f" % [m.status(), m.hand(), m.left()])
	m.step(1.0)
	if m.left() != 1.0 or m.touched():
		problems.append("not rubbed, yet it changed")
	m.set_wash(SoapModel.SOAP)
	m.set_hand(SoapModel.BUTTER)
	m.set_rubbing(true)
	m.step(1.0)
	m.reset()
	if m.status() != "ready" or not m.soap() or m.hand() != SoapModel.BUTTER or m.input("oil") != 1.0 or m.input("soil") != 0.0 or m.input("scrub") != 0.0:
		problems.append("reset: %s, oil %.2f" % [m.status(), m.input("oil")])
	expect.call(problems.is_empty(), "soap model: deterministic, nothing changes without a rub, reset keeps the wash and what is on the hand", "; ".join(problems))


## The lab seconds of rubbing model `m` needs until its status is no longer "rubbing" or `most` s pass.
static func _rub_until_clean(m: SoapModel, most: float) -> float:
	m.set_rubbing(true)
	var t := 0.0
	while not m.clean() and t < most:
		m.step(STEP)
		t += STEP
	return t


## Textbook: soil mixes with water and comes off with water alone; oil does not mix with water (it stays
## however long the hand is rubbed) and comes off with soap; the germs need soap and the WHO / CDC's 20
## seconds of rubbing (water alone leaves half of them); the lab shows it PLAY_FAST times faster.
func check_textbook() -> void:
	var problems := []
	if SoapModel.GERM_S < 20.0 or SoapModel.SOIL_S >= SoapModel.OIL_S or SoapModel.OIL_S >= SoapModel.GERM_S:
		problems.append("the seconds %.0f / %.0f / %.0f" % [SoapModel.SOIL_S, SoapModel.OIL_S, SoapModel.GERM_S])
	var result := {}
	for hand: float in [SoapModel.SOIL, SoapModel.BUTTER, SoapModel.GERMS]:
		for wash: float in [SoapModel.WATER, SoapModel.SOAP]:
			var m := SoapModel.new()
			m.set_hand(hand)
			m.set_wash(wash)
			var t := _rub_until_clean(m, 30.0)
			m.set_rubbing(false)
			result["%d/%d" % [hand, wash]] = [m.status(), snappedf(t, 0.1), snappedf(m.left(), 0.01)]
	var lab_s := func(seconds: float) -> float: return snappedf(seconds / SoapModel.PLAY_FAST, 0.1)
	var want := {
		"0/0": ["clean", lab_s.call(SoapModel.SOIL_S), 0.0], "0/1": ["clean", lab_s.call(SoapModel.SOIL_S), 0.0],
		"1/0": ["greasy", 30.0, 1.0], "1/1": ["oil_gone", lab_s.call(SoapModel.OIL_S), 0.0],
		"2/0": ["germy", 30.0, SoapModel.WATER_GERM_FLOOR], "2/1": ["germ_free", lab_s.call(SoapModel.GERM_S), 0.0]}
	for key: String in want:
		var got: Array = result[key]
		if got[0] != want[key][0] or absf(float(got[1]) - float(want[key][1])) > 0.05 or absf(float(got[2]) - float(want[key][2])) > 0.001:
			problems.append("%s: %s (want %s)" % [key, str(got), str(want[key])])
	var short := SoapModel.new()
	short.set_hand(SoapModel.GERMS)
	short.set_wash(SoapModel.SOAP)
	short.set_rubbing(true)
	for i in int(2.0 / STEP):
		short.step(STEP)
	short.set_rubbing(false)
	if short.status() != "germy" or short.input("germs") <= 0.0:
		problems.append("two seconds with soap: %s" % short.status())
	expect.call(problems.is_empty(), "soap textbook: soil comes off with water (%.0f s), oil never with water and with soap (%.0f s), the germs with soap in the WHO / CDC's %.0f s and only half with water; shown %.0fx faster; a short rub leaves germs" % [SoapModel.SOIL_S, SoapModel.OIL_S, SoapModel.GERM_S, SoapModel.PLAY_FAST],
		"; ".join(problems))


# --- the judging ----------------------------------------------------------------------------------

func check_judging() -> void:
	var definition := _definition()
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var problems := []
	# [stage, wash, rub seconds, hit, missed]
	var cases := [
		[0, "water", 3.0, true, false], [0, "water", 0.5, false, true], [0, "soap", 3.0, false, true],
		[1, "soap", 3.5, true, false], [1, "soap", 1.0, false, true], [1, "water", 5.0, false, true],
		[2, "soap", 6.0, true, false], [2, "soap", 2.0, false, true], [2, "water", 8.0, false, true],
	]
	for case: Array in cases:
		var stage := int(case[0])
		lab.set_game_stage(stage, stage, false)
		lab.set_control("wash", case[1])
		_rub(lab, float(case[2]))
		var status := lab.status()
		var stamps := MissionRound.judge(definition, stage, status, lab, lab.observations())
		var missed := MissionRound.missed(definition, stage, status, lab.observations()) and lab.settled() and stamps != stage + 1
		if (stamps == stage + 1) != bool(case[3]) or missed != bool(case[4]):
			problems.append("stage %d %s %.1f s (%s, settled %s): stamps %d missed %s" % [stage + 1, case[1], case[2], status, lab.settled(), stamps, missed])
		lab.reset_run()
	var wants := [["soap", "물만 골라 봐!"], ["water", "비누를 골라 봐!"], ["water", "비누를 골라 봐!"]]
	for i in 3:
		lab.set_control("wash", wants[i][0])
		var off := not MissionRound.conditions_met(definition.missions.stages[i].conditions, lab)
		var line := MissionRound.result_line(definition, i, false, off)
		if line[0] != wants[i][1] or not off:
			problems.append("stage %d wrong wash says '%s'" % [i + 1, line[0]])
	var told := [MissionRound.result_line(definition, 0, false, false)[0], MissionRound.result_line(definition, 1, false, false)[0], MissionRound.result_line(definition, 2, false, false)[0]]
	if told != ["더 문질러 봐!", "비누로 씻어 봐!", "조금 더 오래 문질러!"]:
		problems.append("the miss lines %s" % str(told))
	# Clean while the finger still rubs: judged at once; dirty while held: not judged.
	lab.set_game_stage(0, 0, false)
	lab.set_control("wash", "water")
	_rub(lab, 0.6, RUB_SPEED, false)
	if lab.settled() or lab.status() != "rubbing":
		problems.append("judged while still rubbing a dirty hand (%s)" % lab.status())
	_rub(lab, 3.0, RUB_SPEED, false)
	if not lab.settled() or lab.status() != "clean" or MissionRound.judge(definition, 0, lab.status(), lab, lab.observations()) != 1:
		problems.append("clean while held: %s settled %s" % [lab.status(), lab.settled()])
	lab.manipulation_placed(SoapLab.HANDS_ID, lab.knobs[SoapLab.HANDS_ID].global_transform)
	lab.reset_run()
	# A slow drag and a still finger are no rub.
	_rub(lab, 3.0, SoapLab.RUB_SPEED * 0.5)
	var slow := lab.status()
	lab.reset_run()
	lab.manipulation_started(SoapLab.HANDS_ID)
	for i in int(2.0 / STEP):
		lab._process(0.0)
		lab._physics_process(STEP)
	var still := lab.status()
	lab.manipulation_placed(SoapLab.HANDS_ID, lab.knobs[SoapLab.HANDS_ID].global_transform)
	if slow != "ready" or still != "ready" or lab.status() != "ready":
		problems.append("slow drag %s, still finger %s" % [slow, still])
	expect.call(problems.is_empty(), "soap judging: water washes the soil (stage 1), soap the butter (stage 2), soap and a long rub the germs (stage 3); too short a rub, water on butter or germs and soap on stage 1 say the doc's lines; clean while still rubbed is judged at once; a slow drag or a still finger is no rub",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## The rub through the shell (View3D and its Manipulator, as on the device): a press on the hands
## takes the finger (Manipulator.claims, which View3D asks before a one-finger pan), dragging it left and right over the frames rubs, let go it goes
## back to the middle. The hand guide is the paw rubbing it left and right (pump along the line).
func check_rub_by_finger() -> void:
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
	var problems := []
	lab.set_game_stage(2, 2, false)
	lab.set_control("wash", "soap")
	await tree.process_frame
	var per_unit := Vector2(view.viewport.size) / view.size
	var guide := m.guide()
	var from := view.rig.unproject_position(guide.get("from", Vector3.ZERO)) / per_unit
	var to := view.rig.unproject_position(guide.get("to", Vector3.ZERO)) / per_unit
	# (The line is the paws' reach, 0.5 m since 2026-12-01: the guide's way on a 1152 x 720 view is ~24 px.)
	if guide.get("kind", "") != "pump" or guide.get("id", "") != SoapLab.HANDS_ID or absf(to.x - from.x) < 20.0 or absf(to.y - from.y) > 8.0:
		problems.append("hand guide %s (%s -> %s)" % [str(guide), str(from), str(to)])
	var middle := view.rig.unproject_position(lab.knobs[SoapLab.HANDS_ID].global_position) / per_unit
	var side := view.rig.unproject_position(lab.knobs[SoapLab.HANDS_ID].global_position + Vector3(RUB_AMP, 0.0, 0.0)) / per_unit - middle
	if not m.claims(middle):
		problems.append("a press on the hand is not taken")
	m.handle_pointer("press", middle)
	if m.mode != "drag":
		problems.append("press on the hand: mode '%s'" % m.mode)
	for k in 40:
		await tree.physics_frame
		m.handle_pointer("move", middle + side * sin(k * 0.6))
		await tree.process_frame
	var rubbed := (lab.model as SoapModel).input("scrub")
	var during := lab.status()
	m.handle_pointer("release", middle)
	await tree.process_frame
	if rubbed <= 0.0 or not during in ["rubbing", "germy"] or lab.hand_x != 0.0:
		problems.append("rubbed %.2f s (%s), the hand at %.2f after" % [rubbed, during, lab.hand_x])
	expect.call(problems.is_empty(), "soap rub by finger: the paw rubs the hand left and right (pump along the line); a press on the hand is taken (Manipulator.claims: the view does not pan), dragging it left and right rubs, let go it goes back to the middle",
		"; ".join(problems))
	host.queue_free()
	await tree.process_frame


# --- the places -----------------------------------------------------------------------------------

func check_places() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var problems := []
	var props: SoapProps = lab.props
	var kinds := {0: SoapModel.SOIL, 1: SoapModel.BUTTER, 2: SoapModel.GERMS, -1: SoapModel.GERMS}
	for stage: int in [0, 1, 2, -1]:
		lab.set_game_stage(stage, maxi(stage, 0) if stage >= 0 else 3, false)
		var seen := [props.shown_hand, props.lens.visible, props.shown_left, lab.manipulation_body(SoapLab.HANDS_ID) != null]
		if seen != [kinds[stage], kinds[stage] == SoapModel.GERMS, 1.0, true]:
			problems.append("stage %d: hand, lens, left, knob %s" % [stage, str(seen)])
	lab.set_game_stage(0, 0, false)
	lab.set_control("wash", "water")
	if not props.arrow.visible:
		problems.append("no rub arrow before the first rub")
	_rub(lab, 0.9)
	var half := props.shown_left
	if half <= 0.0 or half >= 1.0 or props.arrow.visible or props.shown_foam > 0.0:
		problems.append("half rubbed with water: left %.2f, arrow %s, foam %.2f" % [half, props.arrow.visible, props.shown_foam])
	_rub(lab, 3.0)
	lab.set_game_stage(1, 1, true)
	if lab.model.input("hand") != SoapModel.SOIL or lab.status() != "clean" or props.shown_left != 0.0:
		problems.append("the cleared stage's hands changed at once (%s)" % lab.status())
	lab.reset_run()
	if lab.model.input("hand") != SoapModel.BUTTER or props.shown_hand != SoapModel.BUTTER or props.shown_left != 1.0:
		problems.append("the next stage's butter did not come with the reset")
	lab.set_control("wash", "soap")
	_rub(lab, 1.0, RUB_SPEED, false)
	if props.shown_foam <= 0.0 or props.foam.filter(func(f: Node3D) -> bool: return f.visible).is_empty() or not props.bar_bubbles.visible:
		problems.append("no lather while rubbing with soap (%.2f)" % props.shown_foam)
	if absf(props.hand_x - lab.hand_x) > 1e-6 or _paws_off(props, lab.hand_x) > 1e-3:
		problems.append("the cat's paws are not where the finger has them (%.4f m off)" % _paws_off(props, lab.hand_x))
	lab.manipulation_placed(SoapLab.HANDS_ID, lab.knobs[SoapLab.HANDS_ID].global_transform)
	if lab.hand_x != 0.0 or _paws_off(props, 0.0) > 1e-3:
		problems.append("let go, the paws did not go back to the middle")
	# Both paws go the knob's way as far as it, the left one rising and the right one sinking to the right
	# (and the other way to the left): they rub up and down; the cat turns with them.
	for x: float in [-SoapProps.RUB_HALF, SoapProps.RUB_HALF]:
		lab.hand_x = x
		lab._redraw()
		var right := props.cat.hand_point(CatActor.ARM_R) - SoapProps.paw_points(0.0)[0]
		var left := props.cat.hand_point(CatActor.ARM_L) - SoapProps.paw_points(0.0)[1]
		if _paws_off(props, x) > 1e-3 or absf(right.x - x) > 1e-3 or absf(left.x - x) > 1e-3 or signf(left.y) != signf(x) or signf(right.y) != -signf(x) \
				or signf(props.cat.rig.rotation.y) != signf(x):
			problems.append("knob at %.2f: the paws moved %s / %s, the cat turned %.2f" % [x, str(right), str(left), props.cat.rig.rotation.y])
	lab.hand_x = 0.0
	lab._redraw()
	expect.call(problems.is_empty(), "soap places: soil, butter, germs (the magnifier window) per stage; the rub arrow until the first rub; the dirt shrinks as it is rubbed; a cleared stage keeps its clean hands until the reset; the lather and the soap's bubbles only with soap; the bread cat's paws follow the finger (rubbing up and down, the cat turning with them) and go back to the middle",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## How far (m) the cat's paws' fronts are from where the knob at `x` puts them (the larger of the two).
static func _paws_off(props: SoapProps, x: float) -> float:
	var want := SoapProps.paw_points(x)
	return maxf(props.cat.hand_point(CatActor.ARM_R).distance_to(want[0]), props.cat.hand_point(CatActor.ARM_L).distance_to(want[1]))


## The soil comes off in sight (2026-12-06: it was gone 1.25 s into the rub, almost at once): rubbed with
## water the smears shown on the paws fade over at least SOIL_FADE_MIN s of rubbing, a little every
## frame (no frame takes off more than a 60 fps frame's share of that), through many drawn steps.
func check_soil_fades() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var props: SoapProps = lab.props
	lab.set_game_stage(0, 0, false)
	lab.set_control("wash", "water")
	var surface := lab.manipulation_surface(SoapLab.SURFACE_ID)
	lab.manipulation_started(SoapLab.HANDS_ID)
	var t := 0.0
	var first := -1.0
	var gone := -1.0
	var worst := 0.0
	var last := props.shown_left
	var drawn := {}
	while t < 6.0 and gone < 0.0:
		t += STEP
		lab.knobs[SoapLab.HANDS_ID].global_transform = surface.pose(Vector2(_rub_x(t, RUB_SPEED), 0.0), SoapLab.HANDS_BOX * 0.5)
		lab._process(0.0)
		lab._physics_process(STEP)
		var now := props.shown_left
		worst = maxf(worst, last - now)
		if now < 1.0 and first < 0.0:
			first = t
		if now <= 0.0 and gone < 0.0:
			gone = t
		drawn[snappedf(now, SoapProps.SMEAR_STEP)] = true
		last = now
	lab.manipulation_placed(SoapLab.HANDS_ID, lab.knobs[SoapLab.HANDS_ID].global_transform)
	var lasted := gone - first
	# Clean, nothing is left drawn on the paws (no faint smear from the last step).
	var left_drawn := maxf(props.smears[0].mesh.get_aabb().size.length(), props.smears[1].mesh.get_aabb().size.length())
	expect.call(first > 0.0 and gone > 0.0 and lasted >= SOIL_FADE_MIN and worst <= STEP / SOIL_FADE_MIN + 1e-6 and drawn.size() >= 12 and left_drawn < 0.01,
		"soap soil fades in sight: rubbed with water the smears go over %.2f s (at least %.1f), at most %.4f a frame, through %d drawn steps; nothing left drawn once clean" % [lasted, SOIL_FADE_MIN, worst, drawn.size()],
		"first %.2f s, gone %.2f s, left drawn %.3f m" % [first, gone, left_drawn])
	lab.queue_free()
	await tree.process_frame


## The paws are the bread cat's (the lab's one cat; no drawn hands): it stands behind the basin, its paws
## over the water in front of its chest, its arms stretched little (0.93 .. 1.07); the right arm goes to
## the right paw's point and the left arm to the left one's (the arms never cross: 2026-12-01, crossed
## arms read as one lump), the paws side by side with a gap between them (their centres more than two
## paw widths apart).
func check_cat_paws() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var problems := []
	var props: SoapProps = lab.props
	var cats := lab.find_children("*", "CatActor", true, false)
	var drawn := lab.find_child("UpperHand", true, false) != null or lab.find_child("LowerHand", true, false) != null
	if cats.size() != 1 or cats[0] != props.cat or drawn:
		problems.append("%d cats, drawn hands %s" % [cats.size(), drawn])
	# In its bag like every lab's cat (2026-12-06 user: out of the bag it looked wrong), the whole cat
	# CAT_SIZE times as big; no feet, no bag prop on the ground.
	var look := props.cat.look as BreadCat
	if look == null or not look.bagged or absf(look.size - SoapProps.CAT_SIZE) > 1e-6 or lab.find_child("Feet", true, false) != null \
			or lab.find_child("Bag", true, false) != null:
		problems.append("the cat not in its bag (%s), or feet / a bag prop" % str(look))
	var foot := props.cat.global_position
	var half := SoapProps.BASIN * 0.5
	if foot.z + props.cat.look.footprint.y * 0.5 > SoapProps.BASIN_AT.z - half.z or absf(foot.x - SoapProps.BASIN_AT.x) > half.x:
		problems.append("the cat not behind the basin (%s)" % str(foot))
	for x: float in [-SoapProps.RUB_HALF, 0.0, SoapProps.RUB_HALF]:
		lab.hand_x = x
		lab._redraw()
		var centres: Array[Vector3] = [props.cat.hands[CatActor.ARM_R].global_position, props.cat.hands[CatActor.ARM_L].global_position]
		var gap := centres[1].x - centres[0].x - 2.0 * props.cat.look.paw_radius
		if centres[0].x >= centres[1].x or props.cat.hand_point(CatActor.ARM_R).x >= props.cat.hand_point(CatActor.ARM_L).x or gap < 0.02:
			problems.append("knob %.2f: the paws crossed or touching (centres %s, gap %.3f m)" % [x, str(centres), gap])
		for i in 2:
			var p := props.cat.hand_point(i)
			var rel := p - SoapProps.BASIN_AT
			# Out over the bag's rim, in front of it (the paws not in the bag).
			var local := props.cat.rig_transform().affine_inverse() * props.cat.hands[i].global_position
			if local.y < look.rim or local.z < look.footprint.y * 0.5:
				problems.append("knob %.1f paw %d: in the bag (%s, rim %.2f)" % [x, i, str(local), look.rim])
			if p.y < SoapProps.BASIN.y + 0.05 or absf(rel.z) > half.z or absf(rel.x) > half.x:
				problems.append("knob %.1f paw %d not over the basin (%s)" % [x, i, str(p)])
			if props.cat.stretch(i) > 1.07 or props.cat.stretch(i) < 0.93:
				problems.append("knob %.1f paw %d: the arm stretched %.2f" % [x, i, props.cat.stretch(i)])
			# The paw upright about its arm (CatActor.upright_paws): its top (the arm mesh's +y) in the
			# upright plane through the arm's line, not tipped in (a wrist bent in).
			var axis := props.cat.arm_dir(i)
			var top := props.cat.arms[i].global_basis.orthonormalized() * Vector3.UP
			var t := (top - axis * top.dot(axis)).normalized()
			var u := (Vector3.UP - axis * axis.y).normalized()
			if not props.cat.upright_paws or rad_to_deg(t.angle_to(u)) > 1.0:
				problems.append("knob %.2f paw %d: its top tipped %.1f deg about the arm" % [x, i, rad_to_deg(t.angle_to(u))])
		# The leaning bag's front (at the wall's top, both corners) stays behind the basin's back wall.
		for side: float in [-1.0, 1.0]:
			var corner := props.cat.rig_transform() * Vector3(side * props.cat.look.footprint.x * 0.5, maxf(SoapProps.BASIN.y - foot.y, 0.0), props.cat.look.footprint.y * 0.5)
			if corner.z > SoapProps.BASIN_AT.z - half.z:
				problems.append("knob %.1f: the bag in the basin's wall (%s)" % [x, str(corner)])
	lab.hand_x = 0.0
	lab._redraw()
	# Right of the view's middle (its head clear of the top-left chips; the camera close).
	var target: Array = _definition().camera.target
	if foot.x - float(target[0]) < 0.4:
		problems.append("the cat not right of the view's middle (%.2f, target %.2f)" % [foot.x, float(target[0])])
	# The smears: under each hand node, in its arm mesh's space; flat on the paw's fur (every corner
	# SMEAR_LIFT .. twice it out, no lumps), one or two big long soft blotches and a tiny speck or two a
	# paw in a middle brown (not black); fewer and smaller as the dirt goes, none for the germs.
	var lift := SoapProps.SMEAR_LIFT / SoapProps.CAT_SIZE
	for i in 2:
		var mi: MeshInstance3D = props.smears[i]
		if mi.get_parent() != props.cat.hands[i] or not mi.position.is_equal_approx(-props.cat.hands[i].position):
			problems.append("paw %d: the smears not on its hand node" % i)
		for kind: float in [SoapModel.SOIL, SoapModel.BUTTER]:
			var counts := []
			for share: float in [1.0, 0.3, 0.0]:
				var verts: PackedVector3Array = SoapProps.smears_mesh(i, kind, share).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				counts.append(verts.size())
				if share > 0.0:
					var worst := 0.0
					var mid := SoapProps.paw_mid(i)
					for v in verts:
						var on: Vector3 = SoapProps.surface(i, v - mid)[0]
						worst = maxf(worst, absf(v.distance_to(mid) - on.distance_to(mid)))
					if worst > lift * 2.0 + 1e-4:
						problems.append("paw %d dirt %.0f at %.1f: a corner %.4f off the fur" % [i, kind, share, worst])
			if not (counts[0] > counts[1] and counts[1] > counts[2]):
				problems.append("paw %d dirt %.0f: %s corners at 1 / 0.3 / 0" % [i, kind, str(counts)])
		if SoapProps.smears_mesh(i, SoapModel.GERMS, 1.0).get_aabb().size.length() > 0.01:
			problems.append("the germs drawn on paw %d" % i)
	if SoapProps.BLOTCHES.size() < 1 or SoapProps.BLOTCHES.size() > 2 or SoapProps.SPECKS.size() < 1 or SoapProps.SPECKS.size() > 2:
		problems.append("%d blotches, %d specks a paw" % [SoapProps.BLOTCHES.size(), SoapProps.SPECKS.size()])
	for blotch: Array in SoapProps.BLOTCHES:
		if float(blotch[1]) * SoapProps.CAT_SIZE < 0.035 or float(blotch[2]) > 0.7:
			problems.append("a blotch not big and long: %s" % str(blotch))
	for speck: Array in SoapProps.SPECKS:
		if float(speck[1]) * SoapProps.CAT_SIZE > 0.01:
			problems.append("a speck not tiny: %s" % str(speck))
	if SoapProps.SOIL.get_luminance() < 0.25 or SoapProps.SOIL.get_luminance() > 0.55:
		problems.append("soil luminance %.2f" % SoapProps.SOIL.get_luminance())
	expect.call(problems.is_empty(), "soap cat: the bread cat (the lab's one cat, no drawn hands) stands behind the basin right of the view's middle with its paws over it at both ends of the rub; each arm to its own side, the paws side by side with a gap, never crossed, each upright about its arm (no wrist bent in); flat soft smears on its paws (a blotch or two, a speck or two, middle brown) that get fewer as the dirt goes, none for the germs",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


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
	if ExperimentRegistry.shown_cards(definition, 0) != ["hands"] or ExperimentRegistry.shown_cards(definition, 2) != ["germs"]:
		problems.append("cards %s / %s" % [str(ExperimentRegistry.shown_cards(definition, 0)), str(ExperimentRegistry.shown_cards(definition, 2))])
	var seen := {}
	var collect := func() -> void:
		var words := lab.observations()
		for key: String in words:
			var value: Variant = words[key]
			seen[value] = true
			if not value is String or str(value) == "" or digits.search(str(value)) != null:
				problems.append("%s: %s" % [key, str(value)])
	for stage in 3:
		for wash: String in ["water", "soap"]:
			lab.set_game_stage(stage, stage, false)
			lab.set_control("wash", wash)
			collect.call()
			_rub(lab, 0.6, RUB_SPEED, false)
			collect.call()
			lab.manipulation_placed(SoapLab.HANDS_ID, lab.knobs[SoapLab.HANDS_ID].global_transform)
			collect.call()
			_rub(lab, 6.0)
			collect.call()
	if seen.size() < 12:
		problems.append("only %d different words" % seen.size())
	expect.call(problems.is_empty(), "soap: no number on the screen (the observations are words, no units; the card is the hands, the germs on stage 3)", "; ".join(problems))
	lab.queue_free()
	await tree.process_frame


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
		var half := SoapProps.BASIN * 0.5
		for corner: Vector3 in [Vector3(-half.x, 0.0, half.z), Vector3(half.x, 0.0, half.z), Vector3(-half.x, SoapProps.BASIN.y, -half.z), Vector3(half.x, SoapProps.BASIN.y, -half.z)]:
			inside.call(at.call(SoapProps.BASIN_AT + corner), "the basin")
		for x: float in [-SoapProps.RUB_HALF, SoapProps.RUB_HALF]:
			inside.call(at.call(SoapProps.upper_point(x) + Vector3(0.0, 0.15, 0.0)), "the hands knob")
			for p: Vector3 in SoapProps.paw_points(x):
				inside.call(at.call(p), "the cat's paw")
		inside.call(at.call(SoapProps.SPOUT_TIP + Vector3(0.0, 0.1, 0.0)), "the spout")
		inside.call(at.call(SoapProps.DISH_AT + Vector3(0.0, 0.25, 0.0)), "the soap")
		inside.call(at.call(SoapGame.BOX_AT + Vector3(SoapGame.BOX_SIZE.x * 0.5, SoapGame.BOX_SIZE.y * 0.5, 0.0)), "the soap box")
		for corner: Vector3 in [Vector3(-1.0, 0.0, 0.0), Vector3(1.0, 0.0, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, -1.0, 0.0)]:
			inside.call(at.call(SoapProps.LENS_AT + corner * SoapProps.LENS_R * SoapProps.LENS_SCALE), "the magnifier window")
		var b := lab.props.cat.bounds()
		inside.call(at.call(b.position + Vector3(b.size.x * 0.5, b.size.y, b.size.z * 0.5)), "the cat's head")
		# The magnifier window (and the germs in it) big and hidden by nothing (2026-12-06 user: the box
		# and its crate hid the germs): on screen it overlaps none of the soap box (shut, at the top of its
		# hop; only once the germs are gone does its lid open and the piece rise in front), its crate, the
		# cat (at both ends of the rub), the spout or the basin.
		var r := SoapProps.LENS_R * SoapProps.LENS_SCALE
		var lens := _screen_rect(at, AABB(SoapProps.LENS_AT - Vector3(r, r, 0.1), Vector3(2.0 * r, 2.0 * r, 0.2)))
		if lens.size.y < LENS_MIN_H:
			problems.append("%s: the magnifier window %.2f of the view high" % [str(size), lens.size.y])
		var others := {"the soap box": AABB(SoapGame.BOX_AT - SoapGame.BOX_SIZE * 0.5, SoapGame.BOX_SIZE + Vector3(0.0, SoapGame.HOP, 0.0)),
			"the crate": AABB(SoapProps.CRATE_AT - Vector3(SoapProps.CRATE.x, 0.0, SoapProps.CRATE.z) * 0.5, SoapProps.CRATE),
			"the spout": AABB(Vector3(SoapProps.SPOUT_TIP.x, 0.0, SoapProps.SPOUT_TIP.z - 0.45), Vector3(SoapProps.SPOUT_FROM.x - SoapProps.SPOUT_TIP.x, SoapProps.SPOUT_TIP.y + 0.07, 0.55)),
			"the basin": AABB(SoapProps.BASIN_AT - Vector3(SoapProps.BASIN.x, 0.0, SoapProps.BASIN.z) * 0.5, SoapProps.BASIN)}
		for x: float in [-SoapProps.RUB_HALF, 0.0, SoapProps.RUB_HALF]:
			lab.hand_x = x
			lab._redraw()
			others["the cat at %.2f" % x] = lab.props.cat.bounds()
		lab.hand_x = 0.0
		lab._redraw()
		# (In pixels: the window is a disc; another thing's screen rectangle may not reach into it.)
		var centre := lens.get_center() * size
		var radius := lens.size.y * size.y * 0.5
		for what: String in others:
			var rect := _screen_rect(at, others[what])
			var near := centre.clamp(rect.position * size, rect.end * size)
			if near.distance_to(centre) < radius:
				problems.append("%s: %s over the magnifier window (%.0f px into it)" % [str(size), what, radius - near.distance_to(centre)])
		host.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "soap in view: the basin, the hands knob and the cat's paws at both ends of the rub, the spout, the soap, the soap box, the magnifier window and the bread cat between the top band and the bottom; the magnifier window big and overlapping nothing on screen (the soap box, its crate, the cat, the spout, the basin) (phone, desktop and tablet)",
		"; ".join(problems.slice(0, 8)))


## The screen rectangle (share of the view) round box `b`'s eight corners seen through `at`.
static func _screen_rect(at: Callable, b: AABB) -> Rect2:
	var r := Rect2(at.call(b.position), Vector2.ZERO)
	for k in 8:
		r = r.expand(at.call(b.get_endpoint(k)))
	return r


func check_pictures() -> void:
	var canvas := Control.new()
	canvas.size = Vector2(190.0, 100.0)
	tree.root.add_child(canvas)
	var drawn := []
	var predict_kinds := ["oil_water", "oil_soap"]
	var pick_kinds := ["wash_water", "wash_soap"]
	for kind: String in predict_kinds + pick_kinds + ["soap_grain"]:
		var shapes := ExplainPictures.shapes
		var failed := ExplainPictures.failed
		var draw := func() -> void:
			if kind in predict_kinds:
				PredictPictures.draw(canvas, kind)
			elif kind in pick_kinds:
				PickPictures.draw(canvas, kind)
			else:
				ExplainPictures.draw_card(canvas, kind, Rect2(Vector2.ZERO, canvas.size))
			drawn.append(kind)
		canvas.draw.connect(draw)
		canvas.queue_redraw()
		await tree.process_frame
		canvas.draw.disconnect(draw)
		if kind == "soap_grain" and (ExplainPictures.shapes - shapes < 60 or ExplainPictures.failed != failed):
			drawn.append("soap_grain: %d shapes, %d failed" % [ExplainPictures.shapes - shapes, ExplainPictures.failed - failed])
	canvas.queue_free()
	var listed := predict_kinds.all(func(k: String) -> bool: return k in PredictPictures.KINDS) and pick_kinds.all(func(k: String) -> bool: return k in PickPictures.KINDS) \
		and "soap_grain" in ExplainPictures.KINDS
	expect.call(listed and drawn == predict_kinds + pick_kinds + ["soap_grain"], "soap pictures: the question's two pictures, the two wash buttons and the soap-grain card are listed and draw", str(drawn))


func check_spot() -> void:
	var curie := Island.by_id("curie")
	var problems := []
	if str(curie.order[5]) != ID or ExperimentRegistry.find(ID).is_empty():
		problems.append("soap is not curie's sixth spot as an experiment")
	var own := ArtKit.builder()
	MapLandmarks.add(own, ID, Transform3D())
	var other := ArtKit.builder()
	MapLandmarks.add(other, "no-such-spot", Transform3D())
	if own.vertex_count() <= other.vertex_count():
		problems.append("the map shows the unknown spot's ball on a post")
	expect.call(problems.is_empty(), "soap: the curie island's sixth spot is an experiment with its own map landmark (a wash basin, a spout, soap and bubbles)", "; ".join(problems))


## First visit: 야옹이, Dugi, Puppy's clue, Dugi's explanation, then the question; later visits: Dugi's
## explanation alone.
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
		told.append([line.speaker, line.face])
		round.clue_opened()
		round.clue_read()
	var first_ok := told == [["yaongi", "worried"], ["dugi", "explain"], ["puppy", "thinking"], ["dugi", "explain"]] \
		and round.phase() == MissionRound.Phase.ASKING
	var again := MissionRound.new(definition, store)
	again.start()
	again.open(true)
	var later := []
	while again.phase() == MissionRound.Phase.CLUE and later.size() < 10:
		later.append(str(again.clue_to_open().text))
		again.clue_opened()
		again.clue_read()
	Story.enabled = was
	expect.call(first_ok and later == [MissionRound.intro(definition).text],
		"soap opening: first visit 야옹이, Dugi, Puppy's clue, Dugi's explanation, then the question; later visits his explanation alone",
		"%s / %s" % [str(told), str(later)])


func check_piece() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var game: SoapGame = lab.game
	var problems := []
	if game.piece_state != "held" or game.piece.global_position.distance_to(SoapGame.BOX_AT) > 0.05 or game.lid.rotation.x != 0.0:
		problems.append("not in the shut soap box at the start")
	game.show_stage(1, 1, true)
	game.show_stage(2, 2, true)
	for i in 40:
		await tree.process_frame
	if game.piece_state != "held" or game.piece.global_position.distance_to(SoapGame.BOX_AT) > 0.05 or game.lid.rotation.x != 0.0:
		problems.append("after two stamps: %s" % game.piece_state)
	game.show_stage(-1, 3, true)
	var frames := 0
	while game.piece_state != "out" and frames < 600:
		await tree.process_frame
		frames += 1
	if game.piece_state != "out" or game.piece.global_position.distance_to(lab.props.cat.global_position) > 2.5 or game.lid.rotation.x > -1.0:
		problems.append("after the last stamp: %s at %s, lid %.2f" % [game.piece_state, str(game.piece.global_position), game.lid.rotation.x])
	if not game.take_piece() is Vector3:
		problems.append("not taken")
	var again := _lab()
	tree.root.add_child(again)
	await tree.process_frame
	again.game.show_stage(-1, 3, false)
	if (again.game as SoapGame).take_piece() != null:
		problems.append("a finished spot still has a piece")
	expect.call(problems.is_empty(), "soap piece: shut in the soap box until the last stamp, then the lid opens and it rises and jumps down in front of the bread cat; a finished spot has no piece",
		"; ".join(problems))
	lab.queue_free()
	again.queue_free()
	await tree.process_frame
