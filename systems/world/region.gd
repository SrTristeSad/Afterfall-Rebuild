extends Node3D
## Primeira região determinística, com IDs de recursos independentes dos nós.
const Terrain = preload("res://systems/world/terrain.gd")
const Vegetation = preload("res://systems/environment/vegetation_visuals.gd")
const Paths = preload("res://systems/world/rural_paths.gd")
const Clock = preload("res://systems/environment/day_cycle.gd")
const Model = preload("res://components/model_fit.gd")
const Catalog = preload("res://data/item_catalog.gd")
const Furniture = preload("res://systems/world/furniture_art.gd")

var terrain := Terrain.new()
var vegetation := Vegetation.new()
var sky: ProceduralSkyMaterial
var sun: DirectionalLight3D
var environment: Environment
var targets: Dictionary = {}
var collected: Array[String] = []
var seed_value: int
var materials: Dictionary = {}
var house: Node3D
var door: StaticBody3D
var door_open: bool = false
var tree_instances: Dictionary = {}

func material(color: Color) -> StandardMaterial3D:
	var key := color.to_html()
	if not materials.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 0.85
		materials[key] = m
	return materials[key]

func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, solid: bool = true) -> Node3D:
	var root: Node3D = StaticBody3D.new() if solid else Node3D.new()
	parent.add_child(root)
	root.position = pos
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.material_override = material(color)
	root.add_child(mesh)
	if solid:
		collider(root, Vector3.ZERO, size)
	return root

func collider(parent: Node3D, pos: Vector3, size: Vector3) -> void:
	var c := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(maxf(0.04, size.x), maxf(0.04, size.y), maxf(0.04, size.z))
	c.shape = sh
	c.position = pos
	parent.add_child(c)

func setup(world_seed: int, removed: Array) -> void:
	seed_value = world_seed
	collected.assign(removed)
	make_sky()
	terrain.generate(seed_value, true)
	make_ground()
	make_house()
	make_workshop()
	make_abandoned_car()
	make_forest()
	make_shrubs()
	for side in [-1.0, 1.0]:
		var boundary := StaticBody3D.new()
		add_child(boundary)
		boundary.position = Vector3(side * 120, 5, 0)
		collider(boundary, Vector3.ZERO, Vector3(1, 25, 240))
		var end := StaticBody3D.new()
		add_child(end)
		end.position = Vector3(0, 5, side * 120)
		collider(end, Vector3.ZERO, Vector3(240, 25, 1))

func make_sky() -> void:
	var world_env := WorldEnvironment.new()
	environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky_res := Sky.new()
	sky = ProceduralSkyMaterial.new()
	sky.sun_angle_max = 16.0
	sky_res.sky_material = sky
	environment.sky = sky_res
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_sky_contribution = 0.25
	environment.fog_enabled = true
	environment.fog_light_color = Color("#b6c6bc")
	environment.fog_density = 0.0028
	world_env.environment = environment
	add_child(world_env)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55.0
	add_child(sun)
	update_light(0)

func update_light(elapsed: float) -> void:
	var light := Clock.sample(elapsed)
	sky.sky_top_color = light.top
	sky.sky_horizon_color = light.horizon
	sky.ground_bottom_color = light.ground
	sky.ground_horizon_color = light.horizon
	sun.light_color = light.sun_color
	sun.light_energy = light.sun_energy
	sun.rotation_degrees = Vector3(-float(light.elevation), float(light.azimuth), 0)
	environment.ambient_light_color = light.ambient_color
	environment.ambient_light_energy = light.ambient_energy

func make_ground() -> void:
	var ground := StaticBody3D.new()
	ground.name = "Terrain"
	add_child(ground)
	var mesh := MeshInstance3D.new()
	mesh.mesh = terrain.make_mesh()
	var shader := ShaderMaterial.new()
	shader.shader = preload("res://shaders/terrain.gdshader")
	shader.set_shader_parameter("surface_grain", Terrain.ground_grain())
	# Dirt entrance connects the road to dwelling.
	var mask := Image.create(480, 480, false, Image.FORMAT_R8)
	mask.fill(Color.BLACK)
	for z in range(5, 45):
		Paths.stamp(mask, Vector2(0, z))
	for x in range(0, 15):
		Paths.stamp(mask, Vector2(x, 16))
	for z in range(2,17):
		Paths.stamp(mask, Vector2(12,z))
	shader.set_shader_parameter("roads_enabled", true)
	shader.set_shader_parameter("road_mask", ImageTexture.create_from_image(mask))
	mesh.material_override = shader
	ground.add_child(mesh)
	var col := CollisionShape3D.new()
	col.shape = mesh.mesh.create_trimesh_shape()
	ground.add_child(col)
	var water_mesh := MeshInstance3D.new()
	water_mesh.mesh = terrain.make_water_mesh()
	water_mesh.position.y = Terrain.WATER_Y
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color("#508b91")
	surface.roughness = 0.32
	surface.metallic = 0.1
	water_mesh.material_override = surface
	add_child(water_mesh)

func ground_at(x: float, z: float) -> Vector3:
	return Vector3(x, terrain.height_at(x, z), z)

func add_prop(parent: Node3D, path: String, at: Vector3, size: float, solid: bool = true, by_width: bool = false) -> Node3D:
	var root: Node3D = StaticBody3D.new() if solid else Node3D.new()
	parent.add_child(root)
	root.position = at
	var art := Model.attach(root, path, Vector3.ZERO, size, by_width)
	if art != null and solid:
		var bounds: Vector3 = art.get_meta("model_size")
		collider(root, Vector3(0, bounds.y / 2, 0), bounds)
	return root

func register_target(node: Node3D, id: String, title: String, action: String, payload: Dictionary = {}) -> void:
	node.set_meta("target_id", id)
	node.set_meta("title", title)
	node.set_meta("action", action)
	node.set_meta("payload", payload)
	targets[id] = node

func pickup(id: String, kind: String, qty: int, at: Vector3, size: float, parent: Node3D = null) -> void:
	if parent == null:
		parent = self
	if collected.has(id):
		return
	var root := Area3D.new()
	root.collision_layer = 2
	root.collision_mask = 0
	parent.add_child(root)
	root.position = at
	var art := Model.attach(root, Catalog.definition(kind).model, Vector3.ZERO, size, true)
	var bounds: Vector3 = art.get_meta("model_size") if art else Vector3.ONE * size
	collider(root, Vector3(0, bounds.y * 0.5, 0), bounds + Vector3.ONE * 0.20)
	register_target(root, id, "%s ×%d" % [Catalog.label(kind), qty], "pickup", {kind: qty})

func make_house() -> void:
	house = Node3D.new()
	house.name = "CasaAbandonada"
	add_child(house)
	house.position = ground_at(0, -1.0)
	var stone := Color("#88877a")
	var plaster := Color("#c2b5a0")
	var trim := Color("#655344")
	var roof := Color("#515b59")
	box(house, Vector3(0, 0.06, 0), Vector3(8.3, 0.12, 6.3), stone)
	box(house, Vector3(0, 0.13, 0), Vector3(8, 0.07, 6), Color("#947a5c"))
	for x in range(-7, 8):
		box(house, Vector3(x * 0.53, 0.172, 0), Vector3(0.012, 0.01, 5.85), trim, false)
	# Four walls. Openings remain physically traversable.
	box(house, Vector3(0, 1.55, -3), Vector3(8.2, 2.8, 0.24), plaster)
	for side in [-1.0, 1.0]:
		box(house, Vector3(side * 4, 1.55, 0), Vector3(0.24, 2.8, 6), plaster)
		box(house, Vector3(side * 2.28, 0.58, 3), Vector3(3.44, 0.85, 0.24), plaster)
		box(house, Vector3(side * 2.28, 2.64, 3), Vector3(3.44, 0.62, 0.24), plaster)
		for x in [0.75, 3.8]:
			box(house, Vector3(side * x, 1.66, 3), Vector3(0.45, 1.4, 0.24), plaster)
		# Narrow window frame with transparent view and solid sill.
		box(house, Vector3(side * 2.30, 1.72, 3), Vector3(0.07, 1.40, 0.28), trim)
		box(house, Vector3(side * 2.30, 1.04, 3), Vector3(2.77, 0.09, 0.35), trim)
		box(house, Vector3(side * 2.30, 2.31, 3), Vector3(2.77, 0.09, 0.28), trim)
		# Two independent roof planes with an overhang.
		var panel := box(house, Vector3(side * 2.11, 3.63, 0), Vector3(4.76, 0.18, 6.75), roof)
		panel.rotation.z = -side * deg_to_rad(18)
		for i in range(13):
			var seam := box(panel, Vector3(0, 0.10, -3.1 + i * 0.51), Vector3(4.72, 0.055, 0.04), roof.lightened(0.10), false)
			seam.name = "RoofSeam"
	# Gables, wooden door frame, and step.
	for z in [-3.04, 3.04]:
		var gable := MeshInstance3D.new()
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v in [Vector3(-4,2.95,z),Vector3(0,4.28,z),Vector3(4,2.95,z), Vector3(4,2.95,z),Vector3(0,4.28,z),Vector3(-4,2.95,z)]:
			st.add_vertex(v)
		st.generate_normals()
		gable.mesh = st.commit()
		gable.material_override = material(plaster)
		house.add_child(gable)
	box(house, Vector3(0, 2.68, 3), Vector3(1.2, 0.56, 0.24), plaster)
	box(house, Vector3(0, 0.05, 3.42), Vector3(1.65, 0.10, 0.72), stone)
	for x in [-0.57, 0.57]:
		box(house, Vector3(x, 1.27, 3.03), Vector3(0.13, 2.2, 0.27), trim)
	door = StaticBody3D.new()
	house.add_child(door)
	door.position = Vector3(-0.5, 0.16, 3.02)
	box(door, Vector3(0.5, 1.0, 0), Vector3(1.0, 2.0, 0.11), Color("#6e6554"), false)
	for y in [0.40, 1.10, 1.75]:
		box(door, Vector3(0.5, y, 0.062), Vector3(0.82, 0.07, 0.055), trim, false)
	box(door, Vector3(0.85, 0.95, 0.1), Vector3(0.12, 0.06, 0.09), Color("#989587"), false)
	collider(door, Vector3(0.5, 1.0, 0), Vector3(1.0, 2.0, 0.13))
	register_target(door, "casa_porta", "Porta da casa", "door")
	# Real licensed props. Their interaction and collision are separate.
	var table := add_prop(house, "res://assets/furniture/table.glb", Vector3(-2.25, 0.18, -0.35), 0.92)
	table.name = "Mesa"
	add_prop(house, "res://assets/furniture/chair.glb", Vector3(-2.25, 0.18, 1.10), 0.95)
	add_prop(house, "res://assets/furniture/kitchenFridge.glb", Vector3(-3.18, 0.18, -2.22), 1.85)
	add_prop(house, "res://assets/furniture/kitchenCabinet.glb", Vector3(-1.5, 0.18, -2.22), 0.93)
	var bed := add_prop(house, "res://assets/furniture/bedSingle.glb", Vector3(2.55, 0.18, -1.70), 0.66)
	register_target(bed, "casa_cama", "Cama • descansar", "rest")
	add_prop(house, "res://assets/furniture/bookcaseOpen.glb", Vector3(3.28, 0.18, 1.85), 1.65)
	pickup("casa_maca", "apple", 2, Vector3(-2.52, 1.10, -0.35), 0.18, house)
	pickup("casa_conserva", "canned_food", 2, Vector3(-1.98, 1.10, -0.35), 0.18, house)
	pickup("casa_agua", "clean_water", 3, Vector3(-2.24, 1.10, -0.08), 0.13, house)
	pickup("casa_madeira", "wood", 3, Vector3(3.25, 0.18, 0.86), 0.65, house)

func make_workshop() -> void:
	var workshop := Node3D.new()
	workshop.name = "Oficina"
	add_child(workshop)
	workshop.position = ground_at(12, 0)
	box(workshop, Vector3(0, 0.065, 0), Vector3(5.3, 0.13, 4.6), Color("#77766a"))
	for x in [-2.4, 2.4]:
		for z in [-2.0, 2.0]:
			box(workshop, Vector3(x, 1.45, z), Vector3(0.16, 2.9, 0.16), Color("#645744"))
	box(workshop, Vector3(0, 2.85, 0), Vector3(5.5, 0.14, 4.8), Color("#626a65"))
	for kind in ["furnace", "recycler", "bench"]:
		var machine := StaticBody3D.new()
		workshop.add_child(machine)
		machine.position = Vector3(-1.35 if kind == "furnace" else 1.35, 0.14, -0.4) if kind != "bench" else Vector3(0,0.14,-1.45)
		Furniture.attach(machine, kind)
		var bounds: Vector3 = Furniture.SIZES[kind]
		collider(machine, Vector3(0, bounds.y * 0.5, 0), bounds)
		var titles := {"furnace":"Fornalha universal", "recycler":"Recicladora universal", "bench":"Bancada de recuperação"}
		register_target(machine, kind, titles[kind], kind)
		var sign := Label3D.new()
		sign.position = Vector3(0, 1.54, 0.1)
		sign.text = {"furnace":"FORNALHA", "recycler":"RECICLADORA", "bench":"BANCADA"}[kind]
		sign.font_size = 36
		sign.pixel_size = 0.006
		sign.modulate = Color("#e3d9c3")
		sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		machine.add_child(sign)

func make_abandoned_car() -> void:
	var car := add_prop(self, "res://assets/car/sedan.glb", ground_at(7, 16), 4.2, true, true)
	car.rotation.y = 0.42
	if not collected.has("carro_sucata"):
		register_target(car, "carro_sucata", "Carro abandonado • recuperar sucata", "salvage", {"scrap_iron": 6})
	pickup("carro_placa", "scrap_iron", 3, ground_at(8.5, 18.5), 0.6)

func make_forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value ^ 9473
	var groups: Dictionary = {}
	for i in range(520):
		var x := rng.randf_range(-110, 110)
		var z := rng.randf_range(-110, 110)
		if Vector2(x,z).length() < 24 or (absf(x)<4 and z>0 and z<46) or not terrain.dry_area(Vector2(x,z), 1.4):
			continue
		var pine := rng.randf() < 0.52
		var variant := rng.randi_range(0, 2)
		var height := rng.randf_range(3.5, 8.0)
		var key := "%d_%d" % [int(pine), variant]
		var angle := rng.randf_range(0, TAU)
		var tree_id := "tree_%d" % i
		if collected.has(tree_id):
			continue
		if not groups.has(key):
			groups[key] = {"mesh": vegetation.tree(pine, variant), "poses": [], "ids": []}
		var p := ground_at(x,z)
		groups[key].poses.append(Transform3D(Basis(Vector3.UP, angle).scaled(Vector3.ONE * height), p))
		groups[key].ids.append(tree_id)
		var trunk := StaticBody3D.new()
		add_child(trunk)
		trunk.position = p
		collider(trunk, Vector3(0, height * 0.28, 0), Vector3(height * 0.09, height * 0.56, height * 0.09))
		register_target(trunk, tree_id, "Árvore • cortar com machado", "harvest_tree", {"wood": 4})
	for group in groups.values():
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = group.mesh
		multi.instance_count = group.poses.size()
		for i in range(group.poses.size()):
			multi.set_instance_transform(i, group.poses[i])
			tree_instances[group.ids[i]] = [multi, i]
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = multi
		instance.material_override = vegetation.wind_material()
		add_child(instance)

func make_shrubs() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value ^ 13578
	for variant in range(4):
		var poses: Array[Transform3D] = []
		for i in range(95):
			var point := Vector2(rng.randf_range(-110,110), rng.randf_range(-110,110))
			if point.length() < 14 or (absf(point.x)<4 and point.y>0 and point.y<46) or (absf(point.x-12)<4 and point.y>0 and point.y<20):
				continue
			if not terrain.dry_area(point, 0.9):
				continue
			var size := rng.randf_range(0.45,1.05)
			poses.append(Transform3D(Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(Vector3.ONE*size),ground_at(point.x,point.y)))
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = vegetation.shrub(variant)
		multi.instance_count = poses.size()
		for i in range(poses.size()):
			multi.set_instance_transform(i, poses[i])
		var mesh := MultiMeshInstance3D.new()
		mesh.multimesh = multi
		mesh.material_override = vegetation.wind_material()
		add_child(mesh)

func mark_collected(id: String) -> void:
	if collected.has(id) or not targets.has(id):
		return
	collected.append(id)
	var node: Node3D = targets[id]
	targets.erase(id)
	if tree_instances.has(id):
		var data: Array = tree_instances[id]
		var multi: MultiMesh = data[0]
		multi.set_instance_transform(data[1], Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.001), Vector3(0,-100,0)))
		tree_instances.erase(id)
		node.queue_free()
	elif node is Area3D:
		node.queue_free()
	else:
		node.remove_meta("target_id")

func toggle_door() -> void:
	door_open = not door_open
	door.rotation.y = -PI / 2 if door_open else 0
