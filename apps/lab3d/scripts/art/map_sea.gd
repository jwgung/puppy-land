## 퍼피랜드's sea around 과학섬 (the story "별 조각 찾기", 2026-10-28): a few small low-poly islands far
## out on the sea and three little boats near the coast, each with a lantern on its mast. The
## prologue's wide shot shows the country of islands; at night the lanterns are what is seen of the
## boats (lost while the star is broken); the finale lights them again and they sail.
##
## Cheap for SM-P200: the far islands are one static mesh in the map's material (MapIsland.material:
## the map's light, the story's night tint), each boat one small mesh, each lantern a tiny glowing
## sphere (StarArt.glow_material: it stays bright at night). All of it lies outside the map's
## default view (the islands 60 m and more away, the boats beyond the shallows), so the child's map
## draws none of it unless the camera is turned low. Nothing moves unless the story moves it.
## The curie finale (#168) brings the boats home from the far sea with cargo and a wake each (dress_boats, set_wake)
## and docks them by the lighthouse (dock), where they stay after it.
class_name MapSea
extends RefCounted

## Far islands [x, z, radius, hills]: most behind 과학섬 from the default view (-z), some to the sides.
const ISLANDS := [
	[-62.0, -78.0, 7.0, 2], [58.0, -96.0, 9.0, 3], [-118.0, -150.0, 12.0, 3], [128.0, -36.0, 8.0, 2],
	[12.0, -170.0, 14.0, 4], [-150.0, 18.0, 9.0, 2], [95.0, 70.0, 7.0, 2], [-88.0, -18.0, 5.0, 1],
]
## Boats [x, z, heading deg, hull colour]: around the coast, beyond the shallow ring.
const BOATS := [[-21.0, 15.0, 30.0, ArtPalette.RED], [24.0, 13.0, -60.0, ArtPalette.BLUE], [19.0, -21.0, 150.0, ArtPalette.ORANGE]]
const LANTERN_Y := BoatArt.LANTERN_Y
const SEED := 1028
## The curie finale's dressing (#168, dress_boats): the cargo stands on the deck (local y of the deck at the mast, a
## sack's radius); the wake: its length behind the stern (m), its two lines' spread at the stern and far back (m), a
## line's width (m), its rows, its alpha at the stern and its height over the sea (m).
const CARGO_DECK := Vector3(0.0, 0.72, 0.0)
const SACK_RADIUS := 0.24
const WAKE_LENGTH := 5.0
const WAKE_SPREAD := Vector2(0.25, 1.1)
const WAKE_LINE := 0.14
const WAKE_ROWS := 6
const WAKE_ALPHA := 0.85
const WAKE_Y := 0.03

var islands: MeshInstance3D
var boats: Array[Node3D] = []
var lanterns: Array[MeshInstance3D] = []
var boat_homes: Array[Vector3] = []
var cargo: Array[MeshInstance3D] = []   # (dress_boats)
var wakes: Array[MeshInstance3D] = []


## Builds the far islands and the boats under `world`.
func build(world: Node3D) -> void:
	var b := ArtKit.builder()
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	for spec in ISLANDS:
		_island(b, Vector3(spec[0], MapIsland.SEA_Y, spec[1]), float(spec[2]), int(spec[3]), rng)
	islands = ArtKit.instance(b.commit(), MapIsland.material())
	islands.name = "FarIslands"
	world.add_child(islands)
	var lantern_mesh := _lantern_mesh()
	for spec in BOATS:
		var boat := Node3D.new()
		boat.name = "Boat"
		boat.position = Vector3(spec[0], MapIsland.SEA_Y, spec[1])
		boat.rotation.y = deg_to_rad(spec[2])
		boat.add_child(ArtKit.instance(BoatArt.mesh(spec[3]), MapIsland.material()))
		var lantern := ArtKit.instance(lantern_mesh, StarArt.glow_material())
		lantern.name = "Lantern"
		lantern.position = Vector3(0.0, LANTERN_Y, 0.15)
		boat.add_child(lantern)
		world.add_child(boat)
		boats.append(boat)
		lanterns.append(lantern)
		boat_homes.append(boat.position)


## Lanterns on or off (on at night in the prologue and after the finale).
func set_lanterns(on: bool) -> void:
	for lantern in lanterns:
		lantern.visible = on


## The boats back where they rest.
func rest_boats() -> void:
	for i in boats.size():
		boats[i].position = boat_homes[i]


## The boats rest at `rests` from now on (the curie finale's boats home by the lighthouse, #168): each boat's place
## and heading (its bow +z).
func dock(rests: Array[Transform3D]) -> void:
	for i in mini(boats.size(), rests.size()):
		boat_homes[i] = rests[i].origin
		boats[i].transform = rests[i]


## Each boat's cargo (two crates, a sack of salt and one of flour: what the curie island ran out of, #168) and its
## wake behind it (hidden until set_wake), built once. One cargo mesh for the three boats, one wake mesh.
func dress_boats() -> void:
	if not cargo.is_empty():
		return
	var cargo_mesh := _cargo_mesh()
	var wake_mesh := _wake_mesh()
	var wake_material := StandardMaterial3D.new()
	wake_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	wake_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wake_material.vertex_color_use_as_albedo = true
	wake_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	wake_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	for boat in boats:
		var load_mi := ArtKit.instance(cargo_mesh, MapIsland.material())
		load_mi.name = "Cargo"
		boat.add_child(load_mi)
		cargo.append(load_mi)
		var wake := ArtKit.instance(wake_mesh, wake_material)
		wake.name = "Wake"
		wake.visible = false
		wake.position = Vector3(0.0, WAKE_Y, float(BoatArt.HULL[0][0]))   # from the stern back
		boat.add_child(wake)
		wakes.append(wake)


## Boat `i`'s wake at `share` of its length (0 hidden .. 1 full: how fast it sails).
func set_wake(i: int, share: float) -> void:
	if i >= wakes.size():
		return
	wakes[i].visible = share > 0.0
	wakes[i].scale = Vector3(1.0, 1.0, maxf(share, 0.001))


## A far island: a sand ring sloping into the sea, green hills (faceted cones), a tree or two.
func _island(b: ArtMeshBuilder, at: Vector3, radius: float, hills: int, rng: RandomNumberGenerator) -> void:
	b.ao_min = 0.9
	b.ao_height = 0.6
	b.add_cylinder(Transform3D(Basis(), at + Vector3.DOWN * 0.3), radius * 1.12, radius, 0.6, 9, ArtPalette.SAND)
	b.add_cylinder(Transform3D(Basis(), at + Vector3.UP * 0.25), radius * 0.92, radius * 0.7, radius * 0.18, 9, ArtPalette.GRASS, true, ArtPalette.GRASS_TOP)
	for i in hills:
		var a := rng.randf() * TAU
		var r := rng.randf_range(0.0, radius * 0.4)
		var h := radius * rng.randf_range(0.35, 0.7)
		var base := at + Vector3(cos(a) * r, radius * 0.18 + 0.2, sin(a) * r)
		b.add_cylinder(Transform3D(Basis(), base), radius * rng.randf_range(0.3, 0.45), 0.0, h, 7, ArtPalette.GRASS, true, ArtPalette.LEAF_LIGHT)
	for i in 2:
		var a := rng.randf() * TAU
		var p := at + Vector3(cos(a) * radius * 0.55, radius * 0.18 + 0.2, sin(a) * radius * 0.55)
		b.add_cylinder(Transform3D(Basis(), p), 0.35, 0.3, 1.8, 5, ArtPalette.TRUNK)
		b.add_sphere(Transform3D(Basis(), p + Vector3.UP * 2.5), 1.4, 3, 6, ArtPalette.LEAF)


## The cargo on a boat's deck (local: bow +z): two crates aft of the mast, a salt and a flour sack forward.
static func _cargo_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.add_rounded_box(Transform3D(Basis(), CARGO_DECK + Vector3(0.0, 0.0, -0.62)), Vector3(0.5, 0.4, 0.42), 0.06, 2, ArtPalette.CRATE, ArtPalette.CRATE_TOP)
	b.add_rounded_box(Transform3D(Basis(Vector3.UP, 0.4), CARGO_DECK + Vector3(0.05, 0.26, -0.6)), Vector3(0.36, 0.3, 0.32), 0.05, 2, ArtPalette.CRATE, ArtPalette.CRATE_TOP)
	var sack := Basis().scaled(Vector3(1.0, 0.8, 1.0))
	b.add_sphere(Transform3D(sack, CARGO_DECK + Vector3(-0.28, 0.0, 0.62)), SACK_RADIUS, 4, 8, ArtPalette.WHITE)   # salt
	b.add_sphere(Transform3D(sack, CARGO_DECK + Vector3(0.26, 0.0, 0.66)), SACK_RADIUS, 4, 8, ArtPalette.PLAZA)   # flour
	return b.commit()


## A wake: two foam lines spreading back from the stern (local: from z 0 to -WAKE_LENGTH), fading out behind.
static func _wake_mesh() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		for row in WAKE_ROWS:
			var t0 := float(row) / WAKE_ROWS
			var t1 := float(row + 1) / WAKE_ROWS
			var quad := [[t0, -1.0], [t0, 1.0], [t1, 1.0], [t0, -1.0], [t1, 1.0], [t1, -1.0]]
			for q: Array in quad:
				var t: float = q[0]
				var x: float = side * lerpf(WAKE_SPREAD.x, WAKE_SPREAD.y, t) + float(q[1]) * WAKE_LINE * 0.5
				var c := ArtPalette.FOAM
				c.a = WAKE_ALPHA * (1.0 - t)
				st.set_color(c)
				st.add_vertex(Vector3(x, 0.0, -WAKE_LENGTH * t))
	return st.commit()


static func _lantern_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.add_sphere(Transform3D.IDENTITY, 0.22, 3, 6, StarArt.MID)
	return b.commit()
