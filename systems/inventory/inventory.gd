extends RefCounted
const Catalog = preload("res://data/item_catalog.gd")
var contents: Dictionary = {}
var capacity: int = 12

func slots_used(items: Variant = null) -> int:
	if items == null:
		items = contents
	var result := 0
	for id in items:
		if not Catalog.has(str(id)) or int(items[id]) <= 0:
			continue
		result += ceili(float(items[id]) / Catalog.max_stack(str(id)))
	return result

func amount(id: String) -> int:
	return int(contents.get(id, 0))

## All-or-nothing transaction: validate every mutation before committing.
func change(delta: Dictionary) -> bool:
	var trial := contents.duplicate()
	for id in delta:
		if not Catalog.has(str(id)) or not delta[id] is int:
			return false
		var qty := int(trial.get(id, 0)) + int(delta[id])
		if qty < 0:
			return false
		if qty == 0:
			trial.erase(id)
		else:
			trial[id] = qty
	if slots_used(trial) > capacity:
		return false
	contents = trial
	return true

func transfer_to(target: RefCounted, id: String, qty: int) -> bool:
	if target == self or qty <= 0 or amount(id) < qty:
		return false
	if not target.change({id: qty}):
		return false
	var ok := change({id: -qty})
	if not ok:
		target.change({id: -qty})
	return ok

func restore(data: Dictionary) -> bool:
	var trial: Dictionary = {}
	for id in data:
		var n: Variant = data[id]
		if not Catalog.has(str(id)) or not (n is int or n is float):
			return false
		if not is_finite(float(n)) or float(n) != floorf(float(n)) or float(n) < 1 or float(n) > 10000:
			return false
		trial[id] = int(n)
	if slots_used(trial) > capacity:
		return false
	contents = trial
	return true
