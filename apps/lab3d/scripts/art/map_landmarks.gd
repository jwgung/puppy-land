## The island map's spot landmarks (2026-10-27 user decision "지도 전체 손보기"): one small,
## chunky model per lab, readable from the map camera (about 1-2 m), so a child sees what is done
## there before reading its name. Built into the caller's builder (MapIsland merges all of an island's
## landmarks into one mesh); the shapes echo each lab's own props and colours (experiments/*/..._props.gd).
## Visual only: the labs' physics never sees these.
class_name MapLandmarks
extends RefCounted

## Radius of the round stage (MapIsland builds it) each landmark stands on; 0 = no stage (the
## buoyancy dock reaches into the pond instead).
const STAGE := {
	"free-fall": 0.8, "projectile": 0.95, "collision": 1.15, "incline-friction": 1.05,
	"friction": 1.15, "spring": 0.8, "rotation": 1.1, "pulley": 0.95, "constraints": 0.95,
	"buoyancy": 0.0, "orbit": 0.85,
}
const DEFAULT_STAGE := 0.9


static func stage_radius(id: String) -> float:
	return STAGE.get(id, DEFAULT_STAGE)


## Adds the landmark of lab `id` at `xf` (origin = the stage top; for the drum, the pond's water
## with its dock along +x) and returns its height above xf (where the name label goes). Unknown ids get a ball on a post.
static func add(b: ArtMeshBuilder, id: String, xf: Transform3D) -> float:
	b.ao_min = 0.8
	b.ao_height = 0.3
	match id:
		"free-fall":
			return _free_fall(b, xf)
		"projectile":
			return _projectile(b, xf)
		"collision":
			return _collision(b, xf)
		"incline-friction":
			return _incline(b, xf)
		"friction":
			return _friction(b, xf)
		"spring":
			return _spring(b, xf)
		"rotation":
			return _seesaw(b, xf)
		"pulley":
			return _pulley(b, xf)
		"constraints":
			return _pendulum(b, xf)
		"buoyancy":
			return _dock(b, xf)
		"orbit":
			return _star(b, xf)
		"day-night":
			return _globe(b, xf)
		"shadow-clock":
			return _shadow_stick(b, xf)
		"seasons":
			return _orrery(b, xf)
		"water-cycle":
			return _rain_pond(b, xf)
		"dew-cloud":
			return _dew_cup(b, xf)
		"sea-breeze":
			return _pinwheel(b, xf)
		"typhoon":
			return _typhoon(b, xf)
		"river":
			return _river_hill(b, xf)
		"strata":
			return _strata_cliff(b, xf)
		"earthquake":
			return _shake_house(b, xf)
		"volcano":
			return _lava_model(b, xf)
		"diffusion":
			return _diffusion(b, xf)
		"dissolving":
			return _dissolving(b, xf)
		"melt-cook":
			return _melt_cook(b, xf)
		"dough":
			return _dough(b, xf)
		"clean-water":
			return _clean_water(b, xf)
		"soap":
			return _soap(b, xf)
		"cabbage":
			return _cabbage(b, xf)
		"tooth":
			return _tooth(b, xf)
		"bubble":
			return _bubble(b, xf)
		"fire":
			return _fire(b, xf)
		"rust":
			return _rust(b, xf)
		"flame":
			return _flame(b, xf)
	_rod(b, xf, Vector3.ZERO, Vector3(0.0, 1.0, 0.0), 0.08, ArtPalette.BLUE)
	_ball(b, xf, Vector3(0.0, 1.15, 0.0), 0.2, ArtPalette.WHITE)
	return 1.35


## A drop tower: a striped blue tower, a white ledge at the top and the red ball waiting on it.
static func _free_fall(b: ArtMeshBuilder, xf: Transform3D) -> float:
	_box(b, xf, Vector3(0.0, 1.0, 0.0), Vector3(0.42, 2.0, 0.42), ArtPalette.BLUE, ArtPalette.BLUE)
	for y in [0.55, 1.25]:
		_box(b, xf, Vector3(0.0, y, 0.0), Vector3(0.46, 0.14, 0.46), ArtPalette.WHITE)
	_box(b, xf, Vector3(0.18, 2.05, 0.0), Vector3(0.85, 0.1, 0.5), ArtPalette.ROCK, ArtPalette.WHITE)
	_ball(b, xf, Vector3(0.38, 2.32, 0.0), 0.22, ArtPalette.RED)
	return 2.55


## A slingshot with its ball and, ahead of it, a red and white target.
static func _projectile(b: ArtMeshBuilder, xf: Transform3D) -> float:
	var base := Vector3(-0.45, 0.0, 0.1)
	var fork := base + Vector3(0.0, 0.5, 0.0)
	_rod(b, xf, base, fork, 0.07, ArtPalette.TRUNK)
	var left := fork + Vector3(-0.05, 0.38, -0.2)
	var right := fork + Vector3(-0.05, 0.38, 0.2)
	_rod(b, xf, fork, left, 0.055, ArtPalette.TRUNK)
	_rod(b, xf, fork, right, 0.055, ArtPalette.TRUNK)
	var pouch := fork + Vector3(-0.28, 0.3, 0.0)
	_rod(b, xf, left, pouch, 0.025, ArtPalette.RED)
	_rod(b, xf, right, pouch, 0.025, ArtPalette.RED)
	_ball(b, xf, pouch, 0.15, ArtPalette.ORANGE)
	# The target faces the slingshot and leans back to the sky (the map looks down on it).
	var at := Vector3(0.5, 0.0, -0.1)
	_rod(b, xf, at, at + Vector3(0.05, 0.65, 0.0), 0.05, ArtPalette.TRUNK)
	var face := Basis(Vector3.BACK, deg_to_rad(40.0))   # its axis (local y) towards -x, mostly up
	var center := at + Vector3(0.0, 0.8, 0.0)
	var rings := [[0.42, ArtPalette.RED], [0.29, ArtPalette.WHITE], [0.15, ArtPalette.RED]]
	for i in rings.size():
		var offset := face * Vector3(0.0, 0.03 * i, 0.0)
		b.add_cylinder(xf * Transform3D(face, center + offset), rings[i][0], rings[i][0], 0.05, 14, rings[i][1])
	return 1.3


## A collision track with two balls rolling at each other.
static func _collision(b: ArtMeshBuilder, xf: Transform3D) -> float:
	_box(b, xf, Vector3(0.0, 0.06, 0.0), Vector3(2.0, 0.12, 0.42), ArtPalette.BLUE_DARK, ArtPalette.WHITE)
	for z in [-0.17, 0.17]:
		_box(b, xf, Vector3(0.0, 0.15, z), Vector3(2.0, 0.06, 0.06), ArtPalette.BLUE)
	_ball(b, xf, Vector3(-0.5, 0.34, 0.0), 0.22, ArtPalette.ORANGE)
	_ball(b, xf, Vector3(0.42, 0.34, 0.0), 0.22, ArtPalette.PURPLE)
	_ball(b, xf, Vector3(-0.03, 0.42, 0.0), 0.07, ArtPalette.YELLOW)   # a little spark where they meet
	return 0.7


## A yellow ramp with a crate on its slope.
static func _incline(b: ArtMeshBuilder, xf: Transform3D) -> float:
	var half := Vector2(0.85, 0.36)
	var top := 0.8
	var a := atan2(top, 2.0 * half.x)
	_wedge(b, xf, half, top, ArtPalette.YELLOW, ArtPalette.YELLOW_TOP)
	var normal := Vector3(-sin(a), cos(a), 0.0)
	var center := Vector3(0.0, top * 0.5, 0.0) + normal * 0.2
	b.add_rounded_box(xf * Transform3D(Basis(Vector3.BACK, a), center), Vector3(0.38, 0.38, 0.38), 0.0, 0, ArtPalette.CRATE, ArtPalette.CRATE_TOP)
	return 1.0


## A crate on a floor strip with a red arrow pushing it.
static func _friction(b: ArtMeshBuilder, xf: Transform3D) -> float:
	_box(b, xf, Vector3(0.0, 0.04, 0.0), Vector3(2.0, 0.08, 0.6), ArtPalette.BLUE, ArtPalette.WHITE)
	_box(b, xf, Vector3(0.1, 0.33, 0.0), Vector3(0.5, 0.5, 0.5), ArtPalette.CRATE, ArtPalette.CRATE_TOP)
	_box(b, xf, Vector3(0.1, 0.585, 0.0), Vector3(0.12, 0.02, 0.52), ArtPalette.TAPE)
	_rod(b, xf, Vector3(-0.85, 0.33, 0.0), Vector3(-0.32, 0.33, 0.0), 0.06, ArtPalette.RED)
	var tip := Basis(Vector3.BACK, -PI * 0.5)   # cone axis (y) along +x
	b.add_cylinder(xf * Transform3D(tip, Vector3(-0.36, 0.33, 0.0)), 0.15, 0.0, 0.2, 6, ArtPalette.RED)
	return 0.75


## A coiled spring on a base with a purple block on top.
static func _spring(b: ArtMeshBuilder, xf: Transform3D) -> float:
	_box(b, xf, Vector3(0.0, 0.06, 0.0), Vector3(0.75, 0.12, 0.75), ArtPalette.BLUE_DARK, ArtPalette.BLUE)
	var turns := 4
	var steps := 7
	var bottom := 0.14
	var height := 0.8
	var radius := 0.24
	var last := Vector3(radius, bottom, 0.0)
	for k in range(1, turns * steps + 1):
		var t := float(k) / (turns * steps)
		var angle := TAU * turns * t
		var p := Vector3(radius * cos(angle), bottom + height * t, radius * sin(angle))
		_rod(b, xf, last, p, 0.04, ArtPalette.WHITE, 4)
		last = p
	_box(b, xf, Vector3(0.0, bottom + height + 0.13, 0.0), Vector3(0.58, 0.26, 0.58), ArtPalette.PURPLE, ArtPalette.PURPLE_TOP)
	return 1.25


## A seesaw: a yellow pivot, a tilted red plank and a block on its low end.
static func _seesaw(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf * Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3.ZERO), 0.32, 0.05, 0.45, 4, ArtPalette.YELLOW)
	var tilt := Basis(Vector3.BACK, deg_to_rad(-12.0))
	var plank := Vector3(0.0, 0.5, 0.0)
	b.add_rounded_box(xf * Transform3D(tilt, plank), Vector3(2.0, 0.1, 0.4), 0.0, 0, ArtPalette.RED, ArtPalette.RED_TOP)
	var low := plank + tilt * Vector3(0.74, 0.2, 0.0)
	b.add_rounded_box(xf * Transform3D(tilt, low), Vector3(0.32, 0.3, 0.32), 0.0, 0, ArtPalette.BLUE, ArtPalette.BLUE)
	var high := plank + tilt * Vector3(-0.78, 0.12, 0.0)
	b.add_rounded_box(xf * Transform3D(tilt, high), Vector3(0.2, 0.14, 0.2), 0.0, 0, ArtPalette.YELLOW, ArtPalette.YELLOW_TOP)
	return 1.0


## A pulley frame: two posts and a beam, the white wheel, its rope and the red load.
static func _pulley(b: ArtMeshBuilder, xf: Transform3D) -> float:
	for x in [-0.55, 0.55]:
		_box(b, xf, Vector3(x, 0.8, 0.0), Vector3(0.14, 1.6, 0.14), ArtPalette.BLUE_DARK)
	_box(b, xf, Vector3(0.0, 1.62, 0.0), Vector3(1.32, 0.13, 0.18), ArtPalette.BLUE_DARK, ArtPalette.BLUE)
	_rod(b, xf, Vector3(0.0, 1.56, 0.0), Vector3(0.0, 1.4, 0.0), 0.03, ArtPalette.INK)
	var wheel := Basis(Vector3.RIGHT, PI * 0.5)   # axis along z
	b.add_cylinder(xf * Transform3D(wheel, Vector3(0.0, 1.34, -0.06)), 0.2, 0.2, 0.12, 12, ArtPalette.WHITE)
	b.add_cylinder(xf * Transform3D(wheel, Vector3(0.0, 1.34, -0.08)), 0.07, 0.07, 0.16, 6, ArtPalette.RED)
	_rod(b, xf, Vector3(0.2, 1.34, 0.0), Vector3(0.2, 0.62, 0.0), 0.025, ArtPalette.INK)
	_box(b, xf, Vector3(0.2, 0.45, 0.0), Vector3(0.34, 0.34, 0.34), ArtPalette.RED, ArtPalette.RED_TOP)
	_rod(b, xf, Vector3(-0.2, 1.34, 0.0), Vector3(-0.2, 0.9, 0.0), 0.025, ArtPalette.INK)
	_ball(b, xf, Vector3(-0.2, 0.86, 0.0), 0.08, ArtPalette.YELLOW)
	return 1.75


## A pendulum: a post with an arm and a yellow bob swung out on its rod.
static func _pendulum(b: ArtMeshBuilder, xf: Transform3D) -> float:
	_box(b, xf, Vector3(0.0, 0.05, 0.0), Vector3(0.6, 0.1, 0.5), ArtPalette.BLUE_DARK, ArtPalette.BLUE)
	_box(b, xf, Vector3(-0.15, 0.85, 0.0), Vector3(0.14, 1.6, 0.14), ArtPalette.BLUE_DARK)
	_box(b, xf, Vector3(0.15, 1.6, 0.0), Vector3(0.75, 0.12, 0.14), ArtPalette.BLUE_DARK, ArtPalette.BLUE)
	var pivot := Vector3(0.42, 1.54, 0.0)
	var bob := pivot + Vector3(sin(deg_to_rad(28.0)), -cos(deg_to_rad(28.0)), 0.0) * 0.95
	_rod(b, xf, pivot, bob, 0.025, ArtPalette.INK)
	_ball(b, xf, bob, 0.22, ArtPalette.YELLOW)
	return 1.75


## A red and white drum floating in the pond (origin = the water) with a ripple ring, and a
## little dock from it to the shore (+x).
static func _dock(b: ArtMeshBuilder, xf: Transform3D) -> float:
	_box(b, xf, Vector3(1.05, 0.08, 0.0), Vector3(1.5, 0.08, 0.7), ArtPalette.CRATE, ArtPalette.CRATE_TOP)
	for x in [0.6, 1.1, 1.6]:
		_box(b, xf, Vector3(x, 0.125, 0.0), Vector3(0.05, 0.01, 0.7), ArtPalette.TAPE)
	for x in [0.4, 1.7]:
		for z in [-0.29, 0.29]:
			_rod(b, xf, Vector3(x, -0.2, z), Vector3(x, 0.16, z), 0.05, ArtPalette.TRUNK)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, 0.005, 0.0)), 0.55, 0.55, 0.02, 16, ArtPalette.WATER_TOP)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, -0.15, 0.0)), 0.32, 0.32, 0.6, 12, ArtPalette.RED, true, ArtPalette.RED_TOP)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, 0.08, 0.0)), 0.33, 0.33, 0.13, 12, ArtPalette.WHITE, false)
	return 0.5


## The lookout's tower with a star on top and a planet going round it.
static func _star(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf, 0.52, 0.42, 1.4, 8, ArtPalette.ROCK, true, ArtPalette.WHITE)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, 1.4, 0.0)), 0.6, 0.6, 0.12, 8, ArtPalette.WHITE)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		_box(b, xf, Vector3(0.52 * cos(a), 1.59, 0.52 * sin(a)), Vector3(0.15, 0.15, 0.15), ArtPalette.WHITE)
	var sun := Vector3(0.0, 2.1, 0.0)
	_ball(b, xf, sun, 0.36, ArtPalette.YELLOW)
	for i in 6:   # star points around the ball, in the plane that faces the map camera
		var a := TAU * i / 6.0
		var dir := Vector3(cos(a), sin(a) * 0.8, sin(a) * 0.6).normalized()
		b.add_cylinder(xf * Transform3D(_along(dir), sun + dir * 0.26), 0.13, 0.0, 0.3, 4, ArtPalette.YELLOW)
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(20.0))
	var ring := 0.72
	var last := sun + tilt * Vector3(ring, 0.0, 0.0)
	for k in range(1, 19):
		var a := TAU * k / 18.0
		var p := sun + tilt * Vector3(ring * cos(a), 0.0, ring * sin(a))
		_rod(b, xf, last, p, 0.02, ArtPalette.WHITE, 4)
		last = p
	_ball(b, xf, sun + tilt * Vector3(ring * cos(2.2), 0.0, ring * sin(2.2)), 0.14, ArtPalette.BLUE)
	return 2.55


# --- the island's features (#72: the hutton island; MapIsland and LabWorld place them) ------------

## The volcano's cone profile [share of the radius, share of the height] from the foot (sunk under
## the ground) to the crater's rim, then down inside the crater.
const VOLCANO_RINGS := [[1.0, 0.0], [0.8, 0.3], [0.58, 0.6], [0.38, 0.88], [0.28, 1.0], [0.19, 0.84]]
const VOLCANO_SIDES := 14
const VOLCANO_JITTER := 0.07         # share of the radius the slope vertices move (facets)
## The thin smoke over the crater: puffs [x, y over the rim, z, radius] in shares of the radius.
const SMOKE_PUFFS := [[0.05, 0.3, 0.0, 0.13], [0.12, 0.62, -0.06, 0.1], [0.24, 0.9, -0.12, 0.075]]
## The sundial's height (its dial's top; where the story's pieces gather, MapIsland.home_lookout).
const SUNDIAL_HEIGHT := 0.9


## An asleep volcano at `xf` (origin = the ground at its middle): a faceted cone `radius` m round and
## `height` m high whose foot ring sits `sink` m under the origin (into the ground round it), brown
## slopes darker towards the rim, a dark crater and a thin wisp of smoke.
static func volcano(b: ArtMeshBuilder, xf: Transform3D, radius: float, height: float, sink: float) -> void:
	var rings: Array = []
	for k in VOLCANO_RINGS.size():
		var row: Array = []
		for i in VOLCANO_SIDES:
			var j := 0.0 if k == 0 or k >= VOLCANO_RINGS.size() - 2 else 1.0
			var theta := TAU * (i + 0.5 * j * MapIsland._hash(i, k, 11)) / VOLCANO_SIDES
			var r: float = radius * float(VOLCANO_RINGS[k][0]) * (1.0 + j * VOLCANO_JITTER * MapIsland._hash(i, k, 12))
			var y: float = -sink if k == 0 else height * float(VOLCANO_RINGS[k][1]) * (1.0 + j * 0.05 * MapIsland._hash(i, k, 13))
			row.append(xf * Vector3(r * cos(theta), y, r * sin(theta)))
		rings.append(row)
	var top := xf * Vector3(0.0, height, 0.0)
	var up := xf.basis * Vector3.UP
	for k in rings.size() - 1:
		var inside := k == rings.size() - 2   # the rim down into the crater
		var color: Color = ArtPalette.CRATER if inside else (ArtPalette.VOLCANO if k < 2 else ArtPalette.VOLCANO_TOP)
		for i in VOLCANO_SIDES:
			var n := (i + 1) % VOLCANO_SIDES
			var q: Array = [rings[k][i], rings[k][n], rings[k + 1][n], rings[k + 1][i]]
			var mid: Vector3 = (q[0] + q[1] + q[2] + q[3]) * 0.25
			var out: Vector3 = mid - top
			out.y = 0.0
			var facing: Vector3 = (up - out.normalized() * 0.3) if inside else (out.normalized() + up * 0.6)
			var c := color.lightened(0.04 * (MapIsland._hash(i, k, 14) * 0.5 + 0.5))
			b.add_triangle([q[0], q[1], q[2]], [c, c, c], facing)
			b.add_triangle([q[0], q[2], q[3]], [c, c, c], facing)
	var floor_y := height * 0.78
	var centre := xf * Vector3(0.0, floor_y, 0.0)
	var last: Array = rings[rings.size() - 1]
	for i in VOLCANO_SIDES:
		var c := ArtPalette.CRATER.darkened(0.15)
		b.add_triangle([centre, last[i], last[(i + 1) % VOLCANO_SIDES]], [c, c, c], up)
	var was_flat := b.flat
	b.flat = false   # soft round puffs (the clouds')
	b.ao_min = 0.9
	b.ao_height = 0.3 * radius
	for puff in SMOKE_PUFFS:
		b.add_sphere(xf * Transform3D(Basis(), Vector3(puff[0] * radius, height + puff[1] * radius, puff[2] * radius)), puff[3] * radius, 4, 8, ArtPalette.SMOKE)
	b.flat = was_flat


## A lighthouse on its rock: a red and white striped tower, a white gallery, the yellow lamp and a
## red roof (about 2.4 m). `rainbow` (the curie island's, Island
## lighthouse_rainbow): six rainbow bands, a little taller, its lamp dark (the crystal lens is in
## pieces until the finale, docs/islands/curie.md; LighthouseLamp lights it on the map, #168).
static func lighthouse(b: ArtMeshBuilder, xf: Transform3D, rainbow := false) -> void:
	b.ao_min = 0.8
	b.ao_height = 0.3
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, -0.2, 0.0)), 0.58, 0.48, 0.42, 8, ArtPalette.ROCK)
	var bands := RAINBOW.size() if rainbow else 4
	var tower := _tower(rainbow)
	for k in bands:
		var t0 := float(k) / bands
		var t1 := float(k + 1) / bands
		var r0 := lerpf(0.33, 0.24, t0)
		var r1 := lerpf(0.33, 0.24, t1)
		var band: Color = RAINBOW[k] if rainbow else (ArtPalette.RED if k % 2 == 0 else ArtPalette.WHITE)
		b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, TOWER_FOOT + tower * t0, 0.0)), r0, r1, tower / bands, 10, band, false)
	var deck := TOWER_FOOT + tower
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, deck, 0.0)), 0.36, 0.36, DECK_HEIGHT, 10, ArtPalette.WHITE)
	b.ao_min = 1.0
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, deck + DECK_HEIGHT, 0.0)), LAMP_RADIUS, LAMP_RADIUS, LAMP_HEIGHT, 8, LAMP_DARK if rainbow else ArtPalette.YELLOW, false)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, deck + DECK_HEIGHT + LAMP_HEIGHT, 0.0)), 0.3, 0.0, 0.32, 10, RAINBOW[5] if rainbow else ArtPalette.RED)


## The lighthouse's tower (from TOWER_FOOT to the gallery), the gallery's height and the lamp room's
## cylinder over it (lighthouse_lamp: where LighthouseLamp lights it).
const TOWER_FOOT := 0.2
const TOWER := 1.5
const TOWER_RAINBOW := 1.9
const DECK_HEIGHT := 0.08
const LAMP_RADIUS := 0.2
const LAMP_HEIGHT := 0.26


static func _tower(rainbow: bool) -> float:
	return TOWER_RAINBOW if rainbow else TOWER


## The middle of the lighthouse's lamp above its foot (m).
static func lighthouse_lamp(rainbow := false) -> float:
	return TOWER_FOOT + _tower(rainbow) + DECK_HEIGHT + LAMP_HEIGHT * 0.5


# --- the curie island's things (2026-11-13 user "화학섬 느낌이 나게"): the kitchen village's houses
# with coloured chimney smoke, potion bottles standing in the grass, the spring's washing place.

const RAINBOW := [Color("ff5a5a"), Color("ff9a3c"), Color("ffd84a"), Color("5fd38a"), Color("4fa8ff"), Color("9b6bff")]
const LAMP_DARK := Color("8a94a6")
const LAMP_LIT := Color("fff7dc")    # the lit lamp (LighthouseLamp, #168) and its beam's white near the lamp
const POTIONS := [Color("ff5fa2"), Color("36c2b4"), Color("9b6bff"), Color("ff9a3c")]
const GLASS := Color("c9f1ff")
const HOUSE_WALL := Color("fff1d6")
const HOUSE_ROOFS := [Color("ff7b6b"), Color("4fa8ff"), Color("9b6bff")]
const SMOKES := [Color("ffb3d9"), Color("b9f2e4"), Color("d8c8ff")]


## A kitchen house (about 1.2 m): cream walls, a door, a pyramid roof (HOUSE_ROOFS[k]) and a brick
## chimney puffing three balls of coloured smoke (SMOKES[k]: something cooking).
static func house(b: ArtMeshBuilder, xf: Transform3D, k: int) -> void:
	b.ao_min = 0.8
	b.ao_height = 0.4
	_box(b, xf, Vector3(0.0, 0.42, 0.0), Vector3(1.2, 0.84, 1.0), HOUSE_WALL)
	_box(b, xf, Vector3(0.0, 0.26, 0.505), Vector3(0.32, 0.52, 0.02), ArtPalette.WOOD)
	for s in [-1.0, 1.0]:
		_box(b, xf, Vector3(s * 0.36, 0.52, 0.505), Vector3(0.2, 0.2, 0.02), ArtPalette.WATER_TOP)
	b.add_cylinder(xf * Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3(0.0, 0.84, 0.0)), 0.95, 0.0, 0.62, 4, HOUSE_ROOFS[k % HOUSE_ROOFS.size()])
	_box(b, xf, Vector3(0.3, 1.2, -0.15), Vector3(0.2, 0.5, 0.2), ArtPalette.CLAY)
	b.ao_min = 1.0
	var smoke: Color = SMOKES[k % SMOKES.size()]
	for p in [[0.32, 1.62, -0.15, 0.15], [0.42, 1.9, -0.2, 0.19], [0.58, 2.22, -0.26, 0.23]]:
		_ball(b, xf, Vector3(p[0], p[1], p[2]), p[3], smoke)


## A potion bottle standing in the grass (`size` 1 = about 1.3 m): a round glass bulb of coloured
## potion (POTIONS[k]), a glass neck, a cork, a bubble over it.
static func potion(b: ArtMeshBuilder, xf: Transform3D, size: float, k: int) -> void:
	var s := Transform3D(Basis().scaled(Vector3.ONE * size), Vector3.ZERO)
	var liquid: Color = POTIONS[k % POTIONS.size()]
	b.ao_min = 0.85
	b.ao_height = 0.3
	_ball(b, xf * s, Vector3(0.0, 0.42, 0.0), 0.42, liquid)
	b.add_cylinder(xf * s * Transform3D(Basis(), Vector3(0.0, 0.74, 0.0)), 0.13, 0.13, 0.36, 8, GLASS)
	b.add_cylinder(xf * s * Transform3D(Basis(), Vector3(0.0, 1.08, 0.0)), 0.17, 0.15, 0.12, 8, ArtPalette.WOOD)
	b.ao_min = 1.0
	_ball(b, xf * s, Vector3(0.12, 1.36, 0.0), 0.08, liquid.lightened(0.3))
	_ball(b, xf * s, Vector3(-0.06, 1.55, 0.0), 0.05, liquid.lightened(0.3))


## The spring's washing place: a flat stone slab by the water, a wooden tub of soapy water and
## soap bubbles over it.
static func washing(b: ArtMeshBuilder, xf: Transform3D) -> void:
	b.ao_min = 0.85
	b.ao_height = 0.3
	_box(b, xf, Vector3(0.0, 0.08, 0.0), Vector3(1.5, 0.16, 0.7), ArtPalette.ROCK_TOP)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.45, 0.16, 0.0)), 0.3, 0.36, 0.34, 10, ArtPalette.WOOD, true, ArtPalette.WATER_TOP)
	b.ao_min = 1.0
	for p in [[0.35, 0.68, 0.05, 0.11], [0.6, 0.86, -0.05, 0.08], [0.42, 1.04, 0.1, 0.06], [-0.3, 0.4, 0.0, 0.09]]:
		_ball(b, xf, Vector3(p[0], p[1], p[2]), p[3], ArtPalette.WHITE)


## The sundial's dial (#106, #110): the stone plate's top at DIAL_Y over the base's foot, the dial
## DIAL_RADIUS round (a cream face in a golden band, SundialArt.WEDGES hour marks), the gnomon on it.
const DIAL_Y := 0.53
const DIAL_RADIUS := 0.5
const DIAL_FACE := Color("fff1cf")    # the dial's cream face inside its golden band
const DIAL_BAND := 0.2                # the golden band's share of the dial's radius
const DIAL_SIDES := 40                # the dial's round edge (SundialArt.WEDGES sectors of it)
## The gnomon (해시계 바늘): a golden fin standing on the dial's north-south line, its thin edge to the
## south (+z, near the middle) and its tall upright edge to the north (-z): [z, y] over the dial.
const GNOMON_FIN := [Vector2(0.2, 0.0), Vector2(-0.2, 0.0), Vector2(-0.2, 0.3)]
const GNOMON_THICK := 0.03            # half its thickness
const GNOMON_AT := Vector3(0.0, DIAL_Y, 0.0)
const GNOMON_HEIGHT := 0.3            # GNOMON_FIN's tall corner over the dial
## How far the shadow of the gnomon's tall corner falls (#110): a low morning sun, so the shadow is long
## enough to read (the map's baked light is high: its short shadow hid behind the fin).
const SHADOW_REACH := 0.32
## The shadow's way across the dial (x, z): to the right of the fin and a little back, away from the
## map's light from the left (ArtKit.SUN_DIR), turned sideways so the fin does not hide it in the map's
## default view (a shadow straight back lies behind the fin).
const SHADOW_DIR := Vector2(1.0, -0.35)


## The sundial on the square, whole (the labs after the hutton finale) or broken (before it, and on
## the map, where SundialDial draws the dial itself): the stepped stone base and its plate; whole adds
## the dial, the gnomon and its shadow, about SUNDIAL_HEIGHT high.
static func sundial(b: ArtMeshBuilder, xf: Transform3D, whole := true) -> void:
	sundial_base(b, xf)
	if whole:
		sundial_dial(b, xf)
		gnomon(b, xf)
		gnomon_shadow(b, xf)


## The sundial's stone base (#106): a low wide step, a narrower one, a short column and the round plate
## on top (an empty grey plate while the dial is broken).
static func sundial_base(b: ArtMeshBuilder, xf: Transform3D) -> void:
	b.ao_min = 0.8
	b.ao_height = 0.3
	b.add_cylinder(xf, 0.66, 0.64, 0.08, 16, ArtPalette.ROCK, true, ArtPalette.ROCK_TOP)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, 0.08, 0.0)), 0.5, 0.48, 0.08, 16, ArtPalette.ROCK, true, ArtPalette.ROCK_TOP)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, 0.16, 0.0)), 0.26, 0.24, 0.29, 12, ArtPalette.ROCK)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, 0.45, 0.0)), 0.56, 0.54, 0.08, 20, ArtPalette.ROCK, true, ArtPalette.ROCK_TOP)
	b.ao_min = 1.0


## The dial on the plate: a cream face, a golden band round it with ten hour marks (one per wedge
## found) and a small golden hub where the gnomon stands. `sectors`: only the first that many of its
## SundialArt.WEDGES sectors (a found wedge each, filling the plate before the finale, #114: sector i
## spans TAU * i / WEDGES .. TAU * (i + 1) / WEDGES, SundialDial.slot_transform's place), the hub once
## all are in.
static func sundial_dial(b: ArtMeshBuilder, xf: Transform3D, sectors := SundialArt.WEDGES) -> void:
	var y := DIAL_Y + 0.006
	var up := Vector3.UP * y
	var inner := DIAL_RADIUS * (1.0 - DIAL_BAND)
	var sides := DIAL_SIDES
	var filled := clampi(sectors, 0, SundialArt.WEDGES)
	for k in sides / SundialArt.WEDGES * filled:
		var p0 := Vector3(cos(TAU * k / sides), 0.0, sin(TAU * k / sides))
		var p1 := Vector3(cos(TAU * (k + 1) / sides), 0.0, sin(TAU * (k + 1) / sides))
		b.add_triangle([xf * up, xf * (p1 * inner + up), xf * (p0 * inner + up)], [DIAL_FACE, DIAL_FACE, DIAL_FACE])
		var band := SundialArt.FACE
		b.add_triangle([xf * (p0 * inner + up), xf * (p1 * inner + up), xf * (p1 * DIAL_RADIUS + up)], [band, band, band])
		b.add_triangle([xf * (p0 * inner + up), xf * (p1 * DIAL_RADIUS + up), xf * (p0 * DIAL_RADIUS + up)], [band, band, band])
	# The marks between the filled sectors and at their two ends (all ten round a whole dial).
	var marks := 0 if filled == 0 else mini(filled + 1, SundialArt.WEDGES)
	for i in marks:
		var a := TAU * i / SundialArt.WEDGES
		var mid := Vector3(cos(a), 0.0, sin(a)) * (inner - 0.05)
		b.add_rounded_box(xf * Transform3D(Basis(Vector3.UP, -a), mid + Vector3.UP * (y + 0.006)), Vector3(0.09, 0.012, 0.026), 0.0, 0, SundialArt.LINE)
	if filled >= SundialArt.WEDGES:
		b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, y, 0.0)), 0.07, 0.06, 0.008, 10, SundialArt.RIM)   # (under the shadow)


## The gnomon (해시계 바늘) standing on the dial at `xf` (the sundial's foot): a golden fin (GNOMON_FIN).
## Also the carried needle of the finale (SundialDial.needle_node).
static func gnomon(b: ArtMeshBuilder, xf: Transform3D) -> void:
	var y := DIAL_Y + 0.01
	var pts: Array = GNOMON_FIN.map(func(p: Vector2) -> Vector3: return Vector3(0.0, y + p.y, p.x))
	var side := Vector3(GNOMON_THICK, 0.0, 0.0)
	var top := ArtPalette.YELLOW_TOP
	var c := ArtPalette.YELLOW
	for s: float in [1.0, -1.0]:
		var o := side * s
		var tri := [xf * (pts[0] + o), xf * (pts[1] + o), xf * (pts[2] + o)]
		if s < 0.0:
			tri = [tri[0], tri[2], tri[1]]
		b.add_triangle(tri, [top, top, top], xf.basis * Vector3(s, 0.0, 0.0))
	for k in 3:
		var a: Vector3 = pts[k]
		var e: Vector3 = pts[(k + 1) % 3]
		var n := (e - a).cross(Vector3.RIGHT).normalized()
		b.add_triangle([xf * (a + side), xf * (e + side), xf * (e - side)], [c, c, c], xf.basis * n)
		b.add_triangle([xf * (a + side), xf * (e - side), xf * (a - side)], [c, c, c], xf.basis * n)


## The gnomon's shadow on the dial (#106, #110 after the finale): a triangle from the fin's foot line to
## the shadow of its tall corner, SHADOW_REACH along SHADOW_DIR (away from the map's light), in the
## labs' cast-shadow colour (ArtPalette.CAST_SHADOW).
static func gnomon_shadow(b: ArtMeshBuilder, xf: Transform3D) -> void:
	var y := DIAL_Y + 0.016
	var away := SHADOW_DIR.normalized()
	var top: Vector2 = GNOMON_FIN[2]
	var tip := Vector3(away.x * SHADOW_REACH, y, top.x + away.y * SHADOW_REACH)
	var a := Vector3(0.0, y, (GNOMON_FIN[0] as Vector2).x)
	var e := Vector3(0.0, y, (GNOMON_FIN[1] as Vector2).x)
	var c := ArtPalette.CAST_SHADOW
	b.add_triangle([xf * a, xf * e, xf * tip], [c, c, c])
	b.add_triangle([xf * a, xf * tip, xf * e], [c, c, c])


## The globe landmark's lands [direction from its centre, radius] (a few big blobs that read at
## the map's distance; not the lab's continents, DayNightProps.LANDS, which are too small here).
const LAND_BLOBS := [[Vector3(0.6, 0.5, 0.62), 0.24], [Vector3(-0.7, 0.2, 0.7), 0.2], [Vector3(0.2, -0.6, 0.8), 0.18], [Vector3(0.9, 0.1, -0.4), 0.2]]


## The hutton island's 낮과 밤 (#74, "커다란 지구본이 있는 곳"): a big globe on a wooden stand, its
## axis a leaning rod with the red north end, green lands on the blue sea.
static func _globe(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf, 0.42, 0.36, 0.14, 8, ArtPalette.WOOD_GRAIN, true, ArtPalette.WOOD)
	_rod(b, xf, Vector3(0.0, 0.1, 0.0), Vector3(0.0, 0.62, 0.0), 0.07, ArtPalette.WOOD_GRAIN)
	var center := Vector3(0.0, 1.15, 0.0)
	var axis := Vector3(0.0, cos(deg_to_rad(SunModel.EARTH_TILT)), sin(deg_to_rad(SunModel.EARTH_TILT)))
	_ball(b, xf, center, 0.5, ArtPalette.BLUE)
	for land: Array in LAND_BLOBS:
		var dir: Vector3 = (land[0] as Vector3).normalized()
		b.add_sphere(xf * Transform3D(_along(dir).scaled_local(Vector3(1.0, 0.35, 1.0)), center + dir * 0.47), float(land[1]), 3, 6, ArtPalette.GRASS)
	_rod(b, xf, center - axis * 0.62, center + axis * 0.66, 0.035, ArtPalette.STEEL_SHINE)
	_ball(b, xf, center + axis * 0.68, 0.07, ArtPalette.RED)
	return 1.9


## The shadow yard (#86): a stick with a red ball, its dark shadow along the ground to a flat stone,
## a little flower bed on the other side and the sun on a curved wire over it.
static func _shadow_stick(b: ArtMeshBuilder, xf: Transform3D) -> float:
	_rod(b, xf, Vector3.ZERO, Vector3(0.0, 1.0, 0.0), 0.06, ArtPalette.WOOD)
	_ball(b, xf, Vector3(0.0, 1.05, 0.0), 0.12, ArtPalette.RED)
	_box(b, xf, Vector3(-0.45, 0.012, 0.25), Vector3(0.9, 0.025, 0.16), ArtPalette.CAST_SHADOW)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.95, 0.0, 0.5)), 0.24, 0.22, 0.07, 8, ArtPalette.ROCK)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.6, 0.0, 0.35)), 0.2, 0.2, 0.05, 8, ArtPalette.SOIL)
	_ball(b, xf, Vector3(0.6, 0.12, 0.35), 0.08, ArtPalette.PINK)
	var arc := [Vector3(0.75, 0.2, -0.35), Vector3(0.55, 1.1, -0.45), Vector3(0.0, 1.55, -0.5), Vector3(-0.55, 1.1, -0.45), Vector3(-0.75, 0.2, -0.35)]
	for k in arc.size() - 1:
		_rod(b, xf, arc[k], arc[k + 1], 0.02, ArtPalette.STEEL_SHINE)
	_ball(b, xf, Vector3(0.45, 1.25, -0.46), 0.18, ArtPalette.YELLOW)
	return 1.8


## The hutton island's 계절 (#87, "해 둘레에 길이 있는 곳"): the sun on a post in the middle of a ring
## (the Earth's path) and a small tilted globe on the ring.
static func _orrery(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf, 0.5, 0.42, 0.12, 10, ArtPalette.WOOD_GRAIN, true, ArtPalette.WOOD)
	_rod(b, xf, Vector3(0.0, 0.1, 0.0), Vector3(0.0, 0.85, 0.0), 0.06, ArtPalette.WOOD_GRAIN)
	var center := Vector3(0.0, 1.05, 0.0)
	_ball(b, xf, center, 0.26, ArtPalette.YELLOW)
	for i in 16:
		var a := TAU * i / 16.0
		var a1 := TAU * (i + 1) / 16.0
		_rod(b, xf, center + Vector3(cos(a), 0.0, sin(a)) * 0.62, center + Vector3(cos(a1), 0.0, sin(a1)) * 0.62, 0.025, ArtPalette.STEEL_SHINE)
	var earth := center + Vector3(0.44, 0.0, 0.44)
	var axis := Vector3(-sin(deg_to_rad(SunModel.EARTH_TILT)), cos(deg_to_rad(SunModel.EARTH_TILT)), 0.0)
	_ball(b, xf, earth, 0.2, ArtPalette.BLUE)
	_rod(b, xf, earth - axis * 0.3, earth + axis * 0.32, 0.025, ArtPalette.STEEL_SHINE)
	_ball(b, xf, earth + axis * 0.33, 0.045, ArtPalette.RED)
	return 1.6


## The hutton island's 물의 여행 (#91, "바닷가, 마른 연못이 있는 곳"): a little pond in a ring of stones, a
## rain cloud over it on a post with drops falling, a small sun beside it.
static func _rain_pond(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf, 0.55, 0.5, 0.1, 12, ArtPalette.ROCK, true, ArtPalette.STEEL_SHINE)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, 0.1, 0.0)), 0.42, 0.42, 0.03, 12, ArtPalette.POND)
	_rod(b, xf, Vector3(-0.45, 0.1, -0.2), Vector3(-0.45, 1.25, -0.2), 0.04, ArtPalette.WOOD_GRAIN)
	for puff: Array in [[Vector3(-0.22, 1.35, 0.0), 0.22], [Vector3(0.05, 1.45, 0.0), 0.27], [Vector3(0.3, 1.35, 0.0), 0.2]]:
		_ball(b, xf, puff[0], puff[1], ArtPalette.WHITE)
	for drop: Vector3 in [Vector3(-0.15, 0.9, 0.05), Vector3(0.1, 0.7, 0.0), Vector3(0.3, 0.95, -0.05), Vector3(-0.05, 0.5, 0.1)]:
		_rod(b, xf, drop, drop + Vector3(0.0, -0.14, 0.0), 0.03, ArtPalette.BLUE)
	_ball(b, xf, Vector3(0.55, 1.05, -0.15), 0.14, ArtPalette.YELLOW)
	return 1.75

## The hutton island's 구름과 이슬 (#92, "바닷가 언덕, 유리컵이 놓인 곳이야!"): a glass cup of iced water on
## a little table, dew drops on its front, and a small cloud over it.
static func _dew_cup(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf, 0.5, 0.42, 0.12, 10, ArtPalette.WOOD_GRAIN, true, ArtPalette.WOOD)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, 0.12, 0.0)), 0.26, 0.31, 0.62, 12, Color("cdeeff"), true, Color("8fd3ff"))
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, 0.7, 0.0)), 0.32, 0.32, 0.04, 12, ArtPalette.WHITE)
	_ball(b, xf, Vector3(0.05, 0.72, 0.02), 0.09, Color("e3f4ff"))
	for k in 5:
		var a := deg_to_rad(60.0 + k * 15.0)
		_ball(b, xf, Vector3(cos(a) * 0.31, 0.25 + 0.08 * (k % 3), sin(a) * 0.31), 0.04, Color("4aa8f5"))
	for puff: Array in [[Vector3(-0.15, 1.15, 0.0), 0.16], [Vector3(0.05, 1.22, 0.0), 0.2], [Vector3(0.24, 1.14, 0.0), 0.15]]:
		_ball(b, xf, puff[0], puff[1], ArtPalette.CLOUD)
	return 1.45

## The hutton island's 바닷바람 (#93, "바람개비가 서 있는 곳"): a pinwheel on a pole, four coloured blades
## round a white hub facing the front.
static func _pinwheel(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf, 0.34, 0.3, 0.1, 10, ArtPalette.WOOD_GRAIN, true, ArtPalette.WOOD)
	_rod(b, xf, Vector3(0.0, 0.1, 0.0), Vector3(0.0, 1.1, 0.0), 0.05, ArtPalette.WOOD)
	var hub := Vector3(0.0, 1.15, 0.08)
	var colors := [ArtPalette.RED, ArtPalette.YELLOW, ArtPalette.BLUE, ArtPalette.GRASS]
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		var out := Vector3(cos(a), sin(a), 0.0)
		var side := Vector3(-sin(a), cos(a), 0.0)
		var c: Color = colors[i]
		var p := [xf * hub, xf * (hub + out * 0.45), xf * (hub + out * 0.25 + side * 0.24 + Vector3(0.0, 0.0, 0.08))]
		b.add_triangle(p, [c, c, c.lightened(0.2)], xf.basis * Vector3.BACK)
		b.add_triangle([p[0], p[2], p[1]], [c, c, c], xf.basis * Vector3.FORWARD)
	_ball(b, xf, hub + Vector3(0.0, 0.0, 0.04), 0.07, ArtPalette.WHITE)
	return 1.6

## The hutton island's 태풍·비구름 (#94, "파도가 높은 곳"): a round pool of warm sea with white wave
## caps and, over it on a thin post, a grey swirl of cloud arms round an eye.
static func _typhoon(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf, 0.55, 0.5, 0.1, 12, ArtPalette.SAND, true, TyphoonProps.WARM_SEA)
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		_box(b, xf, Vector3(cos(a) * 0.32, 0.11, sin(a) * 0.32), Vector3(0.16, 0.025, 0.05), ArtPalette.FOAM)
	_rod(b, xf, Vector3(0.0, 0.1, 0.0), Vector3(0.0, 0.95, 0.0), 0.03, ArtPalette.STEEL_SHINE)
	var center := Vector3(0.0, 1.05, 0.0)
	for arm in 3:
		for k in 5:
			var u := k / 4.0
			var a := TAU * arm / 3.0 - u * 2.4
			var r := lerpf(0.14, 0.5, u)
			b.add_sphere(xf * Transform3D(Basis.from_scale(Vector3(1.0, 0.55, 1.0)), center + Vector3(cos(a) * r, 0.0, -sin(a) * r)), lerpf(0.13, 0.07, u), 3, 6, Color("c9d3e3"))
	return 1.4

## The hutton island's 강물이 깎고 쌓기 (#95, "골짜기 입구, 강이 굽이치는 곳"): a little green mountain
## with a brown cut down its face, a cloud over it and a blue river winding from its foot.
static func _river_hill(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.3, 0.0, -0.15)), 0.62, 0.08, 0.9, 7, ArtPalette.GRASS, true, ArtPalette.GRASS_TOP)
	_rod(b, xf, Vector3(-0.3, 0.86, -0.1), Vector3(0.12, 0.08, 0.32), 0.05, ArtPalette.SOIL)
	var river := [Vector3(0.12, 0.03, 0.32), Vector3(0.45, 0.03, 0.12), Vector3(0.75, 0.03, 0.35), Vector3(0.95, 0.03, 0.7)]
	for k in river.size() - 1:
		_rod(b, xf, river[k], river[k + 1], 0.07, ArtPalette.RIVER, 6)
	_ball(b, xf, Vector3(0.45, 0.06, 0.32), 0.1, ArtPalette.SAND)
	for puff: Array in [[Vector3(-0.3, 1.35, -0.1), 0.22], [Vector3(-0.55, 1.28, -0.1), 0.16], [Vector3(-0.05, 1.28, -0.1), 0.16]]:
		_ball(b, xf, puff[0], puff[1], ArtPalette.CLOUD)
	return 1.65

## The hutton island's 지층 쌓기 (#96, "줄무늬 절벽이 있는 곳"): a little cliff of coloured stripes (the
## lab's gravel, sand, mud, grey ash, sand) with grass on top.
static func _strata_cliff(b: ArtMeshBuilder, xf: Transform3D) -> float:
	var h := 0.26
	for i in StrataModel.CLIFF.size():
		var colors: Array = StrataProps.COLORS[StrataModel.CLIFF[i]]
		_box(b, xf, Vector3(0.0, h * (i + 0.5), 0.0), Vector3(1.0 - 0.03 * (i % 2), h, 0.7), colors[0], colors[1])
	_box(b, xf, Vector3(0.0, h * StrataModel.CLIFF.size() + 0.05, 0.0), Vector3(1.04, 0.1, 0.74), ArtPalette.GRASS, ArtPalette.GRASS_TOP)
	return h * StrataModel.CLIFF.size() + 0.25

## The hutton island's 지진 (#97, "블록 집이 서 있는 곳"): the shake table (blue base, orange deck, the red
## handle's knob on the left) and the block house on it, its X brace and red roof.
static func _shake_house(b: ArtMeshBuilder, xf: Transform3D) -> float:
	_box(b, xf, Vector3(0.0, 0.08, 0.0), Vector3(1.3, 0.16, 0.8), ArtPalette.BLUE_DARK, ArtPalette.BLUE)
	_box(b, xf, Vector3(0.0, 0.2, 0.0), Vector3(1.1, 0.08, 0.7), ArtPalette.ORANGE, ArtPalette.ORANGE_TOP)
	_rod(b, xf, Vector3(-0.55, 0.2, 0.0), Vector3(-0.72, 0.2, 0.0), 0.03, ArtPalette.STEEL)
	_ball(b, xf, Vector3(-0.76, 0.2, 0.0), 0.1, ArtPalette.RED)
	for x: float in [-0.3, 0.3]:
		_box(b, xf, Vector3(x, 0.52, 0.0), Vector3(0.14, 0.56, 0.36), Color("e3a35e"))
	_box(b, xf, Vector3(0.0, 0.84, 0.0), Vector3(0.78, 0.09, 0.4), ArtPalette.WOOD_GRAIN)
	_rod(b, xf, Vector3(-0.22, 0.26, 0.2), Vector3(0.22, 0.78, 0.2), 0.03, ArtPalette.WOOD_GRAIN)
	_rod(b, xf, Vector3(0.22, 0.26, 0.2), Vector3(-0.22, 0.78, 0.2), 0.03, ArtPalette.WOOD_GRAIN)
	for side: float in [-1.0, 1.0]:   # the roof's two slopes
		b.add_rounded_box(xf * Transform3D(Basis(Vector3.BACK, -side * 0.6), Vector3(side * 0.2, 1.02, 0.0)), Vector3(0.56, 0.07, 0.5), 0.0, 0, ArtPalette.RED, ArtPalette.RED_TOP)
	return 1.4

## The hutton island's 화산 (#98, "연기 나는 산"): the lab's little volcano model on its round table,
## an orange stream of lava down its side, and the red button of the magma pump beside it.
static func _lava_model(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf, 0.62, 0.62, 0.14, 12, ArtPalette.WOOD_GRAIN, true, ArtPalette.WOOD)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.0, 0.14, 0.0)), 0.52, 0.12, 0.62, 10, ArtPalette.VOLCANO, true, ArtPalette.CRATER)
	_rod(b, xf, Vector3(0.1, 0.72, 0.06), Vector3(0.42, 0.2, 0.26), 0.06, ArtPalette.ORANGE)
	_ball(b, xf, Vector3(0.0, 0.8, 0.0), 0.1, ArtPalette.YELLOW)
	_ball(b, xf, Vector3(0.06, 1.05, 0.0), 0.13, ArtPalette.SMOKE)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.55, 0.0, 0.45)), 0.16, 0.16, 0.3, 8, ArtPalette.IRON)
	_ball(b, xf, Vector3(0.55, 0.33, 0.45), 0.12, ArtPalette.RED)
	return 1.25


## The curie island's 퍼지는 냄새와 잉크 (#156, "빵 냄새가 솔솔 나는 곳"): a glass of water on a little
## wooden table, the ink's blue cloud in its top half, a dropper with its red bulb over it and a small
## golden loaf beside it with a puff of its smell.
static func _diffusion(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf, 0.5, 0.42, 0.12, 10, ArtPalette.WOOD_GRAIN, true, ArtPalette.WOOD)
	var cup := Vector3(-0.1, 0.12, 0.0)
	b.add_cylinder(xf * Transform3D(Basis(), cup), 0.22, 0.27, 0.58, 12, Color("cdeeff"), true, Color("8fd3ff"))
	b.add_cylinder(xf * Transform3D(Basis(), cup + Vector3(0.0, 0.3, 0.0)), 0.26, 0.275, 0.24, 12, DiffusionProps.INK_CLOUD, true, Color("4a5cd0"))
	_ball(b, xf, cup + Vector3(0.03, 0.42, 0.18), 0.07, DiffusionProps.INK_DEEP)
	_rod(b, xf, cup + Vector3(0.0, 0.66, 0.0), cup + Vector3(0.0, 0.98, 0.0), 0.035, Color("e9f4fa"))
	_ball(b, xf, cup + Vector3(0.0, 1.05, 0.0), 0.09, DiffusionProps.BULB_RED)
	var loaf := Vector3(0.3, 0.12, 0.18)
	b.add_sphere(xf * Transform3D(Basis.from_scale(Vector3(1.0, 0.6, 0.7)), loaf + Vector3(0.0, 0.04, 0.0)), 0.17, 3, 8, DiffusionProps.BREAD)
	for puff: Array in [[Vector3(0.36, 0.42, 0.18), 0.06], [Vector3(0.44, 0.58, 0.16), 0.075]]:
		_ball(b, xf, puff[0], puff[1], DiffusionProps.SMELL_HAZE)
	return 1.35


## The curie island's 녹으면 사라질까? (#157, "소금 항아리가 있는 곳"): a little wooden table with a glass of
## clear water, a white salt heap in a blue dish and a wooden seawater bucket beside it.
static func _dissolving(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf, 0.5, 0.42, 0.12, 10, ArtPalette.WOOD_GRAIN, true, ArtPalette.WOOD)
	var cup := Vector3(-0.12, 0.12, 0.0)
	b.add_cylinder(xf * Transform3D(Basis(), cup), 0.22, 0.27, 0.58, 12, Color("cdeeff"), true, Color("8fd3ff"))
	var dish := Vector3(0.22, 0.12, 0.22)
	b.add_cylinder(xf * Transform3D(Basis(), dish), 0.1, 0.15, 0.08, 10, DissolvingProps.DISH_RIM, true, Color.WHITE)
	_ball(b, xf, dish + Vector3(0.0, 0.1, 0.0), 0.1, DissolvingProps.SALT)
	var bucket := Vector3(0.3, 0.12, -0.18)
	b.add_cylinder(xf * Transform3D(Basis(), bucket), 0.13, 0.17, 0.32, 10, DissolvingProps.BUCKET_WOOD, true, Color("2f86d6"))
	return 1.35


## The curie island's 되돌릴 수 있을까? (#158, "초콜릿 냄비가 있는 곳"): a little iron stove with its red
## handle on the front, a steel pot of melted chocolate on it and a star of set chocolate on a small tray
## beside, an egg in front.
static func _melt_cook(b: ArtMeshBuilder, xf: Transform3D) -> float:
	_box(b, xf, Vector3(0.0, 0.2, 0.0), Vector3(1.1, 0.4, 0.55), MeltCookProps.STOVE, MeltCookProps.STOVE_PLATE)
	_ball(b, xf, Vector3(0.0, 0.2, 0.3), 0.09, MeltCookProps.HANDLE_RED)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.22, 0.4, 0.0)), 0.2, 0.24, 0.2, 10, MeltCookProps.POT_METAL, true, MeltCookProps.CHOC_MELT)
	_rod(b, xf, Vector3(-0.44, 0.55, 0.0), Vector3(-0.62, 0.58, 0.0), 0.03, MeltCookProps.POT_DARK)
	_box(b, xf, Vector3(0.3, 0.42, 0.0), Vector3(0.36, 0.04, 0.36), MeltCookProps.MOLD_METAL)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.3, 0.44, 0.0)), 0.14, 0.12, 0.05, 5, MeltCookProps.CHOC_SET, true, MeltCookProps.CHOC_SET_TOP)
	b.add_sphere(xf * Transform3D(Basis.from_scale(Vector3(0.8, 1.1, 0.8)), Vector3(0.1, 0.1, 0.55)), 0.13, 3, 8, MeltCookProps.SHELL)
	_ball(b, xf, Vector3(-0.22, 0.85, 0.0), 0.07, Color(1.0, 1.0, 1.0))
	return 1.35


## The curie island's 빵 반죽 부풀리기 (#159, "높은 선반이 있는 빵집"): a little brick oven, a bowl of
## puffy dough before it and a high shelf on a post over the bowl.
static func _dough(b: ArtMeshBuilder, xf: Transform3D) -> float:
	var oven := Vector3(-0.22, 0.0, -0.12)
	b.add_cylinder(xf * Transform3D(Basis(), oven), 0.28, 0.24, 0.3, 10, DoughProps.BRICK, true, DoughProps.BRICK)
	_ball(b, xf, oven + Vector3(0.0, 0.3, 0.0), 0.24, DoughProps.BRICK)
	var bowl := Vector3(0.24, 0.0, 0.14)
	b.add_cylinder(xf * Transform3D(Basis(), bowl), 0.12, 0.2, 0.18, 10, DoughProps.BOWL_COLOR, true, DoughProps.DOUGH)
	_ball(b, xf, bowl + Vector3(0.0, 0.26, 0.0), 0.18, DoughProps.DOUGH_TOP)
	_rod(b, xf, bowl + Vector3(0.0, 0.0, -0.3), bowl + Vector3(0.0, 0.95, -0.3), 0.04, ArtPalette.WOOD_GRAIN)
	b.add_cylinder(xf * Transform3D(Basis(), bowl + Vector3(0.0, 0.95, -0.15)), 0.22, 0.22, 0.05, 8, ArtPalette.WOOD_GRAIN, true, ArtPalette.WOOD)
	return 1.35


## The curie island's 깨끗한 물 만들기 (#160, "흙탕물 샘이 있는 곳"): a little stone well of muddy water with its
## roof, a see-through filter column with its sand on a clay jar, a copper kettle tipped over it.
static func _clean_water(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.35, 0.0, 0.0)), 0.3, 0.3, 0.32, 10, CleanWaterProps.STONE, true, CleanWaterProps.MUD_TOP)
	_rod(b, xf, Vector3(-0.6, 0.3, 0.0), Vector3(-0.6, 0.75, 0.0), 0.03, CleanWaterProps.WOOD)
	_rod(b, xf, Vector3(-0.1, 0.3, 0.0), Vector3(-0.1, 0.75, 0.0), 0.03, CleanWaterProps.WOOD)
	_box(b, xf, Vector3(-0.35, 0.8, 0.0), Vector3(0.62, 0.08, 0.4), CleanWaterProps.ROOF, CleanWaterProps.ROOF.lightened(0.15))
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.3, 0.0, 0.1)), 0.14, 0.18, 0.28, 10, CleanWaterProps.CLAY, true, CleanWaterProps.CLAY_TOP)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.3, 0.28, 0.1)), 0.12, 0.12, 0.42, 10, Color("dceefa"), true, CleanWaterProps.SAND)
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.3, 0.36, 0.1)), 0.125, 0.125, 0.14, 10, CleanWaterProps.SAND, false)
	b.add_cylinder(xf * Transform3D(Basis(Vector3.BACK, deg_to_rad(30.0)), Vector3(0.55, 0.85, 0.1)), 0.16, 0.13, 0.24, 10, CleanWaterProps.KETTLE, true, CleanWaterProps.KETTLE_DARK)
	return 1.35


## The curie island's 비누로 손 씻기 (#161, "비누 거품 빨래터"): a little stone wash basin with water, a wooden
## spout over it, a pink soap bar on its rim and soap bubbles above.
static func _soap(b: ArtMeshBuilder, xf: Transform3D) -> float:
	_box(b, xf, Vector3(0.0, 0.16, 0.0), Vector3(0.9, 0.32, 0.5), SoapProps.STONE, SoapProps.STONE_TOP)
	_box(b, xf, Vector3(0.0, 0.33, 0.0), Vector3(0.74, 0.02, 0.36), SoapProps.WATER)
	_rod(b, xf, Vector3(-0.55, 0.0, -0.15), Vector3(-0.55, 0.85, -0.15), 0.04, SoapProps.WOOD)
	_rod(b, xf, Vector3(-0.55, 0.82, -0.15), Vector3(-0.15, 0.82, 0.0), 0.05, SoapProps.WOOD_LIGHT)
	_box(b, xf, Vector3(0.28, 0.38, 0.12), Vector3(0.24, 0.1, 0.16), SoapProps.SOAP_BAR, SoapProps.SOAP_BAR.lightened(0.2))
	_ball(b, xf, Vector3(0.12, 0.62, 0.05), 0.09, Color("e6f4ff"))
	_ball(b, xf, Vector3(0.3, 0.78, 0.0), 0.12, Color("e6f4ff"))
	_ball(b, xf, Vector3(0.05, 0.95, -0.05), 0.07, Color("e6f4ff"))
	return 1.35


## The curie island's 신 것과 미끈한 것 (#162, "보라색 양배추 밭"): a cup of purple cabbage water with a dropper (its red
## bulb up) over it, and a purple cabbage head beside it.
static func _cabbage(b: ArtMeshBuilder, xf: Transform3D) -> float:
	var water := Color("8a4fc9")
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.3, 0.0, 0.0)), 0.22, 0.28, 0.5, 10, Color("dceefa"), true, water.lightened(0.25))
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.3, 0.0, 0.0)), 0.2, 0.25, 0.4, 10, water, false)
	_rod(b, xf, Vector3(-0.3, 0.55, 0.0), Vector3(-0.3, 0.95, 0.0), 0.04, Color("bfe0ee"))
	_ball(b, xf, Vector3(-0.3, 1.05, 0.0), 0.11, Color("e0483f"))
	_ball(b, xf, Vector3(0.38, 0.3, 0.1), 0.3, Color("7a3f9d"))
	_ball(b, xf, Vector3(0.38, 0.44, 0.1), 0.2, Color("a56fe0"))
	return 1.35


## The curie island's 이 지키기 (#163, "치약 가게가 있는 곳"): a glass of amber vinegar with an eggshell
## in it, a tube of toothpaste (a blue band, a blue cap) lying beside it, a little shop sign on a post.
static func _tooth(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.2, 0.0, 0.0)), 0.2, 0.26, 0.5, 10, Color("dceefa"), true, Color("e6cf86"))
	_ball(b, xf, Vector3(-0.2, 0.34, 0.0), 0.15, ToothProps.SHELL)
	_rod(b, xf, Vector3(0.18, 0.09, 0.15), Vector3(0.72, 0.09, 0.15), 0.09, ToothProps.TUBE_BODY, 8)
	_rod(b, xf, Vector3(0.5, 0.09, 0.15), Vector3(0.62, 0.09, 0.15), 0.097, ToothProps.TUBE_BAND, 8)
	_rod(b, xf, Vector3(0.72, 0.09, 0.15), Vector3(0.82, 0.09, 0.15), 0.06, ToothProps.TUBE_CAP, 8)
	_rod(b, xf, Vector3(-0.2, 0.5, -0.35), Vector3(-0.2, 1.05, -0.35), 0.035, ArtPalette.WOOD_GRAIN)
	_box(b, xf, Vector3(-0.2, 1.0, -0.35), Vector3(0.5, 0.3, 0.06), ToothProps.TUBE_BODY, ToothProps.TUBE_BAND)
	return 1.35


## The curie island's 거품 풍선 (#164, "풍선 가게"): a glass bottle of amber vinegar with a pink balloon on its mouth, a bigger pink
## balloon floating on a string beside it, a little shop sign on a post.
static func _bubble(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.25, 0.0, 0.0)), 0.3, 0.3, 0.55, 10, Color("dceefa"), true, Color("e6b85a"))
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.25, 0.55, 0.0)), 0.3, 0.13, 0.22, 10, Color("dceefa"))
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.25, 0.77, 0.0)), 0.13, 0.13, 0.2, 8, Color("dceefa"))
	_ball(b, xf, Vector3(-0.25, 1.18, 0.0), 0.26, Color("ff5d86"))
	_rod(b, xf, Vector3(0.5, 0.0, 0.1), Vector3(0.5, 0.8, 0.1), 0.012, Color("c9b892"), 4)
	_ball(b, xf, Vector3(0.5, 1.05, 0.1), 0.3, Color("ff8fae"))
	_rod(b, xf, Vector3(-0.2, 0.0, -0.4), Vector3(-0.2, 1.0, -0.4), 0.035, ArtPalette.WOOD_GRAIN)
	_box(b, xf, Vector3(-0.2, 1.0, -0.4), Vector3(0.5, 0.3, 0.06), Color("ff5d86"), Color("ff8fae"))
	return 1.35


## The curie island's 불이 타려면 (#165, "촛불 오두막"): a little wooden hut with a red roof, a candle burning on a saucer in front
## of it and a glass cup upside down beside the candle.
static func _fire(b: ArtMeshBuilder, xf: Transform3D) -> float:
	_box(b, xf, Vector3(0.0, 0.35, -0.35), Vector3(0.8, 0.7, 0.6), ArtPalette.WOOD, ArtPalette.WOOD_GRAIN)
	b.add_cylinder(xf * Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3(0.0, 0.7, -0.35)), 0.6, 0.0, 0.5, 4, Color("e0614a"))
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.3, 0.0, 0.35)), 0.2, 0.22, 0.05, 10, Color("e0614a"))
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.3, 0.05, 0.35)), 0.09, 0.09, 0.35, 10, Color("fff3da"), true, Color("fffaf0"))
	_ball(b, xf, Vector3(-0.3, 0.52, 0.35), 0.09, Color("ffc61a"))
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.35, 0.0, 0.35)), 0.2, 0.18, 0.5, 10, Color("dceefa"))
	return 1.35


## The curie island's 녹슨 쇠 (#166, "연장 창고"): a wide glass bowl of water with a rusty nail leaning in it, a nail lying
## beside it and a little shed sign on a post.
static func _rust(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.2, 0.0, 0.0)), 0.4, 0.5, 0.3, 10, Color("dceefa"), true, Color("a9d8f2"))
	_rod(b, xf, Vector3(-0.35, 0.1, 0.0), Vector3(-0.05, 0.85, 0.0), 0.045, RustProps.BLOB_OLD)
	_ball(b, xf, Vector3(-0.05, 0.86, 0.0), 0.1, RustProps.METAL_HEAD)
	_ball(b, xf, Vector3(-0.22, 0.5, 0.06), 0.06, RustProps.BLOB_YOUNG)
	_rod(b, xf, Vector3(0.45, 0.05, 0.25), Vector3(0.9, 0.05, 0.25), 0.04, RustProps.METAL)
	_rod(b, xf, Vector3(-0.2, 0.3, -0.4), Vector3(-0.2, 1.0, -0.4), 0.035, ArtPalette.WOOD_GRAIN)
	_box(b, xf, Vector3(-0.2, 1.0, -0.4), Vector3(0.5, 0.3, 0.06), RustProps.BLOB_YOUNG, RustProps.BLOB_OLD)
	return 1.35


## The curie island's 불꽃 색 (#167, "무지개 등대", beside the rainbow lighthouse): a brass brazier with a fire in it (a
## yellow, a green and a red tongue) and the three powder jars on a little stand.
static func _flame(b: ArtMeshBuilder, xf: Transform3D) -> float:
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.2, 0.0, 0.0)), 0.3, 0.18, 0.3, 10, FlameProps.BRASS.darkened(0.12))
	b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.2, 0.3, 0.0)), 0.2, 0.42, 0.25, 10, FlameProps.BRASS, true, FlameProps.COAL)
	var tongues := [FlameProps.YELLOW, FlameProps.GREEN, FlameProps.RED]
	for k in tongues.size():
		b.add_cylinder(xf * Transform3D(Basis(), Vector3(-0.38 + 0.18 * k, 0.55, 0.0)), 0.1, 0.0, 0.45 + 0.15 * (k % 2), 6, tongues[k][1])
	_box(b, xf, Vector3(0.55, 0.15, 0.3), Vector3(0.6, 0.3, 0.3), ArtPalette.WOOD, ArtPalette.WOOD.lightened(0.15))
	for k in FlameModel.SEQUENCE.size():
		b.add_cylinder(xf * Transform3D(Basis(), Vector3(0.37 + 0.18 * k, 0.3, 0.3)), 0.07, 0.07, 0.16, 8, FlameProps.POWDERS[FlameModel.SEQUENCE[k]])
	return 1.35


# --- helpers ---------------------------------------------------------------------------------

## A plain box: a bevel (108 triangles instead of 12) does not show at the map's distance.
static func _box(b: ArtMeshBuilder, xf: Transform3D, at: Vector3, size: Vector3, color: Color, top: Variant = null) -> void:
	b.add_rounded_box(xf * Transform3D(Basis(), at), size, 0.0, 0, color, top)


static func _ball(b: ArtMeshBuilder, xf: Transform3D, at: Vector3, radius: float, color: Color) -> void:
	b.add_sphere(xf * Transform3D(Basis(), at), radius, 4, 7, color)


## A cylinder from `from` to `to` (local to xf).
static func _rod(b: ArtMeshBuilder, xf: Transform3D, from: Vector3, to: Vector3, radius: float, color: Color, sides := 6) -> void:
	var d := to - from
	if d.length() < 1e-5:
		return
	b.add_cylinder(xf * Transform3D(_along(d.normalized()), from), radius, radius, d.length(), sides, color)


## A basis whose y axis is `dir` (unit).
static func _along(dir: Vector3) -> Basis:
	var x := dir.cross(Vector3.BACK if absf(dir.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, dir, x.cross(dir))


## A ramp: a wedge over [-half.x, half.x] x [-half.y, half.y] rising to `top` at +x.
static func _wedge(b: ArtMeshBuilder, xf: Transform3D, half: Vector2, top: float, color: Color, slope_color: Color) -> void:
	var p := func(x: float, y: float, z: float) -> Vector3: return xf * Vector3(x, y, z)
	var a0: Vector3 = p.call(-half.x, 0.0, -half.y)
	var a1: Vector3 = p.call(-half.x, 0.0, half.y)
	var b0: Vector3 = p.call(half.x, 0.0, -half.y)
	var b1: Vector3 = p.call(half.x, 0.0, half.y)
	var c0: Vector3 = p.call(half.x, top, -half.y)
	var c1: Vector3 = p.call(half.x, top, half.y)
	var up := xf.basis * Vector3(-top, 2.0 * half.x, 0.0).normalized()
	var back := xf.basis * Vector3.RIGHT
	var side := xf.basis * Vector3.BACK
	var sc := [slope_color, slope_color, slope_color]
	var cc := [color, color, color]
	b.add_triangle([a0, a1, c1], sc, up)
	b.add_triangle([a0, c1, c0], sc, up)
	b.add_triangle([b0, b1, c1], cc, back)
	b.add_triangle([b0, c1, c0], cc, back)
	b.add_triangle([a1, b1, c1], cc, side)
	b.add_triangle([a0, b0, c0], cc, -side)
