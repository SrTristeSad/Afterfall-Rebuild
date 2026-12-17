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
		car.queue_free()
	await process_frame
	print("Modular vehicles: %d checks, %d failures."%[checks,failures])
	quit(failures!=0)
