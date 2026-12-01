## The 신 것과 미끈한 것 lab's props (#162, 2026-12-01; the approved mockup "7. 신 것과 미끈한 것"): meshes only, posed from
## the model by CabbageLab._redraw(). Curie Island's open-air table (KitchenSet) with the same glass, dropper and bread
## cat as the ink spot (DiffusionProps: the child presses the dropper's red bulb, the bread cat squeezes it with both paws),
## and on the table:
## - the glass holds purple cabbage water; a press drops the picked thing in and the water goes the colour the model
##   says (CabbageModel.colour): a soft cloud of the new colour spreads through it (GlassCup.show_spread) while the water
##   itself eases from the old colour to the new one;
## - a row of four nameless bottles right of the glass (the story's torn-off labels): a vinegar bottle, a lemon, a bottle of
##   soapy water and a jar of baking soda. The picked one stands a little raised; the dropper's tube and its drop have its
##   colour. The row's end stands in front of the piece's box (CabbageGame).
## Where things stand: DiffusionProps (cup_point, bulb_point, cat_point). Visual only: no body, nothing the model or the
## mission reads.
class_name CabbageProps
extends RefCounted

## The things' colours (the dropper's liquid and drop): vinegar, lemon, soapy water, baking soda.
const VINEGAR_COLOR := Color("d9a441")
const LEMON_COLOR := Color("ffd83a")
const SOAP_COLOR := Color("8fd3ee")
## (The soda liquid, f1f1ea, is not the bottle's f6f6f2 on purpose: a bit greyer.)
const LIQUIDS := [VINEGAR_COLOR, LEMON_COLOR, SOAP_COLOR, Color("f1f1ea")]
## The bottle row's places: x (on the table's top) and how far in front of the glass's back (z), how high the picked
## one is lifted (m).
const ROW_X := [1.15, 1.75, 2.35, 2.95]
const ROW_Z := 0.62
const LIFT := 0.1
const BOTTLE_COLORS := {"vinegar": VINEGAR_COLOR, "cork": Color("c68b59"), "lemon": LEMON_COLOR, "leaf": Color("5fb04a"),
	"soap": SOAP_COLOR, "white": Color("f4fbff"), "soda": Color("f6f6f2"), "lid": Color("6aa9d0")}
## The water's see-through look (alpha).
const WATER_ALPHA := 0.8

var base := DiffusionProps.new()
## The bread cat, the glass, the dropper (the base's: the shell finds the cat through the props).
var cat: CatActor
var cup: GlassCup
var dropper: Node3D
var bottles: Array[Node3D] = []
var liquid: MeshInstance3D
var drop_material := StandardMaterial3D.new()
## What is shown now (tests): the picked thing, the water's colour, the cloud's share (0..1).
var shown_substance := -1
var shown_colour := Color.TRANSPARENT
var shown_mix := 0.0
var _liquids: Array[Mesh] = []


func build(lab: Node3D, puppy_at: Variant = null) -> void:
	base.build(lab, puppy_at)
	cat = base.cat
	cup = base.cup
	dropper = base.dropper
	cup.water_material.vertex_color_use_as_albedo = false
	drop_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	base.drops[0].material_override = drop_material
	for color: Color in LIQUIDS:
		_liquids.append(_liquid_mesh(color))
	liquid = ArtKit.instance(_liquids[0])
	liquid.name = "Liquid"
	dropper.add_child(liquid)
	var meshes := [_vinegar_mesh(), _lemon_mesh(), _soap_mesh(), _soda_mesh()]
	for i in meshes.size():
		var bottle := ArtKit.instance(meshes[i])
		bottle.name = "Bottle%d" % i
		bottle.position = KitchenSet.table_point(float(ROW_X[i]), ROW_Z)
		lab.add_child(bottle)
		bottles.append(bottle)


## A press starts a new drop (the bulb squeezes and the drop falls again).
func new_drop() -> void:
	base.shown_dropped = false


func press(on: bool) -> void:
	base.press(on)


func advance(delta: float) -> void:
	base.advance(delta)


## Poses everything for the model now: the table, the picked thing and the water's colour.
func show(m: CabbageModel) -> void:
	base.show(DiffusionModel.SINGLE, false, 0.0, 0.0, 0.0, m.dropped())
	var sub := int(m.substance())
	if sub != shown_substance:
		shown_substance = sub
		liquid.mesh = _liquids[sub]
		drop_material.albedo_color = LIQUIDS[sub]
		for i in bottles.size():
			bottles[i].position.y = KitchenSet.TABLE_TOP + (LIFT if i == sub else 0.0)
	shown_mix = clampf(m.input("mix"), 0.0, 1.0) if m.dropped() else 0.0
	shown_colour = m.colour()
	cup.show_spread(shown_mix, CabbageModel.colour_of(m.input("to")))
	cup.water_material.albedo_color = Color(shown_colour, WATER_ALPHA)


# --- meshes -------------------------------------------------------------------------------------------

## The dropper's tube filled with `color` (a sleeve round the lower tube, as the tube's own shell is opaque): its origin is
## the bulb's middle, as the dropper's.
static func _liquid_mesh(color: Color) -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	var tube_top := -DiffusionProps.BULB * 0.6
	var tube: Vector2 = DiffusionProps.TUBE
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, tube_top - tube.y * 0.85, 0.0)), tube.x * 0.62, tube.x * 0.9, tube.y * 0.55, 10, color, false)
	return b.commit()


## A bottle with a cork, nothing on it (its foot at the origin).
static func _vinegar_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.9
	b.ao_height = 0.5
	var c: Color = BOTTLE_COLORS.vinegar
	b.add_cylinder(Transform3D(Basis(), Vector3.ZERO), 0.17, 0.17, 0.34, 12, c, true, c.lightened(0.25))
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, 0.34, 0.0)), 0.17, 0.07, 0.1, 12, c)
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, 0.44, 0.0)), 0.07, 0.07, 0.12, 10, c)
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, 0.56, 0.0)), 0.075, 0.075, 0.08, 10, BOTTLE_COLORS.cork)
	return b.commit()


## A lemon, cut open once (its foot at the origin) with a leaf.
static func _lemon_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.9
	b.ao_height = 0.4
	var c: Color = BOTTLE_COLORS.lemon
	b.add_sphere(Transform3D(Basis.from_scale(Vector3(1.0, 0.78, 0.78)), Vector3(0.0, 0.17, 0.0)), 0.22, 5, 14, c)
	b.add_sphere(Transform3D(Basis.from_scale(Vector3(0.6, 0.6, 0.6)), Vector3(0.23, 0.18, 0.0)), 0.1, 3, 8, c)
	b.add_rounded_box(Transform3D(Basis(Vector3.BACK, 0.5), Vector3(0.05, 0.4, 0.0)), Vector3(0.16, 0.03, 0.08), 0.01, 1, BOTTLE_COLORS.leaf)
	return b.commit()


## A pump bottle of soapy water (its foot at the origin).
static func _soap_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.9
	b.ao_height = 0.5
	var c: Color = BOTTLE_COLORS.soap
	var white: Color = BOTTLE_COLORS.white
	b.add_cylinder(Transform3D(Basis(), Vector3.ZERO), 0.16, 0.16, 0.36, 12, c, true, c.lightened(0.25))
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, 0.36, 0.0)), 0.06, 0.06, 0.08, 10, white)
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, 0.44, 0.0)), 0.03, 0.03, 0.1, 8, white)
	b.add_rounded_box(Transform3D(Basis(), Vector3(0.07, 0.56, 0.0)), Vector3(0.2, 0.05, 0.06), 0.015, 1, white)
	return b.commit()


## A jar of baking soda (its foot at the origin).
static func _soda_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.9
	b.ao_height = 0.4
	b.add_cylinder(Transform3D(Basis(), Vector3.ZERO), 0.2, 0.2, 0.26, 12, BOTTLE_COLORS.soda, true, Color.WHITE)
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, 0.26, 0.0)), 0.215, 0.215, 0.06, 12, BOTTLE_COLORS.lid)
	return b.commit()
