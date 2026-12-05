## The rainbow lighthouse's light on the curie map (#168, the finale "무지개 등대", 2026-12-05 user-approved mockup):
## the map's static mesh draws the lamp dark (MapLandmarks.lighthouse, LAMP_DARK) and this node, at the lamp's middle
## (MapIsland.lighthouse_foot + MapLandmarks.lighthouse_lamp), lights it over it as SundialDial fills the sundial: the
## lamp room glowing (LAMP_LIT), a soft halo round it (ClueGlow.halo: its slow breath is the lamp's flicker) and ONE
## slowly turning rainbow beam (a flat and an upright fan crossed in one mesh, vertex colours: no new shader, no
## particles). It turns all the way round but shows only over the sea: over the land half it fades out (a real
## lighthouse's landward screen; the first render had it wash over the four at the lamp's foot). The light comes up over
## LIGHT_UP_S, the beam fades in and out over BEAM_FADE_S (never a jump).
## The finale lights it at night with its beam; after it the map is day and the lamp stays lit without the beam.
##
## Draws: the lamp room, the halo and the beam (3, the beam only while it shows). Visual only.
class_name LighthouseLamp
extends Node3D

const LIGHT_UP_S := 1.6
const BEAM_FADE_S := 2.0
const TURN_S := 16.0               # one turn of the beam
## The beam: its length (m), its width at the lamp and far out (m), how far it dips to the sea (deg), its rows along
## (alpha steps), its brightest alpha, the share along it that is still the lamp's white, and where it starts to fade.
const BEAM_LENGTH := 34.0
const BEAM_WIDTH := Vector2(0.15, 4.2)
const BEAM_DIP_DEG := 4.0
const BEAM_ROWS := 12
const BEAM_PEAK := 0.55
const BEAM_WHITE := 0.18
const BEAM_FADE_FROM := 0.15
const BEAM_EDGE_FROM := 0.55       # across the beam (0 middle .. 1 edge) where it starts to fade
## The beam shows fully within SEA_ARC_DEG of straight out to sea and fades out over the next SHADE_SOFT_DEG.
const SEA_ARC_DEG := 100.0
const SHADE_SOFT_DEG := 30.0
const HALO_RADIUS := 0.9
const LAMP_GROW := 1.06            # the lit lamp room just over the dark one (no z-fighting)

## Shown now (tests): the light (0 dark .. 1 lit), the beam's level (0 .. 1, at most the light) and its heading (rad
## about +y from +z).
var light := 0.0
var beam_level := 0.0
var beam_yaw := 0.0
var sea_yaw := 0.0                 # straight out to sea (rad about +y from +z)
var lit := false
var beam_on := false
var lamp: MeshInstance3D
var halo: ClueGlow
var beam: MeshInstance3D
var _lamp_material: StandardMaterial3D
var _beam_material: StandardMaterial3D
static var _beam_mesh: ArrayMesh = null


func _init() -> void:
	name = "LighthouseLamp"
	var b := ArtKit.builder()
	b.ao_min = 1.0
	var h := MapLandmarks.LAMP_HEIGHT * LAMP_GROW
	b.add_cylinder(Transform3D(Basis(), Vector3.DOWN * h * 0.5), MapLandmarks.LAMP_RADIUS * LAMP_GROW, MapLandmarks.LAMP_RADIUS * LAMP_GROW, h, 8, Color.WHITE, false)
	_lamp_material = StandardMaterial3D.new()
	_lamp_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lamp = ArtKit.instance(b.commit(), _lamp_material)
	lamp.name = "Lamp"
	add_child(lamp)
	halo = ClueGlow.halo(HALO_RADIUS)
	halo.name = "Halo"
	halo.set_process(false)   # stepped with the lamp (tests step it)
	add_child(halo)
	_beam_material = StandardMaterial3D.new()
	_beam_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_beam_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_beam_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_beam_material.vertex_color_use_as_albedo = true
	_beam_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_beam_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam = ArtKit.instance(beam_mesh(), _beam_material)
	beam.name = "Beam"
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(beam)
	_apply()


## The lamp on or off; `at_once`: no fade (the map opening after the finale, 건너뛰기).
func set_lit(on: bool, at_once := false) -> void:
	lit = on
	halo.set_on(on)
	if at_once:
		light = 1.0 if on else 0.0
		halo.level = light
		halo.step(0.0)
	_apply()


## The beam on or off (it shows only as far as the lamp is lit); `at_once`: no fade.
func set_beam(on: bool, at_once := false) -> void:
	beam_on = on
	if at_once:
		beam_level = minf(light, 1.0 if on else 0.0)
	_apply()


## Which way the sea is (`sea`, rad about +y from +z) and where the beam starts, `start` rad round from it; it turns on
## from there.
func aim(sea: float, start := 0.0) -> void:
	sea_yaw = sea
	beam_yaw = wrapf(sea + start, -PI, PI)
	_apply()


## The beam's alpha now: BEAM_PEAK times its level, faded out over the land half (SEA_ARC_DEG).
func beam_alpha() -> float:
	var off := rad_to_deg(absf(angle_difference(sea_yaw, beam_yaw)))
	return BEAM_PEAK * beam_level * (1.0 - smoothstep(SEA_ARC_DEG, SEA_ARC_DEG + SHADE_SOFT_DEG, off))


func _process(delta: float) -> void:
	step(delta)


## Moves the light, the beam's fade and its turn on by `delta` s (tests step it).
func step(delta: float) -> void:
	light = move_toward(light, 1.0 if lit else 0.0, delta / LIGHT_UP_S)
	beam_level = minf(move_toward(beam_level, 1.0 if beam_on else 0.0, delta / BEAM_FADE_S), light)
	if beam_level > 0.0:
		beam_yaw = wrapf(beam_yaw + TAU * delta / TURN_S, -PI, PI)
	halo.step(delta)
	_apply()


func _apply() -> void:
	visible = light > 0.0 or halo.shown()
	_lamp_material.albedo_color = MapLandmarks.LAMP_DARK.lerp(MapLandmarks.LAMP_LIT, light)
	var alpha := beam_alpha()
	beam.visible = alpha > 0.0
	_beam_material.albedo_color = Color(1.0, 1.0, 1.0, alpha)
	beam.basis = Basis(Vector3.UP, beam_yaw) * Basis(Vector3.RIGHT, deg_to_rad(BEAM_DIP_DEG))


## The beam as one mesh along +z: a flat fan and an upright one crossed (it reads as a cone from any side), the
## lamp's white near the lamp turning into the six rainbow bands across it (MapLandmarks.RAINBOW, the tower's), soft
## at its edges and fading out along it.
static func beam_mesh() -> ArrayMesh:
	if _beam_mesh != null:
		return _beam_mesh
	var bands: Array = MapLandmarks.RAINBOW
	# Across: the soft edge, each band's middle, the other edge [u 0..1, colour].
	var stops := [[0.0, bands[0]]]
	for k in bands.size():
		stops.append([(k + 0.5) / bands.size(), bands[k]])
	stops.append([1.0, bands[bands.size() - 1]])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for upright in [false, true]:
		for row in BEAM_ROWS:
			var t0 := float(row) / BEAM_ROWS
			var t1 := float(row + 1) / BEAM_ROWS
			for j in stops.size() - 1:
				var corners := [[t0, j], [t0, j + 1], [t1, j + 1], [t0, j], [t1, j + 1], [t1, j]]
				for c: Array in corners:
					var t: float = c[0]
					var stop: Array = stops[c[1]]
					var u: float = stop[0]
					var across := absf(u - 0.5) * 2.0
					var alpha := (1.0 - smoothstep(BEAM_EDGE_FROM, 1.0, across)) * (1.0 - smoothstep(BEAM_FADE_FROM, 1.0, t)) * (1.0 if t > 0.0 else 0.0)
					var color: Color = MapLandmarks.LAMP_LIT.lerp(stop[1], smoothstep(0.0, BEAM_WHITE, t))
					color.a = alpha
					var half := lerpf(BEAM_WIDTH.x, BEAM_WIDTH.y, t) * 0.5
					var off := (u - 0.5) * 2.0 * half
					st.set_color(color)
					st.add_vertex(Vector3(0.0, off, BEAM_LENGTH * t) if upright else Vector3(off, 0.0, BEAM_LENGTH * t))
	_beam_mesh = st.commit()
	return _beam_mesh
