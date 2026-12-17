extends SceneTree
const Profile=preload("res://systems/world/world_terrain.gd")
const Region=preload("res://systems/world/region.gd")
const Fleet=preload("res://systems/vehicles/vehicle_fleet.gd")
const Data=preload("res://systems/vehicles/vehicle_data.gd")
const Salvage=preload("res://systems/recycling/prop_salvage.gd")
const Inventory=preload("res://systems/inventory/inventory.gd")
const Save=preload("res://core/persistence/save_store.gd")
var failures:=0
var checks:=0
func verify(value:bool,message:String)->void:
	checks+=1
	if not value:
		failures+=1
		push_error(message)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	# Real regional spawning, not only recipe fixtures.
	var Stream=preload("res://systems/world/world_stream.gd")
	var stream=Stream.new()
	root.add_child(stream)
	stream.setup(638412,{},Vector3.ZERO)
	var region:Node3D=stream.regions[Vector2i.ZERO]
	var sources:Dictionary={}
	for id in region.targets.keys():
		if not id.begins_with("salvage_"): continue
		var bag:=Inventory.new()
		var count:int=Salvage.PROFILES[id].size()
		for stage in count:
			var reward:Dictionary=region.strip_prop(id,bag)
			verify(not reward.is_empty(),id+" stage recovers material")
			for item in reward: sources[item]=true
		verify(not region.targets.has(id) and region.strip_prop(id,bag).is_empty(),id+" disappears permanently")
	for item in ["scrap_iron","scrap_steel","scrap_aluminum","scrap_copper","scrap_glass","scrap_plastic","cloth","wood","salvaged_appliance","salvaged_electronics","salvaged_motor","salvaged_tire","recovered_rubble"]:
		verify(sources.has(item),"origin has actual "+item)
	var saved:Dictionary=region.state_snapshot()
	verify(Save.valid_region_state(saved),"collected road salvage validates")
	stream.unload_region(Vector2i.ZERO)
	stream.load_region(Vector2i.ZERO)
	region=stream.regions[Vector2i.ZERO]
	var restocked:=false
	for id in region.targets:
		if id.begins_with("salvage_"): restocked=true
	verify(not restocked,"fully dismantled props absent after streaming reload")
	var fleet:=Fleet.new()
	root.add_child(fleet)
	var old:Dictionary={}
	for id in Data.LEGACY_IDS: old[id]=Data.create(id,Vector3(3,1,-30))
	fleet.setup(stream,old)
	verify(fleet.records.size()==7 and Data.valid(fleet.snapshot()),"legacy save receives four new cars")
	var car:Node3D=fleet.cars.get("sedan_ready")
	verify(is_instance_valid(car) and car.toggle_engine(),"ready vehicle instantiated and starts")
	if is_instance_valid(car): car.stop()
	for id in ["sedan_dry","pickup_dry"]:
		var row:Dictionary=fleet.records[id]
		verify(Data.start_issues(row)==["Sem combustível"],id+" requires only fuel")
		var bag:=Inventory.new()
		bag.change({"fuel_can":1})
		verify(Data.service(row,fleet.cargo[id],bag,"refuel") and Data.can_start(row),id+" starts after actual refueling transaction")
	verify(region.threats.is_empty(),"safe origin")
	stream.set_focus(Vector3(0,0,244))
	var hazard:Node3D=stream.regions[Vector2i(0,1)]
	verify(hazard.threats.size()>=2,"multiple infected in populated sector")
	if hazard.threats.has("zombie_1"):
		var zombie:Node3D=hazard.threats.zombie_1
		zombie.take_hit(8)
		var state:Dictionary=hazard.state_snapshot()
		verify(state.extra_threats.zombie_1.hp==46 and Save.valid_region_state(state),"independent secondary infected save")
		stream.unload_region(Vector2i(0,1))
		stream.load_region(Vector2i(0,1))
		hazard=stream.regions[Vector2i(0,1)]
		verify(hazard.threats.zombie_1.hp==46,"secondary injury survives actual region reload")
		hazard.remove_threat("zombie_1")
		verify(hazard.collected.has("zombie_1") and not hazard.threats.has("zombie_1"),"kill persists independently")
		stream.unload_region(Vector2i(0,1))
		stream.load_region(Vector2i(0,1))
		verify(not stream.regions[Vector2i(0,1)].threats.has("zombie_1"),"defeated secondary never respawns")
	print("Salvage world: %d checks, %d failures."%[checks,failures])
	quit(1 if failures else 0)
