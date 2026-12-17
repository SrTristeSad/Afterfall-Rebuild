extends RefCounted
## Adapted from the legacy free crafting board: a draft owns no stock.
## Recipes are exact ingredient sets; no arbitrary item can become material.
const Workbench=preload("res://systems/crafting/workbench.gd")
const Catalog=preload("res://data/item_catalog.gd")
const HAND_RECIPES=["bandage","compost","seed_apple","salvage_wrench"]

static func ingredients(cells:Array,width:int)->Dictionary:
	if width not in [2,3] or cells.size()!=width*width:
		return {}
	var totals:Dictionary={}
	for cell in cells:
		if not cell is Dictionary:
			return {}
		if cell.is_empty():
			continue
		var id:Variant=cell.get("id")
		var qty:Variant=cell.get("qty")
		if not id is String or not Catalog.has(id) or Catalog.max_condition(id)>0 or not qty is int or qty<=0 or qty>99:
			return {}
		totals[id]=int(totals.get(id,0))+qty
	return totals

static func result(cells:Array,width:int)->String:
	var totals:=ingredients(cells,width)
	if totals.is_empty():
		return ""
	for id in Workbench.RECIPES:
		if width==2 and id not in HAND_RECIPES:
			continue
		if totals==Workbench.RECIPES[id]:
			return id
	return ""

static func fabricate(inv:RefCounted,cells:Array,width:int)->String:
	var id:=result(cells,width)
	return id if id!="" and Workbench.craft(inv,id) else ""
