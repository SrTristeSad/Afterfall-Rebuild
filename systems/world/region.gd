extends Node3D
## Região determinística. IDs locais + coordenada persistem independentemente dos nós.
const Terrain = preload("res://systems/world/terrain.gd")
const Vegetation = preload("res://systems/environment/vegetation_visuals.gd")
const Paths = preload("res://systems/world/rural_paths.gd")
const Layout = preload("res://systems/world/world_layout.gd")
const Donor=preload("res://actors/vehicles/abandoned_car.gd")
const Salvage=preload("res://systems/vehicles/donor_salvage.gd")
const PropSalvage=preload("res://systems/recycling/prop_salvage.gd")
const SalvageProp=preload("res://actors/props/salvage_prop.gd")
const Model = preload("res://components/model_fit.gd")
const Catalog = preload("res://data/item_catalog.gd")
const Storage = preload("res://systems/inventory/regional_storage.gd")
const Sites = preload("res://systems/world/exploration_sites.gd")
const Population=preload("res://systems/world/population_plan.gd")
var population:Dictionary={}
const Zombie=preload("res://actors/threats/zombie.gd")
const Build=preload("res://systems/construction/build_layout.gd")
const Piece=preload("res://systems/construction/build_piece.gd")
const Placement=preload("res://systems/construction/build_placement.gd")
const Deer=preload("res://actors/wildlife/deer.gd")
const Farm=preload("res://systems/agriculture/farm.gd")
const Plot=preload("res://systems/agriculture/plot.gd")
const CropArt=preload("res://systems/agriculture/crop_visuals.gd")
const Fish=preload("res://systems/ecosystem/fish_stock.gd")
const Woodland=preload("res://systems/ecosystem/woodland.gd")
const Furniture = preload("res://systems/world/furniture_art.gd")

const Network=preload("res://systems/automation/network.gd")
var network:Dictionary=Network.initial()
var network_visual:MultiMeshInstance3D
var network_visual_dirty:bool=true
const Machine=preload("res://systems/industry/machine.gd")
const Recipes=preload("res://systems/industry/recipes.gd")
var machines:Dictionary={}
const MachineVisual=preload("res://actors/industry/machine_visual.gd")
var machine_visuals:Dictionary={}

func attach_machine_visual(id:String,node:Node3D,kind:String)->void:
	var visual:=MachineVisual.new()
	visual.name="MachineVisual"
	node.add_child(visual)
	visual.setup(kind)
	machine_visuals[id]=visual
	visual.sync(machines[id],0.0)

func refresh_machine_visuals(elapsed:float,observer:Vector3,legacy:RefCounted=null)->void:
	for id in machine_visuals:
		var visual:Node3D=machine_visuals[id]
		if not is_instance_valid(visual) or not machines.has(id): continue
		var nearby:bool=visual.global_position.distance_squared_to(observer)<=MachineVisual.RANGE_SQUARED
		visual.visible=nearby
		if nearby:
			visual.sync(machines[id],elapsed,legacy if coord==Vector2i.ZERO and id in ["furnace","recycler"] else null)


var terrain := Terrain.new()
var shrub_meshes:Array[MultiMesh]=[]
var ground_bundle:Dictionary={}
static var base_road_masks:Dictionary={}
var vegetation := Vegetation.new()
var coord := Vector2i.ZERO
var description: Dictionary = {}
var extra_site: Dictionary = {}
var storage := Storage.new()
var bridges: Array[Rect2] = []
var targets: Dictionary = {}
var collected: Array[String] = []
var seed_value: int
var materials: Dictionary = {}
var house: Node3D
var door: StaticBody3D
var door_open: bool = false
var tree_instances: Dictionary = {}
var water_material:ShaderMaterial
var threat: CharacterBody3D
var threats:Dictionary={}
var buildings:Dictionary={}
var build_nodes:Dictionary={}
var farm_art:RefCounted=CropArt.new()
var plots:Dictionary={}
var plot_nodes:Dictionary={}
var fish_cells:Dictionary={}
var regrowth:Dictionary={}
var woodland:Dictionary=Woodland.initial()
var woodland_nodes:Dictionary={}
var scar_nodes:Dictionary={}
var woodland_visual_day:int=-1
var ecology_tick:float=-1.0
var world_seed_value:int
var deer:CharacterBody3D
var animal_wait:float=0.0
const ANIMAL_SECTORS:=[Vector2i.ZERO,Vector2i(-1,0),Vector2i(1,-1),Vector2i(-2,-1),Vector2i(2,2),Vector2i(0,2)]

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

func setup(world_seed: int, region_coord: Vector2i, profile: RefCounted, state: Dictionary) -> void:
	world_seed_value=world_seed
	coord = region_coord
	seed_value = Layout.region_seed(world_seed,coord)
	description = profile.descriptions[coord]
	terrain = profile.build(coord) if ground_bundle.is_empty() else ground_bundle.terrain
	collected.assign(state.get("collected",[]))
	storage.setup(state)
	machines=state.get("machines",{}).duplicate(true)
	network=state.get("network",Network.initial()).duplicate(true)
	extra_site=Sites.choose(seed_value,coord,terrain) if ground_bundle.is_empty() else ground_bundle.site
	make_ground(profile)
	if coord == Vector2i.ZERO:
		make_house()
		make_workshop()
		make_kitchen()
		make_abandoned_car()
	elif description.kind == "house":
		make_house(description.at)
	elif description.kind == "outpost":
		make_outpost(description.at)
	if state.get("door_open",false) and is_instance_valid(door):
		toggle_door()
	Sites.build(self,extra_site)
	buildings=state.get("buildings",{}).duplicate(true)
	population=Population.make(seed_value,coord,terrain,description,extra_site)
	make_road_salvage()
	make_contextual_salvage()
	for id in storage.drops:
		spawn_drop(id)
	make_bridges()
	make_forest()
	make_shrubs()
	make_boundary()
	make_threat(state.get("threat",{}),state.get("extra_threats",{}))
	for id in buildings:
		spawn_build(id)
	plots=state.get("plots",{}).duplicate(true)
	fish_cells=state.get("fish_cells",{}).duplicate(true)
	regrowth=state.get("regrowth",{}).duplicate(true)
	woodland=state.get("woodland",Woodland.initial()).duplicate(true)
	for id in regrowth:
		spawn_scar(id)
	for id in woodland.trees:
		spawn_wild_tree(id,float(woodland.day)*Woodland.DAY)
	for id in plots:
		spawn_plot(id)
	var animal:Dictionary=state.get("animal",{})
	animal_wait=float(animal.get("wait",0.0))
	if wildlife_here() and animal_wait==0.0:
		spawn_deer(animal)

func make_boundary() -> void:
	if absi(coord.x) == Layout.RADIUS:
		var wall := StaticBody3D.new()
		add_child(wall)
		wall.position = Vector3(signi(coord.x)*Layout.HALF,10,0)
		collider(wall,Vector3.ZERO,Vector3(1,60,Layout.SIZE+1))
	if absi(coord.y) == Layout.RADIUS:
		var wall := StaticBody3D.new()
		add_child(wall)
		wall.position = Vector3(0,10,signi(coord.y)*Layout.HALF)
		collider(wall,Vector3.ZERO,Vector3(Layout.SIZE+1,60,1))

func road_x(z: float) -> float:
	# A small detour keeps the origin dwelling out of the north/south road.
	if coord == Vector2i.ZERO:
		return -9.0*(1.0-smoothstep(5.0,17.0,absf(z+1.0)))
	return 0.0

func road_near(p: Vector2, margin: float = 4.0) -> bool:
	if absf(p.x-road_x(p.y)) < margin or absf(p.y-16.0) < margin:
		return true
	if coord != Vector2i.ZERO and description.kind != "forest":
		var site: Vector2 = description.at
		if absf(p.y-site.y-5.0) < margin and p.x >= minf(0.0,site.x)-margin and p.x <= maxf(0.0,site.x)+margin:
			return true
	return false

func site_near(p: Vector2, margin: float) -> bool:
	if coord == Vector2i.ZERO:
		return p.length() < margin
	return description.kind != "forest" and p.distance_to(description.at) < margin

func stamp_road(mask: Image, at: Vector2) -> void:
	# Paths.stamp uses an old 240m domain; scale to this region's real 244m extent.
	Paths.stamp(mask,at*(Paths.MAP_EDGE/Layout.HALF))

# The two common road networks are identical across worlds and sectors.
# Duplicating their R8 image is cheaper than painting ~500 circles each time.
func road_mask(reuse_base:bool=true)->Image:
	var origin:=coord==Vector2i.ZERO
	var mask:Image
	if reuse_base and base_road_masks.has(origin):
		mask=base_road_masks[origin].duplicate()
	else:
		mask=Image.create(Paths.MASK_SIZE,Paths.MASK_SIZE,false,Image.FORMAT_R8)
		mask.fill(Color.BLACK)
		for z in range(-122,123):
			stamp_road(mask,Vector2(road_x(z),z))
		for x in range(-122,123):
			stamp_road(mask,Vector2(x,16))
		if reuse_base:
			base_road_masks[origin]=mask.duplicate()
	if origin:
		for z in range(2,17):
			stamp_road(mask,Vector2(12,z))
		for x in range(-9,1):
			stamp_road(mask,Vector2(x,5))
	elif description.kind != "forest":
		var site: Vector2=description.at
		for x in range(floori(minf(0,site.x)),ceili(maxf(0,site.x))+1):
			stamp_road(mask,Vector2(x,site.y+5))
	if not extra_site.is_empty():
		var at:Vector2=extra_site.at
		for z in range(16,ceili(at.y-4)+1):
			stamp_road(mask,Vector2(at.x,z))
	return mask

func make_ground(profile: RefCounted) -> void:
	var ground := StaticBody3D.new()
	ground.name = "Terrain"
	add_child(ground)
	var mesh := MeshInstance3D.new()
	if ground_bundle.is_empty():
		ground_bundle={"terrain":terrain,"mesh":terrain.make_mesh(profile,Layout.origin(coord)),"site":extra_site.duplicate(true)}
		var shader := ShaderMaterial.new()
		shader.shader = preload("res://shaders/terrain.gdshader")
		shader.set_shader_parameter("surface_grain", Terrain.ground_grain())
		var mask:=road_mask()
		shader.set_shader_parameter("roads_enabled",true)
		shader.set_shader_parameter("region_origin",Layout.origin(coord))
		shader.set_shader_parameter("road_mask",ImageTexture.create_from_image(mask))
		ground_bundle.shader=shader
		ground_bundle.shape=ground_bundle.mesh.create_trimesh_shape()
		ground_bundle.water=terrain.make_water_mesh()
	mesh.mesh=ground_bundle.mesh
	mesh.material_override=ground_bundle.shader
	ground.add_child(mesh)
	var col := CollisionShape3D.new()
	col.shape = ground_bundle.shape
	ground.add_child(col)
	var water_mesh := MeshInstance3D.new()
	water_mesh.mesh = ground_bundle.water
	if water_mesh.mesh.get_surface_count() == 0:
		water_mesh.free()
		return
	water_mesh.position.y = Terrain.WATER_Y
	water_material = ShaderMaterial.new()
	water_material.shader=preload("res://shaders/water_surface.gdshader")
	water_material.set_shader_parameter("river_side",float(profile.center.river_side))
	water_material.set_shader_parameter("river_phase",profile.center.river_phase)
	water_mesh.material_override = water_material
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

# Salvage props are actual world geometry; collected IDs suppress both
# rendering and collision on later visits, without changing older loot IDs.
func salvage_prop(parent:Node3D,id:String,path:String,at:Vector3,size:float,title:String,reward:Dictionary,by_width:bool=false,yaw:float=0.0)->Node3D:
	if collected.has(id): return null
	var prop:=SalvageProp.new()
	parent.add_child(prop)
	prop.position=at
	prop.rotation.y=yaw
	prop.setup(id,path,size,by_width,title,reward,PropSalvage.count(id,collected))
	register_target(prop,id,str(prop.get_meta("title")),"prop_salvage",prop.next_reward())
	return prop

func strip_prop(id:String,inventory:RefCounted)->Dictionary:
	if PropSalvage.steps(id)==0 or not targets.has(id) or collected.has(id): return {}
	var prop:Node3D=targets[id]
	var index:int=prop.progress
	var reward:Dictionary=prop.next_reward()
	if reward.is_empty() or not inventory.change(reward): return {}
	prop.detach_current()
	if prop.progress>=PropSalvage.steps(id):
		mark_collected(id)
	else:
		collected.append(PropSalvage.marker(id,index))
	return reward

func register_target(node: Node3D, id: String, title: String, action: String, payload: Dictionary = {}) -> void:
	node.set_meta("target_id", id)
	node.set_meta("region_coord",coord)
	node.set_meta("title", title)
	node.set_meta("action", action)
	node.set_meta("payload", payload)
	targets[id] = node

func pickup(id: String, kind: String, qty: int, at: Vector3, size: float, parent: Node3D = null, model_override: String = "") -> void:
	if parent == null:
		parent = self
	if collected.has(id):
		return
	var root := Area3D.new()
	root.collision_layer = 2
	root.collision_mask = 0
	parent.add_child(root)
	root.position = at
	var art := Model.attach(root, Catalog.definition(kind).model if model_override.is_empty() else model_override, Vector3.ZERO, size, true)
	var bounds: Vector3 = art.get_meta("model_size") if art else Vector3.ONE * size
	collider(root, Vector3(0, bounds.y * 0.5, 0), bounds + Vector3.ONE * 0.20)
	register_target(root, id, "%s ×%d" % [Catalog.label(kind), qty], "pickup", {kind: qty})

func make_house(at: Vector2 = Vector2(0,-1.0)) -> void:
	house = Node3D.new()
	house.name = "CasaAbandonada"
	add_child(house)
	house.position = ground_at(at.x,at.y)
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
	salvage_prop(house,"casa_cadeira","res://assets/furniture/chair.glb",Vector3(-2.25,0.18,1.10),0.95,"Cadeira abandonada",{"wood":1})
	salvage_prop(house,"casa_geladeira","res://assets/furniture/kitchenFridge.glb",Vector3(-3.18,0.18,-2.22),1.85,"Geladeira danificada",{"salvaged_appliance":1})
	salvage_prop(house,"casa_tv","res://assets/industry/television_salvage.tscn",Vector3(3.22,0.18,-0.05),0.60,"Televisão danificada",{"salvaged_electronics":1},false,-PI/2)
	var cabinet := add_prop(house, "res://assets/furniture/kitchenCabinet.glb", Vector3(-1.5, 0.18, -2.22), 0.93)
	register_storage("casa_armario",cabinet,"Armário da cozinha",{})
	var bed := add_prop(house, "res://assets/furniture/bedSingle.glb", Vector3(2.55, 0.18, -1.70), 0.66)
	register_target(bed, "casa_cama", "Cama • descansar", "rest")
	var bookcase := add_prop(house, "res://assets/furniture/bookcaseOpen.glb", Vector3(3.28, 0.18, 1.85), 1.65)
	register_storage("casa_estante",bookcase,"Estante",{})
	pickup("casa_maca", "apple", 2 if coord == Vector2i.ZERO else 1 + posmod(seed_value,3), Vector3(-2.52, 1.10, -0.35), 0.18, house)
	pickup("casa_conserva", "canned_food", 2 if coord == Vector2i.ZERO else 1 + posmod(seed_value,2), Vector3(-1.98, 1.10, -0.35), 0.18, house)
	pickup("casa_agua", "clean_water", 3, Vector3(-2.24, 1.10, -0.08), 0.13, house)
	pickup("casa_madeira", "wood", 3, Vector3(3.25, 0.18, 0.86), 0.65, house)

func make_workshop() -> void:
	var workshop := Node3D.new()
	workshop.name = "Oficina"
	add_child(workshop)
	workshop.position = ground_at(12, 0)
	box(workshop, Vector3(0, 0.065, 0), Vector3(5.3, 0.13, 4.6), Color("#77766a"))
	# The raised slab has a step larger than the walker's collision can
	# traverse. Integrate a shallow, solid approach across the front opening.
	var ramp_angle:=atan2(0.13,1.2)
	var approach:=box(workshop,Vector3(0,0.065-0.05*cos(ramp_angle),2.88),Vector3(4.5,0.10,sqrt(1.2*1.2+0.13*0.13)+0.05),Color("#77766a"))
	approach.rotation.x=ramp_angle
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
		if kind in Recipes.KINDS:
			if not machines.has(kind):
				machines[kind]=Machine.make(kind)
			machine.set_meta("industry_id",kind)
			attach_machine_visual(kind,machine,kind)
		var sign := Label3D.new()
		sign.position = Vector3(0, 1.95 if kind in Recipes.KINDS else 1.54, 0.1)
		sign.text = {"furnace":"FORNALHA", "recycler":"RECICLADORA", "bench":"BANCADA"}[kind]
		sign.font_size = 36
		sign.pixel_size = 0.006
		sign.modulate = Color("#e3d9c3")
		sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		machine.add_child(sign)

func make_kitchen()->void:
	var root:=StaticBody3D.new()
	add_child(root)
	root.position=ground_at(15.5,3.5)
	Model.attach(root,"res://assets/survival/Bonfire.fbx",Vector3.ZERO,0.85,true)
	Model.attach(root,"res://assets/survival/Pot.fbx",Vector3(0,0.42,0),0.35,true)
	collider(root,Vector3(0,0.37,0),Vector3(0.95,0.74,0.95))
	register_target(root,"field_kitchen","Cozinha de campo","kitchen")

func spawn_donor(id:String,node_name:String,path:String,at:Vector3,yaw:float,metal:int)->void:
	var car:=Donor.new()
	car.name=node_name
	add_child(car)
	car.position=at
	car.rotation.y=yaw
	car.setup(path,Salvage.count(id,collected),metal)
	register_target(car,id,str(car.get_meta("title")),"donor_salvage")

func strip_donor(id:String,inventory:RefCounted)->Dictionary:
	if id not in ["carro_sucata","posto_carro"] or not targets.has(id): return {}
	var car:Node3D=targets[id]
	var index:int=car.progress
	var reward:=Salvage.reward(index,car.stock)
	if reward.is_empty() or not inventory.change(reward): return {}
	car.detach_current()
	if car.progress>=Salvage.STEPS.size():
		mark_collected(id)
	else:
		collected.append(Salvage.marker(id,index))
	return reward

func make_abandoned_car() -> void:
	if not collected.has("carro_sucata"):
		spawn_donor("carro_sucata","AbandonedOriginCar","res://assets/car/modular/street_wagon_rapadura.glb",ground_at(7,16),0.42,6)
	pickup("carro_placa", "scrap_iron", 3, ground_at(8.5, 18.5), 0.6)
	pickup("carro_pneu","salvaged_tire",1,ground_at(10,18.5),0.46)
	pickup("carro_motor","salvaged_motor",1,ground_at(11,17.5),0.45)
	pickup("carro_aco","scrap_steel",3,ground_at(9,15),0.4)
	pickup("carro_vidro","scrap_glass",2,ground_at(11,15.5),0.4)
	pickup("oficina_bateria","vehicle_battery",1,ground_at(12,17.5),0.42)
	pickup("oficina_combustivel","fuel_can",2,ground_at(12.8,17.5),0.48)
	pickup("oficina_extintor","fire_extinguisher",1,ground_at(14,17.5),0.5)
	pickup("oficina_chave_desmontagem","salvage_wrench",1,ground_at(5.6,15.5),0.24)

func make_outpost(at: Vector2) -> void:
	var shelter := Node3D.new()
	shelter.name = "PostoAbandonado"
	add_child(shelter)
	shelter.position = ground_at(at.x,at.y)
	box(shelter,Vector3(0,0.06,0),Vector3(6.5,0.12,5.2),Color("#84847b"))
	for x in [-3.0,3.0]:
		for z in [-2.3,2.3]:
			box(shelter,Vector3(x,1.50,z),Vector3(0.18,3.0,0.18),Color("#60665d"))
	box(shelter,Vector3(0,3.0,0),Vector3(6.8,0.18,5.5),Color("#596960"))
	box(shelter,Vector3(0,1.5,-2.4),Vector3(6.2,2.8,0.17),Color("#8a8d7b"))
	var table := add_prop(shelter,"res://assets/furniture/table.glb",Vector3(-1.8,0.12,-1.2),0.92)
	table.name = "MesaSuprimentos"
	pickup("posto_agua","clean_water",2,Vector3(-1.8,1.04,-1.2),0.13,shelter)
	pickup("posto_conserva","canned_food",1+posmod(seed_value,3),Vector3(-1.45,1.04,-1.2),0.18,shelter)
	var bed := add_prop(shelter,"res://assets/furniture/bedSingle.glb",Vector3(1.9,0.12,-1.1),0.66)
	register_target(bed,"posto_cama","Cama do posto • descansar","rest")
	pickup("posto_madeira","wood",2,Vector3(-2.25,0.12,1.1),0.55,shelter)
	pickup("posto_combustivel","fuel_can",2,Vector3(2.15,0.12,1.1),0.42,shelter)
	pickup("posto_bateria","vehicle_battery",1,Vector3(2.15,0.12,0.25),0.35,shelter)
	var car_at := at+Vector2(6.2,0)
	if not collected.has("posto_carro"):
		spawn_donor("posto_carro","AbandonedOutpostCar","res://assets/car/modular/street_hatchback_brigadeiro.glb",ground_at(car_at.x,car_at.y),0.15,4+posmod(seed_value,4))
	var plate_at := at+Vector2(5.1,2.8)
	pickup("posto_placa","scrap_iron",2,ground_at(plate_at.x,plate_at.y),0.55)

func make_bridges() -> void:
	# Detect wet spans along the east/west road. Deck follows sampled banks,
	# with a shallow ramp at the ends and a continuous surface over water.
	var left := -116
	while left <= 116:
		if not road_wet(left):
			left += 2
			continue
		var first := left
		while left <= 116 and road_wet(left):
			left += 2
		var last := left-2
		var a := maxi(-120,first-6)
		var b := mini(120,last+6)
		if b-a < 4:
			continue
		make_bridge(a,b,first,last)

func road_wet(x: float) -> bool:
	for z in [14.0,16.0,18.0]:
		if terrain.water_depth(x,z)>0.02:
			return true
	return false

func make_bridge(a: int,b: int,first: int,last: int) -> void:
	var body := StaticBody3D.new()
	body.name = "Ponte_%d" % a
	add_child(body)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sections: Array[Vector3] = []
	for x in range(a,b+1,2):
		var h := maxf(terrain.height_at(x,14),maxf(terrain.height_at(x,16),terrain.height_at(x,18)))+0.04
		var ramp := minf(smoothstep(float(a),float(first),float(x)),1.0-smoothstep(float(last),float(b),float(x)))
		h=maxf(h,lerpf(Terrain.WATER_Y,Terrain.WATER_Y+0.48,ramp))
		sections.append(Vector3(x,h,16))
	for i in range(sections.size()-1):
		var l := sections[i]
		var r := sections[i+1]
		var points := [l+Vector3(0,0,-2.2),r+Vector3(0,0,-2.2),l+Vector3(0,0,2.2),r+Vector3(0,0,2.2)]
		for j in [0,1,2,1,3,2]:
			st.add_vertex(points[j])
	st.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh=st.commit()
	mesh.material_override=material(Color("#8d7b62"))
	body.add_child(mesh)
	var col := CollisionShape3D.new()
	var shape := mesh.mesh.create_trimesh_shape()
	shape.backface_collision=true
	col.shape=shape
	body.add_child(col)
	bridges.append(Rect2(a,13.8,b-a,4.4))
	# Small visual cross-planks, flush with the deck; no extra collision bodies.
	for p in sections:
		box(body,p+Vector3(0,0.025,0),Vector3(0.10,0.045,4.4),Color("#6c5b49"),false)

func make_forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value ^ 9473
	var groups: Dictionary = {}
	for i in range(int(description.tree_count)):
		var x := rng.randf_range(-110, 110)
		var z := rng.randf_range(-110, 110)
		if coord == Vector2i.ZERO:
			if Vector2(x,z).length() < 24 or (absf(x)<4 and z>0 and z<46) or not terrain.dry_area(Vector2(x,z), 1.4):
				continue
		elif site_near(Vector2(x,z),15.0) or road_near(Vector2(x,z),4.8) or not terrain.dry_area(Vector2(x,z),1.4):
			continue
		var pine := rng.randf() < 0.52
		var variant := rng.randi_range(0, 2)
		var height := rng.randf_range(3.5, 8.0)
		var key := "%d_%d" % [int(pine), variant]
		var angle := rng.randf_range(0, TAU)
		var tree_id := "tree_%d" % i
		if Population.reserved_near(population,Vector2(x,z),1.1) or collected.has(tree_id) or road_near(Vector2(x,z),4.8) or Sites.near(extra_site,Vector2(x,z),4.8):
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
		for i in range(95 if coord == Vector2i.ZERO else 38):
			var point := Vector2(rng.randf_range(-110,110), rng.randf_range(-110,110))
			if Sites.near(extra_site,point,2.5) or site_near(point,14) or road_near(point,3.7) or (coord == Vector2i.ZERO and absf(point.x-12)<4 and point.y>0 and point.y<20):
				continue
			if not terrain.dry_area(point, 0.9):
				continue
			var size := rng.randf_range(0.45,1.05)
			var yaw:=rng.randf_range(0,TAU)
			if Population.reserved_near(population,point,0.9): continue
			poses.append(Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*size),ground_at(point.x,point.y)))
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
		shrub_meshes.append(multi)

func set_shrub_density(percent:int)->void:
	for multi in shrub_meshes:
		multi.visible_instance_count=roundi(multi.instance_count*percent/100.0)

func register_storage(id: String,node: Node3D,title: String,initial: Dictionary) -> void:
	storage.register(id,initial)
	register_target(node,id,title,"storage")

func state_snapshot() -> Dictionary:
	var containers := storage.changes()
	var container_slots := storage.slot_changes()
	var machine_states:Dictionary={}
	for id in machines:
		if id not in ["furnace","recycler"] or not Machine.pristine(machines[id]):
			machine_states[id]=machines[id].duplicate(true)
	if collected.is_empty() and not door_open and containers.is_empty() and storage.drops.is_empty() and buildings.is_empty() and machine_states.is_empty() and network.devices.is_empty() and network.repeat.is_empty() and plots.is_empty() and fish_cells.is_empty() and regrowth.is_empty() and woodland.day==0 and woodland.trees.is_empty() and animal_wait==0.0 and (not is_instance_valid(deer) or not deer.dirtied) and not dirty_threats():
		return {}
	var snapshot:={"collected":collected.duplicate(),"door_open":door_open,"containers":containers,"container_slots":container_slots,"drops":storage.drops.duplicate(true),"buildings":buildings.duplicate(true),"plots":plots.duplicate(true),"fish_cells":fish_cells.duplicate(true),"regrowth":regrowth.duplicate(true)}
	if woodland.day>0 or not woodland.trees.is_empty():
		snapshot.woodland=woodland.duplicate(true)
	if not machine_states.is_empty():
		snapshot.machines=machine_states
	if not network.devices.is_empty() or not network.repeat.is_empty():
		snapshot.network=network.duplicate(true)
	var extra:Dictionary={}
	for id in threats:
		if not threats[id].dirty: continue
		if id=="zombie_0": snapshot.threat=threats[id].snapshot()
		else: extra[id]=threats[id].snapshot()
	if not extra.is_empty(): snapshot.extra_threats=extra
	if animal_wait>0.0:
		snapshot.animal={"wait":animal_wait}
	elif is_instance_valid(deer) and deer.dirtied:
		var at:Vector3=deer.position
		snapshot.animal={"wait":0.0,"hp":deer.hp,"position":[at.x,at.y,at.z]}
	return snapshot

func spawn_drop(id: String) -> void:
	var data: Dictionary=storage.drops[id]
	var p: Array=data.position
	var root := Area3D.new()
	root.collision_layer=2
	root.collision_mask=0
	add_child(root)
	root.position=Vector3(p[0],p[1],p[2])
	var art := Model.attach(root,Catalog.definition(data.item).model,Vector3.ZERO,0.48,true)
	var bounds: Vector3=art.get_meta("model_size") if art else Vector3.ONE*0.3
	collider(root,Vector3(0,bounds.y/2,0),bounds+Vector3.ONE*0.28)
	register_target(root,id,"%s ×%d" % [Catalog.label(data.item),int(data.qty)],"drop_pickup",{data.item:int(data.qty)})
	root.set_meta("condition",int(data.get("condition",-1)))

func remove_drop(id: String) -> void:
	if not storage.drops.has(id) or not targets.has(id):
		return
	var target: Node3D=targets[id]
	storage.drops.erase(id)
	targets.erase(id)
	target.remove_meta("target_id")
	target.queue_free()

func mark_collected(id: String) -> void:
	if collected.has(id) or not targets.has(id):
		return
	collected.append(id)
	var node: Node3D = targets[id]
	targets.erase(id)
	node.remove_meta("target_id")
	if tree_instances.has(id):
		var data: Array = tree_instances[id]
		var multi: MultiMesh = data[0]
		multi.set_instance_transform(data[1], Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.001), Vector3(0,-100,0)))
		tree_instances.erase(id)
		node.queue_free()
	elif id in ["carro_sucata","posto_carro"] or node.get_meta("action","") in ["salvage","prop_salvage"]:
		node.collision_layer=0
		node.hide()
		node.queue_free()
	elif node is Area3D or id.begins_with("tree_") or id.begins_with("wildtree_"):
		woodland_nodes.erase(id)
		node.queue_free()

func toggle_door() -> void:
	door_open = not door_open
	door.rotation.y = -PI / 2 if door_open else 0

func make_road_salvage()->void:
	# Fixed starter coverage and varied caches in the remaining sectors.
	var stock=[
		["salvage_switchboard","Painel elétrico",{"scrap_steel": 2}],
		["salvage_window","Janela retirada",{"scrap_aluminum": 3}],
		["salvage_barrel","Contentor plástico",{"scrap_plastic": 4}],
		["salvage_pallet","Palete danificado",{"wood": 3}],
		["salvage_seat","Banco abandonado",{"scrap_iron": 3}],
		["salvage_pump","Bomba industrial",{"scrap_steel": 4}],
		["salvage_rubble","Entulho de demolição",{"recovered_rubble": 3}],
		["salvage_tires","Pilha de pneus",{"salvaged_tire": 2}],
		["salvage_appliance","Aparelho descartado",{"salvaged_appliance": 1}],
	]
	var start:int=0 if coord==Vector2i.ZERO else posmod(seed_value,stock.size())
	var count:int=stock.size() if coord==Vector2i.ZERO else 3
	for i in count:
		var entry:Array=stock[(start+i)%stock.size()]
		var side:float=-1.0 if i%2==0 else 1.0
		var z:float=38.0+float(i / 2)*9.5
		for offset in [0.0,2.0,-2.0,4.0,-4.0]:
			var x:float=road_x(z+offset)+side*4.1
			var at:=ground_at(x,z+offset)
			if not terrain.dry_area(Vector2(x,z+offset),0.65) or site_near(Vector2(x,z+offset),8.0) or Sites.near(extra_site,Vector2(x,z+offset),2.0): continue
			var size:float=0.9 if entry[0] not in ["salvage_window","salvage_seat"] else 1.2
			salvage_prop(self,entry[0],"res://assets/industry/"+entry[0]+".tscn",at,size,entry[1],entry[2],true)
			break

func population_building_near(point:Vector2,radius:float)->bool:
	for row in buildings.values():
		var p:Vector3=Build.position_of(row)
		if point.distance_to(Vector2(p.x,p.z))<radius+3.0: return true
	return false

func make_contextual_salvage()->void:
	for row in population.salvage:
		var at:Vector2=row.at
		if population_building_near(at,1.2): continue
		var info:Array=Population.STOCK[row.profile]
		var size:float=1.2 if row.profile in ["salvage_window","salvage_seat"] else 0.9
		salvage_prop(self,row.id,"res://assets/industry/"+row.profile+".tscn",ground_at(at.x,at.y),size,info[0],info[1],true,row.yaw)

func dirty_threats()->bool:
	for actor in threats.values():
		if actor.dirty: return true
	return false

func threat_near(point:Vector3,radius:float)->bool:
	for actor in threats.values():
		if actor.global_position.distance_to(point)<radius: return true
	return false

func make_threat(saved:Dictionary,extra:Dictionary)->void:
	# Preserve the safe starter region and legacy zombie_0 placement.
	if coord==Vector2i.ZERO: return
	var number:int=3 if description.kind!="forest" or not extra_site.is_empty() else 1
	for i in number:
		var id:String="zombie_"+str(i)
		if collected.has(id): continue
		var points:Array=[72.0,84.0,96.0,-72.0,-84.0] if i==0 else ([-48.0,-58.0,-68.0,-78.0] if i==1 else [102.0,92.0,82.0,62.0])
		var at:=Vector3.ZERO
		var found:=false
		for z:float in points:
			var x:float=road_x(z)+(0.0 if i==0 else (-2.0 if i==1 else 2.0))
			var p:=ground_at(x,z)
			if terrain.dry_area(Vector2(p.x,p.z),0.45) and not site_near(Vector2(p.x,p.z),8.0) and not Sites.near(extra_site,Vector2(p.x,p.z),5.0):
				at=p+Vector3.UP*0.2
				found=true
				break
		if not found: continue
		spawn_infected(id,at,saved if i==0 else extra.get(id,{}),0.0)
	for plan in population.infected:
		var id:String=plan.id
		if collected.has(id): continue
		var p:Vector2=plan.at
		var row:Dictionary=extra.get(id,{})
		if row.is_empty() and population_building_near(p,1.0): continue
		spawn_infected(id,ground_at(p.x,p.y)+Vector3.UP*0.2,row,plan.yaw)

func spawn_infected(id:String,at:Vector3,row:Dictionary,yaw:float)->void:
	var actor:=Zombie.new()
	actor.variant=posmod(seed_value+int(id.trim_prefix("zombie_")),2)
	add_child(actor)
	actor.position=at
	actor.rotation.y=yaw
	actor.home=actor.global_position
	if not row.is_empty():
		actor.dirty=true
		actor.hp=int(row.hp)
		var p:Array=row.position
		actor.position=Vector3(p[0],p[1],p[2])
	threats[id]=actor
	if id=="zombie_0": threat=actor
	register_target(actor,id,"Infectado","threat")

func remove_threat(id:String="zombie_0")->void:
	if not threats.has(id): return
	var actor:Node3D=threats[id]
	collected.append(id)
	targets.erase(id)
	threats.erase(id)
	actor.remove_meta("target_id")
	actor.queue_free()
	if id=="zombie_0": threat=null

func spawn_build(id:String)->void:
	network_visual_dirty=true
	var row:Dictionary=buildings[id]
	var piece:=Piece.new()
	piece.configure(row)
	add_child(piece)
	piece.position=Build.position_of(row)
	build_nodes[id]=piece
	var kind:String=row.kind
	var title:String=Build.ITEMS[kind].title
	match kind:
		"furnace","recycler","processor","sawmill","mixer","assembler":
			if not machines.has(id):
				machines[id]=Machine.make(kind)
			register_target(piece,id,title,"industry")
			piece.set_meta("industry_id",id)
			attach_machine_visual(id,piece,kind)
		"chest":
			register_storage(id,piece,title,{})
		"bed":
			register_target(piece,id,title,"rest")
		"bench":
			register_target(piece,id,title,"bench")
		"door","gate":
			register_target(piece,id,title,"build_door")
		_:
			if kind in Network.KINDS:
				if not network.devices.has(id):
					network.devices[id]=Network.make(kind)
				register_target(piece,id,title,"network")
			else:
				register_target(piece,id,title,"build_piece")
	piece.set_meta("build_id",id)

func place_build(row:Dictionary,inventory:RefCounted)->bool:
	var cell:=Build.cell_of(row)
	var kind:String=row.kind
	var turn:int=row.turn
	# Recompute and validate at commit time; the preview cannot pay or place.
	var trial:=Placement.candidate(self,cell,kind,turn)
	if not trial.reason.is_empty():
		return false
	if not inventory.change(Build.cost_delta(kind)):
		return false
	var id:=Build.key(cell,kind,turn)
	buildings[id]=trial.row
	spawn_build(id)
	return true

func can_remove_build(id:String)->bool:
	if network.devices.has(id) and not Network.empty(network.devices[id]):
		return false
	if machines.has(id) and not Machine.empty(machines[id]):
		return false
	if not Build.removable(buildings,id):
		return false
	if storage.inventories.has(id) and not storage.inventories[id].contents.is_empty():
		return false
	return true

func erase_build(id:String)->void:
	network_visual_dirty=true
	if build_nodes.has(id):
		var piece:Node3D=build_nodes[id]
		targets.erase(id)
		build_nodes.erase(id)
		remove_child(piece)
		piece.queue_free()
	storage.forget(id)
	Network.forget(network,id)
	machines.erase(id)
	machine_visuals.erase(id)
	buildings.erase(id)

func demolish_build(id:String,inventory:RefCounted)->bool:
	if not can_remove_build(id):
		return false
	# Recovery is transactional, even with a full inventory.
	if not inventory.change(Build.cost_delta(buildings[id].kind,true)):
		return false
	erase_build(id)
	return true

func repair_build(id:String,inventory:RefCounted)->bool:
	if not buildings.has(id):
		return false
	var row:Dictionary=buildings[id]
	var max_hp:int=Build.ITEMS[row.kind].hp
	if int(row.hp)>=max_hp or not inventory.change({"wood":-1}):
		return false
	row.hp=mini(max_hp,int(row.hp)+40)
	return true

func damage_build(id:String,amount:int)->bool:
	if not buildings.has(id) or amount<=0:
		return false
	var row:Dictionary=buildings[id]
	var left:=int(row.hp)-amount
	if left<=0 and can_remove_build(id):
		erase_build(id)
	else:
		row.hp=maxi(1,left)
	return true

func move_build(id:String,row:Dictionary)->bool:
	if not buildings.has(id) or buildings[id].kind not in Build.FURNITURE or not can_remove_build(id):
		return false
	var old:Dictionary=buildings[id].duplicate(true)
	var trial:=Placement.candidate(self,Build.cell_of(row),old.kind,int(row.turn),id)
	if not trial.reason.is_empty():
		return false
	trial.row.hp=old.hp
	var new_id:=Build.key(Build.cell_of(row),old.kind,int(row.turn))
	var old_machine:Dictionary=machines.get(id,{}).duplicate(true)
	erase_build(id)
	if not old_machine.is_empty():
		machines[new_id]=old_machine
	buildings[new_id]=trial.row
	spawn_build(new_id)
	return true

func spawn_plot(id:String)->void:
	var row:Dictionary=plots[id]
	var node:=Plot.new()
	node.configure(row,farm_art,vegetation)
	add_child(node)
	var cell:=Farm.cell_of(row)
	node.position=Vector3(cell.x*Farm.CELL,float(row.y),cell.y*Farm.CELL)
	plot_nodes[id]=node
	register_target(node,id,"Solo preparado","farm")
	node.refresh()

func soil_candidate(cell:Vector2i)->Dictionary:
	var point:=Vector2(cell.x*Farm.CELL,cell.y*Farm.CELL)
	if absi(cell.x)>Farm.LIMIT or absi(cell.y)>Farm.LIMIT or plots.size()>=Farm.MAX_PLOTS or plots.has(Farm.id(cell)):
		return {"reason":"Solo ocupado ou limite do setor."}
	if road_near(point,3.0) or site_near(point,2.0) or Sites.near(extra_site,point,2.0):
		return {"reason":"Prepare o solo fora de estradas e edificações."}
	var lo:=INF
	var hi:=-INF
	for x in [-0.7,0.0,0.7]:
		for z in [-0.7,0.0,0.7]:
			var y:float=ground_at(point.x+x,point.y+z).y
			lo=minf(lo,y)
			hi=maxf(hi,y)
	if lo<Terrain.WATER_Y+0.12 or hi-lo>0.23:
		return {"reason":"Solo seco e pouco inclinado necessário."}
	var shape:=BoxShape3D.new()
	shape.size=Vector3(1.45,2.0,1.45)
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=shape
	query.transform=Transform3D(Basis.IDENTITY,to_global(Vector3(point.x,hi+1.03,point.y)))
	query.collision_mask=7
	query.collide_with_areas=true
	if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
		return {"reason":"Espaço ocupado."}
	return {"reason":"","y":hi+0.01}

func prepare_soil(cell:Vector2i,inv:RefCounted,elapsed:float,held_slot:int=-2)->bool:
	var trial:=soil_candidate(cell)
	var slot:int=inv.best_usable_slot("hoe") if held_slot==-2 else held_slot
	if not trial.reason.is_empty() or slot<0:
		return false
	var id:=Farm.id(cell)
	plots[id]=Farm.make(cell,trial.y,elapsed,soil_fertility(cell))
	inv.wear(slot,4)
	spawn_plot(id)
	return true

func soil_fertility(cell:Vector2i)->float:
	var pressure:=0
	for row in regrowth.values():
		var at:=Vector2(float(row.x),float(row.z))
		if at.distance_to(Vector2(cell.x*Farm.CELL,cell.y*Farm.CELL))<20.0:
			pressure+=1
	for row in plots.values():
		if row.tree and Farm.cell_of(row).distance_to(cell)<10.0:
			pressure-=1
	return clampf(0.72-float(pressure)*0.09,0.25,0.9)

func remove_empty_plot(id:String)->bool:
	if not plots.has(id) or plots[id].kind!="":
		return false
	var node:Node3D=plot_nodes[id]
	plot_nodes.erase(id)
	targets.erase(id)
	plots.erase(id)
	remove_child(node)
	node.queue_free()
	return true

func note_tree_cut(id:String,elapsed:float)->void:
	if (not id.begins_with("tree_") and not id.begins_with("wildtree_")) or not targets.has(id):
		return
	var at:Vector3=targets[id].position
	# Several days; heavily cleared local cells recover more slowly.
	var density:=0
	for row in regrowth.values():
		if Vector2(float(row.x),float(row.z)).distance_to(Vector2(at.x,at.z))<20.0:
			density+=1
	regrowth[id]={"x":at.x,"z":at.z,"ready":elapsed+2160.0+float(density)*720.0}
	if id.begins_with("wildtree_"):
		woodland.trees.erase(id)
	spawn_scar(id)

func step_ecology(elapsed:float)->void:
	if elapsed<ecology_tick:
		ecology_tick=-1.0
	if elapsed-ecology_tick<1.0 and ecology_tick>=0.0:
		return
	ecology_tick=elapsed
	step_network(elapsed)
	for machine in machines.values():
		Machine.step(machine,elapsed)
	for id in plots:
		var row:Dictionary=plots[id]
		Farm.advance(row,world_seed_value,elapsed)
		plot_nodes[id].refresh()
	Fish.prune(fish_cells,elapsed)
	step_woodland(elapsed)
	if animal_wait>0 and elapsed>=animal_wait and regrowth.size()<20:
		animal_wait=0.0
		spawn_deer({})
	# The original tree cell is reclaimed only when nearby space is not occupied.
	for id in regrowth.keys():
		var row:Dictionary=regrowth[id]
		if elapsed<float(row.ready):
			continue
		if id.begins_with("wildtree_"):
			collected.erase(id)
			regrowth.erase(id)
			remove_scar(id)
			continue
		var at:=ground_at(float(row.x),float(row.z))
		var shape:=BoxShape3D.new()
		shape.size=Vector3(1.2,4.0,1.2)
		var query:=PhysicsShapeQueryParameters3D.new()
		query.shape=shape
		query.transform=Transform3D(Basis.IDENTITY,to_global(at+Vector3.UP*2.06))
		query.collision_mask=7
		query.collide_with_areas=true
		if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
			continue
		var trunk:=StaticBody3D.new()
		add_child(trunk)
		trunk.position=at
		var mesh:=MeshInstance3D.new()
		mesh.mesh=vegetation.tree(false,1)
		mesh.material_override=vegetation.wind_material()
		mesh.scale=Vector3.ONE*4.0
		trunk.add_child(mesh)
		collider(trunk,Vector3(0,1.12,0),Vector3(0.36,2.24,0.36))
		register_target(trunk,id,"Árvore regenerada • cortar com machado","harvest_tree",{"wood":4})
		collected.erase(id)
		regrowth.erase(id)
		remove_scar(id)

func wildlife_here()->bool:
	# All original deer territories are preserved; the rest have a stable
	# population spread. No migration of existing saves is required.
	return coord in ANIMAL_SECTORS or posmod(seed_value,5)!=0

func spawn_deer(saved:Dictionary)->void:
	if is_instance_valid(deer) or not wildlife_here():
		return
	var at:=Vector3.INF
	for p in [Vector2(-36,-68),Vector2(36,-68),Vector2(-62,52),Vector2(62,52),Vector2(-80,-55),Vector2(80,-55)]:
		if terrain.dry_area(p,2.0) and not site_near(p,12.0) and not road_near(p,5.0) and not Sites.near(extra_site,p,10.0):
			at=ground_at(p.x,p.y)
			break
	if not at.is_finite():
		return
	deer=Deer.new()
	deer.animal_index=0 if coord in ANIMAL_SECTORS else 1+posmod(seed_value,Deer.ANIMALS.size()-1)
	add_child(deer)
	deer.position=at
	deer.home=deer.global_position
	if saved.has("hp"):
		deer.hp=int(saved.hp)
		deer.position=Vector3(float(saved.position[0]),float(saved.position[1]),float(saved.position[2]))
		deer.dirtied=true
		if deer.hp==0:
			deer.mode="dead"
			deer.play("Death")
	register_target(deer,"deer_0",deer.animal_name()+" · vida selvagem" if deer.hp>0 else "Carcaça de "+deer.animal_name()+" · recuperar carne","wildlife")
func harvest_deer(inv:RefCounted,elapsed:float)->bool:
	if not is_instance_valid(deer) or deer.hp>0 or not inv.change({"raw_meat":2}):
		return false
	targets.erase("deer_0")
	deer.remove_meta("target_id")
	deer.queue_free()
	deer=null
	animal_wait=elapsed+2160.0
	return true


func machine_links(id:String)->Dictionary:
	var result:Dictionary={}
	if not machines.has(id) or not targets.has(id):
		return result
	for dest in machines:
		if dest==id or not targets.has(dest):
			continue
		if targets[id].global_position.distance_to(targets[dest].global_position)>Machine.LINK_REACH:
			continue
		var row:Dictionary=machines[dest]
		result[dest]={"kind":row.kind,"title":Recipes.TITLES[row.kind]+" · "+("oficina" if dest in ["furnace","recycler"] else dest),"free":Machine.CAPACITY-Machine.total(row.input)}
	return result

func transfer_machine(id:String,dest:String,item:String,qty:int)->bool:
	if not machine_links(id).has(dest):
		return false
	return Machine.transfer(machines[id],machines[dest],item,qty)


func network_chests()->Dictionary:
	var result:Dictionary={}
	for id in buildings:
		if buildings[id].kind=="chest" and storage.inventories.has(id):
			result[id]=storage.inventories[id]
	return result

func network_positions()->Dictionary:
	var result:Dictionary={}
	for group in [network.devices,machines,network_chests()]:
		for id in group:
			if targets.has(id):
				result[id]=to_local(targets[id].global_position)
	return result

func network_wet(id:String)->bool:
	if not network.devices.has(id) or not targets.has(id):
		return false
	var row:Dictionary=network.devices[id]
	var at:Vector3=to_local(targets[id].global_position)
	if row.kind=="water_pump":
		for r in [2.0,4.0,6.0]:
			for i in range(8):
				var offset:Vector2=Vector2.from_angle(TAU*i/8.0)*float(r)
				if terrain.water_depth(at.x+offset.x,at.z+offset.y)>0.18:
					return true
		return false
	if row.kind in ["rain_collector","solar"]:
		var query:=PhysicsRayQueryParameters3D.create(to_global(at+Vector3.UP*1.5),to_global(at+Vector3.UP*45.0),1,[targets[id].get_rid()])
		return get_world_3d().direct_space_state.intersect_ray(query).is_empty()
	return false

func step_network(elapsed:float)->void:
	if network_visual_dirty:
		refresh_network_visuals()
	if network.devices.is_empty():
		network.tick=floori(elapsed/Network.TICK)
		return
	var positions:=network_positions()
	var wet:Dictionary={}
	for id in network.devices:
		if network.devices[id].kind in ["water_pump","rain_collector","solar"]:
			wet[id]=network_wet(id)
	Network.advance(network,machines,network_chests(),plots,positions,wet,world_seed_value,elapsed)

func network_status(id:String)->String:
	var grid:=Network.topology(network.devices,network_positions())
	if not grid.assigned.has(id):
		return "Sem cabo conectado"
	var group:String=grid.assigned[id]
	var charge:=0
	var capacity:=0
	var generators:=0
	for key in network.devices:
		var row:Dictionary=network.devices[key]
		if not row.enabled or grid.assigned.get(key,"")!=group:
			continue
		if row.kind=="battery":
			charge+=int(row.charge)
			capacity+=Network.BATTERY_CAP
		elif row.kind in ["solar","wind","generator"]:
			generators+=1
	return "Rede elétrica: %d fonte(s) · %d/%d energia armazenada" % [generators,charge,capacity]

func network_view(id:String)->Dictionary:
	var row:Dictionary=network.devices[id]
	var result:Dictionary={"status":network_status(id),"wet":network_wet(id),"source":{},"dest":{},"filters":[]}
	if row.kind not in Network.ROUTES:
		return result
	var chests:=network_chests()
	var positions:=network_positions()
	for side in ["source","dest"]:
		for endpoint in Network.route_options(id,side,network.devices,machines,chests,positions):
			result[side][endpoint]=str(targets[endpoint].get_meta("title"))+" · "+("oficina" if endpoint in ["furnace","recycler"] else endpoint.trim_prefix("build_furniture_"))
	var options:Array[String]=[]
	if row.kind=="thermal_pipe":
		options.assign(Recipes.THERMAL.keys())
	elif row.kind=="belt":
		for item in Catalog.ITEMS:
			if Catalog.max_condition(item)==0:
				options.append(item)
	for item in options:
		if row.source!="" and machines.has(row.source) and not Recipes.produces(machines[row.source].kind,item):
			continue
		if row.dest!="" and machines.has(row.dest) and not Recipes.accepts(machines[row.dest].kind,item):
			continue
		result.filters.append(item)
	return result

func network_command(id:String,action:String,args:Dictionary,inv:RefCounted)->bool:
	if not network.devices.has(id):
		return false
	var row:Dictionary=network.devices[id]
	match action:
		"toggle":
			row.enabled=not row.enabled
			return true
		"source","dest":
			var endpoint:=str(args.get("id",""))
			if row.kind not in Network.ROUTES:
				return false
			if endpoint!="" and endpoint not in Network.route_options(id,action,network.devices,machines,network_chests(),network_positions()):
				return false
			row[action]=endpoint
			row.filter=""
			return true
		"filter":
			var item:=str(args.get("id",""))
			if row.kind not in Network.ROUTES or (item!="" and item not in network_view(id).filters):
				return false
			row.filter=item
			return true
		"water_in","water_out":
			return Network.exchange_water(row,inv,action=="water_in")
		"fuel_in","fuel_out":
			return Network.fuel(row,inv,action=="fuel_in")
		"drain":
			if row.kind=="battery":
				row.charge=0
				return true
			if row.kind=="generator":
				row.reserve=0
				return true
			if Network.WATER_CAP.has(row.kind):
				row.water=0
				return true
	return false


func refresh_network_visuals()->void:
	network_visual_dirty=false
	if is_instance_valid(network_visual):
		network_visual.queue_free()
		network_visual=null
	if network.devices.is_empty():
		return
	var positions:=network_positions()
	var grid:=Network.topology(network.devices,positions)
	var edges:Array=[]
	for pair in grid.edges:
		var dest:String=pair[1]
		if not machines.has(dest) and network.devices.get(dest,{}).get("kind","") not in ["power_cable","solar","wind","generator","battery","belt","water_pump"]:
			continue
		edges.append([positions[pair[0]]+Vector3.UP*1.52,positions[dest]+Vector3.UP*(1.52 if network.devices.get(dest,{}).get("kind","")=="power_cable" else 0.76),Color("#d5b451")])
	for id in network.devices:
		var row:Dictionary=network.devices[id]
		if row.kind not in Network.ROUTES or not positions.has(id):
			continue
		var color:Color={"belt":Color("#a8b1b1"),"thermal_pipe":Color("#db8951"),"water_pipe":Color("#62acc8")}[row.kind]
		if not row.enabled:
			color=color.darkened(0.6)
		for side in ["source","dest"]:
			if positions.has(row[side]) and Network.near(positions,id,row[side]):
				edges.append([positions[id]+Vector3.UP*0.42,positions[row[side]]+Vector3.UP*0.42,color])
	if edges.is_empty():
		return
	# One instanced mesh for all schematic connections, never item physics.
	var mesh:=CylinderMesh.new()
	mesh.top_radius=0.022
	mesh.bottom_radius=0.022
	mesh.height=1.0
	mesh.radial_segments=5
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material=mat
	var multi:=MultiMesh.new()
	multi.transform_format=MultiMesh.TRANSFORM_3D
	multi.use_colors=true
	multi.mesh=mesh
	multi.instance_count=edges.size()
	for i in range(edges.size()):
		var segment:Array=edges[i]
		var a:Vector3=segment[0]
		var b:Vector3=segment[1]
		var delta:=b-a
		var axis:=delta.normalized()
		var tangent:=axis.cross(Vector3.FORWARD)
		if tangent.length_squared()<0.001:
			tangent=axis.cross(Vector3.RIGHT)
		tangent=tangent.normalized()
		var basis:=Basis(tangent,axis,tangent.cross(axis).normalized())
		basis.y*=maxf(0.01,delta.length())
		multi.set_instance_transform(i,Transform3D(basis,(a+b)*0.5))
		multi.set_instance_color(i,segment[2])
	network_visual=MultiMeshInstance3D.new()
	network_visual.multimesh=multi
	network_visual.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(network_visual)

func spawn_scar(id:String)->void:
	if scar_nodes.has(id):
		return
	var row:Dictionary=regrowth[id]
	var at:=ground_at(float(row.x),float(row.z))
	var scar:=Node3D.new()
	add_child(scar)
	scar.position=at
	# Terrain-following exposed soil disc: sampled vertices, no extra collider.
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(12):
		var a:=TAU*float(i)/12.0
		var b:=TAU*float(i+1)/12.0
		var left:=Vector2(cos(a),sin(a))*1.15
		var right:=Vector2(cos(b),sin(b))*1.15
		var p:=ground_at(at.x+left.x,at.z+left.y)-at+Vector3.UP*0.025
		var q:=ground_at(at.x+right.x,at.z+right.y)-at+Vector3.UP*0.025
		for v in [Vector3.UP*0.025,p,q]:
			surface.add_vertex(v)
	surface.generate_normals()
	var patch:=MeshInstance3D.new()
	patch.mesh=surface.commit()
	var soil:=StandardMaterial3D.new()
	soil.albedo_color=Color("#756143")
	soil.roughness=1.0
	soil.cull_mode=BaseMaterial3D.CULL_DISABLED
	patch.material_override=soil
	scar.add_child(patch)
	var stump:=MeshInstance3D.new()
	var cylinder:=CylinderMesh.new()
	cylinder.radial_segments=7
	cylinder.top_radius=0.22
	cylinder.bottom_radius=0.29
	cylinder.height=0.28
	stump.mesh=cylinder
	stump.position.y=0.14
	stump.material_override=material(Color("#79563b"))
	scar.add_child(stump)
	scar_nodes[id]=scar

func remove_scar(id:String)->void:
	if not scar_nodes.has(id):
		return
	var node:Node3D=scar_nodes[id]
	scar_nodes.erase(id)
	remove_child(node)
	node.queue_free()

func spawn_wild_tree(id:String,elapsed:float)->void:
	var row:Dictionary=woodland.trees[id]
	var stage:int=Woodland.stage(row,elapsed)
	var trunk:=StaticBody3D.new()
	add_child(trunk)
	trunk.position=ground_at(float(row.x),float(row.z))
	trunk.rotation.y=float(row.angle)
	var mesh:=MeshInstance3D.new()
	mesh.name="WoodlandArt"
	mesh.mesh=vegetation.tree(row.pine,int(row.variant))
	mesh.material_override=vegetation.wind_material()
	trunk.add_child(mesh)
	collider(trunk,Vector3(0,0.2,0),Vector3(0.2,0.4,0.2))
	woodland_nodes[id]=trunk
	refresh_wild_tree(id,stage)

func refresh_wild_tree(id:String,stage:int)->void:
	var trunk:Node3D=woodland_nodes[id]
	if trunk.get_meta("stage",-1)==stage:
		return
	trunk.set_meta("stage",stage)
	var h:float=Woodland.height(stage)
	trunk.get_node("WoodlandArt").scale=Vector3.ONE*h
	var col:CollisionShape3D=trunk.get_child(1)
	var shape:BoxShape3D=col.shape
	shape.size=Vector3(maxf(0.18,h*0.08),h*0.56,maxf(0.18,h*0.08))
	col.position.y=h*0.28
	if stage>=3 and not targets.has(id):
		register_target(trunk,id,"Árvore silvestre adulta • cortar com machado","harvest_tree",{"wood":4})

func woodland_free(row:Dictionary)->bool:
	var point:=Vector2(float(row.x),float(row.z))
	if absf(point.x)>109.0 or absf(point.y)>109.0 or road_near(point,5.2) or site_near(point,24 if coord==Vector2i.ZERO else 15) or Sites.near(extra_site,point,5.0) or not terrain.dry_area(point,1.4):
		return false
	for scar in regrowth.values():
		if point.distance_to(Vector2(scar.x,scar.z))<3.5:
			return false
	# Natural growth never overlaps standing trees, buildings, cultivated plots,
	# players or vehicles. A larger early reserve prevents tree pairs merging.
	var at:=ground_at(point.x,point.y)
	var shape:=BoxShape3D.new()
	shape.size=Vector3(3.0,3.6,3.0)
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=shape
	query.transform=Transform3D(Basis.IDENTITY,to_global(at+Vector3.UP*1.93))
	query.collision_mask=7
	query.collide_with_areas=true
	return get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func step_woodland(elapsed:float)->void:
	var today:=floori(elapsed/Woodland.DAY)
	if woodland_visual_day==today:
		return
	woodland_visual_day=today
	for id in woodland.trees:
		refresh_wild_tree(id,Woodland.stage(woodland.trees[id],elapsed))
	var days:=Woodland.plan_days(woodland,elapsed)
	if days.is_empty():
		return
	# Collect mature parents once per day batch. Sorted IDs make placement repeatable.
	var parents:Array=[]
	var keys:=targets.keys()
	keys.sort()
	for id in keys:
		if id.begins_with("tree_") or id.begins_with("wildtree_"):
			var at:Vector3=targets[id].position
			parents.append(Vector2(at.x,at.z))
	for day in days:
		woodland.day=day
		if woodland.trees.size()>=Woodland.MAX_TREES:
			continue
		# Severe regional pressure reduces autonomous reproduction.
		if regrowth.size()>=20 and posmod(day,3)!=0:
			continue
		for attempt in range(16):
			var row:=Woodland.candidate(seed_value,day,parents,attempt)
			if row.is_empty() or not woodland_free(row):
				continue
			var spaced:=true
			for tree in woodland.trees.values():
				if Vector2(tree.x,tree.z).distance_to(Vector2(row.x,row.z))<3.0:
					spaced=false
					break
			if not spaced:
				continue
			var id:="wildtree_%d"%day
			woodland.trees[id]=row
			spawn_wild_tree(id,elapsed)
			break
