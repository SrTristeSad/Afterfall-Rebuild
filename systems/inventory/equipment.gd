extends RefCounted
## References never create extra copies: the item remains in a real slot.
## A worn pack is protected from removal until the inventory can shrink.
const Catalog=preload("res://data/item_catalog.gd")
const Inventory=preload("res://systems/inventory/inventory.gd")
const QUICK_COUNT:=8
const LEGACY_COUNT:=4
const PACK_CAPACITY:=20
var hand: String=""
var backpack: String=""
var torso: String=""
var quick: Array[String]=["","","",""] # legacy save compatibility only
var selected:int=-1

func quick_count()->int:
	return 2 if backpack.is_empty() else QUICK_COUNT

func active_item(inv:RefCounted)->String:
	return str(inv.slot(selected).get("id","")) if selected>=0 and selected<quick_count() else ""

func active_index(inv:RefCounted,id:String)->int:
	var item:Dictionary=inv.slot(selected)
	return selected if id!="" and active_item(inv)==id and int(item.get("condition",1))>0 else -1

func support_index(inv:RefCounted,id:String="")->int:
	if selected not in [0,1]: return -1
	var index:int=1-selected
	var item:Dictionary=inv.slot(index)
	return index if not item.is_empty() and (id=="" or item.id==id) and int(item.get("condition",1))>0 else -1

func support_item(inv:RefCounted)->String:
	return str(inv.slot(support_index(inv)).get("id",""))

func activate(inv:RefCounted,index:int)->bool:
	if index<0 or index>=quick_count(): return false
	selected=index
	sync(inv)
	return true

func cycle(inv:RefCounted,step:int)->void:
	activate(inv,posmod(selected+step,quick_count()) if selected>=0 else (0 if step>0 else quick_count()-1))

func switch_hand(inv:RefCounted)->void:
	activate(inv,1-selected if selected in [0,1] else 0)

func place_quick(inv:RefCounted,source:int,index:int)->bool:
	if index<0 or index>=quick_count() or inv.slot(source).is_empty(): return false
	if source!=index and not inv.swap_slots(source,index): return false
	sync(inv)
	return true

func equip(inv: RefCounted,id: String,source:int=-1) -> bool:
	if not Catalog.has(id) or inv.amount(id)<=0:
		return false
	if Catalog.max_condition(id)>0 and inv.best_usable_slot(id)<0:
		return false
	match Catalog.definition(id).get("equip",""):
		"hand":
			if source<0: source=inv.best_usable_slot(id)
			if inv.slot(source).get("id","")!=id or int(inv.slot(source).get("condition",1))<=0: return false
			var dest:int=source
			if source>=quick_count():
				dest=selected if selected>=0 else 0
				for i in quick_count():
					if inv.slot(i).is_empty():
						dest=i
						break
				if not place_quick(inv,source,dest): return false
			return activate(inv,dest)
		"torso":
			torso=id
			return true
		"backpack":
			if not inv.resize_capacity(PACK_CAPACITY):
				return false
			backpack=id
			return true
	return false

func unequip(inv: RefCounted,id: String) -> bool:
	if hand==id:
		hand=""
		selected=-1
		return true
	if torso==id:
		torso=""
		return true
	if backpack==id:
		if not inv.resize_capacity(Inventory.BASE_CAPACITY):
			return false
		backpack=""
		if selected>=quick_count(): selected=-1
		sync(inv)
		return true
	return false

func can_remove(inv: RefCounted,id: String,qty: int) -> bool:
	return backpack.is_empty() or id!=backpack or int(inv.amount(id))-qty>0

func sync(inv: RefCounted) -> void:
	var id:=active_item(inv)
	hand=id if Catalog.definition(id).get("equip","")=="hand" and active_index(inv,id)>=0 else ""
	if not torso.is_empty() and inv.best_usable_slot(torso)<0:
		torso=""

func bind(inv: RefCounted,id: String,index: int) -> bool:
	if index<0 or index>=quick_count() or id.is_empty(): return false
	var source:int=-1
	for i in inv.capacity:
		if inv.slot(i).get("id","")==id:
			source=i
			break
	return place_quick(inv,source,index)

func snapshot() -> Dictionary:
	return {"hand":hand,"backpack":backpack,"torso":torso,"quick":quick.duplicate(),"selected":selected}

static func expected_capacity(data: Dictionary) -> int:
	return PACK_CAPACITY if data.get("backpack","")=="backpack" else Inventory.BASE_CAPACITY

func restore(data: Variant, inv: RefCounted) -> bool:
	if not data is Dictionary:
		return false
	var h: Variant=data.get("hand","")
	var b: Variant=data.get("backpack","")
	var t: Variant=data.get("torso","")
	var q: Variant=data.get("quick",["","","",""])
	if not h is String or not b is String or not t is String or not q is Array or q.size()!=LEGACY_COUNT:
		return false
	if h!="" and (Catalog.definition(h).get("equip")!="hand" or inv.best_usable_slot(h)<0):
		return false
	if t!="" and (Catalog.definition(t).get("equip")!="torso" or inv.best_usable_slot(t)<0):
		return false
	if b!="" and (b!="backpack" or inv.amount(b)<=0):
		return false
	if inv.capacity!=expected_capacity(data):
		return false
	for id in q:
		if not id is String or (id!="" and not Catalog.quickable(id)):
			return false
	hand=h
	backpack=b
	torso=t
	quick.assign(q)
	if data.has("selected"):
		var value:Variant=data.selected
		if not (value is int or value is float) or not is_finite(float(value)) or float(value)!=floorf(float(value)) or value < -1 or value>=quick_count(): return false
		selected=int(value)
		sync(inv)
		return hand==h
	# Old shortcuts were ID references. Move owned stacks into real slots;
	# retain every displaced item and prioritize the formerly equipped tool.
	for i in mini(quick_count(),LEGACY_COUNT):
		if q[i]!="": bind(inv,q[i],i)
	if h!="": equip(inv,h)
	else: selected=-1
	quick.assign(["","","",""])
	sync(inv)
	return true


func protect(inv: RefCounted,damage: int) -> int:
	if damage<=0 or torso.is_empty():
		return maxi(0,damage)
	var index: int=inv.best_usable_slot(torso)
	if index<0:
		return damage
	var reduced:=maxi(1,ceili(damage*(1.0-float(Catalog.definition(torso).protection))))
	inv.wear(index,maxi(1,damage-reduced))
	sync(inv)
	return reduced
