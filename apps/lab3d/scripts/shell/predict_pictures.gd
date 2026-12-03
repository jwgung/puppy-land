## The prediction's picture buttons (Plan G4, G2): one small drawing per choice, drawn with the
## canvas's 2D calls (no textures). Each shows the two cases side by side, the one the choice says
## in orange (thick) and the other pale: "the strong throw lands farther" against "both land
## together". The same few colours as the first round's throws (orange, pale sand, brown ground,
## water blue). The definition's predict.choices[].picture names a kind (ExperimentRegistry checks it).
class_name PredictPictures
extends RefCounted

const KINDS := ["long_arc", "same_arc", "fall_together", "fall_heavy_first", "light_flies", "both_stop",
	"spring_slow", "spring_even", "rubber_floor", "steel_floor", "push_harder", "push_same", "lever_far", "lever_same",
	"orbit_leave", "orbit_stay", "drum_big", "drum_small", "swing_slow", "swing_same",
	"pulley_many", "pulley_same", "slope_steep", "slope_same", "throw_slant", "throw_steep",
	# 2026-10-29: the questions that stage 1 answers (ExperimentScreen: answered by doing the first mission).
	"throw_low_near", "throw_low_far", "hit_flies", "hit_stop", "spring_reach_full", "spring_reach_short",
	"push_wait", "push_now", "lever_near_hard", "lever_near_easy", "drum_floats", "drum_sinks",
	"pulley_one_hard", "pulley_one_easy", "slide_go", "slide_stay",
	# #74 (낮과 밤): does the sun move round, or does the Earth turn?
	"sun_moves", "earth_spins",
	# #86 (그림자 시계): with the sun high, does the stick's shadow get shorter or longer?
	"shadow_short", "shadow_long",
	# #87 (계절): would an upright Earth have seasons?
	"seasons_change", "seasons_same",
	# #91 (물의 여행): does warmed seawater rise into the sky, or stay in the sea?
	"water_rises", "water_stays",
	# #92 (구름과 이슬): the drops on a cold cup, from the air or from inside?
	"dew_from_air", "dew_from_inside",
	# #93 (바닷바람): on a sunny day, does the wind blow from the sea or from the land?
	"breeze_from_sea", "breeze_from_land",
	# #94 (태풍·비구름): does a rain cloud grow over a cold sea?
	"cloud_grows", "cloud_stays",
	# #95 (강물이 깎고 쌓기): where does the water cut the land most, the steep land or the flat land?
	"cut_steep", "cut_flat",
	# #96 (지층 쌓기): which layer is the oldest, the bottom one or the top one?
	"strata_bottom", "strata_top",
	# #97 (지진): which ground shakes more, rock or sand?
	"quake_rock", "quake_sand",
	# #98 (화산): what mountain does sticky lava make?
	"mountain_tall", "mountain_wide",
	# #156 (퍼지는 냄새와 잉크): does ink spread first in cold water or in hot water?
	"ink_cold_first", "ink_hot_first",
	# #157 (녹으면 사라질까?): is the dissolved salt gone or still in the water?
	"salt_gone", "salt_stays",
	# #158 (되돌릴 수 있을까?): does melted chocolate set again when it cools?
	"melt_sets", "melt_stays",
	# #159 (빵 반죽 부풀리기): does dough rise better somewhere warm or somewhere cold? (the same bowl on both)
	"dough_warm", "dough_cold",
	# #160 (깨끗한 물 만들기): is sand-filtered water fine to drink, or must it be boiled?
	"drink_ok", "drink_boil",
	# #161 (비누로 손 씻기): does water alone wash butter off a hand, or is soap needed?
	"oil_water", "oil_soap",
	# #162 (신 것과 미끈한 것): does vinegar turn purple cabbage water red or green?
	"cabbage_red", "cabbage_green",
	# #163 (이 지키기): does an eggshell soaked in vinegar go soft or stay as it is?
	"tooth_soft", "tooth_hard",
	# #164 (거품 풍선): does vinegar with baking soda fizz and fill the balloon, or does nothing happen?
	"bubble_fizz", "bubble_none"] \
	# #165 (불이 타려면): does a candle under a cup go out or keep burning? (listed once, in FirePictures)
	+ FirePictures.PREDICT_KINDS \
	# #166 (녹슨 쇠): does the nail rust in a dry bowl or in water? (listed once, in RustPictures)
	+ RustPictures.PREDICT_KINDS \
	# #167 (불꽃 색): does salt turn the fire yellow or blue? (listed once, in FlamePictures)
	+ FlamePictures.PREDICT_KINDS
const STRONG := Color("e2683c")
const PALE := Color("c9b892")
const GROUND := Color("8a6a46")
const WATER := Color("7fb8e0")
const STEEL := Color("9aa7b0")
const BALL_BLUE := Color("2d7cf6")
const CRATE := Color("5b4636")
const CAT := Color("f2a64a")
const SUN := Color("f2c14e")             # the star (orbit_*) and the sun (sun_moves / earth_spins)
const LAND := Color("4fbf3b")            # the Earth's land (sun_moves / earth_spins)
const SHADOW := ArtPalette.CAST_SHADOW  # the stick, its cap and its shadow (shadow_short / shadow_long)
const STICK := Color("c98d4f")
const CAP := Color("ff3b3b")
const NIGHT_SHADE := Color(0.1, 0.14, 0.35, 0.55)   # the Earth's far half (the night)
const LAVA_HILL := Color("c8501a")      # the mountain the sticky lava makes (mountain_*, #98)
const INK := Color("2a3cb0")            # the ink in the glasses (ink_*, #156)


## Draws `kind` filling `canvas` (an unknown kind draws the ground only).
static func draw(canvas: Control, kind: String) -> void:
	var r := Rect2(Vector2.ZERO, canvas.size).grow(-6.0)
	if kind in FirePictures.PREDICT_KINDS:   # #165 (불이 타려면): the candle under a cup, out or still burning
		FirePictures.predict(canvas, r, kind == FirePictures.PREDICT_KINDS[0], STRONG, PALE)
	if kind in RustPictures.PREDICT_KINDS:   # #166 (녹슨 쇠): a nail in a dry bowl or in a bowl of water
		RustPictures.predict(canvas, r, kind, STRONG, PALE)
		return
	if kind in FlamePictures.PREDICT_KINDS:   # #167 (불꽃 색): salt into the fire, burning yellow or blue
		FlamePictures.predict(canvas, r, kind == FlamePictures.PREDICT_KINDS[0], STRONG, PALE)
		return
	match kind:
		"long_arc", "same_arc":
			_throws(canvas, r, kind == "long_arc")
		"throw_slant", "throw_steep":
			_angles(canvas, r, kind == "throw_steep")
		"fall_together", "fall_heavy_first":
			_fall(canvas, r, kind == "fall_heavy_first")
		"light_flies", "both_stop":
			_collide(canvas, r, kind == "light_flies")
		"spring_slow", "spring_even":
			_springs(canvas, r, kind == "spring_slow")
		"rubber_floor", "steel_floor":
			_floor(canvas, r, kind == "rubber_floor")
		"push_harder", "push_same":
			_push(canvas, r, kind == "push_harder")
		"lever_far", "lever_same":
			_lever(canvas, r, kind == "lever_far")
		"orbit_leave", "orbit_stay":
			_orbit(canvas, r, kind == "orbit_leave")
		"drum_big", "drum_small":
			_drums(canvas, r, kind == "drum_big")
		"swing_slow", "swing_same":
			_swings(canvas, r, kind == "swing_slow")
		"pulley_many", "pulley_same":
			_pulleys(canvas, r, kind == "pulley_many")
		"slope_steep", "slope_same":
			_slopes(canvas, r, kind == "slope_steep")
		"throw_low_near", "throw_low_far":
			_lows(canvas, r, kind == "throw_low_near")
		"hit_flies", "hit_stop":
			_hits(canvas, r, kind == "hit_flies")
		"spring_reach_full", "spring_reach_short":
			_reach(canvas, r, kind == "spring_reach_full")
		"push_wait", "push_now":
			_push_wait(canvas, r, kind == "push_wait")
		"lever_near_hard", "lever_near_easy":
			_lever_near(canvas, r, kind == "lever_near_hard")
		"drum_floats", "drum_sinks":
			_drum_one(canvas, r, kind == "drum_floats")
		"pulley_one_hard", "pulley_one_easy":
			_pulley_one(canvas, r, kind == "pulley_one_hard")
		"slide_go", "slide_stay":
			_slide(canvas, r, kind == "slide_go")
		"sun_moves", "earth_spins":
			_day_night(canvas, r, kind == "sun_moves")
		"shadow_short", "shadow_long":
			_shadow(canvas, r, kind == "shadow_short")
		"seasons_change", "seasons_same":
			_seasons(canvas, r, kind == "seasons_change")
		"water_rises", "water_stays":
			_water(canvas, r, kind == "water_rises")
		"dew_from_air", "dew_from_inside":
			_dew(canvas, r, kind == "dew_from_air")
		"ink_cold_first", "ink_hot_first":
			_ink_glasses(canvas, r, kind == "ink_hot_first")
		"salt_gone", "salt_stays":
			_salt_glass(canvas, r, kind == "salt_stays")
		"drink_ok", "drink_boil":
			CleanWaterPictures.predict(canvas, r, kind == "drink_boil", STRONG, PALE)
		"oil_water", "oil_soap":
			SoapPictures.predict(canvas, r, kind == "oil_soap", STRONG, PALE)
		"cabbage_red", "cabbage_green":
			CabbagePictures.predict(canvas, r, kind == "cabbage_green", STRONG, PALE)
		"tooth_soft", "tooth_hard":
			ToothPictures.predict(canvas, r, kind == "tooth_soft", STRONG, PALE)
		"bubble_fizz", "bubble_none":
			BubblePictures.predict(canvas, r, kind == "bubble_fizz", STRONG, PALE)
		"melt_sets", "melt_stays":
			MeltCookPictures.predict(canvas, r, kind == "melt_sets", STRONG, PALE)
		"dough_warm", "dough_cold":
			_dough_place(canvas, r, kind == "dough_warm")
		"breeze_from_sea", "breeze_from_land":
			_breeze(canvas, r, kind == "breeze_from_sea")
		"cloud_grows", "cloud_stays":
			_cold_cloud(canvas, r, kind == "cloud_grows")
		"cut_steep", "cut_flat":
			_cuts(canvas, r, kind == "cut_steep")
		"strata_bottom", "strata_top":
			_strata(canvas, r, kind == "strata_bottom")
		"quake_rock", "quake_sand":
			_quake(canvas, r, kind == "quake_sand")
		"mountain_tall", "mountain_wide":
			_mountains(canvas, r, kind == "mountain_tall")
		_:
			_ground(canvas, r)


static func _ground(canvas: Control, r: Rect2) -> void:
	canvas.draw_line(Vector2(r.position.x, r.end.y), r.end, GROUND, 3.0)


## An arrow from `from` to `to` with a small head.
static func _arrow(canvas: Control, from: Vector2, to: Vector2, color: Color, width: float) -> void:
	canvas.draw_line(from, to, color, width, true)
	var d := (to - from).normalized() * (4.0 + width * 1.5)
	var side := Vector2(-d.y, d.x) * 0.6
	canvas.draw_colored_polygon(PackedVector2Array([to + d * 0.5, to - d + side, to - d - side]), color)


## Two throws from the same hand, a soft one (thin, pale) and a strong one (thick): the strong one
## lands farther ("long_arc"), or both land together ("same_arc").
static func _throws(canvas: Control, r: Rect2, far: bool) -> void:
	_ground(canvas, r)
	var soft := 0.45
	_arc(canvas, r, 0.95 if far else soft, 0.9 if far else 0.5, STRONG, 6.0)
	_arc(canvas, r, soft, 0.5, PALE, 3.0)   # on top: both show when they land together
	canvas.draw_circle(Vector2(r.position.x + 8.0, r.end.y - 8.0), 7.0, STRONG)


## Two throws of the same speed (2026-10-29, the angle game): a slanted one landing far and a steep
## one going high and landing near; the choice's one thick orange, the other pale.
static func _angles(canvas: Control, r: Rect2, steep: bool) -> void:
	_ground(canvas, r)
	_arc(canvas, r, 0.95, 0.5, PALE if steep else STRONG, 3.0 if steep else 6.0)
	_arc(canvas, r, 0.45, 0.95, STRONG if steep else PALE, 6.0 if steep else 3.0)
	canvas.draw_circle(Vector2(r.position.x + 8.0, r.end.y - 8.0), 7.0, STRONG)


## A throw drawn as a parabola from the left end over `reach` of the width, `rise` of the height.
static func _arc(canvas: Control, r: Rect2, reach: float, rise: float, color: Color, width: float) -> void:
	var points := PackedVector2Array()
	for i in 17:
		var k := i / 16.0
		points.append(Vector2(r.position.x + 8.0 + k * (r.size.x - 8.0) * reach, r.end.y - 8.0 - 4.0 * k * (1.0 - k) * r.size.y * rise))
	canvas.draw_polyline(points, color, width, true)


## A big (orange) and a small (pale) ball falling: side by side ("fall_together") or the big one
## ahead ("fall_heavy_first"), each with its fall arrow.
static func _fall(canvas: Control, r: Rect2, heavy_first: bool) -> void:
	_ground(canvas, r)
	var big := Vector2(r.position.x + r.size.x * 0.33, r.end.y - r.size.y * (0.3 if heavy_first else 0.62))
	var small := Vector2(r.position.x + r.size.x * 0.67, r.end.y - r.size.y * 0.62)
	_arrow(canvas, big + Vector2(0.0, 16.0), big + Vector2(0.0, 30.0), STRONG, 3.0)
	_arrow(canvas, small + Vector2(0.0, 11.0), small + Vector2(0.0, 25.0), PALE, 3.0)
	canvas.draw_circle(big, 14.0, STRONG)
	canvas.draw_circle(small, 8.0, PALE)


## A big ball (pale) has hit a small one (orange): the small one flies off fast ("light_flies") or
## both stand still together ("both_stop").
static func _collide(canvas: Control, r: Rect2, flies: bool) -> void:
	_ground(canvas, r)
	var y := r.end.y - 16.0
	var big := Vector2(r.position.x + r.size.x * 0.3, y)
	var small := Vector2(big.x + 14.0 + 8.0 + (r.size.x * 0.22 if flies else 0.0), r.end.y - 8.0)
	canvas.draw_circle(big, 14.0, PALE)
	canvas.draw_circle(small, 8.0, STRONG)
	if flies:
		_arrow(canvas, big + Vector2(16.0, -22.0), big + Vector2(30.0, -22.0), PALE, 3.0)
		_arrow(canvas, small + Vector2(12.0, -16.0), small + Vector2(r.size.x * 0.35, -16.0), STRONG, 4.0)
	else:
		for k in [-1.0, 1.0]:   # small still marks over both
			canvas.draw_line(Vector2(big.x + k * 6.0, y - 30.0), Vector2(big.x + k * 6.0, y - 22.0), PALE, 3.0)
			canvas.draw_line(Vector2(small.x + k * 5.0, y - 30.0), Vector2(small.x + k * 5.0, y - 22.0), STRONG, 3.0)


## Two springs from a wall pulled out as far and let go together, a small ball (pale, top) and a big
## one (orange, bottom), a moment later: the small one is already back near the wall with a long
## "fast" arrow while the big one is still out with a short one ("spring_slow"), or both are at the
## same place with the same arrow ("spring_even").
static func _springs(canvas: Control, r: Rect2, slow: bool) -> void:
	var wall := r.position.x + 6.0
	canvas.draw_line(Vector2(wall, r.position.y), Vector2(wall, r.end.y), GROUND, 4.0)
	var top := r.position.y + r.size.y * 0.28
	var bottom := r.position.y + r.size.y * 0.74
	var back := r.size.x * 0.42
	var out := r.size.x * 0.78 if slow else back
	_spring(canvas, Vector2(wall, top), back, PALE, 8.0)
	_spring(canvas, Vector2(wall, bottom), out, STRONG, 13.0)
	# Each ball's speed back towards the wall: an arrow above it, the longer the faster.
	var quick := r.size.x * (0.32 if slow else 0.2)
	var steady := r.size.x * (0.12 if slow else 0.2)
	_arrow(canvas, Vector2(wall + back + quick * 0.5, top - 15.0), Vector2(wall + back - quick * 0.5, top - 15.0), PALE, 3.0)
	_arrow(canvas, Vector2(wall + out + steady * 0.5, bottom - 20.0), Vector2(wall + out - steady * 0.5, bottom - 20.0), STRONG, 3.0)


## A zigzag spring of `length` from `from` with a ball of `radius` at its end.
static func _spring(canvas: Control, from: Vector2, length: float, color: Color, radius: float) -> void:
	var points := PackedVector2Array([from])
	var coils := 8
	for i in coils:
		points.append(from + Vector2((i + 0.5) / coils * (length - radius), -7.0 if i % 2 == 0 else 7.0))
	points.append(from + Vector2(length - radius, 0.0))
	canvas.draw_polyline(points, color, 3.0, true)
	canvas.draw_circle(from + Vector2(length, 0.0), radius, color)


## A box with a push arrow on a rubber floor (dark bumps) or a metal floor (flat grey, shine marks).
static func _floor(canvas: Control, r: Rect2, rubber: bool) -> void:
	var y := r.end.y - 6.0
	if rubber:
		var bumps := PackedVector2Array()
		for i in 13:
			bumps.append(Vector2(r.position.x + i / 12.0 * r.size.x, y + (0.0 if i % 2 == 0 else 6.0)))
		canvas.draw_rect(Rect2(r.position.x, y, r.size.x, 6.0), Color("5b4636"))
		canvas.draw_polyline(bumps, Color("3b2c22"), 4.0, true)
	else:
		canvas.draw_rect(Rect2(r.position.x, y, r.size.x, 6.0), STEEL)
		for x in [0.2, 0.55, 0.85]:
			canvas.draw_line(Vector2(r.position.x + r.size.x * x, y + 2.0), Vector2(r.position.x + r.size.x * x + 14.0, y + 2.0), Color("ffffff"), 2.0)
	var box := Rect2(r.position.x + r.size.x * 0.45, y - 40.0, 40.0, 40.0)
	canvas.draw_rect(box, STRONG)
	_arrow(canvas, Vector2(r.position.x + 10.0, y - 20.0), Vector2(box.position.x - 4.0, y - 20.0), GROUND, 4.0)


## A light box (pale, small) and a heavy box (orange, big) on one floor, each with its push arrow:
## the heavy one's is longer ("push_harder": it needs a harder push) or the same ("push_same").
static func _push(canvas: Control, r: Rect2, harder: bool) -> void:
	_ground(canvas, r)
	var y := r.end.y - 6.0
	var light := Rect2(r.position.x + r.size.x * 0.26, y - 22.0, 22.0, 22.0)
	canvas.draw_rect(light, PALE)
	_arrow(canvas, Vector2(light.position.x - 22.0, y - 11.0), Vector2(light.position.x - 3.0, y - 11.0), PALE, 4.0)
	var heavy := Rect2(r.position.x + r.size.x * 0.68, y - 44.0, 44.0, 44.0)
	canvas.draw_rect(heavy, STRONG)
	var reach := 52.0 if harder else 19.0
	_arrow(canvas, Vector2(heavy.position.x - 3.0 - reach, y - 22.0), Vector2(heavy.position.x - 3.0, y - 22.0), STRONG, 6.0 if harder else 4.0)


## A lever: the load on the left, the fulcrum, a hand arrow near it (pale) and one at the far end
## (orange): the far one is shorter ("lever_far": less force) or the same ("lever_same").
static func _lever(canvas: Control, r: Rect2, less: bool) -> void:
	_ground(canvas, r)
	var y := r.end.y - 26.0
	canvas.draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), GROUND, 5.0)
	var pivot := r.position.x + r.size.x * 0.32
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(pivot, y + 3.0), Vector2(pivot - 12.0, r.end.y), Vector2(pivot + 12.0, r.end.y)]), PALE)
	canvas.draw_rect(Rect2(r.position.x + 4.0, y - 26.0, 26.0, 24.0), Color("5b4636"))
	var near := r.position.x + r.size.x * 0.5
	var far := r.end.x - 8.0
	_arrow(canvas, Vector2(near, y - 52.0), Vector2(near, y - 6.0), PALE, 4.0)
	var top := y - (22.0 if less else 52.0)
	_arrow(canvas, Vector2(far, top), Vector2(far, y - 6.0), STRONG, 5.0)


## The star and the planet's path: off the picture ("orbit_leave") or a closed loop ("orbit_stay").
static func _orbit(canvas: Control, r: Rect2, leave: bool) -> void:
	var star := Vector2(r.position.x + r.size.x * 0.38, r.get_center().y)
	canvas.draw_circle(star, 14.0, SUN)
	var points := PackedVector2Array()
	if leave:
		for i in 17:   # from under the star, round its right side and away (an opening spiral)
			var k := i / 16.0
			var a := PI * 0.5 - k * PI * 0.85
			var d := 24.0 + k * k * r.size.x * 0.45
			points.append(star + Vector2(cos(a) * d, sin(a) * d * 0.4))
		canvas.draw_polyline(points, STRONG, 4.0, true)
		_arrow(canvas, points[-2], points[-1], STRONG, 4.0)
	else:
		for i in 33:
			var a := i / 32.0 * TAU
			points.append(star + Vector2(cos(a) * r.size.x * 0.34 + r.size.x * 0.08, sin(a) * r.size.y * 0.42))
		canvas.draw_polyline(points, STRONG, 4.0, true)
	canvas.draw_circle(points[0], 6.0, STRONG)


## A big and a small drum of the same weight in water: the one the choice names floats higher
## (orange), the other sits deeper (pale).
static func _drums(canvas: Control, r: Rect2, big_wins: bool) -> void:
	var water := r.position.y + r.size.y * 0.5
	canvas.draw_rect(Rect2(r.position.x, water, r.size.x, r.end.y - water), WATER)
	var big := Vector2(56.0, 50.0)
	var small := Vector2(34.0, 34.0)
	# Out of the water: most of the winner (0.7), little of the other (0.2).
	var big_out := 0.7 if big_wins else 0.2
	var small_out := 0.2 if big_wins else 0.7
	canvas.draw_rect(Rect2(r.position.x + r.size.x * 0.12, water - big.y * big_out, big.x, big.y), STRONG if big_wins else PALE)
	canvas.draw_rect(Rect2(r.position.x + r.size.x * 0.64, water - small.y * small_out, small.x, small.y), PALE if big_wins else STRONG)
	canvas.draw_line(Vector2(r.position.x, water), Vector2(r.end.x, water), Color("4f86b3"), 2.0)


## A short (pale) and a long (orange) pendulum let go together: the long one is still behind
## ("swing_slow") or both swing at the same angle ("swing_same").
static func _swings(canvas: Control, r: Rect2, slow: bool) -> void:
	var beam := r.position.y + 2.0
	canvas.draw_line(Vector2(r.position.x, beam), Vector2(r.end.x, beam), GROUND, 4.0)
	var short_top := Vector2(r.position.x + r.size.x * 0.3, beam)
	var long_top := Vector2(r.position.x + r.size.x * 0.7, beam)
	var short_end := short_top + Vector2(0.0, r.size.y * 0.5).rotated(-0.5)
	var long_end := long_top + Vector2(0.0, r.size.y * 0.92).rotated(0.45 if slow else -0.5)
	canvas.draw_line(short_top, short_end, PALE, 3.0)
	canvas.draw_circle(short_end, 8.0, PALE)
	canvas.draw_line(long_top, long_end, STRONG, 3.0)
	canvas.draw_circle(long_end, 10.0, STRONG)


## Two pulleys lifting the same load: one rope (pale, long hand arrow) and four ropes (orange): the
## four-rope hand pulls with a shorter arrow ("pulley_many") or the same ("pulley_same").
static func _pulleys(canvas: Control, r: Rect2, less: bool) -> void:
	var beam := r.position.y + 2.0
	canvas.draw_line(Vector2(r.position.x, beam), Vector2(r.end.x, beam), GROUND, 4.0)
	var box_y := r.end.y - 22.0
	for side in [[0.22, 1, PALE], [0.68, 4, STRONG]]:
		var x: float = r.position.x + r.size.x * float(side[0])
		var n: int = side[1]
		var color: Color = side[2]
		for i in n:
			var sx := x - 9.0 + (18.0 * i / maxf(1.0, n - 1.0) if n > 1 else 9.0)
			canvas.draw_line(Vector2(sx, beam), Vector2(sx, box_y), color, 2.0)
		canvas.draw_rect(Rect2(x - 14.0, box_y, 28.0, 22.0), Color("5b4636"))
		var length := 46.0 if (n == 1 or not less) else 18.0
		_arrow(canvas, Vector2(x + 26.0, beam + 12.0), Vector2(x + 26.0, beam + 12.0 + length), color, 4.0)


## A gentle (pale) and a steep (orange) slope with a box: the steep box's arrow is longer
## ("slope_steep") or both arrows are the same ("slope_same").
static func _slopes(canvas: Control, r: Rect2, faster: bool) -> void:
	_ground(canvas, r)
	var half := r.size.x * 0.5
	for side in [[0.0, 0.25, PALE, 22.0], [half, 0.75, STRONG, 44.0 if faster else 22.0]]:
		var x0: float = r.position.x + float(side[0]) + 4.0
		var rise: float = r.size.y * float(side[1])
		var color: Color = side[2]
		var top := Vector2(x0, r.end.y - rise)
		var foot := Vector2(x0 + half - 10.0, r.end.y)
		canvas.draw_colored_polygon(PackedVector2Array([top, foot, Vector2(x0, r.end.y)]), Color(color, 0.45))
		canvas.draw_line(top, foot, color, 3.0, true)
		var down := (foot - top).normalized()
		var normal := Vector2(down.y, -down.x)
		var at := top + down * 18.0 + normal * 9.0
		canvas.draw_circle(at, 8.0, color)
		_arrow(canvas, at + down * 12.0, at + down * (12.0 + float(side[3])), color, 3.0)


## Two low throws of the same speed (2026-10-29, stage 1 of the angle game): one lands near (orange
## when the choice is "near"), the other far; the choice's one thick orange, the other pale.
static func _lows(canvas: Control, r: Rect2, near: bool) -> void:
	_ground(canvas, r)
	_arc(canvas, r, 0.95 if near else 0.38, 0.24, PALE, 3.0)
	_arc(canvas, r, 0.38 if near else 0.95, 0.24, STRONG, 6.0)
	canvas.draw_circle(Vector2(r.position.x + 8.0, r.end.y - 8.0), 7.0, STRONG)


## Short still marks over a point (two little upright lines).
static func _still(canvas: Control, at: Vector2, color: Color) -> void:
	for k in [-1.0, 1.0]:
		canvas.draw_line(at + Vector2(k * 6.0, -8.0), at + Vector2(k * 6.0, 0.0), color, 3.0)


## Speed lines behind something moving right (three short lines on its left).
static func _speed(canvas: Control, at: Vector2, color: Color) -> void:
	for k in 3:
		var y := at.y - 8.0 + k * 8.0
		canvas.draw_line(Vector2(at.x - 26.0 + k * 3.0, y), Vector2(at.x - 12.0, y), color, 2.5)


## A blue ball has hit an orange ball of the same size: the orange one rolls off fast while the blue
## one stops ("hit_flies"), or both stand still together ("hit_stop").
static func _hits(canvas: Control, r: Rect2, flies: bool) -> void:
	_ground(canvas, r)
	var y := r.end.y - 11.0
	var blue := Vector2(r.position.x + r.size.x * 0.3, y)
	canvas.draw_circle(blue, 11.0, BALL_BLUE)
	var orange := Vector2(blue.x + 22.0 + (r.size.x * 0.4 if flies else 0.0), y)
	canvas.draw_circle(orange, 11.0, STRONG)
	_still(canvas, blue + Vector2(0.0, -16.0), PALE)
	if flies:
		_speed(canvas, orange, STRONG)
		_arrow(canvas, orange + Vector2(-8.0, -22.0), orange + Vector2(18.0, -22.0), STRONG, 4.0)
	else:
		_still(canvas, orange + Vector2(0.0, -16.0), STRONG)


## A spring from the wall, the ball pulled out to the right (pale, dashed spot) and where it swings to
## on the other side: as far as it was pulled ("spring_reach_full") or only a little ("_short").
static func _reach(canvas: Control, r: Rect2, full: bool) -> void:
	var wall := r.position.x + 6.0
	canvas.draw_line(Vector2(wall, r.position.y + 10.0), Vector2(wall, r.end.y - 4.0), GROUND, 4.0)
	var y := r.get_center().y + 8.0
	var rest := r.position.x + r.size.x * 0.55
	var pulled := r.size.x * 0.3
	canvas.draw_line(Vector2(rest, y - 22.0), Vector2(rest, y + 16.0), PALE, 2.0)
	canvas.draw_circle(Vector2(rest + pulled, y), 10.0, PALE)
	var to := rest - (pulled if full else pulled * 0.35)
	_spring(canvas, Vector2(wall, y), to - wall, STRONG, 10.0)
	_arrow(canvas, Vector2(rest + pulled, y - 22.0), Vector2(to, y - 22.0), STRONG, 4.0)


## A box pushed harder and harder: it first stays (a small push, still marks) and moves only under a
## big push ("push_wait"), or it moves at the first small push ("push_now").
static func _push_wait(canvas: Control, r: Rect2, waits: bool) -> void:
	_ground(canvas, r)
	var y := r.end.y - 4.0
	var size := 26.0
	if waits:
		var still := Rect2(r.position.x + 30.0, y - size, size, size)
		canvas.draw_rect(still, PALE)
		_arrow(canvas, Vector2(still.position.x - 22.0, y - size * 0.5), Vector2(still.position.x - 3.0, y - size * 0.5), PALE, 3.0)
		_still(canvas, still.get_center() + Vector2(0.0, -size * 0.5 - 4.0), PALE)
		var moved := Rect2(r.end.x - size - 6.0, y - size, size, size)
		canvas.draw_rect(moved, STRONG)
		_arrow(canvas, Vector2(moved.position.x - 52.0, y - size * 0.5), Vector2(moved.position.x - 30.0, y - size * 0.5), STRONG, 6.0)
		_speed(canvas, moved.position + Vector2(0.0, size * 0.5), STRONG)
	else:
		var moved := Rect2(r.position.x + r.size.x * 0.62, y - size, size, size)
		canvas.draw_rect(moved, STRONG)
		_arrow(canvas, Vector2(r.position.x + 8.0, y - size * 0.5), Vector2(r.position.x + 30.0, y - size * 0.5), STRONG, 3.0)
		_speed(canvas, moved.position + Vector2(0.0, size * 0.5), STRONG)


## A lever with the chest on the left and the hand pressing right next to the fulcrum: a long, thick
## push ("lever_near_hard": hard) or a short one ("lever_near_easy").
static func _lever_near(canvas: Control, r: Rect2, hard: bool) -> void:
	_ground(canvas, r)
	var y := r.end.y - 26.0
	canvas.draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), GROUND, 5.0)
	var pivot := r.position.x + r.size.x * 0.45
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(pivot, y + 3.0), Vector2(pivot - 12.0, r.end.y), Vector2(pivot + 12.0, r.end.y)]), PALE)
	canvas.draw_rect(Rect2(r.position.x + 4.0, y - 26.0, 30.0, 24.0), CRATE)
	var at := pivot + 22.0
	var top := y - (64.0 if hard else 22.0)
	_arrow(canvas, Vector2(at, top), Vector2(at, y - 6.0), STRONG, 7.0 if hard else 4.0)


## The barrel with the bread cat riding on it (2026-11-02, the raft): afloat with its top out of the
## water ("drum_floats") or down on the bottom ("drum_sinks").
static func _drum_one(canvas: Control, r: Rect2, floats: bool) -> void:
	var water := r.position.y + r.size.y * 0.32
	canvas.draw_rect(Rect2(r.position.x, water, r.size.x, r.end.y - water), WATER)
	var drum := Vector2(48.0, 36.0)
	var x := r.get_center().x - drum.x * 0.5
	var top := water - drum.y * 0.45 if floats else r.end.y - drum.y - 26.0
	canvas.draw_rect(Rect2(x, top, drum.x, drum.y), STRONG)
	# The cat's head on the lid: a round face and two ears.
	var face := Vector2(x + drum.x * 0.5, top - 10.0)
	for side in [-1.0, 1.0]:
		canvas.draw_colored_polygon(PackedVector2Array([face + Vector2(side * 9.0, -2.0), face + Vector2(side * 3.0, -8.0), face + Vector2(side * 10.0, -13.0)]), CAT)
	canvas.draw_circle(face, 10.0, CAT)
	canvas.draw_line(Vector2(r.position.x, water), Vector2(r.end.x, water), Color("4f86b3"), 2.0)


## One rope lifting the chest from a beam: the hand's pull arrow is long and thick ("pulley_one_hard")
## or short ("pulley_one_easy").
static func _pulley_one(canvas: Control, r: Rect2, hard: bool) -> void:
	var beam := r.position.y + 2.0
	canvas.draw_line(Vector2(r.position.x, beam), Vector2(r.end.x, beam), GROUND, 4.0)
	var wheel := Vector2(r.get_center().x, beam + 12.0)
	canvas.draw_circle(wheel, 9.0, PALE)
	var load_x := wheel.x - 9.0
	var hand_x := wheel.x + 9.0
	canvas.draw_line(Vector2(load_x, wheel.y), Vector2(load_x, r.end.y - 24.0), PALE, 2.0)
	canvas.draw_rect(Rect2(load_x - 16.0, r.end.y - 24.0, 32.0, 24.0), CRATE)
	canvas.draw_line(Vector2(hand_x, wheel.y), Vector2(hand_x, wheel.y + 18.0), PALE, 2.0)
	var length := 56.0 if hard else 18.0
	_arrow(canvas, Vector2(hand_x + 14.0, wheel.y + 4.0), Vector2(hand_x + 14.0, wheel.y + 4.0 + length), STRONG, 7.0 if hard else 4.0)


## A steel slide: the box has slid down to its foot with speed lines ("slide_go") or still sits at the
## top with still marks ("slide_stay").
static func _slide(canvas: Control, r: Rect2, goes: bool) -> void:
	_ground(canvas, r)
	var top := Vector2(r.position.x + 6.0, r.position.y + r.size.y * 0.25)
	var foot := Vector2(r.end.x - 26.0, r.end.y)
	canvas.draw_colored_polygon(PackedVector2Array([top, foot, Vector2(top.x, r.end.y)]), Color(STEEL, 0.6))
	canvas.draw_line(top, foot, STEEL, 4.0, true)
	var down := (foot - top).normalized()
	var normal := Vector2(down.y, -down.x)
	var at := (top + down * 18.0 if not goes else foot - down * 16.0) + normal * 10.0
	canvas.draw_circle(at, 9.0, STRONG)
	if goes:
		for k in 3:
			var back := at - down * (16.0 + k * 6.0) + normal * (k - 1) * 6.0
			canvas.draw_line(back, back - down * 10.0, STRONG, 2.5)
	else:
		_still(canvas, at + Vector2(0.0, -12.0), STRONG)


## The sun (left) and the Earth (right, its far half dark): the sun goes round the Earth on an
## orange arc ("sun_moves"), or the Earth turns on the spot, an orange arrow round it ("earth_spins").
## The one that moves is the choice's; the other stands still.
static func _day_night(canvas: Control, r: Rect2, sun_moves: bool) -> void:
	var sun := Vector2(r.position.x + r.size.x * 0.2, r.get_center().y + 4.0)
	var earth := Vector2(r.position.x + r.size.x * 0.66, r.get_center().y + 4.0)
	var radius := minf(r.size.y * 0.27, 26.0)
	for k in 8:   # the sun's rays
		var a := TAU * k / 8.0
		var d := Vector2(cos(a), sin(a))
		canvas.draw_line(sun + d * 15.0, sun + d * 21.0, SUN, 3.0, true)
	canvas.draw_circle(sun, 12.0, SUN)
	canvas.draw_circle(earth, radius, WATER)
	canvas.draw_circle(earth + Vector2(-radius * 0.3, -radius * 0.2), radius * 0.35, LAND)
	var night := PackedVector2Array()   # the half away from the sun
	for k in 17:
		var a := -PI * 0.5 + PI * k / 16.0
		night.append(earth + Vector2(cos(a), sin(a)) * radius)
	canvas.draw_colored_polygon(night, NIGHT_SHADE)
	if sun_moves:
		var arc := PackedVector2Array()   # over the Earth from the sun's side round to its far side
		var mid := (sun + earth) * 0.5 + Vector2(r.size.x * 0.12, 0.0)
		var rx := r.size.x * 0.4
		for k in 15:
			var a := PI + PI * 0.92 * k / 14.0
			arc.append(mid + Vector2(cos(a) * rx, sin(a) * r.size.y * 0.42))
		canvas.draw_polyline(arc, STRONG, 4.0, true)
		_arrow(canvas, arc[-2], arc[-1], STRONG, 4.0)
	else:
		var ring := PackedVector2Array()   # round the Earth, passing in front left to right
		var rx := radius + 9.0
		for k in 23:
			var a := PI * 0.8 + PI * 1.5 * k / 22.0   # left, the front (below) left to right, round the back
			ring.append(earth + Vector2(cos(a) * rx, -sin(a) * rx * 0.42 + radius * 0.15))
		canvas.draw_polyline(ring, STRONG, 4.0, true)
		_arrow(canvas, ring[-2], ring[-1], STRONG, 4.0)


## The sun climbing high (an orange arrow up to it) over a stick on the ground: the stick's shadow
## along the ground is short ("shadow_short") or long ("shadow_long"), its round tip at the end.
static func _shadow(canvas: Control, r: Rect2, short: bool) -> void:
	var ground := r.end.y - 4.0
	canvas.draw_line(Vector2(r.position.x, ground), Vector2(r.end.x, ground), GROUND, 3.0)
	var foot := Vector2(r.position.x + r.size.x * 0.3, ground)
	var top := foot - Vector2(0.0, r.size.y * 0.42)
	var reach := r.size.x * (0.13 if short else 0.62)
	var tip := foot + Vector2(reach, 0.0)
	canvas.draw_line(foot, tip, SHADOW, 7.0, true)
	canvas.draw_circle(tip, 6.0, SHADOW)
	canvas.draw_line(foot, top, STICK, 5.0, true)
	canvas.draw_circle(top, 5.0, CAP)
	var sun := Vector2(foot.x - r.size.x * 0.1, r.position.y + 13.0)
	for k in 8:   # the sun's rays
		var a := TAU * k / 8.0
		var d := Vector2(cos(a), sin(a))
		canvas.draw_line(sun + d * 12.0, sun + d * 17.0, SUN, 3.0, true)
	canvas.draw_circle(sun, 9.0, SUN)
	var arrow := PackedVector2Array()   # a curve from low on the left up to the sun
	var from := Vector2(r.position.x + 6.0, ground - r.size.y * 0.3)
	for k in 9:
		var t := k / 8.0
		arrow.append(from.lerp(sun + Vector2(-16.0, 4.0), t) + Vector2(0.0, -sin(PI * t) * 6.0))
	canvas.draw_polyline(arrow, STRONG, 3.0, true)
	_arrow(canvas, arrow[-2], arrow[-1], STRONG, 3.0)


## Grey rock (left) and yellow sand (right), a little house on each: the one the choice says shakes
## big (orange wiggles either side of its house, the house leaning), the other only a little (pale).
static func _quake(canvas: Control, r: Rect2, sand: bool) -> void:
	var ground := r.end.y - r.size.y * 0.22
	for side in 2:
		var is_sand := side == 1
		var mid := r.position.x + r.size.x * (0.26 if side == 0 else 0.74)
		var w := r.size.x * 0.4
		var slab := Rect2(mid - w * 0.5, ground, w, r.size.y * 0.2)
		if is_sand:
			canvas.draw_rect(slab, Color("f3d88c"))
			canvas.draw_line(Vector2(slab.position.x + 6.0, ground + 6.0), Vector2(slab.end.x - 6.0, ground + 6.0), Color("d9ae4e"), 2.0, true)
		else:
			canvas.draw_rect(slab, STEEL)
			canvas.draw_rect(Rect2(slab.position + Vector2(w * 0.2, 4.0), Vector2(w * 0.2, 4.0)), Color("c3cad6"))
		var big := is_sand == sand
		var lean := 0.22 if big else 0.0
		var hw := w * 0.22
		var hh := r.size.y * 0.3
		var foot := Vector2(mid, ground)
		var up := Vector2(sin(lean), -cos(lean))
		var across := Vector2(cos(lean), sin(lean))
		var body := PackedVector2Array([foot - across * hw, foot + across * hw, foot + across * hw + up * hh, foot - across * hw + up * hh])
		canvas.draw_colored_polygon(body, Color("fbf4e2"))
		canvas.draw_polyline(PackedVector2Array([body[0], body[1], body[2], body[3], body[0]]), GROUND, 1.5, true)
		var roof := PackedVector2Array([body[3] - across * 4.0, body[2] + across * 4.0, foot + up * (hh + r.size.y * 0.17)])
		canvas.draw_colored_polygon(roof, Color("ff5a4f"))
		var color := STRONG if big else PALE
		var reach := w * (0.45 if big else 0.32)
		for s: float in [-1.0, 1.0]:   # the wiggles either side of the house
			var wig := PackedVector2Array()
			for k in 7:
				wig.append(Vector2(mid + s * reach + (3.5 if k % 2 == 0 else -3.5) * (1.6 if big else 0.8), ground - 4.0 - k * hh * 0.14))
			canvas.draw_polyline(wig, color, 3.0 if big else 2.0, true)


## The sun (middle) and an upright Earth on either side of its path: over the two Earths a snowflake
## and a flower, the seasons changing ("seasons_change", orange), or the same green sprout over both,
## nothing changing ("seasons_same").
static func _seasons(canvas: Control, r: Rect2, change: bool) -> void:
	var c := r.get_center() + Vector2(0.0, r.size.y * 0.16)
	var rx := r.size.x * 0.36
	var path := PackedVector2Array()
	for k in 41:
		var a := TAU * k / 40.0
		path.append(c + Vector2(cos(a) * rx, sin(a) * r.size.y * 0.13))
	canvas.draw_polyline(path, PALE, 2.0, true)
	for k in 8:
		var a := TAU * k / 8.0
		var d := Vector2(cos(a), sin(a))
		canvas.draw_line(c + d * 12.0, c + d * 17.0, SUN, 3.0, true)
	canvas.draw_circle(c, 10.0, SUN)
	var radius := minf(r.size.y * 0.17, 15.0)
	var mark_size := minf(r.size.y * 0.016, 1.8)
	for side: float in [-1.0, 1.0]:
		var earth := c + Vector2(side * rx, 0.0)
		canvas.draw_circle(earth, radius, WATER)
		canvas.draw_circle(earth + Vector2(-radius * 0.3, -radius * 0.25), radius * 0.42, LAND)
		canvas.draw_line(earth + Vector2(0.0, -radius - 4.0), earth + Vector2(0.0, radius + 4.0), GROUND, 2.0, true)
		canvas.draw_circle(earth + Vector2(0.0, -radius - 4.0), 2.5, Color("ff3b3b"))
		var mark := earth + Vector2(0.0, -radius - 6.0 - 10.0 * mark_size)
		if not change:
			_sprout(canvas, mark, Color("4fbf3b"), mark_size)
		elif side < 0.0:
			_snowflake(canvas, mark, STRONG, mark_size)
		else:
			_flower(canvas, mark, STRONG, mark_size)


## A snowflake (`k` times its base size): three crossing strokes with little ticks.
static func _snowflake(canvas: Control, at: Vector2, color: Color, k := 1.0) -> void:
	for n in 3:
		var d := Vector2.from_angle(PI * n / 3.0 + PI * 0.5) * 8.0 * k
		canvas.draw_line(at - d, at + d, color, 2.5 * k, true)
		for end: Vector2 in [d, -d]:
			var tick := end * 0.55
			var side := Vector2(-end.y, end.x).normalized() * 3.0 * k
			canvas.draw_line(at + tick, at + tick * 1.35 + side, color, 1.8 * k, true)
			canvas.draw_line(at + tick, at + tick * 1.35 - side, color, 1.8 * k, true)


## A flower (`k` times its base size): five round petals round a yellow heart.
static func _flower(canvas: Control, at: Vector2, color: Color, k := 1.0) -> void:
	for n in 5:
		canvas.draw_circle(at + Vector2.from_angle(TAU * n / 5.0 - PI * 0.5) * 5.0 * k, 4.0 * k, color)
	canvas.draw_circle(at, 3.0 * k, SUN)


## A sprout (`k` times its base size): a stem and two leaves.
static func _sprout(canvas: Control, at: Vector2, color: Color, k := 1.0) -> void:
	canvas.draw_line(at + Vector2(0.0, 7.0) * k, at + Vector2(0.0, -3.0) * k, color, 2.5 * k, true)
	for side: float in [-1.0, 1.0]:
		var leaf := PackedVector2Array()
		for n in 9:
			var t := float(n) / 8.0
			leaf.append(at + Vector2(side * 8.0 * t, -3.0 - 4.0 * sin(t * PI) - 2.0 * t) * k)
		for n in 9:
			var t := 1.0 - float(n) / 8.0
			leaf.append(at + Vector2(side * 8.0 * t, -3.0 + 2.0 * sin(t * PI) - 2.0 * t) * k)
		canvas.draw_colored_polygon(leaf, color)


## The sun over the sea (a wavy blue band at the bottom), warming it: wavy arrows of vapour rise from
## the sea into a cloud ("water_rises", orange, thick), or the water stays in the sea, its surface
## outlined orange, under an empty sky with only pale short wisps ("water_stays").
static func _water(canvas: Control, r: Rect2, rises: bool) -> void:
	var sea_top := r.end.y - r.size.y * 0.26
	var surface := PackedVector2Array()
	for k in 25:
		var x := lerpf(r.position.x, r.end.x, k / 24.0)
		surface.append(Vector2(x, sea_top + 2.5 * sin(k * 1.3)))
	var sea := surface.duplicate()
	sea.append(r.end)
	sea.append(Vector2(r.position.x, r.end.y))
	canvas.draw_colored_polygon(sea, WATER)
	canvas.draw_polyline(surface, PALE if rises else STRONG, 2.0 if rises else 4.0, true)
	var sun := Vector2(r.position.x + 16.0, r.position.y + 14.0)
	for k in 8:
		var a := TAU * k / 8.0
		var d := Vector2(cos(a), sin(a))
		canvas.draw_line(sun + d * 11.0, sun + d * 15.0, SUN, 3.0, true)
	canvas.draw_circle(sun, 8.0, SUN)
	var cloud := Vector2(r.position.x + r.size.x * 0.68, r.position.y + 14.0)
	if rises:
		for blob: Array in [[Vector2(-12, 2), 8.0], [Vector2(0, -3), 10.0], [Vector2(12, 2), 8.0], [Vector2(2, 5), 8.0]]:
			canvas.draw_circle(cloud + blob[0], blob[1], Color.WHITE)
		canvas.draw_arc(cloud + Vector2(0, -3), 10.0, PI, TAU, 12, PALE, 1.5, true)
	for i in 3:   # wisps of vapour from the sea
		var x := r.position.x + r.size.x * (0.5 + 0.17 * i)
		var top := cloud.y + 14.0 if rises else sea_top - r.size.y * 0.22
		var wisp := PackedVector2Array()
		for k in 9:
			var t := k / 8.0
			wisp.append(Vector2(x + 3.5 * sin(t * TAU * 1.5), lerpf(sea_top - 3.0, top, t)))
		canvas.draw_polyline(wisp, STRONG if rises else PALE, 3.0 if rises else 2.0, true)
		if rises:
			_arrow(canvas, wisp[-2], wisp[-1], STRONG, 3.0)

## A glass of iced water with drops on its outside; orange arrows show where the drops come from: in
## from the vapour dots in the air round it ("dew_from_air"), or out through the glass from the water
## inside ("dew_from_inside").
static func _dew(canvas: Control, r: Rect2, from_air: bool) -> void:
	_ground(canvas, r)
	var c := Vector2(r.get_center().x, r.end.y)
	var h := r.size.y * 0.8
	var bottom := r.size.y * 0.2
	var top := r.size.y * 0.25
	var glass := PackedVector2Array([c + Vector2(-bottom, -2.0), c + Vector2(bottom, -2.0), c + Vector2(top, -h), c + Vector2(-top, -h)])
	var water := PackedVector2Array([c + Vector2(-bottom + 3.0, -5.0), c + Vector2(bottom - 3.0, -5.0), c + Vector2(top - 4.0, -h * 0.7), c + Vector2(-top + 4.0, -h * 0.7)])
	canvas.draw_colored_polygon(water, WATER)
	for cube: Vector2 in [Vector2(-6.0, -h * 0.72), Vector2(6.0, -h * 0.68)]:
		canvas.draw_rect(Rect2(c + cube - Vector2(5.0, 5.0), Vector2(10.0, 10.0)), Color("e3f4ff"))
	canvas.draw_polyline(PackedVector2Array([glass[3], glass[0], glass[1], glass[2]]), GROUND, 2.0, true)
	# Drops on both sides of the glass.
	for k in 4:
		var y := -h * (0.25 + 0.15 * k)
		var w := lerpf(bottom, top, (-y) / h)
		for side: float in [-1.0, 1.0]:
			canvas.draw_circle(c + Vector2(side * (w + 3.0), y + (2.0 if side > 0.0 else -3.0)), 2.6, Color("4aa8f5"))
	if from_air:
		for side: float in [-1.0, 1.0]:
			for k in 2:
				var dot := c + Vector2(side * (top + 22.0 + 6.0 * k), -h * (0.45 + 0.3 * k))
				canvas.draw_arc(dot, 3.5, 0.0, TAU, 12, Color("8cc8f2"), 1.5, true)
				_arrow(canvas, dot + Vector2(-side * 5.0, 0.0), dot + Vector2(-side * 15.0, 1.0), STRONG, 2.5)
	else:
		for side: float in [-1.0, 1.0]:
			var from := c + Vector2(side * 4.0, -h * 0.4)
			_arrow(canvas, from, from + Vector2(side * (bottom + 14.0), -2.0), STRONG, 3.0)

## Two glasses on the ground with a drop of ink in each (#156): cold water on the left (a snowflake), hot
## water on the right (steam). In the choice's glass the ink has spread all through it (thick orange
## outline); in the other it is still a small cloud under the top (pale outline).
static func _ink_glasses(canvas: Control, r: Rect2, hot_first: bool) -> void:
	_ground(canvas, r)
	var h := r.size.y * 0.72
	var bottom := minf(r.size.x * 0.11, h * 0.36)
	var top := bottom * 1.25
	for i in 2:
		var hot := i == 1
		var chosen := hot == hot_first
		var c := Vector2(r.position.x + r.size.x * (0.3 if i == 0 else 0.7), r.end.y - 2.0)
		var glass := PackedVector2Array([c + Vector2(-bottom, 0.0), c + Vector2(bottom, 0.0), c + Vector2(top, -h), c + Vector2(-top, -h)])
		var level := -h * 0.82
		var w := lerpf(bottom, top, 0.82)
		var water := PackedVector2Array([c + Vector2(-bottom + 2.0, -2.0), c + Vector2(bottom - 2.0, -2.0), c + Vector2(w - 2.0, level), c + Vector2(-w + 2.0, level)])
		canvas.draw_colored_polygon(water, INK if chosen else WATER)
		if not chosen:
			canvas.draw_circle(c + Vector2(0.0, level + h * 0.14), h * 0.11, INK)
		var outline := PackedVector2Array([glass[3], glass[0], glass[1], glass[2]])
		canvas.draw_polyline(outline, STRONG if chosen else PALE, 4.0 if chosen else 2.0, true)
		var mark := c + Vector2(0.0, -h - 10.0)
		if hot:
			for k in 3:
				var at := mark + Vector2((k - 1) * top * 0.6, 6.0)
				var wisp := PackedVector2Array()
				for j in 7:
					var u := j / 6.0
					wisp.append(at + Vector2(2.5 * sin(u * TAU), -u * 12.0))
				canvas.draw_polyline(wisp, Color("c4402a"), 2.0, true)
		else:
			_snowflake(canvas, mark, Color("7fb0e0"), 0.8)


## One glass of water (#157): the salt gone (clear water, a question mark in it: drawn, not a letter)
## or still in it (faint white specks all through the water).
static func _salt_glass(canvas: Control, r: Rect2, stays: bool) -> void:
	_ground(canvas, r)
	var h := r.size.y * 0.7
	var bottom := minf(r.size.x * 0.2, h * 0.4)
	var top := bottom * 1.25
	var c := Vector2(r.get_center().x, r.end.y - 2.0)
	var level := -h * 0.8
	var w := lerpf(bottom, top, 0.8)
	var water := PackedVector2Array([c + Vector2(-bottom + 2.0, -2.0), c + Vector2(bottom - 2.0, -2.0), c + Vector2(w - 2.0, level), c + Vector2(-w + 2.0, level)])
	canvas.draw_colored_polygon(water, WATER)
	if stays:
		for k in 14:
			var u := fposmod(k * 0.618034, 1.0)
			var v := fposmod(k * 0.414214 + 0.2, 1.0)
			var y := lerpf(-4.0, level + 4.0, v)
			var half := lerpf(bottom, w, v / 1.0) - 7.0
			canvas.draw_circle(c + Vector2(lerpf(-half, half, u), y), 2.6, Color(1.0, 1.0, 1.0, 0.9))
	else:
		# A question mark in the empty water: a hook and a dot.
		var q := c + Vector2(0.0, level * 0.3)
		var hook := PackedVector2Array()
		for j in 9:
			var a := lerpf(PI * 1.1, PI * 2.45, j / 8.0)
			hook.append(q + Vector2(cos(a), sin(a)) * 7.0 + Vector2(0.0, -14.0))
		hook.append(q + Vector2(0.0, -3.0))
		canvas.draw_polyline(hook, STRONG, 3.0, true)
		canvas.draw_circle(q + Vector2(0.0, 3.0), 2.0, STRONG)
	var glass := PackedVector2Array([c + Vector2(-top, -h), c + Vector2(-bottom, 0.0), c + Vector2(bottom, 0.0), c + Vector2(top, -h)])
	canvas.draw_polyline(glass, STRONG, 3.0, true)   # (the same on both cards: no hint of the answer)


## A bowl of dough by the brick oven or in the fridge (#159). The same bowl, the same dough (a fresh
## lump, neither risen nor flat) at the same place and size on both cards: only the place differs, so
## the cards give no hint of the answer (as #157's glasses). The 2026-11-17 user pick: hide the answer
## (the mockup drew a risen bowl by the oven and a flat one in the fridge).
const DOUGH_QUESTION_RISE := 1.3


static func _dough_place(canvas: Control, r: Rect2, warm: bool) -> void:
	_ground(canvas, r)
	var foot := Vector2(r.get_center().x + r.size.x * 0.12, r.end.y - 2.0)
	var half := minf(r.size.x * 0.22, r.size.y * 0.42)
	var back := Rect2(r.position.x + r.size.x * 0.08, r.position.y + r.size.y * 0.08, r.size.x * 0.3, r.size.y * 0.88)
	if warm:
		# The brick oven's dome with its dark mouth and a little fire.
		var dome := PackedVector2Array()
		for j in 17:
			var a := PI + PI * j / 16.0
			dome.append(Vector2(back.get_center().x + cos(a) * back.size.x * 0.5, back.end.y + sin(a) * back.size.y * 0.8))
		canvas.draw_colored_polygon(dome, Color("c8643c"))
		canvas.draw_polyline(dome, PALE, 2.0, true)
		var mouth := back.get_center() + Vector2(0.0, back.size.y * 0.3)
		canvas.draw_circle(mouth, back.size.x * 0.2, Color("3a1a10"))
		canvas.draw_colored_polygon(PackedVector2Array([mouth + Vector2(-6, 6), mouth + Vector2(6, 6), mouth + Vector2(0, -8)]), Color("ff8a1a"))
	else:
		# The fridge: a white box with a line and a handle, a snowflake on it.
		canvas.draw_rect(back, Color("f2f6fa"))
		canvas.draw_rect(back, PALE, false, 2.0)
		canvas.draw_line(Vector2(back.position.x, back.position.y + back.size.y * 0.33), Vector2(back.end.x, back.position.y + back.size.y * 0.33), PALE, 2.0)
		canvas.draw_line(Vector2(back.end.x - 6.0, back.position.y + back.size.y * 0.45), Vector2(back.end.x - 6.0, back.position.y + back.size.y * 0.65), PALE, 3.0)
		_snowflake(canvas, back.get_center() + Vector2(0.0, -back.size.y * 0.15), Color("7fb0e0"), 1.0)
	PickPictures.dough_bowl(canvas, foot, half, DOUGH_QUESTION_RISE, false)   # (the same on both cards)


## A sunny coast as the 바닷바람 lab draws it (#93): the land on the left with a little house, the sea
## on the right with waves, the sun over the land, and a big orange wind arrow low over the shore,
## from the sea to the land ("breeze_from_sea") or from the land to the sea ("breeze_from_land").
static func _breeze(canvas: Control, r: Rect2, from_sea: bool) -> void:
	var shore := r.position.x + r.size.x * 0.5
	var top := r.end.y - r.size.y * 0.24
	canvas.draw_rect(Rect2(r.position.x, top, shore - r.position.x, r.end.y - top), Color("f3d88c"))
	canvas.draw_rect(Rect2(r.position.x, top, shore - r.position.x, 4.0), LAND)
	canvas.draw_rect(Rect2(shore, top + 5.0, r.end.x - shore, r.end.y - top - 5.0), WATER)
	for k in 3:
		var w := Vector2(shore + 12.0 + k * 20.0, top + 13.0 + (k % 2) * 5.0)
		canvas.draw_arc(w, 5.0, PI * 1.1, PI * 1.9, 8, Color.WHITE, 2.0, true)
	var house := Vector2(r.position.x + r.size.x * 0.2, top)
	canvas.draw_rect(Rect2(house.x - 9.0, house.y - 13.0, 18.0, 13.0), Color("fff1d2"))
	canvas.draw_colored_polygon(PackedVector2Array([house + Vector2(-12.0, -12.0), house + Vector2(0.0, -23.0), house + Vector2(12.0, -12.0)]), Color("e85a3c"))
	_ground(canvas, r)
	var sun := Vector2(r.position.x + r.size.x * 0.24, r.position.y + 14.0)
	for k in 8:
		var d := Vector2.from_angle(TAU * k / 8.0)
		canvas.draw_line(sun + d * 13.0, sun + d * 18.0, SUN, 3.0, true)
	canvas.draw_circle(sun, 10.0, SUN)
	var y := top - r.size.y * 0.24
	var sea_end := Vector2(r.end.x - 12.0, y)
	var land_end := Vector2(r.position.x + r.size.x * 0.34, y)
	if from_sea:
		_arrow(canvas, sea_end, land_end, STRONG, 6.0)
	else:
		_arrow(canvas, land_end, sea_end, STRONG, 6.0)

## A small cloud over a cold sea (an ice floe on it), an arrow to what it becomes: a big dark rain
## cloud with rain ("cloud_grows"), or the same small cloud ("cloud_stays"); the choice's arrow orange.
static func _cold_cloud(canvas: Control, r: Rect2, grows: bool) -> void:
	var top := r.position.y + r.size.y * 0.74
	canvas.draw_rect(Rect2(Vector2(r.position.x, top), Vector2(r.size.x, r.end.y - top)), TyphoonProps.COLD_SEA)
	canvas.draw_line(Vector2(r.position.x, top), Vector2(r.end.x, top), TyphoonProps.COLD_SEA_TOP, 2.0)
	for x: float in [0.3, 0.8]:
		var floe := Vector2(r.position.x + r.size.x * x, top + (r.end.y - top) * 0.5)
		canvas.draw_set_transform(floe, 0.0, Vector2(1.0, 0.35))
		canvas.draw_circle(Vector2.ZERO, r.size.y * 0.13, Color.WHITE)
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var y := r.position.y + r.size.y * 0.36
	var left := Vector2(r.position.x + r.size.x * 0.2, y)
	var right := Vector2(r.position.x + r.size.x * 0.76, y)
	_puff(canvas, left, r.size.y * 0.13, Color.WHITE, PALE)
	_arrow(canvas, left + Vector2(r.size.y * 0.3, 0.0), right - Vector2(r.size.y * (0.38 if grows else 0.26), 0.0), STRONG, 4.0)
	if grows:
		for k in 5:
			var x := right.x + (k - 2) * r.size.y * 0.1
			canvas.draw_line(Vector2(x, y + r.size.y * 0.2), Vector2(x - 3.0, y + r.size.y * 0.34), WATER, 2.5, true)
		_puff(canvas, right, r.size.y * 0.24, Color("97a3b8"), Color("5d6a86"))
	else:
		_puff(canvas, right, r.size.y * 0.13, Color.WHITE, PALE)


## A cloud of three round puffs centred at `at` (`radius`: the middle puff's), outlined.
static func _puff(canvas: Control, at: Vector2, radius: float, fill: Color, line: Color) -> void:
	var balls := [[Vector2(-0.8, 0.25), 0.7], [Vector2(0.8, 0.25), 0.7], [Vector2(0.0, 0.0), 1.0]]
	for ball: Array in balls:
		canvas.draw_circle(at + (ball[0] as Vector2) * radius, float(ball[1]) * radius + 1.5, line)
	for ball: Array in balls:
		canvas.draw_circle(at + (ball[0] as Vector2) * radius, float(ball[1]) * radius, fill)

## A steep slope (left) and a flat land (right), water running over each (a blue line with its arrow)
## into a V cut in the land: the choice's land is orange with a deep cut, the other pale with a
## shallow one ("cut_steep": the steep land cuts deep; "cut_flat": the flat land does).
static func _cuts(canvas: Control, r: Rect2, steep_wins: bool) -> void:
	_ground(canvas, r)
	var half := r.size.x * 0.5
	var lands := [[0.0, true], [half, false]]
	for land: Array in lands:
		var x0: float = r.position.x + float(land[0]) + 4.0
		var steep: bool = land[1]
		var wins := steep == steep_wins
		var color := STRONG if wins else PALE
		var top := Vector2(x0, r.end.y - r.size.y * (0.8 if steep else 0.24))
		var end := Vector2(x0 + half - 12.0, r.end.y - (2.0 if steep else r.size.y * 0.24))
		var body := PackedVector2Array([top, end, Vector2(end.x, r.end.y), Vector2(x0, r.end.y)])
		canvas.draw_colored_polygon(body, Color(color, 0.4))
		var d := (end - top).normalized()
		var inward := Vector2(-d.y, d.x)
		var mid := top.lerp(end, 0.55)
		var wide := 9.0 if wins else 6.0
		var deep := r.size.y * (0.2 if wins else 0.05)
		var notch := PackedVector2Array([mid - d * wide, mid + inward * deep, mid + d * wide])
		canvas.draw_colored_polygon(notch, GROUND)
		canvas.draw_polyline(PackedVector2Array([top, mid - d * wide, mid + inward * deep, mid + d * wide, end]), color, 3.0 if wins else 2.0, true)
		var water := PackedVector2Array([top - inward * 4.0, mid - d * wide - inward * 3.0, mid + inward * (deep - 3.0), mid + d * wide - inward * 3.0, end - inward * 4.0])
		canvas.draw_polyline(water, WATER.darkened(0.15), 3.0, true)
		_arrow(canvas, end - inward * 4.0 - d * 14.0, end - inward * 4.0 + d * 2.0, WATER.darkened(0.15), 3.0)

## A cut through three layers (gravel at the bottom, sand, mud on top: the tank's colours) in the
## middle of the card, the layer the choice names ringed in orange with an orange arrow pointing at it
## from the right ("strata_bottom": the bottom one, "strata_top": the top one).
static func _strata(canvas: Control, r: Rect2, bottom: bool) -> void:
	var w := minf(r.size.x * 0.5, r.size.y * 1.3)
	var h := r.size.y * 0.24
	var x0 := r.get_center().x - w * 0.5 - r.size.x * 0.06
	var y0 := r.get_center().y + h * 1.5
	var stripes := ["gravel", "sand", "mud"]
	for i in 3:
		var colors: Array = StrataProps.COLORS[stripes[i]]
		var band := Rect2(x0, y0 - h * (i + 1), w, h)
		canvas.draw_rect(band, colors[0])
		canvas.draw_rect(Rect2(band.position, Vector2(w, h * 0.18)), colors[1])
		for k in 7:
			var p := band.position + Vector2(w * fposmod((k + 0.5) * 0.618 + i * 0.3, 1.0), h * (0.35 + 0.45 * fposmod(k * 0.414 + i * 0.2, 1.0)))
			canvas.draw_circle(p, h * (0.12 if i == 0 else 0.05), StrataProps.PEBBLES[k % 3] if i == 0 else colors[0].darkened(0.25))
	var pick := Rect2(x0, y0 - h * (1 if bottom else 3), w, h).grow(2.0)
	var ring := PackedVector2Array([pick.position, Vector2(pick.end.x, pick.position.y), pick.end, Vector2(pick.position.x, pick.end.y), pick.position])
	canvas.draw_polyline(ring, STRONG, 4.0, true)
	var tip := Vector2(pick.end.x + 4.0, pick.get_center().y)
	_arrow(canvas, tip + Vector2(r.size.x * 0.18, 0.0), tip, STRONG, 4.0)

## Two mountains of lava side by side on the ground, a tall steep one and a low wide one: the one the
## choice says in orange (lava running down it, a glowing top), the other pale (#98).
static func _mountains(canvas: Control, r: Rect2, tall: bool) -> void:
	_ground(canvas, r)
	var ground := r.end.y - 1.5
	var shapes := [[r.position.x + r.size.x * 0.27, r.size.x * 0.17, r.size.y * 0.78],
		[r.position.x + r.size.x * 0.7, r.size.x * 0.27, r.size.y * 0.3]]
	for i in 2:
		var mine := (i == 0) == tall
		var x: float = shapes[i][0]
		var half: float = shapes[i][1]
		var height: float = shapes[i][2]
		var peak := PackedVector2Array([Vector2(x - half, ground), Vector2(x - half * 0.18, ground - height),
			Vector2(x + half * 0.18, ground - height), Vector2(x + half, ground)])
		canvas.draw_colored_polygon(peak, LAVA_HILL if mine else PALE)
		if mine:
			# The glowing top and two lava streams down its sides.
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(x - half * 0.32, ground - height * 0.8),
				Vector2(x - half * 0.18, ground - height), Vector2(x + half * 0.18, ground - height),
				Vector2(x + half * 0.32, ground - height * 0.8)]), SUN)
			canvas.draw_line(Vector2(x - half * 0.1, ground - height), Vector2(x - half * 0.55, ground - height * 0.3), STRONG, 3.0, true)
			canvas.draw_line(Vector2(x + half * 0.12, ground - height), Vector2(x + half * 0.5, ground - height * 0.4), STRONG, 3.0, true)
		else:
			canvas.draw_polyline(peak, GROUND, 1.5, true)
