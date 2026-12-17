extends SceneTree
## Deterministic new-world journey: no position/needs/stock/clock injection.
## The agent walks via input, aims via the camera, interacts via HUD signals
## and advances game time only by the player's ordinary bed interaction.
const Save=preload("res://core/persistence/save_store.gd")
const Audio=preload("res://systems/audio/world_audio.gd")
const Prefs=preload("res://core/settings/preferences.gd")
const Building=preload("res://systems/construction/build_layout.gd")
const Catalog=preload("res://data/item_catalog.gd")
const Workbench=preload("res://systems/crafting/workbench.gd")
const Farm=preload("res://systems/agriculture/farm.gd")
const SEED=638412
var checks:int=0
var failures:int=0
var main:Node
var world:Node3D

func _initialize()->void:
	call_deferred("run")

func check(ok:bool,label:String)->bool:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: journey "+label)
	return ok

func frames(n:int)->void:
	for i in range(n):
		await physics_frame
		await process_frame

func turn(yaw:float,pitch:float=0.0)->void:
	var p:CharacterBody3D=world.player
	p.look(Vector2(-wrapf(yaw-p.rotation.y,-PI,PI),p.pitch-pitch)/(0.0027*p.look_sensitivity))

func walk(at:Vector2)->bool:
	var p:CharacterBody3D=world.player
	var arrived:=false
	for i in range(280):
		var delta:=at-Vector2(p.position.x,p.position.z)
		if delta.length()<0.22:
			arrived=true
			break
		turn(atan2(-delta.x,-delta.y))
		Input.action_press("move_forward")
		await frames(1)
	Input.action_release("move_forward")
	await frames(12)
	return check(arrived and at.distance_to(Vector2(p.position.x,p.position.z))<0.55,"walk to %s (at %s)"%[at,p.position])

func interact(id:String)->bool:
	if not world.region.targets.has(id):
		return check(false,"missing target "+id)
	var target:Node3D=world.region.targets[id]
	var point:=target.global_position
	for child in target.get_children():
		if child is CollisionShape3D:
			point=child.global_position
			break
	var delta:Vector3=point-world.player.view.global_position
	turn(atan2(-delta.x,-delta.z),atan2(delta.y,Vector2(delta.x,delta.z).length()))
	await frames(2)
	if not check(world.player.target()==target,"visible ray "+id+" (at %s, got %s)"%[world.player.position,world.player.target()]):
		return false
	world.hud.interact_requested.emit()
	await frames(2)
	return true

func eat_or_drink(id:String)->bool:
	var previous:int=world.inventory.amount(id)
	world.hud.inventory_requested.emit()
	await frames(2)
	world.hud.selected_consumption.emit(id)
	await frames(2)
	world.hud.inventory_requested.emit()
	await frames(2)
	return check(world.inventory.amount(id)==previous-1,"consume collected "+id)

func click_button(label:String, index:int=0)->bool:
	var matches:Array[Node]=[]
	for node in world.hud.list.find_children("*","Button",true,false):
		if node.text==label:
			matches.append(node)
	if not check(index<matches.size() and not matches[index].disabled,"usable workbench button "+label):
		return false
	matches[index].pressed.emit()
	await frames(2)
	return true

func craft_with_materials(id:String)->bool:
	var before:int=world.inventory.amount(id)
	var board:Control=world.hud.crafting_board
	if not check(is_instance_valid(board) and board.craft.disabled,"empty workbench cannot craft"):
		return false
	var cell:=0
	for material in Workbench.RECIPES[id]:
		var source:=-1
		for i in range(world.inventory.capacity):
			if world.inventory.slot(i).get("id","")==material:
				source=i
				break
		if not check(source>=0,"material present "+material): return false
		var stock:int=world.inventory.amount(material)
		board.sources[source].pressed.emit()
		var payload:Dictionary=board.sources[source].drag_payload()
		var stale:=payload.duplicate()
		stale.generation=-1
		if not check(not board.buttons[cell]._can_drop_data(Vector2.ZERO,stale),"reject stale drag"): return false
		board.buttons[cell]._drop_data(Vector2.ZERO,payload)
		if not check(board.cells[cell].get("qty",0)==1,"drag placed one ingredient"): return false
		board.clear_cell(cell)
		if not check(board.cells[cell].is_empty() and world.inventory.amount(material)==stock,"cancel draft without stock loss"): return false
		for i in range(int(Workbench.RECIPES[id][material])):
			board.buttons[cell].pressed.emit()
		if not check(world.inventory.amount(material)==stock,"draft does not consume "+material): return false
		cell+=1
	if not check(not board.craft.disabled,"exact combination recognized"): return false
	board.craft.pressed.emit()
	await frames(2)
	return check(world.inventory.amount(id)==before+1,"staged materials produced "+id)

func deposit_station(id:String,qty:int)->bool:
	var board:Control=world.hud.industry_board
	for i in world.inventory.capacity:
		if world.inventory.slot(i).get("id","")==id:
			var payload:Dictionary=board.bag_buttons[i].drag_payload()
			payload.qty=qty
			var target:Button=board.find_child("Input_"+id,true,false)
			if not check(target._can_drop_data(Vector2.ZERO,payload),"drag real stack "+id): return false
			target._drop_data(Vector2.ZERO,payload)
			await frames(2)
			return true
	return check(false,"missing bag stack "+id)

func mold_bars(qty:int)->bool:
	for i in qty:
		if not await click_button("Iniciar lote"): return false
		await frames(250)
	var output:Button=world.hud.industry_board.find_child("Output_iron_bar",true,false)
	if not check(not output.disabled and world.region.machines.recycler.output.iron_bar==qty,"bars wait in output"): return false
	output.pressed.emit()
	await frames(2)
	return true

func industry_route()->bool:
	if not await walk(Vector2(2.3,0.6)) or not await interact("casa_madeira"):
		return false
	if not check(world.inventory.amount("wood")==3,"wood gathered from house"):
		return false
	for at in [Vector2(0,0.0),Vector2(0,4.7),Vector2(0,13),Vector2(4.3,15.5)]:
		if not await walk(at):
			return false
	if not await interact("oficina_chave_desmontagem"): return false
	if not await interact("carro_sucata"): return false
	if not await click_button("Equipar chave de desmontagem"): return false
	for i in range(9):
		if not await click_button("Desmontar próxima etapa"): return false
	world.hud.quick_requested.emit(world.equipment.quick.find("salvage_wrench"))
	await frames(2)
	if not check(world.inventory.amount("scrap_iron")==6 and not world.region.targets.has("carro_sucata"),"finite gradual salvage recovered on foot"):
		return false
	for at in [Vector2(5.0,8.0),Vector2(8.5,3.6),Vector2(10.65,1.5)]:
		if not await walk(at):
			return false
	if not await interact("furnace"): return false
	if not await deposit_station("scrap_iron",4) or not await deposit_station("wood",2): return false
	if not check(world.region.machines.furnace.active=="melt_iron" and world.inventory.amount("scrap_iron")==2 and world.inventory.amount("wood")==1,"furnace accepts actual scrap and fuel from slots"):
		return false
	await frames(510)
	if not check(world.region.machines.furnace.output.hot_iron==2 and world.hud.selected_panel=="industry","furnace completes while open"): return false
	if not await click_button("Iniciar lote"): return false
	await frames(510)
	if not check(world.region.machines.furnace.output.hot_iron==4,"second batch visible in output"): return false
	world.hud.industry_action.emit("transfer",{"dest":"recycler","item":"hot_iron","qty":4})
	world.hud.close_requested.emit()
	await frames(2)
	if not await walk(Vector2(12.0,1.5)): return false
	if not await interact("recycler") or not await mold_bars(2): return false
	if not check(world.inventory.amount("iron_bar")==2 and world.region.machines.recycler.input.hot_iron==2,"two bars explicitly collected"):
		return false
	world.hud.close_requested.emit()
	await frames(2)
	if not await interact("bench") or not check(world.hud.selected_panel=="workbench","workbench opened through physical ray"):
		return false
	if not await craft_with_materials("axe"):
		return false
	if not check(world.inventory.amount("axe")==1 and world.inventory.amount("iron_bar")==0 and world.equipment.hand=="axe","axe crafted and equipped from recovered metal"):
		return false
	world.hud.close_requested.emit()
	await frames(2)
	# The new axe must acquire renewable stock, rather than granting wood.
	for at in [Vector2(12,3.6),Vector2(18,5),Vector2(23,5)]:
		if not await walk(at):
			return false
	if not await interact("tree_257") or not await walk(Vector2(23,3.4)) or not await interact("tree_91"):
		return false
	if not check(world.inventory.amount("wood")==8 and world.inventory.slot(world.inventory.best_usable_slot("axe")).condition==84,"wood from two trees and axe wear"):
		return false
	if not await walk(Vector2(20,4.5)):
		return false
	var floor_at:Vector3=world.region.ground_at(20,8)
	var delta:Vector3=floor_at-world.player.view.global_position
	turn(atan2(-delta.x,-delta.z),atan2(delta.y,Vector2(delta.x,delta.z).length()))
	world.hud.build_menu_requested.emit()
	world.hud.build_selected.emit("floor")
	await frames(3)
	var wheel:=InputEventMouseButton.new()
	wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed=true
	world._unhandled_input(wheel)
	if not check(world.build_kind=="wall" and world.hud.build_palette.visible and world.player.active,"switch construction piece without opening modal"):
		return false
	wheel.button_index=MOUSE_BUTTON_WHEEL_UP
	world._unhandled_input(wheel)
	await frames(2)
	if not check(world.build_candidate.get("reason","")=="" and world.build_kind=="floor","foundation preview valid: "+str(world.build_candidate.get("reason",""))):
		return false
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=true
	world._unhandled_input(click)
	await frames(3)
	if not check(world.region.buildings.has(Building.key(Vector2i(5,2),"floor",0)) and world.inventory.amount("wood")==2,"physical foundation consumes six gathered wood"):
		return false
	world.hud.close_requested.emit()
	await frames(2)
	for at in [Vector2(18,4.5),Vector2(12,3.6),Vector2(12,1.5)]:
		if not await walk(at):
			return false
	if not await interact("recycler") or not await mold_bars(1): return false
	world.hud.close_requested.emit()
	await frames(2)
	if not await interact("bench"): return false
	if not await craft_with_materials("hoe") or not await craft_with_materials("seed_apple"):
		return false
	if not check(world.inventory.amount("hoe")==1 and world.inventory.amount("seed_apple")==1 and world.inventory.amount("apple")==1,"hoe and apple seed crafted from real supplies"):
		return false
	world.hud.close_requested.emit()
	await frames(2)
	world.hud.inventory_requested.emit()
	world.hud.inventory_command.emit("equip",{"side":"bag","index":world.inventory.best_usable_slot("hoe"),"id":"hoe"})
	world.hud.inventory_requested.emit()
	await frames(2)
	if not check(world.equipment.hand=="hoe","hoe equipped through inventory panel"):
		return false
	for at in [Vector2(12,3.6),Vector2(16,5.6)]:
		if not await walk(at):
			return false
	var soil:Vector3=world.region.ground_at(16,8)
	var toward:Vector3=soil-world.player.view.global_position
	turn(atan2(-toward.x,-toward.z),atan2(toward.y,Vector2(toward.x,toward.z).length()))
	await frames(2)
	world.hud.interact_requested.emit()
	await frames(2)
	var plot_id:=Farm.id(Vector2i(8,4))
	if not check(world.region.plots.has(plot_id),"real soil prepared with hoe and camera ray"):
		return false
	if not await interact(plot_id):
		return false
	world.hud.farm_action.emit("plant:apple")
	await frames(2)
	if not check(world.region.plots[plot_id].kind=="apple" and world.inventory.amount("seed_apple")==0,"plant recovered seed through farm panel"):
		return false
	world.hud.close_requested.emit()
	await frames(2)
	for at in [Vector2(8.5,3.6),Vector2(0,4.7),Vector2(0,-1.65)]:
		if not await walk(at):
			return false
	return true

func run()->void:
	var token:="%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	Save.directory="user://afterfall_journey_"+token
	Audio.prefs_path="user://afterfall_journey_audio_"+token+".cfg"
	Prefs.path="user://afterfall_journey_graphics_"+token+".cfg"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frames(3)
	main.seed_input.text=str(SEED)
	main.new_world()
	await frames(12)
	world=main.game
	if not check(world!=null and world.inventory.contents.is_empty(),"fresh world, empty backpack"):
		await finish()
		return
	if not await walk(Vector2(0,4.7)) or not await interact("casa_porta") or not check(world.region.door_open,"open real door") or not await walk(Vector2(0,-0.9)):
		await finish()
		return
	for id in ["casa_agua","casa_conserva","casa_maca"]:
		if not await interact(id):
			await finish()
			return
	check(world.inventory.amount("apple")==2 and world.inventory.amount("canned_food")==2 and world.inventory.amount("clean_water")==3,"finite house supplies collected")
	if not await industry_route() or not await interact("casa_cama"):
		await finish()
		return
	# Use the ordinary two-hour rest action until food/water require attention.
	var sleep_count:=1
	for i in range(30):
		if world.elapsed>=1440.0:
			break
		if world.needs.water<45.0 and world.inventory.amount("clean_water")>0:
			if not await eat_or_drink("clean_water"):
				break
		if world.needs.food<55.0:
			var id:="apple" if world.inventory.amount("apple")>0 else "canned_food"
			if world.inventory.amount(id)>0 and not await eat_or_drink(id):
				break
		var before:float=world.elapsed
		if not await interact("casa_cama"):
			break
		if not check(world.elapsed>=before+59.9,"rest advanced game time"):
			break
		sleep_count+=1
	check(world.elapsed>=1440.0 and world.needs.hp>0,"two days survived through real bed/food/water interactions")
	check(world.inventory.amount("empty_bottle")==3-world.inventory.amount("clean_water"),"all used bottles conserved")
	# Simulate the application's lifecycle signal; no simulated player time
	# may elapse in the pause screen, and an immediate save must exist.
	main.notification(NOTIFICATION_APPLICATION_PAUSED)
	var paused_elapsed:float=world.elapsed
	await frames(10)
	check(not world.player.active and world.hud.selected_panel=="pause" and world.elapsed==paused_elapsed,"background pauses gameplay")
	check(not Save.read(SEED).is_empty(),"background saves immediately")
	var before_save:Dictionary=world.snapshot()
	world.hud.menu_requested.emit()
	await frames(4)
	check(main.game==null and main.worlds.item_count==1,"exit to menu saved real world")
	main.continue_world()
	await frames(12)
	world=main.game
	if check(world!=null,"continue from menu"):
		check(world.region.door_open and not world.region.targets.has("casa_maca") and not world.region.targets.has("casa_conserva") and not world.region.targets.has("casa_agua"),"collected supplies and door persist")
		check(world.inventory.amount("axe")==1 and world.equipment.hand=="hoe" and world.region.machines.recycler.input.hot_iron==1 and not world.region.targets.has("carro_sucata"),"tool, equipment, salvaged vehicle and foundry state persisted")
		check(world.region.buildings.has(Building.key(Vector2i(5,2),"floor",0)) and world.region.collected.has("tree_257") and world.region.collected.has("tree_91"),"construction and tree removal persist")
		var plot:Dictionary=world.region.plots.get(Farm.id(Vector2i(8,4)),{})
		check(plot.get("kind","")=="apple" and float(plot.get("progress",0.0))>0.0,"planted apple tree grows through ordinary rest clock and persists")
		check(world.inventory.contents==before_save.inventory and world.elapsed>=float(before_save.elapsed) and world.elapsed-float(before_save.elapsed)<2.0,"inventory and clock persisted")
		print("Journey: %.2f seconds game time, %d rests, %.1f HP, %.1f food, %.1f water."%[world.elapsed,sleep_count,world.needs.hp,world.needs.food,world.needs.water])
		# Scarcity is enforced rather than permitting unlimited rest.
		for i in range(5):
			if world.needs.water<10.0:
				break
			if not await interact("casa_cama"):
				break
		check(world.needs.water<10.0 and world.inventory.amount("clean_water")==0,"collected water eventually exhausted")
		var scarce:float=world.elapsed
		if await interact("casa_cama"):
			check(world.elapsed-scarce<1.0 and world.needs.hp>0.0,"rest refused when supplies are insufficient")
	await finish()

func finish()->void:
	if is_instance_valid(main):
		if is_instance_valid(world):
			world.audio.shutdown()
		main.queue_free()
	main=null
	world=null
	await frames(12)
	# Fixed-fps deliberately runs faster than wall time; give Godot's audio
	# mixer time to release stopped Ogg playback before terminating the process.
	OS.delay_msec(150)
	await frames(12)
	var directory:=DirAccess.open(Save.directory)
	if directory:
		for file in directory.get_files():
			DirAccess.remove_absolute(Save.directory.path_join(file))
		DirAccess.remove_absolute(Save.directory)
	DirAccess.remove_absolute(Audio.prefs_path)
	DirAccess.remove_absolute(Prefs.path)
	print("Afterfall journey: %d verificações, %d falhas."%[checks,failures])
	call_deferred("quit",1 if failures else 0)
