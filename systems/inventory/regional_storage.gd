extends RefCounted
## Per-region storage data. Empty containers are explicit overrides, not
## an instruction to refill their deterministic initial contents.
const Inventory = preload("res://systems/inventory/inventory.gd")
const Catalog = preload("res://data/item_catalog.gd")
const CAPACITY := 24
const MAX_CONTAINERS := 32
const MAX_DROPS := 128
const DROP_PREFIX := "drop_"

var inventories: Dictionary = {}
var defaults: Dictionary = {}
var default_slots: Dictionary = {}
var saved: Dictionary = {}
var saved_slots: Dictionary = {}
var drops: Dictionary = {}

func setup(state: Dictionary) -> void:
	saved = state.get("containers",{}).duplicate(true)
	saved_slots=state.get("container_slots",{}).duplicate(true)
	drops = state.get("drops",{}).duplicate(true)

func register(id: String, initial: Dictionary) -> RefCounted:
	var inv := Inventory.new()
	inv.capacity = CAPACITY
	defaults[id] = initial.duplicate()
	inv.restore(initial)
	default_slots[id]=inv.slots_snapshot()
	inv.restore(saved.get(id,initial))
	if saved_slots.has(id):
		inv.restore_slots(saved_slots[id])
	inventories[id] = inv
	return inv

func forget(id:String)->void:
	inventories.erase(id)
	defaults.erase(id)
	default_slots.erase(id)
	saved.erase(id)
	saved_slots.erase(id)

func changes() -> Dictionary:
	# Preserve records for previously generated containers we cannot currently
	# instantiate; do not discard user stock due to a later layout update.
	var result := saved.duplicate(true)
	for id in inventories:
		var contents: Dictionary = inventories[id].contents
		if contents == defaults[id] and inventories[id].slots_snapshot()==default_slots[id]:
			result.erase(id)
		else:
			result[id] = contents.duplicate()
	return result

func slot_changes() -> Dictionary:
	var result:=saved_slots.duplicate(true)
	for id in inventories:
		var inv: RefCounted=inventories[id]
		if inv.contents!=defaults[id] or inv.slots_snapshot()!=default_slots[id]:
			result[id]=inv.slots_snapshot()
		else:
			result.erase(id)
	return result

static func valid_slot_overrides(raw: Variant, counts: Dictionary) -> bool:
	if not raw is Dictionary or raw.size()>MAX_CONTAINERS:
		return false
	for id in raw:
		if not counts.has(id):
			return false
		var canonical:=Inventory.new()
		canonical.capacity=CAPACITY
		if not canonical.restore(counts[id]):
			return false
		var actual:=Inventory.new()
		actual.capacity=CAPACITY
		if not actual.restore_slots(raw[id]) or actual.contents!=canonical.contents:
			return false
	return true

func add_drop(id: String, qty: int, at: Vector3,condition: int=-1) -> String:
	if not Catalog.has(id) or qty<=0 or qty>10000 or drops.size()>=MAX_DROPS:
		return ""
	var maximum:=Catalog.max_condition(id)
	if maximum>0 and not Catalog.valid_condition(id,condition if condition>=0 else maximum):
		return ""
	for i in range(MAX_DROPS):
		var key := DROP_PREFIX+str(i)
		if not drops.has(key):
			drops[key] = {"item":id,"qty":qty,"position":[at.x,at.y,at.z]}
			if maximum>0:
				drops[key].condition=condition if condition>=0 else maximum
			return key
	return ""

static func valid_containers(data: Variant) -> bool:
	if not data is Dictionary or data.size()>MAX_CONTAINERS:
		return false
	for id in data:
		if not id is String or id.is_empty() or id.length()>80 or not data[id] is Dictionary:
			return false
		var inv := Inventory.new()
		inv.capacity=CAPACITY
		if not inv.restore(data[id]):
			return false
	return true

static func valid_drops(data: Variant, edge: float) -> bool:
	if not data is Dictionary or data.size()>MAX_DROPS:
		return false
	for key in data:
		if not key is String or not key.begins_with(DROP_PREFIX):
			return false
		var n := str(key).trim_prefix(DROP_PREFIX)
		if not n.is_valid_int() or n.to_int()<0 or n.to_int()>=MAX_DROPS or key!=DROP_PREFIX+str(n.to_int()):
			return false
		var drop: Variant=data[key]
		if not drop is Dictionary or not drop.get("item") is String or not Catalog.has(drop.item):
			return false
		var qty: Variant=drop.get("qty")
		if not (qty is int or qty is float) or not is_finite(float(qty)) or float(qty)!=floorf(float(qty)) or qty<=0 or qty>10000:
			return false
		if Catalog.max_condition(drop.item)>0 and not Catalog.valid_condition(drop.item,drop.get("condition",Catalog.max_condition(drop.item))):
			return false
		if Catalog.max_condition(drop.item)==0 and drop.has("condition"):
			return false
		var p: Variant=drop.get("position")
		if not p is Array or p.size()!=3:
			return false
		for v in p:
			if not (v is int or v is float) or not is_finite(float(v)):
				return false
		if absf(float(p[0]))>edge or absf(float(p[2]))>edge or float(p[1])<-10 or float(p[1])>75:
			return false
	return true
