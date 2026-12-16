extends RefCounted
const FORMAT := 1
static var directory: String = "user://worlds"
const Inventory = preload("res://systems/inventory/inventory.gd")
const Needs = preload("res://systems/survival/needs.gd")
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

static func validate(data: Variant, seed_value: int) -> bool:
	if not data is Dictionary or data.get("format") != FORMAT or data.get("seed") != seed_value:
		return false
	var pos: Variant = data.get("position")
	if not pos is Array or pos.size() != 3:
		return false
	for n in pos:
		if not (n is int or n is float) or not is_finite(float(n)) or absf(float(n)) > 10000:
			return false
	if absf(float(pos[0])) > 121 or absf(float(pos[2])) > 121 or float(pos[1]) < -10 or float(pos[1]) > 50:
		return false
	var elapsed: Variant = data.get("elapsed")
	if not (elapsed is int or elapsed is float) or not is_finite(float(elapsed)) or float(elapsed) < 0:
		return false
	if data.has("door_open") and not data.door_open is bool:
		return false
	var collected: Variant = data.get("collected")
	if not collected is Array or collected.size() > 10000:
		return false
	for id in collected:
		if not id is String or id.length() > 80:
			return false
	return data.get("inventory") is Dictionary and Inventory.new().restore(data.inventory) and data.get("needs") is Dictionary and Needs.new().restore(data.needs) and data.get("foundry") is Dictionary and Foundry.new().restore(data.foundry)

static func read_file(path: String, seed_value: int) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() > 1024 * 1024:
		return {}
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		return {}
	var data: Variant = json.data
	return data if validate(data, seed_value) else {}

static func read(seed_value: int) -> Dictionary:
	var path := path_for(seed_value)
	var data := read_file(path, seed_value)
	return read_file(path + ".bak", seed_value) if data.is_empty() else data

static func write(seed_value: int, data: Dictionary) -> bool:
	if not validate(data, seed_value) or DirAccess.make_dir_recursive_absolute(directory) != OK:
		return false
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
