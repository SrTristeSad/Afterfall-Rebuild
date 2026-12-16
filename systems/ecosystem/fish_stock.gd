extends RefCounted
## Catch pressure is stored per local water cell, not tied to loaded visuals.
const CELL:=12.0
const STOCK:=3
const RESPAWN:=720.0
const MAX_CELLS:=128
static func key(local:Vector3)->String:
	return "%d,%d" % [floori(local.x/CELL),floori(local.z/CELL)]
static func active(rows:Dictionary,id:String,elapsed:float)->Array:
	var result:Array=[]
	for t in rows.get(id,[]):
		if float(t)>elapsed:
			result.append(t)
	return result
static func available(rows:Dictionary,id:String,elapsed:float)->bool:
	return active(rows,id,elapsed).size()<STOCK and (rows.has(id) or rows.size()<MAX_CELLS)
static func catch_fish(rows:Dictionary,id:String,elapsed:float,inv:RefCounted)->bool:
	if not available(rows,id,elapsed) or not inv.change({"raw_fish":1}):
		return false
	var times:=active(rows,id,elapsed)
	times.append(elapsed+RESPAWN)
	rows[id]=times
	return true
static func prune(rows:Dictionary,elapsed:float)->void:
	for id in rows.keys():
		var times:=active(rows,id,elapsed)
		if times.is_empty():
			rows.erase(id)
		else:
			rows[id]=times
static func valid(rows:Variant,elapsed:float)->bool:
	if not rows is Dictionary or rows.size()>MAX_CELLS:
		return false
	for id in rows:
		if not id is String or id.length()>12 or not rows[id] is Array or rows[id].size()>STOCK:
			return false
		var parts:Array=id.split(",")
		if parts.size()!=2:
			return false
		for p in parts:
			if not p.is_valid_int() or absi(int(p))>11:
				return false
		for t in rows[id]:
			if not (t is float or t is int) or not is_finite(float(t)) or t<0.0 or t>elapsed+RESPAWN+0.1:
				return false
	return true
