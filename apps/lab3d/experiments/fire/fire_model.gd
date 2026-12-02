## The 불이 타려면 spot's model (#165; Curie Island's tenth spot, docs/islands/curie-missions.md 10 and
## curie-lines.md 10): a candle on a saucer, a small or a big glass cup put down over it, or the 거품 풍선 bottle's gas
## poured round it.
##
## The rule the spot teaches: a fire needs something to burn, air and heat; shut the air out and it goes out, more air
## keeps it burning longer; the bubble lab's gas (carbon dioxide, heavier than air) puts it out.
## - Under a cup: the flame uses the oxygen in the cup's air at FLAME_O2_L_PER_S (a candle's flame, about 80 W, uses some
##   5 ml of oxygen a second) and goes out once the oxygen has fallen from O2_START (21 %) to O2_OUT (about 16 %): a cup
##   of `litres` of air feeds it litres * (O2_START - O2_OUT) / FLAME_O2_L_PER_S seconds, so the big cup (2.5 times the
##   air) burns 2.5 times as long. "air" is the share of that usable oxygen left (1 fresh .. 0 none).
## - The bottle's gas: tipped by the candle the gas falls out and pools round it, climbing at POOL_RATE m/s; "air" is the
##   share of the flame still above the gas (1 - a smoothstep from POOL_LOW below the wick's top to POOL_HIGH above it),
##   and the flame goes out when the gas covers the wick.
## - The long wick (the danger the spot shows): the flame flares tall and uses LONG_WICK_DRAW times the oxygen.
##
## Inputs: "cond" (SMALL / BIG / BOTTLE: the condition, kept across reset), "wick" (0 / 1: the long wick), "cover" (0 /
## 1: a cup is down over the candle), "pour" (0 / 1: the gas flows), "air" (0..1), "pool" (m of gas round the candle),
## "burned" (s since the cup went down), "out" (0 / 1).
## Status: READY (burning, nothing done), FLARED (the long wick, uncovered), COVERED (a cup over it, still burning),
## POURING (the gas flows, still burning), OUT (out under a cup, no later than the small cup's time), LASTED (out under a
## cup after burning longer than the small cup does), SMOTHERED (out under the gas).
class_name FireModel
extends EarthModel

const SMALL := 0.0
const BIG := 1.0
const BOTTLE := 2.0
const READY := "ready"
const FLARED := "flared"
const COVERED := "covered"
const POURING := "pouring"
const OUT := "out"
const LASTED := "lasted"
const SMOTHERED := "smothered"
## The statuses where the flame has gone out (a run's result).
const GONE_OUT := [OUT, LASTED, SMOTHERED]
## The air in the small and the big cup (l), the oxygen share of fresh air and the share the flame goes out below, the
## oxygen the flame uses (l/s) and how many times that a long wick's flame uses.
const CUP_LITRES := [0.32, 0.8]
const O2_START := 0.21
const O2_OUT := 0.16
const FLAME_O2_L_PER_S := 0.005
const LONG_WICK_DRAW := 2.0
## The wick's top above the table (m; the props' candle on its saucer) and the gas pool: how fast it climbs (m/s), the
## band round the wick's top over which it chokes the flame (m below and above), the most it climbs (m).
const WICK_TOP := 0.465
const POOL_RATE := 0.085
const POOL_LOW := 0.16
const POOL_HIGH := 0.03
const POOL_TOP := 0.6


func _init() -> void:
	define_input("cond", SMALL)
	define_input("wick", 0.0)
	define_input("cover", 0.0)
	define_input("pour", 0.0)
	define_input("air", 1.0)
	define_input("pool", 0.0)
	define_input("burned", 0.0)
	define_input("out", 0.0)


func set_condition(kind: float) -> void:
	set_start("cond", kind)


func condition() -> float:
	return input("cond")


## The cup picked (0 small, 1 big), -1 for the bottle.
func cup_index() -> int:
	return int(condition()) if condition() != BOTTLE else -1


func set_long_wick(on: bool) -> void:
	set_input("wick", 1.0 if on else 0.0)


func long_wick() -> bool:
	return input("wick") > 0.5


## A cup comes down over the candle (the small or big one: the condition's).
func cover() -> void:
	set_input("cover", 1.0)
	set_input("burned", 0.0)


## The cup is lifted off a candle still burning: fresh air comes back.
func uncover() -> void:
	set_input("cover", 0.0)
	set_input("air", 1.0)


func covered() -> bool:
	return input("cover") > 0.5


## The bottle's gas falls out round the candle (`on`: the bottle is tipped far enough) or stops.
func set_pouring(on: bool) -> void:
	set_input("pour", 1.0 if on else 0.0)


func pouring() -> bool:
	return input("pour") > 0.5


func is_out() -> bool:
	return input("out") > 0.5


func air() -> float:
	return input("air")


func pool() -> float:
	return input("pool")


## Seconds the flame burned under the cup.
func burned() -> float:
	return input("burned")


## Seconds a cup of `litres` of air feeds the flame (a long wick's flame: LONG_WICK_DRAW times faster).
static func burn_seconds(litres: float, long := false) -> float:
	return litres * (O2_START - O2_OUT) / FLAME_O2_L_PER_S / (LONG_WICK_DRAW if long else 1.0)


## Seconds the small cup feeds the usual flame: what "longer than the small cup" means.
static func small_seconds() -> float:
	return burn_seconds(CUP_LITRES[0])


## The flame's air with the gas pool `pool` m high round the candle (1 above it .. 0 under it).
static func air_over_gas(pool_m: float) -> float:
	return 1.0 - smoothstep(WICK_TOP - POOL_LOW, WICK_TOP + POOL_HIGH, pool_m)


func animating() -> bool:
	return not is_out() and ((covered() and cup_index() >= 0) or pouring())


func step(dt: float) -> void:
	if is_out():
		return
	if covered() and cup_index() >= 0:
		set_input("burned", burned() + dt)
		set_input("air", maxf(0.0, air() - dt / burn_seconds(CUP_LITRES[cup_index()], long_wick())))
	elif pouring():
		set_input("pool", minf(POOL_TOP, pool() + POOL_RATE * dt))
		set_input("air", air_over_gas(pool()))
	if air() <= 0.0:
		set_input("out", 1.0)


## The round's finished look: the flame out by the condition's way (a cup down over it after its time, the gas pooled
## over the wick).
func finish() -> void:
	reset()
	if cup_index() >= 0:
		cover()
		set_input("burned", burn_seconds(CUP_LITRES[cup_index()]))
	else:
		set_input("pool", POOL_TOP)
	set_input("air", 0.0)
	set_input("out", 1.0)


func status() -> String:
	if is_out():
		if pool() > 0.0:
			return SMOTHERED
		return LASTED if burned() > small_seconds() + 1e-6 else OUT
	if covered():
		return COVERED
	if pouring():
		return POURING
	return FLARED if long_wick() else READY
