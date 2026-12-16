extends RefCounted
## Fictional water treatment, consuming recovered containers and fuel.
## One initial field kitchen, ready product stays until the player collects.
const DURATION:=12.0
const BATCH:=2
const CAPACITY:=6
var pending:int=0
var ready:int=0
var remaining:float=0.0

func start(inv:RefCounted)->bool:
	if pending>0 or ready>=CAPACITY:
		return false
	var amount:int=mini(BATCH,mini(CAPACITY-ready,inv.amount("raw_water")))
	if amount<=0 or not inv.change({"raw_water":-amount,"wood":-1}):
		return false
	pending=amount
	remaining=DURATION
	return true

func step(dt:float)->void:
	if pending<=0 or dt<=0 or not is_finite(dt):
		return
	remaining=maxf(0.0,remaining-dt)
	if remaining==0.0:
		ready+=pending
		pending=0

func collect(inv:RefCounted)->bool:
	if ready<=0 or not inv.change({"clean_water":1}):
		return false
	ready-=1
	return true

static func fill(inv:RefCounted)->bool:
	return inv.change({"empty_bottle":-1,"raw_water":1})

func snapshot()->Dictionary:
	return {"pending":pending,"ready":ready,"remaining":remaining}

func restore(data:Variant)->bool:
	if not data is Dictionary:
		return false
	for key in ["pending","ready","remaining"]:
		var val:Variant=data.get(key)
		if not (val is int or val is float) or not is_finite(float(val)) or float(val)<0.0:
			return false
	var p:=int(data.pending)
	var r:=int(data.ready)
	var t:=float(data.remaining)
	if p!=float(data.pending) or r!=float(data.ready) or p>BATCH or r+p>CAPACITY or t>DURATION or (p==0)!=(t==0):
		return false
	pending=p
	ready=r
	remaining=t
	return true
