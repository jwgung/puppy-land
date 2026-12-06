## The curie island's finale "무지개 등대" (#168, 2026-12-05 user-approved mockups and decisions): its 9 lines word for
## word (docs/islands/curie-lines.md "끝 이야기 (불꽃 색 뒤)", in English too, no picture card, 반말), the dark lamp
## before it, the finale itself as the child watches it (nothing to do: the pages turn by themselves): the four at
## the flame spot by the lighthouse (the map's own 야옹이 beside the cat: one 야옹이, never a second), the night, the lamp lighting on line 1 with the
## corner lens's flame, the rainbow beam turning, the boats coming home from line 4 (always closer, slowing, a wake as
## long as they are fast), the island's ribbon and fireworks on line 8, the day and the beam fading on line 9; then
## the map's end state (day, no star, the lamp lit without its beam, the boats docked with their lanterns on, the
## keeper back in its place by the trio); 건너뛰기 to the same end; once only; its draws and no particles. The hutton and mechanics finales
## stay their own (tests/hutton_finale_checks.gd, tests/story_checks.gd).
extends RefCounted

const UI_THEME := "res://scripts/app/ui_theme.gd"
const HOME_SCREEN := "res://scripts/app/island_home_screen.gd"
const TABLET := Vector2(1152, 720)
const PHONE := Vector2(1560, 720)
const ISLAND := "curie"
const DT := 0.05
## docs/islands/curie-lines.md "끝 이야기 (불꽃 색 뒤) — 확정 2026-11-13": [who, face, words].
const FINALE := [
	["yaongi", "surprised", "렌즈가 다 맞춰졌어! 무지개 불빛이야!"],
	["puppy", "happy", "바다 저 멀리까지 비춰!"],
	["dugi", "explain", "새 렌즈 테는 녹슬지 않게 칠했으니까, 이제 바닷바람에도 끄떡없어."],
	["puppy", "surprised", "저기 봐! 배들이 돌아와!"],
	["yaongi", "happy", "소금이랑 밀가루도 왔어! 이제 아무것도 모자라지 않아!"],
	["dugi", "explain", "물질은 섞이고, 녹고, 타면서 모습을 바꿔. 그래도 사라지지 않아. 녹은 소금도, 촛불 연기도, 쇠의 녹도 다 어딘가에 있어."],
	["yaongi", "thinking", "섞으면 그냥 없어지는 줄 알았는데… 다 모습만 바뀐 거구나!"],
	["yaongi", "happy", "정말 고마워! 이제 매일 밤 무지개 불을 켤게."],
	["cat", "happy", "다음엔 우리가 부풀린 빵 가져올게!"],
]
## The doc writes a line "<n>. <name>(<face>): <words>".
const DOC_NAMES := {"yaongi": "야옹이", "puppy": "퍼피", "dugi": "두기두기", "cat": "빵고양이"}
const DOC_FACES := {"surprised": "놀람", "happy": "기쁨", "explain": "설명", "thinking": "생각"}
const DOC_SECTION := "## 끝 이야기 (불꽃 색 뒤)"

var tree: SceneTree
var expect: Callable


func _init(scene_tree: SceneTree, expect_fn: Callable) -> void:
	tree = scene_tree
	expect = expect_fn


func run() -> void:
	var saved_path := ProgressStore.path
	var was := Story.enabled
	ProgressStore.path = ProgressStore.TEST_PATH
	ProgressStore.reset_all()
	Island.use_index([])
	Island.set_dev_open(true)
	Island.use_for_run(ISLAND)
	Story.forget_loaded()
	Story.enabled = true
	check_content()
	check_lines_doc()
	await check_lamp()
	await check_before()
	await check_finale()
	await check_skip()
	Story.enabled = was
	Island.set_dev_open(false)
	Island.forget_current()
	Story.forget_loaded()
	ProgressStore.reset_all()
	ProgressStore.path = saved_path


## The curie story file's finale: 9 pages, the approved words, speakers and faces, no picture card (line 6 has none in
## the doc), 반말 (no line ends in 요 or 니다); English has all 9; the file is valid.
func check_content() -> void:
	var pages := Story.pages("finale")
	var got := pages.map(func(p: Dictionary) -> Array: return [p.get("who"), Story.face_or_default(p.get("face")), p.get("text")])
	var en: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/locale/en/story/%s.json" % ISLAND))
	var en_pages: Array = en.get("finale", []) if en is Dictionary else []
	var en_ok := en_pages.size() == FINALE.size() and en_pages.all(func(p: Dictionary) -> bool: return str(p.get("text", "")).length() > 3)
	var cards := pages.filter(func(p: Dictionary) -> bool: return Story.page_picture(p) != "")
	var polite := []
	var ending := RegEx.create_from_string("(요|니다)[.!?…]*$")
	for line: Array in FINALE:
		for sentence in str(line[2]).split(" "):
			if ending.search(sentence) != null:
				polite.append(sentence)
	expect.call(str(got) == str(FINALE) and en_ok and cards.is_empty() and polite.is_empty()
		and Story.validate(JSON.parse_string(FileAccess.get_file_as_string(Story.content_path(ISLAND)))).is_empty(),
		"curie finale: the 9 approved lines word for word (speakers, faces), no picture card, 반말; English has all 9; the file is valid",
		"%s / en %d / cards %d / polite %s" % [str(got), en_pages.size(), cards.size(), str(polite)])


## The design doc's finale section says the same lines, numbered, with the same speakers and faces (so the two cannot
## drift apart).
func check_lines_doc() -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../../docs/islands/curie-lines.md").simplify_path()
	var doc := FileAccess.get_file_as_string(path)
	var from := doc.find(DOC_SECTION)
	var section := doc.substr(from, doc.find("\n---", from) - from) if from >= 0 else ""
	var missing := []
	for i in FINALE.size():
		var line: Array = FINALE[i]
		var written := "%d. %s(%s): %s" % [i + 1, DOC_NAMES[line[0]], DOC_FACES[line[1]], line[2]]
		if not ("\n" + written + "\n") in section:
			missing.append(written)
	expect.call(section != "" and missing.is_empty(), "curie finale: every line is in docs/islands/curie-lines.md's finale section, numbered, the same speaker and face",
		"%s %s" % [path, str(missing)])


## The lamp on its own: dark at first; lit, its glow and beam come up over their times (no jump); the beam turns at
## TURN_S a turn and shows over the sea, fading out over the land half (the landward screen).
func check_lamp() -> void:
	var lamp := LighthouseLamp.new()
	tree.root.add_child(lamp)
	lamp.set_process(false)
	var dark := lamp.light == 0.0 and not lamp.visible and not lamp.beam.visible
	lamp.aim(0.0)
	lamp.set_lit(true)
	lamp.set_beam(true)
	var worst := 0.0
	var last := 0.0
	for i in int(LighthouseLamp.BEAM_FADE_S / DT) + 2:
		lamp.step(DT)
		worst = maxf(worst, lamp.light - last)
		last = lamp.light
	var up := lamp.light == 1.0 and lamp.beam_level == 1.0 and lamp.visible and worst <= DT / LighthouseLamp.LIGHT_UP_S + 1e-4
	lamp.aim(0.0)
	var sea := lamp.beam_alpha()
	var yaw := lamp.beam_yaw
	lamp.step(1.0)
	var turn := angle_difference(yaw, lamp.beam_yaw)
	lamp.aim(0.0, PI)
	var land := lamp.beam_alpha()
	var land_drawn := lamp.beam.visible
	expect.call(dark and up and is_equal_approx(sea, LighthouseLamp.BEAM_PEAK) and absf(turn - TAU / LighthouseLamp.TURN_S) < 1e-4 and land == 0.0 and not land_drawn,
		"curie finale lamp: dark at first; lit, the light and the beam come up over their times without a jump; the beam turns a turn in %.0f s, full over the sea, gone over the land" % LighthouseLamp.TURN_S,
		"dark %s, up %s (step %.3f), sea %.2f, turn %.4f, land %.2f drawn %s" % [dark, up, worst, sea, turn, land, land_drawn])
	lamp.queue_free()
	await tree.process_frame


func _all_stamps() -> Dictionary:
	var store := {}
	for id in Story.spots():
		store[id] = MissionRound.missions(ExperimentRegistry.find(id)).stages.size()
	return store


## Before the finale (11 of 12 found): the lamp over the lighthouse is dark (no light, no beam, nothing drawn), the
## corner lens has no flame, the boats rest where the sea keeps them (not docked).
func check_before() -> void:
	DirAccess.remove_absolute(ProgressStore.path)
	Story.mark_seen("prologue")
	var all := _all_stamps()
	var store := {}
	for id in Story.order().slice(0, Story.order().size() - 1):
		store[id] = all[id]
		ProgressStore.set_mark(ProgressStore.PIECES, id, true)
	ProgressStore.save(store)
	var home := await _home(TABLET)
	var story: StoryDirector = home.story
	var lamp := story.lamp
	var foot: Vector3 = home.map.lighthouse_foot()
	var ok: bool = lamp != null and not story.cinematic() and lamp.light == 0.0 and not lamp.visible and lamp.beam_level == 0.0 \
		and not (story.emblem as LensEmblem).whole and story.keeper == null \
		and absf(lamp.position.y - foot.y - MapLandmarks.lighthouse_lamp(true)) < 1e-4 and Vector2(lamp.position.x - foot.x, lamp.position.z - foot.z).length() < 1e-4 \
		and story.sea.boats[0].position.distance_to(story.sea.boat_homes[0]) < 1e-4 and story.sea.cargo.is_empty()
	expect.call(ok, "curie finale: before it the lamp over the lighthouse's lamp room is dark (no light, no beam), the lens has no flame, no keeper, the boats as they rest",
		"lamp %s, light %.2f, cinematic %s" % [lamp != null, lamp.light if lamp != null else -1.0, story.cinematic()])
	await _free(home)


## The whole finale as a child watches it (the story and the box stepped together, nothing touched).
func check_finale() -> void:
	var problems := []
	DirAccess.remove_absolute(ProgressStore.path)
	Story.mark_seen("prologue")
	ProgressStore.save(_all_stamps())
	var home := await _home(PHONE)
	var story: StoryDirector = home.story
	var lamp := story.lamp
	var rig: CameraRig = home.view.rig
	if not (story.cinematic() and story.part == "finale" and not Story.finale_seen()):
		problems.append("the finale does not start, or is marked seen at its start (%s)" % story.part)
	var particles_before := _particles(home)
	var draws := {}
	var words := []
	var seen := {}           # page -> what was checked on it
	var rests := story._dock_rests()
	var last_gap := []       # each boat's distance to its dock (x, z) at the last step
	var closer := true       # the boats never moved away from their docks once they set off
	var moved_home := false
	var wake_seen := false
	var wake_long_then_short := [0.0, 1.0]   # the longest wake while sailing, the shortest after
	var yaw_from := INF
	var turned := 0.0
	var celebrated := false
	var particles_most := 0
	var keeper_by := false
	var lit_at := -1
	var steps := 0
	while story.cinematic() and steps < 4000:
		steps += 1
		story.advance(DT)
		if story.dialogue.active:
			story.dialogue.step(DT)
		var p := story.page
		if story.dialogue.active and p >= 0 and not seen.has(p):
			seen[p] = true
			words.append([story.dialogue.speaker, story.dialogue.face, story.dialogue.text])
			if p == 0:
				lit_at = p if lamp.lit and lamp.beam_on and (story.emblem as LensEmblem).whole and story.night >= 0.99 else -1
				keeper_by = story.keeper != null and story.keeper == home.keeper and _yaongis(home) == 1 \
					and story.keeper.position.distance_to(home.cat.position) < 1.5 \
					and home.cat.position.distance_to(home.trio_spot(home.cat)) < 0.05 and home._spots[home.rest_spot].id == "flame"
				draws = {"lamp": lamp.find_children("*", "MeshInstance3D", true, false).size(),
					"beam_verts": (lamp.beam.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(),
					"boat": story.sea.boats[0].find_children("*", "MeshInstance3D", true, false).size()}
		if p >= 0 and p < 7 and lamp.beam_level > 0.5:
			if yaw_from == INF:
				yaw_from = lamp.beam_yaw
			turned = maxf(turned, absf(angle_difference(yaw_from, lamp.beam_yaw)))
		if p >= 7:
			celebrated = celebrated or (home.find_child("Fireworks", true, false) != null and home.find_child("Confetti", true, false) != null
				and story.ribbon != null and (story.ribbon.get_child(0) as Label).text == "퀴리섬 완성!")
		particles_most = maxi(particles_most, _particles(home) - particles_before)
		var gaps := []
		for i in story.sea.boats.size():
			var b: Vector3 = story.sea.boats[i].position
			gaps.append(Vector2(b.x - rests[i].origin.x, b.z - rests[i].origin.z).length())
		if story._boats_home > 0.0:
			if p < StoryDirector.BOATS_PAGE:
				problems.append("the boats set off before line 4 (page %d)" % p)
			for i in gaps.size():
				if gaps[i] > float(last_gap[i]) + 1e-4:
					closer = false
				if gaps[i] < float(last_gap[i]) - 1e-4:
					moved_home = true
			var w: MeshInstance3D = story.sea.wakes[0]
			if w.visible:
				wake_seen = true
				if story._boats_home < 1.0:
					wake_long_then_short[0] = maxf(wake_long_then_short[0], w.scale.z)
				elif story._boats_home > StoryDirector.BOATS_HOME_S * 0.9:
					wake_long_then_short[1] = minf(wake_long_then_short[1], w.scale.z)
		elif p >= 0 and p < StoryDirector.BOATS_PAGE and gaps[0] < 10.0:
			problems.append("a boat is near its dock before line 4")
		last_gap = gaps
		if p == 8 and not seen.has("dawn") and story.night < 0.5:
			seen["dawn"] = lamp.lit and lamp.beam_level < 1.0 and not lamp.beam_on
	for i in 60:
		story.advance(DT)
	await tree.process_frame
	if str(words) != str(FINALE):
		problems.append("words %s" % str(words))
	if lit_at != 0:
		problems.append("on line 1 the lamp is not lit with its beam, the lens's flame and the night (lit %s, beam %s, night %.2f)" % [lamp.lit, lamp.beam_on, story.night])
	if not keeper_by:
		problems.append("the four do not stand at the flame spot with the map's 야옹이 (only one) beside the cat")
	if turned < deg_to_rad(20.0):
		problems.append("the beam turned only %.1f deg" % rad_to_deg(turned))
	if not (closer and moved_home and wake_seen and wake_long_then_short[0] > 0.9 and wake_long_then_short[1] < 0.2):
		problems.append("the boats home: closer %s, moved %s, wake %s %s" % [closer, moved_home, wake_seen, str(wake_long_then_short)])
	if not celebrated:
		problems.append("no '퀴리섬 완성!' ribbon with fireworks and confetti on line 8")
	if not seen.get("dawn", false):
		problems.append("line 9: no day coming with the beam fading and the lamp lit")
	if draws.get("lamp", 0) != 3 or draws.get("beam_verts", 0) > 2000 or draws.get("boat", 0) != 4 or particles_most > 0:
		problems.append("draws %s, new particle nodes %d" % [str(draws), particles_most])
	problems.append_array(_end_state(home, "the end"))
	if not rig.is_processing() or not home.find_child("MapButtons", true, false).visible:
		problems.append("the map is not the child's again")
	if not Story.finale_seen():
		problems.append("not marked seen at its end")
	await _free(home)
	home = await _home(TABLET)
	if home.story.busy():
		problems.append("the next map plays it again")
	problems.append_array(_end_state(home, "the next map"))
	await _free(home)
	expect.call(problems.is_empty(), "curie finale: the 9 lines in order with nothing to do, at the flame spot with the map's 야옹이 (one, never a second); the night, the lamp lights on line 1 (the lens's flame), the rainbow beam turns; from line 4 the boats come home always closer with a wake that shortens as they slow; line 8 the ribbon and fireworks; line 9 the day, the beam fades; the lamp 3 draws, a boat 4, no particles; then day, no star, the lamp lit without its beam, the boats docked; once only",
		"; ".join(problems))


## 건너뛰기 in the middle (while the boats sail home): the same end state at once.
func check_skip() -> void:
	DirAccess.remove_absolute(ProgressStore.path)
	Story.mark_seen("prologue")
	ProgressStore.save(_all_stamps())
	var home := await _home(TABLET)
	var story: StoryDirector = home.story
	for i in 3000:
		if story.page == 4:
			break
		story.advance(DT)
		if story.dialogue.active:
			story.dialogue.step(DT)
	var sailing := story.page == 4 and story._boats_home > 0.0 and story.keeper != null
	story.skip()
	await tree.process_frame
	var problems := _end_state(home, "skipped")
	if not sailing or not Story.finale_seen():
		problems.append("sailing %s, seen %s" % [sailing, Story.finale_seen()])
	expect.call(problems.is_empty(), "curie finale: 건너뛰기 while the boats sail home ends it as played (day, the lamp lit without its beam, the boats docked, 야옹이 back in its place by the trio, no star)",
		"; ".join(problems))
	await _free(home)


## The map after the finale: day, no star in the sky, the lens's flame, the lamp lit without its beam, the boats docked
## with their cargo and lanterns (no wake), the story's keeper let go and the map's 야옹이 (the only one) back in its
## place by the trio, nothing of the story playing.
func _end_state(home: Control, when: String) -> Array:
	var story: StoryDirector = home.story
	var lamp := story.lamp
	var rests := story._dock_rests()
	var docked := true
	for i in story.sea.boats.size():
		var boat: Node3D = story.sea.boats[i]
		docked = docked and boat.position.distance_to(rests[i].origin) < 0.01 and story.sea.lanterns[i].visible \
			and story.sea.cargo[i].visible and not story.sea.wakes[i].visible
		var at: Vector3 = rests[i].origin
		docked = docked and home.map.coast_fraction(at.x, at.z) > 1.0   # on the sea
	var ok: bool = not story.busy() and story.night == 0.0 and story.sky_star == null and (story.emblem as LensEmblem).whole \
		and lamp.lit and lamp.light == 1.0 and not lamp.beam_on and lamp.beam_level == 0.0 and not lamp.beam.visible \
		and story.keeper == null and home.find_child("FinaleKeeper", true, false) == null and docked \
		and _yaongis(home) == 1 and home.keeper.position.distance_to(home.trio_spot(home.keeper)) < 0.01
	if ok:
		return []
	return ["%s: busy %s, night %.2f, star %s, lens %s, lamp %s/%.2f beam %.2f, keeper %s, docked %s, 야옹이 %d" % [when, story.busy(), story.night,
		story.sky_star != null, (story.emblem as LensEmblem).whole, lamp.lit, lamp.light, lamp.beam_level, story.keeper != null, docked, _yaongis(home)]]


## How many 야옹이 stand on the map (the map's own walker and any of the story's).
func _yaongis(home: Control) -> int:
	return home.world.get_children().filter(func(n: Node) -> bool: return str(n.name) in ["Yaongi", "FinaleKeeper"]).size()


func _particles(home: Control) -> int:
	return home.find_children("*", "CPUParticles3D", true, false).size() + home.find_children("*", "GPUParticles3D", true, false).size()


# --- helpers ---------------------------------------------------------------------------------------

func _home(size: Vector2) -> Control:
	var host := Control.new()
	host.theme = load(UI_THEME).build()
	host.size = size
	tree.root.add_child(host)
	var screen: Control = load(HOME_SCREEN).new()
	screen.play_prologue_on_open = false
	host.add_child(screen)
	for i in 4:
		await tree.process_frame
	return screen


func _free(screen: Control) -> void:
	screen.get_parent().queue_free()
	for i in 3:
		await tree.process_frame
