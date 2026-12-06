## "Bread cat" look (Phase 1 Task 4g, apps/lab3d/docs/art-direction.md section 11) for a CatActor:
## the user's model assets/characters/bread_cat.glb (made in Blender by art_src/characters/bread_cat.py:
## a cheese-tabby cat with a "w" mouth in a kraft bakery bag, a baguette, a striped tail; one texture
## atlas, no armature). Only this file knows the model; the acting and its sync with the formula
## model are CatActor's.
##
## glb tree (each node's origin is its pivot; +z is the front, origin = the middle of the bag's
## bottom): BreadCat > Bag, Baguette, Body > Head, ArmL > HandL, ArmR > HandR, Tail > Tail2 > TailTip.
## build() makes 6 draw nodes under the actor's rig: Static (Bag + Baguette + Body merged into one
## mesh: they never move against each other), Head (nod / tilt at the neck), ArmR / ArmL (turned at
## the shoulder; HandL / HandR = the paw centre, the grip point), Tail and Tail2 (sway); with the
## actor's blob shadow the cat draws 7 (out of the bag, see below, Feet makes one more: 7 and 8). Their
## material is the storybook look on the atlas (ArtKit.toon_material: two-step cel shading under the
## island sun and a brown outline pass, Task 4g2), no engine lights.
##
## The whole cat, its bag too, can be `size` times as big (BreadCat.new(true, size); 2026-12-06: the soap
## lab's cat stands in its bag like every lab's, 1.4 times as big so its paws read close up), every part
## alike (its proportions kept: 2026-12-01 user "배율이 이상한데" when only the arms were bigger). The
## look's points (shoulders, hand, reach, neck, footprint, rim) follow. The default (in the bag, size 1)
## is unchanged.
##
## Out of the bag (BreadCat.new(false, size)): Static is the Body alone (no bag, no baguette), every part
## dropped so the body's bottom sits on two round cream feet (Feet: one mesh, on the atlas's cream paw) on
## the floor. The bag is then a prop on its own (bag_prop). (2026-12-01 the soap lab's cat stood so; the
## user turned it down on 2026-12-06: "빵고양이가 봉투를 벗고 나와있잖아".)
class_name BreadCat
extends CatLook

const SCENE := preload("res://assets/characters/bread_cat.glb")
## Paw centre (HandL / HandR) to the paw's front along the arm (measured on the arm mesh: 0.039 m).
const PAW_FRONT := 0.039
## The paw's half width across the arm (a box face it touches keeps the paw this far inside).
const PAW_HALF := 0.045
## Out of the bag: the body's bottom this high over the floor (m), on the feet (their middles, radii; m)
## and the atlas point of the cream paw colour (paint_arm's paw band, its underside) they are drawn with.
const OUT_BODY_Y := 0.06
const FOOT_AT := Vector3(0.1, 0.045, 0.07)
const FOOT_R := Vector3(0.085, 0.05, 0.11)
const CREAM_UV := Vector2(0.875, 0.55)

## In the bag (the default) or standing out of it; the whole cat's size (its bag too).
var bagged := true
var size := 1.0
## Out of the bag: how far every part is moved down (m, at size 1: the body's bottom from its height in
## the bag).
var drop := 0.0


func _init(in_bag := true, scale := 1.0) -> void:
	bagged = in_bag
	size = scale
	var model: Node3D = SCENE.instantiate()
	var cat := model.get_node("BreadCat") as Node3D
	var body := cat.get_node("Body") as MeshInstance3D
	if not bagged:
		drop = body.position.y + body.mesh.get_aabb().position.y - OUT_BODY_Y
	var down := Vector3(0.0, drop, 0.0)
	for i in 2:
		var arm := body.get_node("ArmR" if i == 0 else "ArmL") as Node3D
		var hand := arm.get_node("HandR" if i == 0 else "HandL") as Node3D
		shoulders[i] = (body.position + arm.position - down) * size
		hand_rest[i] = arm.basis * hand.position * size
	hand_reach = hand_rest[1].length()
	reach = hand_reach + PAW_FRONT * size
	paw_radius = PAW_HALF * size
	neck = (body.position + (body.get_node("Head") as Node3D).position - down) * size
	var box := (cat.get_node("Bag") as MeshInstance3D).mesh.get_aabb()
	if not bagged:
		box = body.mesh.get_aabb()
		box.position += body.position - down
	footprint = Vector2(box.size.x, box.size.z) * size
	rim = box.end.y * size
	# The ball where an overhand throw lets go (2026-10-23 user feedback: not below the arm): out to
	# the side beside the head (0.7 m wide), above the shoulder and a little forward. The launch point
	# is this hand: the cat is placed from it.
	hold_dir = Vector3(0.72, 0.45, 0.52)
	rest_dir = hand_rest[0].normalized()   # paws on the bag's rim, as modelled
	model.free()


func build(rig: Node3D) -> Dictionary:
	var model: Node3D = SCENE.instantiate()
	var cat := model.get_node("BreadCat") as Node3D
	var body := cat.get_node("Body") as MeshInstance3D
	var material := ArtKit.toon_material((body.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture)
	# Bag, baguette and body: one mesh (one draw call).
	var down := Transform3D(Basis.from_scale(Vector3.ONE * size), Vector3(0.0, -drop * size, 0.0))
	var st := SurfaceTool.new()
	var parts_in: Array = [cat.get_node("Bag"), cat.get_node("Baguette"), body] if bagged else [body]
	for part: MeshInstance3D in parts_in:
		st.append_from(part.mesh, 0, down * part.transform)
	var static_mesh := MeshInstance3D.new()
	static_mesh.name = "Static"
	static_mesh.mesh = st.commit()
	rig.add_child(static_mesh)
	var arms: Array[Node3D] = []
	var hands: Array[Node3D] = []
	var parts := {"body": static_mesh, "eyes": null}
	for node_name in ["Head", "ArmR", "ArmL", "Tail"]:
		var node := body.get_node(node_name) as Node3D
		var rig_xf := down * body.transform * node.transform
		body.remove_child(node)
		for n in [node] + node.find_children("*", "", true, false):
			n.owner = null   # it leaves the model scene
		node.transform = rig_xf
		rig.add_child(node)
		match node_name:
			"Head":
				parts.head = node
			"Tail":
				parts.tail = node
				parts.tail2 = node.get_node("Tail2")
			_:
				arms.append(node)
				hands.append(node.get_node("HandR" if node_name == "ArmR" else "HandL"))
	parts.arms = arms
	parts.hands = hands
	if not bagged:
		var feet := MeshInstance3D.new()
		feet.name = "Feet"
		feet.mesh = feet_mesh()
		feet.scale = Vector3.ONE * size
		rig.add_child(feet)
	model.free()
	for mi in rig.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = material
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return parts


## Out of the bag: the two round cream feet under the body (look space), smooth, on the atlas's cream.
static func feet_mesh() -> Mesh:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 14
	sphere.rings = 7
	var src := sphere.get_mesh_arrays()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var verts: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = src[Mesh.ARRAY_NORMAL]
	var index: PackedInt32Array = src[Mesh.ARRAY_INDEX]
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * FOOT_AT.x, FOOT_AT.y, FOOT_AT.z)
		for k in index:
			var v: Vector3 = verts[k] / 0.5   # SphereMesh: radius 0.5
			var n: Vector3 = normals[k]
			st.set_uv(CREAM_UV)
			st.set_normal(Vector3(n.x / FOOT_R.x, n.y / FOOT_R.y, n.z / FOOT_R.z).normalized())
			st.add_vertex(at + v * FOOT_R)
	st.index()
	return st.commit()


## The kraft bag with its baguette standing on the floor (its bottom's middle at the origin): a prop
## beside a cat out of the bag, in the cat's storybook material.
static func bag_prop() -> Node3D:
	var model: Node3D = SCENE.instantiate()
	var cat := model.get_node("BreadCat") as Node3D
	var bag := cat.get_node("Bag") as MeshInstance3D
	var st := SurfaceTool.new()
	for part: MeshInstance3D in [bag, cat.get_node("Baguette")]:
		st.append_from(part.mesh, 0, part.transform)
	var mi := MeshInstance3D.new()
	mi.name = "Bag"
	mi.mesh = st.commit()
	mi.material_override = ArtKit.toon_material((bag.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.free()
	return mi
