extends Node3D
const Data=preload("res://systems/vehicles/vehicle_data.gd")
const Car=preload("res://actors/vehicles/vehicle.gd")
const Inventory=preload("res://systems/inventory/inventory.gd")
const Layout=preload("res://systems/world/world_layout.gd")
var records:Dictionary={}
var cars:Dictionary={}
var cargo:Dictionary={}
var stream:Node3D

func setup(world_stream:Node3D,stored:Dictionary)->void:
	stream=world_stream
	records=stored.duplicate(true)
	if records.is_empty():
		var sites=[Vector2(3.2,-30),Vector2(3.2,274),Vector2(247.2,-30)]
		for i in Data.IDS.size():
			var at:Vector2=sites[i]
			# Keep the roadside position dry for every seed.
			for offset in [0,8,-8,16,-16,24,-24,32,-32]:
				if stream.profile.height_at(at.x,sites[i].y+offset)>0.45:
					at.y=sites[i].y+offset
					break
			var p:Vector3=stream.ground_at(at.x,at.y)
			records[Data.IDS[i]]=Data.create(Data.IDS[i],p+Vector3.UP*0.04)
	for id in records:
		var inv:=Inventory.new()
		inv.capacity=Data.capacity(records[id])
		inv.restore_slots(records[id].cargo)
		cargo[id]=inv
	reconcile()

func reconcile(driver:String="")->void:
	for id in records:
		var row:Dictionary=records[id]
		var coord:=Layout.coord_for(row.position[0],row.position[2])
		var wanted:bool=not row.scrapped and (id==driver or stream.regions.has(coord))
		if wanted and not cars.has(id):
			var car:=Car.new()
			add_child(car)
			car.setup(id,row)
			car.terrain_surface=stream
			cars[id]=car
		elif not wanted and cars.has(id):
			var car:Node3D=cars[id]
			if not row.scrapped: car.capture()
			cars.erase(id)
			remove_child(car)
			car.queue_free()

func snapshot()->Dictionary:
	for id in cars:
		cars[id].capture()
	for id in records:
		records[id].cargo=cargo[id].slots_snapshot()
	return records.duplicate(true)
