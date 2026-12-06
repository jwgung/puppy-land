## The curie island (#151 the map of tickets, #152 its data and map): content/islands/curie.json reads
## (three zones: the kitchen village on a meadow, the spring village round its pond, the lighthouse
## hill; 12 spots in the story's order; the lighthouse), its map is laid out on land (every stage on
## the grass and out of the pond, 2.5 m apart, the paths on the grass, the trees and rocks clear),
## and it is open (#170, the release: every spot a lab, product island_curie) once the hutton island is done, not
## before (LABS: #156 the first; docs/islands/curie.md). The island is a flask (2026-11-13 user "섬 모양 자체를 플라스크로"): its neck reaches out to the mouth where the rainbow
## lighthouse stands on the rock lip, not on the sand; broken neck or village data says what is wrong.
## The flask lies at a slant (2026-11-16 user "방향을 좀 바꿔줄래? 비스듬하게", pick A): turn_deg -25
## turns the whole island, its neck up and to the right (away from the default view), nothing moved
## against anything else.
## On every island (2026-12-06, the curie map's lighthouse hill was a cliff at the beach and the paths sank into
## it; the trio walked over the spring's pond): no hill is cut off by the coast (a cliff), no stage stands on a
## tall skirt, no path ribbon dips under the ground, and the walks from the square to every spot and from spot to
## spot keep their way and every walker out of the water.
extends RefCounted

const UI_THEME := "res://scripts/app/ui_theme.gd"
const PHONE := Vector2(1560, 720)
const ORDER := ["diffusion", "dissolving", "melt-cook", "dough", "clean-water", "soap", "cabbage", "tooth",
	"bubble", "fire", "rust", "flame"]
const ZONES := {"kitchen": "meadow", "spring": "pond", "lighthouse": "hill"}
## The twelve spots, all labs (#156 to #167); the island is released since #170.
const LABS := ["diffusion", "dissolving", "melt-cook", "dough", "clean-water", "soap", "cabbage", "tooth", "bubble", "fire", "rust", "flame"]
## The island's turn (curie.json turn_deg, 2026-11-16 user pick A): the flask's neck this far round from +x.
const TURN := -25.0
## The islands whose ground, paths and walks are checked (the first island's hill by the shore loses 0.37 m to the
## beach: HILL_CUT_MAX lets that through, the curie hill's 1.5 m cliff before 2026-12-06 not).
const ISLANDS := ["mechanics", "hutton", "curie"]
const HILL_CUT_MAX := 0.4      # m a hill may lose to the beach's slope (MapIsland.hill_height against its own)
const STAGE_SKIRT_MAX := 0.75  # m between the lowest and highest ground under a stage's rim (the hutton seasons': 0.71)
## The walkers' steps on the map are continuous (2026-12-07: Puppy and Dugi jumped 0.7 to 1.9 m in one frame as
## the walk ended or the cat passed them): at 60 fps no walker moves more than FRAME_STEP_MAX m (x, z) a frame, the
## walk's first and last frames too. The walk's own pace: Puppy and Dugi catch up at up to max(FOLLOW_SPEED, 1.6 x the cat's average) + 4 m/s, measured 0.24 m a frame at most on a
## walk where they walk round no one (curie square to cabbage), 0.30 where they must pass between the cat, the guide
## and the spring to their places (cabbage to tooth); a jump a child sees as one is 0.3 m and more. The four keep
## MIN_GAP m apart every frame (at 60 and 20 fps), and on the last frame at 60 fps they land: no walker drops
## more than LAND_MAX m (the hops die down before it).
const FRAME_STEP_MAX := 0.3
const MIN_GAP := 0.5
const LAND_MAX := 0.02
const PATH_PROBE := 8          # points along each side of a ribbon triangle the ground is measured at

var tree: SceneTree
var expect: Callable


func _init(scene_tree: SceneTree, expect_fn: Callable) -> void:
	tree = scene_tree
	expect = expect_fn


func run() -> void:
	check_data()
	check_released()
	check_flask()
	check_turn()
	await check_map()
	await check_ground()
	await check_walks_dry()
	await check_walks_continuous()
	Island.use_for_run(ProgressStore.FIRST_ISLAND)


func check_data() -> void:
	var island := Island.by_id("curie")
	var problems := []
	if island.problem != "":
		problems.append(island.problem)
	if island.order != ORDER:
		problems.append("order %s" % str(island.order))
	for zone in ZONES:
		if not island.zones.has(zone) or island.zones[zone].ground != ZONES[zone] or (island.zones[zone].spots as Array).size() != 4:
			problems.append("zone %s" % zone)
	if island.spots() != ORDER:
		problems.append("map order %s (zone by zone, as the story goes)" % str(island.map_spots()))
	if not island.features.has("lighthouse") or island.lookout != "flame":
		problems.append("lighthouse %s, lookout %s" % [str(island.features.get("lighthouse")), island.lookout])
	if Island.opens_after("curie") != "hutton":
		problems.append("opens after %s" % Island.opens_after("curie"))
	expect.call(problems.is_empty(), "curie island: content/islands/curie.json reads (kitchen meadow, spring pond, lighthouse hill: 4 spots each, 12 in the story's order, the lighthouse, pieces to the flame spot), after hutton",
		"; ".join(problems))


func check_flask() -> void:
	var problems := []
	var island := Island.by_id("curie")
	var map := MapIsland.new(island)
	if island.coast_necks.size() != 1:
		problems.append("necks %s" % str(island.coast_necks))
	else:
		var neck: Array = island.coast_necks[0]
		var dir := Vector2.from_angle(deg_to_rad(float(neck[0])))
		if not is_equal_approx(map.coast_radius(deg_to_rad(float(neck[0]))), float(neck[2])):
			problems.append("the coast along the neck is %.1f m, not its %.1f" % [map.coast_radius(deg_to_rad(float(neck[0]))), float(neck[2])])
		var light := Vector2(island.features.lighthouse[0], island.features.lighthouse[1])
		if map.neck_at(light).is_empty():
			problems.append("the lighthouse %s is not at the neck's mouth (on the lip)" % str(light))
		if not island.features.get("lighthouse_rainbow", false):
			problems.append("the lighthouse is not the rainbow one")
		var flame: Dictionary = {}
		for zone in island.zones:
			for spot in island.zones[zone].spots:
				if spot[0] == "flame":
					flame = {"at": Vector2(spot[1][0], spot[1][1])}
		if flame.is_empty() or flame.at.dot(dir) < map.coast_radius(deg_to_rad(float(neck[0])) + 0.5, false):
			problems.append("the flame spot is not out in the neck")
		if not map.on_neck_beach(dir * (float(neck[2]) - 3.0) + Vector2(-dir.y, dir.x) * (float(neck[1]) * 0.5 - 0.3)):
			problems.append("no beach along the neck's side")
	for other in ["mechanics", "hutton"]:
		var o := Island.by_id(other)
		if not o.coast_necks.is_empty() or MapIsland.new(o).sectors != MapIsland.SECTORS:
			problems.append("%s has a neck or other sectors" % other)
	var base: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/islands/curie.json"))
	var broken := {
		"a neck inside the coast": {"coast": {"necks": [[0.0, 6.0, 5.0]]}},
		"a neck angle not a number": {"coast": {"necks": [["east", 6.0, 25.0]]}},
		"too many sectors": {"coast": {"sectors": 100000}},
		"a house of two numbers": {"features": {"houses": [[1.0, 2.0]]}},
		"a potion size not a number": {"features": {"potions": [[1.0, 2.0, "big"]]}},
		"washing not a point": {"features": {"washing": ["here", 1.0]}},
		"rainbow not true/false": {"features": {"lighthouse_rainbow": "yes"}},
	}
	for name in broken:
		var data := base.duplicate(true)
		for key in broken[name]:
			(data[key] as Dictionary).merge(broken[name][key], true)
		var bad := Island.from_data(data)
		if bad.problem == "" or bad.playable():
			problems.append("%s reads without a problem" % name)
	expect.call(problems.is_empty(), "curie flask: the neck reaches its length, the rainbow lighthouse on the lip at its mouth, the flame spot out in the neck, a beach along its sides; the other islands keep their round coasts; a broken neck, sectors or village feature says what is wrong",
		"; ".join(problems))


func check_turn() -> void:
	var problems := []
	var island := Island.by_id("curie")
	var base: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/islands/curie.json"))
	var flat_data := base.duplicate(true)
	flat_data.turn_deg = 0.0
	var flat := Island.from_data(flat_data)
	var t := deg_to_rad(TURN)
	if not is_equal_approx(island.turn_deg, TURN) or island.coast_necks.size() != 1 or not is_equal_approx(float(island.coast_necks[0][0]), TURN):
		problems.append("turn %.1f, neck %s (not %.0f deg)" % [island.turn_deg, str(island.coast_necks), TURN])
	else:
		var mouth := Vector2.from_angle(deg_to_rad(float(island.coast_necks[0][0]))) * float(island.coast_necks[0][2])
		if mouth.x <= 0.0 or mouth.y >= 0.0:
			problems.append("the neck's mouth %s is not up and to the right" % str(mouth))
		var light := Vector2(island.features.lighthouse[0], island.features.lighthouse[1])
		if light.distance_to(mouth) > MapIsland.LIP_DEPTH * 2.0:
			problems.append("the lighthouse %s is not at the neck's end %s" % [str(light), str(mouth)])
	if flat.problem != "":
		problems.append("the island before the turn: %s" % flat.problem)
	# Every place is the unturned one turned (the distances between them kept), the yaws with it.
	var ours := island.map_spots()
	var theirs := flat.map_spots()
	var places := [[island.home, flat.home], [_v2(island.features.lighthouse), _v2(flat.features.lighthouse)], [_v2(island.features.washing), _v2(flat.features.washing)]]
	for i in ours.size():
		places.append([ours[i][1], theirs[i][1]])
		if not is_equal_approx(float(ours[i][2]), float(theirs[i][2]) - TURN):
			problems.append("%s yaw %.1f, not %.1f" % [ours[i][0], ours[i][2], float(theirs[i][2]) - TURN])
	for key in ["houses", "potions"]:
		for i in (island.features[key] as Array).size():
			places.append([_v2(island.features[key][i]), _v2(flat.features[key][i])])
	for i in island.trees.size():
		places.append([_v2(island.trees[i]), _v2(flat.trees[i])])
	for i in island.rocks.size():
		places.append([_v2(island.rocks[i]), _v2(flat.rocks[i])])
	for i in island.paths.size():
		for k in (island.paths[i] as Array).size():
			places.append([_v2(island.paths[i][k]), _v2(flat.paths[i][k])])
	for pair in places:
		if pair[0].distance_to(pair[1].rotated(t)) > 0.001:
			problems.append("%s is not %s turned" % [str(pair[0]), str(pair[1])])
	for i in places.size():
		for k in range(i + 1, places.size()):
			if absf(places[i][0].distance_to(places[k][0]) - places[i][1].distance_to(places[k][1])) > 0.001:
				problems.append("%s to %s changed with the turn" % [str(places[i][1]), str(places[k][1])])
	var map := MapIsland.new(island)
	var flat_map := MapIsland.new(flat)
	for i in 72:
		var a := TAU * i / 72.0
		if absf(map.coast_radius(a + t) - flat_map.coast_radius(a)) > 0.001:
			problems.append("the coast at %.0f deg is not the unturned one turned" % rad_to_deg(a))
			break
	var bad := base.duplicate(true)
	bad.turn_deg = "a lot"
	if Island.from_data(bad).problem == "":
		problems.append("turn_deg not a number reads without a problem")
	bad.turn_deg = 400.0
	if Island.from_data(bad).problem == "":
		problems.append("turn_deg past 180 reads without a problem")
	expect.call(problems.is_empty(), "curie turn: turn_deg %.0f turns the whole island (the neck at %.0f deg, its mouth up and to the right with the lighthouse at its end; every place, path, decoration, yaw and the coast the unturned one turned, the distances kept); a broken turn says what is wrong" % [TURN, TURN],
		"; ".join(problems.slice(0, 8)))


static func _v2(v: Array) -> Vector2:
	return Vector2(float(v[0]), float(v[1]))


func check_released() -> void:
	var problems := []
	var island := Island.by_id("curie")
	var done := {}
	for id in Island.by_id("hutton").spots():
		done[id] = MissionRound.missions(ExperimentRegistry.find(id)).get("stages", []).size()
	if not island.playable() or bool(Island.entry("curie").get("making", false)):
		problems.append("not playable (playable %s)" % island.playable())
	if not Island.is_open("curie", done) or Island.is_open("curie", {}):
		problems.append("open after hutton %s, open before %s" % [Island.is_open("curie", done), Island.is_open("curie", {})])
	if IslandStore.product_of("curie") != "island_curie":
		problems.append("product %s" % IslandStore.product_of("curie"))
	var entry := {}
	for e in IslandCards.entries({}):
		if str(e.id) == "curie":
			entry = e
	if entry.is_empty() or IslandCards.locked_line(entry) == Locale.t("islands.soon"):
		problems.append("its card %s" % (IslandCards.locked_line(entry) if not entry.is_empty() else "missing"))
	expect.call(problems.is_empty(), "curie island released: playable, open once hutton is done (not before), product island_curie, its card names what opens it (not 곧 만나요)", "; ".join(problems))


func check_map() -> void:
	Island.use_for_run("curie")
	var screen := await _home(PHONE)
	var map: MapIsland = screen.map
	var problems := []
	if screen._spots.size() != 12:
		problems.append("%d spots" % screen._spots.size())
	var edge := MapIsland.grass_edge()
	var on_grass := func(p: Vector2, margin: float) -> bool: return p.length() + margin <= edge * map.coast_radius(atan2(p.y, p.x))
	for spot in screen._spots:
		var at := Vector2(spot.at.x, spot.at.z)
		var stand := Vector2(spot.stand.x, spot.stand.z)
		if not on_grass.call(at, float(spot.radius)) or map.water_at(at.x, at.y) or map.water_at(stand.x, stand.y):
			problems.append("%s stage past the grass or in water" % spot.id)
		for other in screen._spots:
			if other.id != spot.id and at.distance_to(Vector2(other.at.x, other.at.z)) < 2.5:
				problems.append("%s and %s closer than 2.5 m" % [spot.id, other.id])
		if screen.in_making(spot) or not (spot.id in LABS):
			problems.append("%s is %s" % [spot.id, "in the making" if screen.in_making(spot) else "not a lab"])
	for q in map.path_points:
		if not on_grass.call(q, MapIsland.PATH_WIDTH * 0.5) or map.water_at(q.x, q.y):
			problems.append("path point %s off the grass or in the pond" % str(q))
			break
	for d in map.decorations:
		if not map.features_clear(Vector2(d[1], d[2]), 0.0) or map.water_at(d[1], d[2]):
			problems.append("%s at (%.1f, %.1f) on a feature or in the pond" % [d[0], d[1], d[2]])
	var light: Array = map.island.features.lighthouse
	var light_f := map.coast_fraction(float(light[0]), float(light[1]))
	if light_f < edge or light_f > MapIsland.SHORE_F:
		problems.append("the lighthouse is not on the shore (%.2f of the coast)" % light_f)
	if Vector2(float(light[0]), float(light[1])).distance_to(Vector2(screen._spots[11].at.x, screen._spots[11].at.z)) > 4.0:
		problems.append("the lighthouse is not by the flame spot")
	await _free(screen)
	expect.call(problems.is_empty(), "curie map: 12 stages on the grass, out of the pond, 2.5 m apart, all 12 spots (%s) are labs, none in the making; the paths on the grass; trees and rocks clear; the lighthouse on the shore by the flame spot" % ", ".join(LABS),
		"; ".join(problems.slice(0, 8)))


## Each island's hills whole to the beach (a hill's height, MapIsland._hill_height, less what the ground keeps of it,
## hill_height, at most HILL_CUT_MAX), its stages on ground no more than STAGE_SKIRT_MAX uneven under their rims,
## and every path ribbon (MapIsland.path_ribbon) over the ground mesh at every probed point.
func check_ground() -> void:
	var problems := []
	var notes := []
	for id in ISLANDS:
		var island := Island.by_id(id)
		var map := MapIsland.new(island)
		var holder := Node3D.new()
		tree.root.add_child(holder)
		var built := map.build(holder, island.map_spots())
		var cut := 0.0
		for hill: Array in map._hills:
			var c: Vector2 = hill[0]
			for i in 72:
				for k in 21:
					var p := c + Vector2.from_angle(TAU * i / 72.0) * float(hill[1]) * k / 20.0
					cut = maxf(cut, map._hill_height(p.x, p.y) - map.hill_height(p.x, p.y))
		if cut > HILL_CUT_MAX:
			problems.append("%s: a hill cut %.2f m by the coast" % [id, cut])
		var skirt := 0.0
		for spot in built:
			var info: Dictionary = built[spot]
			if float(info.radius) <= 0.0:
				continue
			var lo := INF
			var hi := -INF
			for k in 8:
				var p := Vector2(info.at.x, info.at.z) + Vector2.from_angle(TAU * k / 8.0) * float(info.radius)
				lo = minf(lo, map.height_at(p.x, p.y))
				hi = maxf(hi, map.height_at(p.x, p.y))
			skirt = maxf(skirt, hi - lo)
			if hi - lo > STAGE_SKIRT_MAX:
				problems.append("%s: %s's stage on ground %.2f m uneven" % [id, spot, hi - lo])
		var gap := INF
		for li in island.paths.size():
			var ribbon: Array = map.path_ribbon(MapIsland.path_samples(island.paths[li], MapIsland.PATH_STEP))
			var left: Array = ribbon[0]
			var right: Array = ribbon[1]
			for k in left.size() - 1:
				for tri: Array in [[left[k], left[k + 1], right[k + 1]], [left[k], right[k + 1], right[k]]]:
					for a in PATH_PROBE + 1:
						for b in PATH_PROBE + 1 - a:
							var p: Vector3 = (tri[0] * a + tri[1] * b + tri[2] * (PATH_PROBE - a - b)) / float(PATH_PROBE)
							var under := p.y - map.height_at(p.x, p.z)
							if under < gap:
								gap = under
							if under < 0.0:
								problems.append("%s: path %d under the ground by %.3f m at (%.1f, %.1f)" % [id, li, -under, p.x, p.z])
		notes.append("%s cut %.2f, skirt %.2f, path gap %.3f" % [id, cut, skirt, gap])
		holder.queue_free()
		await tree.process_frame
	expect.call(problems.is_empty(), "islands' ground: no hill cut off by the coast (at most %.2f m, no cliff), every stage on even ground (rim within %.2f m), every path ribbon over the ground (%s)" % [HILL_CUT_MAX, STAGE_SKIRT_MAX, ", ".join(ISLANDS)],
		"; ".join(problems.slice(0, 8)) if not problems.is_empty() else "; ".join(notes))


## On each island the walk's way (IslandHomeScreen.route) and everyone who walks it (the trio and the keeper,
## stepped walk by walk) stay out of the water: from the square to every spot, then from spot to spot in the
## map's order (2026-12-06: round the curie spring's pond the way and the followers went over the water).
func check_walks_dry() -> void:
	var problems := []
	for id in ISLANDS:
		Island.use_for_run(id)
		var screen := await _home(PHONE)
		screen.set_process(false)
		var walks := 0
		for from in range(-1, screen._spots.size() - 1):
			var targets: Array = range(screen._spots.size()) if from < 0 else [from + 1]
			for i: int in targets:
				screen.rest_spot = from
				screen.reset_trio()
				var start := Vector2(screen.cat.position.x, screen.cat.position.z)
				var stand: Vector3 = screen._spots[i].stand
				for p in screen.route(start, Vector2(stand.x, stand.z)):
					if screen.map.water_at(p.x, p.y):
						problems.append("%s: the way %s to %s in the water at %s" % [id, "from the square" if from < 0 else "from " + screen._spots[from].id, screen._spots[i].id, str(p)])
						break
				screen._walk_to_spot(i)
				var frames := 0
				var wet := {}
				while screen._walking and frames < 2000:
					screen._step_walk(1.0 / 60.0)
					frames += 1
					for actor: Node3D in screen.walkers():
						if screen.map.water_at(actor.position.x, actor.position.z):
							wet[str(actor.name)] = int(wet.get(str(actor.name), 0)) + 1
				walks += 1
				if screen._walking:
					problems.append("%s: the walk to %s never ended" % [id, screen._spots[i].id])
					screen._walking = false
				if not wet.is_empty():
					problems.append("%s: walking %s to %s in the water %s (frames)" % [id, "from the square" if from < 0 else "from " + screen._spots[from].id, screen._spots[i].id, str(wet)])
		if walks < 2 * screen._spots.size() - 1:
			problems.append("%s: %d walks" % [id, walks])
		await _free(screen)
	Island.use_for_run(ProgressStore.FIRST_ISLAND)
	expect.call(problems.is_empty(), "islands' walks: from the square to every spot and spot to spot in order, the way and every walker (the keeper too) out of the water (%s)" % ", ".join(ISLANDS),
		"; ".join(problems.slice(0, 8)))


## Every walk of check_walks_dry, stepped at 60 fps (and 20 fps for the gaps): the walkers' steps within
## FRAME_STEP_MAX m a frame, the four MIN_GAP m apart, landing within LAND_MAX m on the last frame.
func check_walks_continuous() -> void:
	var problems := []
	var worst := 0.0
	var closest := INF
	for id in ISLANDS:
		Island.use_for_run(id)
		var screen := await _home(PHONE)
		screen.set_process(false)
		for fps: float in [60.0, 20.0]:
			for from in range(-1, screen._spots.size() - 1):
				var targets: Array = range(screen._spots.size()) if from < 0 else [from + 1]
				for i: int in targets:
					screen.rest_spot = from
					screen.reset_trio()
					var last := {}
					for actor: Node3D in screen.walkers():
						last[actor] = actor.position
					screen._walk_to_spot(i)
					var walk := "%s %s to %s at %d fps" % [id, "the square" if from < 0 else screen._spots[from].id, screen._spots[i].id, int(fps)]
					var frames := 0
					while screen._walking and frames < 2000:
						screen._step_walk(1.0 / fps)
						frames += 1
						var four: Array = screen.walkers()
						for actor: Node3D in four:
							var now: Vector3 = actor.position
							var step := Vector2(now.x - last[actor].x, now.z - last[actor].z).length()
							if fps > 30.0:
								worst = maxf(worst, step)
								if step > FRAME_STEP_MAX:
									problems.append("%s: %s jumped %.2f m at %.2f/%.2f s" % [walk, actor.name, step, screen._walk_t, screen._walk_total])
							if fps > 30.0 and not screen._walking and last[actor].y - now.y > LAND_MAX:
								problems.append("%s: %s dropped %.2f m as it landed" % [walk, actor.name, last[actor].y - now.y])
							last[actor] = now
						for a in four.size():
							for b in range(a + 1, four.size()):
								var gap := Vector2(four[a].position.x, four[a].position.z).distance_to(Vector2(four[b].position.x, four[b].position.z))
								closest = minf(closest, gap)
								if gap < MIN_GAP:
									problems.append("%s: %s and %s %.2f m apart at %.2f s" % [walk, four[a].name, four[b].name, gap, screen._walk_t])
					if screen._walking:
						problems.append("%s: never ended" % walk)
						screen._walking = false
		await _free(screen)
	Island.use_for_run(ProgressStore.FIRST_ISLAND)
	expect.call(problems.is_empty(), "islands' walks: every walker's step within %.2f m a frame at 60 fps (worst %.3f), the four at least %.1f m apart at 60 and 20 fps (closest %.3f), landing on the last frame (%s)" % [FRAME_STEP_MAX, worst, MIN_GAP, closest, ", ".join(ISLANDS)],
		"; ".join(problems.slice(0, 8)))


func _home(size: Vector2) -> Control:
	var host := Control.new()
	host.theme = load(UI_THEME).build()
	host.size = size
	tree.root.add_child(host)
	var screen: Control = load("res://scripts/app/island_home_screen.gd").new()
	host.add_child(screen)
	for i in 4:
		await tree.process_frame
	return screen


func _free(screen: Control) -> void:
	screen.get_parent().queue_free()
	for i in 3:
		await tree.process_frame
