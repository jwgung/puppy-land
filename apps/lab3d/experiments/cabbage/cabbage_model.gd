## The 신 것과 미끈한 것 spot's model (#162, 2026-12-01; Curie Island's seventh spot,
## docs/islands/curie-missions.md 7): drops of vinegar, lemon, soapy water or baking soda into a cup of purple
## red-cabbage water, and the colour the water goes.
##
## The rule the spot teaches (curie-lines.md 7): red-cabbage water goes red with something sour (an acid), green with
## something slippery (the opposite of an acid, a base), and back to purple when the two are mixed right (they cancel).
## The model is the textbook's, in numbers the screen never shows (the colour only):
## - The cup holds CUP_L of water. A press (drop()) adds one dose of the picked thing (DOSES, in mmol, the
##   bottles' strengths a drop of: vinegar is 5 % acetic acid, 0.83 mmol per mL; lemon juice about 5.5 % citric acid,
##   0.28 mmol per mL; soap a weak alkali of pH 10; baking soda a 0.4 M solution of sodium bicarbonate).
## - The pH comes from the charge balance of the water (pH()): H+ + Na+ = OH- + the acids' anions + the carbonate left
##   over, solved for the hydrogen ion: acetic acid (pKa 4.76) and citric acid (3.13, 4.76, 6.40) are weak acids that
##   buffer, soap's alkali is a strong base, and baking soda (carbonic acid pKa 6.35 and 10.33) eats an acid up to its
##   amount and bubbles carbon dioxide away (the fizz: it does not stay as carbonic acid), what is left over keeps the
##   water at about pH 8.3.
## - The colour of red-cabbage juice (anthocyanin): red at about pH 2 to 3, reddish purple around 4, purple 5 to 7 (violet at
##   6, purple-blue at 7), blue at 8, blue-green at 10 and green at 12 (the textbook chart). The game's three colours are
##   RED_MAX (red below), PURPLE_MIN..PURPLE_MAX (purple) and GREEN_MIN (green from there: baking soda's water is about pH 8.3
##   and goes blue-green, which the game calls the green side); between them the water is pink or blue (status "pink" and
##   "blue", never judged).
##
## Inputs: "substance" (the condition: 0 vinegar, 1 lemon, 2 soap, 3 soda), "site" (the stage's cup: FRESH purple water,
## or RED water with two vinegar's worth of acid in it that baking soda is to bring back), the cup's contents
## "acetic", "citric", "soap" and "soda" (mmol), "drops" (presses in this run, "sour" and "slippery" of them), and the colour on its way: "from" and "to"
## (pH) and "mix" (0..1). A press starts a mix from the pH shown now to the pH it makes; the colour goes MIX_S play seconds
## (animating()). reset() puts the cup back as the site says, the picked thing kept.
##
## Its status names what the stages judge: "ready" (nothing dropped yet), "mixing" (the colour is on its way), "red",
## "pink", "purple", "blue", "green" (the colour the water settled to). No number is shown.
class_name CabbageModel
extends EarthModel

const VINEGAR := 0.0
const LEMON := 1.0
const SOAP := 2.0
const SODA := 3.0
const FRESH := 0.0
const RED := 1.0
## The picked things' ids, in the order of their numbers (the lab maps the control's option ids to them).
const IDS := ["vinegar", "lemon", "soap", "soda"]
## The cup's water (L).
const CUP_L := 0.1
## What one press adds (mmol): acetic acid, citric acid, alkali (OH-), sodium bicarbonate.
const DOSES := {VINEGAR: {"acetic": 0.83}, LEMON: {"citric": 0.28}, SOAP: {"soap": 0.01}, SODA: {"soda": 0.4}}
## The red water of the RED site: two vinegars' worth of acetic acid.
const RED_START_ACETIC := 1.66
## The acids' and carbonic acid's constants (the pKa of each proton) and water's ion product.
const PKA_ACETIC := 4.76
const PKA_CITRIC := [3.13, 4.76, 6.40]
const PKA_CARBONIC := [6.35, 10.33]
const KW := 1.0e-14
## The colours' pH: red below RED_MAX, purple from PURPLE_MIN to PURPLE_MAX, green from GREEN_MIN (see the top).
const RED_MAX := 4.5
const PURPLE_MIN := 5.5
const PURPLE_MAX := 7.5
const GREEN_MIN := 8.2
## Play seconds a press's colour takes to settle.
const MIX_S := 1.2

## What the water looks like at a pH: [pH, colour] stops (the textbook chart: red, reddish purple, purple, violet, blue,
## blue-green, green), the colour between two a straight blend.
const STOPS := [
	[2.0, Color("e0314a")], [3.0, Color("e4364e")], [4.5, Color("d9477f")], [5.5, Color("a455c9")],
	[7.0, Color("8a4fc9")], [7.6, Color("6a62d6")], [8.0, Color("3f8fd0")], [8.4, Color("3dbd9a")],
	[9.5, Color("45c45c")], [12.0, Color("7cd043")],
]


func _init() -> void:
	define_input("substance", VINEGAR)
	define_input("site", FRESH)
	define_input("acetic", 0.0)
	define_input("citric", 0.0)
	define_input("soap", 0.0)
	define_input("soda", 0.0)
	define_input("drops", 0.0)
	define_input("sour", 0.0)
	define_input("slippery", 0.0)
	define_input("from", 7.0)
	define_input("to", 7.0)
	define_input("mix", 1.0)


## The pH of a cup holding these mmol (the charge balance, solved by halving: the balance only falls as the pH rises).
static func ph_of(acetic: float, citric: float, soap: float, soda: float) -> float:
	var ca := acetic / 1000.0 / CUP_L
	var cc := citric / 1000.0 / CUP_L
	var sodium := (soda + soap) / 1000.0 / CUP_L
	# Baking soda eats the acid first (its carbon dioxide bubbles away); only what is left over stays as carbonate.
	var acid_eq := acetic + 3.0 * citric
	var left := maxf(0.0, soda - maxf(0.0, acid_eq - soap)) / 1000.0 / CUP_L
	var ka := pow(10.0, -PKA_ACETIC)
	var k1: float = pow(10.0, -PKA_CITRIC[0])
	var k2: float = pow(10.0, -PKA_CITRIC[1])
	var k3: float = pow(10.0, -PKA_CITRIC[2])
	var kc1: float = pow(10.0, -PKA_CARBONIC[0])
	var kc2: float = pow(10.0, -PKA_CARBONIC[1])
	var low := -1.0
	var high := 15.0
	for i in 80:
		var mid := (low + high) * 0.5
		var h := pow(10.0, -mid)
		var acetate := ca * ka / (ka + h)
		var citrate := cc * (k1 * h * h + 2.0 * k1 * k2 * h + 3.0 * k1 * k2 * k3) / (h * h * h + k1 * h * h + k1 * k2 * h + k1 * k2 * k3)
		var carbonate := left * (kc1 * h + 2.0 * kc1 * kc2) / (h * h + kc1 * h + kc1 * kc2)
		if h + sodium - KW / h - acetate - citrate - carbonate > 0.0:
			low = mid
		else:
			high = mid
	return (low + high) * 0.5


## The colour the water shows at `ph`.
static func colour_of(ph: float) -> Color:
	if ph <= STOPS[0][0]:
		return STOPS[0][1]
	for i in range(1, STOPS.size()):
		if ph <= STOPS[i][0]:
			var a: Array = STOPS[i - 1]
			var b: Array = STOPS[i]
			return (a[1] as Color).lerp(b[1], (ph - float(a[0])) / (float(b[0]) - float(a[0])))
	return STOPS[STOPS.size() - 1][1]


## The colour's name for a pH: "red", "pink", "purple", "blue" or "green".
static func band_of(ph: float) -> String:
	if ph < RED_MAX:
		return "red"
	if ph < PURPLE_MIN:
		return "pink"
	if ph <= PURPLE_MAX:
		return "purple"
	return "green" if ph >= GREEN_MIN else "blue"


## The picked thing: 0 vinegar, 1 lemon, 2 soap, 3 soda (kept across reset()).
func set_substance(substance: float) -> void:
	set_start("substance", substance)


func substance() -> float:
	return input("substance")


## The stage's cup (FRESH or RED), kept across reset(): the contents the run starts with.
func set_site(site: float) -> void:
	set_start("site", site)
	set_start("acetic", RED_START_ACETIC if site == RED else 0.0)
	set_start("citric", 0.0)
	set_start("soap", 0.0)
	set_start("soda", 0.0)
	var ph := ph_now()
	set_start("from", ph)
	set_start("to", ph)


func site() -> float:
	return input("site")


## The pH of the cup's contents now (not the colour on its way).
func ph_now() -> float:
	return ph_of(input("acetic"), input("citric"), input("soap"), input("soda"))


## The pH the water shows now: from where the last press found it to where it settles, eased.
func ph_shown() -> float:
	var k := clampf(input("mix"), 0.0, 1.0)
	return lerpf(input("from"), input("to"), k * k * (3.0 - 2.0 * k))


func colour() -> Color:
	return colour_of(ph_shown())


## A press: one dose of the picked thing goes in and the colour starts to move.
func drop() -> void:
	var from := ph_shown()
	var dose: Dictionary = DOSES[substance()]
	for key: String in dose:
		set_input(key, input(key) + float(dose[key]))
	set_input("drops", input("drops") + 1.0)
	var counted := "sour" if kind_of(substance()) == "acid" else "slippery"
	set_input(counted, input(counted) + 1.0)
	set_input("from", from)
	set_input("to", ph_now())
	set_input("mix", 0.0)


func dropped() -> bool:
	return input("drops") > 0.0


## The picked thing is an acid (sour) or a base (slippery): "acid" / "base".
static func kind_of(substance: float) -> String:
	return "acid" if substance == VINEGAR or substance == LEMON else "base"


func animating() -> bool:
	return dropped() and input("mix") < 1.0


func step(dt: float) -> void:
	if dropped() and input("mix") < 1.0:
		set_input("mix", minf(input("mix") + dt / MIX_S, 1.0))


## The colour the water settles to (the pH it ends at), as a name.
func band() -> String:
	return band_of(input("to"))


## The colour name of the cup's contents now (not the colour on its way).
func band_of_now() -> String:
	return band_of(ph_now())


func status() -> String:
	if not dropped():
		return "ready"
	if animating():
		return "mixing"
	return band()
