extends Node3D
const Fire=preload("res://systems/vehicles/vehicle_fire.gd")
var blast_queue:Array[Vector3]=[]
const Data=preload("res://systems/vehicles/vehicle_data.gd")
const Car=preload("res://actors/vehicles/vehicle.gd")
const Inventory=preload("res://systems/inventory/inventory.gd")
const Layout=preload("res://systems/world/world_layout.gd")
var records:Dictionary={}
var cars:Dictionary={}
var cargo:Dictionary={}
var stream:Node3D
var planned_regions:Dictionary={}

func setup(world_stream:Node3D,stored:Dictionary)->void:
	stream=world_stream
	planned_regions.clear()
	records=stored.duplicate(true)
	# Existing records (including scrapped vehicles) are never recreated.
	var sites=[Vector2(3.2,-30),Vector2(3.2,274),Vector2(247.2,-30),Vector2(-3.2,-76),Vector2(-240.8,-89),Vector2(3.2,-310),Vector2(247.2,-89)]
	for i in Data.IDS.size():
		if records.has(Data.IDS[i]): continue
		var at:Vector2=sites[i]
		for offset in [0,8,-8,16,-16,24,-24,32,-32,40,-40,48,-48]:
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

func ensure_region_fleet()->void:
	# Only the streamed regions generate new persistent cars. Saved vehicles
	# retain their exact position, even if driven into another region.
	for coord in stream.regions:
		if planned_regions.has(coord): continue
		var region:Node3D=stream.regions[coord]
		planned_regions[coord]=true
		for entry in region.population.cars:
			var id:=Data.field_id(coord,entry.slot)
			if records.has(id): continue
			var point:Vector2=entry.at
			var at:Vector3=region.to_global(region.ground_at(point.x,point.y))+Vector3.UP*0.04
			# Older saves may contain player buildings or a parked car on this
			# newly introduced shoulder. Suppress the spawn permanently.
			var occupied:bool=region.population_building_near(point,3.2)
			for existing in records.values():
				if not existing.scrapped and Vector2(existing.position[0],existing.position[2]).distance_to(Vector2(at.x,at.z))<5.5:
					occupied=true
					break
			var row:=Data.create_field(id,at,entry)
			if occupied:
				row.scrapped=true
				row.fuel=0.0
			records[id]=row
			var inv:=Inventory.new()
			inv.capacity=Data.capacity(row)
			inv.restore_slots(row.cargo)
			cargo[id]=inv

func reconcile(driver:String="")->void:
	ensure_region_fleet()
	for id in records:
		var row:Dictionary=records[id]
		var coord:=Layout.coord_for(row.position[0],row.position[2])
		var wanted:bool=not row.scrapped and (id==driver or stream.regions.has(coord))
		if wanted and not cars.has(id):
			var car:=Car.new()
			add_child(car)
			car.setup(id,row)
			car.terrain_surface=stream
			car.part_broken.connect(_broken_part)
			car.exploded.connect(_exploded)
			cars[id]=car
		elif not wanted and cars.has(id):
			var car:Node3D=cars[id]
			if not row.scrapped: car.capture()
			cars.erase(id)
			remove_child(car)
			car.queue_free()

func placement_reason(at:Vector3,yaw:float)->String:
	if Data.next_built_id(records)=="": return "Limite de chassis construídos atingido."
	if not at.is_finite() or absf(at.x)>Layout.EDGE-4.0 or absf(at.z)>Layout.EDGE-4.0: return "Fora do mundo."
	var basis:=Basis(Vector3.UP,yaw)
	var low:=INF
	var high:=-INF
	for local in [Vector3.ZERO,Vector3(-1.1,0,-2.2),Vector3(1.1,0,-2.2),Vector3(-1.1,0,2.2),Vector3(1.1,0,2.2)]:
		var point:Vector3=at+basis*local
		var h:float=stream.profile.height_at(point.x,point.z)
		low=minf(low,h)
		high=maxf(high,h)
	if low<0.20 or high-low>0.45: return "Escolha terreno seco e aproximadamente plano."
	if absf(at.y-stream.profile.height_at(at.x,at.z))>0.35: return "Posicione diretamente sobre o solo."
	var shape:=BoxShape3D.new()
	shape.size=Vector3(2.16,1.5,4.35)
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=shape
	query.transform=Transform3D(basis,at+Vector3.UP*1.02)
	query.collision_mask=1|4
	if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty(): return "Espaço ocupado."
	if not stream.regions.has(Layout.coord_for(at.x,at.z)): return "Setor não carregado."
	return ""

func place_chassis(at:Vector3,yaw:float,bag:RefCounted)->String:
	if placement_reason(at,yaw)!="" or not bag.change({"vehicle_chassis":-1},false): return ""
	var id:=Data.next_built_id(records)
	if not bag.change({"vehicle_chassis":-1}): return ""
	records[id]=Data.create_chassis(id,at+Vector3.UP*0.04,yaw)
	var inv:=Inventory.new()
	inv.capacity=Data.capacity(records[id])
	cargo[id]=inv
	reconcile()
	return id

func snapshot()->Dictionary:
	for id in cars:
		cars[id].capture()
	for id in records:
		records[id].cargo=cargo[id].slots_snapshot()
	return records.duplicate(true)

## Material is the persistent pickup, not the short-lived rigid-body visual.
func place_recovered(car:Node3D,item:String)->bool:
	for local in [Vector3(car.dimensions.x*0.5+1.1,0,0),Vector3(-car.dimensions.x*0.5-1.1,0,0),Vector3(0,0,car.dimensions.z*0.5+1.1),Vector3(0,0,-car.dimensions.z*0.5-1.1),Vector3(car.dimensions.x*0.5+1.1,0,1.5),Vector3(-car.dimensions.x*0.5-1.1,0,1.5)]:
		var point:Vector3=car.global_position+car.global_transform.basis*local
		var coord:=Layout.coord_for(point.x,point.z)
		var owner:Node3D=stream.regions.get(coord)
		if not is_instance_valid(owner): continue
		var ray:=PhysicsRayQueryParameters3D.create(point+Vector3.UP*2.5,point-Vector3.UP*3,1,[car.get_rid()])
		var hit:=car.get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty() or hit.normal.y<0.65 or hit.position.y<-0.08: continue
		var at:Vector3=owner.to_local(hit.position+Vector3.UP*0.04)
		var free:=true
		for drop in owner.storage.drops.values():
			var pos:Array=drop.position
			if at.distance_to(Vector3(pos[0],pos[1],pos[2]))<0.55: free=false
		if not free: continue
		var key:String=owner.storage.add_drop(item,1,at)
		if key!="":
			owner.spawn_drop(key)
			return true
	return false

func strip_to_ground(id:String,key:String)->bool:
	if not cars.has(id): return false
	var car:Node3D=cars[id]
	var row:Dictionary=records[id]
	var item:=Data.strip_reward(row,key)
	if item=="" or not place_recovered(car,item): return false
	car.detach_visual(key)
	Data.mark_removed(row,key)
	car.refresh_parts()
	return true

func _broken_part(car:Node3D,_key:String,item:String)->void:
	# An impact may destroy materials if the area cannot accept a pickup.
	place_recovered(car,item)

func _exploded(car:Node3D)->void:
	blast_queue.append(car.global_position+Vector3.UP*0.7)

func fire_near(point:Vector3,radius:float=6.0)->bool:
	for row in records.values():
		if Fire.burning(row) and point.distance_to(Vector3(row.position[0],row.position[1],row.position[2]))<radius:
			return true
	return false

func step_fire(dt:float,point:Vector3)->Dictionary:
	var blast:=0.0
	for origin in blast_queue:
		blast+=Fire.blast_damage(point.distance_to(origin))
	blast_queue.clear()
	var heat:=0.0
	for id in records:
		var row:Dictionary=records[id]
		if not Fire.burning(row): continue
		var active:=Fire.step(row,dt)
		var origin:=Vector3(row.position[0],row.position[1]+0.7,row.position[2])
		heat+=Fire.heat_damage(point.distance_to(origin),active)
		if cars.has(id): cars[id].refresh_fire()
	return {"blast":blast,"heat":heat}
