extends RefCounted
## Fictional gameplay timings, unrelated to real vehicle fire behavior.
const MAX_SECONDS:=40.0
const BLAST_RADIUS:=6.0
const HEAT_RADIUS:=4.0

static func burning(row:Dictionary)->bool:
	return float(row.get("fire_remaining",0.0))>0.0

static func ignite(row:Dictionary)->void:
	row.fire_remaining=clampf(15.0+float(row.fuel)*0.25,15.0,MAX_SECONDS)
	row.fuel=0.0
	row.components.engine=0.0
	row.components.tank=0.0

static func step(row:Dictionary,dt:float)->float:
	var before:float=float(row.get("fire_remaining",0.0))
	if before<=0.0 or dt<=0.0: return 0.0
	var active:=minf(before,dt)
	row.fire_remaining=maxf(0.0,before-active)
	return active

static func heat_damage(distance:float,seconds:float)->float:
	return maxf(0.0,1.0-distance/HEAT_RADIUS)*4.0*maxf(0.0,seconds)

static func blast_damage(distance:float)->float:
	return maxf(0.0,1.0-distance/BLAST_RADIUS)*24.0
