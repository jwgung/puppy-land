## The 불꽃 색 spot's model (#167; Curie Island's twelfth spot, the big scene, docs/islands/curie-missions.md 12 and
## curie-lines.md 12): a powder tipped from a long spoon into the rainbow lighthouse's fire.
##
## The rule the spot teaches (the flame test): every substance gives off light of its own colour when it is heated in a
## flame, so the colour tells what is in it. Table salt's sodium shines yellow (its D line, 589 nm), copper green (about
## 522 nm) and strontium, the red of fireworks, red (its bands about 650 nm). The colour of a powder's flame is the colour
## band its light's wavelength falls in (hue_of_nm: the usual bands of the visible spectrum), not a table of colours.
##
## The three stages are three tasks (the stage's, kept across reset like a condition):
## - CHANGE (stage 1): the fire burns orange (wood); a powder poured in turns it to its own colour.
## - GUESS (stage 2): the fire burns with a hidden powder's colour (MYSTERY: copper, green); the child pours the powder
##   that makes that colour. The same colour again is a match, another colour is not.
## - ORDER (stage 3): yellow, green, red in turn (SEQUENCE). Each right powder counts one more; a wrong one starts the
##   order again from the first colour. All three in order light the lighthouse.
##
## Inputs: "cond" (SALT / COPPER / FIREWORK: the powder on the spoon, kept across reset), "task" (CHANGE / GUESS / ORDER:
## kept), "pour" (0 / 1: a powder is on its way into the fire), "hue" (the flame's colour now: Hue), "poured" (0 / 1: a
## powder has landed this run), "step" (ORDER: how many of SEQUENCE are in so far), "wrong" (0 / 1: ORDER: the last powder
## broke the order).
## Status: READY (nothing landed yet), POURING (a powder on its way), YELLOW / GREEN / RED (CHANGE: the flame's colour),
## MATCHED / UNMATCHED (GUESS), ORDERING (ORDER: right so far, not all three), LIT (ORDER: all three in order), WRONG
## (ORDER: out of order). The model has no clock: the lab shows each change happen.
class_name FlameModel
extends EarthModel

## The powders (the condition buttons).
const SALT := 0.0
const COPPER := 1.0
const FIREWORK := 2.0
## The stages' tasks.
const CHANGE := 0.0
const GUESS := 1.0
const ORDER := 2.0
## The flame's colours.
enum Hue { ORANGE, YELLOW, GREEN, RED }
## The light each powder gives off in a flame (nm): sodium's D line, copper's green line, strontium's red bands.
const LINE_NM := {SALT: 589.0, COPPER: 521.8, FIREWORK: 650.0}
## The visible spectrum's colour bands (nm, the usual lower edges): green from 495, yellow from 570, orange from 590,
## red from 620 to 750.
const GREEN_FROM_NM := 495.0
const YELLOW_FROM_NM := 570.0
const ORANGE_FROM_NM := 590.0
const RED_FROM_NM := 620.0
const RED_TO_NM := 750.0
## Stage 2's hidden powder and stage 3's order.
const MYSTERY := COPPER
const SEQUENCE := [SALT, COPPER, FIREWORK]
## The statuses (what the stages judge on and the lab's cards read).
const READY := "ready"
const POURING := "pouring"
const YELLOW := "yellow"
const GREEN := "green"
const RED := "red"
const MATCHED := "matched"
const UNMATCHED := "unmatched"
const ORDERING := "ordering"
const LIT := "lit"
const WRONG := "wrong"
## The statuses a landed powder ends in (the run has its result).
const RESULTS := [YELLOW, GREEN, RED, MATCHED, UNMATCHED, ORDERING, LIT, WRONG]


func _init() -> void:
	define_input("cond", SALT)
	define_input("task", CHANGE)
	define_input("pour", 0.0)
	define_input("hue", Hue.ORANGE)
	define_input("poured", 0.0)
	define_input("step", 0.0)
	define_input("wrong", 0.0)


## The powder on the spoon (kept across reset).
func set_condition(powder: float) -> void:
	set_start("cond", powder)


func condition() -> float:
	return input("cond")


## The stage's task (kept across reset); the fire starts orange, or in the hidden powder's colour for GUESS.
func set_task(task: float) -> void:
	set_start("task", task)
	set_start("hue", hue_of(MYSTERY) if task == GUESS else Hue.ORANGE)


func task() -> float:
	return input("task")


## The colour band light of `nm` nanometres falls in (ORANGE for none of the three: a wood fire's glow).
static func hue_of_nm(nm: float) -> Hue:
	if nm >= GREEN_FROM_NM and nm < YELLOW_FROM_NM:
		return Hue.GREEN
	if nm >= YELLOW_FROM_NM and nm < ORANGE_FROM_NM:
		return Hue.YELLOW
	if nm >= RED_FROM_NM and nm <= RED_TO_NM:
		return Hue.RED
	return Hue.ORANGE


## The flame colour `powder` gives (its light's colour band).
static func hue_of(powder: float) -> Hue:
	return hue_of_nm(float(LINE_NM[powder]))


## The flame's colour now.
func hue() -> Hue:
	return int(input("hue")) as Hue


## A powder is on its way (`on`: the spoon tips) or not any more.
func set_pouring(on: bool) -> void:
	set_input("pour", 1.0 if on else 0.0)


func pouring() -> bool:
	return input("pour") > 0.5


## The powder on the spoon lands in the fire: the flame takes its colour; in ORDER it counts one more when it is the
## next of SEQUENCE, else the order starts again from the first colour.
func land() -> void:
	var powder := condition()
	set_input("poured", 1.0)
	set_input("hue", hue_of(powder))
	if task() != ORDER:
		return
	var next := int(input("step"))
	if next < SEQUENCE.size() and powder == float(SEQUENCE[next]):
		set_input("step", next + 1.0)
		set_input("wrong", 0.0)
	else:
		set_input("step", 0.0)
		set_input("wrong", 1.0)


func poured() -> bool:
	return input("poured") > 0.5


## How many of SEQUENCE are in so far (ORDER).
func step_count() -> int:
	return int(input("step"))


## The round's finished look: the three powders in order, the lighthouse lit (the condition kept for the next reset).
func finish() -> void:
	set_task(ORDER)
	reset()
	for powder: float in SEQUENCE:
		set_input("cond", powder)
		land()


func status() -> String:
	if pouring():
		return POURING
	if not poured():
		return READY
	match task():
		GUESS:
			return MATCHED if hue() == hue_of(MYSTERY) else UNMATCHED
		ORDER:
			if input("wrong") > 0.5:
				return WRONG
			return LIT if step_count() >= SEQUENCE.size() else ORDERING
	match hue():
		Hue.YELLOW:
			return YELLOW
		Hue.GREEN:
			return GREEN
		Hue.RED:
			return RED
	return READY
