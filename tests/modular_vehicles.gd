extends SceneTree
const Data=preload("res://systems/vehicles/vehicle_data.gd")
const Vehicle=preload("res://actors/vehicles/vehicle.gd")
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
func run()->void:
	for id in Data.IDS:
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
		verify(not Data.service(row,cargo,bag,"repair","chassis"),"destroyed chassis irreparable")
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
	verify(is_instance_valid(final_button) and not final_button.disabled,"wreck shell enabled after parts removed")
	hud.queue_free()
	var records:Dictionary={}
	for id in Data.IDS:
		records[id]=Data.create(id,Vector3.ZERO)
		records[id].erase("panels")
		records[id].erase("dents")
	verify(Data.valid(records),"old saves without optional fields accepted")
	records.sedan_0.panels={"hood":false,"tailgate":true}
	records.sedan_0.dents=[0.5,0.0,0.2,0.0]
	verify(Data.valid(records),"new panels and dents accepted")
	records.sedan_0.dents[0]=2
	verify(not Data.valid(records),"invalid dent rejected")
	records.sedan_0.dents[0]=0.5
	records.sedan_0.panels.hood="bad"
	verify(not Data.valid(records),"invalid panel rejected")
	await process_frame
	print("Modular vehicles: %d checks, %d failures."%[checks,failures])
	quit(failures!=0)
