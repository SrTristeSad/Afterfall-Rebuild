extends SceneTree
const World=preload("res://scenes/game_world.gd")
const Catalog=preload("res://data/item_catalog.gd")
const Workbench=preload("res://systems/crafting/workbench.gd")
const Grid=preload("res://systems/crafting/craft_grid.gd")
const Industry=preload("res://systems/industry/recipes.gd")
const Build=preload("res://systems/construction/build_layout.gd")
const Save=preload("res://core/persistence/save_store.gd")
var checks:=0
var failures:=0
func verify(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var main:Node=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.enter_world(638412,{})
	var world:Node3D=main.game
	var region:Node3D=world.region
	var donor:Node3D=region.targets.carro_sucata
	world.player.position=donor.global_position+Vector3(0,0,2.8)
	world.current_target=donor
	world.interact()
	verify(world.hud.selected_panel=="salvage" and donor.progress==0,"click inspection is non-destructive")
	world.hud.salvage_requested.emit("strip")
	verify(donor.progress==0 and world.inventory.amount("scrap_iron")==0,"tool required even through direct signal")
	world.toggle_pause()
	verify(world.player.active and donor.progress==0,"cancel leaves object intact")
	verify(world.inventory.change({"scrap_iron":2,"wood":1,"apple":2}),"starter materials")
	world.toggle_inventory()
	var book_button:Button
	for b in world.hud.list.find_children("*","Button",true,false):
		if b.text=="Livro de receitas": book_button=b
	verify(is_instance_valid(book_button),"global book top-level action")
	book_button.pressed.emit()
	verify(world.hud.selected_panel=="recipes","book opens from backpack")
	var book:Control=world.hud.list.get_child(1)
	verify(book.entries.size()==Workbench.RECIPES.size()+Industry.RECIPES.size()+Build.ITEMS.size()+3,"all fabrication and construction entries")
	book.search.text="chave de desmontagem"
	book.refresh()
	verify(book.results.get_child_count()==1,"search returns wrench recipe")
	for i in book.category.item_count:
		if book.category.get_item_text(i)=="Montadora": book.category.select(i)
	book.search.text="Montar motor automotivo"
	book.refresh()
	verify(book.results.get_child_count()==1,"search returns industrial vehicle recipe")
	world.toggle_inventory()
	verify(world.hud.selected_panel=="inventory","Tab returns to inventory from guide")
	world.hud.open_handcraft(world.inventory,world.equipment)
	world.hud.craft_grid_requested.emit([{"id":"scrap_iron","qty":2},{"id":"wood","qty":1},{},{}],2)
	verify(world.inventory.amount("salvage_wrench")==1 and world.equipment.hand=="salvage_wrench","manual starter tool craft and auto-equip")
	verify(world.equipment.quick[0]=="salvage_wrench" and world.hud.quick_icons[0].texture!=null,"new tool auto binds and renders HUD icon")
	world.toggle_inventory()
	var apple_index:int=-1
	for i in world.inventory.capacity:
		if world.inventory.slot(i).get("id","")=="apple": apple_index=i
	var source:Button=world.hud.inventory_view.buttons.bag[apple_index]
	var quick:Button=world.hud.inventory_view.find_child("QuickBind2",true,false)
	var payload:Dictionary=source.drag_payload()
	verify(quick._can_drop_data(Vector2.ZERO,payload),"drag actual apple slot into quick slot")
	quick._drop_data(Vector2.ZERO,payload)
	verify(world.equipment.quick[1]=="apple" and world.hud.quick_icons[1].texture!=null and world.inventory.amount("apple")==2,"assigned shortcut without consuming")
	quick=world.hud.inventory_view.find_child("QuickBind2",true,false)
	verify(not quick._can_drop_data(Vector2.ZERO,payload),"stale drag rejected")
	quick.cleared.emit()
	verify(world.equipment.quick[1]=="","right-click clears shortcut")
	world.hud.inventory_view.select_slot("bag",apple_index)
	quick=world.hud.inventory_view.find_child("QuickBind2",true,false)
	quick.pressed.emit()
	verify(world.equipment.quick[1]=="apple","click alternative binds shortcut")
	world.toggle_inventory()
	world.needs.food=30
	world.hud.quick_requested.emit(1)
	verify(world.inventory.amount("apple")==1,"shortcut consumes actual item")
	world.current_target=donor
	world.interact()
	var button:Button=world.hud.list.find_child("SalvageNext",true,false)
	verify(not button.disabled,"equipped tool unlocks explicit step")
	button.pressed.emit()
	verify(donor.progress==1 and world.inventory.slot(world.inventory.best_usable_slot("salvage_wrench")).condition==116,"one click removes one stage and wears wrench")
	var saved:Dictionary=world.snapshot()
	verify(Save.validate(saved,638412),"wrench condition and shortcut save valid")
	world.inventory.wear(world.inventory.best_usable_slot("salvage_wrench"),116)
	world.sync_equipment()
	world.hud.salvage_requested.emit("strip")
	verify(donor.progress==1 and world.equipment.hand=="","broken tool blocks next stage")
	world.toggle_pause()
	var car:Node3D=world.fleet.cars.sedan_0
	world.player.position=car.position+Vector3(0,0,3)
	world.open_vehicle_service(car.id)
	var before:bool=car.record.panels.hood
	world.hud.vehicle_action.emit("strip_ground","hood")
	verify(car.record.panels.hood==before,"vehicle strip requires usable equipped wrench")
	main.leave_world()
	await process_frame
	main.queue_free()
	await process_frame
	print("Interaction usability: %d checks, %d failures."%[checks,failures])
	quit(1 if failures else 0)
