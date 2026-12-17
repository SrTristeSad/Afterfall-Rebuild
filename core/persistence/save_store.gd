extends RefCounted
const FORMAT := 12
const Population=preload("res://systems/world/population_plan.gd")
const Woodland=preload("res://systems/ecosystem/woodland.gd")
const Vehicles=preload("res://systems/vehicles/vehicle_data.gd")
const Network=preload("res://systems/automation/network.gd")
const Machine=preload("res://systems/industry/machine.gd")
const Recipes=preload("res://systems/industry/recipes.gd")
const Farm=preload("res://systems/agriculture/farm.gd")
const Fish=preload("res://systems/ecosystem/fish_stock.gd")
const Equipment = preload("res://systems/inventory/equipment.gd")
const Sites = preload("res://systems/world/exploration_sites.gd")
const Storage = preload("res://systems/inventory/regional_storage.gd")
const Layout = preload("res://systems/world/world_layout.gd")
static var directory: String = "user://worlds"
const Inventory = preload("res://systems/inventory/inventory.gd")
const Needs = preload("res://systems/survival/needs.gd")
const Build=preload("res://systems/construction/build_layout.gd")
const Kitchen=preload("res://systems/food/kitchen.gd")
const Foundry = preload("res://systems/recycling/foundry.gd")

static func path_for(seed_value: int) -> String:
	return directory.path_join("world_%d.json" % seed_value)

static func list_worlds() -> Array[int]:
	var result: Array[int] = []
	var dir := DirAccess.open(directory)
	if dir == null:
		return result
	for file in dir.get_files():
		var bare := file.trim_prefix("world_").trim_suffix(".json").trim_suffix(".bak")
		if file.begins_with("world_") and file.ends_with(".json") and bare.is_valid_int():
			if not read(bare.to_int()).is_empty():
				result.append(bare.to_int())
		elif file.begins_with("world_") and file.ends_with(".json.bak"):
			var backup_seed := file.trim_prefix("world_").trim_suffix(".json.bak")
			if backup_seed.is_valid_int() and not result.has(backup_seed.to_int()) and not read(backup_seed.to_int()).is_empty():
				result.append(backup_seed.to_int())
	var unique: Array[int] = []
	for seed_value in result:
		if not unique.has(seed_value):
			unique.append(seed_value)
	unique.sort()
	return unique

static func valid_region_state(value: Variant,elapsed:float=0.0,sector:String="0,0") -> bool:
	if not value is Dictionary or not value.get("door_open",false) is bool:
		return false
	var collected: Variant=value.get("collected")
	if not collected is Array or collected.size()>1000:
		return false
	var seen: Dictionary={}
	for id in collected:
		if not id is String or id.is_empty() or id.length()>80 or seen.has(id):
			return false
		seen[id]=true
	if not preload("res://systems/recycling/prop_salvage.gd").valid_markers(collected): return false
	var extra:Variant=value.get("extra_threats",{})
	if not extra is Dictionary or extra.size()>Population.MAX_THREATS-1: return false
	var threats:Dictionary=extra.duplicate()
	for id in extra:
		if not id is String or id=="zombie_0" or not Population.valid_infected_id(id): return false
	if value.has("threat"): threats["zombie_0"]=value.threat
	for id in threats:
		var threat:Variant=threats[id]
		if not threat is Dictionary or seen.has(id): return false
		var hp:Variant=threat.get("hp")
		if not Farm.number(hp,1,54) or hp!=floorf(float(hp)): return false
		var pos:Variant=threat.get("position")
		if not pos is Array or pos.size()!=3: return false
		if not Farm.number(pos[0],-Layout.HALF,Layout.HALF) or not Farm.number(pos[2],-Layout.HALF,Layout.HALF) or not Farm.number(pos[1],-10,75): return false
	if not Farm.valid(value.get("plots",{}),elapsed) or not Fish.valid(value.get("fish_cells",{}),elapsed):
		return false
	if not Woodland.valid(value.get("woodland",Woodland.initial()),elapsed):
		return false
	for id in value.get("woodland",Woodland.initial()).trees:
		if seen.has(id):
			return false
	var growth:Variant=value.get("regrowth",{})
	if not growth is Dictionary or growth.size()>400:
		return false
	for id in growth:
		var row:Variant=growth[id]
		if not id is String or (not id.begins_with("tree_") and not id.begins_with("wildtree_")) or id.length()>36 or not seen.has(id) or not row is Dictionary:
			return false
		if not Farm.number(row.get("x"),-110.0,110.0) or not Farm.number(row.get("z"),-110.0,110.0) or not Farm.number(row.get("ready"),0.0,elapsed+400000.0):
			return false
	if value.has("animal"):
		var animal:Variant=value.animal
		if not animal is Dictionary or not Farm.number(animal.get("wait"),0.0,elapsed+2160.1):
			return false
		if animal.wait==0.0:
			if not Farm.integer(animal.get("hp"),0,24) or not animal.get("position") is Array or animal.position.size()!=3:
				return false
			if not Farm.number(animal.position[0],-122.0,122.0) or not Farm.number(animal.position[1],-1.0,50.0) or not Farm.number(animal.position[2],-122.0,122.0):
				return false
	var buildings:Variant=value.get("buildings",{})
	if not Build.valid_records(buildings):
		return false
	var machines:Variant=value.get("machines",{})
	if not machines is Dictionary or machines.size()>Machine.MAX_MACHINES:
		return false
	for id in machines:
		var kind:String=""
		if sector=="0,0" and id in ["furnace","recycler"]:
			kind=id
		elif buildings.has(id):
			kind=buildings[id].kind
		if not Machine.valid(machines[id],kind,elapsed):
			return false
	for id in buildings:
		if buildings[id].kind in Recipes.KINDS and not machines.has(id):
			return false
	if not Network.valid(value.get("network",Network.initial()),buildings,machines,elapsed,sector):
		return false
	var containers:Variant=value.get("containers",{})
	if not containers is Dictionary:
		return false
	for id in containers:
		if str(id).begins_with("build_") and (not buildings.has(id) or buildings[id].kind!="chest"):
			return false
	return Storage.valid_containers(value.get("containers",{})) and Storage.valid_slot_overrides(value.get("container_slots",{}),value.get("containers",{})) and Storage.valid_drops(value.get("drops",{}),Layout.HALF)

static func validate(data: Variant, seed_value: int) -> bool:
	if not data is Dictionary or data.get("seed") != seed_value:
		return false
	var format: Variant=data.get("format")
	if format != 1 and format != 2 and format != 3 and format != 4 and format != 5 and format != 6 and format != 7 and format != 8 and format != 9 and format != 10 and format != 11 and format != FORMAT:
		return false
	var pos: Variant = data.get("position")
	if not pos is Array or pos.size() != 3:
		return false
	for n in pos:
		if not (n is int or n is float) or not is_finite(float(n)):
			return false
	var edge := 121.0 if format==1 else Layout.EDGE
	if absf(float(pos[0]))>edge or absf(float(pos[2]))>edge or float(pos[1])<-10 or float(pos[1])>75:
		return false
	if format>=11 and not Vehicles.valid(data.get("vehicles",{}),data.get("driven_vehicle",""),pos):
		return false
	var elapsed: Variant = data.get("elapsed")
	if not (elapsed is int or elapsed is float) or not is_finite(float(elapsed)) or float(elapsed)<0:
		return false
	if format==1:
		if not valid_region_state({"collected":data.get("collected"),"door_open":data.get("door_open",false)}):
			return false
	else:
		var states: Variant=data.get("regions")
		if not states is Dictionary or states.size()>Layout.MAX_REGIONS:
			return false
		for key in states:
			if not key is String or not Layout.inside(Layout.coord_from_key(key)) or not valid_region_state(states[key],float(elapsed),key):
				return false
	var visited: Variant=data.get("visited",{})
	if not visited is Dictionary or visited.size()>Layout.MAX_REGIONS:
		return false
	for key in visited:
		if not key is String or not Layout.inside(Layout.coord_from_key(key)) or not visited[key] is String or (visited[key]!="" and not Sites.TYPES.has(visited[key])):
			return false
	if not data.get("inventory") is Dictionary:
		return false
	var inv:=Inventory.new()
	if format>=4:
		if not data.get("equipment") is Dictionary:
			return false
		inv.capacity=Equipment.expected_capacity(data.equipment)
	if not inv.restore(data.inventory):
		return false
	if format>=4:
		var expected:=inv.contents
		if not inv.restore_slots(data.get("inventory_slots")) or inv.contents!=expected or not Equipment.new().restore(data.equipment,inv):
			return false
	if format>=6:
		if not data.get("needs") is Dictionary:
			return false
		for key in ["oxygen","wetness","body_temperature","sleep_debt"]:
			if not data.needs.has(key):
				return false
	if format>=6 and not Kitchen.new().restore(data.get("kitchen")):
		return false
	return data.get("needs") is Dictionary and Needs.new().restore(data.needs) and data.get("foundry") is Dictionary and Foundry.new().restore(data.foundry)

static func upgrade(data: Dictionary) -> Dictionary:
	if data.get("format")==FORMAT:
		return data
	var result:=data.duplicate(true)
	result.format=FORMAT
	result.vehicles=result.get("vehicles",{})
	result.driven_vehicle=result.get("driven_vehicle","")
	if data.get("format")==1:
		result.regions={"0,0":{"collected":data.get("collected",[]).duplicate(),"door_open":data.get("door_open",false)}}
		result.erase("collected")
		result.erase("door_open")
	result.visited=result.get("visited",{})
	for key in result.regions:
		result.regions[key]["containers"]=result.regions[key].get("containers",{})
		result.regions[key]["drops"]=result.regions[key].get("drops",{})
		result.regions[key]["container_slots"]=result.regions[key].get("container_slots",{})
		result.regions[key]["buildings"]=result.regions[key].get("buildings",{})
		result.regions[key]["network"]=result.regions[key].get("network",Network.initial())
		result.regions[key]["woodland"]=result.regions[key].get("woodland",Woodland.initial())
		for field in ["plots","fish_cells","regrowth","machines"]:
			result.regions[key][field]=result.regions[key].get(field,{})
	var inv:=Inventory.new()
	var eq:=Equipment.new()
	if data.get("format")>=4:
		inv.capacity=Equipment.expected_capacity(data.equipment)
		inv.restore_slots(data.inventory_slots)
		eq.restore(data.equipment,inv)
	else:
		inv.restore(result.inventory)
	if data.get("format")<4 and inv.amount("axe")>0:
		eq.equip(inv,"axe")
		eq.bind(inv,"axe",0)
	var migrated_needs:=Needs.new()
	migrated_needs.restore(result.needs)
	result.needs=migrated_needs.snapshot()
	result.kitchen=result.get("kitchen",Kitchen.new().snapshot())
	result.inventory_slots=inv.slots_snapshot()
	result.equipment=eq.snapshot()
	return result

static func read_file(path: String, seed_value: int) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() > 8 * 1024 * 1024:
		return {}
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		return {}
	var data: Variant = json.data
	return upgrade(data) if validate(data,seed_value) else {}

static func read(seed_value: int) -> Dictionary:
	var path := path_for(seed_value)
	var data := read_file(path, seed_value)
	return read_file(path + ".bak", seed_value) if data.is_empty() else data

static func write(seed_value: int, data: Dictionary) -> bool:
	if not validate(data, seed_value) or DirAccess.make_dir_recursive_absolute(directory) != OK:
		return false
	data=upgrade(data)
	var path := path_for(seed_value)
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.flush()
	f.close()
	if read_file(path + ".tmp", seed_value).is_empty():
		return false
	# Only rotate a validated save, so corrupt primaries cannot overwrite recovery.
	if not read_file(path, seed_value).is_empty():
		if FileAccess.file_exists(path + ".bak"):
			DirAccess.remove_absolute(path + ".bak")
		if DirAccess.rename_absolute(path, path + ".bak") != OK:
			return false
	elif FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	return DirAccess.rename_absolute(path + ".tmp", path) == OK
