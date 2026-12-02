## The 녹슨 쇠 spot's model (#166, 2026-12-02; Curie Island's eleventh spot,
## docs/islands/curie-missions.md 11 and curie-lines.md 11): an iron nail dropped in a bowl that is dry, holds
## water, or holds salt water, bare or with oil on it.
##
## The rule the spot teaches: iron meets water and the oxygen in it (or in the air) and slowly turns into rust
## (iron oxide), a red-brown crumbly powder. Salt in the water carries the current between the iron and the
## oxygen more easily (the water conducts better) and so speeds the rusting up: sea air is salty, which is why
## things near the sea rust fast. A coat of oil (or paint) keeps the water and the air off the iron, so it
## hardly rusts. A dry bowl has no water: nothing happens.
## - Dry: no rust. Water: the nail rusts through in WATER_DAYS (a rule of one rate a day, not a chemistry
##   model); salt water: about twice as fast (SALT_DAYS). Oil leaves OIL_LEFT of the bare nail's rate.
## - The time runs (FastClock, the plan's decision 1, 안 A) from the moment the nail is put in the bowl until
##   the bare nail in that bowl would be rusted through (a fair comparison: the same time with and without oil);
##   in the dry bowl as long as the water takes, so that "nothing happened" had its time too. A night goes by
##   in it (the moon stamps): one in the salt water, two in the water.
## - The pace: a day is DAY_S play seconds.
##
## Inputs: "bowl" (DRY / WATER / SALT: kept across reset), "oil" (0 bare / 1 oiled: kept), "spot" (OUT: the nail on
## the table; IN: in the bowl). The time is the model's FastClock (`clock`); `rust` (0..1) grows while it runs.
##
## Its status names what the stages judge: "ready" (not in the bowl yet), "soaking" (the time runs, or stopped
## half way) and once the time stopped by itself: "rusty" (the nail rusted over the two nights the water takes:
## stage 1), "quick" (it rusted within the one night the salt water takes: stage 2) or "clean" (it did not: the
## dry bowl, the oiled nail: stage 3). No number is shown: the lab draws the nail.
class_name RustModel
extends EarthModel

const OUT := 0.0
const IN := 1.0
const DRY := 0.0
const WATER := 1.0
const SALT := 2.0
const BARE := 0.0
const OILED := 1.0
## Days for a bare nail to rust through in water and in salt water (a rule: salt about doubles the rate).
const WATER_DAYS := 2.0
const SALT_DAYS := 1.0
## The share of the bare nail's rate an oiled nail still feels.
const OIL_LEFT := 0.06
## Play seconds of a day.
const DAY_S := 6.0
## Once the time is over the nail counts as rusted from RUSTY_FROM (a share of a rusted-through nail); a result
## in at most QUICK_DAYS (the one night of the salt water) is a quick one.
const RUSTY_FROM := 0.5
const QUICK_DAYS := 1.0
const EPS := 1e-6
## The statuses (what the stages judge on and the lab's card reads).
const READY := "ready"
const SOAKING := "soaking"
const RUSTY := "rusty"
const QUICK := "quick"
const CLEAN := "clean"

var clock := FastClock.new()
## How rusty the nail is: 0 shining .. 1 rusted through.
var rust := 0.0


func _init() -> void:
	define_input("bowl", WATER)
	define_input("oil", BARE)
	define_input("spot", OUT)
	clock.day_s = DAY_S


## The condition: what the bowl holds (DRY, WATER or SALT; kept across reset()).
func set_bowl(bowl: float) -> void:
	set_start("bowl", bowl)


## The condition: oil on the nail or not (kept across reset()).
func set_oil(on: bool) -> void:
	set_start("oil", OILED if on else BARE)


func bowl() -> float:
	return input("bowl")


func oiled() -> bool:
	return input("oil") > 0.5


func in_bowl() -> bool:
	return input("spot") > 0.5


## Days for a bare nail to rust through in `bowl_now` (the dry bowl never does: it is watched as long as the water).
static func rust_days(bowl_now: float) -> float:
	return SALT_DAYS if bowl_now == SALT else WATER_DAYS


## The rust gained a day now: 0 out of the bowl and in the dry one, else the bowl's rate held back by the oil.
func rate() -> float:
	if not in_bowl() or bowl() == DRY:
		return 0.0
	return (OIL_LEFT if oiled() else 1.0) / rust_days(bowl())


# --- the nail ---------------------------------------------------------------------------------------

## The nail is put in the bowl: the time runs from now until the bare nail would be rusted through.
func place_in() -> void:
	set_input("spot", IN)
	clock.until = maxf(rust_days(bowl()), clock.days)
	clock.start()


## The nail is picked up: the time stops where it is (it goes on when it is put in the bowl again).
func lift() -> void:
	clock.stop()


## The nail is back on the table (picked up and let go away from the bowl): no time.
func place_out() -> void:
	set_input("spot", OUT)
	clock.stop()


## The time ran to its stop: the result is in.
func finished() -> bool:
	return clock.started and not clock.running and clock.days >= clock.until - EPS


# --- the run ----------------------------------------------------------------------------------------

## Every input back to its start (the bowl and the oil stay), the nail on the table, the clock to the first morning.
func reset() -> void:
	super()
	clock.reset()
	rust = 0.0


## The round is done: the oiled nail in the salt water after its night, still shining, the time stopped (what a
## finished spot shows: not the bare start).
func finish_pose() -> void:
	reset()
	set_input("bowl", SALT)
	set_input("oil", OILED)
	set_input("spot", IN)
	clock.started = true
	clock.days = SALT_DAYS
	clock.until = clock.days
	rust = rate() * clock.days


func animating() -> bool:
	return super() or clock.running


func step(dt: float) -> void:
	super(dt)
	var days := clock.advance(dt)
	if days > 0.0:
		rust = minf(rust + days * rate(), 1.0)


func status() -> String:
	if not clock.started:
		return READY
	if not finished():
		return SOAKING
	if rust < RUSTY_FROM:
		return CLEAN
	return QUICK if clock.days <= QUICK_DAYS + EPS else RUSTY
