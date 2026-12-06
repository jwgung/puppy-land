## The 산과 염기 lab's props (#162, 2026-12-01): meshes only, posed from the model by CabbageLab._redraw(). Curie
## Island's open-air table (KitchenSet) with the same glass, dropper and bread cat as the ink spot (DiffusionProps: the
## child presses the dropper's red bulb, the bread cat squeezes it with both paws), and on the table:
## - the glass holds purple cabbage water; a press drops the picked thing in: where the drop lands a cloud of the drop's own
##   colour (CabbageModel.drop_ph: red for vinegar, green for soapy water) spreads down through the water and turns into
##   the colour the water settles to (GlassCup.show_spread) while the water itself eases from the old colour to the new
##   one (CabbageModel.colour), so every drop shows, also one that moves the water's colour only a little;
## - two nameless bottles right of the glass (the story's torn-off labels): a vinegar bottle and a pump bottle of soapy
##   water (2026-12-06: lemon and baking soda left the spot). The picked one stands a little raised; the dropper's tube
##   and its drop have its colour. The row stands in front of the piece's box (CabbageGame).
## Where things stand: DiffusionProps (cup_point, bulb_point, cat_point). Visual only: no body, nothing the model or the
## mission reads.
class_name CabbageProps
extends RefCounted

## The things' colours (the dropper's liquid and drop): vinegar, soapy water.
const VINEGAR_COLOR := Color("d9a441")
const SOAP_COLOR := Color("8fd3ee")
const LIQUIDS := [VINEGAR_COLOR, SOAP_COLOR]
## The bottle row's places: x (on the table's top) and how far in front of the glass's back (z), how high the picked
## one is lifted (m).
const ROW_X := [1.6, 2.4]
const ROW_Z := 0.62
const LIFT := 0.1
const BOTTLE_COLORS := {"vinegar": VINEGAR_COLOR, "cork": Color("c68b59"), "soap": SOAP_COLOR, "white": Color("f4fbff")}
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
## What is shown now (tests): the picked thing, the water's colour, the cloud's share (0..1) and colour.
var shown_substance := -1
var shown_colour := Color.TRANSPARENT
var shown_mix := 0.0
var shown_cloud := Color.TRANSPARENT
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
	var meshes := [_vinegar_mesh(), _soap_mesh()]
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
	# The cloud: the drop's own colour where it lands, turning into the colour the water settles to as it spreads, through
	# the colours between (by pH, as the drop mixes in: green, blue, purple, pink, red; never a muddy blend of the two).
	var k := shown_mix * shown_mix
	shown_cloud = CabbageModel.colour_of(lerpf(CabbageModel.drop_ph(m.substance()), m.input("to"), k))
	cup.show_spread(shown_mix, shown_cloud)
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
