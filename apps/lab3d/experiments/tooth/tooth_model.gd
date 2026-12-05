## The 이 지키기 spot's model (#163, 2026-12-01; Curie Island's eighth spot,
## docs/islands/curie-missions.md 8 and curie-lines.md 8): an egg's shell dropped in a cup of vinegar or of
## a sour drink, with fluoride toothpaste on it or without.
##
## The rule the spot teaches: a tooth's enamel is a hard mineral (calcium phosphate) and so is an egg's
## shell (calcium carbonate: the same kind of material, so the shell stands in for the tooth). An acid
## eats it: where the acid touches the shell it makes a gas (bubbles) and the shell loses its hardness
## and goes soft. The drinks we drink hold acid too (juice and fizzy drinks), only weaker than vinegar.
## Fluoride toothpaste is what the dentist asks us to brush with: the fluoride makes the surface
## resist the acid, so the shell hardly changes. (The shell is the stand-in; the guardian's note says
## so.)
## - Vinegar (about 5 % acetic acid, pH about 2.4) softens a shell in about a day (SOFT_DAYS_VINEGAR:
##   the "naked egg" experiment's overnight soak); a juice or fizzy drink (pH about 2.5-3.5) is the
##   weaker acid and takes about twice as long (SOFT_DAYS_DRINK). Softness grows steadily with the time
##   (0 hard .. 1 soft): a rule of one rate a day, not a chemistry model.
## - Fluoride toothpaste (about 1 000-1 450 ppm fluoride) holds the acid back: the shell is softened at
##   only FLUORIDE_LEFT (a tenth) of the rate, so in the day the plain shell goes soft it is still firm.
## - The time runs (FastClock, the plan's decision 1, 안 A) from the moment the shell is put in the cup
##   until the plain shell in that cup would be soft (a fair comparison: the same time, with and without
##   toothpaste): a day in vinegar, two in the drink. A night goes by in it (the moon stamps).
## - The pace: a day is DAY_S play seconds.
##
## Inputs: "acid" (VINEGAR / DRINK: the cup, kept across reset), "paste" (0 none / 1 fluoride: the
## toothpaste, kept), "spot" (OUT: the shell on the table; IN: in the cup). The time is the model's
## FastClock (`clock`); `soft` (0..1) grows while it runs and the acid works.
##
## Its status names what the stages judge: "ready" (not in the cup yet), "soaking" (the time runs, or
## stopped half way), and once the time stopped by itself: "soft" (the shell went soft: stages 1-2) or
## "firm" (it held: stage 3). No number is shown: the lab draws the shell.
class_name ToothModel
extends EarthModel

const OUT := 0.0
const IN := 1.0
const VINEGAR := 0.0
const DRINK := 1.0
## pH values for the guardian's note (content/locale/ko/experiments/tooth.json note.learn): the vinegar's 2.4, the middle of
## the drinks' 2.5~3.5, and the enamel's 5.5 (it starts to dissolve below it). tests/tooth_checks.gd keeps the note in step.
const VINEGAR_PH := 2.4
const DRINK_PH := 3.0
const CRITICAL_PH := 5.5
## Days for the plain shell to go soft in vinegar and in a sour drink.
const SOFT_DAYS_VINEGAR := 1.0
const SOFT_DAYS_DRINK := 2.0
## The share of the acid's rate the shell still feels under fluoride toothpaste.
const FLUORIDE_LEFT := 0.1
## Play seconds of a day.
const DAY_S := 8.0
## The shell is soft at SOFT_AT; once the time is over it counts as soft from FIRM_BELOW, below that as firm.
const SOFT_AT := 1.0
const FIRM_BELOW := 0.5
## Puppy's "keep watching" line can come once this many days went by (the plain shell is still working).
const HINT_DAYS := 0.3
const EPS := 1e-6

var clock := FastClock.new()
## How soft the shell is: 0 hard .. 1 soft.
var soft := 0.0


func _init() -> void:
	define_input("acid", VINEGAR)
	define_input("paste", 0.0)
	define_input("spot", OUT)
	clock.day_s = DAY_S


## The condition: the cup's acid (VINEGAR or DRINK; kept across reset()).
func set_acid(acid: float) -> void:
	set_start("acid", acid)


## The condition: fluoride toothpaste on the shell or not (kept across reset()).
func set_paste(on: bool) -> void:
	set_start("paste", 1.0 if on else 0.0)


func acid() -> float:
	return input("acid")


func has_paste() -> bool:
	return input("paste") > 0.5


func in_cup() -> bool:
	return input("spot") > 0.5


## Days for the plain shell to go soft in `acid`.
static func soft_days(acid_now: float) -> float:
	return SOFT_DAYS_DRINK if acid_now == DRINK else SOFT_DAYS_VINEGAR


## The softness gained a day now (0 out of the cup): the acid's rate, held back by fluoride.
func rate() -> float:
	if not in_cup():
		return 0.0
	return (FLUORIDE_LEFT if has_paste() else 1.0) / soft_days(acid())


## How hard the acid bubbles now, 0..1 (vinegar fully; the weaker drink half as much; fluoride a tenth;
## none out of the cup, while the time is stopped, or once the shell is soft). What the lab draws as bubbles.
func fizz() -> float:
	if not in_cup() or not clock.running or soft >= SOFT_AT - EPS:
		return 0.0
	return rate() * SOFT_DAYS_VINEGAR


# --- the shell -------------------------------------------------------------------------------------

## The shell is put in the cup: the time runs from now until the plain shell would be soft.
func place_in() -> void:
	set_input("spot", IN)
	clock.until = maxf(soft_days(acid()), clock.days)
	clock.start()


## The shell is picked up: the time stops where it is (it goes on when it is put in the cup again).
func lift() -> void:
	clock.stop()


## The shell is back on the table (picked up and let go away from the cup): no time.
func place_out() -> void:
	set_input("spot", OUT)
	clock.stop()


## The time ran to its stop: the result is in.
func finished() -> bool:
	return clock.started and not clock.running and clock.days >= clock.until - EPS


# --- the run ----------------------------------------------------------------------------------------

## Every input back to its start (the cup and the toothpaste stay), the shell hard on the table, the
## clock to the first morning.
func reset() -> void:
	super()
	clock.reset()
	soft = 0.0


## The round is done: the fluoride shell in the vinegar after the day, firm, the time stopped (what a
## finished spot shows: not the bare start).
func finish_pose() -> void:
	reset()
	set_input("acid", VINEGAR)
	set_input("paste", 1.0)
	set_input("spot", IN)
	clock.started = true
	clock.days = SOFT_DAYS_VINEGAR
	clock.until = clock.days
	soft = rate() * clock.days


func animating() -> bool:
	return super() or clock.running


func step(dt: float) -> void:
	super(dt)
	var days := clock.advance(dt)
	if days > 0.0:
		soft = minf(soft + days * rate(), 1.0)
		if not clock.running and soft > SOFT_AT - 1e-4:
			soft = SOFT_AT   # (the last step lands on the goal exactly)


## The judged result is in, or the plain shell has been working long enough for Puppy's "watch" line.
func decided() -> bool:
	if finished():
		return true
	return clock.started and in_cup() and not has_paste() and clock.days >= HINT_DAYS


func status() -> String:
	if not clock.started:
		return "ready"
	if not finished():
		return "soaking"
	return "soft" if soft >= FIRM_BELOW else "firm"
