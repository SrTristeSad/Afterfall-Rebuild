extends SceneTree
const Data=preload("res://systems/vehicles/vehicle_data.gd")
const Vehicle=preload("res://actors/vehicles/vehicle.gd")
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
		verify(Data.service(row,cargo,bag,"scrap") and row.scrapped,"wreck can be scrapped")
		car.queue_free()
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
