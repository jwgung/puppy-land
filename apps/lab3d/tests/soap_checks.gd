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
##   paw follows the knob, rolling the way it goes;
## - the paw (one big cat paw, no arm, its palm and pads to the camera, laid out as a paw print) with
##   flat smears on its front; the bread cat in its bag watching beside the basin;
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
## The main pad's area before 2026-12-01 (m^2: its three lobes, 0.12 x 0.09 at (0, -0.03) and 0.095 x
## 0.075 at (+-0.085, -0.1)): the new one-piece pad is at least 1.5 times it.
const OLD_PAD_AREA := 0.0617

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
	await check_paws()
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
		[0, "water", 2.0, true, false], [0, "water", 0.5, false, true], [0, "soap", 2.0, false, true],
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
	_rub(lab, 2.0, RUB_SPEED, false)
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
	_rub(lab, 2.0)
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
		problems.append("the paw is not where the finger has it (%.4f m off)" % _paws_off(props, lab.hand_x))
	lab.manipulation_placed(SoapLab.HANDS_ID, lab.knobs[SoapLab.HANDS_ID].global_transform)
	if lab.hand_x != 0.0 or _paws_off(props, 0.0) > 1e-3:
		problems.append("let go, the paw did not go back to the middle")
	# The paw goes the knob's way as far as it, its top rolling that way (up to PAW_ROLL): it rubs.
	for x: float in [-SoapProps.RUB_HALF, SoapProps.RUB_HALF]:
		lab.hand_x = x
		lab._redraw()
		var moved := props.paw.position - SoapProps.UPPER_AT
		var top := props.paw.basis * Vector3.UP
		var roll := atan2(-top.x, top.y)
		if _paws_off(props, x) > 1e-3 or absf(moved.x - x) > 1e-4 or absf(moved.y) > 1e-4 or signf(top.x) != signf(x) \
				or absf(absf(roll) - SoapProps.PAW_ROLL) > 0.02:
			problems.append("knob at %.2f: the paw moved %s, rolled %.1f deg" % [x, str(moved), rad_to_deg(roll)])
	lab.hand_x = 0.0
	lab._redraw()
	expect.call(problems.is_empty(), "soap places: soil, butter, germs (the magnifier window) per stage; the rub arrow until the first rub; the dirt shrinks as it is rubbed; a cleared stage keeps its clean hands until the reset; the lather and the soap's bubbles only with soap; the paw follows the finger (rolling the way it goes) and goes back to the middle",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## How far (m) the paw is from where the knob at `x` puts it.
static func _paws_off(props: SoapProps, x: float) -> float:
	return props.paw.position.distance_to(SoapProps.upper_point(x))


## The paw: one big cat front paw (no arm), toe to toe about a third of the basin's width, over the
## water inside the basin's walls at both ends of the rub. Its palm faces the front camera (the palm's
## normal, local +z, within 20 deg of the way to the camera's eye; the main pad's and every bean's
## front within 25 deg, the main pad's bumps within 40), its parts where a paw print has them: four toes above the palm along an arc, outer ones
## lower, the main pad low in the palm's middle, a bean on each toe; every pad stands out of the fur in
## front (its front farther out than the fur's there). The main pad is one piece, a cat's: narrow at the
## top and wide at the bottom, its bumps' middles inside its oval and touching each other (no seam), at
## least 1.5 times the old three-lobe pad's area (OLD_PAD_AREA); no cream under it to show through. The smears lie flat on the paw's front (every
## corner SMEAR_LIFT .. twice it over the fur or pads, no lumps), get fewer and smaller as the dirt
## goes, none for the germs. The bread cat watches in its bag (the default look, standing free), clear
## of the basin and the paw.
func check_paws() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var problems := []
	var props: SoapProps = lab.props
	var cats := lab.find_children("*", "CatActor", true, false)
	if cats.size() != 1 or cats[0] != props.cat or props.cat.mode != "free" or not lab.find_children("*", "CatCrates", true, false).is_empty() \
			or props.cat.look.footprint != BreadCat.new().footprint:
		problems.append("the cat: %d, mode %s" % [cats.size(), props.cat.mode])
	var half := SoapProps.BASIN * 0.5
	var basin_box := AABB(SoapProps.BASIN_AT - Vector3(half.x, 0.0, half.z), SoapProps.BASIN)
	var fur := props.paw.get_node("Fur") as MeshInstance3D
	if props.cat.bounds().intersects(basin_box) or props.cat.bounds().intersects(fur.global_transform * fur.get_aabb()):
		problems.append("the cat over the basin or the paw")
	var eye := IslandCast.front_eye(_definition().camera)
	for x: float in [-SoapProps.RUB_HALF, 0.0, SoapProps.RUB_HALF]:
		lab.hand_x = x
		lab._redraw()
		var box := fur.global_transform * fur.get_aabb()
		if box.size.x < SoapProps.BASIN.x / 3.0 * 0.9 or box.position.y < SoapProps.BASIN.y + 0.03 \
				or box.position.x < basin_box.position.x + SoapProps.BASIN_WALL or box.end.x > basin_box.end.x - SoapProps.BASIN_WALL \
				or box.position.z < basin_box.position.z + SoapProps.BASIN_WALL or box.end.z > basin_box.end.z - SoapProps.BASIN_WALL:
			problems.append("knob %.2f: the paw %s (basin %s)" % [x, str(box), str(basin_box)])
		var to_eye := (eye - props.paw.global_position).normalized()
		var palm := props.paw.global_basis * Vector3.BACK
		if palm.dot(to_eye) < cos(deg_to_rad(20.0)):
			problems.append("knob %.2f: the palm faces %s, the camera is %s" % [x, str(palm), str(to_eye)])
		# The pads' fronts (what is in front at each pad's middle): the main pad's oval and the beans
		# within 25 deg, its bumps (their middles near the oval's rounded edge) within 40.
		for p: Array in SoapProps.pad_shapes():
			var c: Vector3 = p[0]
			var n: Vector3 = props.paw.global_basis * ((SoapProps.front(c.x, c.y)[1]) as Vector3)
			var most := 40.0 if p in SoapProps.PAD_BUMPS else 25.0
			if n.dot(to_eye) < cos(deg_to_rad(most)):
				problems.append("knob %.2f: a pad at %s faces away (%s)" % [x, str(c), str(n)])
	lab.hand_x = 0.0
	lab._redraw()
	# A paw print's layout: toes above the palm, the outer ones lower, left to right; the main pad low on
	# the palm; each pad in front of the fur under it.
	var toes := SoapProps.toe_shapes()
	var palm_shape: Array = SoapProps.PALM
	for k in 4:
		var c: Vector3 = toes[k][0]
		if c.y <= (palm_shape[0] as Vector3).y + 0.1 or (k > 0 and c.x <= (toes[k - 1][0] as Vector3).x):
			problems.append("toe %d at %s" % [k, str(c)])
	if (toes[0][0] as Vector3).y >= (toes[1][0] as Vector3).y or (toes[3][0] as Vector3).y >= (toes[2][0] as Vector3).y:
		problems.append("the outer toes not lower")
	var main: Array = SoapProps.PAD_MAIN
	var mc: Vector3 = main[0]
	var mr: Vector3 = main[1]
	if mc.y >= (palm_shape[0] as Vector3).y or absf(mc.x) > 1e-6:
		problems.append("the main pad not low in the palm's middle")
	var bumps: Array = SoapProps.PAD_BUMPS
	for k in bumps.size():
		var bc: Vector3 = bumps[k][0]
		var br: Vector3 = bumps[k][1]
		if pow((bc.x - mc.x) / mr.x, 2.0) + pow((bc.y - mc.y) / mr.y, 2.0) >= 1.0 or bc.y >= mc.y:
			problems.append("bump %d not on the oval's lower part" % k)
		if k > 0 and (bc.x - (bumps[k - 1][0] as Vector3).x) >= br.x + (bumps[k - 1][1] as Vector3).x:
			problems.append("bumps %d and %d apart" % [k - 1, k])
	var shapes := SoapProps.main_pad_shapes()
	var widths := []
	for y: float in [mc.y + mr.y * 0.75, mc.y - mr.y * 0.7]:
		var xs := []
		for i in 801:
			var x := -0.4 + i * 0.001
			for sh: Array in shapes:
				if pow((x - (sh[0] as Vector3).x) / (sh[1] as Vector3).x, 2.0) + pow((y - (sh[0] as Vector3).y) / (sh[1] as Vector3).y, 2.0) < 1.0:
					xs.append(x)
					break
		widths.append(xs.max() - xs.min() if not xs.is_empty() else 0.0)
	if widths[0] >= widths[1] * 0.6:
		problems.append("the main pad not narrow at the top (%s)" % str(widths))
	var area := 0.0
	for i in 400:
		for j in 400:
			var q := Vector2(-0.4 + i * 0.002, -0.4 + j * 0.002)
			for sh: Array in shapes:
				if pow((q.x - (sh[0] as Vector3).x) / (sh[1] as Vector3).x, 2.0) + pow((q.y - (sh[0] as Vector3).y) / (sh[1] as Vector3).y, 2.0) < 1.0:
					area += 0.002 * 0.002
					break
	if area < OLD_PAD_AREA * 1.5:
		problems.append("the main pad's area %.4f (old %.4f)" % [area, OLD_PAD_AREA])
	if SoapProps.fur_shapes().size() != 2 + 4:
		problems.append("fur shapes %d (a cream patch?)" % SoapProps.fur_shapes().size())
	for p: Array in SoapProps.pad_shapes():
		var c: Vector3 = p[0]
		var on_fur: Variant = SoapProps.front_of(SoapProps.fur_shapes(), c.x, c.y)
		var on_all: Array = SoapProps.front(c.x, c.y)
		if on_fur == null or (on_all[0] as Vector3).z <= ((on_fur as Array)[0] as Vector3).z + 0.005:
			problems.append("the pad at %s not in front of the fur" % str(c))
	for kind: float in [SoapModel.SOIL, SoapModel.BUTTER]:
		var counts := []
		for share: float in [1.0, 0.3, 0.0]:
			var verts: PackedVector3Array = SoapProps.smears_mesh(kind, share).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			counts.append(verts.size())
			if share > 0.0:
				var worst := 0.0
				for v in verts:
					var on: Vector3 = SoapProps.front(v.x, v.y)[0]
					worst = maxf(worst, absf(v.z - on.z))
				if worst > SoapProps.SMEAR_LIFT * 2.0 + 1e-4:
					problems.append("dirt %.0f at %.1f: a corner %.4f off the paw" % [kind, share, worst])
		if not (counts[0] > counts[1] and counts[1] > counts[2]):
			problems.append("dirt %.0f: %s corners at 1 / 0.3 / 0" % [kind, str(counts)])
	if SoapProps.smears_mesh(SoapModel.GERMS, 1.0).get_aabb().size.length() > 0.01:
		problems.append("the germs drawn on the paw")
	# The smears are a few big long soft blotches and two or three tiny specks (not dots all over: a
	# cookie); soil a middle brown, not black.
	if SoapProps.BLOTCHES.size() < 3 or SoapProps.BLOTCHES.size() > 4 or SoapProps.SPECKS.size() > 3:
		problems.append("%d blotches, %d specks" % [SoapProps.BLOTCHES.size(), SoapProps.SPECKS.size()])
	for blotch: Array in SoapProps.BLOTCHES:
		if float(blotch[1]) < 0.06 or float(blotch[2]) > 0.7:
			problems.append("a blotch not big and long: %s" % str(blotch))
	for speck: Array in SoapProps.SPECKS:
		if float(speck[1]) > 0.025:
			problems.append("a speck not tiny: %s" % str(speck))
	if SoapProps.SOIL.get_luminance() < 0.25 or SoapProps.SOIL.get_luminance() > 0.55:
		problems.append("soil luminance %.2f" % SoapProps.SOIL.get_luminance())
	expect.call(problems.is_empty(), "soap paw: one big cat paw (a third of the basin, no arm) over the water at both ends of the rub, its palm, main pad and beans facing the camera, laid out as a paw print, the pads in front of the fur; a few big soft blotches (middle brown soil, a few tiny specks) flat on its front that get fewer as the dirt goes, none for the germs; the bread cat in its bag watches clear of the basin and the paw",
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
			inside.call(at.call(SoapProps.upper_point(x) + Vector3(0.0, 0.3, 0.0)), "the hands knob")
			for p: Vector3 in SoapProps.paw_points(x):
				inside.call(at.call(p), "the paw's edge")
		inside.call(at.call(SoapProps.SPOUT_TIP + Vector3(0.0, 0.1, 0.0)), "the spout")
		inside.call(at.call(SoapProps.DISH_AT + Vector3(0.0, 0.25, 0.0)), "the soap")
		inside.call(at.call(SoapGame.BOX_AT + Vector3(SoapGame.BOX_SIZE.x * 0.5, SoapGame.BOX_SIZE.y * 0.5, 0.0)), "the soap box")
		for corner: Vector3 in [Vector3(-1.0, 0.0, 0.0), Vector3(1.0, 0.0, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, -1.0, 0.0)]:
			inside.call(at.call(SoapProps.LENS_AT + corner * SoapProps.LENS_R), "the magnifier window")
		var b := lab.props.cat.bounds()
		inside.call(at.call(b.position + Vector3(b.size.x * 0.5, b.size.y, b.size.z * 0.5)), "the cat's head")
		host.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "soap in view: the basin, the hands knob and the paw at both ends of the rub, the spout, the soap, the soap box, the magnifier window and the bread cat between the top band and the bottom (phone, desktop and tablet)",
		"; ".join(problems.slice(0, 8)))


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
	if curie.playable():
		problems.append("the island opened with the labs so far")
	var own := ArtKit.builder()
	MapLandmarks.add(own, ID, Transform3D())
	var other := ArtKit.builder()
	MapLandmarks.add(other, "no-such-spot", Transform3D())
	if own.vertex_count() <= other.vertex_count():
		problems.append("the map shows the unknown spot's ball on a post")
	expect.call(problems.is_empty(), "soap: the curie island's sixth spot is an experiment with its own map landmark (a wash basin, a spout, soap and bubbles); the island stays in the making", "; ".join(problems))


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
