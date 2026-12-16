extends RefCounted
## Fictional water treatment, consuming recovered containers and fuel.
## One initial field kitchen, ready product stays until the player collects.
const DURATION:=12.0
const BATCH:=2
const CAPACITY:=6
var pending:int=0
var ready:int=0
var remaining:float=0.0
var fish_pending:int=0
var fish_ready:int=0
var meat_pending:int=0
var meat_ready:int=0

func start(inv:RefCounted)->bool:
	if pending>0 or fish_pending>0 or meat_pending>0 or ready>=CAPACITY:
		return false
	var amount:int=mini(BATCH,mini(CAPACITY-ready,inv.amount("raw_water")))
	if amount<=0 or not inv.change({"raw_water":-amount,"wood":-1}):
		return false
	pending=amount
	remaining=DURATION
	return true

func step(dt:float)->void:
	if (pending<=0 and fish_pending<=0 and meat_pending<=0) or dt<=0 or not is_finite(dt):
		return
	remaining=maxf(0.0,remaining-dt)
	if remaining==0.0:
		ready+=pending
		pending=0
		fish_ready+=fish_pending
		fish_pending=0
		meat_ready+=meat_pending
		meat_pending=0

func collect(inv:RefCounted)->bool:
	if ready<=0 or not inv.change({"clean_water":1}):
		return false
	ready-=1
	return true

func start_fish(inv:RefCounted)->bool:
	if pending>0 or fish_pending>0 or meat_pending>0 or fish_ready>=CAPACITY or not inv.change({"raw_fish":-1,"wood":-1}):
		return false
	fish_pending=1
	remaining=DURATION
	return true

func collect_fish(inv:RefCounted)->bool:
	if fish_ready<=0 or not inv.change({"cooked_fish":1}):
		return false
	fish_ready-=1
	return true

func start_meat(inv:RefCounted)->bool:
	if pending>0 or fish_pending>0 or meat_pending>0 or meat_ready>=CAPACITY or not inv.change({"raw_meat":-1,"wood":-1}):
		return false
	meat_pending=1
	remaining=DURATION
	return true

func collect_meat(inv:RefCounted)->bool:
	if meat_ready<=0 or not inv.change({"cooked_meat":1}):
		return false
	meat_ready-=1
	return true

static func fill(inv:RefCounted)->bool:
	return inv.change({"empty_bottle":-1,"raw_water":1})

func snapshot()->Dictionary:
	return {"pending":pending,"ready":ready,"remaining":remaining,"fish_pending":fish_pending,"fish_ready":fish_ready,"meat_pending":meat_pending,"meat_ready":meat_ready}

func restore(data:Variant)->bool:
	if not data is Dictionary:
		return false
	for key in ["pending","ready","remaining"]:
		var val:Variant=data.get(key)
		if not (val is int or val is float) or not is_finite(float(val)) or float(val)<0.0:
			return false
	for key in ["fish_pending","fish_ready","meat_pending","meat_ready"]:
		var value:Variant=data.get(key,0)
		if not (value is float or value is int) or not is_finite(float(value)) or value<0 or float(value)!=floorf(float(value)):
			return false
	var mp:=int(data.get("meat_pending",0))
	var mr:=int(data.get("meat_ready",0))
	var fp:=int(data.get("fish_pending",0))
	var fr:=int(data.get("fish_ready",0))
	var p:=int(data.pending)
	var r:=int(data.ready)
	var t:=float(data.remaining)
	if p!=float(data.pending) or r!=float(data.ready) or p>BATCH or r+p>CAPACITY or t>DURATION or ((p+fp+mp)==0)!=(t==0) or fp>1 or fr+fp>CAPACITY or mp>1 or mr+mp>CAPACITY or (int(p>0)+int(fp>0)+int(mp>0)>1):
		return false
	pending=p
	ready=r
	remaining=t
	fish_pending=fp
	fish_ready=fr
	meat_pending=mp
	meat_ready=mr
	return true
