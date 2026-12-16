extends SceneTree
const Inventory = preload("res://systems/inventory/inventory.gd")
const Needs = preload("res://systems/survival/needs.gd")
const Foundry = preload("res://systems/recycling/foundry.gd")
const Terrain = preload("res://systems/world/terrain.gd")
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
	verify(snapshot.collected.has("casa_maca") and snapshot.collected.has("carro_sucata"),"persistent pickups")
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
	verify(progressed.collected.has(first_tree_id) and int(progressed.inventory.axe)==1,"wood and tool persisted")
	main.leave_world()
	await settle()
	main.enter_world(638412,progressed)
	await settle()
	world=main.game
	verify(not world.region.targets.has(first_tree_id),"cut tree remains absent after reload")
	var lake: Vector2 = world.region.terrain.lake_center
	world.player.position=Vector3(lake.x, 0.8, lake.y)
	world.player.velocity=Vector3.ZERO
	await settle(140)
	verify(world.player.swimming,"deep water swimming uses buoyancy")
	verify(world.player.position.y > Terrain.WATER_Y-1.0,"surface swimming prevents permanent sinking")
	main.queue_free()
	await settle()
	var test_dir := DirAccess.open(Save.directory)
	if test_dir:
		for file in test_dir.get_files():
			DirAccess.remove_absolute(Save.directory.path_join(file))
		DirAccess.remove_absolute(Save.directory)
	print("Afterfall: %d verificações, %d falhas." % [checks,failures])
	quit(1 if failures else 0)
