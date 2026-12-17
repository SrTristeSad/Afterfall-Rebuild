extends RefCounted
## Finite recovered materials: no recipe creates more raw stock than it consumes.
const Inventory=preload("res://systems/inventory/inventory.gd")
const Catalog=preload("res://data/item_catalog.gd")
const RECIPES := {
	"salvage_wrench":{"scrap_iron":2,"wood":1},
	"axe":{"iron_bar":2,"wood":1},
	"bandage":{"cloth":2},
	"vest":{"cloth":4,"iron_bar":2},
	"hoe":{"wood":1,"iron_bar":1},
	"rod":{"wood":2,"cloth":1},
	"compost":{"lettuce":2},
	"seed_apple":{"apple":1}
}
const REPAIRS := {
	"salvage_wrench":{"scrap_iron":1},
	"axe":{"iron_bar":1,"wood":1},
	"vest":{"cloth":2,"iron_bar":1},
	"hoe":{"wood":1,"iron_bar":1},
	"rod":{"wood":1,"cloth":1}
}
const DISMANTLE := {
	"salvage_wrench":{"scrap_iron":1},
	"axe":{"scrap_iron":1},
	"vest":{"scrap_iron":1,"cloth":1},
	"hoe":{"scrap_iron":1},
	"rod":{"wood":1},
	# Condition-bearing parts stay in physical slots until irreversibly separated.
	# Yields never exceed the corresponding manufactured part.
	"used_vehicle_engine":{"scrap_steel":2,"scrap_copper":1,"mechanical_parts":1},
	"used_vehicle_battery":{"scrap_copper":1,"scrap_plastic":1,"electronic_parts":1},
	"used_vehicle_tank":{"scrap_iron":2,"scrap_plastic":1},
	"used_vehicle_radiator":{"scrap_iron":1},
	"used_vehicle_tire":{"rubber":1,"scrap_steel":1}
}
const REPAIR_AMOUNT:=40

static func describe(items: Dictionary) -> String:
	var parts: Array[String]=[]
	for id in items:
		parts.append("%d × %s" % [items[id],Catalog.label(id)])
	return " + ".join(parts)

static func craft(inv: RefCounted,id: String,commit: bool=true) -> bool:
	if not RECIPES.has(id):
		return false
	var delta: Dictionary={}
	for material in RECIPES[id]:
		delta[material]=-RECIPES[id][material]
	delta[id]=1
	if commit:
		return inv.change(delta)
	var test:=Inventory.new()
	test.capacity=inv.capacity
	return test.restore_slots(inv.slots_snapshot()) and test.change(delta)

static func service(inv: RefCounted,index: int,action: String,commit: bool=true) -> bool:
	var id: String=inv.slot(index).get("id","")
	if action=="repair" and REPAIRS.has(id):
		return inv.service_slot(index,REPAIRS[id],{},REPAIR_AMOUNT,commit)
	if action=="dismantle" and DISMANTLE.has(id):
		return inv.service_slot(index,{},DISMANTLE[id],0,commit)
	return false
