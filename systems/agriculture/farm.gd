extends RefCounted
## Fixed game-clock ticks make streaming and save/load independent of frame rate.
const Weather=preload("res://systems/environment/weather.gd")
const Clock=preload("res://systems/environment/day_cycle.gd")
const CELL:=2.0
const LIMIT:=59
const MAX_PLOTS:=96
const TICK:=30.0
const CROPS:={
	"greens":{"title":"Alface","seed":"seed_greens","product":"lettuce","duration":360.0,"yield":3},
	"carrot":{"title":"Cenoura","seed":"seed_carrot","product":"carrot","duration":480.0,"yield":3},
	"tomato":{"title":"Tomate","seed":"seed_tomato","product":"tomato","duration":540.0,"yield":4},
	"apple":{"title":"Macieira","seed":"seed_apple","product":"apple","duration":1080.0,"yield":3}
}
static func cell_at(at:Vector3)->Vector2i:
	return Vector2i(roundi(at.x/CELL),roundi(at.z/CELL))
static func id(cell:Vector2i)->String:
	return "plot_%d_%d" % [cell.x,cell.y]
static func cell_of(row:Dictionary)->Vector2i:
	return Vector2i(int(row.cell[0]),int(row.cell[1]))
static func make(cell:Vector2i,y:float,elapsed:float,fertility:float)->Dictionary:
	return {"cell":[cell.x,cell.y],"y":y,"kind":"","progress":0.0,"moisture":0.65,"fertility":fertility,"tick":floori(elapsed/TICK),"tree":false}
static func advance(row:Dictionary,seed_value:int,elapsed:float)->bool:
	var end:=floori(elapsed/TICK)
	var start:=int(row.tick)
	if end<=start:
		return false
	# Long absences use a bounded historical window; no wall-clock progress.
	start=maxi(start,end-480)
	var old:=stage(row)
	for i in range(start+1,end+1):
		var sample:=Weather.sample(seed_value,float(i)*TICK-15.0)
		var rain:float=sample.rain
		var heat:float=clampf((float(sample.temperature)-10.0)/13.0,0.15,1.25)
		row.moisture=clampf(float(row.moisture)+rain*0.35-0.035*heat,0.0,1.0)
		if row.kind!="" and row.progress<1.0 and row.moisture>0.12:
			var daylight:=Clock.hour_at(float(i)*TICK)
			var light:=1.0 if daylight>=6.0 and daylight<=19.0 else 0.35
			var speed:=heat*light*clampf(float(row.moisture)*1.7,0.18,1.0)*clampf(float(row.fertility)+0.25,0.3,1.0)
			row.progress=minf(1.0,float(row.progress)+TICK*speed/float(CROPS[row.kind].duration))
			if row.kind=="apple" and row.progress>=1.0:
				row.tree=true
	row.tick=end
	return old!=stage(row)
static func stage(row:Dictionary)->int:
	if row.kind=="":
		return -1
	if row.tree:
		return 3
	var p:=float(row.progress)
	return 3 if p>=1.0 else (2 if p>=0.55 else (1 if p>=0.2 else 0))
static func plant(row:Dictionary,kind:String,inv:RefCounted)->bool:
	if row.kind!="" or not CROPS.has(kind) or not inv.change({CROPS[kind].seed:-1}):
		return false
	row.kind=kind
	row.progress=0.0
	return true
static func water(row:Dictionary,inv:RefCounted)->bool:
	if row.moisture>=0.94:
		return false
	if not (inv.convert_one("raw_water","empty_bottle") or inv.convert_one("clean_water","empty_bottle")):
		return false
	row.moisture=minf(1.0,float(row.moisture)+0.65)
	return true
static func compost(row:Dictionary,inv:RefCounted)->bool:
	if row.fertility>=0.95 or not inv.change({"compost":-1}):
		return false
	row.fertility=minf(1.0,float(row.fertility)+0.45)
	return true
static func harvest(row:Dictionary,inv:RefCounted)->bool:
	if row.kind=="" or float(row.progress)<1.0:
		return false
	var crop:Dictionary=CROPS[row.kind]
	# Preserve entire mature crop if its combined output cannot fit.
	if not inv.change({crop.product:int(crop.yield),crop.seed:2}):
		return false
	row.fertility=maxf(0.15,float(row.fertility)-0.16)
	if row.kind=="apple":
		row.progress=0.40
	else:
		row.kind=""
		row.progress=0.0
	return true
static func number(v:Variant,a:float,b:float)->bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)>=a and float(v)<=b
static func integer(v:Variant,a:int,b:int)->bool:
	return number(v,a,b) and floorf(float(v))==float(v)
static func valid(raw:Variant,elapsed:float)->bool:
	if not raw is Dictionary or raw.size()>MAX_PLOTS:
		return false
	for key in raw:
		var row:Variant=raw[key]
		if not row is Dictionary or not row.get("cell") is Array or row.cell.size()!=2:
			return false
		if not integer(row.cell[0],-LIMIT,LIMIT) or not integer(row.cell[1],-LIMIT,LIMIT) or key!=id(cell_of(row)):
			return false
		if not row.get("kind") is String or (row.kind!="" and not CROPS.has(row.kind)) or not row.get("tree") is bool:
			return false
		if row.tree and row.kind!="apple":
			return false
		if not number(row.get("y"),0.0,50.0) or not integer(row.get("tick"),0,floori(elapsed/TICK)):
			return false
		for name in ["progress","moisture","fertility"]:
			if not number(row.get(name),0.0,1.0):
				return false
		if row.kind=="" and row.progress!=0.0:
			return false
	return true
