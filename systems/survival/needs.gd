extends RefCounted
const Catalog = preload("res://data/item_catalog.gd")
const Wounds = preload("res://systems/survival/wounds.gd")
var food: float = 76.0
var water: float = 72.0
var energy: float = 90.0
var hp: float = 100.0
var wound_state: Dictionary = {"hp": 100, "alive": true}

func advance(dt: float, exertion: bool) -> void:
	if hp <= 0.0:
		return
	var exert := 1.6 if exertion else 1.0
	food = maxf(0, food - dt * 0.021 * exert)
	water = maxf(0, water - dt * 0.035 * exert)
	energy = maxf(0, energy - dt * 0.028 * exert)
	if food <= 0.0 or water <= 0.0:
		hp = maxf(0, hp - dt * 0.35)
	wound_state.hp = ceili(hp)
	wound_state.alive = hp > 0
	hp = maxf(0, hp - Wounds.advance(wound_state, dt))

func consume(inventory: RefCounted, id: String, slot_index: int = -1) -> bool:
	if hp <= 0 or not Catalog.edible(id):
		return false
	if not (inventory.take_slot(slot_index,id,1) if slot_index>=0 else inventory.change({id:-1})):
		return false
	var item := Catalog.definition(id)
	food = minf(100, food + float(item.food))
	water = minf(100, water + float(item.water))
	return true

func treat(inventory: RefCounted,id: String,slot_index: int = -1) -> bool:
	if hp<=0 or not Catalog.medicine(id) or (hp>=100 and Wounds.severity(wound_state)==0):
		return false
	if not (inventory.take_slot(slot_index,id,1) if slot_index>=0 else inventory.change({id:-1})):
		return false
	hp=minf(100,hp+float(Catalog.definition(id).heal))
	Wounds.treat(wound_state,id)
	return true

func rest() -> bool:
	if hp <= 0 or energy >= 99 or food < 10 or water < 10:
		return false
	energy = minf(100, energy + 30)
	food = maxf(0, food - 3)
	water = maxf(0, water - 5)
	return true

func snapshot() -> Dictionary:
	return {"food": food, "water": water, "energy": energy, "hp": hp, "wounds": wound_state.get("wounds", {}).duplicate(true)}

func restore(data: Dictionary) -> bool:
	for key in ["food", "water", "energy", "hp"]:
		if not data.has(key) or not (data[key] is float or data[key] is int):
			return false
		if not is_finite(float(data[key])) or float(data[key]) < 0 or float(data[key]) > 100:
			return false
	food = float(data.food)
	water = float(data.water)
	energy = float(data.energy)
	hp = float(data.hp)
	var wounds: Variant = data.get("wounds", {})
	if wounds is Dictionary and not wounds.is_empty() and wounds.get("severity") is float:
		wounds.severity = int(wounds.severity)
	if Wounds.valid(wounds):
		wound_state = {"hp": ceili(hp), "alive": hp > 0.0, "wounds": wounds}
	return true


func receive_contact(damage: int,inventory: RefCounted,equipment: RefCounted) -> int:
	if hp<=0 or damage<=0:
		return 0
	var actual: int=equipment.protect(inventory,damage)
	wound_state.hp=ceili(hp)
	wound_state.alive=true
	Wounds.add_contact(wound_state,actual)
	hp=maxf(0,hp-actual)
	wound_state.hp=ceili(hp)
	wound_state.alive=hp>0
	return actual
