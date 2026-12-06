## The 이 지키기 lab's props (#163, 2026-12-01; the approved mockup of #161-#163, "8. 이 지키기"): meshes only,
## posed from the model by ToothLab._redraw(). Curie Island's kitchen (KitchenSet) with:
## - a see-through cup in the table's middle left holding the liquid the condition says: pale amber vinegar
##   or an orange sour drink. While the acid works it bubbles (gas bubbles rise, a little foam on top);
## - an egg's shell (a cream half egg, the thing the child moves) on the table at its right: dragged
##   over the cup and let go, it drops in and the time runs. A shell gone soft sags (flatter, wider, a
##   paler yellowish jelly); one with fluoride toothpaste on it wears a white coat with blue sparkles and
##   keeps its shape. A dashed blue ring round the cup (no word, no number) shows where to let go; it
##   shows while the shell is carried or still on the table;
## - the tube of toothpaste lying on the table at its left: with the fluoride condition its cap is off and a
##   ribbon of paste lies beside it;
## - the time sign behind the table (TimeSign: the time runs once the shell is in the cup) and the night
##   over the scene (SceneNight);
## - the bread cat on its crates behind, watching the cup.
## Visual only: no body, nothing the model or the mission reads.
class_name ToothProps
extends RefCounted

## The cup: its place on the table (x, z), its bottom and top radius, height and how full it is (m).
const CUP_X := -0.8
const CUP_Z := 0.5
const CUP_BOTTOM := 0.4
const CUP_TOP := 0.5
const CUP_HEIGHT := 1.0
const CUP_FILL := 0.78
const VINEGAR := Color(0.9, 0.8, 0.46, 0.6)
const VINEGAR_TOP := Color(0.96, 0.88, 0.56, 0.72)
const DRINK := Color(0.97, 0.5, 0.16, 0.66)
const DRINK_TOP := Color(1.0, 0.64, 0.3, 0.78)
const BUBBLE := Color("fffbe8")
const BUBBLES := 16
const FOAM := 7
## The shell: its place on the table (x), its radii (a half egg, its middle KNOB_UP over the table), the
## colours of the hard shell, the soft one and the toothpaste coat.
const START_X := 1.3
const SHELL_Z := 0.5
const SHELL_R := Vector3(0.22, 0.27, 0.22)
const KNOB_UP := 0.3
const SHELL := Color("f6ebd3")
const SHELL_DARK := Color("d9c6a0")
const SPOT := Color("c49a5a")
const SOFT := Color("f0dfa0")
const SOFT_DARK := Color("d9c476")
const COAT := Color("ffffff")
const COAT_SPARKLE := Color("4aa8f5")
## How the shell looks softened (0 hard .. 1 soft): wider and lower, and its colour turning (continuously, with the
## softness) from the cream of the hard shell into the pale yellow jelly: the tint the soft shell wears (x the cream's
## own colours). The toothpaste coat wears off the same way, from white to this dull blue grey (at the softness
## fluoride lets through, FLUORIDE_WORN).
const SAG := Vector2(0.22, 0.42)
const SOFT_TINT := Color(0.96, 0.70, 0.36)
const COAT_WORN := Color(0.55, 0.68, 0.92)
const FLUORIDE_WORN := 0.1
## Carried over the cup it hovers this high above the table's top (m) so it passes over the rim, from
## LIFT_FROM (m before the cup's catch) on.
const LIFT := 1.1
const LIFT_FROM := 1.3
## The ring round the cup (the place to let go): its radius (across; front to back RING_DEPTH of it) and
## its dashes; a let-go counts as in the cup within CATCH (the ring's half width: what the ring shows is
## what catches the shell). It lies wholly on the table's top.
const RING_R := 0.8
const RING_DEPTH := 0.7
const DASH := Vector2(0.18, 0.05)
const CATCH := RING_R
const RING := Color("4dabf7")
## The toothpaste tube lying on the table (its middle) and its colours.
const TUBE_AT := Vector2(-2.7, 0.85)
const TUBE_LENGTH := 0.9
const TUBE_R := 0.13
const TUBE_BODY := Color("ffffff")
const TUBE_BAND := Color("4aa8f5")
const TUBE_CAP := Color("2c6a8c")
const PASTE := Color("f4fbff")
## The time sign (its bar's middle) and the bread cat (its base on its crates).
const SIGN_AT := Vector3(0.95, 2.35, -0.55)
const CAT_AT := Vector3(-2.3, KitchenSet.TABLE_TOP + 0.78, -0.45)
## The shell falls into the cup from this high (m) at this speed (m/s).
const FALL := LIFT
const FALL_SPEED := 3.5
## The fizz the bubbles follow eases to what the model says in this many seconds (whatever its size): they swell as
## the shell is dropped in and die down when the time stops, not in one frame. A bubble's smallest size (never a zero scale).
const FIZZ_EASE_S := 0.5
const GONE := 0.0001

var cat: CatActor
var cat_stand: CatCrates
var cup: GlassCup
var liquid_vinegar: MeshInstance3D
var liquid_drink: MeshInstance3D
var foam: MultiMeshInstance3D
var bubbles: MultiMeshInstance3D
var shell: Node3D
var shell_hard: MeshInstance3D
var shell_soft: MeshInstance3D
var shell_coat: MeshInstance3D
var shell_material: ShaderMaterial
var coat_material: ShaderMaterial
var tube: Node3D
var cap: MeshInstance3D
var paste: MeshInstance3D
var ring: MeshInstance3D
var sign: TimeSign
var night := SceneNight.new()
## What is shown now (tests): the shell's place (world), its softness, its coat, the cup's acid, the
## bubbles, the ring, the paste, the night.
var shown_soft := 0.0
var shown_coat := false
var shown_drink := false
var shown_fizz := 0.0
## How strongly the acid shows now (0..1): the fizz, fading out as the shell goes soft (what the bubbles and the foam follow).
var shown_strength := 0.0
## The tint the shell wears and the coat's now (tests: they turn continuously, never in one frame).
var shown_shell_tint := Color.WHITE
var shown_coat_tint := Color.WHITE
## The biggest bubble's and foam lump's size now (tests: a headless MultiMesh keeps no transforms).
var shown_bubble_size := 0.0
var shown_foam_size := 0.0
var shown_ring := true
var shown_paste := false
var shown_night := 0.0
var shown_in_cup := false
var _t := 0.0
var _fizz_now := 0.0
var _fall := 0.0
var _was_carried := false


func build(lab: Node3D) -> void:
	KitchenSet.build(lab)
	night.attach(lab)
	cup = GlassCup.new(CUP_BOTTOM, CUP_TOP, CUP_HEIGHT, CUP_FILL)
	cup.name = "Cup"
	cup.position = KitchenSet.table_point(CUP_X, CUP_Z)
	lab.add_child(cup)
	cup.water.visible = false   # (the cup's own water is blue: the liquid here is amber or orange)
	var see := GlassCup._see_through(GlassCup.WATER_PRIORITY)
	liquid_vinegar = ArtKit.instance(_liquid_mesh(VINEGAR, VINEGAR_TOP), see)
	liquid_vinegar.name = "Vinegar"
	cup.add_child(liquid_vinegar)
	liquid_drink = ArtKit.instance(_liquid_mesh(DRINK, DRINK_TOP), see)
	liquid_drink.name = "SourDrink"
	cup.add_child(liquid_drink)
	bubbles = MultiMeshInstance3D.new()
	bubbles.name = "Bubbles"
	bubbles.multimesh = MultiMesh.new()
	bubbles.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	bubbles.multimesh.mesh = _bubble_mesh()
	bubbles.multimesh.instance_count = BUBBLES
	bubbles.material_override = ArtKit.lit_material()
	bubbles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cup.add_child(bubbles)
	foam = MultiMeshInstance3D.new()
	foam.name = "Foam"
	foam.multimesh = MultiMesh.new()
	foam.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	foam.multimesh.mesh = _bubble_mesh()
	foam.multimesh.instance_count = FOAM
	foam.material_override = ArtKit.lit_material()
	foam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cup.add_child(foam)
	ring = ArtKit.instance(_ring_mesh())
	ring.name = "CupRing"
	ring.position = KitchenSet.table_point(CUP_X, CUP_Z) + Vector3.UP * 0.012
	lab.add_child(ring)
	tube = Node3D.new()
	tube.name = "Toothpaste"
	tube.position = KitchenSet.table_point(TUBE_AT.x, TUBE_AT.y)
	lab.add_child(tube)
	tube.add_child(ArtKit.instance(_tube_mesh()))
	cap = ArtKit.instance(_cap_mesh())
	cap.name = "TubeCap"
	tube.add_child(cap)
	paste = ArtKit.instance(_paste_mesh())
	paste.name = "PasteRibbon"
	tube.add_child(paste)
	shell = Node3D.new()
	shell.name = "Shell"
	lab.add_child(shell)
	var shell_mesh := _shell_mesh(SHELL, SHELL_DARK, true)
	shell_material = ArtKit.lit_material().duplicate() as ShaderMaterial
	shell_hard = ArtKit.instance(shell_mesh, shell_material)
	shell_hard.name = "HardShell"
	shell.add_child(shell_hard)
	# (the jelly is the same shell wearing the whole tint: the swap at full softness changes nothing on screen)
	var jelly_material := ArtKit.lit_material().duplicate() as ShaderMaterial
	jelly_material.set_shader_parameter("tint", SOFT_TINT)
	shell_soft = ArtKit.instance(shell_mesh, jelly_material)
	shell_soft.name = "SoftShell"
	shell.add_child(shell_soft)
	coat_material = ArtKit.lit_material().duplicate() as ShaderMaterial
	shell_coat = ArtKit.instance(_coat_mesh(), coat_material)
	shell_coat.name = "PasteCoat"
	shell.add_child(shell_coat)
	sign = TimeSign.new(SIGN_AT.y - KitchenSet.TABLE_TOP)
	sign.position = SIGN_AT
	lab.add_child(sign)
	cat = CatActor.new(BreadCat.new())
	cat.name = "Cat"
	lab.add_child(cat)
	cat.look_target = cup
	var side := maxf(cat.look.footprint.x, cat.look.footprint.y)
	cat_stand = CatCrates.new(Vector2(side, side))
	lab.add_child(cat_stand)
	cat.stand(CAT_AT)
	cat.advance(0.0)
	cat_stand.fit(cat, KitchenSet.TABLE_TOP)


## Where the shell's middle is (world) out of the cup (OUT: on the table) and in it.
static func shell_point(in_cup: bool) -> Vector3:
	return KitchenSet.table_point(CUP_X if in_cup else START_X, CUP_Z if in_cup else SHELL_Z) + Vector3.UP * KNOB_UP


## Where the carried shell's middle is at table x `x`: along the table, high enough over the cup.
static func carried_point(x: float) -> Vector3:
	var near := clampf(1.0 - (absf(x - CUP_X) - CATCH) / LIFT_FROM, 0.0, 1.0)
	return KitchenSet.table_point(x, SHELL_Z) + Vector3.UP * (KNOB_UP + LIFT * smoothstep(0.0, 1.0, near))


## Whether a shell let go at table x `x` is in the cup (within the ring's reach).
static func in_cup_at(x: float) -> bool:
	return absf(x - CUP_X) <= CATCH


## Poses everything: the shell at its place (or carried at table x `carried_x`: NAN not carried), how
## soft it is (0..1), the toothpaste coat, the cup's liquid (an acid drink or vinegar), the acid's fizz
## (0..1) and the clock.
func show(in_cup: bool, carried_x: float, soft: float, coat: bool, drink: bool, fizz: float, clock: FastClock) -> void:
	var carried := not is_nan(carried_x)
	if carried:
		_fall = 0.0
		shell.position = carried_point(carried_x)
	else:
		if in_cup and _was_carried:
			_fall = FALL   # (just let go over the cup: it drops in)
		shell.position = shell_point(in_cup) + (Vector3.UP * _fall if in_cup else Vector3.ZERO)
	_was_carried = carried
	shown_in_cup = in_cup and not carried
	shown_soft = clampf(soft, 0.0, 1.0)
	shown_coat = coat
	shown_drink = drink
	shown_fizz = clampf(fizz, 0.0, 1.0)
	if not shown_in_cup:
		_fizz_now = shown_fizz   # (nothing to ease on the table)
	_pose_shell()
	liquid_vinegar.visible = not drink
	liquid_drink.visible = drink
	shown_ring = carried or not in_cup
	ring.visible = shown_ring
	shown_paste = coat
	paste.visible = coat
	cap.visible = not coat   # (cap off with the fluoride toothpaste: the ribbon lies beside it)
	shown_night = clock.night()
	night.set_amount(shown_night)
	sign.show_clock(clock)
	_pose_bubbles()


## The shell at shown_soft: wider and lower as it softens, its tint moving continuously from the hard cream to the pale
## jelly (the mesh swaps only at softness 1, same tint so nothing changes on screen), the coat when it wears the toothpaste (which holds its shape).
func _pose_shell() -> void:
	var k := shown_soft
	shell.scale = Vector3(1.0 + SAG.x * k, 1.0 - SAG.y * k, 1.0 + SAG.x * k)
	shell.rotation.z = 0.0
	shown_shell_tint = Color.WHITE.lerp(SOFT_TINT, k)
	shell_material.set_shader_parameter("tint", shown_shell_tint)
	shell_hard.visible = k < 1.0
	shell_soft.visible = k >= 1.0
	shown_coat_tint = Color.WHITE.lerp(COAT_WORN, clampf(k / FLUORIDE_WORN, 0.0, 1.0))
	coat_material.set_shader_parameter("tint", shown_coat_tint)
	shell_coat.visible = shown_coat


## The bubbles rise through the liquid while the acid works (as many as `shown_strength` says: the fizz that
## dies away as the shell goes soft, a bubble at a time and the last one shrinking away, never vanishing whole)
## and a little foam sits on top; none when it does not (the shell not in the cup, soft already).
func _pose_bubbles() -> void:
	shown_strength = _fizz_now * (1.0 - shown_soft) if shown_in_cup else 0.0
	var n := ceili(shown_strength * BUBBLES - 0.001)
	bubbles.multimesh.visible_instance_count = clampi(n, 0, BUBBLES)
	bubbles.visible = n > 0
	var f := ceili(shown_strength * FOAM - 0.001)
	foam.multimesh.visible_instance_count = clampi(f, 0, FOAM)
	foam.visible = f > 0
	var r := cup.radius_at(CUP_FILL) - 0.1
	shown_foam_size = 0.0
	for i in FOAM:
		var a := TAU * fposmod(i * 0.618034, 1.0)
		var d := r * (0.2 + 0.7 * fposmod(i * 0.37 + 0.1, 1.0))
		var size := (0.05 + 0.03 * fposmod(i * 0.53, 1.0)) * clampf(shown_strength * FOAM - i, GONE, 1.0)
		if i < f:
			shown_foam_size = maxf(shown_foam_size, size)
		foam.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size),
			Vector3(cos(a) * d, CUP_FILL - 0.04, sin(a) * d * 0.6)))
	_move_bubbles()


## Each bubble rises from the shell's top to the liquid's top again and again.
func _move_bubbles() -> void:
	if not bubbles.visible:
		shown_bubble_size = 0.0
		return
	var low := KNOB_UP + SHELL_R.y * 0.6
	shown_bubble_size = 0.0
	for i in BUBBLES:
		var u := fposmod(i * 0.618034, 1.0)
		var phase := fposmod(_t * (0.35 + 0.25 * fposmod(i * 0.37, 1.0)) + i * 0.173, 1.0)
		var y := lerpf(low, CUP_FILL - 0.05, phase)
		var a := TAU * u
		var d := (SHELL_R.x + 0.05) * (0.3 + 0.9 * fposmod(i * 0.41, 1.0))
		var size := (0.025 + 0.025 * fposmod(i * 0.29, 1.0)) * clampf(shown_strength * BUBBLES - i, GONE, 1.0)
		if i < bubbles.multimesh.visible_instance_count:
			shown_bubble_size = maxf(shown_bubble_size, size)
		bubbles.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size),
			Vector3(cos(a) * d + 0.02 * sin(_t * 3.0 + i), y, sin(a) * d * 0.6)))


## The props' clock: the bubbles rise, the shell drops into the cup.
func advance(delta: float) -> void:
	_t += delta
	if shown_in_cup and _fizz_now != shown_fizz:
		_fizz_now = move_toward(_fizz_now, shown_fizz, delta * maxf(_fizz_now, shown_fizz) / FIZZ_EASE_S)
		_pose_bubbles()
	if _fall > 0.0:
		_fall = maxf(_fall - delta * FALL_SPEED, 0.0)
		shell.position = shell_point(true) + Vector3.UP * _fall
	_move_bubbles()


# --- meshes -------------------------------------------------------------------------------------------

## The liquid in the cup (local to the cup's foot): see-through, from its floor to the fill height.
static func _liquid_mesh(color: Color, top: Color) -> Mesh:
	var b := ArtKit.builder()
	b.flat = false
	b.ao_min = 1.0
	var rise := CUP_FILL - 0.07
	var r_top := lerpf(CUP_BOTTOM, CUP_TOP, CUP_FILL / CUP_HEIGHT) - 0.04
	b.add_cylinder(Transform3D(Basis(), Vector3(0.0, 0.07, 0.0)), CUP_BOTTOM - 0.04, r_top, rise, GlassCup.SIDES, color, true, top)
	return b.commit()


## A gas bubble: a little pale ball (unit size).
static func _bubble_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.add_sphere(Transform3D(), 1.0, 3, 8, BUBBLE)
	return b.commit()


## The shell: an egg's half (its middle at the origin), a cream ellipsoid with brown freckles and a
## darker lower half; `freckles` only on the hard one. The soft one is a paler jelly.
static func _shell_mesh(color: Color, dark: Color, freckles: bool) -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.9
	b.add_sphere(Transform3D(Basis.from_scale(SHELL_R / 0.27), Vector3.ZERO), 0.27, 6, 14, color)
	b.add_sphere(Transform3D(Basis.from_scale(SHELL_R / 0.27 * Vector3(0.96, 0.6, 0.96)), Vector3(0.0, -SHELL_R.y * 0.45, 0.0)), 0.27, 4, 14, dark)
	if freckles:
		b.ao_min = 1.0
		for k in 4:
			var a := 0.5 + k * 0.7
			b.add_sphere(Transform3D(Basis(), Vector3(sin(a) * SHELL_R.x * 0.82, SHELL_R.y * (0.15 + 0.12 * k) - 0.05, cos(a) * SHELL_R.z * 0.62)), 0.022, 2, 6, SPOT)
	return b.commit()


## The toothpaste coat: a thin white ellipsoid a little over the shell with blue sparkles.
static func _coat_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	b.add_sphere(Transform3D(Basis.from_scale(SHELL_R / 0.27 * 1.07), Vector3.ZERO), 0.27, 6, 14, COAT)
	for k in 5:
		var a := 0.3 + k * 1.1
		var h := SHELL_R.y * (-0.4 + 0.3 * (k % 3))
		b.add_sphere(Transform3D(Basis(), Vector3(sin(a) * SHELL_R.x * 1.0, h, cos(a) * SHELL_R.z * 0.98)), 0.03, 2, 6, COAT_SPARKLE)
	return b.commit()


## The ring round the cup: a dashed ellipse (a place to let the shell go).
static func _ring_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	var dashes := 16
	for k in dashes:
		var a := TAU * k / dashes
		var at := Vector3(cos(a) * RING_R, 0.0, sin(a) * RING_R * RING_DEPTH)
		b.add_rounded_box(Transform3D(Basis(Vector3.UP, -a + PI * 0.5), at), Vector3(DASH.x, 0.012, DASH.y), 0.0, 1, RING)
	return b.commit()


## The outline a ring's dashes reach (world, on the table's top) round its middle `at`: the ellipse
## pushed out by half a dash.
static func ring_outline(at: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	var reach := Vector2(DASH.x, DASH.y).length() * 0.5
	for k in 48:
		var a := TAU * k / 48.0
		out.append(at + Vector3(cos(a) * (RING_R + reach), 0.0, sin(a) * (RING_R * RING_DEPTH + reach)))
	return out


## The tube lying on the table (its middle at the origin, along x): a white body with a blue band and a
## crimped flat end.
static func _tube_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.9
	var along := Basis(Vector3.BACK, -PI * 0.5)   # a cylinder's axis y turned to x
	b.add_cylinder(Transform3D(along, Vector3(-TUBE_LENGTH * 0.5, TUBE_R, 0.0)), TUBE_R, TUBE_R * 1.05, TUBE_LENGTH, 12, TUBE_BODY, true)
	b.add_cylinder(Transform3D(along, Vector3(TUBE_LENGTH * 0.5 - 0.35, TUBE_R, 0.0)), TUBE_R + 0.006, TUBE_R + 0.006, 0.18, 12, TUBE_BAND, false)
	b.add_rounded_box(Transform3D(Basis(), Vector3(-TUBE_LENGTH * 0.5 - 0.03, TUBE_R, 0.0)), Vector3(0.06, TUBE_R * 2.0, TUBE_R * 1.4), 0.01, 1, TUBE_BAND)
	return b.commit()


## The tube's cap at its nozzle end (a short blue cylinder; origin at the tube's middle like the body).
static func _cap_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 0.95
	var along := Basis(Vector3.BACK, -PI * 0.5)
	b.add_cylinder(Transform3D(along, Vector3(TUBE_LENGTH * 0.5, TUBE_R, 0.0)), TUBE_R * 0.7, TUBE_R * 0.6, 0.2, 10, TUBE_CAP, true)
	return b.commit()


## The paste ribbon the open tube lies beside: a squeezed white curl (a few overlapping balls on the table).
static func _paste_mesh() -> Mesh:
	var b := ArtKit.builder()
	b.ao_min = 1.0
	for k in 6:
		var a := k * 0.9
		var at := Vector3(TUBE_LENGTH * 0.5 + 0.3 + 0.1 * k, 0.05 + 0.02 * (k % 2), 0.2 + 0.12 * sin(a))
		b.add_sphere(Transform3D(Basis.from_scale(Vector3(1.3, 0.8, 1.0)), at), 0.065, 3, 8, PASTE)
	b.add_sphere(Transform3D(Basis(), Vector3(TUBE_LENGTH * 0.5 + 0.3 + 0.1 * 3, 0.12, 0.2)), 0.025, 2, 6, COAT_SPARKLE)
	return b.commit()
