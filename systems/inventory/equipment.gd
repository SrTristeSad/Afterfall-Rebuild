extends RefCounted
## References never create extra copies: the item remains in a real slot.
## A worn pack is protected from removal until the inventory can shrink.
const Catalog=preload("res://data/item_catalog.gd")
const Inventory=preload("res://systems/inventory/inventory.gd")
const QUICK_COUNT:=4
const PACK_CAPACITY:=20
var hand: String=""
var backpack: String=""
var quick: Array[String]=["","","",""]

func equip(inv: RefCounted,id: String) -> bool:
	if not Catalog.has(id) or inv.amount(id)<=0:
		return false
	match Catalog.definition(id).get("equip",""):
		"hand":
			hand=id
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
		return true
	if backpack==id:
		if not inv.resize_capacity(Inventory.BASE_CAPACITY):
			return false
		backpack=""
		return true
	return false

func can_remove(inv: RefCounted,id: String,qty: int) -> bool:
	return backpack.is_empty() or id!=backpack or int(inv.amount(id))-qty>0

func sync(inv: RefCounted) -> void:
	if not hand.is_empty() and inv.amount(hand)==0:
		hand=""

func bind(inv: RefCounted,id: String,index: int) -> bool:
	if index<0 or index>=QUICK_COUNT or (not id.is_empty() and (inv.amount(id)<=0 or not Catalog.quickable(id))):
		return false
	quick[index]=id
	return true

func snapshot() -> Dictionary:
	return {"hand":hand,"backpack":backpack,"quick":quick.duplicate()}

static func expected_capacity(data: Dictionary) -> int:
	return PACK_CAPACITY if data.get("backpack","")=="backpack" else Inventory.BASE_CAPACITY

func restore(data: Variant, inv: RefCounted) -> bool:
	if not data is Dictionary:
		return false
	var h: Variant=data.get("hand","")
	var b: Variant=data.get("backpack","")
	var q: Variant=data.get("quick",["","","",""])
	if not h is String or not b is String or not q is Array or q.size()!=QUICK_COUNT:
		return false
	if h!="" and (Catalog.definition(h).get("equip")!="hand" or inv.amount(h)<=0):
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
	quick.assign(q)
	return true
