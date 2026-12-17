extends SceneTree
const Player=preload("res://actors/player/player.gd")
const RepairPerformance=preload("res://actors/vehicles/repair_performance.gd")
const Data=preload("res://systems/vehicles/vehicle_data.gd")
const Vehicle=preload("res://actors/vehicles/vehicle.gd")
const Fire=preload("res://systems/vehicles/vehicle_fire.gd")
const Fleet=preload("res://systems/vehicles/vehicle_fleet.gd")
const Needs=preload("res://systems/survival/needs.gd")
const Region=preload("res://systems/world/region.gd")
const HUD=preload("res://interfaces/hud.gd")
const Donor=preload("res://actors/vehicles/abandoned_car.gd")
const Salvage=preload("res://systems/vehicles/donor_salvage.gd")
const Inventory=preload("res://systems/inventory/inventory.gd")
var checks:=0
var failures:=0
func _initialize()->void:
	call_deferred("run")
func verify(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+label)
func test_upgrades()->void:
	var row:=Data.create("sedan_0",Vector3(0,10,0))
	var bag:=Inventory.new()
	var cargo:=Inventory.new()
	var upgrades=Data.Upgrades
	var stock:Dictionary={}
	for key in upgrades.DEFINITIONS:
		for item in upgrades.DEFINITIONS[key].cost:
			stock[item]=int(stock.get(item,0))+int(upgrades.DEFINITIONS[key].cost[item])
	verify(bag.change(stock),"industrial materials stocked")
	verify(not Data.service(row,cargo,bag,"upgrade","engine_tune"),"maintenance prerequisite blocks upgrade")
	verify(Data.start_issues(row).has("Bateria abaixo de 5%"),"diagnostic identifies battery")
	for key in row.components: row.components[key]=100.0
	var baseline:=row.duplicate(true)
	var hud:=HUD.new()
	root.add_child(hud)
	hud.open_vehicle(row,cargo,bag,0)
	var tab:Button
	for button in hud.list.find_children("*","Button",true,false):
		if button.text=="Melhorias": tab=button
	verify(is_instance_valid(tab),"maintenance tabs accessible")
	tab.pressed.emit()
	verify(hud.vehicle_tab==4,"upgrade tab selected by real button signal")
	var install:Button
	for button in hud.list.find_children("*","Button",true,false):
		if button.text.begins_with("Instalar ·") and not button.disabled:
			install=button
			break
	hud.vehicle_action.connect(func(action:String,key:String)->void: Data.service(row,cargo,bag,action,key))
	verify(is_instance_valid(install),"install button enabled with stock")
	install.pressed.emit()
	verify(upgrades.installed(row,"engine_tune"),"upgrade installed via UI action")
	for key in upgrades.DEFINITIONS:
		if upgrades.installed(row,key): continue
		var old:=row.duplicate(true)
		verify(Data.service(row,cargo,bag,"upgrade",key,false) and row==old,"preflight does not modify "+key)
		verify(Data.service(row,cargo,bag,"upgrade",key),"install "+key)
		verify(not Data.service(row,cargo,bag,"upgrade",key),"no stacking "+key)
	for item in stock: verify(bag.amount(item)==0,"only exact materials consumed "+item)
	hud.open_vehicle(row,cargo,bag)
	verify(hud.vehicle_tab==4,"service refresh retains selected tab")
	hud.queue_free()
	var metrics:=upgrades.performance(row)
	verify(is_equal_approx(metrics.power,1.18) and is_equal_approx(metrics.traction,1.1) and is_equal_approx(metrics.slope,0.7) and is_equal_approx(metrics.brake,1.3) and is_equal_approx(metrics.consumption,0.8),"all four upgrade factors")
	row.components.engine=50.0
	verify(upgrades.strength(row,"engine_tune")==0.5,"wear reduces upgrade effectiveness")
	row.components.engine=100.0
	var records:Dictionary={}
	for id in Data.LEGACY_IDS: records[id]=Data.create(id,Vector3.ZERO)
	records.sedan_0=row
	verify(Data.valid(records),"upgraded fleet accepted")
	var decoded:Dictionary=JSON.parse_string(JSON.stringify(records))
	verify(Data.valid(decoded) and upgrades.installed(decoded.sedan_0,"eco_kit"),"JSON save retains upgrade")
	decoded.sedan_0.upgrades.unknown=true
	verify(not Data.valid(decoded),"unknown upgrade rejected")
	decoded.sedan_0.upgrades.erase("unknown")
	decoded.sedan_0.upgrades.eco_kit=1
	verify(not Data.valid(decoded),"invalid upgrade type rejected")
	var stockless:=Inventory.new()
	verify(not Data.service(baseline,cargo,stockless,"upgrade","eco_kit") and baseline.upgrades.is_empty(),"no free upgrades")
	var original:=Vehicle.new()
	var improved:=Vehicle.new()
	root.add_child(original)
	root.add_child(improved)
	baseline.position=[-15,10,0]
	row.position=[15,10,0]
	original.setup("sedan_0",baseline)
	improved.setup("sedan_0",row)
	verify(original.toggle_engine() and improved.toggle_engine(),"both engines start")
	for step in 20:
		await physics_frame
		original.drive(0.016,1,0,false)
		improved.drive(0.016,1,0,false)
	verify(improved.speed>original.speed and row.fuel>baseline.fuel,"real driving: improved acceleration and economy")
	original.speed=5
	improved.speed=5
	original.drive(0.1,0,0,true)
	improved.drive(0.1,0,0,true)
	verify(improved.speed<original.speed,"real driving: increased braking")
	row.components.tire_fl=0.0
	improved.speed=0.0
	improved.drive(0.1,1,0,false)
	verify(improved.speed==0.0 and Data.missing_wheels(row),"missing wheel prevents movement")
	original.queue_free()
	improved.queue_free()
	await process_frame

func test_finish_and_details()->void:
	var records:Dictionary={}
	for id in Data.LEGACY_IDS: records[id]=Data.create(id,Vector3.ZERO)
	var row:Dictionary=records.sedan_0
	var bag:=Inventory.new()
	var cargo:=Inventory.new()
	verify(not Data.service(row,cargo,bag,"finish","olive"),"coating requires actual materials")
	verify(bag.change({"plastic_sheet":8,"cloth":4}),"finish materials")
	row.components.chassis=59.0
	verify(not Data.service(row,cargo,bag,"finish","olive"),"damaged chassis blocks color")
	row.components.chassis=75.0
	var before:=bag.slots_snapshot()
	verify(Data.service(row,cargo,bag,"finish","olive",false) and row.finish=="original" and bag.slots_snapshot()==before,"finish preview has no mutation")
	verify(not Data.service(row,cargo,bag,"finish","invalid"),"invalid color blocked")
	var hud:=HUD.new()
	root.add_child(hud)
	hud.open_vehicle(row,cargo,bag,6)
	var button:Button
	for item in hud.list.find_children("*","Button",true,false):
		if item.text=="Verde oliva": button=item
	verify(is_instance_valid(button) and not button.disabled,"color swatch can be selected")
	hud.vehicle_action.connect(func(action:String,key:String)->void: Data.service(row,cargo,bag,action,key))
	button.pressed.emit()
	verify(row.finish=="olive" and bag.amount("plastic_sheet")==6 and bag.amount("cloth")==3,"paint applied via UI with exact cost")
	verify(not Data.service(row,cargo,bag,"finish","olive"),"same coating not charged again")
	hud.queue_free()
	for id in Data.LEGACY_IDS:
		var data:Dictionary=records[id]
		data.finish="olive"
		var car:=Vehicle.new()
		root.add_child(car)
		car.setup(id,data)
		var body:MeshInstance3D=car.art.find_child("Body",true,false)
		var original:StandardMaterial3D=body.mesh.surface_get_material(0)
		var coated:StandardMaterial3D=body.get_active_material(0)
		verify(coated!=original and coated.albedo_texture!=original.albedo_texture,id+" body texture recolored")
		var source_image:=original.albedo_texture.get_image()
		var coated_image:=coated.albedo_texture.get_image()
		if source_image.is_compressed(): source_image.decompress()
		var changed:=0
		var unchanged:=0
		for y in range(0,source_image.get_height(),4):
			for x in range(0,source_image.get_width(),4):
				if source_image.get_pixel(x,y).is_equal_approx(coated_image.get_pixel(x,y)): unchanged+=1
				else: changed+=1
		verify(changed>20 and unchanged>20,id+" texture retains unpainted detail (%d changed, %d untouched)"%[changed,unchanged])
		verify(body.get_active_material(1)==body.mesh.surface_get_material(1),id+" glass material preserved")
		var hood:Node3D=car.art.find_child("Hood",true,false)
		var hood_mesh:MeshInstance3D=hood if hood is MeshInstance3D else hood.find_children("*","MeshInstance3D",true,false)[0]
		verify(hood_mesh.get_active_material(0)!=hood_mesh.mesh.surface_get_material(0),id+" hinged hood recolored")
		verify(not car.details.bay.visible,id+" engine concealed when hood closed")
		car.toggle_panel("Hood")
		verify(car.details.bay.visible,id+" engine bay exposed")
		data.components.battery=100.0
		car.refresh_parts()
		verify(car.details.components.battery.visible,id+" replacement battery present")
		data.upgrades={"engine_tune":true,"offroad":true,"brake_kit":true,"eco_kit":true}
		car.refresh_parts()
		for key in Data.Upgrades.DEFINITIONS:
			verify(car.details.upgrades[key].size()>0 and car.details.upgrades[key][0].visible,id+" visible upgrade "+key)
		var battery:Node3D=car.details.components.battery
		var rest:Vector3=battery.position
		car.play_service_visual("replace","battery")
		verify(battery.position.distance_to(rest)>0.3,id+" installation begins above mount")
		await create_timer(0.8).timeout
		verify(battery.position.distance_to(rest)<0.001,id+" installation animation completes")
		car.toggle_panel("Hood")
		verify(car.replay_service_visual() and car.details.bay.visible and battery.position.distance_to(rest)>0.3,id+" service replay reopens hood and replays placement")
		await create_timer(0.8).timeout
		verify(battery.position.distance_to(rest)<0.001,id+" replay settles at exact mount")
		car.play_service_visual("repair","chassis")
		verify(car.last_service==["replace","battery"],id+" unsupported visual does not replace last actual installation")
		data.components.tire_fl=0.0
		car.refresh_parts()
		verify(not car.details.upgrades.offroad[0].visible and not car.details.upgrades.brake_kit[0].visible,id+" removed wheel hides corresponding details")
		data.finish="original"
		car.refresh_parts()
		verify(body.get_active_material(0)==original,id+" original material restored")
		data.finish="blue"
		car.refresh_parts()
		data.dents=[0.2,0.0,0.0,0.0]
		car.refresh_parts()
		verify(body.get_active_material(0)!=original,id+" paint survives deforming mesh")
		data.components.chassis=0.0
		car.refresh_parts()
		verify(not car.details.visible and body.get_active_material(0).albedo_color.r<0.3,id+" fire wreck takes precedence")
		car.queue_free()
		await process_frame
	verify(Data.valid(records),"finish persists on valid vehicle record")
	var decoded:Dictionary=JSON.parse_string(JSON.stringify(records))
	verify(Data.valid(decoded) and decoded.sedan_0.finish=="blue","finish restored from JSON")
	decoded.sedan_0.finish="invalid"
	verify(not Data.valid(decoded),"unknown finish rejected from save")
	decoded.sedan_0.erase("finish")
	verify(Data.valid(decoded),"older records without finish supported")

func test_repair_performance()->void:
	var car:=Vehicle.new()
	root.add_child(car)
	car.setup("sedan_0",Data.create("sedan_0",Vector3.ZERO))
	var player:=Player.new()
	root.add_child(player)
	player.position=Vector3(1.4,0,-1.1)
	var before:=player.position
	var visual:=RepairPerformance.new()
	root.add_child(visual)
	visual.setup(player,car,"engine","repair")
	verify(visual.camera.current and player.servicing and player.model.visible,"repair exposes real player model and camera")
	verify(is_instance_valid(visual.tool) and visual.tool.get_child_count()==4,"mechanic wrench has physical mesh")
	var hand:Vector3=visual.tool.global_position
	visual.pose(0.17)
	verify(visual.tool.global_position.distance_to(hand)>0.02,"tool moves in animated hand")
	verify(player.position==before,"no teleport during service")
	visual.release()
	verify(player.camera.current and not player.servicing and not player.model.visible,"first-person mode restored")
	player.queue_free()
	car.queue_free()
	await process_frame

func test_inspection()->void:
	for id in Data.LEGACY_IDS:
		var row:=Data.create(id,Vector3.ZERO)
		row.components.battery=0.0
		var car:=Vehicle.new()
		root.add_child(car)
		car.setup(id,row)
		var view:Node3D=car.inspection
		var battery:Node3D=car.details.components.battery
		var aim:Vector3=battery.global_position+Vector3.UP*0.06
		var origin:Vector3=aim+Vector3(0.4,1.4,-1.0)
		var ray:Vector3=(aim-origin).normalized()
		verify(view.pick(origin,ray)=="hood",id+" closed hood hides internal target")
		verify(not car.details.bay.visible,id+" closed engine bay")
		car.toggle_panel("Hood")
		await create_timer(0.4).timeout
		verify(view.pick(origin,ray)=="battery",id+" missing battery can be inspected")
		verify(view.battery_cables.visible and not battery.visible,id+" exposed cables and vacant battery tray")
		var bag:=Inventory.new()
		var cargo:=Inventory.new()
		bag.change({"copper_wire":1,"electronic_parts":1,"vehicle_battery":1})
		verify(not Data.service(row,cargo,bag,"repair","battery"),id+" missing battery cannot be created with repair")
		verify(Data.service(row,cargo,bag,"replace","battery"),id+" real component installed")
		car.refresh_parts()
		verify(battery.visible and not view.battery_cables.visible,id+" installed battery clears missing indicator")
		row.components.engine=0.0
		car.refresh_parts()
		verify(view.engine_support.visible and not car.details.components.engine.visible,id+" missing motor mounts")
		row.components.engine=15.0
		row.components.radiator=20.0
		row.components.tank=20.0
		row.components.tire_fl=10.0
		row.components.windshield=20.0
		car.running=true
		car.refresh_parts()
		verify(view.smoke.emitting and view.oil_leak.emitting and view.radiator_leak.emitting and view.tank_leak.emitting,id+" damaged engine and radiator/tank warning effects")
		verify(view.crack_art.visible and view.crack_art.mesh.get_surface_count()==1,id+" windshield cracks follow original glass")
		verify(view.targets.tire_fl[0].scale.y<view.wheel_scales.tire_fl.y,id+" low-condition tire visibly flattened")
		for key in ["engine","radiator","tank","tire_fl","windshield"]: row.components[key]=100.0
		car.refresh_parts()
		verify(not view.smoke.emitting and not view.oil_leak.emitting and not view.radiator_leak.emitting and not view.tank_leak.emitting and not view.crack_art.visible,id+" defects clear after repair")
		verify(view.targets.tire_fl[0].scale==view.wheel_scales.tire_fl,id+" repaired tire restored")
		var cap:Node3D=view.targets.tank[0]
		var cap_origin:Vector3=cap.global_position+Vector3(-1.6,0.25,0)
		verify(view.pick(cap_origin,(cap.global_position-cap_origin).normalized())=="tank",id+" fuel cap exposes tank inspection")
		row.components.tank=0.0
		car.refresh_parts()
		verify(not view.fuel_tank.visible and view.pick(cap_origin,(cap.global_position-cap_origin).normalized())=="tank",id+" missing tank can be inspected from filler")
		car.queue_free()
		await process_frame

func test_part_transfer_and_build()->void:
	var bag:=Inventory.new()
	var cargo:=Inventory.new()
	var donor:=Data.create("sedan_1",Vector3.ZERO)
	donor.components.engine=43.27
	var records:Dictionary={}
	for id in Data.LEGACY_IDS: records[id]=Data.create(id,Vector3.ZERO)
	records.sedan_1=donor
	var id:=Data.next_built_id(records)
	var frame:=Data.create_chassis(id,Vector3(8,0.5,0),PI*0.5)
	records[id]=frame
	verify(id=="built_01" and Data.valid(records) and not Data.can_start(frame) and Data.missing_wheels(frame),"new chassis has stable save identity but cannot drive")
	verify(donor.components.battery==38.0,"distant donor includes used battery")
	for key in ["engine","battery","tank","radiator","tire_fl"]:
		var before:float=donor.components[key]
		var item:String=Data.RECOVERABLE[key]
		verify(Data.service(donor,cargo,bag,"recover_part",key,false) and donor.components[key]==before,"removal preflight preserves "+key)
		verify(Data.service(donor,cargo,bag,"recover_part",key) and donor.components[key]==0.0,"part physically removed "+key)
		verify(not Data.service(donor,cargo,bag,"recover_part",key),"removed part cannot be cloned "+key)
		var slot:=bag.best_usable_slot(item)
		verify(slot>=0 and bag.slot(slot).condition==roundi(before*100.0),"exact wear preserved in item "+key)
		var transfer:=Inventory.new()
		verify(bag.transfer_slot(transfer,slot,1),"used part moves to another inventory "+key)
		var moved:=transfer.best_usable_slot(item)
		verify(Data.service(frame,cargo,transfer,"install_used",key+":"+str(moved)) and is_equal_approx(frame.components[key],before),"used part installed preserving condition "+key)
		verify(transfer.amount(item)==0,"installed item consumed "+key)
	verify(donor.fuel==0.0 and frame.fuel==0.0,"tank extraction cannot duplicate fuel")
	verify(not Data.can_start(frame) and Data.missing_wheels(frame),"unfinished machine remains undrivable")
	verify(bag.change({"vehicle_tire":3,"mechanical_parts":1,"steel_bar":1,"iron_plate":3,"circuit":1,"glass_panel":1,"fuel_can":1}),"assembly materials")
	for key in ["tire_fr","tire_rl","tire_rr","suspension","wheels","doors","lights","windshield"]:
		verify(Data.service(frame,cargo,bag,"replace",key),"install manufactured component "+key)
	verify(Data.service(frame,cargo,bag,"replace_panel","hood") and Data.service(frame,cargo,bag,"replace_panel","tailgate"),"install two body panels")
	verify(Data.service(frame,cargo,bag,"refuel") and Data.can_start(frame) and not Data.missing_wheels(frame),"assembled vehicle starts and is drivable")
	verify(Data.valid(records,id,frame.position),"constructed driver and inventory save validation")
	var decoded:Dictionary=JSON.parse_string(JSON.stringify(records))
	verify(Data.valid(decoded) and is_equal_approx(decoded[id].components.engine,43.27),"built vehicle and exact used condition persist")
	decoded["built_999"]=decoded[id]
	verify(not Data.valid(decoded),"unbounded custom ID rejected")
	var car:=Vehicle.new()
	root.add_child(car)
	car.setup(id,frame)
	verify(car.toggle_engine(),"constructed vehicle physical engine starts")
	car.drive(0.1,1.0,0.0,false)
	verify(car.speed>0.0,"constructed vehicle accelerates on same mechanics")
	car.queue_free()
	var full:=Inventory.new()
	full.capacity=1
	full.change({"apple":1})
	verify(not Data.service(donor,cargo,full,"recover_part","tire_fr") and donor.components.tire_fr>0.0,"full bag preserves donor component")
	await process_frame

func test_prop_salvage()->void:
	var rules=preload("res://systems/recycling/prop_salvage.gd")
	var prop_class=preload("res://actors/props/salvage_prop.gd")
	var models:Dictionary={
		"casa_tv":["res://assets/industry/television_salvage.tscn",0.6,false,{"salvaged_electronics":1}],
		"deposito_computador":["res://assets/industry/computer_salvage.tscn",0.6,false,{"scrap_steel":1}],
		"casa_geladeira":["res://assets/furniture/kitchenFridge.glb",1.85,false,{"salvaged_appliance":1}],
		"casa_cadeira":["res://assets/furniture/chair.glb",0.95,false,{"wood":1}],
		"deposito_estante_vazia":["res://assets/furniture/bookcaseOpen.glb",1.85,false,{"wood":2}],
		"oficina_caminhao":["res://assets/car/truck.glb",5.8,true,{"scrap_iron":12}]
	}
	var new_sources:Dictionary={"salvage_switchboard":{"scrap_steel":2},"salvage_window":{"scrap_aluminum":3},"salvage_barrel":{"scrap_plastic":4},"salvage_pallet":{"wood":3},"salvage_seat":{"scrap_iron":3},"salvage_pump":{"scrap_steel":4},"salvage_rubble":{"recovered_rubble":3},"salvage_tires":{"salvaged_tire":2},"salvage_appliance":{"salvaged_appliance":1}}
	var recovered:Dictionary={}
	for id in new_sources:
		models[id]=["res://assets/industry/"+id+".tscn",0.9,true,new_sources[id]]
		for stage in rules.PROFILES[id].size():
			for item in rules.reward(id,stage,new_sources[id]): recovered[item]=true
	for item in ["scrap_iron","scrap_steel","scrap_aluminum","scrap_copper","scrap_plastic","scrap_glass","salvaged_appliance","salvaged_electronics","salvaged_tire","salvaged_motor","recovered_rubble","wood","cloth"]:
		verify(recovered.has(item),"physical salvage source: "+item)
	for id in models:
		var config:Array=models[id]
		var prop:Node3D=prop_class.new()
		root.add_child(prop)
		prop.setup(id,config[0],config[1],config[2],id,config[3],0)
		var collected:Array=[]
		var initial_height:float=prop.collision.shape.size.y
		var bag:=Inventory.new()
		for index in rules.PROFILES[id].size():
			var nodes:Array=prop.stage_nodes(index)
			if index<rules.PROFILES[id].size()-1:
				verify(not nodes.is_empty() and nodes.size()==rules.PROFILES[id][index].nodes.size(),id+" real stage meshes "+str(index))
				for part in nodes: verify(part.visible,id+" part visible before removal")
			var reward:Dictionary=prop.next_reward()
			verify(not reward.is_empty() and bag.change(reward),id+" finite stage reward "+str(index))
			prop.detach_current()
			if id=="casa_cadeira" and index==0:
				verify(prop.collision.shape.size.y<initial_height*0.7,"chair collision lowered after back removal")
			for part in nodes: verify(not part.visible,id+" detached original hidden")
			if index<rules.PROFILES[id].size()-1:
				collected.append(rules.marker(id,index))
				verify(rules.count(id,collected)==index+1 and rules.valid_markers(collected),id+" sequential markers")
				var reload:Node3D=prop_class.new()
				root.add_child(reload)
				reload.setup(id,config[0],config[1],config[2],id,config[3],rules.count(id,collected))
				for prior in index+1:
					for part in reload.stage_nodes(prior): verify(not part.visible,id+" partial reload hides removed mesh")
				reload.queue_free()
			else:
				collected.append(id)
		verify(rules.count(id,collected)==rules.PROFILES[id].size() and prop.next_reward().is_empty(),id+" complete no further materials")
		verify(prop.collision.shape!=null,id+" has solid collision during stripping")
		prop.queue_free()
		await process_frame
	verify(not rules.valid_markers(["casa_geladeira:salvage_1"]) and not rules.valid_markers(["casa_cadeira:salvage_8"]),"invalid prop progress rejected")

func test_industry_visuals()->void:
	var Visual=preload("res://actors/industry/machine_visual.gd")
	var Machine=preload("res://systems/industry/machine.gd")
	var Recipes=preload("res://systems/industry/recipes.gd")
	for kind in Recipes.KINDS:
		var visual=Visual.new()
		root.add_child(visual)
		visual.setup(kind)
		var row:Dictionary=Machine.make(kind)
		var recipe:Dictionary=Recipes.RECIPES[row.selected]
		visual.sync(row,10.0)
		verify(visual.current_state=="idle" and not visual.active_fx.visible,kind+" idle display")
		verify(Machine.push(row.input,recipe["in"]),kind+" deposit")
		visual.sync(row,10.0)
		verify(visual.current_state=="waiting" and visual.input_display.get_child_count()>0,kind+" input tray")
		verify(Machine.start(row,10.0),kind+" batch starts")
		var mid:float=10.0+recipe.time*0.5
		var frozen:Dictionary=row.duplicate(true)
		visual.sync(row,mid)
		verify(visual.current_state=="active" and visual.active_fx.visible and visual.workpiece.get_child_count()>0,kind+" processing sample and effects")
		verify(visual.progress_fill.visible and is_equal_approx(visual.progress_fill.scale.x,0.5) and "50%" in visual.status.text,kind+" exact progress display")
		var before:Transform3D=visual.moving.transform
		visual.sync(row,mid+0.13)
		verify(not before.is_equal_approx(visual.moving.transform),kind+" moving mechanism")
		verify(row==frozen,kind+" display never writes machine state")
		var restored=Visual.new()
		root.add_child(restored)
		restored.setup(kind)
		restored.sync(frozen,mid)
		verify(restored.current_state=="active" and restored.active_id==visual.active_id and is_equal_approx(restored.progress_fill.scale.x,0.5),kind+" restored active display")
		restored.queue_free()
		verify(Machine.cancel(row),kind+" cancel batch")
		visual.sync(row,mid)
		verify(visual.current_state=="waiting" and not visual.active_fx.visible and not visual.workpiece.visible,kind+" cancel stops animation")
		verify(Machine.start(row,mid) and Machine.step(row,mid+recipe.time),kind+" batch completes")
		visual.sync(row,mid+recipe.time)
		verify(visual.current_state=="ready" and visual.last_output==recipe.out and visual.output_display.get_child_count()>0,kind+" output display")
		verify(visual.find_children("*","CollisionObject3D",true,false).is_empty() and visual.find_children("*","CollisionShape3D",true,false).is_empty(),kind+" cosmetic meshes have no collision")
		row.output.clear()
		visual.sync(row,mid+recipe.time)
		verify(visual.current_state=="idle" and visual.output_display.get_child_count()==0,kind+" removing output clears tray")
		# Exercise every catalog model and every thermal type used by this machine.
		for id in Recipes.for_kind(kind):
			var batch:Dictionary=Machine.make(kind)
			var spec:Dictionary=Recipes.RECIPES[id]
			Machine.select(batch,id)
			Machine.push(batch.input,spec["in"])
			visual.sync(batch,0.0)
			verify(visual.input_display.get_child_count()==mini(3,spec["in"].size()),id+" all input samples available")
			Machine.start(batch,0.0)
			visual.sync(batch,spec.time*0.5)
			verify(visual.workpiece.get_child_count()==1,id+" active sample available")
			Machine.step(batch,spec.time)
			visual.sync(batch,spec.time)
			verify(visual.output_display.get_child_count()==mini(3,spec.out.size()),id+" output samples available")
		visual.queue_free()
	var legacy=preload("res://systems/recycling/foundry.gd").new()
	var bag=Inventory.new()
	bag.change({"wood":1,"scrap_iron":2})
	verify(legacy.start(bag,2),"quick batch starts")
	var forge=Visual.new()
	root.add_child(forge)
	forge.setup("furnace")
	var row:Dictionary=Machine.make("furnace")
	legacy.step(4.0)
	forge.sync(row,4.0,legacy)
	verify(forge.current_state=="active" and "RÁPIDO" in forge.status.text and "50%" in forge.status.text,"quick furnace shows real progress")
	legacy.step(4.0)
	forge.sync(row,8.0,legacy)
	verify(forge.current_state=="ready" and forge.last_output=={"hot_iron":2},"quick furnace hot load")
	var mold=Visual.new()
	root.add_child(mold)
	mold.setup("recycler")
	verify(legacy.mold(bag,2),"quick mold completes")
	mold.pulse_legacy_mold(8.0,2)
	mold.sync(Machine.make("recycler"),8.2,legacy)
	verify(mold.current_state=="active" and mold.active_id=="iron_bar" and "2 barra(s)" in mold.status.text,"quick mold visual pulse")
	mold.sync(Machine.make("recycler"),9.0,legacy)
	verify(mold.current_state=="idle" and mold.last_output.is_empty() and bag.amount("iron_bar")==2,"quick mold expires without fake stock")
	forge.queue_free()
	mold.queue_free()
	await process_frame

func test_station_slots()->void:
	var Machine=preload("res://systems/industry/machine.gd")
	var Recipes=preload("res://systems/industry/recipes.gd")
	var bag:=Inventory.new()
	bag.change({"scrap_iron":16,"wood":3})
	var row:=Machine.make("furnace")
	verify(Machine.deposit_slot(row,bag,1,"scrap_iron",2) and bag.slot(0).qty==12 and bag.slot(1).qty==2,"debit exact selected stack")
	verify(not Machine.deposit_slot(row,bag,1,"wood",1),"reject stale selected stack")
	var hud:=HUD.new()
	root.add_child(hud)
	for kind in Recipes.KINDS:
		var state:Dictionary=Machine.make(kind)
		hud.open_industry(state,bag,{},0.0)
		await process_frame
		var board:Control=hud.industry_board
		verify(is_instance_valid(board.progress) and board.bag_buttons.size()==bag.capacity,kind+" actual bag and progress")
		for id in Recipes.RECIPES[state.selected]["in"]:
			verify(is_instance_valid(board.find_child("Input_"+id,true,false)),kind+" required compartment "+id)
		for id in Recipes.RECIPES[state.selected].out:
			var output:Button=board.find_child("Output_"+id,true,false)
			verify(is_instance_valid(output) and output.disabled,kind+" empty output cannot collect "+id)
	# The scroll panel has no horizontal scroll; check every recipe at the
	# logical 1280x720 resolution with a larger equipped backpack.
	bag.capacity=20
	for id in Recipes.RECIPES:
		var spec:Dictionary=Recipes.RECIPES[id]
		var state:Dictionary=Machine.make(spec.kind)
		Machine.select(state,id)
		Machine.push(state.output,spec.out)
		hud.open_industry(state,bag,{"recycler":{"kind":"recycler","title":"Recicladora universal · oficina","free":40}},0.0)
		await process_frame
		await process_frame
		verify(hud.industry_board.get_combined_minimum_size().x<=860.0,id+" station fits panel width")
	hud.queue_free()
	await process_frame

func run()->void:
	await test_station_slots()
	await test_industry_visuals()
	var old_fleet:Dictionary={}
	for id in Data.LEGACY_IDS: old_fleet[id]=Data.create(id,Vector3.ZERO)
	verify(Data.valid(old_fleet),"legacy three-car saves accepted")
	for id in ["sedan_ready","pickup_ready","sedan_dry","pickup_dry"]:
		var row:=Data.create(id,Vector3.ZERO)
		if id.ends_with("_ready"): verify(Data.can_start(row),id+" ready to start")
		else:
			verify(Data.start_issues(row)==["Sem combustível"],id+" fuel is only fault")
			row.fuel=25.0
			verify(Data.can_start(row),id+" starts after refuel")
	await test_prop_salvage()
	await test_part_transfer_and_build()
	await test_inspection()
	await test_repair_performance()
	await test_upgrades()
	await test_finish_and_details()
	for id in Data.LEGACY_IDS:
		var row:=Data.create(id,Vector3.ZERO)
		var car:=Vehicle.new()
		root.add_child(car)
		car.setup(id,row)
		for name in ["Body","Hood","Tailgate","Interior","Door_L","Door_R","Wheel_FL","Wheel_FR","Wheel_RL","Wheel_RR","Headlights","Taillights"]:
			verify(is_instance_valid(car.art.find_child(name,true,false)),id+" part "+name)
		verify(car.toggle_panel("Hood"),"hood opens")
		verify(car.opened.Hood,"hinge state")
		verify(car.toggle_panel("Tailgate"),"tailgate opens")
		await create_timer(0.45).timeout
		var angle:float=car.art.find_child("Tailgate",true,false).rotation_degrees.x
		verify(absf(angle-(-90.0 if row.kind=="pickup" else 75.0))<0.1,"model-specific hinge angle")
		var bag:=Inventory.new()
		var cargo:=Inventory.new()
		verify(Data.service(row,cargo,bag,"strip","tire_fl"),"remove tire "+id)
		car.refresh_parts()
		verify(not car.art.find_child("Wheel_FL",true,false).visible and car.art.find_child("Wheel_FR",true,false).visible,"only removed wheel hidden")
		verify(not Data.service(row,cargo,bag,"strip","tire_fl"),"no duplicate tire")
		bag.change({"vehicle_tire":1})
		verify(Data.service(row,cargo,bag,"replace","tire_fl"),"install tire")
		car.refresh_parts()
		verify(car.art.find_child("Wheel_FL",true,false).visible,"replacement visible")
		verify(Data.service(row,cargo,bag,"strip","doors"),"remove doors")
		car.refresh_parts()
		verify(not car.art.find_child("Door_L",true,false).visible and not car.art.find_child("Door_R",true,false).visible,"doors disappear")
		verify(Data.service(row,cargo,bag,"strip","hood") and not row.panels.hood,"hood removed persistently")
		car.refresh_parts()
		verify(not car.art.find_child("Hood",true,false).visible,"hood mesh hidden")
		bag.change({"iron_plate":1})
		verify(Data.service(row,cargo,bag,"replace_panel","hood") and row.panels.hood and bag.amount("iron_plate")==0,"replace hood")
		car.refresh_parts()
		verify(car.art.find_child("Hood",true,false).visible,"hood visible again")
		var original:Mesh=car.original_body
		car.apply_impact(0,0,0,10,Vector3(0,0,1))
		verify(row.dents[3]>0.0 and car.art.find_child("Body",true,false).mesh!=original,"independent dent mesh")
		row.components.tire_fl=1.0
		var detached_count:=root.get_child_count()
		car.apply_impact(0,0,0,12,Vector3(1,0,0))
		verify(row.components.tire_fl==0.0 and root.get_child_count()>detached_count,"impact releases rigid body")
		row.components.chassis=1.0
		car.apply_impact(0,0,0,12,Vector3(0,0,1))
		verify(row.components.chassis==0.0 and row.fuel==0.0 and not Data.can_start(row) and car.wreck_visual,"wreck cannot start")
		verify(Fire.burning(row) and is_instance_valid(car.fire_art),"continuous fire created")
		var burnt:StandardMaterial3D=car.art.find_child("Body",true,false).get_active_material(0)
		verify(burnt!=null and burnt.albedo_color.r<0.3,"charred body material applied")
		verify(not Data.service(row,cargo,bag,"strip","hood") and Data.strip_reward(row,"hood")=="","burning car cannot dismantle")
		verify(not Data.service(row,cargo,bag,"extinguish"),"extinguisher required")
		var before_fire:float=row.fire_remaining
		verify(Fire.step(row,5.0)==5.0 and row.fire_remaining==before_fire-5.0,"fire burns in game time")
		if id=="sedan_0":
			bag.change({"fire_extinguisher":1})
			verify(Data.service(row,cargo,bag,"extinguish") and bag.amount("fire_extinguisher")==0 and bag.amount("scrap_steel")==1,"extinguisher consumed and cylinder recovered")
		else:
			Fire.step(row,60)
		car.refresh_fire()
		verify(not Fire.burning(row) and not is_instance_valid(car.fire_art),"fire stops and wreck released")
		verify(not Data.service(row,cargo,bag,"repair","chassis"),"destroyed chassis irreparable")
		var radiator:float=row.components.radiator
		if radiator>0.0:
			verify(Data.service(row,cargo,bag,"recover_part","radiator") and row.components.radiator==0.0,"cooled wreck yields surviving radiator")
			verify(bag.slot(bag.best_usable_slot("used_vehicle_radiator")).condition==roundi(radiator*100),"wreck part keeps wear")
			verify(not Data.service(row,cargo,bag,"recover_part","radiator"),"wreck part cannot be recovered twice")

		verify(not Data.service(row,cargo,bag,"scrap"),"wreck shell blocked until remaining parts removed")
		for key in Data.STRIP_OUTPUT.keys()+Data.PANEL_PARTS.keys():
			if Data.strip_reward(row,key)!="":
				verify(Data.service(row,cargo,bag,"strip",key),"wreck component removed "+key)
		verify(Data.wreck_parts_remaining(row)==0 and Data.service(row,cargo,bag,"scrap") and row.scrapped,"wreck can be scrapped after gradual removal")
		car.queue_free()
	var parts:Array=[Salvage.marker("carro_sucata",0),Salvage.marker("carro_sucata",1)]
	var donor:=Donor.new()
	root.add_child(donor)
	donor.setup(Data.model_path("sedan_1"),Salvage.count("carro_sucata",parts),6)
	verify(donor.progress==2 and not donor.art.find_child("Wheel_FL",true,false).visible and not donor.art.find_child("Wheel_FR",true,false).visible,"partial donor model restored")
	verify(donor.art.find_child("Wheel_RL",true,false).visible,"remaining part still visible")
	for metal in range(4,8):
		var total:=0
		for index in Salvage.STEPS.size():
			total+=int(Salvage.reward(index,metal).get("scrap_iron",0))
		verify(total==metal,"original donor metal budget preserved")
	verify(Salvage.count("carro_sucata",["carro_sucata"])==9,"legacy collected car stays gone")
	donor.queue_free()
	var region:=Region.new()
	root.add_child(region)
	region.spawn_donor("carro_sucata","DonorTest",Data.model_path("sedan_1"),Vector3.ZERO,0.0,6)
	var full:=Inventory.new()
	full.capacity=1
	full.change({"wood":1})
	verify(region.strip_donor("carro_sucata",full).is_empty() and region.targets.carro_sucata.progress==0 and region.collected.is_empty(),"full inventory preserves donor")
	full.change({"wood":-1})
	verify(not region.strip_donor("carro_sucata",full).is_empty() and region.targets.carro_sucata.progress==1,"take first donor part")
	verify(region.state_snapshot().collected.has(Salvage.marker("carro_sucata",0)),"partial progress enters regional snapshot")
	region.queue_free()
	var wreck:=Data.create("sedan_0",Vector3.ZERO)
	wreck.components.chassis=0.0
	var hud:=HUD.new()
	root.add_child(hud)
	var bag:=Inventory.new()
	var cargo:=Inventory.new()
	Fire.ignite(wreck)
	hud.open_vehicle(wreck,cargo,bag)
	verify(hud.heading.text=="Veículo em chamas","burning HUD")
	var extinguisher_button:Button
	for button in hud.list.find_children("*","Button",true,false):
		if button.text=="Usar extintor": extinguisher_button=button
	verify(is_instance_valid(extinguisher_button) and extinguisher_button.disabled,"no extinguisher disables action")
	Fire.step(wreck,60.0)
	hud.open_vehicle(wreck,cargo,bag)
	verify(hud.heading.text=="Carcaça destruída","dedicated wreck panel")
	var final_button:Button
	var enter_found:=false
	for button in hud.list.find_children("*","Button",true,false):
		if button.text=="Desmontar definitivamente…": final_button=button
		if button.text=="Entrar no veículo": enter_found=true
	verify(is_instance_valid(final_button) and final_button.disabled and not enter_found,"wreck UI blocks premature shell and entry")
	for key in Data.STRIP_OUTPUT.keys()+Data.PANEL_PARTS.keys(): Data.mark_removed(wreck,key)
	hud.open_vehicle(wreck,cargo,bag)
	for button in hud.list.find_children("*","Button",true,false):
		if button.text=="Desmontar definitivamente…": final_button=button
	verify(is_instance_valid(final_button) and final_button.disabled,"wreck still requires equipped wrench")
	hud.vehicle_tool_ready=true
	hud.open_vehicle(wreck,cargo,bag)
	for button in hud.list.find_children("*","Button",true,false):
		if button.text=="Desmontar definitivamente…": final_button=button
	verify(is_instance_valid(final_button) and not final_button.disabled,"wreck shell enabled after parts removed with tool")
	hud.queue_free()
	var burning:=Data.create("sedan_0",Vector3.ZERO)
	burning.components.chassis=0.0
	Fire.ignite(burning)
	var fleet:=Fleet.new()
	root.add_child(fleet)
	fleet.records={"sedan_0":burning}
	fleet.blast_queue.append(Vector3(0,0.7,0))
	var hazard:=fleet.step_fire(1.0,Vector3(0,0.7,0))
	verify(hazard.blast==24.0 and hazard.heat==4.0,"nearby player receives blast and heat")
	var needs:=Needs.new()
	needs.receive_heat(hazard.blast+hazard.heat)
	verify(needs.hp==72.0 and needs.wound_state.get("wounds",{}).is_empty(),"thermal damage does not cause cutting wounds")
	hazard=fleet.step_fire(1.0,Vector3(20,0,0))
	verify(hazard.blast==0.0 and hazard.heat==0.0,"blast one-shot and distant player safe")
	verify(fleet.fire_near(Vector3.ZERO),"burning vehicle blocks rest")
	fleet.step_fire(60.0,Vector3(20,0,0))
	verify(not fleet.fire_near(Vector3.ZERO),"offscreen fire expires")
	fleet.queue_free()
	var records:Dictionary={}
	for id in Data.LEGACY_IDS:
		records[id]=Data.create(id,Vector3.ZERO)
		records[id].erase("panels")
		records[id].erase("dents")
		records[id].erase("fire_remaining")
	verify(Data.valid(records),"old saves without optional fields accepted")
	records.sedan_0.panels={"hood":false,"tailgate":true}
	records.sedan_0.dents=[0.5,0.0,0.2,0.0]
	verify(Data.valid(records),"new panels and dents accepted")
	records.sedan_0.dents[0]=2
	verify(not Data.valid(records),"invalid dent rejected")
	records.sedan_0.dents[0]=0.5
	records.sedan_0.panels.hood="bad"
	verify(not Data.valid(records),"invalid panel rejected")
	records.sedan_0.panels.hood=false
	records.sedan_0.fire_remaining=20.0
	verify(not Data.valid(records),"healthy vehicle cannot have active wreck fire")
	records.sedan_0.components.chassis=0.0
	records.sedan_0.fuel=0.0
	verify(Data.valid(records),"saved burning wreck accepted")
	var reload:=Vehicle.new()
	root.add_child(reload)
	reload.setup("sedan_0",records.sedan_0)
	verify(is_instance_valid(reload.fire_art),"fire visual restored after reload")
	reload.queue_free()
	await process_frame
	print("Modular vehicles: %d checks, %d failures."%[checks,failures])
	quit(failures!=0)
