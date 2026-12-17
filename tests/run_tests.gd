extends SceneTree
const Inventory = preload("res://systems/inventory/inventory.gd")
const Gear = preload("res://systems/inventory/equipment.gd")
const Needs = preload("res://systems/survival/needs.gd")
const Foundry = preload("res://systems/recycling/foundry.gd")
const Terrain = preload("res://systems/world/terrain.gd")
const Layout = preload("res://systems/world/world_layout.gd")
const Profile = preload("res://systems/world/world_terrain.gd")
const Sites = preload("res://systems/world/exploration_sites.gd")
const RegionalStorage = preload("res://systems/inventory/regional_storage.gd")
const Catalog = preload("res://data/item_catalog.gd")
const Save = preload("res://core/persistence/save_store.gd")
const CraftGrid=preload("res://systems/crafting/craft_grid.gd")
const Workbench=preload("res://systems/crafting/workbench.gd")
const Weather=preload("res://systems/environment/weather.gd")
const Rain=preload("res://systems/environment/sheltered_rain.gd")
const Kitchen=preload("res://systems/food/kitchen.gd")
const Audio=preload("res://systems/audio/world_audio.gd")
const Clock=preload("res://systems/environment/day_cycle.gd")
const Wounds = preload("res://systems/survival/wounds.gd")
const Farm=preload("res://systems/agriculture/farm.gd")
const Fish=preload("res://systems/ecosystem/fish_stock.gd")
const Building=preload("res://systems/construction/build_layout.gd")
const Placement=preload("res://systems/construction/build_placement.gd")
const Network=preload("res://systems/automation/network.gd")
const Industry=preload("res://systems/industry/recipes.gd")
const Machine=preload("res://systems/industry/machine.gd")
const Woodland=preload("res://systems/ecosystem/woodland.gd")
const VehicleData=preload("res://systems/vehicles/vehicle_data.gd")
const VehicleMechanics=preload("res://systems/vehicles/mechanics.gd")
const Prefs=preload("res://core/settings/preferences.gd")
const Touch=preload("res://interfaces/touch_controls.gd")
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
	var draft:Array=[{"id":"cloth","qty":2},{},{},{}]
	var bag:=Inventory.new()
	bag.capacity=1
	bag.change({"cloth":3})
	verify(CraftGrid.result(draft,2)=="bandage","handcraft recognized")
	verify(CraftGrid.fabricate(bag,draft,2)=="" and bag.amount("cloth")==3,"full backpack preserves ingredients")
	bag.change({"cloth":-1})
	verify(CraftGrid.fabricate(bag,draft,2)=="bandage" and bag.amount("bandage")==1,"handcraft atomic output")
	verify(CraftGrid.fabricate(bag,draft,2)=="","cannot duplicate material")
	verify(CraftGrid.result([{"id":"cloth","qty":3},{},{},{}],2)=="","surplus not valid")
	verify(CraftGrid.result([{"id":"wood","qty":1},{"id":"iron_bar","qty":2},{},{}],2)=="","axe requires workbench")
	verify(CraftGrid.result([{"id":"wood","qty":1},{"id":"iron_bar","qty":1},{"id":"iron_bar","qty":1},{},{},{},{},{},{}],3)=="axe","distributed materials match")
	verify(CraftGrid.result([{"id":"axe","qty":1},{},{},{}],2)=="","durable items cannot be ingredients")
	var furnace_test:=Foundry.new()
	var metal_bag:=Inventory.new()
	metal_bag.change({"scrap_iron":6,"wood":2})
	verify(not furnace_test.start(metal_bag,5) and metal_bag.amount("scrap_iron")==6,"reject overcharged furnace")
	verify(furnace_test.start(metal_bag,2) and metal_bag.amount("scrap_iron")==4 and metal_bag.amount("wood")==1,"specific charge")
	var restored_furnace:=Foundry.new()
	verify(restored_furnace.restore(furnace_test.snapshot()) and restored_furnace.charge==2,"charge persisted")
	restored_furnace.step(8)
	verify(not restored_furnace.mold(metal_bag,3) and restored_furnace.liquid==2,"reject excess molding")
	verify(restored_furnace.mold(metal_bag,2) and metal_bag.amount("iron_bar")==2 and restored_furnace.liquid==0,"bulk molding")
	# Never touch a real player save, including on Windows.
	Save.directory = "user://afterfall_test_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	Audio.prefs_path="user://afterfall_test_audio_%d.cfg" % OS.get_process_id()
	Prefs.path="user://afterfall_test_graphics_%d.cfg" % OS.get_process_id()
	for id in Prefs.IDS.slice(0,4):
		verify(Prefs.save(Prefs.preset(id)) and Prefs.read().profile==id,"graphics profile persisted: "+id)
	verify(Prefs.save({"profile":"custom","rain":999,"distance":-1,"shrubs":-25,"sensitivity":9.0}) and Prefs.read().rain==360 and Prefs.values().distance==20 and Prefs.values().shrubs==0 and Prefs.values().sensitivity==2.5,"custom settings clamped and loaded")
	Prefs.save(Prefs.preset("medium"))
	var wet_weather:Dictionary={}
	var rain_at:float=0.0
	for cycle in range(1,35,2):
		var sample:=Weather.sample(638412,cycle*Weather.SLOT_SECONDS+20)
		if sample.rain>0.9:
			wet_weather=sample
			rain_at=cycle*Weather.SLOT_SECONDS+20
			break
	verify(not wet_weather.is_empty(),"seed produces rain events")
	verify(Weather.sample(638412,rain_at)==wet_weather,"weather reconstructed exactly by seed and time")
	verify(Weather.sample(638412,0.0).rain==0.0 and Weather.sample(638412,5.0*Clock.DAY_SECONDS).season=="Verão","clear start, seasonal calendar")
	verify(wet_weather.humidity>=0.7 and wet_weather.wind>0.5,"rain changes humidity and wind")
	var climate_needs:=Needs.new()
	var indoors:=Needs.new()
	climate_needs.advance(90,false,{"rain":1.0,"temperature":9.0,"wind":0.8})
	indoors.advance(90,false,{"rain":1.0,"temperature":9.0,"wind":0.8,"sheltered":true})
	verify(climate_needs.wetness>45 and indoors.wetness==0.0,"roof prevents rain exposure")
	verify(climate_needs.body_temperature<indoors.body_temperature,"shelter buffers temperature")
	climate_needs.advance(20,false,{"underwater":true,"swimming":true})
	verify(climate_needs.oxygen==0.0 and climate_needs.hp<100 and Wounds.severity(climate_needs.wound_state)==0,"suffocation damages without creating bleeding")
	climate_needs.advance(5,false,{"sheltered":true})
	verify(climate_needs.oxygen==100.0 and climate_needs.wetness<100.0,"surface replenishes oxygen; cover dries")
	climate_needs.sleep_debt=80.0
	climate_needs.energy=20.0
	verify(climate_needs.stamina_factor()<0.85 and climate_needs.rest() and climate_needs.sleep_debt==52.0,"sleep debt and energy affect movement, bed restores")
	var restored_needs:=Needs.new()
	verify(restored_needs.restore(climate_needs.snapshot()) and restored_needs.snapshot()==climate_needs.snapshot(),"weather exposure and physiology persist")
	var corrupt_needs:=climate_needs.snapshot()
	corrupt_needs.oxygen=-1.0
	verify(not restored_needs.restore(corrupt_needs),"invalid oxygen rejected")
	# Water is renewable but bottles/fuel are conserved.
	var drink_inv:=Inventory.new()
	var water_needs:=Needs.new()
	var stove:=Kitchen.new()
	verify(drink_inv.change({"clean_water":2,"wood":1}),"water cycle supplies")
	verify(water_needs.consume(drink_inv,"clean_water",0) and drink_inv.amount("empty_bottle")==1 and drink_inv.amount("clean_water")==1,"drinking returns exact reusable bottle")
	verify(Kitchen.fill(drink_inv) and drink_inv.amount("empty_bottle")==0 and drink_inv.amount("raw_water")==1,"water filling converts rather than generates containers")
	verify(not Kitchen.fill(drink_inv),"no filling without bottle")
	verify(stove.start(drink_inv) and drink_inv.amount("raw_water")==0 and drink_inv.amount("wood")==0,"treatment spends raw water and fuel")
	verify(not stove.start(drink_inv) and not stove.collect(drink_inv),"cannot collect before completion or double start")
	stove.step(5.0)
	var saved_stove:=Kitchen.new()
	verify(saved_stove.restore(stove.snapshot()) and saved_stove.remaining==7.0,"unfinished treatment persists")
	saved_stove.step(7.0)
	var busy_bag:=Inventory.new()
	busy_bag.capacity=1
	busy_bag.change({"wood":10})
	verify(not saved_stove.collect(busy_bag) and saved_stove.ready==1,"full inventory cannot lose ready water")
	verify(saved_stove.collect(drink_inv) and saved_stove.ready==0 and drink_inv.amount("clean_water")==2,"water loop conserves two bottles")
	var full_drink:=Inventory.new()
	full_drink.capacity=1
	full_drink.change({"clean_water":2})
	verify(not water_needs.consume(full_drink,"clean_water") and full_drink.amount("clean_water")==2,"drinking refuses atomically if no room for empty bottle")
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
	# Durable objects preserve their exact condition throughout every inventory route.
	var tools_inv:=Inventory.new()
	verify(tools_inv.change({"iron_bar":5,"wood":5,"cloth":8}),"workbench supplies")
	verify(Workbench.craft(tools_inv,"axe") and Workbench.craft(tools_inv,"vest") and Workbench.craft(tools_inv,"bandage"),"three data driven recipes")
	verify(tools_inv.amount("iron_bar")==1 and tools_inv.amount("cloth")==2 and tools_inv.amount("wood")==4,"recipe costs are conserved")
	var axe_index:=tools_inv.best_usable_slot("axe")
	verify(tools_inv.wear(axe_index,100) and tools_inv.best_usable_slot("axe")<0,"broken tool unavailable")
	var durable_gear:=Gear.new()
	verify(not durable_gear.equip(tools_inv,"axe") and durable_gear.equip(tools_inv,"vest"),"broken cannot equip but vest can")
	verify(Workbench.service(tools_inv,axe_index,"repair") and tools_inv.slot(axe_index).condition==40,"repair uses materials and restores condition")
	var box_inv:=Inventory.new()
	verify(tools_inv.transfer_to(box_inv,"axe",1) and box_inv.slot(0).condition==40,"aggregate transfer preserves condition")
	verify(box_inv.move_slot(box_inv,0,3,1) and box_inv.slot(3).condition==40,"moving durable preserves condition")
	box_inv.organize()
	verify(box_inv.slot(0).condition==40 and box_inv.transfer_slot(tools_inv,0,1),"organizing and transferring worn tool")
	axe_index=tools_inv.best_usable_slot("axe")
	verify(tools_inv.slot(axe_index).condition==40 and not Workbench.service(tools_inv,axe_index,"repair"),"insufficient repair is atomic")
	var damaged:=tools_inv.slots_snapshot()
	damaged[axe_index].condition=101
	verify(not tools_inv.restore_slots(damaged) and tools_inv.slot(axe_index).condition==40,"invalid condition rejected")
	verify(Workbench.service(tools_inv,axe_index,"dismantle") and tools_inv.amount("axe")==0 and tools_inv.amount("scrap_iron")==1,"dismantling yields bounded scrap")
	var contact:=Needs.new()
	verify(contact.receive_contact(9,tools_inv,durable_gear)==7 and Wounds.severity(contact.wound_state)==0 and contact.hp==93,"vest reduces contact before bleeding")
	var vest_index:=tools_inv.best_usable_slot("vest")
	verify(tools_inv.slot(vest_index).condition==98,"protection wears")
	tools_inv.wear(vest_index,98)
	durable_gear.sync(tools_inv)
	verify(durable_gear.torso=="" and contact.receive_contact(9,tools_inv,durable_gear)==9 and Wounds.severity(contact.wound_state)==1,"broken vest no longer protects")
	verify(contact.treat(tools_inv,"bandage") and Wounds.severity(contact.wound_state)==0,"crafted bandage treats wound")
	var drop_storage:=RegionalStorage.new()
	var durable_drop_key:=drop_storage.add_drop("vest",1,Vector3.ZERO,0)
	verify(not durable_drop_key.is_empty() and drop_storage.drops[durable_drop_key].condition==0 and RegionalStorage.valid_drops(drop_storage.drops,Layout.HALF),"broken drop record preserves condition")
	# Independent, physical stack slots; aggregate APIs remain atomic.
	var slot_inv:=Inventory.new()
	slot_inv.capacity=4
	verify(slot_inv.change({"apple":8,"wood":4}),"slot inventory receives old aggregate transaction")
	verify(slot_inv.slot(0).id=="apple" and slot_inv.slot(0).qty==8,"individual first stack")
	verify(slot_inv.split(0,3),"split into free space")
	verify(slot_inv.slots_used()==3 and slot_inv.slot(0).qty==5 and slot_inv.slot(2).qty==3,"split preserves exact quantities")
	verify(slot_inv.move_slot(slot_inv,2,0,3) and slot_inv.slot(0).qty==8 and slot_inv.slot(2).is_empty(),"merge exact stack")
	verify(slot_inv.move_slot(slot_inv,0,1,8) and slot_inv.slot(1).id=="apple" and slot_inv.slot(0).id=="wood","same-inventory swap")
	verify(slot_inv.split(1,2) and slot_inv.move_slot(slot_inv,2,3,1),"move partial pile to empty slot")
	var other_inv:=Inventory.new()
	other_inv.capacity=2
	other_inv.change({"apple":7})
	var old_layout:=slot_inv.slots_snapshot()
	verify(not slot_inv.move_slot(other_inv,1,0,6) and slot_inv.slots_snapshot()==old_layout and other_inv.amount("apple")==7,"cross merge overflow atomic")
	verify(slot_inv.move_slot(other_inv,3,0,1) and other_inv.amount("apple")==8,"cross-stack drag merge")
	verify(not slot_inv.move_slot(other_inv,0,0,4),"dissimilar cross inventory blocked")
	verify(slot_inv.move_slot(other_inv,0,1,4) and other_inv.amount("wood")==4,"cross drag to empty slot")
	var restored_slots:=Inventory.new()
	restored_slots.capacity=4
	verify(restored_slots.restore_slots(slot_inv.slots_snapshot()) and restored_slots.slots_snapshot()==slot_inv.slots_snapshot(),"slot restore preserves holes/order and split")
	var bad_slots:=slot_inv.slots_snapshot()
	bad_slots[0]={"id":"apple","qty":99}
	verify(not restored_slots.restore_slots(bad_slots),"oversized slot rejected")
	var prior_counts:=slot_inv.contents
	slot_inv.organize()
	verify(slot_inv.contents==prior_counts and slot_inv.slots_used()==1,"organize conserves and compacts piles")
	var carrying:=Inventory.new()
	var gear:=Gear.new()
	carrying.change({"backpack":1,"axe":1})
	verify(gear.equip(carrying,"backpack") and carrying.capacity==20,"equipped pack expands physical capacity")
	verify(gear.equip(carrying,"axe") and gear.hand=="axe","hand equips owned axe")
	verify(not gear.can_remove(carrying,"backpack",1),"equipped last pack protected")
	verify(carrying.change({"wood":130,"apple":8}),"expanded pack accepts extra capacity")
	verify(not gear.unequip(carrying,"backpack") and carrying.capacity==20 and gear.backpack=="backpack","cannot shrink below occupied slots")
	verify(carrying.change({"wood":-130}) and gear.unequip(carrying,"backpack") and carrying.capacity==12,"safe shrink conserves remaining stock")
	verify(gear.bind(carrying,"axe",0) and carrying.slot(0).id=="axe" and not gear.bind(carrying,"wood",0),"quickbar only binds owned actionable items")
	carrying.change({"axe":-1})
	gear.sync(carrying)
	verify(gear.hand=="" and carrying.slot(0).is_empty(),"removed hand clears, shortcut remains assigned")
	var old_store:=RegionalStorage.new()
	old_store.setup({})
	var reordered:=old_store.register("case",{"wood":3,"apple":2})
	verify(reordered.move_slot(reordered,0,1,3),"swap default storage stacks")
	verify(old_store.changes().has("case") and old_store.slot_changes().has("case"),"layout-only storage change retained")
	var restored_layout:=RegionalStorage.new()
	restored_layout.setup({"containers":old_store.changes(),"container_slots":old_store.slot_changes()})
	verify(restored_layout.register("case",{"wood":3,"apple":2}).slots_snapshot()==reordered.slots_snapshot(),"container slot layout persists even with unchanged totals")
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
	var water_mesh:=terrain.make_water_mesh()
	var water_arrays:=water_mesh.surface_get_arrays(0)
	var water_vertices:PackedVector3Array=water_arrays[Mesh.ARRAY_VERTEX]
	var water_indices:PackedInt32Array=water_arrays[Mesh.ARRAY_INDEX]
	var water_uv:PackedVector2Array=water_arrays[Mesh.ARRAY_TEX_UV]
	var cursor:=0
	var water_exact:=true
	for z in range(Terrain.SIDE-1):
		for x in range(Terrain.SIDE-1):
			var i:=z*Terrain.SIDE+x
			if minf(minf(terrain.heights[i],terrain.heights[i+1]),minf(terrain.heights[i+Terrain.SIDE],terrain.heights[i+Terrain.SIDE+1]))>=Terrain.WATER_Y:
				continue
			for source in [i,i+1,i+Terrain.SIDE,i+1,i+Terrain.SIDE+1,i+Terrain.SIDE]:
				if cursor>=water_indices.size():
					water_exact=false
					break
				var v:=water_indices[cursor]
				var px:float=(source%Terrain.SIDE)*Terrain.STEP-Terrain.EDGE
				var pz:float=floori(float(source)/Terrain.SIDE)*Terrain.STEP-Terrain.EDGE
				if water_vertices[v]!=Vector3(px,0,pz) or not water_uv[v].is_equal_approx(Vector2(Terrain.WATER_Y-terrain.heights[source],terrain.river_influence(Vector2(px,pz)))):
					water_exact=false
				cursor+=1
	verify(water_exact and cursor==water_indices.size(),"compact water mesh preserves all wet triangles and UVs")
	verify(water_vertices.size()<Terrain.SIDE*Terrain.SIDE,"unused dry water vertices removed")
	var dry_tile:=Terrain.new()
	dry_tile.heights.resize(Terrain.SIDE*Terrain.SIDE)
	dry_tile.heights.fill(2.0)
	verify(dry_tile.make_water_mesh().get_surface_count()==0,"dry region creates no water surface")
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
	main.show_settings()
	await settle()
	verify(is_instance_valid(main.settings_page) and not main.menu.visible,"main menu graphics settings accessible")
	main.settings_page.queue_free()
	main.settings_page=null
	main.menu.show()
	main.seed_input.text="invalid"
	main.new_world()
	verify(main.game==null and not main.message.text.is_empty(),"invalid seed rejected in actual menu")
	main.seed_input.text="638412"
	main.new_world()
	await settle(8)
	var world: Node3D = main.game
	world.toggle_pause()
	world.hud.settings_requested.emit()
	verify(world.hud.selected_panel=="settings" and not world.player.active,"graphics settings accessible while game paused")
	Prefs.save(Prefs.preset("very_low"))
	world.hud.graphics_changed.emit()
	verify(not world.stream.sun.shadow_enabled and world.stream.rain.amount==60,"low graphics applied to live world")
	for multi in world.region.shrub_meshes:
		verify(multi.visible_instance_count==roundi(multi.instance_count*0.25),"decorative shrub budget applied")
	Prefs.save(Prefs.preset("medium"))
	world.apply_settings()
	world.toggle_pause()
	verify(world.hud.selected_panel=="pause" and not world.player.active,"back from settings preserves pause")
	world.toggle_pause()
	var touch:=Touch.new()
	world.add_child(touch)
	touch.setup(world.player,world.hud)
	await settle()
	var forward:Vector2=touch.controls[0].get_global_rect().get_center()
	var jump:Vector2=touch.jump_button.get_global_rect().get_center()
	touch.press_finger(1,forward)
	touch.press_finger(2,forward)
	touch.press_finger(3,jump)
	verify(Input.is_action_pressed("move_forward") and Input.is_action_pressed("jump"),"multitouch simultaneous movement and jump")
	touch.release_finger(1)
	verify(Input.is_action_pressed("move_forward"),"same action retained until last finger lifts")
	var yaw:float=world.player.rotation.y
	var look_at:=Vector2(root.get_visible_rect().size.x*0.65,80)
	touch.press_finger(4,look_at)
	var touch_drag:=InputEventScreenDrag.new()
	touch_drag.index=4
	touch_drag.position=look_at
	touch_drag.relative=Vector2(30,0)
	root.push_input(touch_drag)
	verify(not is_equal_approx(world.player.rotation.y,yaw) and Input.is_action_pressed("move_forward"),"native camera drag while another finger moves")
	world.player.rotation.y=yaw
	touch.set_enabled(false)
	verify(not Input.is_action_pressed("move_forward") and not Input.is_action_pressed("jump") and touch.fingers.is_empty(),"modal release clears all touch inputs")
	touch.queue_free()
	await settle()
	verify(world.audio.loops.size()==3 and world.audio.enemy.stream==null,"bounded audio controller with 3 ambience tracks")
	world.audio.set_level("effects",0.0)
	verify(world.audio.levels.effects==0 and world.audio.levels.ambience>0,"separate volume controls")
	world.audio.set_level("effects",0.7)
	var roof_center:Vector3=world.region.house.global_position+Vector3.UP*0.3
	verify(world.stream.sheltered_at(roof_center),"actual house roof casts shelter ray")
	verify(not world.stream.sheltered_at(world.player.position),"initial outdoor player not sheltered")
	var roof_drop:float=Rain.surface_y(world.get_world_3d().direct_space_state,Vector2(roof_center.x+0.8,roof_center.z),20.0)
	verify(roof_drop>roof_center.y+2.0,"rain ray terminates above interior")
	world.stream.update_light(rain_at)
	verify(world.stream.environment.fog_density>0.0028 and world.stream.weather.rain>0.9,"rain and fog applied to actual world")
	world.stream.step_rain(world.player.position,0.1,false)
	verify(world.stream.rain.multimesh.visible_instance_count>0 and world.stream.rain.multimesh.visible_instance_count<=240,"bounded physical rain drops")
	world.stream.update_light(0.0)
	world.stream.step_rain(world.player.position,0.1,false)
	verify(world.stream.rain.multimesh.visible_instance_count==0,"rain stops in clear interval")
	Input.action_press("crouch")
	await settle(3)
	verify(world.player.crouching and world.player.capsule_shape.height<1.2 and world.player.view.position.y<1.2,"live crouch alters collision and camera")
	Input.action_release("crouch")
	await settle(3)
	verify(not world.player.crouching and world.player.capsule_shape.height>1.7,"live stand restores capsule")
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
	verify(is_instance_valid(world.player.axe_visual) and not world.player.axe_visual.visible,"modular survivor has separate equipped axe")
	verify(world.player.model.find_child("Adventurer_Body",true,false)!=null and world.player.model.find_child("Adventurer_Head",true,false)!=null,"approved modular outfit imported")
	for clip in ["Idle","Walk","Run","Punch","SwordSlash","Duck","DuckWalk","Jump"]:
		verify(world.player.animation.has_animation(clip),"survivor clip "+clip)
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
	verify(world.hud.selected_panel=="salvage" and car.progress==0,"normal click opens options without dismantling")
	world.hud.salvage_requested.emit("strip")
	verify(car.progress==0,"no equipped tool blocks removal")
	world.inventory.change({"salvage_wrench":1})
	world.hud.salvage_requested.emit("equip")
	world.hud.salvage_requested.emit("strip")
	await settle()
	verify(car.progress==1 and not car.art.find_child("Wheel_FL",true,false).visible and world.inventory.amount("salvaged_tire")==1,"first donor wheel physically removed")
	verify(Save.validate(world.snapshot(),world.seed_value),"partial donor save validates")
	for i in range(8):
		world.hud.salvage_requested.emit("strip")
		await settle()
	verify(world.inventory.amount("scrap_iron")==6 and not world.region.targets.has("carro_sucata"),"finite vehicle salvage")
	verify(world.region.get_node_or_null("AbandonedOriginCar")==null,"donor mesh removed immediately")
	verify(world.inventory.slot(world.inventory.best_usable_slot("salvage_wrench")).condition==84,"every donor stage wears tool")
	world.equipment.unequip(world.inventory,"salvage_wrench")
	world.sync_equipment()
	var furnace: Node3D=world.region.targets["furnace"]
	await aim(world,"furnace",furnace.global_position+Vector3(0,0.12,2.0))
	verify(world.current_target==furnace,"furnace reachable")
	world.interact()
	verify(world.hud.selected_panel=="industry","unified furnace panel")
	var board:Control=world.hud.industry_board
	var scrap_slot:int=-1
	var fuel_slot:int=-1
	for i in world.inventory.capacity:
		match world.inventory.slot(i).get("id",""):
			"scrap_iron": scrap_slot=i
			"wood": fuel_slot=i
	var scrap:Button=board.find_child("Input_scrap_iron",true,false)
	var fuel:Button=board.find_child("Input_wood",true,false)
	var scrap_drag:Dictionary=board.bag_buttons[scrap_slot].drag_payload()
	verify(scrap._can_drop_data(Vector2.ZERO,scrap_drag) and not fuel._can_drop_data(Vector2.ZERO,scrap_drag),"distinct material and fuel slots")
	var stale:=scrap_drag.duplicate()
	stale.generation=-1
	verify(not scrap._can_drop_data(Vector2.ZERO,stale),"stale drag rejected")
	scrap_drag.qty=4
	scrap._drop_data(Vector2.ZERO,scrap_drag)
	board=world.hud.industry_board
	verify(world.inventory.amount("scrap_iron")==2 and world.region.machines.furnace.input.scrap_iron==4,"physical stack moved into furnace")
	var fuel_drag:Dictionary=board.bag_buttons[fuel_slot].drag_payload()
	fuel_drag.qty=2
	board.find_child("Input_wood",true,false)._drop_data(Vector2.ZERO,fuel_drag)
	verify(world.region.machines.furnace.active=="melt_iron" and world.region.machines.furnace.input.wood==1,"fuel starts first batch")
	world.elapsed+=8.1
	await settle()
	verify(world.region.machines.furnace.output.hot_iron==2 and world.inventory.amount("iron_bar")==0,"output remains in furnace")
	world.hud.industry_action.emit("start",{})
	world.elapsed+=8.1
	await settle()
	verify(world.region.machines.furnace.output.hot_iron==4,"second batch finishes in open panel")
	world.hud.industry_action.emit("transfer",{"dest":"recycler","item":"hot_iron","qty":4})
	world.toggle_pause()
	var recycler:Node3D=world.region.targets["recycler"]
	await aim(world,"recycler",recycler.global_position+Vector3(0,0.12,2.0))
	verify(world.current_target==recycler,"recycler reachable")
	world.interact()
	world.hud.industry_action.emit("start",{})
	world.elapsed+=4.1
	await settle()
	verify(world.region.machines.recycler.output.iron_bar==1 and world.inventory.amount("iron_bar")==0,"finished bar remains in output")
	world.hud.industry_board.find_child("Output_iron_bar",true,false).pressed.emit()
	verify(world.inventory.amount("iron_bar")==1 and world.region.machines.recycler.input.hot_iron==3,"explicit output collection")
	world.toggle_pause()
	verify(world.save_world(false),"save real world")
	var snapshot := Save.read(world.seed_value)
	verify(not snapshot.is_empty(),"read save")
	verify(snapshot.regions["0,0"].collected.has("casa_maca") and snapshot.regions["0,0"].collected.has("carro_sucata"),"persistent pickups")
	verify(int(snapshot.inventory.get("iron_bar",0))==1 and int(snapshot.regions["0,0"].machines.recycler.input.hot_iron)==3,"persistent industrial stock")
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
	verify(world.region.get_node_or_null("AbandonedOriginCar")==null,"dismantled car has no model or collision after reload")
	verify(world.region.door_open,"door state restored")
	verify(int(world.region.machines.recycler.input.hot_iron)==3 and world.inventory.amount("iron_bar")==1,"world round trip")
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
	world.hud.industry_action.emit("start",{})
	world.elapsed+=4.1
	await settle()
	world.hud.industry_board.find_child("Output_iron_bar",true,false).pressed.emit()
	verify(world.inventory.amount("iron_bar")==2,"second bar")
	world.toggle_pause()
	var bench: Node3D=world.region.targets["bench"]
	await aim(world,"bench",bench.global_position+Vector3(0,0.12,1.9))
	verify(world.current_target==bench,"bench reachable")
	world.interact()
	verify(world.hud.selected_panel=="workbench","workbench opens recipe panel")
	world.hud.craft_grid_requested.emit([{"id":"wood","qty":1},{"id":"iron_bar","qty":2},{},{},{},{},{},{},{}],3)
	world.toggle_pause()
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
	Input.action_press("crouch")
	await settle(75)
	verify(world.player.underwater and world.needs.oxygen<100.0,"live diving submerges and drains oxygen")
	Input.action_release("crouch")
	Input.action_press("jump")
	await settle(90)
	Input.action_release("jump")
	verify(not world.player.underwater and world.needs.oxygen>90.0,"jump resurfaces and replenishes breath")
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
	# All samples of representative edge/pad/river sectors must match
	# the canonical point evaluator exactly, including float32 rounding.
	for sector in [Vector2i(1,0),Vector2i(-1,0),Vector2i(-1,-1),Vector2i(0,1),Vector2i(2,-1),Vector2i(4,4)]:
		var expected:=PackedFloat32Array()
		expected.resize(Terrain.SIDE*Terrain.SIDE)
		var base:=Layout.origin(sector)
		for z in range(Terrain.SIDE):
			for x in range(Terrain.SIDE):
				expected[z*Terrain.SIDE+x]=profile.vertex_height(base+Vector2(x*Terrain.STEP-Layout.HALF,z*Terrain.STEP-Layout.HALF))
		verify(profile.build(sector).heights==expected,"optimized height grid exactly matches canonical evaluator "+str(sector))
	for coord in [Vector2i.ZERO,Vector2i(1,0),Vector2i(-1,0),Vector2i(0,-1)]:
		var sector:Node3D=world.stream.regions[coord]
		verify(sector.road_mask().get_data()==sector.road_mask(false).get_data(),"cached road mask pixel identical "+str(coord))
	verify(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc"),"Android texture import configured")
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
	verify(regional.format==12 and regional.regions.has("0,0") and regional.regions.has("1,0"),"regional format retains both changes")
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
	verify(upgraded.format==12 and upgraded.regions["0,0"].collected.has(first_tree_id) and upgraded.regions["0,0"].door_open,"v1 file migrates without losing collected tree or door")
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
	# Same exact-slot drag path used by mouse (and destination-selection flow).
	var bag_empty: int=-1
	var crate_iron: int=-1
	for i in range(world.inventory.capacity):
		if world.inventory.slot(i).is_empty():
			bag_empty=i
			break
	for i in range(crate_inv.capacity):
		if crate_inv.slot(i).get("id","")=="scrap_iron":
			crate_iron=i
			break
	var depot_source: Button=world.hud.inventory_view.buttons.storage[crate_iron]
	var bag_target: Button=world.hud.inventory_view.buttons.bag[bag_empty]
	var drag: Dictionary=depot_source.drag_payload()
	bag_target._drop_data(Vector2.ZERO,drag)
	verify(world.inventory.slot(bag_empty).id=="scrap_iron" and crate_inv.amount("scrap_iron")==0,"cross-inventory UI drag moves precise pile")
	# UI destination tap can move a chosen quantity, here the whole pile back.
	var ui: VBoxContainer=world.hud.inventory_view
	ui.move_pending={"side":"bag","index":bag_empty,"id":"scrap_iron","qty":initial_iron}
	ui.select_slot("storage",crate_iron)
	verify(crate_inv.amount("scrap_iron")==initial_iron and world.inventory.amount("scrap_iron")==carried_iron,"touch destination selection moves pile back")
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
	verify(migrated.format==12 and migrated.regions["1,0"].collected.has("casa_maca") and migrated.regions["1,0"].containers.is_empty(),"v2 migration preserves visited regional state")
	# Backpack pickup at rural site via real ray, equipment and quickbar UI.
	world.player.position=world.stream.ground_at(0,-Layout.SIZE+16)+Vector3.UP*0.15
	world.player.velocity=Vector3.ZERO
	await settle(12)
	var rural_region: Node3D=world.region
	verify(rural_region.targets.has("rural_mochila"),"rural expedition pack pickup generated")
	var pack_node: Node3D=rural_region.targets["rural_mochila"]
	await aim(world,"rural_mochila",pack_node.global_position+Vector3(0,0.04,-1.5))
	verify(world.current_target==pack_node,"pack can be targeted")
	world.interact()
	await settle()
	verify(world.inventory.amount("backpack")==1,"pack recovered as actual item")
	var pack_slot: int=-1
	var axe_slot: int=-1
	var apple_slot: int=-1
	for i in range(world.inventory.capacity):
		var slot: Dictionary=world.inventory.slot(i)
		match str(slot.get("id","")):
			"backpack": pack_slot=i
			"axe": axe_slot=i
			"apple": apple_slot=i
	world.toggle_inventory()
	world.hud.inventory_command.emit("equip",{"side":"bag","index":pack_slot,"id":"backpack"})
	verify(world.inventory.capacity==20 and world.equipment.backpack=="backpack","UI equips expansion pack")
	verify(is_instance_valid(world.player.pack_visual),"worn pack has torso attachment")
	verify(world.hud.inventory_view.buttons.bag.size()==20,"grid reflects expanded capacity")
	world.hud.inventory_command.emit("unequip",{"side":"bag","index":axe_slot,"id":"axe"})
	verify(world.equipment.hand=="" and not world.player.axe_visual.visible,"unequip hides built-in axe")
	world.hud.inventory_command.emit("bind",{"side":"bag","index":axe_slot,"id":"axe","quick":0})
	for i in world.inventory.capacity:
		if world.inventory.slot(i).get("id","")=="apple": apple_slot=i
	world.hud.inventory_command.emit("bind",{"side":"bag","index":apple_slot,"id":"apple","quick":1})
	verify(world.inventory.slot(0).get("id")=="axe" and world.inventory.slot(1).get("id")=="apple","assign quickbar via inventory signal")
	world.toggle_inventory()
	world.use_quick(0)
	verify(world.equipment.hand=="axe" and world.player.axe_visual.visible,"quickbar equips actual hand tool")
	var apples_before: int=world.inventory.amount("apple")
	world.use_quick(1)
	verify(world.inventory.amount("apple")==apples_before,"select food without consuming")
	world.use_held()
	world.use_quick(0)
	verify(world.inventory.amount("apple")==apples_before-1 and world.player.active and world.hud.selected_panel.is_empty(),"quickbar consumes without pausing")
	# UI drag payload and precise target slot; simulate the engine drop callback
	# with the actual rendered slot controls (not just the data model).
	world.toggle_inventory()
	var src_index: int=-1
	var dest_index: int=-1
	for i in range(world.inventory.capacity):
		var slot: Dictionary=world.inventory.slot(i)
		if src_index==-1 and slot.get("id","")=="wood":
			src_index=i
		if slot.is_empty():
			dest_index=i
	var source_cell: Button=world.hud.inventory_view.buttons.bag[src_index]
	var target_cell: Button=world.hud.inventory_view.buttons.bag[dest_index]
	var amount_before: int=world.inventory.amount("wood")
	var payload: Dictionary=source_cell.drag_payload()
	verify(target_cell._can_drop_data(Vector2.ZERO,payload),"UI drag payload accepted by destination")
	target_cell._drop_data(Vector2.ZERO,payload)
	verify(world.inventory.slot(src_index).is_empty() and world.inventory.slot(dest_index).id=="wood" and world.inventory.amount("wood")==amount_before,"drag callback moves exact stack without duplication")
	var stale_cell: Button=world.hud.inventory_view.buttons.bag[src_index]
	verify(not stale_cell._can_drop_data(Vector2.ZERO,payload),"stale view generation rejected")
	world.toggle_inventory()
	verify(world.save_world(false),"save expanded backpack and slot positions")
	var gear_save:=Save.read(world.seed_value)
	verify(gear_save.equipment.backpack=="backpack" and gear_save.inventory_slots.size()==20,"save persists pack and 20 explicit slots")
	var tamper:=gear_save.duplicate(true)
	tamper.inventory_slots[dest_index].qty=999
	verify(not Save.validate(tamper,world.seed_value),"bad slot rejected by save validator")
	var ghost:=gear_save.duplicate(true)
	ghost.equipment.hand="medkit"
	verify(not Save.validate(ghost,world.seed_value),"ghost equipment rejected")
	main.leave_world()
	await settle()
	main.enter_world(638412,gear_save)
	await settle(10)
	world=main.game
	verify(world.inventory.capacity==20 and world.inventory.slot(dest_index).id=="wood" and world.equipment.hand=="axe","reload exact slots and equipment")
	verify(world.inventory.slot(1).get("id")=="apple" and is_instance_valid(world.player.pack_visual),"quickbar and pack art persist after reload")
	var v3:=regional.duplicate(true)
	v3.format=3
	v3.erase("equipment")
	v3.erase("inventory_slots")
	verify(Save.validate(v3,world.seed_value),"v3 counts-only save still valid")
	var v4:=Save.upgrade(v3)
	verify(v4.format==12 and v4.inventory_slots.size()==12 and v4.equipment.hand=="axe","v3 migration preserves axe and capacity")
	var legacy_current:=gear_save.duplicate(true)
	legacy_current.format=5
	for key in ["oxygen","wetness","body_temperature","sleep_debt"]:
		legacy_current.needs.erase(key)
	var migrated_current:Dictionary=Save.upgrade(legacy_current)
	var canonical_current:=Inventory.new()
	canonical_current.capacity=Gear.expected_capacity(gear_save.equipment)
	canonical_current.restore_slots(gear_save.inventory_slots)
	verify(Save.validate(legacy_current,world.seed_value) and migrated_current.format==12 and migrated_current.needs.oxygen==100.0 and migrated_current.inventory_slots==canonical_current.slots_snapshot(),"v5 migration preserves exact durable inventory, adds survival defaults")
	var legacy4:=gear_save.duplicate(true)
	legacy4.format=4
	legacy4.equipment.erase("torso")
	for item in legacy4.inventory_slots:
		if item is Dictionary:
			item.erase("condition")
	verify(Save.validate(legacy4,world.seed_value),"format 4 slots load")
	var legacy5:=Save.upgrade(legacy4)
	verify(legacy5.inventory_slots[dest_index].id=="wood" and legacy5.equipment.backpack=="backpack","format 4 migration preserves exact layout and gear")
	verify(legacy5.inventory_slots[world.inventory.best_usable_slot("axe")].condition==100,"legacy tool gets full condition")
	var threat_region_coord:=Vector2i(0,1)
	world.stream.set_focus(Vector3(0,0,244))
	var threat_region:Node3D=world.stream.regions[threat_region_coord]
	verify(is_instance_valid(threat_region.threat),"first threat instantiated away from origin")
	verify(threat_region.threats.size()>=2,"populated sector contains multiple infected")
	if threat_region.threats.has("zombie_1"):
		var second_zombie:CharacterBody3D=threat_region.threats.zombie_1
		second_zombie.take_hit(8)
		var secondary_state:Dictionary=threat_region.state_snapshot()
		verify(secondary_state.extra_threats.zombie_1.hp==46 and Save.valid_region_state(secondary_state),"second infected persists independently")
		threat_region.remove_threat("zombie_1")
		verify(threat_region.collected.has("zombie_1") and not threat_region.threats.has("zombie_1"),"secondary infected removal is finite")
	if is_instance_valid(threat_region.threat):
		var zombie:CharacterBody3D=threat_region.threat
		verify(zombie.animation!=null and zombie.animation.get_animation_list().size()>=5,"animated zombie asset imported")
		var zpos:=zombie.global_position
		world.region=threat_region
		zombie.rotation.y=0.0
		zombie.memory=0.0
		world.player.position=zpos+Vector3(0,0.05,10)
		await settle(3)
		verify(zombie.memory==0.0 and zombie.investigation==0.0,"quiet player behind enemy not seen")
		# A sprint/noisy action behind the enemy triggers investigation rather than sight.
		world.noise_timer=0.8
		await settle(2)
		verify(zombie.mode in ["investigate","chase"],"audible movement attracts investigation")
		world.noise_timer=0.0
		zombie.rotation.y=0.0
		zombie.memory=0.0
		zombie.investigation=0.0
		world.player.position=zpos+Vector3(0,0.05,-10)
		await settle(3)
		verify(zombie.mode=="chase" and zombie.memory>0,"line of sight begins chase")
		world.player.position=zpos+Vector3(0,0.05,35)
		zombie.memory=0.01
		await settle(3)
		verify(zombie.memory<=0 and zombie.mode!="chase","distant target forgotten")
		world.player.position=zombie.global_position+Vector3(0,0.05,1.2)
		world.needs.hp=100
		world.needs.wound_state={}
		zombie.cooldown=0
		await settle(4)
		verify(world.needs.hp<100 and Wounds.severity(world.needs.wound_state)>0,"actual contact damages and bleeds")
		world.player.position=zombie.global_position+Vector3(0,0.05,2.0)
		await aim(world,"zombie_0",world.player.position)
		world.attack_cooldown=0
		var old_hp:int=zombie.hp
		verify(world.attack_target() and zombie.hp<old_hp,"player attack uses aim and hits")
		var threat_save:Dictionary=world.snapshot()
		verify(Save.validate(threat_save,world.seed_value) and threat_save.regions["0,1"].threat.hp==zombie.hp,"injured enemy state serializes")
		zombie.hp=1
		world.attack_cooldown=0
		await aim(world,"zombie_0",zombie.global_position+Vector3(0,0.05,1.5))
		verify(world.attack_target() and threat_region.collected.has("zombie_0"),"defeated threat is finite")
		verify(not threat_region.state_snapshot().has("threat"),"dead threat is not saved as active")
	# Actual world interaction: surface ray -> filled bottle -> stove -> drink.
	world.inventory=Inventory.new()
	world.equipment=Gear.new()
	world.inventory.change({"empty_bottle":1,"wood":1})
	world.player.position=Vector3(swim_point.x,0.8,swim_point.y)
	world.player.velocity=Vector3.ZERO
	world.player.pitch=-1.35
	world.player.view.rotation.x=-1.35
	await settle(10)
	verify(world.can_fill_water(),"open lake surface reachable by valid ray")
	world.current_target=null
	world.interact()
	verify(world.inventory.amount("raw_water")==1 and world.inventory.amount("empty_bottle")==0,"F fills bottle from actual water surface")
	var origin_region:Node3D=world.stream.regions[Vector2i.ZERO]
	var cooking:Node3D=origin_region.targets["field_kitchen"]
	await aim(world,"field_kitchen",cooking.global_position+Vector3(0,0.08,1.9))
	verify(world.current_target==cooking,"field kitchen interactable by ray")
	world.interact()
	verify(world.kitchen.pending==1 and world.kitchen.remaining>0.0 and world.inventory.amount("raw_water")==0,"F starts treatment at physical kitchen")
	var processing_save:Dictionary=world.snapshot()
	verify(Save.validate(processing_save,world.seed_value) and processing_save.kitchen.pending==1,"in-progress kitchen included in world save")
	world.kitchen.step(12.0)
	await aim(world,"field_kitchen",cooking.global_position+Vector3(0,0.08,1.9))
	world.interact()
	verify(world.kitchen.ready==0 and world.inventory.amount("clean_water")==1,"F collects ready water from kitchen")
	verify(world.needs.consume(world.inventory,"clean_water") and world.inventory.amount("empty_bottle")==1,"consuming refilled water preserves bottle")
	# Construction: real collision space, materials, supports and regional save.
	var v6:=processing_save.duplicate(true)
	v6.format=6
	for sector in v6.regions.values():
		sector.erase("buildings")
	verify(Save.validate(v6,world.seed_value) and Save.upgrade(v6).kitchen==processing_save.kitchen,"v6 migration preserves active kitchen")
	await test_construction(world,origin_region)
	await test_farming(world,world.stream.regions[Vector2i.ZERO])
	await test_wildlife(world,world.stream.regions[Vector2i.ZERO])
	await test_recycling(world,world.stream.regions[Vector2i.ZERO])
	await test_industry(world,world.stream.regions[Vector2i.ZERO])
	test_network_data()
	await test_network_world(world,world.stream.regions[Vector2i.ZERO])
	await test_woodland(world)
	test_vehicle_data()
	await test_vehicle_world(main,world)
	await test_long_survival(main.game)
	main.queue_free()
	await settle(12)
	var test_dir := DirAccess.open(Save.directory)
	if test_dir:
		for file in test_dir.get_files():
			DirAccess.remove_absolute(Save.directory.path_join(file))
		DirAccess.remove_absolute(Save.directory)
	DirAccess.remove_absolute(Audio.prefs_path)
	DirAccess.remove_absolute(Prefs.path)
	print("Afterfall: %d verificações, %d falhas." % [checks,failures])
	call_deferred("quit",1 if failures else 0)

func test_construction(world:Node3D,region:Node3D)->void:
	verify(Building.key(Vector2i.ZERO,"wall",3)==Building.key(Vector2i(1,0),"door",1),"adjacent cells share the same edge socket")
	verify(not Building.valid_records({"invalid":Building.record("roof",Vector2i.ZERO,0,4.0)}),"invalid and unsupported structure record rejected")
	world.inventory=Inventory.new()
	world.equipment=Gear.new()
	verify(world.inventory.change({"wood":75,"iron_bar":6,"cloth":4}),"construction supplies fit inventory")
	world.player.position=region.ground_at(0,0)+Vector3.UP*0.1
	world.player.velocity=Vector3.ZERO
	await settle()
	var cell:=Vector2i(999,999)
	var next:=Vector2i.ZERO
	var candidate:Dictionary={}
	for z in range(-20,20):
		for x in range(-20,20):
			var here:=Vector2i(x,z)
			var trial:=Placement.candidate(region,here,"floor",0)
			if not trial.reason.is_empty():
				continue
			var other:=Placement.candidate(region,here+Vector2i(1,0),"floor",0)
			if other.reason.is_empty() and absf(float(other.row.y)-float(trial.row.y))<0.08:
				cell=here
				next=here+Vector2i(1,0)
				candidate=trial
				break
		if not candidate.is_empty():
			break
	verify(not candidate.is_empty(),"locate two adjacent dry, unobstructed building parcels")
	if candidate.is_empty():
		return
	var floor_id:=Building.key(cell,"floor",0)
	var wood_before:int=world.inventory.amount("wood")
	verify(not region.place_build(candidate.row,Inventory.new()) and region.buildings.is_empty(),"insufficient resources place nothing")
	# Player physically standing in the foundation prevents placement.
	var point:Vector3=region.ground_at(cell.x*Building.CELL,cell.y*Building.CELL)
	world.player.position=region.to_global(point)+Vector3.UP*0.08
	world.player.velocity=Vector3.ZERO
	await settle()
	verify(not Placement.candidate(region,cell,"floor",0).reason.is_empty(),"player collision blocks placement")
	world.player.position=region.to_global(region.ground_at(point.x,point.z+7.0))+Vector3.UP*0.08
	world.player.velocity=Vector3.ZERO
	var delta:Vector3=region.to_global(point)-(world.player.position+Vector3.UP*1.6)
	world.player.rotation.y=atan2(-delta.x,-delta.z)
	world.player.pitch=atan2(delta.y,Vector2(delta.x,delta.z).length())
	world.player.view.rotation.x=world.player.pitch
	await settle()
	world.toggle_build_menu()
	verify(world.hud.selected_panel=="build_catalog","actual build catalog opened")
	world.select_build("floor")
	world.refresh_build_preview()
	verify(is_instance_valid(world.build_preview) and world.build_preview.collision_layer==0,"ghost has no gameplay collision")
	var via_preview:bool=world.build_candidate.get("reason","") == "" and Building.cell_of(world.build_candidate.row)==cell and world.confirm_build()
	verify(via_preview,"confirm foundation through actual preview ray")
	world.cancel_build()
	if not via_preview:
		verify(region.place_build(candidate.row,world.inventory),"fallback direct placement for remaining integration tests")
	await settle()
	if not region.buildings.has(floor_id):
		return
	verify(world.inventory.amount("wood")==wood_before-6,"foundation cost debited exactly")
	verify(not region.place_build(candidate.row,world.inventory),"duplicate floor rejected")
	verify(not Placement.candidate(region,cell,"roof",0).reason.is_empty(),"roof without supports rejected")
	var adjacent:=Placement.candidate(region,next,"floor",0)
	verify(region.place_build(adjacent.row,world.inventory),"adjacent foundation snaps to common height")
	await settle()
	var y:float=region.buildings[floor_id].y
	for spec in [["door",0],["wall",1],["window",2],["roof",0],["chest",0]]:
		var trial:=Placement.candidate(region,cell,spec[0],spec[1])
		verify(trial.reason.is_empty() and region.place_build(trial.row,world.inventory),"place "+str(spec[0])+" ("+str(trial.reason)+")")
		await settle()
	var roof_id:=Building.key(cell,"roof",0)
	var door_id:=Building.key(cell,"door",0)
	var chest_id:=Building.key(cell,"chest",0)
	if not region.buildings.has(roof_id) or not region.buildings.has(door_id) or not region.buildings.has(chest_id):
		return
	verify(not region.can_remove_build(floor_id),"occupied foundation cannot be dismantled")
	verify(world.stream.sheltered_at(region.to_global(Vector3(point.x,y+0.1,point.z))),"constructed roof blocks precipitation in real physics")
	var door:StaticBody3D=region.build_nodes[door_id]
	verify(door.can_toggle(),"unobstructed entrance can open")
	world.current_target=door
	world.interact()
	await settle()
	verify(region.buildings[door_id].open and absf(door.leaf_shape.rotation.y)>1.5,"F opens door and moves real collision")
	# Fence, gate and ramp are actual selectable structures, not extra catalog entries only.
	for spec in [["fence",0],["gate",2]]:
		var border:=Placement.candidate(region,next,spec[0],spec[1])
		verify(border.reason.is_empty() and region.place_build(border.row,world.inventory),"place "+str(spec[0])+" ("+str(border.reason)+")")
		await settle()
	var gate_id:=Building.key(next,"gate",2)
	if region.buildings.has(gate_id):
		var gate:StaticBody3D=region.build_nodes[gate_id]
		verify(gate.can_toggle(),"unobstructed gate swings")
		gate.set_open(true)
		await settle()
		verify(gate.row.open and gate.leaf_shape.rotation.y < -1.5,"gate moves collider")
		gate.set_open(false)
		await settle()
	# The open east side offers an optional access ramp.
	var ramp:=Placement.candidate(region,next,"ramp",3)
	verify(ramp.reason.is_empty() and region.place_build(ramp.row,world.inventory),"place access ramp ("+str(ramp.reason)+")")
	await settle()
	var chest_inv:RefCounted=region.storage.inventories[chest_id]
	verify(chest_inv.change({"clean_water":1}) and not region.can_remove_build(chest_id),"filled chest cannot be destroyed or moved")
	var bed:=Placement.candidate(region,next,"bed",0)
	verify(bed.reason.is_empty() and region.place_build(bed.row,world.inventory),"place usable bed with model")
	await settle()
	var bed_id:=Building.key(next,"bed",0)
	if region.buildings.has(bed_id):
		verify(region.move_build(bed_id,Building.record("bed",next,1,y)),"empty furniture rotates without new cost")
		await settle()
		verify(region.buildings[bed_id].turn==1,"moved furniture retains rotation")
		var before:int=world.inventory.amount("wood")
		verify(region.demolish_build(bed_id,world.inventory) and world.inventory.amount("wood")==before+2,"dismantling refunds half materials")
		await settle()
		var bench:=Placement.candidate(region,next,"bench",0)
		verify(bench.reason.is_empty() and region.place_build(bench.row,world.inventory),"place usable workbench")
		await settle()
	verify(region.damage_build(roof_id,55) and region.buildings[roof_id].hp==65,"structure damage reduces integrity")
	var wood:int=world.inventory.amount("wood")
	verify(region.repair_build(roof_id,world.inventory) and region.buildings[roof_id].hp==105 and world.inventory.amount("wood")==wood-1,"repair costs wood and restores integrity")
	var built:Dictionary=world.snapshot()
	verify(Save.validate(built,world.seed_value) and Building.valid_records(built.regions["0,0"].buildings),"construction save validates")
	var malformed:=built.duplicate(true)
	malformed.regions["0,0"].buildings.erase(floor_id)
	verify(not Save.validate(malformed,world.seed_value),"save cannot contain unsupported buildings")
	world.stream.unload_region(Vector2i.ZERO)
	world.stream.load_region(Vector2i.ZERO)
	await settle()
	var loaded:Node3D=world.stream.regions[Vector2i.ZERO]
	verify(loaded.buildings==built.regions["0,0"].buildings,"all structure records survive regional reload")
	verify(loaded.storage.inventories[chest_id].amount("clean_water")==1,"constructed chest contents survive reload")
	verify(loaded.build_nodes[door_id].row.open and loaded.buildings[roof_id].hp==105,"door state and damage restored")
	verify(Save.write(world.seed_value,built),"construction saves to disk")
	var readback:Dictionary=Save.read(world.seed_value)
	verify(not readback.is_empty() and readback.regions["0,0"].buildings.keys().size()==built.regions["0,0"].buildings.size(),"construction round-trips through JSON save")

func test_farming(world:Node3D,region:Node3D)->void:
	var old:Dictionary=world.snapshot()
	old.format=7
	for sector in old.regions.values():
		for field in ["plots","fish_cells","regrowth"]:
			sector.erase(field)
	verify(Save.validate(old,world.seed_value) and Save.upgrade(old).format==12,"v7 migration preserves built world")
	var inv:=Inventory.new()
	verify(inv.change({"seed_greens":2,"seed_carrot":1,"seed_tomato":1,"seed_apple":1,"raw_water":2,"compost":1}),"farm test supplies")
	var row:=Farm.make(Vector2i.ZERO,0.3,0.0,0.72)
	verify(Farm.plant(row,"greens",inv) and inv.amount("seed_greens")==1,"planting consumes one seed")
	verify(not Farm.plant(row,"carrot",inv),"occupied plot rejects planting")
	verify(Farm.water(row,inv) and inv.amount("raw_water")==1 and inv.amount("empty_bottle")==1,"watering returns bottle")
	verify(Farm.compost(row,inv) and row.fertility==1.0,"compost restores soil")
	Farm.advance(row,world.seed_value,120.0)
	verify(row.progress>0.0 and row.progress<1.0,"growth uses virtual clock")
	var copy:=row.duplicate(true)
	Farm.advance(row,world.seed_value,600.0)
	Farm.advance(copy,world.seed_value,300.0)
	Farm.advance(copy,world.seed_value,600.0)
	verify(row==copy,"unloaded catchup equals incremental growth")
	row.progress=1.0
	var full:=Inventory.new()
	full.capacity=1
	full.change({"wood":10})
	verify(not Farm.harvest(row,full) and row.kind=="greens","full inventory preserves mature crop")
	verify(Farm.harvest(row,inv) and inv.amount("lettuce")==3 and inv.amount("seed_greens")==3 and row.kind=="","harvest yields food and seeds, leaves plot")
	verify(Farm.plant(row,"apple",inv),"tree seeds can be planted")
	row.progress=0.999
	row.moisture=1.0
	Farm.advance(row,world.seed_value,630.0)
	verify(row.tree and Farm.harvest(row,inv) and row.kind=="apple" and row.progress==0.4,"mature apple tree survives fruit harvest")
	var stock:Dictionary={}
	verify(Fish.catch_fish(stock,"0,0",0.0,inv) and Fish.catch_fish(stock,"0,0",1.0,inv) and Fish.catch_fish(stock,"0,0",2.0,inv),"finite fish caught from water cell")
	verify(not Fish.catch_fish(stock,"0,0",3.0,inv) and Fish.available(stock,"0,0",720.0),"depleted water cell recovers after a day")
	verify(not Fish.catch_fish(stock,"1,0",4.0,full) and not stock.has("1,0"),"full bag cannot deplete fish stock")
	var kitchen:=Kitchen.new()
	inv.change({"wood":1})
	verify(kitchen.start_fish(inv) and kitchen.fish_pending==1,"fish cooking begins with fuel")
	kitchen.step(12.0)
	verify(kitchen.fish_ready==1 and not kitchen.collect_fish(full) and kitchen.fish_ready==1,"finished fish persists if bag full")
	verify(kitchen.collect_fish(inv) and inv.amount("cooked_fish")==1,"collect cooked food")
	var restored:=Kitchen.new()
	verify(restored.restore(kitchen.snapshot()),"new kitchen data restores")

	# Actual world preparation, crop interaction, ray and regional save.
	world.inventory=Inventory.new()
	world.equipment=Gear.new()
	verify(world.inventory.change({"hoe":1,"seed_carrot":2,"raw_water":1,"rod":1,"wood":2}),"world farm equipment")
	world.equipment.equip(world.inventory,"hoe")
	world.sync_equipment()
	world.player.position=region.ground_at(0,0)+Vector3.UP*0.2
	world.player.velocity=Vector3.ZERO
	await settle()
	var cell:=Vector2i(999,999)
	for z in range(-25,25):
		for x in range(-25,25):
			var candidate:=Vector2i(x,z)
			if region.soil_candidate(candidate).reason.is_empty():
				var at:Vector3=region.ground_at(x*Farm.CELL,z*Farm.CELL)
				var bank:Vector3=region.ground_at(at.x,at.z+2.6)
				if absf(at.y-bank.y)<0.25:
					cell=candidate
					break
		if cell.x!=999:
			break
	verify(cell.x!=999,"found dry real-world soil")
	if cell.x==999:
		return
	var point:Vector3=region.ground_at(cell.x*Farm.CELL,cell.y*Farm.CELL)
	var foot:Vector3=region.ground_at(point.x,point.z+2.6)
	world.player.position=foot+Vector3.UP*0.08
	world.player.velocity=Vector3.ZERO
	var delta:Vector3=point-(world.player.position+Vector3.UP*1.6)
	world.player.rotation.y=atan2(-delta.x,-delta.z)
	world.player.pitch=atan2(delta.y,Vector2(delta.x,delta.z).length())
	world.player.view.rotation.x=world.player.pitch
	await settle()
	verify(world.prepare_soil(),"prepare real soil with equipped hoe and surface ray")
	var plot_id:=Farm.id(cell)
	if not region.plots.has(plot_id):
		return
	verify(world.inventory.slot(world.inventory.best_usable_slot("hoe")).condition==96,"hoe wears during cultivation")
	await aim(world,plot_id,foot+Vector3.UP*0.08)
	verify(world.current_target==region.plot_nodes[plot_id],"plot selectable by actual interaction ray")
	world.interact()
	verify(world.hud.selected_panel=="farm","cultivation panel opens")
	world.hud.farm_action.emit("plant:carrot")
	verify(region.plots[plot_id].kind=="carrot" and world.inventory.amount("seed_carrot")==1,"UI callback plants")
	world.hud.farm_action.emit("water")
	verify(world.inventory.amount("empty_bottle")==1,"irrigation through UI returns bottle")
	world.toggle_pause()
	region.plots[plot_id].progress=1.0
	region.plot_nodes[plot_id].refresh()
	await aim(world,plot_id,foot+Vector3.UP*0.08)
	world.interact()
	world.hud.farm_action.emit("harvest")
	verify(world.inventory.amount("carrot")==3 and region.plots[plot_id].kind=="","UI harvest produces real food")
	world.toggle_pause()
	var snapshot:Dictionary=world.snapshot()
	verify(Save.validate(snapshot,world.seed_value) and snapshot.regions["0,0"].plots.has(plot_id),"farm included in validated save")
	var corrupt:=snapshot.duplicate(true)
	corrupt.regions["0,0"].plots[plot_id].moisture=-1
	verify(not Save.validate(corrupt,world.seed_value),"malformed crop rejected")
	world.stream.unload_region(Vector2i.ZERO)
	world.stream.load_region(Vector2i.ZERO)
	await settle()
	var loaded:Node3D=world.stream.regions[Vector2i.ZERO]
	verify(loaded.plots.has(plot_id) and loaded.plots[plot_id]==snapshot.regions["0,0"].plots[plot_id],"cultivation survives unload and reload")

func test_wildlife(world:Node3D,region:Node3D)->void:
	# Actual fishing on a shore found using the real terrain profile.
	world.inventory=Inventory.new()
	world.equipment=Gear.new()
	verify(world.inventory.change({"rod":1,"axe":1,"wood":2}),"wildlife tools available")
	world.equipment.equip(world.inventory,"rod")
	world.sync_equipment()
	var bank:=Vector3.INF
	var water:=Vector3.INF
	for z in range(-100,101,2):
		for x in range(-100,101,2):
			var at:Vector3=region.ground_at(x,z)
			if at.y<Terrain.WATER_Y+0.025 or at.y>Terrain.WATER_Y+1.6 or region.road_near(Vector2(x,z),4.0):
				continue
			for dir in [Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1)]:
				for distance in [4.0,5.0,6.0,7.0,8.0]:
					var p:Vector2=Vector2(x,z)+dir*distance
					if world.stream.profile.water_depth(p.x,p.y)>0.43:
						bank=at
						water=Vector3(p.x,Terrain.WATER_Y,p.y)
						break
				if water.is_finite():
					break
			if water.is_finite():
				break
		if water.is_finite():
			break
	verify(bank.is_finite(),"locate dry bank and open water")
	if bank.is_finite():
		world.player.position=bank+Vector3.UP*0.08
		world.player.velocity=Vector3.ZERO
		var delta:Vector3=water-(world.player.position+Vector3.UP*1.6)
		world.player.rotation.y=atan2(-delta.x,-delta.z)
		world.player.pitch=atan2(delta.y,Vector2(delta.x,delta.z).length())
		world.player.view.rotation.x=world.player.pitch
		await settle()
		verify(world.fish_point().is_finite(),"physical fishing ray intersects open water")
		verify(world.start_fishing() and world.fish_at.is_finite() and is_instance_valid(world.fish_marker),"cast from real shoreline creates bobber")
		verify(not world.finish_fishing(),"catch unavailable before bite")
		world.step_fishing(8.0)
		verify(world.finish_fishing() and world.inventory.amount("raw_fish")==1,"catch transfers fish, wears rod and consumes stock")
		verify(world.inventory.slot(world.inventory.best_usable_slot("rod")).condition==96,"fishing wears rod")
		verify(region.fish_cells.size()==1,"fishing stock pressure saved in region")
	# Hunting and meat. Actor stays when inventory cannot take output.
	verify(is_instance_valid(region.deer),"deer spawns in origin")
	if is_instance_valid(region.deer):
		var deer:CharacterBody3D=region.deer
		verify(deer.animation!=null and deer.animation.get_animation_list().size()>=5,"five animated deer clips imported")
		world.equipment.equip(world.inventory,"axe")
		world.sync_equipment()
		await aim(world,"deer_0",deer.global_position+Vector3(0,0.04,1.8))
		world.attack_cooldown=0
		verify(world.attack_target() and deer.hp==0,"actual aimed axe hunt produces carcass")
		var saved:Dictionary=world.snapshot()
		verify(Save.validate(saved,world.seed_value) and saved.regions["0,0"].animal.hp==0,"carcass state valid in save")
		var full:=Inventory.new()
		full.capacity=1
		full.change({"wood":10})
		verify(not region.harvest_deer(full,world.elapsed) and is_instance_valid(region.deer),"full bag cannot remove carcass")
		verify(region.harvest_deer(world.inventory,world.elapsed) and world.inventory.amount("raw_meat")==2 and region.animal_wait>world.elapsed,"meat recovered and reproduction cooldown starts")
		var stove:=Kitchen.new()
		verify(stove.start_meat(world.inventory),"meat cooks in field kitchen")
		stove.step(12.0)
		verify(stove.collect_meat(world.inventory) and world.inventory.amount("cooked_meat")==1,"cooked meat supplied")
	# Real natural tree reproduction after harvesting; nearby soil fertility drops.
	var tree_id:=""
	for id in region.targets:
		if id.begins_with("tree_"):
			tree_id=id
			break
	verify(tree_id!="","tree for regeneration available")
	if tree_id!="":
		var tree_pos:Vector3=region.targets[tree_id].position
		var cell:=Farm.cell_at(tree_pos)
		var before:float=region.soil_fertility(cell)
		region.note_tree_cut(tree_id,world.elapsed)
		region.mark_collected(tree_id)
		await settle()
		verify(region.regrowth.has(tree_id) and region.soil_fertility(cell)<before,"deforestation lowers local soil fertility")
		var snapshot:Dictionary=world.snapshot()
		verify(Save.validate(snapshot,world.seed_value),"deforestation and fish pressure serialize")
		world.player.position=region.ground_at(0,9)+Vector3.UP*0.15
		world.player.velocity=Vector3.ZERO
		await settle()
		world.elapsed=maxf(world.elapsed,float(region.regrowth[tree_id].ready)+1.0)
		world.stream.step_ecology(world.elapsed)
		await settle()
		verify(region.targets.has(tree_id) and not region.collected.has(tree_id) and not region.regrowth.has(tree_id),"natural tree regenerates after virtual days")
		verify(region.soil_fertility(cell)>=before,"regeneration recovers local fertility")
		verify(is_instance_valid(region.deer),"deer population returns after game-clock cooldown")
		verify(region.fish_cells.is_empty(),"fish pressure expires after game-clock cooldown")
		verify(Save.validate(world.snapshot(),world.seed_value),"recovered environment save consistent")

func test_recycling(world:Node3D,region:Node3D)->void:
	# Recycle exact worn units, not the best or last slot of the same ID.
	var parts:=Inventory.new()
	verify(parts.add_record("used_vehicle_engine",1,4327) and parts.add_record("used_vehicle_engine",1,8612),"two differently worn motors in bag")
	var before:Array=parts.slots_snapshot()
	verify(Workbench.service(parts,0,"dismantle",false) and parts.slots_snapshot()==before,"recycling preview does not consume")
	verify(Workbench.service(parts,0,"dismantle") and parts.amount("used_vehicle_engine")==1 and parts.slot(1).condition==8612,"recycle exact recovered motor")
	verify(parts.amount("scrap_steel")==2 and parts.amount("scrap_copper")==1 and parts.amount("mechanical_parts")==1,"motor recovered material yield")
	var limited:=Inventory.new()
	limited.capacity=1
	limited.add_record("used_vehicle_battery",1,1200)
	verify(not Workbench.service(limited,0,"dismantle") and limited.slot(0).condition==1200,"full inventory preserves recovered unit")
	for item in ["used_vehicle_battery","used_vehicle_tank","used_vehicle_radiator","used_vehicle_tire"]:
		var single:=Inventory.new()
		single.add_record(item,1,0)
		verify(Workbench.service(single,0,"dismantle") and single.amount(item)==0,"broken part recyclable "+item)
	# Fabricate a tire, install it, strip it and process it. No material gain.
	var bag:=Inventory.new()
	bag.change({"rubber":2,"steel_bar":1})
	var assembler:=Machine.make("assembler")
	Machine.select(assembler,"vehicle_tire")
	verify(Machine.deposit(assembler,bag,"rubber",2) and Machine.deposit(assembler,bag,"steel_bar",1),"tire manufacturing inputs")
	verify(Machine.start(assembler,0.0) and Machine.step(assembler,12.0) and Machine.withdraw(assembler,bag,"output","vehicle_tire",1),"manufactured new tire")
	var car:=VehicleData.create("sedan_0",Vector3.ZERO)
	car.components.tire_fl=0.0
	verify(VehicleData.service(car,Inventory.new(),bag,"replace","tire_fl") and VehicleData.service(car,Inventory.new(),bag,"strip","tire_fl"),"install and strip new tire")
	var processor:=Machine.make("processor")
	Machine.select(processor,"tire")
	verify(Machine.deposit(processor,bag,"salvaged_tire",1) and Machine.start(processor,0.0) and Machine.step(processor,6.0),"process installed tire")
	verify(processor.output=={"rubber":1,"scrap_steel":1},"tire loop strictly loses rubber and cannot create steel")
	# Real modeled refrigerator, storage-independent, persists after collection.
	world.inventory=Inventory.new()
	world.equipment=Gear.new()
	var fridge:Node3D=region.targets["casa_geladeira"]
	var stand:Vector3=region.house.global_position+Vector3(-2.85,0.23,-1.1)
	await aim(world,"casa_geladeira",stand)
	verify(world.current_target==fridge,"fridge has actual ray target")
	world.inventory.change({"apple":88,"salvage_wrench":1})
	world.equipment.equip(world.inventory,"salvage_wrench")
	world.interact()
	world.hud.salvage_requested.emit("strip")
	verify(region.targets.has("casa_geladeira") and not region.collected.has("casa_geladeira"),"full bag prevents removing fridge")
	world.inventory=Inventory.new()
	world.inventory.change({"salvage_wrench":1})
	world.hud.salvage_requested.emit("strip")
	await settle()
	verify(fridge.progress==1 and not fridge.art.find_child("doorFreezer",true,false).visible and region.targets.has("casa_geladeira"),"first fridge stage physically removes only freezer door")
	var partial:Dictionary=world.snapshot()
	verify(Save.validate(partial,world.seed_value) and partial.regions["0,0"].collected.has("casa_geladeira:salvage_0"),"partial prop stage saved")
	var forged:=partial.duplicate(true)
	forged.regions["0,0"].collected.erase("casa_geladeira:salvage_0")
	forged.regions["0,0"].collected.append("casa_geladeira:salvage_1")
	verify(not Save.validate(forged,world.seed_value),"out-of-order prop markers rejected")
	world.hud.salvage_requested.emit("strip")
	await settle()
	verify(fridge.progress==2 and not fridge.art.find_child("doorFridge",true,false).visible,"second fridge stage removes main door")
	world.hud.salvage_requested.emit("strip")
	await settle()
	verify(world.inventory.amount("scrap_iron")==2,"progressive fridge doors yield finite iron")
	verify(not region.targets.has("casa_geladeira") and region.collected.has("casa_geladeira") and not is_instance_valid(fridge),"fridge geometry and collision removed")
	verify(world.inventory.amount("salvaged_appliance")==1,"fridge yields recoverable appliance")
	var saved:Dictionary=world.snapshot()
	verify(Save.validate(saved,world.seed_value) and saved.regions["0,0"].collected.has("casa_geladeira"),"collected furniture persisted")
	# Actual HUD exact-slot dismantling while at bench.
	var bench:Node3D=region.targets["bench"]
	world.inventory.add_record("used_vehicle_battery",1,2950)
	await aim(world,"bench",bench.global_position+Vector3(0,0.12,1.5))
	world.interact()
	verify(world.hud.selected_panel=="workbench","real bench opens with recovered component")
	var index:int=world.inventory.best_usable_slot("used_vehicle_battery")
	world.hud.workbench_requested.emit("dismantle","used_vehicle_battery",index)
	verify(world.inventory.amount("used_vehicle_battery")==0 and world.inventory.amount("scrap_copper")==1,"HUD dismantles battery into material")
	world.toggle_pause()

func test_industry(world:Node3D,region:Node3D)->void:
	# Legacy stock moves into the unified furnace, preserving output reservation.
	var saved_row:Dictionary=region.machines.furnace
	var legacy_row:=Machine.make("furnace")
	region.machines.furnace=legacy_row
	legacy_row.input={"scrap_iron":2,"wood":1}
	legacy_row.output={"hot_iron":37}
	verify(Machine.start(legacy_row,world.elapsed),"legacy migration reserves batch output")
	world.foundry.liquid=3
	world.migrate_legacy_foundry()
	verify(world.foundry.liquid==2 and legacy_row.output.hot_iron==38,"migration preserves active reservation")
	legacy_row.output.clear()
	world.migrate_legacy_foundry()
	verify(world.foundry.liquid==0 and legacy_row.output.hot_iron==2,"remaining old stock migrates without duplication")
	region.machines.furnace=saved_row
	# Every recipe is executable and all intermediate IDs are known.
	for id in Industry.RECIPES:
		var recipe:Dictionary=Industry.RECIPES[id]
		var row:=Machine.make(recipe.kind)
		verify(Machine.select(row,id),"select industry recipe "+id)
		for item in recipe["in"]:
			verify((Catalog.has(item) or Industry.THERMAL.has(item)) and Industry.accepts(recipe.kind,item),"valid recipe input "+item)
		for item in recipe.out:
			verify((Catalog.has(item) or Industry.THERMAL.has(item)) and Industry.produces(recipe.kind,item),"valid recipe output "+item)
		verify(Machine.push(row.input,recipe["in"]) and Machine.start(row,100.0),"start batch "+id)
		verify(Machine.valid(row,recipe.kind,100.0) and not Machine.step(row,100.0),"active batch valid "+id)
		verify(Machine.step(row,100.0+float(recipe.time)) and row.output==recipe.out and row.input.is_empty(),"finish batch exactly "+id)
	for item in Industry.THERMAL:
		verify(not Catalog.has(item) and Industry.produces("furnace",item) and Industry.accepts("recycler",item),"thermal machine-only "+item)
	var furnace:=Machine.make("furnace")
	var recycler:=Machine.make("recycler")
	var bag:=Inventory.new()
	bag.change({"scrap_iron":4,"wood":2})
	verify(Machine.deposit(furnace,bag,"scrap_iron",2) and Machine.deposit(furnace,bag,"wood",1),"deposit materials")
	verify(Machine.start(furnace,0.0) and Machine.cancel(furnace) and furnace.input=={"scrap_iron":2,"wood":1},"cancel refunds inputs")
	verify(Machine.start(furnace,0.0) and Machine.step(furnace,8.0),"melt scrap")
	verify(not Machine.withdraw(furnace,bag,"output","hot_iron",1),"no thermal in player inventory")
	verify(not Machine.transfer(furnace,furnace,"hot_iron",1) and not Machine.transfer(furnace,Machine.make("mixer"),"hot_iron",1),"reject invalid transfer")
	verify(Machine.transfer(furnace,recycler,"hot_iron",2) and Machine.start(recycler,8.0) and Machine.step(recycler,12.0),"furnace to recycler chain")
	var full:=Inventory.new()
	full.capacity=1
	full.change({"wood":10})
	verify(not Machine.withdraw(recycler,full,"output","iron_bar",1) and recycler.output.iron_bar==1,"full bag preserves industry output")
	verify(Machine.withdraw(recycler,bag,"output","iron_bar",1) and bag.amount("iron_bar")==1,"withdraw molded bar")
	furnace.input={"scrap_iron":2,"wood":1}
	furnace.output={"hot_iron":40}
	verify(not Machine.start(furnace,12.0) and furnace.input.scrap_iron==2,"full output blocks start without loss")
	furnace.output={}
	verify(Machine.start(furnace,12.0) and Machine.push(furnace.input,{"wood":40}) and not Machine.cancel(furnace),"full input prevents unsafe cancel")
	verify(not Machine.valid({"kind":"furnace","input":{"apple":1},"output":{},"active":"","selected":"melt_iron","finish":0},"furnace",0),"invalid material rejected")
	# Fixed pair uses real HUD and target rays; old F remains compatible.
	world.inventory=Inventory.new()
	world.equipment=Gear.new()
	verify(world.inventory.change({"scrap_copper":2,"wood":1}),"copper batch materials")
	var fixed:Node3D=region.targets["furnace"]
	await aim(world,"furnace",fixed.global_position+Vector3(0,0.12,2.0))
	world.manage_structure()
	verify(world.hud.selected_panel=="industry" and not world.player.active,"fixed furnace H opens industry panel")
	world.hud.industry_action.emit("select",{"recipe":"melt_copper"})
	world.hud.industry_action.emit("deposit",{"item":"scrap_copper","qty":2})
	world.hud.industry_action.emit("deposit",{"item":"wood","qty":1})
	world.hud.industry_action.emit("start",{})
	verify(region.machines.furnace.active=="melt_copper","HUD starts advanced furnace")
	region.refresh_machine_visuals(world.elapsed,fixed.global_position,world.foundry)
	verify(region.machine_visuals.furnace.current_state=="active" and region.machine_visuals.furnace.active_id=="scrap_copper","fixed furnace shows active batch")
	world.toggle_pause()
	world.elapsed+=9.0
	world.stream.step_ecology(world.elapsed)
	await aim(world,"furnace",fixed.global_position+Vector3(0,0.12,2.0))
	world.manage_structure()
	region.refresh_machine_visuals(world.elapsed,fixed.global_position,world.foundry)
	verify(region.machine_visuals.furnace.current_state=="ready" and region.machine_visuals.furnace.last_output.get("hot_copper",0)==2,"fixed furnace shows thermal output")
	world.hud.industry_action.emit("transfer",{"dest":"recycler","item":"hot_copper","qty":2})
	world.toggle_pause()
	var fixed_recycler:Node3D=region.targets["recycler"]
	await aim(world,"recycler",fixed_recycler.global_position+Vector3(0,0.12,2.0))
	world.manage_structure()
	world.hud.industry_action.emit("select",{"recipe":"copper_wire"})
	world.hud.industry_action.emit("start",{})
	verify(region.machines.recycler.active=="copper_wire","HUD direct thermal transfer and molding")
	world.toggle_pause()
	world.elapsed+=5.0
	world.stream.step_ecology(world.elapsed)
	await aim(world,"recycler",fixed_recycler.global_position+Vector3(0,0.12,2.0))
	world.manage_structure()
	world.hud.industry_action.emit("withdraw",{"buffer":"output","item":"copper_wire","qty":2})
	verify(world.inventory.amount("copper_wire")==2,"HUD collects produced copper wire")
	world.toggle_pause()
	# Physical placement, individual machine buffers and save persistence.
	var supplies:=Inventory.new()
	supplies.capacity=24
	verify(supplies.change({"wood":70,"iron_bar":25,"gear":2,"electronic_parts":1}),"building materials available")
	var ids:Dictionary={}
	for kind in Industry.KINDS:
		var placed:=false
		for z in range(-24,24):
			for x in range(-24,24):
				var cell:=Vector2i(x,z)
				var floor_trial:=Placement.candidate(region,cell,"floor",0)
				if not floor_trial.reason.is_empty():
					continue
				if not region.place_build(floor_trial.row,supplies):
					continue
				await settle()
				var trial:=Placement.candidate(region,cell,kind,0)
				if not trial.reason.is_empty():
					continue
				if region.place_build(trial.row,supplies):
					var id:=Building.key(cell,kind,0)
					ids[kind]=id
					placed=true
					verify(region.machines.has(id) and region.targets[id].get_meta("action")=="industry","built "+kind+" registers machine target")
					verify(region.machine_visuals.has(id) and region.machine_visuals[id].get_parent()==region.targets[id],"built "+kind+" has independent visual")
					await settle()
					break
			if placed:
				break
		verify(placed,"physical construction "+kind)
	if ids.has("processor"):
		var id:String=ids.processor
		var row:Dictionary=region.machines[id]
		verify(Machine.push(row.input,{"salvaged_appliance":1}) and Machine.start(row,world.elapsed),"constructed processor processes appliance")
		verify(not region.can_remove_build(id),"active device protected from demolition")
		var snapshot:Dictionary=world.snapshot()
		verify(Save.validate(snapshot,world.seed_value) and Save.write(world.seed_value,snapshot),"industry saves in-progress lot")
		var restored:=Save.read(world.seed_value)
		verify(restored.regions["0,0"].machines[id].active=="appliance","active process roundtrips JSON")
		var invalid:=snapshot.duplicate(true)
		invalid.regions["0,0"].machines["orphan"]=Machine.make("processor")
		verify(not Save.validate(invalid,world.seed_value),"orphan machine rejected")
		world.stream.unload_region(Vector2i.ZERO)
		world.stream.load_region(Vector2i.ZERO)
		world.region=world.stream.regions[Vector2i.ZERO]
		region=world.region
		await settle()
		verify(region.machines[id].active=="appliance","machine persists across streaming")
		region.refresh_machine_visuals(world.elapsed,region.targets[id].global_position)
		verify(region.machine_visuals[id].current_state=="active","streamed machine restores animation")
		world.elapsed+=10.0
		world.stream.step_ecology(world.elapsed)
		verify(region.machines[id].output.get("scrap_copper",0)==2 and not region.can_remove_build(id),"unloaded/resumed production completes and stored output protected")
		region.refresh_machine_visuals(world.elapsed,region.targets[id].global_position)
		verify(region.machine_visuals[id].current_state=="ready" and region.machine_visuals[id].last_output.get("scrap_copper",0)==2,"streamed machine shows completed stock")
	var old:Dictionary=world.snapshot()
	old.format=8
	for state in old.regions.values():
		state.erase("machines")
		for id in state.buildings.keys():
			if state.buildings[id].kind in Industry.KINDS:
				state.buildings.erase(id)
	verify(Save.validate(old,world.seed_value) and Save.upgrade(old).format==12,"format 8 migration")

func test_network_data()->void:
	var state:=Network.initial()
	state.tick=0
	var machines:Dictionary={"furnace":Machine.make("furnace"),"recycler":Machine.make("recycler")}
	var storage:Dictionary={"raw":Inventory.new(),"done":Inventory.new()}
	storage.raw.change({"scrap_iron":4,"wood":2})
	var positions:Dictionary={"raw":Vector3(-8,0,0),"furnace":Vector3.ZERO,"recycler":Vector3(8,0,0),"done":Vector3(16,0,0)}
	var devices:Dictionary=state.devices
	var placements:Dictionary={"in":["belt",Vector3(-4,0,0)],"hot":["thermal_pipe",Vector3(4,0,0)],"out":["belt",Vector3(12,0,0)],"solar":["solar",Vector3(0,0,8)],"battery":["battery",Vector3(4,0,8)],"wind":["wind",Vector3(8,0,8)],"generator":["generator",Vector3(12,0,8)]}
	for i in range(6):
		placements["cable_"+str(i)]=["power_cable",Vector3(-8+i*4,0,4)]
	for id in placements:
		devices[id]=Network.make(placements[id][0])
		positions[id]=placements[id][1]
	for pair in [["in","raw","furnace"],["hot","furnace","recycler"],["out","recycler","done"]]:
		devices[pair[0]].source=pair[1]
		devices[pair[0]].dest=pair[2]
		verify(Network.route_ready(pair[0],devices,machines,storage,positions),"valid route "+pair[0])
	state.repeat={"furnace":2,"recycler":4}
	devices.generator.fuel=3
	var grid:=Network.topology(devices,positions)
	verify(grid.pools.size()==1 and grid.assigned.has("furnace") and grid.assigned.has("out"),"connected cables share one grid")
	Network.advance(state,machines,storage,{},positions,{"solar":true},314,100.0)
	verify(storage.done.amount("iron_bar")==4 and storage.raw.contents.is_empty() and state.repeat.is_empty(),"automated chest-furnace-pipe-recycler-chest exact output")
	verify(machines.furnace.input.is_empty() and machines.furnace.output.is_empty() and machines.recycler.input.is_empty() and machines.recycler.output.is_empty(),"no remainder or duplication in production line")
	verify(int(devices.battery.charge)>0 and int(devices.battery.charge)<=Network.BATTERY_CAP,"surplus stored in bounded battery")
	for i in range(6):
		devices["cable_"+str(i)].enabled=false
	grid=Network.topology(devices,positions)
	verify(grid.pools.is_empty() and not Network.spend(grid,"furnace",devices,1),"disabled cables disconnect power")
	storage.raw.change({"scrap_iron":2,"wood":1})
	state.repeat.furnace=1
	Network.advance(state,machines,storage,{},positions,{},314,120.0)
	verify(storage.raw.amount("wood")==1 and machines.furnace.input.is_empty() and state.repeat.furnace==1,"no power stops belt and automatic starts")
	verify(Machine.deposit(machines.furnace,storage.raw,"scrap_iron",2) and Machine.deposit(machines.furnace,storage.raw,"wood",1) and Machine.start(machines.furnace,120.0),"manual production needs no power")
	Network.advance(state,machines,storage,{},positions,{},314,140.0)
	verify(machines.recycler.input.hot_iron==2,"thermal duct can transfer without power or player inventory")
	var full:=Inventory.new()
	full.capacity=1
	full.change({"wood":10})
	var row:=Machine.make("recycler")
	row.output={"iron_bar":1}
	verify(not Network.deliver("recycler","done","iron_bar",{"recycler":row},{"done":full}) and row.output.iron_bar==1,"full chest preserves output")
	var durable:=Inventory.new()
	durable.change({"axe":1})
	durable.wear(0,40)
	verify(not Network.deliver("raw","done","axe",{},{"raw":durable,"done":storage.done}) and durable.slot(0).condition==60,"belt cannot alter durable item condition")
	verify(not Network.filter_valid("belt","hot_iron") and Network.filter_valid("thermal_pipe","hot_iron"),"thermal materials cannot enter belt")
	var battery:=Network.make("battery")
	battery.charge=3
	var isolated:Dictionary={"battery":battery,"cable":Network.make("power_cable")}
	var small_grid:=Network.topology(isolated,{"battery":Vector3(0,0,2),"cable":Vector3.ZERO,"consumer":Vector3(2,0,0),"far":Vector3(30,0,0)})
	Network.generation(small_grid,isolated,23.0,{"cloud":0.0,"wind":0.0})
	verify(not Network.spend(small_grid,"far",isolated,1) and Network.spend(small_grid,"consumer",isolated,2) and battery.charge==1 and not Network.spend(small_grid,"consumer",isolated,2),"isolated battery cannot overspend")
	var hydraulic:=Network.initial()
	hydraulic.tick=0
	var dp:Dictionary=hydraulic.devices
	var wp:Dictionary={}
	for placement in [["pump","water_pump",Vector3.ZERO],["pipe","water_pipe",Vector3(4,0,0)],["tank","water_tank",Vector3(8,0,0)],["pipe2","water_pipe",Vector3(12,0,0)],["irrigator","irrigator",Vector3(16,0,0)],["cable","power_cable",Vector3(0,0,4)],["wind","wind",Vector3(0,0,8)],["rain","rain_collector",Vector3(30,0,0)]]:
		dp[placement[0]]=Network.make(placement[1])
		wp[placement[0]]=placement[2]
	dp.pipe.source="pump"
	dp.pipe.dest="tank"
	dp.pipe2.source="tank"
	dp.pipe2.dest="irrigator"
	var plot:=Farm.make(Vector2i(8,1),0.0,0.0,0.7)
	plot.kind="greens"
	plot.moisture=0.1
	var plots:Dictionary={"plot_8_1":plot}
	Network.advance(hydraulic,{}, {},plots,wp,{"pump":true,"rain":false},130,2.0)
	verify(plot.moisture>0.5 and int(dp.pump.water)+int(dp.tank.water)+int(dp.irrigator.water)==0,"powered pump, pipe, tank and irrigation conserve one water unit")
	Network.advance(hydraulic,{}, {},plots,wp,{"pump":false,"rain":false},130,4.0)
	verify(int(dp.pump.water)==0,"pump without water source produces nothing")
	var inv:=Inventory.new()
	inv.capacity=1
	inv.change({"raw_water":1})
	verify(Network.exchange_water(dp.tank,inv,true) and inv.amount("empty_bottle")==1 and dp.tank.water==1,"tank filled without losing bottle")
	verify(Network.exchange_water(dp.tank,inv,false) and inv.amount("raw_water")==1 and dp.tank.water==0,"tank withdrawal preserves bottle and volume")
	var rain_time:=0.0
	for i in range(1,100):
		var t:=float(i)*90.0+20.0
		if float(Weather.sample(130,t).rain)>0.9:
			rain_time=t
			break
	verify(rain_time>0.0,"deterministic rain sample")
	var rain_grid:=Network.topology(dp,wp)
	Network.tick(hydraulic,{}, {},{},wp,{"rain":true},rain_grid,130,rain_time)
	verify(dp.rain.water==1,"collector stores actual rain")
	Network.tick(hydraulic,{}, {},{},wp,{"rain":false},rain_grid,130,rain_time+2)
	verify(dp.rain.water==1,"covered rain collector receives no rain")
	var fuelbag:=Inventory.new()
	fuelbag.change({"wood":2})
	var gen:=Network.make("generator")
	verify(Network.fuel(gen,fuelbag,true) and gen.fuel==1 and fuelbag.amount("wood")==1,"generator consumes deposited fuel")
	verify(Network.fuel(gen,fuelbag,false) and gen.fuel==0 and fuelbag.amount("wood")==2,"unused fuel recovered")

func network_place(region:Node3D,cell:Vector2i,kind:String)->String:
	var supplies:=Inventory.new()
	supplies.capacity=24
	var materials:Dictionary=Building.ITEMS[kind].cost.duplicate()
	materials["wood"]=int(materials.get("wood",0))+6
	if not supplies.change(materials):
		printerr("NETWORK PLACEMENT: supplies ",kind," ",materials)
		return ""
	var f:=Placement.candidate(region,cell,"floor",0)
	if not f.reason.is_empty() or not region.place_build(f.row,supplies):
		printerr("NETWORK PLACEMENT: floor ",cell," ",kind," ",f.reason)
		return ""
	await settle()
	var p:=Placement.candidate(region,cell,kind,0)
	if not p.reason.is_empty() or not region.place_build(p.row,supplies):
		printerr("NETWORK PLACEMENT: device ",cell," ",kind," ",p.reason," ",supplies.contents)
		return ""
	await settle()
	return Building.key(cell,kind,0)

func test_network_world(world:Node3D,region:Node3D)->void:
	# A 3x3 physical factory; every endpoint is one or two cells from its link.
	world.player.position=region.ground_at(0,9)+Vector3.UP*0.15
	world.player.velocity=Vector3.ZERO
	await settle()
	var base:=Vector2i(999,999)
	for z in range(-22,20):
		for x in range(-22,20):
			var here:=Vector2i(x,z)
			var valid:=true
			var lo:=INF
			var hi:=-INF
			for dz in range(3):
				for dx in range(3):
					var trial:=Placement.candidate(region,here+Vector2i(dx,dz),"floor",0)
					if not trial.reason.is_empty():
						valid=false
						break
					lo=minf(lo,float(trial.row.y))
					hi=maxf(hi,float(trial.row.y))
				if not valid:
					break
			if valid and hi-lo<0.035:
				base=here
				break
		if base.x!=999:
			break
	verify(base.x!=999,"locate physical 3x3 factory parcel")
	if base.x==999:
		return
	var ids:Dictionary={}
	var layout:Dictionary={"raw":[Vector2i(0,0),"chest"],"in":[Vector2i(1,0),"belt"],"furnace":[Vector2i(2,0),"furnace"],"hot":[Vector2i(2,1),"thermal_pipe"],"recycler":[Vector2i(2,2),"recycler"],"out":[Vector2i(1,2),"belt"],"done":[Vector2i(0,2),"chest"],"generator":[Vector2i(0,1),"generator"],"cable":[Vector2i(1,1),"power_cable"]}
	for name in layout:
		var cell:Vector2i=base+layout[name][0]
		var kind:String=layout[name][1]
		var id:=await network_place(region,cell,kind)
		verify(id!="","factory physical placement "+name)
		if id=="":
			return
		ids[name]=id
	# The generator and belt are actual raycast-accessible targets.
	world.inventory=Inventory.new()
	world.equipment=Gear.new()
	world.inventory.change({"wood":12})
	var gen:Node3D=region.targets[ids.generator]
	# Approach from outside the foundation cluster, unobstructed by the other stations.
	var gen_at:Vector3=gen.global_position+Vector3(-1.9,0.04,0)
	await aim(world,ids.generator,gen_at)
	world.interact()
	verify(world.hud.selected_panel=="network" and world.network_id==ids.generator,"generator opens real F panel")
	if world.hud.selected_panel!="network":
		world.open_network(region,ids.generator)
	for i in range(12):
		world.hud.network_action.emit("fuel_in",{})
	verify(region.network.devices[ids.generator].fuel==12 and world.inventory.amount("wood")==0,"HUD deposits real generator fuel")
	world.toggle_pause()
	for route in [["in","raw","furnace"],["hot","furnace","recycler"],["out","recycler","done"]]:
		world.open_network(region,ids[route[0]])
		world.hud.network_action.emit("source",{"id":ids[route[1]]})
		world.hud.network_action.emit("dest",{"id":ids[route[2]]})
		verify(region.network.devices[ids[route[0]]].source==ids[route[1]] and region.network.devices[ids[route[0]]].dest==ids[route[2]],"HUD route configuration "+route[0])
		world.toggle_pause()
	region.storage.inventories[ids.raw].change({"scrap_iron":2,"wood":1})
	for pair in [["furnace",1],["recycler",2]]:
		world.open_industry(region,ids[pair[0]])
		world.hud.industry_action.emit("repeat",{"count":pair[1]})
		world.toggle_pause()
	verify(region.network.repeat.size()==2,"HUD enables repeat counts")
	world.elapsed+=44.0
	world.stream.step_ecology(world.elapsed)
	verify(region.storage.inventories[ids.done].amount("iron_bar")==2 and region.storage.inventories[ids.raw].contents.is_empty(),"real constructed factory processes finite scrap")
	verify(region.network.repeat.is_empty(),"specified batches stop")
	var constructed:Dictionary={"belt":true,"thermal_pipe":true,"generator":true,"power_cable":true}
	# All remaining devices have geometry, real placement, save and interaction.
	for kind in Network.KINDS:
		if constructed.has(kind):
			continue
		var placed:=""
		for z in range(-22,23):
			for x in range(-22,23):
				var cell:=Vector2i(x,z)
				if not Placement.candidate(region,cell,"floor",0).reason.is_empty():
					continue
				placed=await network_place(region,cell,kind)
				if placed!="":
					break
			if placed!="":
				break
		verify(placed!="" and region.network.devices.has(placed),"physical infrastructure "+kind)
		if placed=="":
			continue
		if kind=="water_tank":
			region.network.devices[placed].water=4
			verify(not region.can_remove_build(placed),"filled tank protected from relocation")
		if kind=="battery":
			region.network.devices[placed].charge=3
			verify(not region.can_remove_build(placed),"charged battery protected")
	var snapshot:Dictionary=world.snapshot()
	verify(Save.validate(snapshot,world.seed_value) and Save.write(world.seed_value,snapshot),"network state saves")
	var restored:=Save.read(world.seed_value)
	verify(restored.regions["0,0"].network.devices[ids.hot].source==ids.furnace and restored.regions["0,0"].network.devices[ids.hot].dest==ids.recycler,"configured route JSON roundtrip")
	var invalid:=snapshot.duplicate(true)
	invalid.regions["0,0"].network.devices[ids.hot].dest="orphan"
	verify(not Save.validate(invalid,world.seed_value),"orphan network route rejected")
	world.stream.unload_region(Vector2i.ZERO)
	world.stream.load_region(Vector2i.ZERO)
	world.region=world.stream.regions[Vector2i.ZERO]
	region=world.region
	await settle()
	verify(region.network.devices[ids.hot].source==ids.furnace and region.storage.inventories[ids.done].amount("iron_bar")==2,"factory and output restored across streaming")
	verify(region.can_remove_build(ids.furnace),"empty furnace can be removed")
	region.erase_build(ids.furnace)
	verify(region.network.devices[ids.hot].source=="" and region.network.devices[ids["in"]].dest=="","removing endpoint clears references")
	verify(Save.validate(world.snapshot(),world.seed_value),"save valid after dismantling route endpoint")
	# v9 has all previous industry fields but no infrastructure.
	var old:Dictionary=snapshot.duplicate(true)
	old.format=9
	for sector in old.regions.values():
		sector.erase("network")
		for id in sector.buildings.keys():
			if sector.buildings[id].kind in Network.KINDS:
				sector.buildings.erase(id)
	verify(Save.validate(old,world.seed_value) and Save.upgrade(old).format==12,"format 9 migration")

func test_vehicle_data()->void:
	var row:=VehicleData.create("pickup_0",Vector3.ZERO)
	var cargo:=Inventory.new()
	cargo.capacity=24
	var bag:=Inventory.new()
	verify(not VehicleData.can_start(row),"flat battery prevents starting")
	verify(not VehicleData.service(row,cargo,bag,"replace","battery"),"replacement requires real part")
	bag.change({"vehicle_battery":1,"fuel_can":1,"rubber":1,"plank":8,"screws":5,"iron_bar":2,"cloth":3})
	verify(VehicleData.service(row,cargo,bag,"replace","battery") and VehicleData.can_start(row) and bag.amount("vehicle_battery")==0,"new battery is consumed and car recoverable")
	verify(VehicleData.service(row,cargo,bag,"refuel") and row.fuel==33.0 and bag.amount("empty_fuel_can")==1 and bag.amount("fuel_can")==0,"fuel transfers exactly and returns container")
	var tire:float=row.components.tire_fr
	verify(VehicleData.service(row,cargo,bag,"repair","tire_fr") and row.components.tire_fr==minf(100,tire+25.0),"individual tire repair consumes rubber")
	verify(VehicleData.service(row,cargo,bag,"mount","chest") and cargo.capacity==32,"pickup chest extends slots")
	cargo.change({"bandage":1})
	verify(not VehicleData.service(row,cargo,bag,"scrap"),"cargo and mounted module block dismantling")
	verify(VehicleData.service(row,cargo,bag,"unmount") and cargo.capacity==24,"module removal preserves storage")
	verify(VehicleData.service(row,cargo,bag,"mount","bench") and not VehicleData.service(row,cargo,bag,"mount","bed"),"exclusive mobile module")
	verify(VehicleData.service(row,cargo,bag,"unmount") and VehicleData.service(row,cargo,bag,"mount","bed"),"mobile bed mount")
	verify(VehicleData.service(row,cargo,bag,"unmount"),"remove bed")
	verify(not VehicleData.service(row,cargo,bag,"scrap"),"loaded vehicle cannot dismantle")
	cargo.change({"bandage":-1})
	var before_tires:int=bag.amount("salvaged_tire")
	verify(VehicleData.service(row,cargo,bag,"strip","tire_fl") and row.components.tire_fl==0 and bag.amount("salvaged_tire")==before_tires+1,"remove tire into inventory")
	verify(not VehicleData.service(row,cargo,bag,"strip","tire_fl"),"removed tire cannot be harvested twice")
	verify(not VehicleData.service(row,cargo,bag,"scrap"),"intact car cannot be scrapped all at once")
	for part in VehicleData.STRIP_OUTPUT.keys()+VehicleData.PANEL_PARTS.keys(): VehicleData.mark_removed(row,part)
	var before:int=bag.amount("scrap_iron")
	verify(VehicleData.service(row,cargo,bag,"scrap") and row.scrapped and bag.amount("scrap_iron")==before+5,"dismantle finite car")
	verify(not VehicleData.service(row,cargo,bag,"scrap") and not VehicleData.can_start(row),"dismantled vehicle never yields twice")
	var state:=VehicleMechanics.components_default()
	var damaged:=VehicleMechanics.component_step(state,10,1,true,2,8,Vector3(0,0,1))
	verify(damaged.engine<state.engine and damaged.radiator<state.radiator and damaged.chassis<state.chassis and damaged.tire_fl<state.tire_fl,"frontal collision and travel wear independent components")
	var trans:=VehicleMechanics.transmission_step(VehicleMechanics.transmission_reset(),8,1,true,1)
	verify(trans.gear==3 and trans.rpm>850,"automatic gear shifts and RPM")
	verify(VehicleMechanics.transmission_step(trans,-2,-1,true,1).gear==-1,"reverse follows motion")
	verify(VehicleMechanics.transmission_step(trans,0,0,false,1).rpm==0,"stopped motor RPM zero")

func aim_car(world:Node3D,car:Node3D)->void:
	var at:Vector3=car.exit_point()
	if not at.is_finite():
		at=car.position+Vector3(2.1,0.1,0)
	world.player.position=at
	world.player.velocity=Vector3.ZERO
	var delta:Vector3=car.position+Vector3.UP*0.8-(at+Vector3.UP*1.6)
	world.player.rotation.y=atan2(-delta.x,-delta.z)
	world.player.pitch=atan2(delta.y,Vector2(delta.x,delta.z).length())
	world.player.view.rotation.x=world.player.pitch
	await settle(4)

func wait_vehicle_work(world:Node3D)->void:
	for frame in 300:
		if world.service_job.is_empty(): return
		await physics_frame

func test_vehicle_world(main:Node,world:Node3D)->void:
	world.inventory=Inventory.new()
	world.equipment=Gear.new()
	world.needs=Needs.new()
	world.sync_equipment()
	var origin:Node3D=world.stream.regions[Vector2i.ZERO]
	world.region=origin
	var car:Node3D=world.fleet.cars["sedan_0"]
	verify(car!=null and car.art!=null and car.dimensions.z>3.5,"physical sedan model and collider in origin")
	verify(origin.targets.has("oficina_bateria") and origin.targets.has("oficina_combustivel"),"finite recovery items physically spawned")
	var battery:Node3D=origin.targets["oficina_bateria"]
	await aim(world,"oficina_bateria",battery.global_position+Vector3(0,0.1,1.4))
	verify(world.current_target==battery,"battery recoverable by ray")
	world.interact()
	verify(world.inventory.amount("vehicle_battery")==1 and origin.collected.has("oficina_bateria"),"F collects battery once")
	var fuel:Node3D=origin.targets["oficina_combustivel"]
	await aim(world,"oficina_combustivel",fuel.global_position+Vector3(0,0.1,1.4))
	verify(world.current_target==fuel,"fuel cans accessible")
	world.interact()
	verify(world.inventory.amount("fuel_can")==2,"finite fuel pickup")
	await aim_car(world,car)
	verify(world.current_target==car,"car accessible via eye ray")
	world.manage_structure()
	verify(world.hud.selected_panel=="vehicle","H opens maintenance")
	if world.hud.selected_panel!="vehicle":
		world.open_vehicle_service(car.id)
	# Inspect the actual missing battery from the front of the car.
	world.toggle_pause()
	var bay_point:Vector3=car.details.components.battery.global_position+Vector3.UP*0.06
	var stand:Vector3=car.to_global(Vector3(0.65,0,-car.dimensions.z*0.5-0.75))
	world.player.position=world.stream.ground_at(stand.x,stand.z)+Vector3.UP*0.08
	world.player.velocity=Vector3.ZERO
	var gaze:Vector3=bay_point-world.player.view.global_position
	world.player.rotation.y=atan2(-gaze.x,-gaze.z)
	world.player.pitch=atan2(gaze.y,Vector2(gaze.x,gaze.z).length())
	world.player.view.rotation.x=world.player.pitch
	await settle(5)
	verify(world.aimed_vehicle_part(car)=="hood","mouse ray recognizes closed hood before battery")
	world.primary_action()
	verify(car.opened.get("Hood",false),"mouse opens physical hood")
	await settle(30)
	verify(world.aimed_vehicle_part(car)=="battery" and world.target_label().contains("AUSENTE"),"direct aim exposes missing battery and condition")
	world.primary_action()
	verify(world.hud.vehicle_focus=="battery" and world.hud.heading.text=="Bateria","mouse opens specific battery repair instead of full list")
	if world.hud.selected_panel!="vehicle": world.open_vehicle_service(car.id,"battery")
	world.hud.vehicle_action.emit("replace","battery")
	verify(not world.service_job.is_empty() and car.record.components.battery==0.0 and world.inventory.amount("vehicle_battery")==1,"repair starts visually before consuming the part")
	verify(world.player.servicing and world.service_performance.camera.current and world.hud.service_box.visible,"repair camera, character and progress active")
	await wait_vehicle_work(world)
	verify(not world.player.servicing and world.player.camera.current and not world.hud.service_box.visible and world.hud.vehicle_focus=="battery","repair restores player camera and focused part panel")
	world.hud.vehicle_action.emit("refuel","")
	verify(VehicleData.can_start(car.record) and car.record.fuel==45.0 and world.inventory.amount("empty_fuel_can")==1,"maintenance HUD repairs and fuels")
	world.inventory.change({"repair_kit":1,"steel_bar":1,"circuit":1,"iron_pipe":1,"mechanical_parts":2})
	world.hud.vehicle_action.emit("repair","engine")
	var stock_before:Array=world.inventory.slots_snapshot()
	world.cancel_vehicle_work()
	verify(car.record.components.engine==55.0 and world.inventory.slots_snapshot()==stock_before,"canceled work leaves car and resources intact")
	world.hud.vehicle_action.emit("repair","engine")
	await wait_vehicle_work(world)
	verify(car.record.components.engine==80.0 and world.inventory.amount("repair_kit")==0,"real service restores engine and consumes component")
	verify(car.opened.get("Hood",false),"engine service opens hood")
	world.hud.open_vehicle(car.record,world.fleet.cargo[car.id],world.inventory,4)
	var install_eco:Button
	for button in world.hud.list.find_children("*","Button",true,false):
		if button.text.begins_with("Instalar ·") and not button.disabled: install_eco=button
	verify(is_instance_valid(install_eco),"economy upgrade accessible after engine restoration")
	if is_instance_valid(install_eco): install_eco.pressed.emit()
	await wait_vehicle_work(world)
	verify(VehicleData.Upgrades.installed(car.record,"eco_kit") and world.inventory.amount("circuit")==0 and world.hud.vehicle_tab==4,"real world upgrade transaction and persistent menu category")
	verify(car.details.upgrades.eco_kit[0].visible,"economy controller visible after installation")
	var before_replay:Array=world.inventory.slots_snapshot()
	world.hud.vehicle_action.emit("replay_service","")
	verify(world.hud.selected_panel=="" and before_replay==world.inventory.slots_snapshot(),"service replay closes panel and costs nothing")
	world.open_vehicle_service(car.id)
	world.inventory.change({"plastic_sheet":2,"cloth":1})
	world.hud.open_vehicle(car.record,world.fleet.cargo[car.id],world.inventory,6)
	var paint:Button
	for button in world.hud.list.find_children("*","Button",true,false):
		if button.text=="Azul petróleo": paint=button
	verify(is_instance_valid(paint) and not paint.disabled,"real world color choice available")
	if is_instance_valid(paint): paint.pressed.emit()
	await wait_vehicle_work(world)
	verify(car.record.finish=="blue" and car.current_finish=="blue" and world.inventory.amount("plastic_sheet")==0,"actual finish applied and paid")

	world.inventory.change({"salvage_wrench":1})
	world.hud.vehicle_action.emit("equip_salvage","")
	var drops_before:int=origin.storage.drops.size()
	var scrap_before:int=world.inventory.amount("scrap_iron")
	world.hud.vehicle_action.emit("strip_ground","hood")
	verify(not car.record.panels.hood and origin.storage.drops.size()==drops_before+1 and world.inventory.amount("scrap_iron")==scrap_before,"physical hood removal reserves persistent ground material")
	verify(not world.fleet.strip_to_ground(car.id,"hood") and origin.storage.drops.size()==drops_before+1,"cannot harvest same hood twice")
	world.inventory.change({"iron_plate":1})
	world.open_vehicle_service(car.id)
	world.hud.vehicle_action.emit("replace_panel","hood")
	await wait_vehicle_work(world)
	verify(car.record.panels.hood and world.inventory.amount("iron_plate")==0,"replacement hood uses recovered plate")

	world.inventory.change({"apple":4,"axe":1})
	world.inventory.wear(world.inventory.best_usable_slot("axe"),17)
	world.hud.vehicle_action.emit("cargo","")
	verify(world.hud.selected_panel=="storage" and world.active_inventory("storage")==world.fleet.cargo[car.id],"real trunk inventory opens")
	world.transfer_storage("apple",3,true)
	world.transfer_storage("axe",1,true)
	verify(world.fleet.cargo[car.id].amount("apple")==3 and world.inventory.amount("apple")==1,"trunk deposits preserve quantities")
	var axe_slot:int=world.fleet.cargo[car.id].best_usable_slot("axe")
	verify(axe_slot>=0 and world.fleet.cargo[car.id].slot(axe_slot).condition==83,"trunk preserves tool wear")
	world.toggle_inventory()
	await aim_car(world,car)
	world.player.pitch=0.0
	world.player.view.rotation.x=0.0
	await settle(4)
	verify(world.interaction_target()==car,"low car selected while looking horizontally nearby")
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=true
	world._unhandled_input(click)
	verify(world.driver_id==car.id and world.player.driving and world.player.collision_layer==0,"mouse enters driver's seat")
	if world.driver_id!=car.id:
		world.enter_vehicle(car.id)
	world.manage_structure()
	verify(car.running and car.record.components.battery<100.0,"H starts motor, draws battery")
	world.rotate_build()
	verify(car.lights_on and car.headlights[0].visible,"R toggles physical headlights")
	var start:Vector3=car.position
	var initial_fuel:float=car.record.fuel
	Input.action_press("move_forward")
	await settle(100)
	Input.action_release("move_forward")
	verify(car.position.distance_to(start)>2.0 and car.speed>2.0 and car.record.fuel<initial_fuel,"actual WASD drive and fuel consumption")
	verify(world.player.position.distance_to(car.position)<0.04 and world.hud.dashboard.visible and world.hud.driving,"seat follows car and analog dashboard")
	verify(not world.exit_vehicle(),"moving exit refused")
	world.player.toggle_camera()
	verify(world.player.camera.get_parent()==world.player.view,"first person vehicle camera")
	world.player.toggle_camera()
	verify(world.player.camera.get_parent()==world.player.arm,"third person vehicle camera")
	Input.action_press("jump")
	await settle(60)
	Input.action_release("jump")
	verify(absf(car.speed)<0.5,"brake stops car")
	# Put a real obstruction ahead, then collide at speed. Car cannot tunnel through.
	var wall:=StaticBody3D.new()
	world.add_child(wall)
	wall.position=car.position-car.global_transform.basis.z*5.0+Vector3.UP
	var col:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(8,3,0.5)
	col.shape=shape
	wall.add_child(col)
	var before:Vector3=car.position
	car.speed=5.0
	Input.action_press("move_forward")
	await settle(70)
	Input.action_release("move_forward")
	verify(car.position.distance_to(before)<3.4 and car.speed<2.5,"vehicle blocked by physical wall")
	world.remove_child(wall)
	wall.queue_free()
	# Crossing uses normal driving and streaming after a fixture relocation to the road.
	car.position=world.stream.ground_at(0,-119.5)+Vector3.UP*0.08
	car.rotation.y=0.0
	car.speed=4.0
	car.velocity=Vector3.ZERO
	car.capture()
	world.player.position=car.position
	Input.action_press("move_forward")
	await settle(90)
	Input.action_release("move_forward")
	verify(world.stream.focus==Vector2i(0,-1) and world.fleet.cars[car.id]==car,"occupied vehicle preserved across sector boundary")
	Input.action_press("jump")
	await settle(60)
	Input.action_release("jump")
	world.toggle_inventory()
	verify(world.hud.selected_panel=="storage" and world.active_inventory("storage").amount("apple")==3,"cargo travels across sectors")
	world.toggle_inventory()
	var saved:Dictionary=world.snapshot()
	verify(Save.validate(saved,world.seed_value) and Save.write(world.seed_value,saved),"save v11 while seated")
	var bad:=saved.duplicate(true)
	bad.vehicles[car.id].components.engine=-1
	verify(not Save.validate(bad,world.seed_value),"invalid component rejected")
	bad=saved.duplicate(true)
	bad.vehicles[car.id].cargo.resize(1)
	verify(not Save.validate(bad,world.seed_value),"invalid trunk shape rejected")
	bad=saved.duplicate(true)
	bad.driven_vehicle="unknown"
	verify(not Save.validate(bad,world.seed_value),"orphan driver rejected")
	var old:=saved.duplicate(true)
	old.format=10
	old.erase("vehicles")
	old.erase("driven_vehicle")
	verify(Save.validate(old,world.seed_value) and Save.upgrade(old).format==12 and Save.upgrade(old).vehicles.is_empty(),"v10 migration retains prior world")
	var read:=Save.read(world.seed_value)
	var seed_value:int=world.seed_value
	main.leave_world()
	await settle(4)
	main.enter_world(seed_value,read)
	await settle(9)
	var restored:Node3D=main.game
	verify(restored.driver_id=="sedan_0" and restored.player.driving,"reload resumes driver seat")
	verify(restored.stream.state_by_key["0,0"].collected.has("casa_geladeira"),"furniture recovery survives real reload")
	var loaded:Node3D=restored.fleet.cars["sedan_0"]
	verify(not loaded.running and loaded.position.distance_to(Vector3(saved.vehicles.sedan_0.position[0],saved.vehicles.sedan_0.position[1],saved.vehicles.sedan_0.position[2]))<0.25,"reload parked safely with engine off")
	verify(restored.fleet.cargo.sedan_0.amount("apple")==3 and restored.fleet.cargo.sedan_0.slot(axe_slot).condition==83,"trunk slots and durability restored")
	verify(VehicleData.Upgrades.installed(loaded.record,"eco_kit"),"upgrades survive real save and reload")
	verify(loaded.record.finish=="blue" and loaded.current_finish=="blue","physical finish survives actual save and reload")
	verify(restored.exit_vehicle() and not restored.player.driving and restored.player.collision_layer==4,"safe exit restores walking physics")
	var pickup:Node3D
	restored.player.position=Vector3(3.2,2.0,274.0)
	restored.stream.set_focus(restored.player.position)
	await settle(12)
	pickup=restored.fleet.cars.get("pickup_0")
	verify(is_instance_valid(pickup) and pickup.record.kind=="pickup" and pickup.art!=null,"second vehicle class loads in distant sector")
	if is_instance_valid(pickup):
		restored.inventory=Inventory.new()
		restored.equipment=Gear.new()
		restored.inventory.change({"plank":6,"iron_bar":2,"cloth":3,"salvage_wrench":1})
		await aim_car(restored,pickup)
		restored.manage_structure()
		if restored.hud.selected_panel!="vehicle":
			restored.open_vehicle_service(pickup.id)
		restored.hud.vehicle_action.emit("mount","bench")
		verify(pickup.record.module=="bench" and is_instance_valid(pickup.module_art),"mobile bench mounts with model")
		restored.hud.vehicle_action.emit("enter","")
		restored.toggle_build_menu()
		verify(restored.hud.selected_panel=="workbench","mobile bench uses real crafting panel")
		restored.toggle_pause()
		restored.exit_vehicle()
		restored.open_vehicle_service(pickup.id)
		restored.hud.vehicle_action.emit("equip_salvage","")
		restored.hud.vehicle_action.emit("unmount","")
		restored.hud.vehicle_action.emit("mount","bed")
		verify(pickup.record.module=="bed","mobile bed mounts")
		restored.hud.vehicle_action.emit("enter","")
		restored.needs.energy=40.0
		var time_before:float=restored.elapsed
		restored.toggle_build_menu()
		verify(restored.elapsed>=time_before+60.0 and restored.needs.energy>40.0,"mobile sleep advances world and restores energy")
		var hp_before:float=restored.needs.hp
		pickup.record.components.chassis=1.0
		pickup.apply_impact(0,0,0,12,Vector3(0,0,1))
		await settle(3)
		verify(VehicleData.Fire.burning(pickup.record) and restored.needs.hp<hp_before-10.0,"world applies real blast and heat to driver")
		var burning_save:Dictionary=restored.snapshot()
		verify(Save.validate(burning_save,restored.seed_value),"burning vehicle save valid while seated")
		restored.toggle_inventory()
		verify(restored.hud.selected_panel!="storage","burning car cargo blocked")
		verify(restored.exit_vehicle(),"driver can evacuate fire")
		restored.inventory.change({"fire_extinguisher":1})
		restored.open_vehicle_service(pickup.id)
		restored.hud.vehicle_action.emit("extinguish","")
		verify(not VehicleData.Fire.burning(pickup.record) and restored.inventory.amount("fire_extinguisher")==0,"actual extinguisher HUD action works")
		var remaining_radiator:float=pickup.record.components.radiator
		if remaining_radiator>0.0:
			restored.open_vehicle_service(pickup.id)
			restored.hud.vehicle_action.emit("equip_salvage","")
			restored.hud.vehicle_action.emit("recover_part","radiator")
			verify(not restored.service_job.is_empty(),"cooled wreck starts component recovery")
			await wait_vehicle_work(restored)
			verify(pickup.record.components.radiator==0.0 and restored.inventory.amount("used_vehicle_radiator")==1,"cooled wreck recovery finishes in world")


	# Manufacture and position a chassis using the real inventory placement flow.
	restored.inventory=Inventory.new()
	restored.equipment=Gear.new()
	var assembler:=Machine.make("assembler")
	Machine.select(assembler,"vehicle_chassis")
	assembler.input={"steel_bar":8,"iron_plate":4,"screws":4,"mechanical_parts":2}
	verify(Machine.start(assembler,restored.elapsed) and Machine.step(assembler,restored.elapsed+24.0),"assembler manufactures chassis from real recipe")
	verify(Machine.withdraw(assembler,restored.inventory,"output","vehicle_chassis",1),"manufactured chassis enters inventory")
	var place:=Vector3.INF
	for dz in range(12,42,3):
		var candidate:Vector3=restored.stream.ground_at(0.0,274.0+dz)
		if restored.fleet.placement_reason(candidate,0.0)=="":
			place=candidate
			break
	verify(place.is_finite(),"find clear flat chassis foundation")
	if place.is_finite():
		var chassis_stand:Vector3=restored.stream.ground_at(place.x,place.z+5.0)
		restored.player.position=chassis_stand+Vector3.UP*0.06
		restored.player.velocity=Vector3.ZERO
		restored.player.rotation.y=0
		var chassis_gaze:Vector3=place-restored.player.view.global_position
		restored.player.pitch=atan2(chassis_gaze.y,Vector2(chassis_gaze.x,chassis_gaze.z).length())
		restored.player.view.rotation.x=restored.player.pitch
		await settle(4)
		restored.hud.open_inventory(restored.inventory,restored.equipment)
		restored.set_active(false)
		var index:int=-1
		for j in restored.inventory.capacity:
			if restored.inventory.slot(j).get("id","")=="vehicle_chassis": index=j
		restored.hud.inventory_command.emit("place_chassis",{"side":"bag","id":"vehicle_chassis","index":index})
		verify(restored.build_kind=="vehicle_chassis","inventory starts real chassis preview")
		restored.refresh_build_preview()
		verify(is_instance_valid(restored.chassis_preview),"physical placement ghost")
		verify(restored.confirm_build(),"place chassis by actual construction confirmation")
		var new_id:String="built_01"
		verify(restored.fleet.records.has(new_id) and restored.inventory.amount("vehicle_chassis")==0,"placed chassis consumes fabricated item")
		verify(restored.fleet.cars.has(new_id) and restored.fleet.cars[new_id].record.components.engine==0.0,"constructed model physical")
		var rebuilt_save:Dictionary=restored.snapshot()
		verify(Save.validate(rebuilt_save,restored.seed_value),"world save permits constructed vehicle")


func test_woodland(world:Node3D)->void:
	var region:Node3D=world.stream.regions[Vector2i.ZERO]
	var parents:Array=[Vector2(40,40),Vector2(-40,40)]
	var offer:=Woodland.candidate(24,6,parents,1)
	verify(offer==Woodland.candidate(24,6,parents,1),"woodland dispersal deterministic")
	verify(Woodland.plan_days(Woodland.initial(),72000.0).size()==Woodland.MAX_CATCHUP_DAYS,"bounded woodland catchup")
	verify(Woodland.stage(offer,offer.born)==0 and Woodland.stage(offer,offer.born+2160.0)==3,"four growth stages")
	var before:int=region.woodland.trees.size()
	world.elapsed=(floorf(world.elapsed/Woodland.DAY)+1)*Woodland.DAY+1.0
	world.stream.step_ecology(world.elapsed)
	await settle()
	verify(region.woodland.trees.size()>before and region.woodland.trees.size()<=Woodland.MAX_TREES,"uncut forest produces new seedling autonomously")
	if region.woodland.trees.is_empty():
		return
	var id:String=region.woodland.trees.keys()[-1]
	var row:Dictionary=region.woodland.trees[id]
	var node:Node3D=region.woodland_nodes[id]
	verify(node.get_meta("stage")==0 and not region.targets.has(id),"new seedling physical but not harvestable")
	var first_position:Vector3=node.position
	world.elapsed+=3*Woodland.DAY
	world.stream.step_ecology(world.elapsed)
	await settle()
	verify(region.woodland_nodes[id].get_meta("stage")==3 and region.targets.has(id),"seedling matures with physical harvest target")
	var saved:Dictionary=world.snapshot()
	verify(Save.validate(saved,world.seed_value) and saved.regions["0,0"].woodland.trees.has(id),"seedlings persist in format 12")
	var invalid:=saved.duplicate(true)
	invalid.regions["0,0"].woodland.trees[id].born=world.elapsed+1.0
	verify(not Save.validate(invalid,world.seed_value),"future seedling rejected")
	var legacy:=saved.duplicate(true)
	legacy.format=11
	for sector in legacy.regions.values(): sector.erase("woodland")
	verify(Save.validate(legacy,world.seed_value) and Save.upgrade(legacy).format==12,"v11 vehicle save migrates")
	world.stream.unload_region(Vector2i.ZERO)
	world.stream.load_region(Vector2i.ZERO)
	world.region=world.stream.regions[Vector2i.ZERO]
	region=world.region
	await settle()
	verify(region.woodland_nodes[id].position.distance_to(first_position)<0.01 and region.targets.has(id),"mature wild tree restored across streaming")
	var tree:Node3D=region.targets[id]
	var cell:=Farm.cell_at(tree.position)
	var fertility:float=region.soil_fertility(cell)
	region.note_tree_cut(id,world.elapsed)
	region.mark_collected(id)
	await settle()
	verify(not region.woodland.trees.has(id) and region.scar_nodes.has(id) and region.regrowth.has(id) and region.soil_fertility(cell)<fertility,"cut leaves physical stump and visual soil scar")
	var cut_save:Dictionary=world.snapshot()
	verify(Save.validate(cut_save,world.seed_value),"wild tree harvest record valid")
	world.stream.unload_region(Vector2i.ZERO)
	world.stream.load_region(Vector2i.ZERO)
	world.region=world.stream.regions[Vector2i.ZERO]
	region=world.region
	await settle()
	verify(region.scar_nodes.has(id) and not region.woodland_nodes.has(id),"scar persists without harvested tree respawn")
	world.elapsed=maxf(world.elapsed,float(region.regrowth[id].ready)+1.0)
	world.stream.step_ecology(world.elapsed)
	await settle()
	verify(not region.scar_nodes.has(id) and not region.regrowth.has(id) and not region.collected.has(id),"scar heals and cut ID pruned")
	verify(Save.validate(world.snapshot(),world.seed_value),"successive ecology save stays valid")

func test_long_survival(world:Node3D)->void:
	# Accelerated simulation of five additional days in an already explored and
	# saved world. Supplies are a finite test fixture; food and water use real
	# conservation/cooking/consumption rather than resetting needs every day.
	if world.driver_id!="":
		world.exit_vehicle()
	world.player.position=world.stream.ground_at(0,9)+Vector3.UP*0.15
	world.player.velocity=Vector3.ZERO
	world.stream.set_focus(world.player.position)
	await settle(12)
	world.inventory=Inventory.new()
	world.equipment=Gear.new()
	world.needs=Needs.new()
	world.kitchen=Kitchen.new()
	world.inventory.change({"empty_bottle":2,"wood":10,"canned_food":1})
	var region:Node3D=world.stream.regions[Vector2i.ZERO]
	var fish_key:String=""
	for x in range(-108,109,6):
		for z in range(-108,109,6):
			if region.terrain.water_depth(x,z)>1.25:
				fish_key=Fish.key(Vector3(x,0,z))
				break
		if fish_key!="": break
	verify(fish_key!="","long scenario uses a physically wet fishing cell")
	var elapsed_start:float=world.elapsed
	var recipes:int=0
	var fish_count:int=0
	var drinks:int=0
	var rests:int=0
	var all_steps:=true
	for step in range(60):
		world.elapsed+=60.0
		world.stream.step_ecology(world.elapsed)
		var conditions:Dictionary=Weather.sample(world.seed_value,world.elapsed)
		conditions.sheltered=true
		world.needs.advance(60.0,false,conditions)
		if world.needs.water<42.0:
			var filled:bool=Kitchen.fill(world.inventory) and Kitchen.fill(world.inventory)
			var started:bool=filled and world.kitchen.start(world.inventory)
			if started:
				world.kitchen.step(12.0)
				recipes+=1
				for i in range(2):
					if world.kitchen.collect(world.inventory) and world.needs.consume(world.inventory,"clean_water"):
						drinks+=1
			all_steps=all_steps and started
		if world.needs.food<45.0:
			if world.inventory.amount("canned_food")>0:
				all_steps=all_steps and world.needs.consume(world.inventory,"canned_food")
			else:
				var ok:bool=Fish.catch_fish(region.fish_cells,fish_key,world.elapsed,world.inventory)
				if ok and world.kitchen.start_fish(world.inventory):
					world.kitchen.step(12.0)
					if world.kitchen.collect_fish(world.inventory) and world.needs.consume(world.inventory,"cooked_fish"):
						fish_count+=1
					else:
						all_steps=false
				else:
					all_steps=false
		if world.needs.energy<55.0 and world.needs.rest():
			rests+=1
		if step%12==11:
			verify(Save.validate(world.snapshot(),world.seed_value),"day %d full world valid"%(step/12+1))
		await process_frame
	verify(all_steps and world.needs.hp>90 and world.elapsed>=elapsed_start+3600.0,"five simulated days sustained without needs reset")
	verify(recipes>=2 and drinks>=4 and fish_count>=1 and rests>=2 and world.inventory.amount("empty_bottle")==2,"finite fuel, reused bottles, renewable fishing and sleep sustain long run")
	verify(world.inventory.amount("wood")<10,"long session consumes finite stock")
	var saved:Dictionary=world.snapshot()
	verify(saved.regions["0,0"].buildings.size()>0 and saved.regions["0,0"].plots.size()>0 and saved.regions["0,0"].network.devices.size()>0 and Inventory.totals(saved.vehicles.sedan_0.cargo).get("apple",0)==3,"five-day world retains construction farming automation and car cargo")
	verify(Save.write(world.seed_value,saved) and Save.validate(Save.read(world.seed_value),world.seed_value),"long world writes and reads safely")
	var metrics:Dictionary=world.stream.generation_metrics()
	verify(metrics.cache_size<=world.stream.CACHE_LIMIT,"terrain cache bounded")
	var ground:Dictionary=world.stream.regions[Vector2i.ZERO].ground_bundle
	var previous_hits:int=world.stream.cache_hits
	world.stream.unload_region(Vector2i.ZERO)
	world.stream.load_region(Vector2i.ZERO)
	verify(world.stream.cache_hits==previous_hits+1 and world.stream.regions[Vector2i.ZERO].ground_bundle.mesh==ground.mesh,"reload reuses immutable ground mesh")
	var cache_metrics:Dictionary=world.stream.generation_metrics()
	print("Afterfall ground cache: %d hits, %d retained; cold %.2f ms, warm %.2f ms."%[cache_metrics.cache_hits,cache_metrics.cache_size,cache_metrics.cold_mean_ms,cache_metrics.warm_mean_ms])
	verify(int(metrics.count)>=9 and int(metrics.loaded)<=9 and float(metrics.peak_ms)>=float(metrics.mean_ms),"stream metrics and bounded active sectors")
	print("Afterfall generation telemetry: %d regions, mean %.2f ms, peak %.2f ms; %d active."%[metrics.count,metrics.mean_ms,metrics.peak_ms,metrics.loaded])
	print("Afterfall five-day survival: drinks=%d fish=%d rests=%d HP=%.1f wood=%d"%[drinks,fish_count,rests,world.needs.hp,world.inventory.amount("wood")])
