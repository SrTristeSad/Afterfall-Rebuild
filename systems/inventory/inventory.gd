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

static func put(trial: Array,id: String,qty: int,condition: int=-1) -> bool:
	var maximum:=Catalog.max_condition(id)
	if maximum>0 and condition<0:
		condition=maximum
	if maximum>0 and not Catalog.valid_condition(id,condition):
		return false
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
			if maximum>0:
				trial[i].condition=condition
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

func change(delta: Dictionary,commit:bool=true) -> bool:
	var trial:=slots_snapshot()
	for id in delta:
		if not id is String or not Catalog.has(id) or not delta[id] is int or absi(delta[id])>10000:
			return false
		if delta[id]<0 and not take(trial,id,-delta[id]):
			return false
	for id in delta:
		if delta[id]>0 and not put(trial,id,delta[id]):
			return false
	if commit:
		_slots=trial
	return true

func can_change(delta:Dictionary)->bool:
	return change(delta,false)

func convert_one(input_id:String,output_id:String,index:int=-1)->bool:
	# Preserve the exact selected slot and perform the conversion atomically.
	if input_id==output_id or not Catalog.has(input_id) or not Catalog.has(output_id) or Catalog.max_condition(input_id)>0:
		return false
	if index<0:
		return change({input_id:-1,output_id:1})
	var item:=slot(index)
	if item.get("id","")!=input_id:
		return false
	var trial:=slots_snapshot()
	trial[index].qty-=1
	if trial[index].qty==0:
		trial[index]=null
	if not put(trial,output_id,1):
		return false
	_slots=trial
	return true

func transfer_to(target: RefCounted,id: String,qty: int) -> bool:
	if target==self or qty<=0 or not Catalog.has(id):
		return false
	var source_trial:=slots_snapshot()
	var target_trial: Array=target.slots_snapshot()
	var left:=qty
	for i in range(source_trial.size()-1,-1,-1):
		var item: Variant=source_trial[i]
		if not item is Dictionary or item.id!=id:
			continue
		var n:=mini(left,int(item.qty))
		if not put(target_trial,id,n,int(item.get("condition",-1))):
			return false
		item.qty-=n
		if item.qty==0:
			source_trial[i]=null
		left-=n
		if left==0:
			break
	if left!=0:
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
	if not put(trial,item.id,qty,int(item.get("condition",-1))):
		return false
	if not take_slot(source,item.id,qty):
		return false
	target._slots=trial
	return true

func swap_slots(a:int,b:int)->bool:
	if a<0 or b<0 or a>=capacity or b>=capacity: return false
	ensure_slots()
	var previous:Variant=_slots[a]
	_slots[a]=_slots[b]
	_slots[b]=previous
	return true

func move_slot(target: RefCounted,source: int,destination: int,qty: int) -> bool:
	if source<0 or source>=capacity or destination<0 or destination>=target.capacity or (target==self and source==destination):
		return false
	var a:=slot(source)
	var b: Dictionary=target.slot(destination)
	if a.is_empty() or qty<=0 or qty>int(a.qty):
		return false
	if not b.is_empty() and (b.id!=a.id or a.has("condition")):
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
	target._slots[destination]=a.duplicate()
	target._slots[destination].qty=merged
	return true

func split(index: int,qty: int) -> bool:
	var item:=slot(index)
	if item.is_empty() or qty<=0 or qty>=item.qty:
		return false
	for i in range(capacity):
		if _slots[i]==null:
			return move_slot(self,index,i,qty)
	return false

func organize(preserve:int=0) -> void:
	var items:=slots_snapshot().slice(preserve).filter(func(item: Variant) -> bool: return item is Dictionary)
	items.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		var ca:=str(Catalog.definition(a.id).category)
		var cb:=str(Catalog.definition(b.id).category)
		return ca<cb if ca!=cb else a.id<b.id)
	var trial: Array=[]
	trial.resize(capacity-preserve)
	for item in items:
		if not put(trial,item.id,item.qty,int(item.get("condition",-1))):
			return
	_slots=slots_snapshot().slice(0,preserve)+trial

func resize_capacity(value: int) -> bool:
	if value<1 or value>MAX_CAPACITY or slots_used()>value:
		return false
	if value<capacity:
		ensure_slots()
		for i in range(value,capacity):
			if _slots[i]!=null:
				for j in value:
					if _slots[j]==null:
						_slots[j]=_slots[i]
						break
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
		var record:={"id":item.id,"qty":int(n)}
		var maximum:=Catalog.max_condition(item.id)
		if maximum>0:
			var condition: Variant=item.get("condition",maximum)
			if not Catalog.valid_condition(item.id,condition):
				return false
			record.condition=int(condition)
		elif item.has("condition"):
			return false
		trial.append(record)
	_slots=trial
	return true


func best_usable_slot(id: String) -> int:
	var best:=-1
	var condition:=0
	for i in range(capacity):
		var item:=slot(i)
		if item.get("id","")==id and int(item.get("condition",0))>condition:
			condition=int(item.condition)
			best=i
	return best

func wear(index: int,amount: int) -> bool:
	var item:=slot(index)
	if not item.has("condition") or amount<=0:
		return false
	_slots[index].condition=maxi(0,int(item.condition)-amount)
	return true

func add_record(id: String,qty: int,condition: int=-1,commit:bool=true) -> bool:
	if not Catalog.has(id) or qty<=0 or qty>10000:
		return false
	var trial:=slots_snapshot()
	if not put(trial,id,qty,condition):
		return false
	if commit: _slots=trial
	return true

func service_slot(index: int,inputs: Dictionary,outputs: Dictionary,repair: int=0,commit: bool=true) -> bool:
	var item:=slot(index)
	if not item.has("condition") or repair<0:
		return false
	var maximum:=Catalog.max_condition(item.id)
	if repair>0 and item.condition>=maximum:
		return false
	var trial:=slots_snapshot()
	if repair==0:
		trial[index]=null
	for id in inputs:
		if id==item.id or not Catalog.has(id) or inputs[id]<=0 or not take(trial,id,inputs[id]):
			return false
	for id in outputs:
		if not Catalog.has(id) or outputs[id]<=0 or not put(trial,id,outputs[id]):
			return false
	if repair>0:
		trial[index].condition=mini(maximum,int(item.condition)+repair)
	if commit:
		_slots=trial
	return true
