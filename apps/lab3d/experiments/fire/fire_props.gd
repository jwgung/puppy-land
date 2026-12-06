## The 불이 타려면 lab's props (#165; Curie Island's tenth spot, docs/islands/curie-missions.md 10; the approved mockup's
## flame, cups and smoke): meshes only, posed from the model and the hand by advance(). The open-air table (KitchenSet),
## and on it:
## - a candle on a saucer (wax, a wick) and its flame (fire_flame.gdshader: a drop, round below and pointed above, a pale
##   core in a yellow body with an orange rim) that always flickers;
## - at the right only what the condition button picked (a new pick grows in where the one before was): the small or the
##   big glass cup standing upside down, or the bubble bottle;
## - the cup follows the finger lifted over the table (leaning the way it goes), comes down over the candle (a small
##   bounce) or goes back to its place; under the cup the air runs out (faster under the small one), the flame grows thin,
##   red and small from the moment the cup is down, as the air goes, and the last ember dies away; a thin strand of smoke
##   rises from the wick and spreads under the cup's top;
## - the 거품 풍선 bottle (BubbleProps' glass without the balloon's band, its vinegar and its rising bubbles, the
##   gas inside it) on the table at the right; the bread cat takes it in both paws, lifts and tips it towards the candle as
##   the finger drags it; the liquid stays level (fire_liquid.gdshader), the gas (heavier than air) falls out in soft
##   puffs, pools round the candle and climbs until it covers the wick; once the flame is out the cat puts the bottle back
##   down on the table and cheers;
## - the long wick (the danger): the flame flares tall and ragged and the cat steps back from it.
## The gas puffs, the pool and the bottle's gas are one MultiMesh (fire_smoke.gdshader, each its own colour), as is the
## smoke. The bread cat (CatActor) watches the flame from the table's left (from the bottle's right in stage 3). No human
## hand, ever. Visual only: nothing the model or the mission reads.
class_name FireProps
extends RefCounted

const FLAME_SHADER := preload("res://experiments/fire/fire_flame.gdshader")
const SMOKE_SHADER := preload("res://experiments/fire/fire_smoke.gdshader")
const LIQUID_SHADER := preload("res://experiments/fire/fire_liquid.gdshader")

## Where the picked cup is: on its place, following the finger, coming down over the candle, going back to its place.
enum Cup { REST, HELD, DOWN, BACK }

const CANDLE_AT := Vector3(0.0, KitchenSet.TABLE_TOP, 0.4)
const SAUCER_R := 0.27
const SAUCER_H := 0.045
const CANDLE_R := 0.12
const CANDLE_H := 0.36
const WICK := FireModel.WICK_TOP - SAUCER_H - CANDLE_H
const LONG_WICK := 0.17
const WAX := Color("fff3da")
const WAX_TOP := Color("fffaf0")
const SAUCER := Color("e0614a")
## The flame's quad (width, height; its foot 0.1 of the height above the quad's bottom), its size and the long wick's, how
## fast its shown size follows (1/s), its size with no usable air left (share: the small ember that then dies away) and how
## long that ember takes to shrink away once out (s).
const FLAME_QUAD := Vector2(0.6, 1.0)
const FLAME_SCALE := 0.68
const LONG_SCALE := 1.1
const FLAME_FOLLOW := 5.0
const EMBER := 0.25
const FADE_S := 0.45
## The cups: [radius, height, x at rest] (the model has their air). Only the picked one is on the table, both at about the
## bottle's place.
const CUPS := [[0.3, 0.95, 1.2], [0.47, 1.35, 1.3]]
## A newly picked cup or bottle grows onto the table (s; a small overshoot) where the one before was.
const SWAP_S := 0.3
const CUP_Z := 0.4
const GLASS := Color(0.86, 0.95, 1.0, 0.22)
const SHINE := Color(1, 1, 1, 0.45)
## The carried cup: its mouth this high over the table (clear of the flame), how fast it follows the finger and lifts
## (1/s), how fast it falls onto the table (m/s²), how much it leans per m/s of its way (rad) and at most.
const CUP_HIGH := SAUCER_H + CANDLE_H + 0.62
const FOLLOW_RATE := 14.0
const LIFT_RATE := 9.0
const DOWN_ACCEL := 6.8
const LEAN_PER_SPEED := 0.09
const LEAN_MAX := 0.16
## The smoke: puffs in the strand, each puff's life (s), how long the wick smokes once out (s), how late it starts (s).
const PUFFS := 24
const PUFF_LIFE := 2.4
const SMOKE_S := 6.0
const SMOKE_FROM := 0.2
const SMOKE := Color(0.52, 0.52, 0.56, 0.75)
## How fast a smoke puff's alpha falls towards its edge (fire_smoke.gdshader's `edge`).
const SMOKE_EDGE := 1.4
## The bubble bottle, scaled down; where it stands (its foot), where the cat holds its foot tipped, the tip (rad), how fast
## the shown tip follows (1/s), the tip the gas flows from, the liquid left in it after the reaction (m, local), the
## level's height over the axis when it lies (share of the radius), its bubbles.
const BOTTLE_SCALE := 0.62
const BOTTLE_REST := Vector3(1.25, KitchenSet.TABLE_TOP, 0.4)
const BOTTLE_HELD := Vector3(1.45, KitchenSet.TABLE_TOP + 0.55, 0.4)
const BOTTLE_TIP := 1.45
const TIP_RATE := 4.0
const FLOW_TIP := 0.8
const BOTTLE_LIQUID_H := 0.25
const LYING_LEVEL := -0.3
const BOTTLE_BUBBLES := 12
## Once the flame is out under the gas the cat waits this long (s) before it puts the bottle back down.
const PUT_BACK_S := 1.2
## The gas: the puffs falling from the mouth (one loop's seconds), its colour, the instances (puffs, the pool, the gas in
## the bottle), how long it fades once the flame is out (s), the pool's tallest shown height (m).
const GAS := Color("dfeafa")
const GAS_PUFFS := 9
const GAS_PERIOD := 1.6
const GAS_FADE_S := 2.5
const POOL_SHOWN := 0.6
const GAS_POOL := GAS_PUFFS
const GAS_INSIDE := GAS_PUFFS + 1
## The cat: where it stands to watch the flame (cups) and beside the bottle (stage 3), where its paws take the bottle
## (local, on the body's two sides), how far it steps back from a flared flame (m) and how fast (1/s).
const CAT_HOME := Vector3(-1.15, KitchenSet.TABLE_TOP, 0.3)
const CAT_BY_BOTTLE := Vector3(1.95, KitchenSet.TABLE_TOP, 0.35)
const GRIP_Y := 0.3
const STEP_BACK := Vector3(0.32, 0.0, 0.05)
const STEP_RATE := 1.6

var lab: Node3D
var cat: CatActor
var candle: Node3D
var wick: MeshInstance3D
var flame: MeshInstance3D
var flame_material: ShaderMaterial
var cups: Array[Node3D] = []
var smoke: MultiMeshInstance3D
var gas: MultiMeshInstance3D
var bottle: Node3D
var liquid: MeshInstance3D
var liquid_material: ShaderMaterial
var bubbles: MultiMeshInstance3D

## The condition: 0 small cup, 1 big cup, 2 the bubble bottle.
var condition := 0
var long_wick := false
## The picked cup: its state, its middle's x now, its mouth's height over the table now, the finger's x, its way (m/s).
var cup_state := Cup.REST
var cup_x := 0.0
var cup_up := 0.0
var carry_x := 0.0
var cup_speed := 0.0
## The bottle: the tip shown now (0 upright .. 1 tipped over the candle) and the one it goes to.
var tip := 0.0
var tip_goal := 0.0
## What is shown now (tests): the flame's size, the cup's lean, the gas pool's height, the smoke puffs drawn, the liquid's
## level (world y) and how far the cat has stepped back (0..1).
var shown_flame := FLAME_SCALE
var shown_lean := 0.0
var shown_pool := 0.0
var shown_puffs := 0
var shown_level := 0.0
var stepped_back := 0.0
## The first bottle bubble's place (local) and the highest drawn bubble (world y) now (the tests: a MultiMesh keeps no
## transforms headless).
var shown_bubble := Vector3.ZERO
var shown_bubble_top := -INF
var _t := 0.0
var _fade := 1.0
var _out_t := -1.0
var _fall_v := 0.0
var _land_t := -1.0
var _cheered := false
var _seeds: Array[Vector3] = []
var _swap_t := SWAP_S   # seconds since the picked thing came onto the table (SWAP_S and over: in place)


func build(parent: Node3D) -> void:
	lab = parent
	KitchenSet.build(parent)
	candle = Node3D.new()
	candle.name = "Candle"
	candle.position = CANDLE_AT
	parent.add_child(candle)
	candle.add_child(ArtKit.instance(_candle_mesh()))
	wick = ArtKit.instance(_wick_mesh())
	wick.name = "Wick"
	wick.position = Vector3(0.0, SAUCER_H + CANDLE_H, 0.0)
	candle.add_child(wick)
	flame_material = ShaderMaterial.new()
	flame_material.shader = FLAME_SHADER
	flame_material.render_priority = 1
	flame_material.set_shader_parameter("aspect", FLAME_QUAD.x / FLAME_QUAD.y)
	var quad := QuadMesh.new()
	quad.size = FLAME_QUAD
	quad.center_offset = Vector3(0.0, FLAME_QUAD.y * 0.5, 0.0)
	flame = MeshInstance3D.new()
	flame.name = "Flame"
	flame.mesh = quad
	flame.material_override = flame_material
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	candle.add_child(flame)
	for i in CUPS.size():
		var cup := Node3D.new()
		cup.name = "Cup%d" % i
		parent.add_child(cup)
		cup.add_child(ArtKit.instance(_cup_mesh(CUPS[i][0], CUPS[i][1]), BubbleProps.see_through(2)))
		cups.append(cup)
	smoke = _puffs("Smoke", _ball_mesh(), PUFFS, SMOKE_EDGE)
	parent.add_child(smoke)
	gas = _puffs("Gas", SoftCloud.mesh(), GAS_PUFFS + 2, SoftCloud.EDGE)
	parent.add_child(gas)
	_build_bottle(parent)
	cat = CatActor.new(BreadCat.new())
	cat.name = "Cat"
	parent.add_child(cat)
	cat.look_target = flame
	set_condition(0)


## The 거품 풍선 bottle (BubbleProps' glass without the band, its liquid cut level, its bubbles) at its place.
func _build_bottle(parent: Node3D) -> void:
	bottle = Node3D.new()
	bottle.name = "BubbleBottle"
	bottle.scale = Vector3.ONE * BOTTLE_SCALE
	parent.add_child(bottle)
	liquid_material = ShaderMaterial.new()
	liquid_material.shader = LIQUID_SHADER
	liquid_material.set_shader_parameter("tint", BubbleProps.VINEGAR_COLOR)
	liquid = ArtKit.instance(BubbleProps.liquid_mesh(BubbleProps.BODY_H), liquid_material)
	liquid.name = "Liquid"
	bottle.add_child(liquid)
	bubbles = BubbleProps.multi("Bubbles", BubbleProps.sphere_mesh(Color(1, 1, 1, 0.6), 0.05), BOTTLE_BUBBLES, BubbleProps.bubble_material())
	bottle.add_child(bubbles)
	var shell := ArtKit.instance(BubbleProps.shell_mesh(false), BubbleProps.see_through(2))
	shell.name = "Shell"
	bottle.add_child(shell)
	var rng := RandomNumberGenerator.new()
	rng.seed = 165
	for i in BOTTLE_BUBBLES:
		_seeds.append(Vector3(rng.randf() * TAU, sqrt(rng.randf()), rng.randf()))


static func _puffs(node_name: String, mesh: Mesh, count: int, edge: float) -> MultiMeshInstance3D:
	var mmi := BubbleProps.multi(node_name, mesh, 0, null)
	mmi.multimesh.use_colors = true   # (before it has instances)
	mmi.multimesh.instance_count = count
	var m := ShaderMaterial.new()
	m.shader = SMOKE_SHADER
	m.render_priority = 1
	m.set_shader_parameter("edge", edge)
	mmi.material_override = m
	return mmi


## Only what the condition button picked is on the table at the right: 0 the small cup, 1 the big cup (upside down), 2 the
## bubble bottle (and the cat beside it). A new pick takes the place of the one before: that one is gone at once and the
## new one grows in (SWAP_S). Everything back at the start (reset()).
func set_condition(cond: int) -> void:
	if cond != condition:
		_swap_t = 0.0
	condition = cond
	for i in cups.size():
		cups[i].visible = i == cond
	bottle.visible = cond == 2
	reset()


## The things on the table at the right now (tests: exactly one, the condition's).
func shown_things() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for thing: Node3D in cups + [bottle]:
		if thing.visible:
			out.append(thing)
	return out


## The newly picked thing's size share now (0 .. a small overshoot .. 1).
func _appear() -> float:
	if _swap_t >= SWAP_S:
		return 1.0
	var u := _swap_t / SWAP_S
	var c := 1.7
	return 1.0 + (c + 1.0) * pow(u - 1.0, 3.0) + c * pow(u - 1.0, 2.0)


## The run's start: the flame lit on the usual wick, the cups on their places, the bottle upright on the table, no smoke
## and no gas, the cat at home.
func reset() -> void:
	relight()
	set_long_wick(false)
	for i in cups.size():
		cups[i].position = _cup_rest(i)
		cups[i].rotation = Vector3.ZERO
		cups[i].scale = Vector3.ONE * _appear()
	if condition < 2:
		cup_x = float(CUPS[condition][2])
	cup_up = 0.0
	cup_state = Cup.REST
	cup_speed = 0.0
	_fall_v = 0.0
	_land_t = -1.0
	tip = 0.0
	tip_goal = 0.0
	stepped_back = 0.0
	bottle.scale = Vector3.ONE * BOTTLE_SCALE * _appear()
	_pose_bottle()
	_hide_all(smoke.multimesh, PUFFS)
	_hide_all(gas.multimesh, GAS_PUFFS + 2)
	shown_puffs = 0
	shown_pool = 0.0
	cat.stand(home())
	cat.head_tilt = 0.0


## The flame lit again where the cup is now (a start over with the cup in the finger).
func relight() -> void:
	_fade = 1.0
	_out_t = -1.0
	_cheered = false
	shown_flame = FLAME_SCALE
	flame.visible = true
	_hide_all(smoke.multimesh, PUFFS)


func set_long_wick(on: bool) -> void:
	long_wick = on
	wick.scale = Vector3(1.0, (LONG_WICK if on else WICK) / WICK, 1.0)


## Where the cat watches from.
func home() -> Vector3:
	return CAT_BY_BOTTLE if condition == 2 else CAT_HOME


func wick_top() -> Vector3:
	return CANDLE_AT + Vector3(0.0, SAUCER_H + CANDLE_H + (LONG_WICK if long_wick else WICK), 0.0)


static func _cup_rest(i: int) -> Vector3:
	return Vector3(float(CUPS[i][2]), CANDLE_AT.y, CUP_Z)


## The picked cup's middle now (world; its mouth on the table or lifted).
func cup_point() -> Vector3:
	return Vector3(cup_x, CANDLE_AT.y + cup_up, CUP_Z)


# --- the hand --------------------------------------------------------------------------------------

## The finger carries the picked cup: it lifts and follows `x`.
func carry(x: float) -> void:
	cup_state = Cup.HELD
	carry_x = x


## Let go over the candle: the cup comes down over it.
func put_over() -> void:
	cup_state = Cup.DOWN
	_fall_v = 0.0


## Let go anywhere else: the cup goes back to its place.
func put_back() -> void:
	cup_state = Cup.BACK
	_fall_v = 0.0


## The cup has come down over the candle.
func cup_landed() -> bool:
	return cup_state == Cup.DOWN and cup_up <= 0.0 and absf(cup_x - CANDLE_AT.x) < 0.01


## The cup is on its way down over the candle (not yet on the table).
func cup_falling() -> bool:
	return cup_state == Cup.DOWN and not cup_landed()


## The finger tips the bottle to `u` (0 upright .. 1 over the candle).
func hold_tip(u: float) -> void:
	tip_goal = clampf(u, 0.0, 1.0)


func flowing() -> bool:
	return condition == 2 and tip >= FLOW_TIP


## The finished round's look: the flame out (under the picked cup, or the gas pooled round it and the bottle back on the
## table), no smoke.
func finish_pose(m: FireModel) -> void:
	reset()
	if condition < 2:
		cup_x = CANDLE_AT.x
		cup_state = Cup.DOWN
	_fade = 0.0
	_out_t = SMOKE_S + PUFF_LIFE
	_cheered = true
	shown_flame = FLAME_SCALE * 0.3
	advance(0.0, m)


# --- one frame --------------------------------------------------------------------------------------

## Poses everything for `delta` s from the model `m` (its air, the cup, the gas, out or not).
func advance(delta: float, m: FireModel) -> void:
	_t += delta
	_swap_t = minf(_swap_t + delta, SWAP_S)
	if m.is_out():
		_out_t = maxf(_out_t, 0.0) + delta
	_carry(delta)
	_tip(delta, m)
	_flame(delta, m)
	_smoke(m)
	_gas(m)
	_bottle_bubbles()
	_cat(delta, m)


## The flame's size follows the usable air left from the moment the cup is down (no wait, no last-moment drop): full in
## fresh air, a small ember with none left; once out that ember shrinks away to nothing (size and glow together).
func _flame(delta: float, m: FireModel) -> void:
	var life := clampf(m.air(), 0.0, 1.0)
	var want := (LONG_SCALE if long_wick else FLAME_SCALE) * lerpf(EMBER, 1.0, life)
	shown_flame = lerpf(shown_flame, want, clampf(delta * FLAME_FOLLOW, 0.0, 1.0))
	if m.is_out():
		_fade = maxf(0.0, _fade - delta / FADE_S)
	var k := shown_flame * _fade * (2.0 - _fade)
	flame.visible = k > 0.0
	k = maxf(k, 0.001)   # (no zero scale on the node)
	flame.scale = Vector3(k * (1.0 + 0.04 * sin(_t * 8.3)), k, k)
	flame.position = wick_top() - CANDLE_AT - Vector3(0.0, 0.1 * k + 0.01, 0.0)
	flame_material.set_shader_parameter("phase", _t)
	flame_material.set_shader_parameter("starve", 1.0 - life)
	flame_material.set_shader_parameter("wild", 1.0 if long_wick else 0.0)
	flame_material.set_shader_parameter("fade", _fade)


## The picked cup: lifted and following the finger (leaning the way it goes), down over the candle or back to its place
## (it falls the last of the way and gives a small bounce).
func _carry(delta: float) -> void:
	if condition >= 2:
		return
	var cup := cups[condition]
	var rest := _cup_rest(condition)
	var goal_x := cup_x
	match cup_state:
		Cup.HELD:
			goal_x = carry_x
		Cup.DOWN:
			goal_x = CANDLE_AT.x
		Cup.BACK:
			goal_x = rest.x
	var before := cup_x
	if cup_state != Cup.REST:
		cup_x = lerpf(cup_x, goal_x, 1.0 - exp(-FOLLOW_RATE * delta))
		if absf(cup_x - goal_x) < 0.005:
			cup_x = goal_x
	cup_speed = (cup_x - before) / delta if delta > 0.0 else 0.0
	if cup_state == Cup.HELD:
		cup_up = lerpf(cup_up, CUP_HIGH, 1.0 - exp(-LIFT_RATE * delta))
	elif cup_state in [Cup.DOWN, Cup.BACK] and cup_x == goal_x and cup_up > 0.0:
		_fall_v += DOWN_ACCEL * delta
		cup_up = maxf(0.0, cup_up - _fall_v * delta)
		if cup_up <= 0.0:
			_land_t = 0.0
			if cup_state == Cup.BACK:
				cup_state = Cup.REST
	elif cup_state == Cup.BACK and cup_x == goal_x:
		cup_state = Cup.REST
	shown_lean = clampf(-cup_speed * LEAN_PER_SPEED, -LEAN_MAX, LEAN_MAX) if cup_up > 0.0 else 0.0
	cup.position = cup_point()
	cup.rotation = Vector3(0.0, 0.0, shown_lean)
	if _land_t >= 0.0:
		_land_t += delta
	var squash := 0.05 * exp(-_land_t * 7.0) * cos(_land_t * 22.0) if _land_t >= 0.0 else 0.0
	cup.scale = Vector3(1.0 + squash * 0.5, 1.0 - squash, 1.0 + squash * 0.5) * _appear()


## The bottle follows its tip (lifted by the cat's paws and tipped towards the candle); once the flame is out under the gas
## the cat puts it back down.
func _tip(delta: float, m: FireModel) -> void:
	if condition != 2:
		return
	bottle.scale = Vector3.ONE * BOTTLE_SCALE * _appear()
	if m.is_out() and _out_t >= PUT_BACK_S:
		tip_goal = 0.0
	tip = lerpf(tip, tip_goal, 1.0 - exp(-TIP_RATE * delta))
	if absf(tip - tip_goal) < 0.002:
		tip = tip_goal
	_pose_bottle()


func _pose_bottle() -> void:
	var lift := smoothstep(0.0, 0.5, tip)
	bottle.position = BOTTLE_REST.lerp(BOTTLE_HELD, lift)
	bottle.rotation = Vector3(0.0, 0.0, BOTTLE_TIP * tip + 0.03 * tip * sin(_t * 2.3))
	# The liquid stays level: the plane through the axis at the liquid's height when upright, sinking towards the lying
	# bottle's level as it tips.
	var theta := bottle.rotation.z
	shown_level = bottle.position.y + BOTTLE_SCALE * (BOTTLE_LIQUID_H * cos(theta) + LYING_LEVEL * BubbleProps.BODY_R * sin(absf(theta)))
	liquid_material.set_shader_parameter("level", shown_level)


## The bottle's mouth now (world).
func mouth() -> Vector3:
	return bottle.transform * Vector3(0.0, BubbleProps.MOUTH_Y, 0.0)


## The paws on the bottle's body (world, [right paw, left paw] for a cat facing it from the right).
func grip_points() -> Array[Vector3]:
	return [bottle.transform * Vector3(0.0, GRIP_Y, -BubbleProps.BODY_R), bottle.transform * Vector3(0.0, GRIP_Y, BubbleProps.BODY_R)] as Array[Vector3]


## The strand of smoke from the wick once out: small puffs rising in a wavy line, growing and fading; under a cup they
## stop at its top and spread.
func _smoke(m: FireModel) -> void:
	var mm := smoke.multimesh
	var gap := PUFF_LIFE / PUFFS
	var base := wick_top()
	var under := m.covered() and condition < 2
	var ceiling := CANDLE_AT.y + float(CUPS[condition][1]) - 0.08 if under else INF
	var room := float(CUPS[condition][0]) if under else INF
	shown_puffs = 0
	for i in PUFFS:
		var since := _out_t - SMOKE_FROM
		var age := fposmod(since - i * gap, PUFF_LIFE)
		var born := since - age
		if _out_t < SMOKE_FROM or born < 0.0 or born > SMOKE_S:
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		var strength := 1.0 - smoothstep(SMOKE_S * 0.4, SMOKE_S, born)
		var rise := age * 0.42
		var y := base.y + rise
		var spread := 0.0
		if y > ceiling:
			spread = minf((y - ceiling) * 1.2, room - 0.1)
			y = ceiling - 0.02 * sin(age * 3.0)
		var wave := 0.07 * sin(age * 2.6 + born * 1.7) * (0.3 + age)
		var dir := 1.0 if i % 2 == 0 else -1.0
		var pos := Vector3(base.x + wave + spread * dir, y, base.z + 0.03 * sin(age * 3.1 + i))
		var size := 0.04 + 0.05 * age
		if under:
			size = minf(size, maxf(0.04, room - 0.06 - spread))
		var a := SMOKE.a * (1.0 - smoothstep(0.3, 1.0, age / PUFF_LIFE)) * strength * (1.0 - 0.5 * minf(1.0, spread * 6.0))
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(size, size * 1.3, size)), pos))
		mm.set_instance_color(i, Color(SMOKE.r, SMOKE.g, SMOKE.b, a))
		shown_puffs += 1


## The gas: in the bottle (thinning as it pours), falling from the mouth in soft puffs while the bottle is tipped, pooled
## round the candle as high as the model's pool.
func _gas(m: FireModel) -> void:
	var mm := gas.multimesh
	if condition != 2:
		_hide_all(mm, GAS_PUFFS + 2)
		shown_pool = 0.0
		return
	var left := 1.0 - (smoothstep(0.0, GAS_FADE_S, _out_t) if _out_t >= 0.0 else 0.0)
	var poured := m.pool() / FireModel.POOL_TOP
	# Inside the bottle (local (0, 0.62, 0) with the mockup's size), thinner as it is poured out.
	var inside := bottle.transform * Transform3D(Basis.from_scale(Vector3(0.42, 0.55, 0.42)), Vector3(0.0, 0.62, 0.0))
	mm.set_instance_transform(GAS_INSIDE, inside)
	mm.set_instance_color(GAS_INSIDE, Color(GAS.r, GAS.g, GAS.b, 0.6 * (1.0 - 0.5 * poured)))
	var from := mouth()
	var falling := flowing() and not m.is_out()
	var flow_t := _t
	for k in GAS_PUFFS:
		if not falling:
			mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		var u := fposmod(flow_t - k * GAS_PERIOD / GAS_PUFFS, GAS_PERIOD) / GAS_PERIOD
		var side := -1.0 if k % 2 == 0 else 1.0
		var land := CANDLE_AT + Vector3(0.12 * side + 0.05, 0.12, 0.08 * sin(k * 2.1))
		var at := from.lerp(land, u * u * (3.0 - 2.0 * u))
		at.x += 0.08 * sin(u * PI) * side
		mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3(1.0, 0.8, 1.0) * lerpf(0.09, 0.26, u)), at))
		mm.set_instance_color(k, Color(GAS.r, GAS.g, GAS.b, 0.75 * sin(PI * minf(1.0, u * 1.1))))
	shown_pool = minf(m.pool(), POOL_SHOWN)
	if shown_pool <= 0.01:
		mm.set_instance_transform(GAS_POOL, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
		return
	var h := shown_pool
	var size := Vector3(0.55 + h * 0.6, h * 0.7 + 0.03, 0.42 + h * 0.4) * (1.0 + 0.02 * sin(_t * 2.0))
	mm.set_instance_transform(GAS_POOL, Transform3D(Basis.from_scale(size), CANDLE_AT + Vector3(0.0, h * 0.45, 0.0)))
	mm.set_instance_color(GAS_POOL, Color(GAS.r, GAS.g, GAS.b, 0.6 * left + 0.15))


## The bottle's tiny bubbles always rise in the liquid (and never above its level).
func _bottle_bubbles() -> void:
	var mm := bubbles.multimesh
	if condition != 2:
		return
	var top := BOTTLE_LIQUID_H
	shown_bubble_top = -INF
	for i in BOTTLE_BUBBLES:
		var s := _seeds[i]
		var k := fposmod(_t * 0.18 * (0.7 + 0.6 * s.z) + s.z * 7.0, 1.0)
		var r := s.y * (BubbleProps.LIQUID_R - 0.1)
		var a := s.x + 0.4 * sin(_t * 1.7 + s.z * 9.0) * 0.3
		var local := Vector3(cos(a) * r, lerpf(0.1, top + 0.1, k), sin(a) * r)
		var size := (0.5 + 0.6 * s.z) * (0.55 + k * 0.3)
		var world_y := (bottle.transform * local).y
		if world_y > shown_level - 0.01:
			size = 0.0
		else:
			shown_bubble_top = maxf(shown_bubble_top, world_y)
		if i == 0:
			shown_bubble = local
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size), local))


## The cat: it steps back from a flared flame (small hops) and comes back when it is calm; in stage 3 it holds the bottle
## while it is off the table; it cheers once the flame is out (after it has put the bottle down).
func _cat(delta: float, m: FireModel) -> void:
	var holding_bottle := condition == 2 and tip > 0.0
	var want := 1.0 if long_wick and not m.is_out() and not holding_bottle else 0.0
	var was := stepped_back
	stepped_back = move_toward(stepped_back, want, delta * STEP_RATE)
	var away := STEP_BACK * (1.0 if condition == 2 else -1.0)
	var at := home() + away * stepped_back
	if holding_bottle:
		cat.grab(home(), CatActor.facing(home(), bottle.position), grip_points())
	elif stepped_back > 0.0 and stepped_back < 1.0:
		cat.walk(at, CatActor.facing(at, CANDLE_AT), 0.06 * absf(sin(stepped_back * PI * 3.0)))
	elif cat.mode != "free" or stepped_back != was:
		cat.stand(at)
	cat.head_tilt = -0.25 * stepped_back
	if m.is_out() and not _cheered and not holding_bottle:
		_cheered = true
		cat.cheer(true, 2)


static func _hide_all(mm: MultiMesh, count: int) -> void:
	for i in count:
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))


# --- meshes -----------------------------------------------------------------------------------------

static func _candle_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.9
	b.add_cylinder(Transform3D(), SAUCER_R, SAUCER_R + 0.03, SAUCER_H, 20, SAUCER, true, SAUCER.lightened(0.2))
	b.flat = false
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, SAUCER_H, 0.0)), CANDLE_R, CANDLE_R, CANDLE_H, 20, WAX, true, WAX_TOP)
	# A drip of wax down the front.
	b.add_sphere(Transform3D(Basis.from_scale(Vector3(0.6, 1.6, 0.6)), Vector3(0.05, SAUCER_H + CANDLE_H - 0.06, CANDLE_R - 0.01)), 0.03, 4, 8, WAX_TOP)
	return b.commit()


## The wick (local: its foot on the candle's top), WICK long; the long wick scales it.
static func _wick_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	var dark := Color("3a2a20")
	b.add_cylinder(Transform3D(Basis(), Vector3.ZERO), 0.014, 0.011, WICK, 6, dark, true, Color("1c1410"))
	return b.commit()


## A glass cup upside down (local: its mouth on the table at the origin, its closed bottom up at `h`).
static func _cup_mesh(r: float, h: float) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	b.add_cylinder(Transform3D(), r, r - 0.03, h, 24, GLASS, true, GLASS)
	for stripe: Array in [[-0.62, 0.07], [-0.4, 0.035]]:
		var a: float = float(stripe[0]) + PI * 0.5
		var w: float = stripe[1]
		var rr := r + 0.012
		var y0 := h * 0.12
		var y1 := h * 0.85
		var p := [Vector3(cos(a - w) * rr, y0, sin(a - w) * rr), Vector3(cos(a + w) * rr, y0, sin(a + w) * rr), Vector3(cos(a + w) * rr, y1, sin(a + w) * rr), Vector3(cos(a - w) * rr, y1, sin(a - w) * rr)]
		b.add_triangle([p[0], p[1], p[2]], [SHINE, SHINE, SHINE], Vector3.BACK)
		b.add_triangle([p[0], p[2], p[3]], [SHINE, SHINE, SHINE], Vector3.BACK)
	b.add_cylinder(Transform3D(), r + 0.015, r + 0.015, 0.04, 24, GlassCup.RIM, false)
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, h - 0.05, 0.0)), r - 0.02, r - 0.03, 0.05, 24, GlassCup.RIM, true, GlassCup.FOOT_TOP)
	return b.commit()


static func _ball_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	b.add_sphere(Transform3D(), 1.0, 4, 8, Color.WHITE)
	return b.commit()
