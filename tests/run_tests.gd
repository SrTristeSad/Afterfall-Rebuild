extends SceneTree
const Inventory = preload("res://systems/inventory/inventory.gd")
const Needs = preload("res://systems/survival/needs.gd")
const Foundry = preload("res://systems/recycling/foundry.gd")
const Terrain = preload("res://systems/world/terrain.gd")
const Layout = preload("res://systems/world/world_layout.gd")
const Profile = preload("res://systems/world/world_terrain.gd")
const Sites = preload("res://systems/world/exploration_sites.gd")
const RegionalStorage = preload("res://systems/inventory/regional_storage.gd")
const Catalog = preload("res://data/item_catalog.gd")
const Save = preload("res://core/persistence/save_store.gd")
const Wounds = preload("res://systems/survival/wounds.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func verify(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func settle(frames: int = 3) -> void:
	for i in range(frames):
		await physics_frame
		await process_frame

func aim(world: Node3D, id: String, at: Vector3) -> void:
	var p: CharacterBody3D = world.player
	p.position = at
	p.velocity = Vector3.ZERO
	var target: Node3D = world.region.targets[id]
	var shape := target.find_child("*", false, false)
	for child in target.get_children():
		if child is CollisionShape3D:
			shape = child
			break
	var point: Vector3 = shape.global_position if shape is CollisionShape3D else target.global_position
	var delta := point-(p.position+Vector3.UP*1.6)
	p.rotation.y = atan2(-delta.x,-delta.z)
	p.pitch = atan2(delta.y,Vector2(delta.x,delta.z).length())
	p.view.rotation.x = p.pitch
	await settle()

func run() -> void:
	# Never touch a real player save, including on Windows.
	Save.directory = "user://afterfall_test_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	var inv := Inventory.new()
	inv.capacity = 1
	verify(inv.change({"apple":8}),"stack accepted")
	verify(inv.slots_used()==1,"stack occupies one slot")
	verify(not inv.change({"apple":1}),"capacity enforced")
	verify(inv.amount("apple")==8,"overflow preserves contents")
	verify(not inv.change({"fake":1}),"unknown item blocked")
	verify(not inv.change({"apple":-9}),"negative stock blocked")
	verify(not inv.restore({"apple":2.5}),"non-integral restore blocked")
	var dest := Inventory.new()
	dest.capacity = 1
	verify(dest.change({"clean_water":6}),"destination full")
	verify(not inv.transfer_to(dest,"apple",1),"full transfer rejected")
	verify(inv.amount("apple")==8 and dest.amount("clean_water")==6,"transfer preserved both")
	verify(dest.change({"clean_water":-6}),"empty destination")
	verify(inv.transfer_to(dest,"apple",2),"transfer accepts valid quantity")
	verify(inv.amount("apple")==6 and dest.amount("apple")==2,"transfer conservation")
	var needs := Needs.new()
	var hunger := needs.food
	verify(needs.consume(inv,"apple"),"consume")
	verify(needs.food>hunger and inv.amount("apple")==5,"consumption changes item and needs")
	var before := needs.water
	needs.advance(80,false)
	verify(needs.water<before,"needs advance")
	var forge := Foundry.new()
	var metal := Inventory.new()
	verify(metal.change({"scrap_iron":5,"wood":2}),"foundry inputs")
	verify(forge.start(metal),"start foundry")
	verify(not forge.start(metal),"no concurrent batch")
	verify(forge.charge==4 and metal.amount("scrap_iron")==1 and metal.amount("wood")==1,"charge consumes scrap and fuel")
	forge.step(4)
	verify(forge.charge==4 and forge.liquid==0 and forge.remaining==4,"timed processing")
	var copy := Foundry.new()
	verify(copy.restore(forge.snapshot()),"mid-batch persistence")
	copy.step(4)
	verify(copy.charge==0 and copy.liquid==4,"complete after restore")
	verify(copy.mold(metal),"mold")
	verify(copy.liquid==3 and metal.amount("iron_bar")==1,"mass conserved")
	var full := Inventory.new()
	full.capacity=1
	full.change({"apple":8})
	verify(not copy.mold(full) and copy.liquid==3,"molding overflow preserves molten metal")
	var terrain := Terrain.new()
	var second := Terrain.new()
	terrain.generate(606,true)
	second.generate(606,true)
	verify(terrain.heights==second.heights,"deterministic terrain")
	second.generate(607,true)
	verify(terrain.heights!=second.heights,"seed variation")
	verify(terrain.flat_area(Rect2(-4,-4,8,8)),"dry starting parcel")
	verify(terrain.make_mesh().get_surface_count()==1,"ground mesh")
	verify(terrain.make_water_mesh().get_surface_count()==1,"water mesh")
	var land_ok := true
	for z in range(-118,119,2):
		for x in range(-118,119,2):
			var h := terrain.height_at(x,z)
			for neighbor in [terrain.height_at(x+2,z),terrain.height_at(x,z+2)]:
				if h>=Terrain.WATER_Y and neighbor>=Terrain.WATER_Y and absf(h-neighbor)>=1.4:
					land_ok=false
	verify(land_ok,"dry land slopes; deep water intentionally steeper")
	for item in Catalog.ITEMS.values():
		verify(ResourceLoader.exists(item.model),"model exists: "+str(item.name))
		verify(not str(item.use).is_empty(),"item utility: "+str(item.name))
	var wound := {"hp":100,"alive":true}
	verify(Wounds.add_contact(wound,10)==1,"migrated wound module")
	verify(Wounds.advance(wound,6.0)==1,"bleeding pulse")
	# Full scene boot and real physics.
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await settle()
	verify(is_instance_valid(main.menu),"main menu boots")
	main.enter_world(638412,{})
	await settle(8)
	var world: Node3D = main.game
	verify(world.region.targets.size()>=10,"world interaction targets")
	var clinic: Node3D=world.stream.regions[Vector2i(-1,1)]
	verify(clinic.storage.inventories["clinica_medicamentos"].amount("medkit")==1,"clinic contains functional medicine")
	var garage: Node3D=world.stream.regions[Vector2i(1,1)]
	verify(garage.targets.has("oficina_caminhao") and garage.targets.has("oficina_bancada"),"garage salvage and bench instantiated")
	var rural: Node3D=world.stream.regions[Vector2i(0,-1)]
	verify(rural.targets.has("rural_cama") and rural.storage.inventories["rural_lenha"].amount("wood")==8,"rural shelter and finite renewable-material stock")
	var store: Node3D=world.stream.regions[Vector2i(-1,-1)]
	verify(store.storage.inventories["mercearia_prateleira"].amount("canned_food")==6,"grocery supplies instantiated")
	verify(world.stream.visited.size()==1,"streaming neighbors does not reveal unexplored map sectors")
	verify(world.player.is_on_floor(),"player standing on terrain")
	verify(world.player.model!=null and world.player.animation!=null,"real animated character imported")
	var start: Vector3=world.player.position
	Input.action_press("move_forward")
	await settle(45)
	Input.action_release("move_forward")
	verify(world.player.position.z<start.z-0.4,"real player movement")
	await aim(world,"casa_porta",Vector3(0,0.2,5))
	verify(world.current_target==world.region.door,"door ray target")
	world.interact()
	await settle()
	verify(world.region.door_open,"door opens")
	await aim(world,"casa_maca",Vector3(-2.52,0.23,0.5))
	verify(world.current_target==world.region.targets["casa_maca"],"food targeted in interior")
	world.interact()
	await settle()
	verify(world.inventory.amount("apple")==2 and world.region.collected.has("casa_maca"),"pickup transaction + world removal")
	world.toggle_inventory()
	verify(world.hud.selected_panel=="inventory" and not world.player.active,"inventory panel")
	world.consume("apple")
	verify(world.inventory.amount("apple")==1,"game consumption")
	world.toggle_inventory()
	verify(world.player.active,"inventory closes")
	world.player.toggle_camera()
	await settle()
	verify(world.player.third_person and world.player.model.visible,"third-person model visible")
	world.player.toggle_camera()
	verify(not world.player.model.visible,"first-person model hidden")
	# Full interaction path: recover wood, salvage car, start furnace and mold.
	await aim(world,"casa_madeira",Vector3(2.3,0.23,0.6))
	verify(world.current_target==world.region.targets["casa_madeira"],"wood target")
	world.interact()
	await settle()
	verify(world.inventory.amount("wood")==3,"wood acquired")
	var car: Node3D=world.region.targets["carro_sucata"]
	await aim(world,"carro_sucata",world.region.ground_at(car.position.x,car.position.z+3.0)+Vector3.UP*0.2)
	verify(world.current_target==car,"car salvage ray")
	world.interact()
	await settle()
	verify(world.inventory.amount("scrap_iron")==6 and not world.region.targets.has("carro_sucata"),"finite vehicle salvage")
	var furnace: Node3D=world.region.targets["furnace"]
	await aim(world,"furnace",furnace.global_position+Vector3(0,0.12,2.0))
	verify(world.current_target==furnace,"furnace reachable")
	world.interact()
	verify(world.foundry.charge==4,"furnace consumes scrap via interaction")
	world.foundry.step(8.0)
	var recycler: Node3D=world.region.targets["recycler"]
	await aim(world,"recycler",recycler.global_position+Vector3(0,0.12,2.0))
	verify(world.current_target==recycler,"recycler reachable")
	world.interact()
	verify(world.inventory.amount("iron_bar")==1 and world.foundry.liquid==3,"recycler integration")
	verify(world.save_world(false),"save real world")
	var snapshot := Save.read(world.seed_value)
	verify(not snapshot.is_empty(),"read save")
	verify(snapshot.regions["0,0"].collected.has("casa_maca") and snapshot.regions["0,0"].collected.has("carro_sucata"),"persistent pickups")
	verify(int(snapshot.inventory.get("iron_bar",0))==1 and int(snapshot.foundry.liquid)==3,"persistent industrial stock")
	verify(world.save_world(false),"rotate save")
	var corrupt := FileAccess.open(Save.path_for(world.seed_value),FileAccess.WRITE)
	corrupt.store_string("invalid")
	corrupt.close()
	verify(not Save.read(world.seed_value).is_empty(),"backup recovery")
	main.leave_world()
	await settle()
	main.enter_world(638412,snapshot)
	await settle(6)
	world=main.game
	verify(not world.region.targets.has("casa_maca") and not world.region.targets.has("carro_sucata"),"collected objects do not recur")
	verify(world.region.door_open,"door state restored")
	verify(world.foundry.liquid==3 and world.inventory.amount("iron_bar")==1,"world round trip")
	verify(Save.list_worlds().has(638412),"save selection")
	var first_tree: Node3D
	var first_tree_id := ""
	var shortest := INF
	for id in world.region.targets:
		if str(id).begins_with("tree_"):
			var tree: Node3D = world.region.targets[id]
			if tree.position.length() < shortest:
				shortest=tree.position.length()
				first_tree=tree
				first_tree_id=id
	verify(first_tree!=null,"harvestable forest")
	var tree_pos: Vector3 = first_tree.position
	await aim(world,first_tree_id,world.region.ground_at(tree_pos.x,tree_pos.z+2)+Vector3.UP*0.15)
	verify(world.current_target == first_tree,"tree reachable")
	var wood_before: int=world.inventory.amount("wood")
	world.interact()
	verify(world.inventory.amount("wood")==wood_before and not world.region.collected.has(first_tree_id),"tree requires axe")
	recycler=world.region.targets["recycler"]
	await aim(world,"recycler",recycler.global_position+Vector3(0,0.12,2.0))
	world.interact()
	verify(world.inventory.amount("iron_bar")==2,"second bar")
	var bench: Node3D=world.region.targets["bench"]
	await aim(world,"bench",bench.global_position+Vector3(0,0.12,1.9))
	verify(world.current_target==bench,"bench reachable")
	world.interact()
	verify(world.inventory.amount("axe")==1 and world.inventory.amount("iron_bar")==0,"fabrication consumes bars and produces axe")
	await aim(world,first_tree_id,world.region.ground_at(tree_pos.x,tree_pos.z+2)+Vector3.UP*0.15)
	world.interact()
	await settle()
	verify(world.region.collected.has(first_tree_id) and not world.region.targets.has(first_tree_id),"tree harvested and removed")
	verify(world.inventory.amount("wood")==wood_before+3,"wood gained after crafting cost")
	verify(world.save_world(false),"save harvested tree")
	var progressed := Save.read(world.seed_value)
	verify(progressed.regions["0,0"].collected.has(first_tree_id) and int(progressed.inventory.axe)==1,"wood and tool persisted")
	main.leave_world()
	await settle()
	main.enter_world(638412,progressed)
	await settle()
	world=main.game
	verify(not world.region.targets.has(first_tree_id),"cut tree remains absent after reload")
	var lake: Vector2 = world.region.terrain.lake_center
	# Lake bridges may now cross the old swim test's spawn. Choose water
	# away from the road deck, and confirm the depth before entering.
	var swim_point := lake
	if absf(swim_point.y-16.0)<5.0:
		swim_point.y += 8.0 if swim_point.y>=16.0 else -8.0
	verify(world.stream.profile.water_depth(swim_point.x,swim_point.y)>Terrain.SWIM_DEPTH,"swim test point is deep open water")
	world.player.position=Vector3(swim_point.x, 0.8, swim_point.y)
	world.player.velocity=Vector3.ZERO
	await settle(140)
	verify(world.player.swimming,"deep water swimming uses buoyancy")
	verify(world.player.position.y > Terrain.WATER_Y-1.0,"surface swimming prevents permanent sinking")
	# Region generation and persistence are checked independently of the first map.
	var profile := Profile.new()
	profile.configure(638412)
	var central := profile.build(Vector2i.ZERO)
	var east := profile.build(Vector2i(1,0))
	var east2 := profile.build(Vector2i(2,0))
	var south := profile.build(Vector2i(0,1))
	var shared_edges_ok := true
	for i in range(Terrain.SIDE):
		var row: int=i*Terrain.SIDE
		if central.heights[row+Terrain.SIDE-1]!=east.heights[row] or east.heights[row+Terrain.SIDE-1]!=east2.heights[row] or central.heights[(Terrain.SIDE-1)*Terrain.SIDE+i]!=south.heights[i]:
			shared_edges_ok=false
	verify(shared_edges_ok,"three exact matching terrain borders")
	var a: Array = central.make_mesh(profile,Vector2.ZERO).surface_get_arrays(0)
	var b: Array = east.make_mesh(profile,Layout.origin(Vector2i(1,0))).surface_get_arrays(0)
	var smooth_normals := true
	for i in range(Terrain.SIDE):
		if a[Mesh.ARRAY_NORMAL][i*Terrain.SIDE+Terrain.SIDE-1].dot(b[Mesh.ARRAY_NORMAL][i*Terrain.SIDE])<0.9999:
			smooth_normals=false
	verify(smooth_normals,"matching seam normals")
	verify(profile.build(Vector2i(1,0)).heights==east.heights,"regional terrain deterministic")
	var different := Profile.new()
	different.configure(638413)
	verify(different.build(Vector2i(1,0)).heights!=east.heights,"regional seed variation")
	verify(Layout.MAX_REGIONS==81 and profile.descriptions.size()==81,"finite 81-region world")
	verify(Layout.neighborhood(Vector2i(4,4)).size()==4,"bounded neighbors at outer world corner")
	verify(Layout.coord_for(122.01,0)==Vector2i(1,0) and Layout.coord_for(-122.01,0)==Vector2i(-1,0),"signed region coordinate mapping")
	verify(world.stream.regions.size()==9,"nine regions loaded around origin")
	# Walking crosses the seam using real collision geometry, not a teleport.
	world.player.position=world.stream.ground_at(120.6,16)+Vector3.UP*0.15
	world.player.velocity=Vector3.ZERO
	world.player.rotation.y=-PI/2
	world.player.pitch=0
	world.player.view.rotation.x=0
	await settle(5)
	Input.action_press("move_forward")
	await settle(46)
	Input.action_release("move_forward")
	await settle(9)
	verify(world.player.position.x>122.0 and world.region.coord==Vector2i(1,0),"walking crosses eastern region edge")
	verify(world.player.is_on_floor(),"collision continuity across region border")
	verify(world.stream.regions.size()==9 and not world.stream.regions.has(Vector2i(-1,0)),"stream unloads distant strip")
	var eastern_region: Node3D=world.region
	verify(eastern_region.targets.has("casa_maca") and not world.stream.regions[Vector2i.ZERO].targets.has("casa_maca"),"same local ID in different regions stays independent")
	# Door and loot actually interacted with in the satellite house.
	var house_at: Vector3=eastern_region.house.global_position
	await aim(world,"casa_porta",house_at+Vector3(0,0.2,6))
	verify(world.current_target==eastern_region.door,"satellite house door reachable")
	world.interact()
	await settle()
	verify(eastern_region.door_open,"satellite door opens")
	var apple_count: int=world.inventory.amount("apple")
	await aim(world,"casa_maca",house_at+Vector3(-2.52,0.23,1.5))
	verify(world.current_target==eastern_region.targets["casa_maca"],"satellite house food reachable")
	world.interact()
	await settle()
	verify(world.inventory.amount("apple")>apple_count and eastern_region.collected.has("casa_maca"),"regional loot transaction")
	var outpost: Node3D=world.stream.regions[Vector2i(0,1)]
	verify(outpost.targets.has("posto_carro") and outpost.targets.has("posto_agua"),"outpost has contextual resources")
	world.player.position=world.stream.ground_at(3*Layout.SIZE+2,3*Layout.SIZE+2)+Vector3.UP*0.15
	world.player.velocity=Vector3.ZERO
	await settle(12)
	verify(not world.stream.regions.has(Vector2i.ZERO) and not world.stream.regions.has(Vector2i(1,0)),"origin and east unloaded when distant")
	verify(world.stream.regions.size()==9,"stream memory window bounded")
	verify(world.stream.state_by_key["1,0"].collected.has("casa_maca"),"unloaded region state retained")
	world.player.position=world.stream.ground_at(house_at.x,house_at.z+6)+Vector3.UP*0.15
	world.player.velocity=Vector3.ZERO
	await settle(12)
	verify(world.region.coord==Vector2i(1,0) and world.region.door_open and not world.region.targets.has("casa_maca"),"door and loot restored after regional unload")
	verify(world.save_world(false),"save from outside origin")
	var regional := Save.read(world.seed_value)
	verify(regional.format==3 and regional.regions.has("0,0") and regional.regions.has("1,0"),"regional format retains both changes")
	verify(regional.position[0]>122.0,"global coordinates saved")
	var invalid := regional.duplicate(true)
	invalid.regions["5,0"]={"collected":[],"door_open":false}
	verify(not Save.validate(invalid,world.seed_value),"invalid region rejected")
	# Build a genuine legacy-format save, write its raw bytes, then migrate on read.
	var legacy := progressed.duplicate(true)
	legacy.format=1
	legacy.collected=legacy.regions["0,0"].collected
	legacy.door_open=legacy.regions["0,0"].door_open
	legacy.erase("regions")
	verify(Save.validate(legacy,world.seed_value),"legacy format accepted")
	var legacy_file := FileAccess.open(Save.path_for(world.seed_value)+".legacy",FileAccess.WRITE)
	legacy_file.store_string(JSON.stringify(legacy))
	legacy_file.close()
	var upgraded := Save.read_file(Save.path_for(world.seed_value)+".legacy",world.seed_value)
	verify(upgraded.format==3 and upgraded.regions["0,0"].collected.has(first_tree_id) and upgraded.regions["0,0"].door_open,"v1 file migrates without losing collected tree or door")
	main.leave_world()
	await settle()
	main.enter_world(638412,regional)
	await settle(10)
	world=main.game
	verify(world.region.coord==Vector2i(1,0) and world.player.position.x>122.0,"reload opens correct region")
	verify(world.region.door_open and not world.region.targets.has("casa_maca"),"satellite world persistence after full reload")
	verify(not world.stream.regions[Vector2i.ZERO].targets.has(first_tree_id),"origin harvested tree persists across regional save")
	# Regional storage and drop invariants.
	var store_data := RegionalStorage.new()
	store_data.setup({})
	var external := store_data.register("crate",{"scrap_iron":4})
	verify(external.amount("scrap_iron")==4 and store_data.changes().is_empty(),"untouched stock is deterministic and sparse")
	verify(external.change({"scrap_iron":-4}),"crate can be emptied")
	verify(store_data.changes().has("crate") and store_data.changes().crate.is_empty(),"empty crate is explicit persistent override")
	var restored_store := RegionalStorage.new()
	restored_store.setup({"containers":store_data.changes()})
	verify(restored_store.register("crate",{"scrap_iron":4}).amount("scrap_iron")==0,"empty crate never refills")
	verify(not RegionalStorage.valid_containers({"crate":{"apple":0}}),"reject malformed containers")
	verify(not RegionalStorage.valid_drops({"drop_0":{"item":"fake","qty":1,"position":[0,0,0]}},Layout.HALF),"reject unknown dropped item")
	var meds:=Inventory.new()
	meds.change({"bandage":1,"medkit":1})
	var injured:=Needs.new()
	injured.hp=30
	Wounds.add_contact(injured.wound_state,18)
	verify(injured.treat(meds,"bandage") and injured.hp==48 and Wounds.severity(injured.wound_state)==1 and meds.amount("bandage")==0,"bandage heals and reduces bleeding")
	verify(injured.treat(meds,"medkit") and injured.hp==98 and Wounds.severity(injured.wound_state)==0 and meds.amount("medkit")==0,"medkit heals and stops bleeding")
	# Verify five additional site classes in the initial neighborhood,
	# without replacing any v0.1.0 site or modifying terrain height.
	for coord in Sites.FIXED:
		var tile: RefCounted=profile.build(coord)
		var plan:=Sites.choose(Layout.region_seed(638412,coord),coord,tile)
		verify(not plan.is_empty() and plan.kind==Sites.FIXED[coord],"additional site "+Sites.FIXED[coord])
		verify(plan==Sites.choose(Layout.region_seed(638412,coord),coord,tile),"deterministic plot "+Sites.FIXED[coord])
	# Real movement and raycasts inside a depot.
	world.player.position=world.stream.ground_at(-Layout.SIZE,16)+Vector3.UP*0.15
	world.player.velocity=Vector3.ZERO
	await settle(12)
	verify(world.region.coord==Vector2i(-1,0) and world.region.extra_site.kind=="depot","depot loaded in western region")
	var depot: Node3D=world.region
	var at: Vector2=depot.extra_site.at+Layout.origin(depot.coord)
	var depot_base: float=depot.extra_site.base
	world.player.position=world.stream.ground_at(at.x,at.y-8.5)+Vector3.UP*0.15
	world.player.rotation.y=PI
	world.player.velocity=Vector3.ZERO
	world.player.pitch=0
	world.player.view.rotation.x=0
	await settle(4)
	Input.action_press("move_forward")
	await settle(105)
	Input.action_release("move_forward")
	await settle(5)
	verify(world.player.position.z>at.y-4 and world.player.is_on_floor(),"accessible depot ramp and interior")
	var crate: Node3D=depot.targets["deposito_caixa"]
	await aim(world,"deposito_caixa",Vector3(crate.global_position.x+1.65,crate.global_position.y+0.06,crate.global_position.z))
	verify(world.current_target==crate,"depot crate reachable")
	world.interact()
	verify(world.hud.selected_panel=="storage" and not world.player.active,"storage panel opens on interaction")
	var crate_inv: RefCounted=depot.storage.inventories["deposito_caixa"]
	var initial_iron: int=crate_inv.amount("scrap_iron")
	var carried_iron: int=world.inventory.amount("scrap_iron")
	world.hud.transfer_requested.emit("scrap_iron",2,false)
	verify(crate_inv.amount("scrap_iron")==initial_iron-2 and world.inventory.amount("scrap_iron")==carried_iron+2,"UI withdraws precise quantity")
	world.hud.transfer_requested.emit("scrap_iron",1,true)
	verify(crate_inv.amount("scrap_iron")==initial_iron-1 and world.inventory.amount("scrap_iron")==carried_iron+1,"UI deposits precise quantity")
	world.hud.transfer_requested.emit("scrap_iron",1000,false)
	verify(crate_inv.amount("scrap_iron")==initial_iron-1,"invalid transfer preserves stock")
	for item in crate_inv.contents.keys():
		world.hud.transfer_requested.emit(item,crate_inv.amount(item),false)
	verify(crate_inv.contents.is_empty(),"all depot stock withdrawn")
	world.toggle_inventory()
	verify(world.player.active,"storage closes back to play")
	# Drop and retrieve a stack on a known free dry interior floor.
	world.player.position=Vector3(at.x,float(depot.extra_site.base)+0.20,at.y-1.5)
	world.player.rotation.y=0
	world.player.velocity=Vector3.ZERO
	await settle(5)
	var wood_carried: int=world.inventory.amount("wood")
	world.toggle_inventory()
	verify(world.drop_item("wood",2),"drop from backpack onto physical floor")
	verify(world.inventory.amount("wood")==wood_carried-2 and depot.storage.drops.size()==1,"drop has one world record and no duplicate inventory")
	verify(not world.drop_item("wood",1) and world.inventory.amount("wood")==wood_carried-2,"occupied drop placement preserves inventory")
	world.toggle_inventory()
	var dropped: Dictionary=depot.storage.drops.duplicate(true)
	verify(world.save_world(false),"persist empty crate and dropped stack")
	var stored_world:=Save.read(world.seed_value)
	verify(stored_world.regions["-1,0"].containers["deposito_caixa"].is_empty(),"save stores explicit empty crate")
	verify(stored_world.regions["-1,0"].drops.size()==1,"save stores drop")
	# Leave the region and reload, then use a physical interaction to reclaim.
	world.player.position=world.stream.ground_at(3*Layout.SIZE,3*Layout.SIZE+16)+Vector3.UP*0.2
	world.player.velocity=Vector3.ZERO
	await settle(12)
	verify(not world.stream.regions.has(Vector2i(-1,0)),"depot unloaded")
	world.player.position=Vector3(at.x,depot_base+0.20,at.y-1.5)
	world.player.velocity=Vector3.ZERO
	await settle(12)
	depot=world.region
	verify(depot.storage.inventories["deposito_caixa"].contents.is_empty(),"depot does not refill after streaming")
	verify(depot.storage.drops==dropped,"drop restored after streaming")
	var drop_key: String=depot.storage.drops.keys()[0]
	var drop_node: Node3D=depot.targets[drop_key]
	await aim(world,drop_key,drop_node.global_position+Vector3(0,0.08,1.45))
	verify(world.current_target==drop_node,"dropped item physically reachable")
	world.interact()
	await settle()
	verify(depot.storage.drops.is_empty() and world.inventory.amount("wood")==wood_carried,"pickup conserves dropped quantity")
	# Full world reload keeps the empty box; picked-up drops cannot reappear.
	verify(world.save_world(false),"save after recovering drop")
	var current_saved:=Save.read(world.seed_value)
	main.leave_world()
	await settle()
	main.enter_world(638412,current_saved)
	await settle(10)
	world=main.game
	verify(world.region.storage.inventories["deposito_caixa"].contents.is_empty() and world.region.storage.drops.is_empty(),"full reload preserves empty crate and removed drop")
	verify(world.stream.visited.has("-1,0") and world.stream.visited.has("3,3"),"visited sectors persist after full reload")
	verify(world.stream.map_data()["-1,0"].extra=="depot","map identifies actual visited site")
	world.toggle_map()
	verify(world.hud.selected_panel=="map" and not world.player.active,"map panel opens")
	world.toggle_map()
	verify(world.player.active,"map closes to play")
	# v2 remains compatible and does not reseed existing loot or doors.
	var version2:=regional.duplicate(true)
	version2.format=2
	version2.erase("visited")
	for key in version2.regions:
		version2.regions[key].erase("containers")
		version2.regions[key].erase("drops")
	verify(Save.validate(version2,world.seed_value),"v2 save accepted")
	var migrated:=Save.upgrade(version2)
	verify(migrated.format==3 and migrated.regions["1,0"].collected.has("casa_maca") and migrated.regions["1,0"].containers.is_empty(),"v2 migration preserves visited regional state")
	main.queue_free()
	await settle()
	var test_dir := DirAccess.open(Save.directory)
	if test_dir:
		for file in test_dir.get_files():
			DirAccess.remove_absolute(Save.directory.path_join(file))
		DirAccess.remove_absolute(Save.directory)
	print("Afterfall: %d verificações, %d falhas." % [checks,failures])
	quit(1 if failures else 0)
