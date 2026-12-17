extends RefCounted
const Catalog = preload("res://data/item_catalog.gd")
const Wounds = preload("res://systems/survival/wounds.gd")
var food: float = 76.0
var water: float = 72.0
var energy: float = 90.0
var hp: float = 100.0
var oxygen:float=100.0
var body_temperature:float=37.0
var wetness:float=0.0
var sleep_debt:float=0.0
var wound_state: Dictionary = {"hp": 100, "alive": true}

func advance(dt: float, exertion: bool,conditions:Dictionary={}) -> void:
	if hp <= 0.0 or dt<=0.0 or not is_finite(dt):
		return
	var exert := 1.6 if exertion else 1.0
	food = maxf(0, food - dt * 0.021 * exert)
	water = maxf(0, water - dt * 0.035 * exert)
	energy = maxf(0, energy - dt * 0.028 * exert)
	if food <= 0.0 or water <= 0.0:
		hp = maxf(0, hp - dt * 0.35)
	sleep_debt=minf(100.0,sleep_debt+dt*0.034)
	var underwater:bool=conditions.get("underwater",false)
	var swimming:bool=conditions.get("swimming",false)
	var covered:bool=conditions.get("sheltered",false)
	var rain:float=clampf(float(conditions.get("rain",0.0)),0.0,1.0)
	var air:float=conditions.get("temperature",23.0)
	var wind:float=clampf(float(conditions.get("wind",0.0)),0.0,1.0)
	if underwater:
		var breath_time:=oxygen/7.0
		oxygen=maxf(0.0,oxygen-dt*7.0)
		hp=maxf(0.0,hp-maxf(0.0,dt-breath_time)*1.8)
	else:
		oxygen=minf(100.0,oxygen+dt*22.0)
	if swimming:
		wetness=minf(100.0,wetness+dt*8.0)
	elif rain>0.1 and not covered:
		wetness=minf(100.0,wetness+dt*rain*0.65)
	else:
		wetness=maxf(0.0,wetness-dt*(0.55 if covered else 0.20))
	# Shelter buffers ambient extremes and wind; moisture conducts heat away.
	var insulation:float=clampf(float(conditions.get("insulation",0.0)),0.0,1.0)
	var effective:=lerpf(air,22.0,0.48 if covered else 0.0)-wetness*0.045-(0.0 if covered else wind*2.8)
	var target:=clampf(37.0+minf(0.0,effective-17.0)*0.16*(1.0-insulation)+maxf(0.0,effective-30.0)*0.14,33.2,40.6)
	body_temperature=lerpf(body_temperature,target,1.0-exp(-dt/100.0))
	if body_temperature<35.5 or body_temperature>39.0:
		hp=maxf(0.0,hp-dt*0.10)
	if body_temperature>38.0:
		water=maxf(0.0,water-dt*0.014)
	if sleep_debt>75.0:
		energy=maxf(0.0,energy-dt*0.022)
	wound_state.hp = ceili(hp)
	wound_state.alive = hp > 0
	hp = maxf(0, hp - Wounds.advance(wound_state, dt))

func consume(inventory: RefCounted, id: String, slot_index: int = -1) -> bool:
	if hp <= 0 or not Catalog.edible(id):
		return false
	if id=="clean_water":
		if not inventory.convert_one(id,"empty_bottle",slot_index):
			return false
	elif not (inventory.take_slot(slot_index,id,1) if slot_index>=0 else inventory.change({id:-1})):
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
	if hp <= 0 or (energy >= 99 and sleep_debt<8) or food < 10 or water < 10:
		return false
	energy = minf(100, energy + 30)
	sleep_debt=maxf(0.0,sleep_debt-28.0)
	food = maxf(0, food - 3)
	water = maxf(0, water - 5)
	return true

func snapshot() -> Dictionary:
	return {"food": food, "water": water, "energy": energy, "hp": hp,"oxygen":oxygen,"body_temperature":body_temperature,"wetness":wetness,"sleep_debt":sleep_debt, "wounds": wound_state.get("wounds", {}).duplicate(true)}

func restore(data: Dictionary) -> bool:
	for key in ["food", "water", "energy", "hp"]:
		if not data.has(key) or not (data[key] is float or data[key] is int):
			return false
		if not is_finite(float(data[key])) or float(data[key]) < 0 or float(data[key]) > 100:
			return false
	for key in ["oxygen","body_temperature","wetness","sleep_debt"]:
		var value:Variant=data.get(key,37.0 if key=="body_temperature" else (100.0 if key=="oxygen" else 0.0))
		if not (value is float or value is int) or not is_finite(float(value)):
			return false
		if (key=="body_temperature" and (value<30.0 or value>42.0)) or (key!="body_temperature" and (value<0 or value>100)):
			return false
	oxygen=float(data.get("oxygen",100.0))
	body_temperature=float(data.get("body_temperature",37.0))
	wetness=float(data.get("wetness",0.0))
	sleep_debt=float(data.get("sleep_debt",0.0))
	food = float(data.food)
	water = float(data.water)
	energy = float(data.energy)
	hp = float(data.hp)
	var wounds: Variant = data.get("wounds", {}).duplicate(true) if data.get("wounds",{}) is Dictionary else null
	if wounds is Dictionary and not wounds.is_empty() and wounds.get("severity") is float and wounds.severity==floorf(wounds.severity):
		wounds.severity = int(wounds.severity)
	if not Wounds.valid(wounds):
		return false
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

## Thermal and blast exposure use their own injury channel: no cutting wound.
func receive_heat(damage:float)->float:
	if hp<=0.0 or damage<=0.0 or not is_finite(damage): return 0.0
	var actual:=minf(hp,damage)
	hp-=actual
	wound_state.hp=ceili(hp)
	wound_state.alive=hp>0.0
	return actual

func stamina_factor() -> float:
	return clampf(1.0-maxf(0.0,40.0-energy)*0.008-maxf(0.0,sleep_debt-65.0)*0.004,0.48,1.0)
