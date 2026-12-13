extends Node3D

const TYPES := ["wall", "floor", "arch", "pillar"]
const COLORS := [Color("8aa4c9"), Color("475b72"), Color("ffca78"), Color("84e3d0")]
var pieces: Array[Mesh] = []
var camera := Camera3D.new()
var ghost := MeshInstance3D.new()
var hud := Label.new()
var placed: Array[MeshInstance3D] = []
var kind := 0
var step := 0

static func snap_position(pos: Vector3) -> Vector3:
	return Vector3(snappedf(pos.x, 2.0), 0.0, snappedf(pos.z, 2.0))

func load_fixture(id: String) -> Mesh:
	var path := "res://meshes/" + id + ".glb"
	var root: Node
	if ResourceLoader.exists(path, "PackedScene"):
		root = (load(path) as PackedScene).instantiate()
	else:
		# A first headless run can precede editor import.
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		var result := doc.append_from_buffer(FileAccess.get_file_as_bytes(path), "", state)
		assert(result == OK)
		root = doc.generate_scene(state)
	var node := root as MeshInstance3D
	if node == null:
		node = root.find_children("*", "MeshInstance3D", true, false)[0]
	var mesh := node.mesh
	root.free()
	return mesh

func paint(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	if color.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat

func _ready() -> void:
	for id in ["wall", "floor", "arch"]:
		pieces.append(load_fixture(id))
	var post := BoxMesh.new()
	post.size = Vector3(0.4, 3.1, 0.4)
	pieces.append(post)
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 14
	camera.position = Vector3(8, 12, 16)
	camera.look_at(Vector3(0, 1, 0))
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-55, -32, 0)
	sun.shadow_enabled = true
	for i in range(-6, 7):
		for axis in [Vector3.RIGHT, Vector3.BACK]:
			var line := MeshInstance3D.new()
			var bar := BoxMesh.new()
			bar.size = Vector3(0.025, 0.01, 24) if axis.x else Vector3(24, 0.01, 0.025)
			line.mesh = bar
			line.position = axis * (i * 2.0) + Vector3.DOWN * 0.14
			line.material_override = paint(Color("58718a"))
			add_child(line)
	for x in [-2, 0, 2]:
		for z in [-2, 0, 2]:
			place(1, Vector3(x, 0, z), 0)
	place(2, Vector3(0, 0, -2), 0)
	place(0, Vector3(-2, 0, 0), 1)
	for p in [Vector3(-2, 0, -2), Vector3(2, 0, -2), Vector3(-2, 0, 2)]:
		place(3, p, 0)
	add_child(ghost)
	ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(hud)
	hud.position = Vector2(24, 18)
	hud.add_theme_font_size_override("font_size", 21)
	update_preview()

func pose(node: MeshInstance3D, index: int, point: Vector3, turns: int) -> void:
	node.mesh = pieces[index]
	node.position = snap_position(point)
	# The tile's top is the walking surface. BoxMesh is centered by default.
	node.position.y = [0.0, -0.12, 0.0, 1.55][index]
	node.rotation.y = deg_to_rad(turns * 90)

func footprint(index: int, turns: int) -> Vector2:
	var size := pieces[index].get_aabb().size
	return Vector2(size.x, size.z) if turns % 2 == 0 else Vector2(size.z, size.x)

func can_place(index: int, point: Vector3, turns: int) -> bool:
	var size := footprint(index, turns)
	for item in placed:
		# Floor and structure occupy different vertical layers.
		if (item.mesh == pieces[1]) != (index == 1):
			continue
		var offset := (item.position - snap_position(point)).abs()
		var facing := roundi(item.rotation.y / (PI / 2.0))
		var limit := (size + footprint(pieces.find(item.mesh), facing)) * 0.5
		# Touching edges are valid. Keep a small tolerance for imported floats.
		if offset.x < limit.x - 0.00001 and offset.z < limit.y - 0.00001:
			return false
	return true

func place(index: int, point: Vector3, turns: int) -> void:
	if not can_place(index, point, turns):
		return
	var item := MeshInstance3D.new()
	pose(item, index, point, turns)
	item.material_override = paint(COLORS[index])
	add_child(item)
	placed.append(item)

func update_preview() -> void:
	var mouse := get_viewport().get_mouse_position()
	var hit: Variant = Plane(Vector3.UP).intersects_ray(camera.project_ray_origin(mouse), camera.project_ray_normal(mouse))
	ghost.visible = hit != null
	if not ghost.visible:
		return
	pose(ghost, kind, hit, step)
	var ok := can_place(kind, hit, step)
	ghost.material_override = paint(Color("6cf7cf99") if ok else Color("ff615599"))
	hud.text = "1 Wall   2 Floor   3 Arch   4 Pillar     R Turn     Click Place     Right click Undo\n%s   %s°   %s" % [TYPES[kind], step * 90, "Ready" if ok else "Footprint blocked"]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			step = (step + 1) % 4
		elif event.keycode >= KEY_1 and event.keycode <= KEY_4:
			kind = event.keycode - KEY_1
	if event is InputEventMouseButton and event.pressed:
		update_preview()
		if event.button_index == MOUSE_BUTTON_LEFT and ghost.visible:
			place(kind, ghost.position, step)
		elif event.button_index == MOUSE_BUTTON_RIGHT and not placed.is_empty():
			placed.pop_back().queue_free()
	update_preview()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_SIZE_CHANGED and is_node_ready():
		update_preview()
