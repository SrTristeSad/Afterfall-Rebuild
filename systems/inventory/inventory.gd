extends RefCounted
## The slot array is the single source of truth. Callers using aggregate
## counts (crafting, foundry, consumption) still go through atomic mutations.
const Catalog = preload("res://data/item_catalog.gd")
const BASE_CAPACITY := 12
const MAX_CAPACITY := 32
var capacity: int = BASE_CAPACITY
var _slots: Array = []
var contents: Dictionary:
	get:
		return totals(_slots)

static func totals(slots: Array) -> Dictionary:
	var result: Dictionary={}
	for slot in slots:
		if slot is Dictionary and not slot.is_empty():
			var id: String=slot.id
			result[id]=int(result.get(id,0))+int(slot.qty)
	return result

func ensure_slots() -> void:
	if _slots.size()<capacity:
		_slots.resize(capacity)

func slots_snapshot() -> Array:
	ensure_slots()
	return _slots.duplicate(true)

func slot(index: int) -> Dictionary:
	ensure_slots()
	return _slots[index].duplicate() if index>=0 and index<capacity and _slots[index] is Dictionary else {}

func slots_used(items: Variant = null) -> int:
	if items is Dictionary:
		var n:=0
		for id in items:
			if Catalog.has(str(id)) and int(items[id])>0:
				n+=ceili(float(items[id])/Catalog.max_stack(str(id)))
		return n
	ensure_slots()
	var count:=0
	for item in _slots:
		if item is Dictionary:
			count+=1
	return count

func amount(id: String) -> int:
	return int(contents.get(id,0))

static func put(trial: Array,id: String,qty: int) -> bool:
	var left:=qty
	for i in range(trial.size()):
		if trial[i] is Dictionary and trial[i].id==id:
			var add:=mini(left,Catalog.max_stack(id)-int(trial[i].qty))
			trial[i].qty+=add
			left-=add
			if left==0:
				return true
	for i in range(trial.size()):
		if trial[i]==null:
			var add:=mini(left,Catalog.max_stack(id))
			trial[i]={"id":id,"qty":add}
			left-=add
			if left==0:
				return true
	return left==0

static func take(trial: Array,id: String,qty: int) -> bool:
	var left:=qty
	for i in range(trial.size()-1,-1,-1):
		if trial[i] is Dictionary and trial[i].id==id:
			var remove:=mini(left,int(trial[i].qty))
			trial[i].qty-=remove
			left-=remove
			if trial[i].qty==0:
				trial[i]=null
			if left==0:
				return true
	return left==0

func change(delta: Dictionary) -> bool:
	var trial:=slots_snapshot()
	for id in delta:
		if not id is String or not Catalog.has(id) or not delta[id] is int or absi(delta[id])>10000:
			return false
		if delta[id]<0 and not take(trial,id,-delta[id]):
			return false
	for id in delta:
		if delta[id]>0 and not put(trial,id,delta[id]):
			return false
	_slots=trial
	return true

func transfer_to(target: RefCounted,id: String,qty: int) -> bool:
	if target==self or qty<=0 or not Catalog.has(id):
		return false
	var source_trial:=slots_snapshot()
	var target_trial: Array=target.slots_snapshot()
	if not take(source_trial,id,qty) or not put(target_trial,id,qty):
		return false
	_slots=source_trial
	target._slots=target_trial
	return true

func take_slot(index: int,id: String,qty: int) -> bool:
	var item:=slot(index)
	if item.is_empty() or item.id!=id or qty<=0 or qty>item.qty:
		return false
	_slots[index]=null if qty==item.qty else {"id":id,"qty":int(item.qty)-qty}
	return true

func transfer_slot(target: RefCounted,source: int,qty: int) -> bool:
	var item:=slot(source)
	if target==self or item.is_empty() or qty<=0 or qty>item.qty:
		return false
	var trial: Array=target.slots_snapshot()
	if not put(trial,item.id,qty):
		return false
	if not take_slot(source,item.id,qty):
		return false
	target._slots=trial
	return true

func move_slot(target: RefCounted,source: int,destination: int,qty: int) -> bool:
	if source<0 or source>=capacity or destination<0 or destination>=target.capacity or (target==self and source==destination):
		return false
	var a:=slot(source)
	var b: Dictionary=target.slot(destination)
	if a.is_empty() or qty<=0 or qty>int(a.qty):
		return false
	if not b.is_empty() and b.id!=a.id:
		# Swapping dissimilar stacks is only allowed inside one inventory.
		if target!=self or qty!=int(a.qty):
			return false
		_slots[source]=b
		_slots[destination]=a
		return true
	var merged:=qty+int(b.get("qty",0))
	if merged>Catalog.max_stack(a.id):
		return false
	_slots[source]=null if qty==int(a.qty) else {"id":a.id,"qty":int(a.qty)-qty}
	target._slots[destination]={"id":a.id,"qty":merged}
	return true

func split(index: int,qty: int) -> bool:
	var item:=slot(index)
	if item.is_empty() or qty<=0 or qty>=item.qty:
		return false
	for i in range(capacity):
		if _slots[i]==null:
			return move_slot(self,index,i,qty)
	return false

func organize() -> void:
	var counts:=contents
	var keys:=counts.keys()
	keys.sort_custom(func(a: String,b: String) -> bool:
		var ca:=str(Catalog.definition(a).category)
		var cb:=str(Catalog.definition(b).category)
		return ca<cb if ca!=cb else a<b)
	var ordered: Dictionary={}
	for key in keys:
		ordered[key]=counts[key]
	restore(ordered)

func resize_capacity(value: int) -> bool:
	if value<1 or value>MAX_CAPACITY or slots_used()>value:
		return false
	if value<capacity:
		var compact: Array=[]
		for item in _slots:
			if item!=null:
				compact.append(item)
		_slots=compact
	capacity=value
	_slots.resize(capacity)
	return true

func restore(data: Dictionary) -> bool:
	var trial: Array=[]
	trial.resize(capacity)
	for id in data:
		var n: Variant=data[id]
		if not id is String or not Catalog.has(id) or not (n is int or n is float):
			return false
		if not is_finite(float(n)) or float(n)!=floorf(float(n)) or n<1 or n>10000 or not put(trial,id,int(n)):
			return false
	_slots=trial
	return true

func restore_slots(raw: Variant) -> bool:
	if not raw is Array or raw.size()!=capacity:
		return false
	var trial: Array=[]
	for item in raw:
		if item==null:
			trial.append(null)
			continue
		if not item is Dictionary or not item.get("id") is String or not Catalog.has(item.id):
			return false
		var n: Variant=item.get("qty")
		if not (n is int or n is float) or not is_finite(float(n)) or float(n)!=floorf(float(n)) or n<1 or n>Catalog.max_stack(item.id):
			return false
		trial.append({"id":item.id,"qty":int(n)})
	_slots=trial
	return true
