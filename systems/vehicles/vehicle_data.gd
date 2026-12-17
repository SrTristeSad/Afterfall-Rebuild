extends RefCounted
## Persistent fleet records and atomic field service. No fuel is created by repair.
const Finish=preload("res://systems/vehicles/vehicle_finish.gd")
const Upgrades=preload("res://systems/vehicles/vehicle_upgrades.gd")
const Fire=preload("res://systems/vehicles/vehicle_fire.gd")
const Inventory=preload("res://systems/inventory/inventory.gd")
const Mechanics=preload("res://systems/vehicles/mechanics.gd")
const Layout=preload("res://systems/world/world_layout.gd")
const Farm=preload("res://systems/agriculture/farm.gd")
const LEGACY_IDS=["sedan_0","pickup_0","sedan_1"]
const IDS=LEGACY_IDS+["sedan_ready","pickup_ready","sedan_dry","pickup_dry"]
const MAX_BUILT=32
const Population=preload("res://systems/world/population_plan.gd")
const MAX_FIELD=Layout.MAX_REGIONS*Population.MAX_FIELD_CARS
const RECOVERABLE={"engine":"used_vehicle_engine","battery":"used_vehicle_battery","tank":"used_vehicle_tank","radiator":"used_vehicle_radiator","tire_fl":"used_vehicle_tire","tire_fr":"used_vehicle_tire","tire_rl":"used_vehicle_tire","tire_rr":"used_vehicle_tire"}
const NAMES={"sedan":"Automóvel recuperável","pickup":"Caminhonete recuperável"}
const PARTS={"engine":"vehicle_engine","battery":"vehicle_battery","tank":"vehicle_tank","tire_fl":"vehicle_tire","tire_fr":"vehicle_tire","tire_rl":"vehicle_tire","tire_rr":"vehicle_tire","chassis":"steel_bar","radiator":"iron_pipe","suspension":"mechanical_parts","wheels":"steel_bar","doors":"iron_plate","lights":"circuit","windshield":"glass_panel"}
const COSTS={"engine":{"repair_kit":1,"steel_bar":1},"battery":{"copper_wire":1,"electronic_parts":1},"tank":{"iron_plate":1},"tire_fl":{"rubber":1},"tire_fr":{"rubber":1},"tire_rl":{"rubber":1},"tire_rr":{"rubber":1},"chassis":{"steel_bar":2},"radiator":{"iron_pipe":1,"iron_plate":1},"suspension":{"mechanical_parts":1,"gear":1},"wheels":{"steel_bar":1},"doors":{"iron_plate":1,"screws":1},"lights":{"electronic_parts":1,"glass_panel":1},"windshield":{"glass_panel":1}}
const MODULES={"bench":{"plank":3,"iron_bar":2},"bed":{"plank":2,"cloth":3},"chest":{"plank":3,"screws":2}}
const MODULE_NAMES={"":"Sem módulo","bench":"Bancada móvel","bed":"Cama móvel","chest":"Caixa de carga"}

const VISIBLE_PARTS={"tire_fl":["Wheel_FL"],"tire_fr":["Wheel_FR"],"tire_rl":["Wheel_RL"],"tire_rr":["Wheel_RR"],"doors":["Door_L","Door_R"],"lights":["Headlights","Taillights"]}
const PANEL_PARTS={"hood":"Hood","tailgate":"Tailgate"}
const MISSING_PARTS=["engine","battery","tank","radiator","tire_fl","tire_fr","tire_rl","tire_rr","doors","lights","windshield","suspension","wheels"]
const STRIP_OUTPUT={"tire_fl":"salvaged_tire","tire_fr":"salvaged_tire","tire_rl":"salvaged_tire","tire_rr":"salvaged_tire","doors":"scrap_iron","lights":"electronic_parts"}

static func model_path(id:String)->String:
	var model:String="rally_pickup_cuscuz" if kind(id)=="pickup" else ("street_wagon_rapadura" if id=="sedan_1" or (field_valid(id) and posmod(id.hash(),2)==0) else "street_hatchback_brigadeiro")
	return "res://assets/car/modular/"+model+".glb"

static func kind(id:String)->String:
	return "pickup" if id.begins_with("pickup_") or (field_valid(id) and posmod(id.hash(),3)==0) else "sedan"

static func capacity(row:Dictionary)->int:
	return 32 if row.module=="chest" else (24 if row.kind=="pickup" else 16)

static func create(id:String,at:Vector3)->Dictionary:
	var c:=Mechanics.components_default()
	c.merge({"engine":55.0 if id=="sedan_0" else 25.0,"battery":38.0 if id=="sedan_1" else 0.0,"tank":80.0,"tire_fl":75.0,"tire_fr":65.0,"tire_rl":85.0,"tire_rr":80.0,"chassis":75.0,"radiator":70.0,"suspension":70.0,"wheels":80.0,"doors":75.0,"lights":55.0,"windshield":65.0},true)
	var row:={"kind":kind(id),"position":[at.x,at.y,at.z],"yaw":0.0,"fuel":20.0 if id=="sedan_0" else 8.0,"components":c,"module":"","upgrades":{},"finish":"original","scrapped":false,"fire_remaining":0.0,"panels":{"hood":true,"tailgate":true},"dents":[0.0,0.0,0.0,0.0],"cargo":[]}
	if id.ends_with("_ready") or id.ends_with("_dry"):
		for key in c: c[key]=85.0
		row.fuel=35.0 if id.ends_with("_ready") else 0.0
	row.cargo.resize(capacity(row))
	return row

static func field_id(coord:Vector2i,slot:int)->String:
	return "field_%d_%d_%d"%[coord.x,coord.y,slot]

static func field_valid(id:String)->bool:
	var parts:=id.split("_")
	if parts.size()!=4 or parts[0]!="field": return false
	for i in range(1,4):
		if not parts[i].is_valid_int(): return false
	var coord:=Vector2i(int(parts[1]),int(parts[2]))
	var slot:=int(parts[3])
	return coord!=Vector2i.ZERO and Layout.inside(coord) and slot>=0 and slot<Population.MAX_FIELD_CARS and id==field_id(coord,slot)

static func create_field(id:String,at:Vector3,plan:Dictionary)->Dictionary:
	var row:=create(id,at)
	var rng:=RandomNumberGenerator.new()
	rng.seed=int(plan.seed)
	row.yaw=float(plan.yaw)
	for key in row.components:
		row.components[key]=float(rng.randi_range(65,95))
	row.fuel=float(rng.randi_range(18,45)) if plan.condition=="ready" else 0.0
	if plan.condition=="damaged":
		# Each stopped car has an identifiable fault or missing component.
		var failed:Array=["battery","engine","tank","tire_fl","radiator"]
		row.components[failed[rng.randi_range(0,failed.size()-1)]]=0.0
		row.components.chassis=float(rng.randi_range(25,75))
		row.components.battery=minf(row.components.battery,3.0)
		row.dents=[0.15,0.0,0.2,0.0]
	elif plan.condition=="wreck":
		row.components.chassis=0.0
		for key in row.components:
			if key!="chassis": row.components[key]=float(rng.randi_range(0,45))
		row.components.engine=0.0
		row.components.battery=0.0
		row.panels.hood=false
		row.dents=[0.55,0.35,0.4,0.6]
	return row

static func built_id(id:String)->bool:
	if not id.begins_with("built_"): return false
	var suffix:=id.trim_prefix("built_")
	if not suffix.is_valid_int(): return false
	var number:=int(suffix)
	return number>=1 and number<=MAX_BUILT and id=="built_%02d"%number

static func next_built_id(records:Dictionary)->String:
	for i in range(1,MAX_BUILT+1):
		var id:="built_%02d"%i
		if not records.has(id): return id
	return ""

static func create_chassis(id:String,at:Vector3,yaw:float)->Dictionary:
	var row:=create(id,at)
	for key in row.components: row.components[key]=0.0
	row.components.chassis=100.0
	row.fuel=0.0
	row.yaw=wrapf(yaw,-PI,PI)
	row.panels={"hood":false,"tailgate":false}
	return row

static func part_key(encoded:String)->String:
	return encoded.get_slice(":",0)

static func selected_slot(encoded:String)->int:
	var fields:=encoded.split(":")
	if fields.size()!=2 or not fields[1].is_valid_int(): return -1
	return int(fields[1])

static func valid(records:Variant,driven:Variant="",position:Array=[])->bool:
	if not records is Dictionary or not driven is String:
		return false
	if records.is_empty():
		return driven.is_empty()
	if records.size()<LEGACY_IDS.size() or records.size()>IDS.size()+MAX_BUILT+MAX_FIELD: return false
	for original in LEGACY_IDS:
		if not records.has(original): return false
	for id in records:
		if not id is String or (not IDS.has(id) and not built_id(id) and not field_valid(id)): return false
		var row:Variant=records.get(id)
		if not row is Dictionary or row.get("kind")!=kind(id) or not row.get("scrapped") is bool:
			return false
		if not row.get("module") is String or not MODULE_NAMES.has(row.module) or (row.kind!="pickup" and row.module!=""):
			return false
		if not Upgrades.valid(row.get("upgrades",{})) or not Finish.valid(row.get("finish","original")): return false
		var panels:Variant=row.get("panels",{"hood":true,"tailgate":true})
		if not panels is Dictionary or panels.size()!=2 or not panels.get("hood") is bool or not panels.get("tailgate") is bool:
			return false
		var dents:Variant=row.get("dents",[0.0,0.0,0.0,0.0])
		if not dents is Array or dents.size()!=4: return false
		for dent in dents:
			if not Farm.number(dent,0.0,1.0): return false
		if not Farm.number(row.get("fuel"),0.0,100.0) or not Farm.number(row.get("yaw"),-TAU,TAU):
			return false
		var at:Variant=row.get("position")
		if not at is Array or at.size()!=3 or not Farm.number(at[0],-Layout.EDGE,Layout.EDGE) or not Farm.number(at[1],-10,75) or not Farm.number(at[2],-Layout.EDGE,Layout.EDGE):
			return false
		if not Mechanics.valid_components(row.get("components")) or row.components.size()!=Mechanics.COMPONENT_KEYS.size():
			return false
		if not Farm.number(row.get("fire_remaining",0.0),0.0,Fire.MAX_SECONDS): return false
		if Fire.burning(row) and (row.scrapped or row.components.chassis>0.0 or row.fuel!=0.0): return false
		var cargo:=Inventory.new()
		cargo.capacity=capacity(row)
		if not cargo.restore_slots(row.get("cargo")):
			return false
		if row.scrapped and (cargo.slots_used()>0 or row.module!="" or row.fuel!=0.0):
			return false
	if driven!="":
		if not records.has(driven) or records[driven].scrapped or position.size()!=3:
			return false
		for i in range(3):
			if absf(float(position[i])-float(records[driven].position[i]))>0.1:
				return false
	return true

static func start_issue_details(row:Dictionary)->Array[Dictionary]:
	var issues:Array[Dictionary]=[]
	if row.scrapped or row.components.chassis<=0.0: issues.append({"part":"chassis","label":"Chassi destruído"})
	if row.fuel<=0.01: issues.append({"part":"tank","label":"Sem combustível"})
	if row.components.engine<10.0: issues.append({"part":"engine","label":"Motor abaixo de 10%"})
	if row.components.battery<5.0: issues.append({"part":"battery","label":"Bateria abaixo de 5%"})
	if row.components.tank<=0.0: issues.append({"part":"tank","label":"Tanque inutilizado"})
	return issues

static func start_issues(row:Dictionary)->Array[String]:
	var issues:Array[String]=[]
	for issue in start_issue_details(row): issues.append(issue.label)
	return issues

static func condition_text(row:Dictionary,key:String)->String:
	if PANEL_PARTS.has(key): return "presente" if row.get("panels",{}).get(key,true) else "ausente"
	var value:float=row.components[key]
	if value<=0.0 and key in MISSING_PARTS: return "AUSENTE · precisa de substituição"
	var state:String="crítico" if value<25.0 else ("danificado" if value<60.0 else "funcional")
	return "%s · %.0f%%"%[state,value]

static func component_name(key:String)->String:
	if key=="hood": return "Capô"
	if key=="tailgate": return "Tampa traseira"
	var i:=Mechanics.COMPONENT_KEYS.find(key)
	return Mechanics.COMPONENT_NAMES[i] if i>=0 else key

static func can_start(row:Dictionary)->bool:
	return start_issues(row).is_empty()

static func missing_wheels(row:Dictionary)->bool:
	if row.components.wheels<=0.0 or row.components.suspension<=0.0: return true
	for key in ["tire_fl","tire_fr","tire_rl","tire_rr"]:
		if row.components[key]<=0.0: return true
	return false

static func strip_reward(row:Dictionary,key:String)->String:
	if row.scrapped or Fire.burning(row): return ""
	if PANEL_PARTS.has(key):
		return "scrap_iron" if row.get("panels",{}).get(key,true) else ""
	if not STRIP_OUTPUT.has(key) or row.components[key]<=0.0: return ""
	return "rubber" if key.begins_with("tire_") and row.components[key]<20.0 else STRIP_OUTPUT[key]

static func wreck_parts_remaining(row:Dictionary)->int:
	var remaining:=0
	for key in STRIP_OUTPUT:
		if strip_reward(row,key)!="": remaining+=1
	for key in PANEL_PARTS:
		if strip_reward(row,key)!="": remaining+=1
	return remaining

static func mark_removed(row:Dictionary,key:String)->void:
	if PANEL_PARTS.has(key):
		if not row.has("panels"): row.panels={"hood":true,"tailgate":true}
		row.panels[key]=false
	else:
		row.components[key]=0.0

static func service(row:Dictionary,cargo:RefCounted,bag:RefCounted,action:String,key:String="",commit:bool=true)->bool:
	if row.scrapped:
		return false
	if Fire.burning(row):
		if action!="extinguish" or not bag.change({"fire_extinguisher":-1,"scrap_steel":1},commit):
			return false
		if commit: row.fire_remaining=0.0
		return true
	if action=="extinguish": return false
	var c:Dictionary=row.components
	if action=="recover_part":
		if not RECOVERABLE.has(key) or c[key]<=0.0: return false
		# A used unit has its own non-stacking slot with hundredths of a percent.
		if not bag.add_record(RECOVERABLE[key],1,maxi(1,roundi(float(c[key])*100.0)),commit): return false
		if commit:
			c[key]=0.0
			if key=="tank": row.fuel=0.0
		return true
	if action=="install_used":
		var part:=part_key(key)
		var index:=selected_slot(key)
		if c.chassis<=0.0 or not RECOVERABLE.has(part) or c[part]>0.0: return false
		var unit:Dictionary=bag.slot(index)
		if unit.get("id","")!=RECOVERABLE[part] or int(unit.get("condition",0))<=0: return false
		if commit:
			if not bag.take_slot(index,unit.id,1): return false
			c[part]=float(unit.condition)/100.0
		return true
	var delta:Dictionary={}
	match action:
		"refuel":
			if c.chassis<=0.0 or row.fuel>75.0 or c.tank<=0.0:
				return false
			delta={"fuel_can":-1,"empty_fuel_can":1}
		"repair":
			if c.chassis<=0.0 or not COSTS.has(key) or c[key]>=100.0 or (key in MISSING_PARTS and c[key]<=0.0):
				return false
			for id in COSTS[key]: delta[id]=-COSTS[key][id]
		"replace":
			if c.chassis<=0.0 or not PARTS.has(key) or c[key]>=100.0:
				return false
			delta={PARTS[key]:-1}
		"finish":
			if c.chassis<60.0 or not Finish.valid(key) or key==row.get("finish","original"): return false
			for item in Finish.COST: delta[item]=-Finish.COST[item]
		"upgrade":
			if Upgrades.installed(row,key) or not Upgrades.requirement(row,key): return false
			for id in Upgrades.DEFINITIONS[key].cost: delta[id]=-Upgrades.DEFINITIONS[key].cost[id]
		"mount":
			if c.chassis<=0.0 or row.kind!="pickup" or row.module!="" or not MODULES.has(key):
				return false
			for id in MODULES[key]: delta[id]=-MODULES[key][id]
		"unmount":
			if row.module=="" or (row.module=="chest" and cargo.slots_used()>24):
				return false
			delta={"plank":1}
		"strip":
			var recovered:=strip_reward(row,key)
			if recovered=="": return false
			delta={recovered:1}
		"replace_panel":
			if c.chassis<=0.0 or not PANEL_PARTS.has(key) or row.get("panels",{}).get(key,true): return false
			delta={"iron_plate":-1}
		"scrap":
			if cargo.slots_used()>0 or row.module!="" or wreck_parts_remaining(row)>0:
				return false
			delta={"scrap_iron":5,"scrap_steel":3} if c.chassis>0.0 else {"scrap_iron":5,"scrap_steel":3,"mechanical_parts":1}
			if c.chassis>0.0 and c.engine>0.0: delta["salvaged_motor"]=1
			for tire in ["tire_fl","tire_fr","tire_rl","tire_rr"]:
				if c[tire]>=20.0: delta["salvaged_tire"]=int(delta.get("salvaged_tire",0))+1
		_:
			return false
	if not bag.change(delta,commit):
		return false
	if not commit:
		return true
	match action:
		"refuel": row.fuel+=25.0
		"repair":
			c[key]=minf(100.0,float(c[key])+25.0)
			if key=="chassis" and row.has("dents"):
				for i in 4: row.dents[i]=maxf(0.0,float(row.dents[i])-0.33)
		"replace":
			c[key]=100.0
			if key=="chassis": row.dents=[0.0,0.0,0.0,0.0]
		"strip": mark_removed(row,key)
		"replace_panel": row.panels[key]=true
		"finish": row.finish=key
		"upgrade":
			if not row.has("upgrades"): row.upgrades={}
			row.upgrades[key]=true
		"mount":
			row.module=key
			cargo.resize_capacity(capacity(row))
		"unmount":
			row.module=""
			cargo.resize_capacity(capacity(row))
		"scrap":
			row.scrapped=true
			row.upgrades={}
			row.fuel=0.0
	return true
