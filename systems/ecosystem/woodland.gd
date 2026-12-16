extends RefCounted
## Deterministic, bounded woodland succession driven only by the world clock.
const Farm=preload("res://systems/agriculture/farm.gd")
const DAY:=720.0
const MATURE:=3.0*DAY
const MAX_TREES:=32
const MAX_CATCHUP_DAYS:=6

static func initial()->Dictionary:
	return {"day":0,"trees":{}}

static func valid(value:Variant,elapsed:float)->bool:
	if not value is Dictionary or not Farm.integer(value.get("day"),0,floori(elapsed/DAY)) or not value.get("trees") is Dictionary or value.trees.size()>MAX_TREES:
		return false
	for id in value.trees:
		var row:Variant=value.trees[id]
		if not id is String or not id.begins_with("wildtree_") or not id.trim_prefix("wildtree_").is_valid_int() or id!="wildtree_%d"%int(id.trim_prefix("wildtree_")) or int(id.trim_prefix("wildtree_"))<=0 or int(id.trim_prefix("wildtree_"))>int(value.day) or not row is Dictionary:
			return false
		if not Farm.number(row.get("x"),-110,110) or not Farm.number(row.get("z"),-110,110) or not Farm.number(row.get("born"),0,elapsed) or float(row.born)!=float(int(id.trim_prefix("wildtree_")))*DAY:
			return false
		if not row.get("pine") is bool or not Farm.integer(row.get("variant"),0,2) or not Farm.number(row.get("angle"),0,TAU):
			return false
	return true

static func stage(row:Dictionary,elapsed:float)->int:
	return clampi(floori(maxf(0.0,elapsed-float(row.born))/DAY),0,3)

static func height(stage_value:int)->float:
	return [0.65,1.4,2.7,4.5][clampi(stage_value,0,3)]

static func plan_days(data:Dictionary,elapsed:float)->Array[int]:
	var today:=floori(elapsed/DAY)
	var first:=maxi(int(data.day)+1,today-MAX_CATCHUP_DAYS+1)
	var days:Array[int]=[]
	for d in range(first,today+1):
		days.append(d)
	return days

static func candidate(seed_value:int,day:int,parents:Array,attempt:int)->Dictionary:
	if parents.is_empty():
		return {}
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value ^ (day*196613) ^ (attempt*83531)
	var parent:Vector2=parents[rng.randi_range(0,parents.size()-1)]
	var angle:=rng.randf_range(0,TAU)
	var point:=parent+Vector2(cos(angle),sin(angle))*rng.randf_range(3.8,8.5)
	return {"x":point.x,"z":point.y,"born":float(day)*DAY,"pine":rng.randf()<0.52,"variant":rng.randi_range(0,2),"angle":rng.randf_range(0,TAU)}
