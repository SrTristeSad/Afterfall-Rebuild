extends RefCounted
## Local infrastructure uses bounded records, not physical item bodies.
const Catalog=preload("res://data/item_catalog.gd")
const Recipes=preload("res://systems/industry/recipes.gd")
const Machine=preload("res://systems/industry/machine.gd")
const Farm=preload("res://systems/agriculture/farm.gd")
const Clock=preload("res://systems/environment/day_cycle.gd")
const Weather=preload("res://systems/environment/weather.gd")
const TICK:=2.0
const REACH:=6.1
const MAX_DEVICES:=48
const MAX_CATCHUP:=120
const BATTERY_CAP:=40
const FUEL_CAP:=12
const ROUTES:=["belt","thermal_pipe","water_pipe"]
const WATER_CAP:={"rain_collector":12,"water_pump":12,"water_tank":40,"irrigator":12}
const KINDS:=["belt","thermal_pipe","power_cable","solar","wind","generator","battery","rain_collector","water_pump","water_tank","water_pipe","irrigator"]
const TITLES:={"belt":"Esteira logística","thermal_pipe":"Duto térmico","power_cable":"Cabo elétrico","solar":"Painel solar","wind":"Turbina eólica","generator":"Gerador de biomassa","battery":"Bateria","rain_collector":"Coletor de chuva","water_pump":"Bomba de água","water_tank":"Reservatório","water_pipe":"Tubulação de água","irrigator":"Irrigador"}

static func make(kind:String)->Dictionary:
	var row:Dictionary={"kind":kind,"enabled":true}
	if kind in ROUTES:
		row.merge({"source":"","dest":"","filter":""})
	if kind=="battery":
		row.charge=0
	if kind=="generator":
		row.fuel=0
		row.reserve=0
	if WATER_CAP.has(kind):
		row.water=0
	return row

static func initial()->Dictionary:
	return {"devices":{},"repeat":{},"tick":-1}

static func empty(row:Dictionary)->bool:
	return int(row.get("charge",0))==0 and int(row.get("fuel",0))==0 and int(row.get("reserve",0))==0 and int(row.get("water",0))==0

static func forget(state:Dictionary,id:String)->void:
	state.devices.erase(id)
	state.repeat.erase(id)
	for row in state.devices.values():
		if row.get("source","")==id:
			row.source=""
		if row.get("dest","")==id:
			row.dest=""

static func near(positions:Dictionary,a:String,b:String)->bool:
	return a!=b and positions.has(a) and positions.has(b) and (positions[a] as Vector3).distance_to(positions[b])<=REACH

static func candidates(kind:String,side:String,devices:Dictionary,machines:Dictionary,chests:Dictionary)->Array[String]:
	var result:Array[String]=[]
	if kind=="water_pipe":
		for id in devices:
			var type:String=devices[id].kind
			if (side=="source" and type in ["rain_collector","water_pump","water_tank"]) or (side=="dest" and type in ["water_tank","irrigator"]):
				result.append(id)
	else:
		for id in machines:
			var type:String=machines[id].kind
			if kind=="belt" or (side=="source" and type=="furnace") or (side=="dest" and type=="recycler"):
				result.append(id)
		if kind=="belt":
			for id in chests:
				result.append(id)
	result.sort()
	return result

static func route_options(id:String,side:String,devices:Dictionary,machines:Dictionary,chests:Dictionary,positions:Dictionary)->Array[String]:
	var result:Array[String]=[]
	var row:Dictionary=devices[id]
	var other:String=row.dest if side=="source" else row.source
	for endpoint in candidates(row.kind,side,devices,machines,chests):
		if endpoint!=other and near(positions,id,endpoint):
			result.append(endpoint)
	return result

static func route_ready(id:String,devices:Dictionary,machines:Dictionary,chests:Dictionary,positions:Dictionary)->bool:
	var row:Dictionary=devices[id]
	return row.enabled and not row.source.is_empty() and not row.dest.is_empty() and row.source!=row.dest and row.source in route_options(id,"source",devices,machines,chests,positions) and row.dest in route_options(id,"dest",devices,machines,chests,positions)

static func filter_valid(kind:String,item:String)->bool:
	if item=="":
		return true
	if kind=="thermal_pipe":
		return Recipes.THERMAL.has(item)
	if kind=="belt":
		return Catalog.has(item) and Catalog.max_condition(item)==0
	return false

static func compatible_item(kind:String,item:String,source:String,dest:String,machines:Dictionary,chests:Dictionary)->bool:
	if not filter_valid(kind,item) or item=="":
		return false
	if machines.has(source) and not Recipes.produces(machines[source].kind,item):
		return false
	if machines.has(dest) and not Recipes.accepts(machines[dest].kind,item):
		return false
	if (chests.has(source) or chests.has(dest)) and not Catalog.has(item):
		return false
	return true

static func source_count(id:String,item:String,machines:Dictionary,chests:Dictionary)->int:
	if machines.has(id):
		return Machine.count(machines[id].output,item)
	return chests[id].amount(item) if chests.has(id) else 0

static func deliver(source:String,dest:String,item:String,machines:Dictionary,chests:Dictionary)->bool:
	# Durables never pass belt buffers; existing inventory conditions stay intact.
	if source==dest or source_count(source,item,machines,chests)<1:
		return false
	if machines.has(source) and machines.has(dest):
		return Machine.transfer(machines[source],machines[dest],item,1)
	if not Catalog.has(item) or Catalog.max_condition(item)>0:
		return false
	if machines.has(dest):
		var receiver:Dictionary=machines[dest]
		if not Recipes.accepts(receiver.kind,item) or Machine.total(receiver.input)>=Machine.CAPACITY:
			return false
		if not chests.has(source) or not chests[source].change({item:-1}):
			return false
		return Machine.push(receiver.input,{item:1})
	if not chests.has(dest) or not chests[dest].change({item:1}):
		return false
	var debited:bool=Machine.debit(machines[source].output,{item:1}) if machines.has(source) else chests[source].change({item:-1})
	if not debited:
		chests[dest].change({item:-1})
	return debited

static func route_item(row:Dictionary,machines:Dictionary,chests:Dictionary)->String:
	var source:String=row.source
	var dest:String=row.dest
	var stock:Dictionary=machines[source].output if machines.has(source) else chests[source].contents
	var keys:Array=stock.keys()
	keys.sort()
	for item in keys:
		if row.filter!="" and item!=row.filter:
			continue
		if not compatible_item(row.kind,item,source,dest,machines,chests):
			continue
		if machines.has(dest) and Machine.total(machines[dest].input)>=Machine.CAPACITY:
			continue
		if chests.has(dest) and not chests[dest].can_change({item:1}):
			continue
		return item
	return ""

## Cable components: only cable nodes relay; consumers attach to their nearest
## enabled cable, so nearby independent grids cannot double-spend energy.
static func topology(devices:Dictionary,positions:Dictionary)->Dictionary:
	var cables:Array=[]
	for id in devices:
		if devices[id].kind=="power_cable" and devices[id].enabled and positions.has(id):
			cables.append(id)
	cables.sort()
	var assigned:Dictionary={}
	var pools:Dictionary={}
	var edges:Array=[]
	for root in cables:
		if assigned.has(root):
			continue
		var queue:Array=[root]
		assigned[root]=root
		var cursor:=0
		while cursor<queue.size():
			var at:String=queue[cursor]
			cursor+=1
			for other in cables:
				if not assigned.has(other) and near(positions,at,other):
					assigned[other]=root
					edges.append([at,other])
					queue.append(other)
		pools[root]={"available":0,"batteries":[]}
	for id in positions:
		if assigned.has(id):
			continue
		var best:String=""
		var distance:=REACH+0.001
		for cable in cables:
			if id==cable:
				continue
			var gap:float=positions[id].distance_to(positions[cable])
			if gap<distance:
				best=cable
				distance=gap
		if best!="":
			assigned[id]=assigned[best]
			edges.append([best,id])
	return {"assigned":assigned,"pools":pools,"edges":edges}

static func available(grid:Dictionary,id:String,devices:Dictionary)->int:
	if not grid.assigned.has(id):
		return 0
	var pool:Dictionary=grid.pools[grid.assigned[id]]
	var n:int=int(pool.available)
	for battery in pool.batteries:
		n+=int(devices[battery].charge)
	return n

static func spend(grid:Dictionary,id:String,devices:Dictionary,amount:int)->bool:
	if amount<=0 or available(grid,id,devices)<amount:
		return false
	var pool:Dictionary=grid.pools[grid.assigned[id]]
	var direct:=mini(amount,int(pool.available))
	pool.available-=direct
	amount-=direct
	for battery in pool.batteries:
		var debit:=mini(amount,int(devices[battery].charge))
		devices[battery].charge-=debit
		amount-=debit
		if amount==0:
			break
	return true

static func generation(grid:Dictionary,devices:Dictionary,hour:float,weather:Dictionary,wet:Dictionary={})->void:
	for pool in grid.pools.values():
		pool.available=0
		pool.batteries=[]
	var ids:Array=devices.keys()
	ids.sort()
	for id in ids:
		var row:Dictionary=devices[id]
		if not row.enabled or not grid.assigned.has(id):
			continue
		var pool:Dictionary=grid.pools[grid.assigned[id]]
		match row.kind:
			"battery":
				pool.batteries.append(id)
			"solar":
				if hour>=6.0 and hour<19.0 and wet.get(id,true):
					pool.available+=1 if float(weather.cloud)>0.65 else 3
			"wind":
				pool.available+=2 if float(weather.wind)>=0.35 else 1
			"generator":
				if int(row.reserve)==0 and int(row.fuel)>0:
					row.fuel-=1
					row.reserve=12
				var made:=mini(int(row.reserve),4)
				row.reserve-=made
				pool.available+=made

static func charge_batteries(grid:Dictionary,devices:Dictionary)->void:
	for pool in grid.pools.values():
		for id in pool.batteries:
			var row:Dictionary=devices[id]
			var n:=mini(int(pool.available),BATTERY_CAP-int(row.charge))
			row.charge+=n
			pool.available-=n
			if int(pool.available)==0:
				break

static func exchange_water(row:Dictionary,inv:RefCounted,fill_tank:bool)->bool:
	if not WATER_CAP.has(row.kind):
		return false
	if fill_tank:
		if int(row.water)>=int(WATER_CAP[row.kind]) or not inv.convert_one("raw_water","empty_bottle"):
			return false
		row.water+=1
	else:
		if int(row.water)<1 or not inv.convert_one("empty_bottle","raw_water"):
			return false
		row.water-=1
	return true

static func fuel(row:Dictionary,inv:RefCounted,deposit:bool)->bool:
	if row.kind!="generator":
		return false
	if deposit:
		if int(row.fuel)>=FUEL_CAP or not inv.change({"wood":-1}):
			return false
		row.fuel+=1
	else:
		if int(row.fuel)<=0 or not inv.change({"wood":1}):
			return false
		row.fuel-=1
	return true

static func irrigate(row:Dictionary,at:Vector3,plots:Dictionary)->bool:
	if int(row.water)<=0:
		return false
	var best:Dictionary={}
	var dryness:=0.55
	for id in plots:
		var plot:Dictionary=plots[id]
		var cell:=Farm.cell_of(plot)
		var pos:=Vector3(cell.x*Farm.CELL,float(plot.y),cell.y*Farm.CELL)
		if plot.kind!="" and float(plot.moisture)<dryness and pos.distance_to(at)<=REACH:
			best=plot
			dryness=float(plot.moisture)
	if best.is_empty():
		return false
	row.water-=1
	best.moisture=minf(1.0,float(best.moisture)+0.45)
	return true

static func tick(state:Dictionary,machines:Dictionary,chests:Dictionary,plots:Dictionary,positions:Dictionary,wet:Dictionary,grid:Dictionary,seed_value:int,elapsed:float)->void:
	var devices:Dictionary=state.devices
	var weather:=Weather.sample(seed_value,elapsed)
	generation(grid,devices,Clock.hour_at(elapsed),weather,wet)
	var ids:Array=devices.keys()
	ids.sort()
	for row in machines.values():
		Machine.step(row,elapsed)
	for id in ids:
		var row:Dictionary=devices[id]
		if not row.enabled:
			continue
		match row.kind:
			"rain_collector":
				if float(weather.rain)>=0.5 and wet.get(id,false) and int(row.water)<int(WATER_CAP[row.kind]):
					row.water+=1
			"water_pump":
				if wet.get(id,false) and int(row.water)<int(WATER_CAP[row.kind]) and spend(grid,id,devices,1):
					row.water+=1
	for id in ids:
		var row:Dictionary=devices[id]
		if row.kind not in ROUTES or not route_ready(id,devices,machines,chests,positions):
			continue
		if row.kind=="water_pipe":
			var source:Dictionary=devices[row.source]
			var dest:Dictionary=devices[row.dest]
			if int(source.water)>0 and int(dest.water)<int(WATER_CAP[dest.kind]):
				source.water-=1
				dest.water+=1
		else:
			var item:=route_item(row,machines,chests)
			if item!="" and (row.kind=="thermal_pipe" or spend(grid,id,devices,1)):
				deliver(row.source,row.dest,item,machines,chests)
	for id in ids:
		var row:Dictionary=devices[id]
		if row.enabled and row.kind=="irrigator" and int(row.water)>0 and positions.has(id):
			for plot in plots.values():
				Farm.advance(plot,seed_value,elapsed)
			irrigate(row,positions[id],plots)
	var autos:Array=state.repeat.keys()
	autos.sort()
	for id in autos:
		if not machines.has(id):
			continue
		var row:Dictionary=machines[id]
		if Machine.can_start(row) and spend(grid,id,devices,2):
			Machine.start(row,elapsed)
			if int(state.repeat[id])>0:
				state.repeat[id]-=1
				if int(state.repeat[id])==0:
					state.repeat.erase(id)
	charge_batteries(grid,devices)

static func advance(state:Dictionary,machines:Dictionary,chests:Dictionary,plots:Dictionary,positions:Dictionary,wet:Dictionary,seed_value:int,elapsed:float)->void:
	var end:=floori(elapsed/TICK)
	var start:=int(state.tick)
	if start<0 or end<start:
		state.tick=end
		return
	if end<=start:
		return
	if not state.devices.is_empty():
		var grid:=topology(state.devices,positions)
		for i in range(maxi(start+1,end-MAX_CATCHUP+1),end+1):
			tick(state,machines,chests,plots,positions,wet,grid,seed_value,float(i)*TICK)
	state.tick=end

static func valid(raw:Variant,buildings:Dictionary,machines:Dictionary,elapsed:float,sector:String)->bool:
	if not raw is Dictionary or not raw.get("devices") is Dictionary or not raw.get("repeat") is Dictionary or not Farm.integer(raw.get("tick"),-1,floori(elapsed/TICK)):
		return false
	var devices:Dictionary=raw.devices
	if devices.size()>MAX_DEVICES or raw.repeat.size()>Machine.MAX_MACHINES:
		return false
	var endpoints:Dictionary=machines.duplicate()
	if sector=="0,0":
		for id in ["furnace","recycler"]:
			if not endpoints.has(id):
				endpoints[id]=Machine.make(id)
	var chests:Dictionary={}
	for id in buildings:
		if buildings[id].kind in KINDS and not devices.has(id):
			return false
		if buildings[id].kind=="chest":
			chests[id]=true
	for id in raw.repeat:
		if not endpoints.has(id) or not Farm.integer(raw.repeat[id],-1,999) or raw.repeat[id]==0:
			return false
	for id in devices:
		var row:Variant=devices[id]
		if not buildings.has(id) or not row is Dictionary or row.get("kind")!=buildings[id].kind or row.kind not in KINDS or not row.get("enabled") is bool:
			return false
		var schema:=make(row.kind)
		if row.size()!=schema.size():
			return false
		for field in row:
			if not schema.has(field):
				return false
		if row.kind in ROUTES:
			if not row.get("source") is String or not row.get("dest") is String or not row.get("filter") is String or not filter_valid(row.kind,row.filter):
				return false
			if row.source!="" and row.source not in candidates(row.kind,"source",devices,endpoints,chests):
				return false
			if row.dest!="" and row.dest not in candidates(row.kind,"dest",devices,endpoints,chests):
				return false
			if row.source!="" and row.source==row.dest:
				return false
		if row.kind=="battery" and not Farm.integer(row.get("charge"),0,BATTERY_CAP):
			return false
		if row.kind=="generator" and (not Farm.integer(row.get("fuel"),0,FUEL_CAP) or not Farm.integer(row.get("reserve"),0,12)):
			return false
		if WATER_CAP.has(row.kind) and not Farm.integer(row.get("water"),0,int(WATER_CAP[row.kind])):
			return false
	return true
