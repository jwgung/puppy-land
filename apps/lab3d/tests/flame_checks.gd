## 불꽃 색 (#167, 2026-12-03; Curie Island's twelfth spot, the big scene):
## - the data: a valid definition, a curie island lab, the three powder buttons (code-drawn jar pictures, no substance names,
##   one row on every stage), the spoon a tap; the question's pictures are code drawn; Dugi has no card (the doc has none);
## - the Korean lines are docs/islands/curie-lines.md section 12 word for word (야옹이 happy and worried, Dugi's caution with
##   the "(주의) " lead and his flame-colour line, the question, the riddle, the three stages: no wrong-button line where
##   the doc has "—", the guardian's note); the mission doc's section 12 has the same buttons; the substances' names
##   (sodium, strontium) are in the guardian's note only; Puppy's lines are short with no science words, digits or
##   symbols; every Korean line is 반말; English has every line;
## - the model: deterministic; the textbook (each powder's light: sodium's 589 nm yellow, copper's green, strontium's red, by
##   the visible spectrum's colour bands); the tasks (a change of colour, the mystery flame's match, the order);
## - the judging (MissionRound on the real lab): yellow with salt (stage 1), the green flame's powder (stage 2), yellow,
##   green, red in turn (stage 3; out of turn starts again); the wrong button and the misses say Puppy's lines; the
##   conditions locked while a pour is under way, the order kept across the powders picked in between;
## - the hand (the shell's Manipulator): a tap on the spoon pours;
## - the motion (the plan's criteria): the fire always flickers and embers always rise; a powder's colour climbs the flame
##   from the foot without a jump, the flare dies away, sparks fly; the spoon tips without a jump; the cat cheers, tilts its
##   head at the mystery flame and a miss; the lanterns light in order and sway; the lens comes together a step a stamp,
##   lights and the fire turns rainbow;
## - the fire's shader keeps the candle's defaults (the 불이 타려면 lab unchanged);
## - the finished round, the draw and particle budgets, no number on the screen, the screen's buttons, what matters in view
##   on the phone, the desktop and the tablet, the spot (the island still in the making), the pictures, the opening, the
##   piece in the lens.
extends RefCounted

const ID := "flame"
const LINES_PATH := "res://../../docs/islands/curie-lines.md"
const MISSIONS_PATH := "res://../../docs/islands/curie-missions.md"
const FIRE_SHADER := "res://experiments/fire/fire_flame.gdshader"
const VIEW_3D := "res://scripts/shell/view_3d.gd"
const UI_THEME := "res://scripts/app/ui_theme.gd"
const EXPERIMENT_SCREEN := "res://scripts/shell/experiment_screen.gd"
const WARNING := "(주의) "
const NO_LINE := "—"
const VIEW_SIZE := Vector2(1152, 720)
const PHONE := Vector2(1560, 720)
const TABLET := Vector2(1152, 720)
const DESKTOP := Vector2(1280, 720)
const EDGE := 0.03
const BOTTOM_FREE := 0.8
const TOP_FREE := 0.38
const TOP_BUTTONS := 0.12
## The cat stands high on its crates at the fire's left (the approved mockup): its head stays below the mission's line.
const MISSION_LINE := 0.25
const LEFT_BAND := 680.0
const LINE_MAX := 24
const STEP := 1.0 / 60.0
## The seconds of one pour (the spoon tips, the powder lands, the spoon is level again) and a moment more.
const POUR_S := 3.1
## The budgets: the lab's draws (art-direction.md 8 asks 16; a lab with the bread cat, its crates and a piece game is over
## it: the 불이 타려면 lab 23, the bubble lab 24), the MultiMeshes and their instances, the props' own vertices.
const DRAWS_MAX := 22
const MULTIMESHES_MAX := 3
const INSTANCES_MAX := 44
const PROP_VERTICES_MAX := 15000
## The lens: LensArt's eleven wedges (the island's piece art, the approved mockup's) with their outlines, one vertex per place
## and colour (FlameGame.wedge_meshes), the halo and the beams.
const LENS_VERTICES_MAX := 60000
## A still fire flickers at least this much (the tallest tongue's scale between two moments); the biggest change of the
## climbing colour and of the spoon's tilt in one frame.
const FLICKER_MIN := 0.002
const TILT_STEP_MAX := 0.12
## The substances' names (the guardian's note only).
const NAMES := ["나트륨", "스트론튬"]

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
	check_fire_shader()
	await check_judging()
	await check_lock()
	await check_hand()
	await check_motion()
	await check_cat()
	await check_lamps()
	await check_lens()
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


func _lab() -> FlameLab:
	var lab := FlameLab.new()
	lab.definition = ExperimentDefinition.new(_definition())
	return lab


## A lab in the tree at stage `stage` (0..2) with powder `cond`, the run reset.
func _lab_at(stage: int, cond: String) -> FlameLab:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	_at(lab, stage, cond)
	return lab


static func _m(lab: FlameLab) -> FlameModel:
	return lab.model as FlameModel


static func _at(lab: FlameLab, stage: int, cond: String) -> void:
	lab.set_game_stage(stage, stage, false)
	lab.set_control(FlameLab.COND_CONTROL, cond)
	lab.reset_run()


## Plays `lab` for `seconds` by hand: its physics step and its frame, one fixed step at a time (no engine frames pass).
static func _play(lab: FlameLab, seconds: float) -> void:
	for k in int(round(seconds / STEP)):
		lab._physics_process(STEP)
		lab._process(STEP)


## The child picks `cond` (as the screen's button: a condition, the run restarts) and taps the spoon; the pour plays out.
static func _pour(lab: FlameLab, cond: String) -> void:
	if str(lab.control_value(FlameLab.COND_CONTROL)) != cond:
		lab.set_control(FlameLab.COND_CONTROL, cond)
	lab.hold_started(FlameLab.SPOON_ID)
	lab.hold_ended(FlameLab.SPOON_ID)
	_play(lab, POUR_S)


# --- the data -------------------------------------------------------------------------------------

func check_data() -> void:
	var definition := _definition()
	var problems := []
	if definition.is_empty():
		expect.call(false, "flame: the definition loads", "not found")
		return
	problems.append_array(ExperimentRegistry.validate(definition))
	var island := ExperimentRegistry.island_labs("curie").map(func(d: Dictionary) -> String: return str(d.id))
	if not ID in island or ExperimentRegistry.island_of(ID) != "curie":
		problems.append("curie's labs %s" % str(island))
	if ExperimentRegistry.load_all().any(func(d: Dictionary) -> bool: return d.id == ID):
		problems.append("listed with the first island's labs")
	var picks: Array = definition.kid.picks.cond
	if picks.map(func(p: Dictionary) -> String: return str(p.value)) != ["salt", "copper", "firework"] \
			or picks.map(func(p: Dictionary) -> String: return str(p.label)) != ["소금", "구리 가루", "불꽃놀이 가루"] \
			or picks.map(func(p: Dictionary) -> String: return str(p.picture)) != FlamePictures.PICK_KINDS \
			or picks.any(func(p: Dictionary) -> bool: return not p.picture in PickPictures.KINDS):
		problems.append("the powder buttons %s" % str(picks))
	var objects: Array = definition.manipulation.objects
	if objects.size() != 1 or objects[0].id != FlameLab.SPOON_ID or not objects[0].get("hold", false) or objects[0].get("guide", "") != "tap":
		problems.append("the hand: %s" % str(objects))
	for choice: Dictionary in definition.predict.choices:
		if not choice.picture in PredictPictures.KINDS or not choice.picture in FlamePictures.PREDICT_KINDS:
			problems.append("question picture %s" % choice.picture)
	if ExplainPictures.KINDS.any(func(k: String) -> bool: return k.begins_with("flame")) or MissionRound.intro_lines(definition).any(func(l: Dictionary) -> bool: return str(l.get("picture", "")) != ""):
		problems.append("a card for Dugi (the doc has none)")
	if PieceArt.of_experiment(ID) != PieceArt.of_island("curie") or PieceArt.slot_of(ID) < Island.LENS_PIECES:
		problems.append("its piece is %s, slot %d (the lighthouse's flame)" % [PieceArt.of_experiment(ID), PieceArt.slot_of(ID)])
	for stage in 3:
		var groups := ConditionPicks.groups(definition, stage)
		if groups.size() != 1 or groups[0].control != FlameLab.COND_CONTROL or (groups[0].presets as Array).size() != 3:
			problems.append("stage %d shows %s" % [stage + 1, str(groups.map(func(g: Dictionary) -> String: return g.control))])
	for id: String in FlameLab.POWDER_OF:
		if not definition.controls[0].options.any(func(o: Dictionary) -> bool: return o.id == id):
			problems.append("powder %s is not an option" % id)
	expect.call(problems.is_empty(), "flame: a valid definition, a curie island lab, the three powder buttons (소금 / 구리 가루 / 불꽃놀이 가루, code-drawn jars, one row on every stage), the spoon a tap; code-drawn question pictures, no card for Dugi; the lighthouse's flame as its piece",
		"; ".join(problems))


## The section "## 12. 불꽃 색 (큰 장면)" of the lines doc: its numbered lines [who, face, text, picture], the question, the
## riddle, the stage table's rows (cells) and the guardian's note.
func _doc_section() -> Dictionary:
	var text := FileAccess.get_file_as_string(LINES_PATH)
	var start := text.find("## 12. 불꽃 색")
	var end := text.find("\n## ", start + 4)
	var out := {"lines": [], "rows": [], "question": {}, "text": "", "note": ""}
	if start < 0:
		return out
	out.text = text.substr(start, (end if end >= 0 else text.length()) - start)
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
		elif line.begins_with("- 보호자 노트:"):
			out.note = line.trim_prefix("- 보호자 노트:").strip_edges()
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
			if got.speaker != who.get(want[0], "?") or got.face != faces.get(want[1], "?") or got.text != text or str(got.get("picture", "")) != "" or want[3]:
				problems.append("line %d: %s/%s '%s' (doc %s)" % [i + 1, got.speaker, got.face, got.text, str(want)])
	var predict := MissionRound.predict(definition)
	var q: Dictionary = doc.question
	var labels: Array = predict.choices.map(func(c: Dictionary) -> String: return str(c.label))
	var answer: int = predict.choices.map(func(c: Dictionary) -> String: return str(c.id)).find(str(predict.answer))
	if predict.question != q.get("text") or predict.get("question_face") != faces.get(q.get("face")) or labels != q.get("choices") \
			or predict.reason != q.get("reason") or predict.bridge != q.get("bridge") or answer != q.get("answer"):
		problems.append("the question %s (doc %s)" % [str(predict), str(q)])
	if Story.map_clue(definition) != doc.get("riddle") or Story.clue(definition) != "":
		problems.append("the riddle '%s' (doc '%s'), a clue '%s' (the doc has none)" % [Story.map_clue(definition), doc.get("riddle"), Story.clue(definition)])
	var stages: Array = definition.missions.stages
	if doc.rows.size() != 3:
		problems.append("%d doc rows" % doc.rows.size())
	else:
		for i in 3:
			var stage: Dictionary = stages[i]
			var got := [str(i + 1), stage.text, stage.say, stage.win, stage.miss, str(stage.get("miss_conditions", NO_LINE))]
			if got != doc.rows[i]:
				problems.append("stage %d %s (doc %s)" % [i + 1, str(got), str(doc.rows[i])])
	var learn := str(definition.note.get("learn", ""))
	if doc.note == "" or not learn.begins_with(doc.note):
		problems.append("the guardian's note '%s' (doc '%s')" % [learn.left(60), doc.note])
	expect.call(problems.is_empty(), "flame: the Korean lines are curie-lines.md 12 word for word (야옹이 happy and worried, Dugi's caution with the \"(주의) \" lead and his flame-colour line, the question, the riddle, the three stages with no wrong-button line where the doc has —, the guardian's note) with its faces",
		"; ".join(problems))


## curie-missions.md 12: the buttons' words (소금 / 구리 가루 / 불꽃놀이 가루), stage 1's condition, no bold science word (the
## section names none); the substances' names only in the guardian's note (never in what the child reads or hears).
func check_missions_doc() -> void:
	var text := FileAccess.get_file_as_string(MISSIONS_PATH)
	var start := text.find("### 12. 불꽃 색")
	var end := text.find("\n## ", start + 4)
	var section := text.substr(start, (end if end >= 0 else text.length()) - start)
	var rows := []
	for raw in section.split("\n"):
		var line := raw.strip_edges()
		if line.begins_with("| ") and line.substr(2, 1).is_valid_int():
			rows.append(Array(line.split("|")).slice(1, -1).map(func(c: String) -> String: return c.strip_edges()))
	var definition := _definition()
	var intro := str(definition.kid.intro) + " ".join(definition.kid.intro_more.map(func(l: Dictionary) -> String: return str(l.text)))
	var marks := RegEx.create_from_string("\\*\\*([^*]+)\\*\\*").search_all(intro)
	var problems := []
	for label: String in ["소금", "구리 가루", "불꽃놀이 가루"]:
		if not section.contains(label):
			problems.append("the doc has no %s" % label)
	if rows.size() != 3 or str(rows[0][1]) != "소금" or not section.contains("**조건 단추**") or not marks.is_empty() or section.contains("과학 낱말"):
		problems.append("rows %s, marks %d" % [str(rows), marks.size()])
	var child := definition.duplicate(true)
	child.erase("note")
	child.erase("graph")
	var kid_words := JSON.stringify(child)
	for name: String in NAMES:
		if kid_words.contains(name) or not str(definition.note.learn).contains(name):
			problems.append("%s outside the guardian's note" % name)
	expect.call(problems.is_empty(), "flame: curie-missions.md 12 has the buttons 소금, 구리 가루, 불꽃놀이 가루 and stage 1's salt; no bold science word; sodium and strontium only in the guardian's note",
		"; ".join(problems))


func check_result_lines() -> void:
	var problems := []
	var science := Story.science_words()
	var symbols := RegEx.create_from_string("[0-9%=+×/<>]")
	var definition := _definition()
	for stage: Dictionary in definition.missions.stages:
		for key: String in ["win", "miss", "miss_conditions"]:
			if key == "miss_conditions" and not stage.has(key):
				continue
			var line := str(stage.get(key, ""))
			if line == "" or line.length() > LINE_MAX or symbols.search(line) != null or science.any(func(w: String) -> bool: return line.contains(w)):
				problems.append("%s '%s'" % [key, line])
	if science.any(func(w: String) -> bool: return Story.map_clue(definition).contains(w)):
		problems.append("science word in the riddle")
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/experiments/flame.json"))
	Locale.lang = "en"
	var english: Dictionary = Locale.words("experiments/flame.json")
	var en: Dictionary = Locale.overlay(raw, english)
	var en_words := _word_keys().map(func(k: String) -> String: return Locale.t("flame." + k))
	Locale.lang = "ko"
	if english.is_empty() or en.story.get("keeper", "") == "" or (en.story.get("before", []) as Array).is_empty() \
			or en.missions.stages.any(func(s: Dictionary) -> bool: return ["text", "say", "win", "miss"].any(func(k: String) -> bool: return str(s.get(k, "")) == "")) \
			or str(en.missions.stages[0].get("miss_conditions", "")) == "" \
			or en_words.any(func(w: String) -> bool: return w == "" or w.begins_with("flame.")) or not ExperimentRegistry.validate(en).is_empty():
		problems.append("English lines missing or invalid: %s" % str(ExperimentRegistry.validate(en)))
	expect.call(problems.is_empty(), "flame: Puppy's lines short (<= %d) with no science words, digits or symbols; English has every line" % LINE_MAX, "; ".join(problems))


static func _word_keys() -> Array:
	return ["flame.orange", "flame.yellow", "flame.green", "flame.red", "flame.rainbow", "powder.salt", "powder.copper", "powder.firework",
		"order.none", "order.step1", "order.step2", "order.done", "order.again"]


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
	walk.call(walk, ID, JSON.parse_string(FileAccess.get_file_as_string("res://content/locale/ko/experiments/flame.json")))
	for key: String in _word_keys():
		walk.call(walk, key, Locale.t("flame." + key))
	expect.call(found.is_empty(), "flame: every Korean line is 반말 (no 요 / 세요 / 니다)", "; ".join(found))


# --- the model ------------------------------------------------------------------------------------

static func _model(task: float, powder: float) -> FlameModel:
	var m := FlameModel.new()
	m.set_task(task)
	m.set_condition(powder)
	m.reset()
	return m


## A pour of `powder` into `m` (the spoon tips, the powder lands, the spoon is level again).
static func _land(m: FlameModel, powder: float) -> void:
	m.set_condition(powder)
	m.set_pouring(true)
	m.land()
	m.set_pouring(false)


## The same pours give the same state; reset keeps the powder and the task; each task's statuses.
func check_model() -> void:
	var problems := []
	var runs := []
	for k in 2:
		var m := _model(FlameModel.ORDER, FlameModel.SALT)
		for p: float in [FlameModel.SALT, FlameModel.COPPER, FlameModel.SALT]:
			_land(m, p)
		runs.append([m.hue(), m.step_count(), m.status()])
	if runs[0] != runs[1]:
		problems.append("not deterministic: %s vs %s" % [str(runs[0]), str(runs[1])])
	var change := _model(FlameModel.CHANGE, FlameModel.SALT)
	if change.status() != FlameModel.READY or change.hue() != FlameModel.Hue.ORANGE or change.animating():
		problems.append("at the start: %s" % change.status())
	change.set_pouring(true)
	change.land()
	if change.status() != FlameModel.POURING:
		problems.append("a pour under way reads %s" % change.status())
	change.set_pouring(false)
	if change.status() != FlameModel.YELLOW:
		problems.append("salt: %s" % change.status())
	for p: Array in [[FlameModel.COPPER, FlameModel.GREEN], [FlameModel.FIREWORK, FlameModel.RED]]:
		_land(change, p[0])
		if change.status() != p[1]:
			problems.append("powder %s: %s" % [p[0], change.status()])
	change.reset()
	if change.condition() != FlameModel.FIREWORK or change.task() != FlameModel.CHANGE or change.poured() or change.hue() != FlameModel.Hue.ORANGE:
		problems.append("reset: powder %s, task %s, poured %s" % [change.condition(), change.task(), change.poured()])
	var guess := _model(FlameModel.GUESS, FlameModel.SALT)
	if guess.hue() != FlameModel.hue_of(FlameModel.MYSTERY) or guess.status() != FlameModel.READY:
		problems.append("the mystery flame %s" % guess.hue())
	_land(guess, FlameModel.SALT)
	var unmatched := guess.status()
	_land(guess, FlameModel.COPPER)
	if unmatched != FlameModel.UNMATCHED or guess.status() != FlameModel.MATCHED:
		problems.append("guess: salt %s, copper %s" % [unmatched, guess.status()])
	var order := _model(FlameModel.ORDER, FlameModel.SALT)
	var seen := []
	for p: float in [FlameModel.SALT, FlameModel.FIREWORK, FlameModel.SALT, FlameModel.COPPER, FlameModel.FIREWORK]:
		_land(order, p)
		seen.append([order.status(), order.step_count()])
	var want := [[FlameModel.ORDERING, 1], [FlameModel.WRONG, 0], [FlameModel.ORDERING, 1], [FlameModel.ORDERING, 2], [FlameModel.LIT, 3]]
	if seen != want:
		problems.append("order %s (want %s)" % [str(seen), str(want)])
	var done := _model(FlameModel.CHANGE, FlameModel.COPPER)
	done.finish()
	if done.status() != FlameModel.LIT or done.task() != FlameModel.ORDER or done.animating():
		problems.append("finish: %s" % done.status())
	done.reset()
	if done.condition() != FlameModel.COPPER or done.status() != FlameModel.READY:
		problems.append("reset after finish: powder %s, %s" % [done.condition(), done.status()])
	expect.call(problems.is_empty(), "flame model: deterministic, no clock; a powder lands as the spoon tips (pouring until it is level); stage 1 colours, stage 2's mystery flame matched only by copper, stage 3's order (out of turn starts again, all three lit); reset keeps the powder and the task; the finished look",
		"; ".join(problems))


## The textbook: sodium's D line (589 nm) is yellow, copper's light (about 522 nm) green, strontium's (about 650 nm) red, by
## the visible spectrum's bands (green 495-570, yellow 570-590, orange 590-620, red 620-750 nm); red light is the longest,
## green the shortest of the three; light past the bands is no powder's colour.
func check_textbook() -> void:
	var problems := []
	var want := {FlameModel.SALT: FlameModel.Hue.YELLOW, FlameModel.COPPER: FlameModel.Hue.GREEN, FlameModel.FIREWORK: FlameModel.Hue.RED}
	for p: float in want:
		if FlameModel.hue_of(p) != want[p]:
			problems.append("powder %s is %s" % [p, FlameModel.hue_of(p)])
	var nm: Dictionary = FlameModel.LINE_NM
	if absf(float(nm[FlameModel.SALT]) - 589.0) > 0.5 or absf(float(nm[FlameModel.COPPER]) - 522.0) > 5.0 or absf(float(nm[FlameModel.FIREWORK]) - 650.0) > 15.0:
		problems.append("the lines %s" % str(nm))
	if not (float(nm[FlameModel.COPPER]) < float(nm[FlameModel.SALT]) and float(nm[FlameModel.SALT]) < float(nm[FlameModel.FIREWORK])):
		problems.append("the order of the lines %s" % str(nm))
	var bands := [[500.0, FlameModel.Hue.GREEN], [569.0, FlameModel.Hue.GREEN], [575.0, FlameModel.Hue.YELLOW], [605.0, FlameModel.Hue.ORANGE],
		[700.0, FlameModel.Hue.RED], [450.0, FlameModel.Hue.ORANGE], [800.0, FlameModel.Hue.ORANGE]]
	for band: Array in bands:
		if FlameModel.hue_of_nm(band[0]) != band[1]:
			problems.append("%.0f nm is %s" % [band[0], FlameModel.hue_of_nm(band[0])])
	expect.call(problems.is_empty(), "flame textbook: sodium's 589 nm yellow, copper's about 522 nm green, strontium's about 650 nm red, by the visible spectrum's colour bands", "; ".join(problems))


## The 불이 타려면 candle keeps its look: the extended fire shader's defaults draw the candle's colours, all of the new
## palette, no flare, the full glow, no instance data.
func check_fire_shader() -> void:
	var defaults := _uniform_defaults((load(FIRE_SHADER) as Shader).code)
	var problems := []
	var candle := {"rim": Vector3(1.0, 0.5, 0.08), "mid": Vector3(1.0, 0.8, 0.22), "core": Vector3(1.0, 0.97, 0.78), "glow": Vector3(1.0, 0.72, 0.3)}
	for key: String in candle:
		for side: String in ["_a", "_b"]:
			var v: Variant = defaults.get(key + side)
			if not (v is Vector3 and (v as Vector3).is_equal_approx(candle[key])):
				problems.append("%s%s %s" % [key, side, str(v)])
	var plain := {"spread": 1.0, "flare": 0.0, "glow_k": 1.0, "per_instance": false, "starve": 0.0, "wild": 0.0, "fade": 1.0}
	for key: String in plain:
		if not defaults.has(key) or defaults[key] != plain[key]:
			problems.append("%s %s" % [key, str(defaults.get(key))])
	expect.call(problems.is_empty(), "flame: the fire shader's defaults are the candle's (the 불이 타려면 lab draws as before): its colours in both palettes, spread 1, no flare, the full glow, no instance data",
		"; ".join(problems))


## The default of every `uniform <type> <name> = <value>;` in shader code `code` (floats, bools, vec3s).
static func _uniform_defaults(code: String) -> Dictionary:
	var out := {}
	var line := RegEx.create_from_string("uniform\\s+(\\w+)\\s+(\\w+)\\s*=\\s*([^;]+);")
	for m in line.search_all(code):
		var value := m.get_string(3).strip_edges()
		match m.get_string(1):
			"float":
				out[m.get_string(2)] = float(value)
			"bool":
				out[m.get_string(2)] = value == "true"
			"vec3":
				var n := Array(value.trim_prefix("vec3(").trim_suffix(")").split(",")).map(func(x: String) -> float: return float(x))
				out[m.get_string(2)] = Vector3(n[0], n[1], n[2])
	return out


# --- the judging ----------------------------------------------------------------------------------

func check_judging() -> void:
	var definition := _definition()
	var lab := await _lab_at(0, "salt")
	var problems := []
	# [stage, the powders poured in turn (the button picked before each), hit, missed]
	var cases := [
		[0, ["salt"], true, false], [0, ["copper"], false, true], [0, ["firework"], false, true],
		[1, ["copper"], true, false], [1, ["salt"], false, true], [1, ["firework"], false, true],
		[2, ["salt", "copper", "firework"], true, false], [2, ["salt", "firework"], false, true], [2, ["salt", "copper"], false, false],
		[2, ["copper"], false, true], [2, ["salt", "firework", "salt", "copper", "firework"], true, false],
	]
	for case: Array in cases:
		var stage := int(case[0])
		var powders: Array = case[1]
		_at(lab, stage, powders[0])
		for p: String in powders:
			_pour(lab, p)
		var status := lab.status()
		var stamps := MissionRound.judge(definition, stage, status, lab, lab.observations())
		var missed := MissionRound.missed(definition, stage, status, lab.observations()) and lab.settled()
		if (stamps == stage + 1) != bool(case[2]) or missed != bool(case[3]):
			problems.append("stage %d %s (%s, settled %s): stamps %d missed %s" % [stage + 1, str(powders), status, lab.settled(), stamps, missed])
	# Not judged while the powder is still on its way.
	_at(lab, 0, "salt")
	lab.hold_started(FlameLab.SPOON_ID)
	_play(lab, FlameProps.land_s() + 0.2)
	if lab.settled() or MissionRound.judge(definition, 0, lab.status(), lab, lab.observations()) != 0:
		problems.append("judged mid-pour (%s)" % lab.status())
	_play(lab, POUR_S)
	var lines := [MissionRound.result_line(definition, 0, false, true)[0], MissionRound.result_line(definition, 0, false, false)[0],
		MissionRound.result_line(definition, 1, false, true)[0], MissionRound.result_line(definition, 2, false, true)[0]]
	if lines != ["소금을 골라 봐!", "소금을 넣어 봐!", "불꽃 색을 다시 봐!", "차례대로 넣어 봐!"]:
		problems.append("the miss lines %s" % str(lines))
	expect.call(problems.is_empty(), "flame judging: yellow with salt (stage 1), the green flame's copper (stage 2), yellow, green, red in turn (stage 3; out of turn starts again from yellow); the wrong button and the misses say Puppy's lines (stages 2 and 3 have no wrong-button line); nothing judged before the pour is over",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## The buttons are locked from the tap until the spoon is level again; stage 3's order is kept across the powders picked
## in between, and 다시 starts it over.
func check_lock() -> void:
	var lab := await _lab_at(2, "salt")
	var problems := []
	if lab.conditions_locked():
		problems.append("locked at the start")
	lab.hold_started(FlameLab.SPOON_ID)
	_play(lab, 0.5)
	if not lab.conditions_locked():
		problems.append("not locked while pouring")
	_play(lab, POUR_S)
	if lab.conditions_locked() or not lab.settled():
		problems.append("locked after the pour (%s)" % lab.status())
	lab.set_control(FlameLab.COND_CONTROL, "copper")
	if _m(lab).step_count() != 1 or _m(lab).condition() != FlameModel.COPPER or lab.props.shown_lit != 1:
		problems.append("a new powder lost the order (%d in, lanterns %d)" % [_m(lab).step_count(), lab.props.shown_lit])
	lab.reset_run()
	if _m(lab).step_count() != 0 or _m(lab).poured():
		problems.append("다시 kept the order (%d in)" % _m(lab).step_count())
	expect.call(problems.is_empty(), "flame lock: the buttons are locked while a pour is under way, free after; stage 3 keeps its order across the powders picked in between, 다시 starts it over", "; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the hand -------------------------------------------------------------------------------------

## The shell's Manipulator on the real lab: the guide is a tap on the spoon; a tap pours (the cat tips it), the powder lands
## and the flame turns yellow; a tap during the pour goes on with it.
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
	if guide.get("kind", "") != "tap" or guide.get("id", "") != FlameLab.SPOON_ID:
		problems.append("hand guide %s" % str(guide))
	var knob: Vector3 = lab.knobs[FlameLab.SPOON_ID].global_position
	if knob.distance_to(lab.props.spoon.position) > 1e-3:
		problems.append("the knob %s is not on the spoon %s" % [str(knob), str(lab.props.spoon.position)])
	var at := view.rig.unproject_position(knob) / per_unit
	m.handle_pointer("press", at)
	if m.mode != "hold" or not _m(lab).pouring():
		problems.append("press on the spoon: mode '%s', pouring %s" % [m.mode, _m(lab).pouring()])
	m.handle_pointer("release", at)
	for i in 60:
		await tree.physics_frame
	var before := lab.pour_t
	lab.hold_started(FlameLab.SPOON_ID)
	if lab.pour_t < before:
		problems.append("a tap during the pour restarted it")
	for i in 180:
		await tree.physics_frame
	if lab.status() != FlameModel.YELLOW or not lab.settled():
		problems.append("after the pour: %s, settled %s" % [lab.status(), lab.settled()])
	expect.call(problems.is_empty(), "flame hand: the guide taps the spoon; a tap pours the salt and the flame turns yellow; a tap during the pour goes on with it", "; ".join(problems))
	host.queue_free()
	await tree.process_frame


# --- the motion -----------------------------------------------------------------------------------

## With nothing done the fire flickers (its tongues' scale and the shader's clock) and the embers rise; a pour tips the
## spoon without a jump, the powder's colour climbs the flame from the foot (spread 0 -> 1, no frame's step over a frame's
## share of SPREAD_S), the flare dies away, sparks fly within the particle budget.
func check_motion() -> void:
	var lab := await _lab_at(0, "salt")
	var props: FlameProps = lab.props
	var problems := []
	_play(lab, 0.5)
	var a := props.shown_tongue
	var ember := props.shown_ember
	var phase_a: float = props.flame_material.get_shader_parameter("phase")
	_play(lab, 0.3)
	if a.distance_to(props.shown_tongue) < FLICKER_MIN or is_equal_approx(phase_a, props.flame_material.get_shader_parameter("phase")) or ember.is_equal_approx(props.shown_ember):
		problems.append("the idle fire does not flicker (%s -> %s) or the embers stand still" % [str(a), str(props.shown_tongue)])
	lab.hold_started(FlameLab.SPOON_ID)
	var tilt_step := 0.0
	var tilt_most := 0.0
	var last_tilt := props.shown_tilt
	var spreads := []
	var spread_step := 0.0
	var last_spread := props.spread
	var flare_most := 0.0
	var sparks_most := 0
	var particles_most := 0
	for k in int(POUR_S / STEP):
		_play(lab, STEP)
		tilt_step = maxf(tilt_step, absf(props.shown_tilt - last_tilt))
		tilt_most = minf(tilt_most, props.shown_tilt)
		last_tilt = props.shown_tilt
		if props.spread < 1.0 or last_spread < 1.0:
			spreads.append(props.spread)
			if props.spread >= last_spread:
				spread_step = maxf(spread_step, props.spread - last_spread)
		last_spread = props.spread
		flare_most = maxf(flare_most, props.flare)
		sparks_most = maxi(sparks_most, props.shown_sparks)
		particles_most = maxi(particles_most, props.shown_particles())
	if tilt_most > BubbleProps.TILT * 0.8 or tilt_step > TILT_STEP_MAX or absf(props.shown_tilt) > 1e-3:
		problems.append("the spoon: tipped to %.2f, biggest step %.3f, now %.2f" % [tilt_most, tilt_step, props.shown_tilt])
	if spreads.size() < int(FlameProps.SPREAD_S / STEP) - 2 or spread_step > STEP / FlameProps.SPREAD_S * 1.01 or props.spread < 1.0:
		problems.append("the colour climbed in %d frames (biggest step %.3f)" % [spreads.size(), spread_step])
	if not props.palette_to == FlameProps.YELLOW or flare_most < 0.9 or props.flare > 0.2:
		problems.append("the flare %.2f, now %.2f" % [flare_most, props.flare])
	if sparks_most < FlameProps.SPARKS / 2 or particles_most > FlameProps.PARTICLES_MAX:
		problems.append("sparks at most %d, balls drawn at most %d (budget %d)" % [sparks_most, particles_most, FlameProps.PARTICLES_MAX])
	expect.call(problems.is_empty(), "flame motion: the fire flickers and embers rise with nothing done; the spoon tips and comes back without a jump; the powder's colour climbs the flame from the foot over %.2f s, the flare dies away, sparks fly; at most %d balls drawn at once" % [FlameProps.SPREAD_S, FlameProps.PARTICLES_MAX],
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## Stage 3's lanterns light and go out continuously (2026-12-06): each rises to lit over LANTERN_ON_S (its colour from the pale
## one, a little swell on the way, a halo rising with it) and goes out the same way, never in one frame; the order and the
## lit count the model decides are unchanged. Stepped by hand at 60 fps through whole pours.
func check_lamps() -> void:
	var lab := await _lab_at(2, "salt")
	var props: FlameProps = lab.props
	var problems := []
	var step_max := 1.05 / (FlameProps.LANTERN_ON_S * 60.0)
	var first := _lamp_run(lab, "salt", [0])
	problems.append_array(_lamp_ramp("lantern 1 lights", first[0], step_max, true))
	if props.lantern_halo.mesh == null or not props.lantern_halo.mesh.get_surface_count() > 0:
		problems.append("no halo round the lit lantern")
	var second := _lamp_run(lab, "copper", [0, 1])
	problems.append_array(_lamp_ramp("lantern 2 lights", second[1], step_max, true))
	if second[0].min() < 1.0:
		problems.append("lantern 1 flickered while 2 lit (%.2f)" % second[0].min())
	var wrong := _lamp_run(lab, "salt", [0, 1])
	problems.append_array(_lamp_ramp("lantern 1 goes out", wrong[0], step_max, false))
	problems.append_array(_lamp_ramp("lantern 2 goes out", wrong[1], step_max, false))
	if props.shown_lit != 0:
		problems.append("the order was not started again (%d lit)" % props.shown_lit)
	expect.call(problems.is_empty(), "flame lamps: each stage-3 lantern lights and goes out over LANTERN_ON_S in bounded steps (colour, swell, halo), no one-frame change",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## Pours `cond` by hand through the pour and 1.5 s more, returns the lamps `which` as a list of frame values each.
func _lamp_run(lab: FlameLab, cond: String, which: Array) -> Array:
	if str(lab.control_value(FlameLab.COND_CONTROL)) != cond:
		lab.set_control(FlameLab.COND_CONTROL, cond)
	var out := []
	for w in which:
		out.append([float(lab.props.lamps[w])])
	lab.hold_started(FlameLab.SPOON_ID)
	lab.hold_ended(FlameLab.SPOON_ID)
	for k in int(round((POUR_S + 1.5) / STEP)):
		lab._physics_process(STEP)
		lab._process(STEP)
		for j in which.size():
			out[j].append(float(lab.props.lamps[which[j]]))
	return out


## `values` move one way (`up`) in steps of at most `step_max`, from one end to the other.
static func _lamp_ramp(label: String, values: Array, step_max: float, up: bool) -> Array:
	var out := []
	var worst := 0.0
	for i in range(1, values.size()):
		var d: float = (float(values[i]) - float(values[i - 1])) * (1.0 if up else -1.0)
		if d < -1e-9:
			out.append("%s goes back at frame %d" % [label, i])
			break
		worst = maxf(worst, d)
	if worst > step_max:
		out.append("%s steps %.4f in a frame (limit %.4f)" % [label, worst, step_max])
	var total := absf(float(values[values.size() - 1]) - float(values[0]))
	if total < 0.99:
		out.append("%s changes only %.2f" % [label, total])
	return out


## The bread cat: it holds the spoon on its crates (its paws at the grip); it cheers a new colour, tilts its head at the
## mystery flame and at a miss and cheers a match; the lanterns light in turn and sway.
func check_cat() -> void:
	var lab := await _lab_at(0, "salt")
	var cat: CatActor = lab.props.cat
	var problems := []
	if cat.mode != "grab" or cat.global_position.y < FlameProps.stand_height() - 0.05:
		problems.append("the cat: %s at %s" % [cat.mode, str(cat.global_position)])
	var cheers := cat.cheers
	_pour(lab, "salt")
	if cat.cheers <= cheers:
		problems.append("no cheer for the yellow fire")
	_at(lab, 1, "salt")
	_play(lab, 1.5)
	if cat.head_tilt < FlameProps.PUZZLE_TILT * 0.7:
		problems.append("no head tilt at the mystery flame (%.2f)" % cat.head_tilt)
	cheers = cat.cheers
	_pour(lab, "copper")
	_play(lab, 1.5)
	if cat.cheers <= cheers or cat.head_tilt > FlameProps.PUZZLE_TILT * 0.3:
		problems.append("the match: cheers %d, tilt %.2f" % [cat.cheers - cheers, cat.head_tilt])
	_at(lab, 2, "salt")
	var lanterns := []
	var sway := []
	for p: String in ["salt", "copper"]:
		_pour(lab, p)
		lanterns.append(lab.props.shown_lit)
		sway.append(lab.props.shown_sway)
	_pour(lab, "salt")
	_play(lab, 1.0)
	lanterns.append(lab.props.shown_lit)
	if lanterns != [1, 2, 0] or not lab.props.lanterns.visible or is_equal_approx(sway[0], sway[1]) or cat.head_tilt < FlameProps.PUZZLE_TILT * 0.5:
		problems.append("the lanterns %s, sway %s, tilt at the wrong one %.2f" % [str(lanterns), str(sway), cat.head_tilt])
	expect.call(problems.is_empty(), "flame cat: it holds the spoon on its crates, cheers a new colour and a match, tilts its head at the mystery flame and a miss; stage 3's lanterns light in turn (and go out out of turn), swaying",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


## The lens: two draws for its eleven wedges (bodies, outlines: every triangle of the pieces, a vertex shared by the same
## place and colour) and one for the beams; each stamp brings the wedges a step
## closer without a jump; the last one fits and lights them, and the fire turns rainbow.
func check_lens() -> void:
	var lab := await _lab_at(0, "salt")
	var game: FlameGame = lab.game
	var problems := []
	var wedges := game.wedge_meshes()
	var verts := 0
	for i in LensArt.PIECES:
		verts += (LensArt.piece_meshes(i)[0] as Mesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()
	var merged: Array = wedges[0].surface_get_arrays(0) if wedges.size() == 2 else []
	if merged.is_empty() or wedges[0].get_surface_count() != 1 or (merged[Mesh.ARRAY_INDEX] as PackedInt32Array).size() != verts \
			or (merged[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() * 2 > verts:
		problems.append("the wedges' mesh: %d vertices, %d corners of the pieces' %d" % [(merged[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() if not merged.is_empty() else 0,
			(merged[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if not merged.is_empty() else 0, verts])
	var lens_draws := game.lens.find_children("*", "MeshInstance3D", false, false).size()
	if lens_draws != 4:
		problems.append("%d meshes in the lens (wedges, outlines, beams, halo)" % lens_draws)
	if absf(game.loose - 1.0) > 1e-6 or game.light() != 0.0:
		problems.append("at the start: loose %.2f, light %.2f" % [game.loose, game.light()])
	var steps := []
	for stamps in [1, 2]:
		game.show_stage(stamps, stamps, true)
		var worst := 0.0
		var last := game.loose
		for i in 90:
			await tree.process_frame
			worst = maxf(worst, absf(game.loose - last))
			last = game.loose
		steps.append([snappedf(game.loose, 0.01), worst])
	if not is_equal_approx(steps[0][0], 0.67) or not is_equal_approx(steps[1][0], 0.33) or steps.any(func(s: Array) -> bool: return s[1] > 0.1):
		problems.append("the stamps' steps %s" % str(steps))
	game.show_stage(-1, 3, true)
	var frames := 0
	while game.light() < 1.0 and frames < 300:
		await tree.process_frame
		frames += 1
	for i in 10:
		await tree.process_frame
	if game.loose > 1e-3 or game.light() < 1.0 or not game.beams.visible or not lab.props.rainbow or lab.observations().flame != Locale.t("flame.flame.rainbow"):
		problems.append("the last stamp: loose %.2f, light %.2f, rainbow %s" % [game.loose, game.light(), lab.props.rainbow])
	expect.call(problems.is_empty(), "flame lens: the eleven wedges in two draws and the beams in one; a stamp brings the wedges a step closer without a jump; the last fits them, the lens lights and the fire turns rainbow",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the finished round -------------------------------------------------------------------------------

func check_finish() -> void:
	var lab := await _lab_at(2, "salt")
	var problems := []
	for p: String in ["salt", "copper", "firework"]:
		_pour(lab, p)
	# The round done just now: the result stays through the next reset (more play after the card).
	lab.set_game_stage(-1, 3, true)
	lab.reset_run()
	if lab.status() != FlameModel.LIT:
		problems.append("after the round: %s" % lab.status())
	lab.reset_run()
	if lab.status() != FlameModel.READY:
		problems.append("다시 after the round: %s" % lab.status())
	# A finished spot opened again shows the lit lighthouse, not the bare start; a powder starts it over.
	lab.set_game_stage(-1, 3, false)
	if lab.status() != FlameModel.LIT or not lab.props.rainbow or lab.props.shown_lit != 3 or lab.conditions_locked() or not lab.settled() \
			or lab.game.light() < 1.0 or lab.observations().flame != Locale.t("flame.flame.rainbow"):
		problems.append("a finished spot: %s, rainbow %s, lanterns %d, light %.2f" % [lab.status(), lab.props.rainbow, lab.props.shown_lit, lab.game.light()])
	lab.set_control(FlameLab.COND_CONTROL, "salt")
	if lab.status() != FlameModel.READY:
		problems.append("a powder after the round: %s" % lab.status())
	expect.call(problems.is_empty(), "flame finish: a finished round shows the lit lighthouse and the rainbow fire through the card's reset, until 다시 or a powder",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame


# --- the budget -------------------------------------------------------------------------------------

## The draws (visible mesh surfaces and MultiMeshes) of the lab with its piece game, the MultiMeshes and their instances,
## and the props' own vertices (not the island, the cat, the piece).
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
			if str(up.name) in ["Island", "Cat", "Piece", "Lens"]:
				own = false
				break
			up = up.get_parent()
		if own:
			out.own_vertices += verts
		elif node.get_parent() != null and str(node.get_parent().name) == "Lens":
			out.lens_vertices += verts
	elif node is MultiMeshInstance3D and (node as MultiMeshInstance3D).is_visible_in_tree():
		out.draws += 1
		out.instances += (node as MultiMeshInstance3D).multimesh.instance_count
		out.multimeshes += 1
	for child in node.get_children():
		_tally(child, out)


func check_budget() -> void:
	var problems := []
	var seen := []
	for stage in 3:
		var lab := await _lab_at(stage, "salt")
		if stage == 2:
			lab.game.show_stage(-1, 3, false)   # the lit lens: its halo and beams too
			lab.props.finish_pose(lab.model)   # and the three lit lanterns (one draw) with their halo (one more)
		var out := {"draws": 0, "instances": 0, "multimeshes": 0, "own_vertices": 0, "lens_vertices": 0}
		_tally(lab, out)
		if out.draws > DRAWS_MAX or out.instances > INSTANCES_MAX or out.multimeshes > MULTIMESHES_MAX or out.own_vertices > PROP_VERTICES_MAX \
				or out.lens_vertices > LENS_VERTICES_MAX:
			problems.append("stage %d: %d draws, %d MultiMesh instances in %d MultiMeshes, %d prop vertices, %d lens vertices" % [stage + 1, out.draws, out.instances, out.multimeshes, out.own_vertices, out.lens_vertices])
		seen.append("stage %d: %d draws, %d instances, %d prop vertices, %d lens vertices" % [stage + 1, out.draws, out.instances, out.own_vertices, out.lens_vertices])
		lab.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "flame budget: at most %d draws in the lab (art-direction.md 8 asks 16: the bread cat, its crates and the piece game are over it; the fire's five tongues are one MultiMesh, the lens's 22 wedge meshes two), at most %d MultiMesh instances in at most %d MultiMeshes (tongues, sparks, grains: no particles), at most %d vertices in the props themselves and %d in the lens" % [DRAWS_MAX, INSTANCES_MAX, MULTIMESHES_MAX, PROP_VERTICES_MAX, LENS_VERTICES_MAX],
		"; ".join(problems) if not problems.is_empty() else "; ".join(seen))


# --- no numbers -----------------------------------------------------------------------------------

func check_no_numbers() -> void:
	var definition := _definition()
	var lab := await _lab_at(0, "salt")
	var problems := []
	var digits := RegEx.create_from_string("[0-9]")
	for o: Dictionary in definition.observations:
		if str(o.get("unit", "")) != "" or o.has("digits"):
			problems.append("observation %s has a unit" % o.id)
	var cards := {-1: ["flame"], 0: ["flame"], 1: ["flame"], 2: ["order"]}
	for stage: int in cards:
		if ExperimentRegistry.shown_cards(definition, stage) != cards[stage]:
			problems.append("cards %s on stage %d" % [str(ExperimentRegistry.shown_cards(definition, stage)), stage])
	var seen := {}
	for s: Array in [[0, []], [0, ["salt"]], [0, ["copper"]], [0, ["firework"]], [1, []], [2, ["salt"]], [2, ["salt", "copper"]], [2, ["copper"]],
			[2, ["salt", "copper", "firework"]]]:
		_at(lab, int(s[0]), "salt")
		for p: String in s[1]:
			_pour(lab, p)
		var obs := lab.observations()
		for key: String in obs:
			seen[obs[key]] = true
			if not obs[key] is String or str(obs[key]) == "" or digits.search(str(obs[key])) != null or str(obs[key]).begins_with("flame."):
				problems.append("%s: %s" % [key, str(obs[key])])
	if seen.size() < 11:
		problems.append("only %d different words" % seen.size())
	expect.call(problems.is_empty(), "flame: no number on the screen (the observations are words, no units; the card is the flame's colour, the order in stage 3)", "; ".join(problems))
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
	var lab: FlameLab = screen.experiment
	for stamps in 3:
		screen._show_stamps(stamps)
		await tree.process_frame
		var buttons: Array = screen.pick_buttons()
		if buttons.size() != 3 or screen.picks_locked():
			problems.append("stage %d: %d buttons, locked %s" % [stamps + 1, buttons.size(), screen.picks_locked()])
	screen._show_stamps(0)
	await tree.process_frame
	screen._set_control(FlameLab.COND_CONTROL, "copper")   # (a miss: no stamp, the row stays)
	await tree.process_frame
	var buttons: Array = screen.pick_buttons()
	lab.hold_started(FlameLab.SPOON_ID)
	for i in 30:
		await tree.process_frame
	if not screen.picks_locked() or not buttons.all(func(p: Dictionary) -> bool: return (p.button as Button).disabled):
		problems.append("while pouring: locked %s" % screen.picks_locked())
	var was: Variant = lab.control_value(FlameLab.COND_CONTROL)
	screen._set_control(FlameLab.COND_CONTROL, "firework")
	if lab.control_value(FlameLab.COND_CONTROL) != was:
		problems.append("a locked tap changed the powder")
	var frames := 0
	while not lab.settled() and frames < 600:
		await tree.physics_frame
		frames += 1
	for i in 2:
		await tree.process_frame
	if screen.picks_locked() or buttons.any(func(p: Dictionary) -> bool: return (p.button as Button).disabled):
		problems.append("after the pour: still locked (%s after %d frames)" % [lab.status(), frames])
	expect.call(problems.is_empty(), "flame screen: the three powder buttons on every stage, dimmed and not taking taps while a pour is under way, free again after",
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
		var edges := func(p: Vector2, what: String, top := EDGE) -> void:
			if p.x < EDGE or p.x > 1.0 - EDGE or p.y < top or p.y > BOTTOM_FREE:
				problems.append("%s: %s at %s" % [str(size), what, str(p)])
		var inside := func(p: Vector2, what: String) -> void:
			edges.call(p, what)
			if p.x * size.x < LEFT_BAND and p.y < TOP_FREE:
				problems.append("%s: %s at %s is in the mission text's band" % [str(size), what, str(p)])
		var props: FlameProps = lab.props
		inside.call(at.call(Vector3(0.0, FlameProps.BED, 0.0)), "the coal bed")
		var tallest: Array = FlameProps.TONGUES[-1]
		edges.call(at.call(Vector3(0.0, FlameProps.BED + float(tallest[1]) * FlameProps.QUAD.y * 0.85, 0.0)), "the flared flame's tip")
		var r := FlameGame.LENS_SIZE * SundialArt.SPAN + FlameGame.APART
		for d: Vector3 in [Vector3.UP, Vector3.LEFT, Vector3.RIGHT]:
			edges.call(at.call(FlameGame.LENS_AT + d * r), "the lens's edge %s" % str(d))
		inside.call(at.call(props.spoon.position), "the spoon's bowl")
		inside.call(at.call(FlameProps.STAND_AT + Vector3(FlameProps.STAND_SIZE.x * 0.5, 0.7, 0.0)), "the jars")
		for i in FlameModel.SEQUENCE.size():
			edges.call(at.call(FlameProps.LANTERN_TOP + Vector3(i * FlameProps.LANTERN_GAP, -FlameProps.LANTERN_STRING - FlameProps.LANTERN_R, 0.0)), "lantern %d" % i, TOP_BUTTONS)
		props.cat.advance(0.0)
		var b := props.cat.bounds()
		edges.call(at.call(b.position + Vector3(b.size.x * 0.5, b.size.y, b.size.z * 0.5)), "the cat's head", MISSION_LINE)
		edges.call(at.call(FlameGame.inside()), "the piece in the lens")
		host.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "flame in view: the fire and its flared tip, the lens, the spoon, the jars, the bread cat's head, the piece, between the top band and the bottom %.0f%%, the lanterns below the top buttons (phone, desktop and tablet)" % ((1.0 - BOTTOM_FREE) * 100.0),
		"; ".join(problems.slice(0, 6)))


# --- the spot, the pictures, the opening, the piece -----------------------------------------------

## The curie island's twelfth spot is this experiment with its own map landmark; every spot is a lab and the island is
## released (#170: playable, no "making" entry, product island_curie).
func check_spot() -> void:
	var curie := Island.by_id("curie")
	var problems := []
	if str(curie.order[11]) != ID or ExperimentRegistry.find(ID).is_empty() or curie.flame_spot() != ID or curie.lookout != ID:
		problems.append("flame is not curie's twelfth spot as an experiment (flame spot %s, lookout %s)" % [curie.flame_spot(), curie.lookout])
	if not curie.spots().all(func(s: String) -> bool: return not ExperimentRegistry.find(s).is_empty()):
		problems.append("not every spot is a lab")
	if not curie.playable() or bool(Island.entry("curie").get("making", false)):
		problems.append("the island is not released (playable %s)" % curie.playable())
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/islands/curie.json"))
	var made := Island.from_data(data)
	made.id = "made"
	if not made.playable():
		problems.append("an island with every spot a lab and no 'making' entry is not playable")
	Island.use_index([{"id": "mechanics", "file": "mechanics.json"}, {"id": "curie", "file": "curie.json", "opens_after": "mechanics", "making": true}])
	if Island.by_id("curie").playable():
		problems.append("a 'making' entry does not keep an island closed")
	Island.use_index([])
	var own := ArtKit.builder()
	MapLandmarks.add(own, ID, Transform3D())
	var other := ArtKit.builder()
	MapLandmarks.add(other, "no-such-spot", Transform3D())
	if own.vertex_count() <= other.vertex_count():
		problems.append("the map shows the unknown spot's ball on a post")
	expect.call(problems.is_empty(), "flame: the curie island's twelfth spot (the lighthouse's flame, the pieces' lookout) is an experiment with its own map landmark (the brazier and the jars); every spot is a lab and the island is released", "; ".join(problems))


func check_pictures() -> void:
	var canvas := Control.new()
	canvas.size = Vector2(190.0, 100.0)
	tree.root.add_child(canvas)
	var drawn := []
	var kinds := []
	for kind: String in FlamePictures.PREDICT_KINDS:
		kinds.append(["predict", kind])
	for kind: String in FlamePictures.PICK_KINDS:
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
		"flame pictures: the question's fire (yellow / blue) and the powder jars (salt / copper / firework) are listed (once, in FlamePictures) and draw", str(drawn))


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
	expect.call(told == [["yaongi", "happy", "", false], ["yaongi", "worried", "", false], ["dugi", "explain", "", true], ["dugi", "explain", "", false]] \
			and round.phase() == MissionRound.Phase.ASKING,
		"flame opening: first visit 야옹이 (happy, then worried), Dugi's caution (\"(주의) …\"), Dugi's flame colours, then the question", str(told))


## The piece (the lighthouse's flame): small in the lens's middle from the start; the last stamp fits and lights the lens,
## then the piece jumps down onto the deck in front of the bread cat; a finished spot has no piece.
func check_piece() -> void:
	var lab := _lab()
	tree.root.add_child(lab)
	await tree.process_frame
	var game: FlameGame = lab.game
	var problems := []
	await tree.process_frame
	if game.piece_state != "held" or not game.piece.visible or game.piece.global_position.distance_to(FlameGame.inside()) > 0.1:
		problems.append("not in the lens at the start (%s at %s)" % [game.piece_state, str(game.piece.global_position)])
	game.show_stage(-1, 3, true)
	var frames := 0
	var lit_first := false
	while game.piece_state != "out" and frames < 600:
		await tree.process_frame
		frames += 1
		if game.piece_state == "flying" and not lit_first:
			lit_first = game.light() >= 1.0
	if game.piece_state != "out" or game.piece.global_position.distance_to(lab.props.cat.global_position) > 3.0 or absf(game.piece.global_position.y - game.piece_size) > 0.05 or not lit_first:
		problems.append("after the last stamp: %s at %s, lit first %s" % [game.piece_state, str(game.piece.global_position), lit_first])
	if not game.take_piece() is Vector3:
		problems.append("not taken")
	game.show_stage(-1, 3, false)
	if game.piece_state != "taken":
		problems.append("a finished spot keeps a piece (%s)" % game.piece_state)
	expect.call(problems.is_empty(), "flame piece: the lighthouse's flame small in the lens's middle from the start; the last stamp lights the lens, then the piece jumps down onto the deck in front of the bread cat",
		"; ".join(problems))
	lab.queue_free()
	await tree.process_frame
