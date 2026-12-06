## The 비누로 손 씻기 spot's model (#161, 2026-12-01; Curie Island's sixth spot, docs/islands/curie-missions.md 6
## and curie-lines.md 6): a dirty hand rubbed under running water, with water only or with soap.
##
## The rule the spot teaches (curie-lines.md 6): water and oil do not mix; soap joins them.
## - Soil (dirt that mixes with water) comes off with water alone: SOIL_S seconds of rubbing.
## - Oil (the butter) does not mix with water: with water only it stays, however long the hand is rubbed.
##   Soap's grains hold on to the oil with one end and to the water with the other, so the oil is washed
##   off with the water (an emulsion): OIL_S seconds of rubbing with soap.
## - Germs (bacteria) cling to the skin's own oil. Rubbed with soap they come off in GERM_S seconds: the
##   handwashing advice (WHO, CDC) is to rub the lathered hands for at least 20 seconds (about two
##   "Happy Birthday"s: "노래 한 곡만큼"). Water alone takes off some (WATER_GERM_FLOOR of them stay).
## The lab shows the washing PLAY_FAST times faster (one second of rubbing in the lab is PLAY_FAST
## seconds of washing), so the germs take GERM_S / PLAY_FAST seconds of rubbing; stopping before leaves
## germs on the hand.
##
## Rubbing is told by the lab (SoapLab: the finger moves the hand left and right fast enough); the model
## only counts the seconds it lasts.
##
## Inputs: "wash" (WATER or SOAP: the condition), "hand" (SOIL, BUTTER, GERMS: what is on the hand, the
## stage's place), "soil" / "oil" / "germs" (how much of it is left, 1 .. 0), "rubbing" (0 / 1: the hand is
## being rubbed now), "scrub" (seconds of washing rubbed this run, the lab's seconds times PLAY_FAST),
## "touched" (0 / 1: rubbed this run) and "time" (play seconds rubbed this run).
##
## Its status names what the stages judge: "ready" (not rubbed yet), "rubbing" (being rubbed, something
## still on the hand), then by the hand: SOIL "clean" / "dirty", BUTTER "oil_gone" / "greasy", GERMS
## "germ_free" / "germy". No number is shown on the screen.
class_name SoapModel
extends EarthModel

const WATER := 0.0
const SOAP := 1.0
const SOIL := 0.0
const BUTTER := 1.0
const GERMS := 2.0
## Seconds of rubbing (real washing) each comes off in: soil with water (or soap), the butter's oil with
## soap, the germs with soap (the WHO and CDC's "at least 20 seconds"). Soil still comes off first, but
## not at once: 8.8 s is 2.2 s of play, long enough to see the smears fade (2026-12-06: at 5 s, 1.25 s of
## play, they were gone almost the moment the rub began).
const SOIL_S := 8.8
const OIL_S := 10.0
const GERM_S := 20.0
## What share of the germs water alone leaves on the hand (rinsing takes off only the loose ones).
const WATER_GERM_FLOOR := 0.5
## The lab's washing runs this many times faster than real washing.
const PLAY_FAST := 4.0


func _init() -> void:
	define_input("wash", WATER)
	define_input("hand", SOIL)
	define_input("soil", 1.0)
	define_input("oil", 1.0)
	define_input("germs", 1.0)
	define_input("rubbing", 0.0)
	define_input("scrub", 0.0)
	define_input("touched", 0.0)
	define_input("time", 0.0)
	set_hand(SOIL)


# --- conditions -----------------------------------------------------------------------------------

## Water only or soap, kept across reset().
func set_wash(kind: float) -> void:
	set_start("wash", kind)


func soap() -> bool:
	return input("wash") >= SOAP


## What is on the hand (the stage's place), kept across reset(). Only that dirt is on it.
func set_hand(kind: float) -> void:
	set_start("hand", kind)
	set_start("soil", 1.0 if kind == SOIL else 0.0)
	set_start("oil", 1.0 if kind == BUTTER else 0.0)
	set_start("germs", 1.0 if kind == GERMS else 0.0)


func hand() -> float:
	return input("hand")


# --- the textbook part ----------------------------------------------------------------------------

## How long (s of real washing) dirt `what` ("soil", "oil", "germs") takes to come off with `wash`; INF:
## never (oil does not mix with water).
static func seconds_to_clean(what: String, wash: float) -> float:
	match what:
		"soil":
			return SOIL_S
		"oil":
			return OIL_S if wash >= SOAP else INF
		"germs":
			return GERM_S
	return INF


## The least share of dirt `what` that rubbing with `wash` leaves (water leaves half the germs).
static func floor_of(what: String, wash: float) -> float:
	if what == "germs" and wash < SOAP:
		return WATER_GERM_FLOOR
	return 0.0 if seconds_to_clean(what, wash) < INF else 1.0


# --- the hand -------------------------------------------------------------------------------------

## The lab says the hand is being rubbed now (or not).
func set_rubbing(on: bool) -> void:
	set_input("rubbing", 1.0 if on else 0.0)
	if on:
		set_input("touched", 1.0)


func rubbing() -> bool:
	return input("rubbing") > 0.5


func touched() -> bool:
	return input("touched") > 0.5


func animating() -> bool:
	return rubbing()


func step(dt: float) -> void:
	if not rubbing():
		return
	set_input("time", input("time") + dt)
	var washed := dt * PLAY_FAST
	set_input("scrub", input("scrub") + washed)
	for what: String in ["soil", "oil", "germs"]:
		var left := input(what)
		var floor_share := floor_of(what, input("wash"))
		if left <= floor_share:
			continue
		set_input(what, maxf(floor_share, left - washed / seconds_to_clean(what, input("wash"))))


# --- the result -----------------------------------------------------------------------------------

## The dirt of the stage's hand still on it (1 .. 0).
func left() -> float:
	match hand():
		BUTTER:
			return input("oil")
		GERMS:
			return input("germs")
	return input("soil")


func clean() -> bool:
	return left() <= 0.0


## The run has its result: rubbed, and the hand clean or the rubbing stopped.
func decided() -> bool:
	return touched() and (clean() or not rubbing())


func status() -> String:
	if not touched():
		return "ready"
	if rubbing() and not clean():
		return "rubbing"
	match hand():
		BUTTER:
			return "oil_gone" if clean() else "greasy"
		GERMS:
			return "germ_free" if clean() else "germy"
	return "clean" if clean() else "dirty"
