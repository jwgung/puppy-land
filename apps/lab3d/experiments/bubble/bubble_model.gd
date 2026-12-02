## The 거품 풍선 spot's model (#164; Curie Island's ninth spot, docs/islands/curie-missions.md 9 and
## curie-lines.md 9): baking soda tipped into a bottle of vinegar with a balloon over its mouth.
##
## The rule the spot teaches: mixing makes a new substance (a gas); both must meet; a closed bottle weighs the
## same before and after. Vinegar (acetic acid) and baking soda (sodium bicarbonate) make carbon dioxide:
## CH3COOH + NaHCO3 -> CH3COONa + H2O + CO2. Soda in plain water only dissolves (no gas); vinegar alone has
## nothing to meet. The gas share follows a first-order curve (the soda is used up as it goes), and the
## balloon's size is the gas's volume (a sphere: radius ~ cube root of the share).
##
## The weights (g; the screen shows no number, only the needle that does not move): the closed bottle with its
## vinegar and soda weighs BOTTLE_G + VINEGAR_G + SODA_G. The reaction only rearranges atoms: the solution
## loses exactly the mass the gas gains (carbon dioxide: SODA_G / 84 g/mol of soda makes as many mol of gas of
## 44 g/mol), the balloon holds the gas, so `mass()` is the same at every moment (a test steps the model).
##
## Inputs: "cond" (BOTH / VINEGAR / SODA_WATER: the condition), "scale" (0 / 1: the bottle stands closed on the
## scale, stage 3; kept across reset), "poured" (0 / 1: the soda went in), "time" (s since it went in), "gas"
## (0..1: the share of the most gas the soda can make).
## Status: "ready" (soda not in yet), "fizzing" (gas still being made), "inflated" (both, off the scale: done),
## "weighed" (both, closed on the scale: done, the weight the same), "nothing" (one only: nothing came,
## `FLAT_S` s after the pour).
class_name BubbleModel
extends EarthModel

const BOTH := 0.0
const VINEGAR := 1.0
const SODA_WATER := 2.0
## The gas's time constant (s): 95 % made after 3 of these. The lab plays faster than the kitchen.
const TAU_S := 1.1
## Seconds after the pour a one-only bottle waits before it is judged "nothing".
const FLAT_S := 3.0
## The gas share the stages call full ("inflated" / "weighed"), and the share the model stops stepping at.
const FULL := 0.95
const DONE := 0.999
## The bottle, the vinegar and the soda (g; the guardian's note: 5 g of soda, a little over 2.6 g of gas).
const BOTTLE_G := 300.0
const VINEGAR_G := 100.0
const SODA_G := 5.0
## Molar masses (g/mol) of baking soda and of carbon dioxide, and the room's molar volume of a gas (l/mol).
const SODA_MOLAR := 84.0
const GAS_MOLAR := 44.0
const GAS_LITRES_PER_MOL := 24.0


func _init() -> void:
	define_input("cond", BOTH)
	define_input("scale", 0.0)
	define_input("poured", 0.0)
	define_input("time", 0.0)
	define_input("gas", 0.0)


func set_condition(kind: float) -> void:
	set_start("cond", kind)


func condition() -> float:
	return input("cond")


## The bottle stands closed on the scale (stage 3) or on the table (kept across reset).
func set_on_scale(on: bool) -> void:
	set_start("scale", 1.0 if on else 0.0)


func on_scale() -> bool:
	return input("scale") > 0.5


## The soda goes in.
func pour() -> void:
	set_input("poured", 1.0)


func poured() -> bool:
	return input("poured") > 0.5


## Both substances are there to meet.
func reacts() -> bool:
	return condition() == BOTH


func animating() -> bool:
	if not poured():
		return false
	return input("time") < FLAT_S + 0.01 or (reacts() and input("gas") < DONE)


func step(dt: float) -> void:
	if not poured():
		return
	set_input("time", input("time") + dt)
	if reacts():
		set_input("gas", 1.0 - exp(-input("time") / TAU_S))


## The round's finished look: the closed bottle on the scale after the reaction, the gas all made.
func finish() -> void:
	reset()
	set_input("poured", 1.0)
	set_input("time", FLAT_S + 1.0)
	set_input("gas", 1.0 if reacts() else 0.0)


## The gas the soda can make (g of carbon dioxide) and (l) at room temperature: one mol of gas for each mol of soda.
static func gas_g() -> float:
	return SODA_G / SODA_MOLAR * GAS_MOLAR


static func gas_litres() -> float:
	return SODA_G / SODA_MOLAR * GAS_LITRES_PER_MOL


## What the vinegar and the soda have made into gas so far (g).
func made_g() -> float:
	return gas_g() * input("gas") if reacts() else 0.0


## The solution's weight (g): the vinegar and the soda less what has gone up as gas (soda in water: all of it stays).
func solution_g() -> float:
	return VINEGAR_G + SODA_G - made_g()


## The closed bottle's weight (g): its glass, what is left in it and the gas in the balloon. Atoms are only
## rearranged, so gas or no gas it is the same.
func mass() -> float:
	return BOTTLE_G + solution_g() + made_g()


## The weight before the soda went in (what the scale showed first).
static func start_mass() -> float:
	return BOTTLE_G + VINEGAR_G + SODA_G


func status() -> String:
	if not poured():
		return "ready"
	if reacts():
		if input("gas") < FULL:
			return "fizzing"
		return "weighed" if on_scale() else "inflated"
	return "nothing" if input("time") >= FLAT_S else "ready"
