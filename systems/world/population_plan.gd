extends RefCounted
## Stable, contextual expansion of the old roadside stock. Coordinates are local.
## Plans do not depend on visit order, collected objects, or the active scene.
const Layout=preload("res://systems/world/world_layout.gd")
const Sites=preload("res://systems/world/exploration_sites.gd")
const Terrain=preload("res://systems/world/terrain.gd")
const MAX_THREATS=8
const MAX_FIELD_CARS=2
const STOCK={
	"salvage_switchboard":["Painel elétrico",{"scrap_steel":2}],
	"salvage_window":["Janela retirada",{"scrap_aluminum":3}],
	"salvage_barrel":["Contentor plástico",{"scrap_plastic":4}],
	"salvage_pallet":["Palete danificado",{"wood":3}],
	"salvage_seat":["Banco abandonado",{"scrap_iron":3}],
	"salvage_pump":["Bomba industrial",{"scrap_steel":4}],
	"salvage_rubble":["Entulho de demolição",{"recovered_rubble":3}],
	"salvage_tires":["Pilha de pneus",{"salvaged_tire":2}],
	"salvage_appliance":["Aparelho descartado",{"salvaged_appliance":1}]
}
const BY_SITE={
	"house":["salvage_window","salvage_appliance","salvage_seat","salvage_switchboard","salvage_pallet"],
	"outpost":["salvage_rubble","salvage_tires","salvage_switchboard","salvage_barrel","salvage_pallet"],
	"garage":["salvage_tires","salvage_pump","salvage_switchboard","salvage_barrel","salvage_pallet","salvage_tires"],
	"depot":["salvage_pallet","salvage_barrel","salvage_switchboard","salvage_pump","salvage_pallet","salvage_rubble"],
	"rural":["salvage_pump","salvage_pallet","salvage_barrel","salvage_tires"],
	"clinic":["salvage_appliance","salvage_switchboard","salvage_window","salvage_seat"],
	"store":["salvage_appliance","salvage_window","salvage_pallet","salvage_barrel"],
	"forest":["salvage_rubble","salvage_tires","salvage_barrel","salvage_pallet"]
}
static func dry_flat(terrain:RefCounted,p:Vector2,radius:float,slope:float)->bool:
	if absf(p.x)>110.0 or absf(p.y)>110.0: return false
	var low:float=terrain.height_at(p.x,p.y)
	var high:=low
	for i in 8:
		var q:=p+Vector2.from_angle(TAU*i/8.0)*radius
		var y:float=terrain.height_at(q.x,q.y)
		low=minf(low,y)
		high=maxf(high,y)
	return low>Terrain.WATER_Y+0.05 and high-low<=slope

static func clear_point(p:Vector2,radius:float,description:Dictionary,site:Dictionary,occupied:Array)->bool:
	# Existing road props and all seven legacy cars sit on the north/south road.
	if absf(p.x)<8.0 or absf(p.y-16.0)<3.7: return false
	if description.kind!="forest":
		var main:Vector2=description.at
		if p.distance_to(main)<11.0+radius: return false
		var margin:=3.7+radius
		if absf(p.y-main.y-5.0)<margin and p.x>=minf(0.0,main.x)-margin and p.x<=maxf(0.0,main.x)+margin: return false
	if Sites.near(site,p,radius+1.0): return false
	for row in occupied:
		if p.distance_to(row.at)<radius+float(row.radius)+0.6: return false
	return true

static func candidates(center:Vector2,rng:RandomNumberGenerator)->Array[Vector2]:
	var result:Array[Vector2]=[]
	# Distinct yards/frontage, not a row of identical objects.
	var angles=[0.0,PI/2,PI,PI*1.5,PI/4,PI*3/4,PI*5/4,PI*7/4]
	var start:=rng.randi_range(0,7)
	for d in [13.5,18.0,23.0,29.0]:
		for i in 8:
			var at:Vector2=center+Vector2.from_angle(angles[(i+start)%8]+rng.randf_range(-0.12,0.12))*d
			result.append(at)
	return result

static func pick(terrain:RefCounted,options:Array[Vector2],radius:float,slope:float,description:Dictionary,site:Dictionary,occupied:Array)->Dictionary:
	for p in options:
		if not clear_point(p,radius,description,site,occupied) or not dry_flat(terrain,p,radius,slope): continue
		var row:Dictionary={"at":p,"radius":radius}
		occupied.append(row)
		return row
	return {}

static func road_options(rng:RandomNumberGenerator)->Array[Vector2]:
	var result:Array[Vector2]=[]
	var side:=1.0 if rng.randf()<0.5 else -1.0
	var shift:=rng.randi_range(0,7)
	var distances=[18.0,30.0,42.0,54.0,66.0,78.0,90.0,102.0]
	for i in 8:
		var x:float=distances[(i+shift)%8]*side
		for z in [10.0,22.0]:
			result.append(Vector2(x,z))
			result.append(Vector2(-x,z))
	return result

static func make(seed_value:int,coord:Vector2i,terrain:RefCounted,description:Dictionary,site:Dictionary)->Dictionary:
	var plan:Dictionary={"salvage":[],"cars":[],"infected":[],"reserved":[]}
	# The protected starter area retains its established accessible resources.
	if coord==Vector2i.ZERO: return plan
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value^91084931
	var occupied:Array=plan.reserved
	var inhabited:bool=description.kind!="forest" or not site.is_empty()
	var kind:String=site.get("kind",description.kind)
	var center:Vector2=site.get("at",description.at)
	# Prefer cars on level shoulders of the east/west road or near a site.
	var roads:=road_options(rng)
	var car_count:int=2 if kind in ["garage","depot"] else (1 if inhabited or rng.randf()<0.22 else 0)
	for slot in car_count:
		var row:=pick(terrain,roads,3.2,0.55,description,site,occupied)
		if row.is_empty(): continue
		row["slot"]=slot
		row["yaw"]=PI/2.0 if rng.randf()<0.5 else -PI/2.0
		var roll:=rng.randf()
		row["condition"]="ready" if roll<0.16 else ("dry" if roll<0.40 else ("damaged" if roll<0.78 else "wreck"))
		row["seed"]=rng.randi()
		plan.cars.append(row)
	# Local stock focuses on the actual building's function, while roadside
	# spills and abandoned tires create smaller encounters between sites.
	var items:Array=BY_SITE[kind].duplicate()
	if not inhabited:
		items=items.slice(rng.randi_range(0,2))
		items.resize(mini(items.size(),2))
	var yard:=candidates(center,rng) if inhabited else roads
	for slot in items.size():
		var source:String=items[slot]
		var row:=pick(terrain,yard,1.0,0.85,description,site,occupied)
		if row.is_empty(): row=pick(terrain,roads,1.0,0.85,description,site,occupied)
		if row.is_empty(): continue
		row["profile"]=source
		row["id"]=source+"@"+str(slot)
		row["yaw"]=rng.randf_range(-PI,PI)
		plan.salvage.append(row)
	# Separate small clusters: in populated regions, infected guard actual
	# locations; forests only have occasional additional roadside wanderers.
	var count:int=5 if kind in ["garage","depot"] else (3 if inhabited else int(rng.randf()<0.45))
	var ring:=candidates(center,rng) if inhabited else roads
	for i in count:
		var row:=pick(terrain,ring,1.3,1.15,description,site,occupied)
		if row.is_empty(): row=pick(terrain,roads,1.3,1.15,description,site,occupied)
		if row.is_empty(): continue
		row["id"]="zombie_"+str(3+i)
		row["yaw"]=rng.randf_range(-PI,PI)
		plan.infected.append(row)
	return plan

static func reserved_near(plan:Dictionary,point:Vector2,margin:float)->bool:
	for row in plan.get("reserved",[]):
		if point.distance_to(row.at)<float(row.radius)+margin: return true
	return false

static func valid_infected_id(id:String)->bool:
	if not id.begins_with("zombie_"): return false
	var suffix:=id.trim_prefix("zombie_")
	return suffix.is_valid_int() and int(suffix)>=0 and int(suffix)<MAX_THREATS and suffix==str(int(suffix))
