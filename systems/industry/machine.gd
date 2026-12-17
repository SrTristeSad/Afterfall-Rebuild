extends RefCounted
## Pure, bounded data model. Production changes inventory only after an
## atomic preflight; an active batch owns its inputs until finish or cancel.
const Recipes=preload("res://systems/industry/recipes.gd")
const Catalog=preload("res://data/item_catalog.gd")
const CAPACITY:=40
const MAX_MACHINES:=26
const LINK_REACH:=12.0
static func make(kind:String)->Dictionary:
	return {"kind":kind,"input":{},"output":{},"selected":Recipes.for_kind(kind)[0],"active":"","finish":0.0}
static func total(buffer:Dictionary)->int:
	var n:=0
	for v in buffer.values():
		n+=int(v)
	return n
static func count(buffer:Dictionary,id:String)->int:
	return int(buffer.get(id,0))
static func push(buffer:Dictionary,items:Dictionary)->bool:
	if total(buffer)+total(items)>CAPACITY:
		return false
	for id in items:
		buffer[id]=count(buffer,id)+int(items[id])
	return true
static func has_items(buffer:Dictionary,items:Dictionary)->bool:
	for id in items:
		if count(buffer,id)<int(items[id]):
			return false
	return true
static func debit(buffer:Dictionary,items:Dictionary)->bool:
	if not has_items(buffer,items):
		return false
	for id in items:
		buffer[id]=count(buffer,id)-int(items[id])
		if buffer[id]==0:
			buffer.erase(id)
	return true
static func idle(row:Dictionary)->bool:
	return row.active==""
static func empty(row:Dictionary)->bool:
	return idle(row) and row.input.is_empty() and row.output.is_empty()
static func pristine(row:Dictionary)->bool:
	return empty(row) and row.selected==Recipes.for_kind(row.kind)[0]
static func select(row:Dictionary,recipe:String)->bool:
	if not idle(row) or not Recipes.RECIPES.has(recipe) or Recipes.RECIPES[recipe].kind!=row.kind:
		return false
	row.selected=recipe
	return true
static func can_start(row:Dictionary)->bool:
	if not idle(row):
		return false
	var recipe:Dictionary=Recipes.RECIPES[row.selected]
	return has_items(row.input,recipe["in"]) and total(row.output)+total(recipe.out)<=CAPACITY
static func start(row:Dictionary,elapsed:float)->bool:
	if not can_start(row):
		return false
	var recipe:Dictionary=Recipes.RECIPES[row.selected]
	debit(row.input,recipe["in"])
	row.active=row.selected
	row.finish=elapsed+float(recipe.time)
	return true
static func cancel(row:Dictionary)->bool:
	if idle(row):
		return false
	var recipe:Dictionary=Recipes.RECIPES[row.active]
	if not push(row.input,recipe["in"]):
		return false
	row.active=""
	row.finish=0.0
	return true
static func step(row:Dictionary,elapsed:float)->bool:
	if idle(row) or elapsed<float(row.finish):
		return false
	var recipe:Dictionary=Recipes.RECIPES[row.active]
	# Output never receives external material, so capacity was reserved.
	if not push(row.output,recipe.out):
		return false
	row.active=""
	row.finish=0.0
	return true
static func progress(row:Dictionary,elapsed:float)->float:
	if idle(row):
		return 0.0
	return clampf(1.0-(float(row.finish)-elapsed)/float(Recipes.RECIPES[row.active].time),0.0,1.0)
static func deposit(row:Dictionary,inv:RefCounted,item:String,qty:int)->bool:
	if qty<=0 or not Catalog.has(item) or Catalog.max_condition(item)>0 or not Recipes.accepts(row.kind,item) or total(row.input)+qty>CAPACITY:
		return false
	if not inv.change({item:-qty}):
		return false
	return push(row.input,{item:qty})
static func deposit_slot(row:Dictionary,inv:RefCounted,source:int,item:String,qty:int)->bool:
	# The dragged stack, not another stack of the same item, is debited.
	if qty<=0 or not Catalog.has(item) or Catalog.max_condition(item)>0 or not Recipes.accepts(row.kind,item) or total(row.input)+qty>CAPACITY:
		return false
	if not inv.take_slot(source,item,qty):
		return false
	return push(row.input,{item:qty})
static func withdraw(row:Dictionary,inv:RefCounted,buffer_name:String,item:String,qty:int)->bool:
	if buffer_name not in ["input","output"] or qty<=0 or not Catalog.has(item) or count(row[buffer_name],item)<qty:
		return false
	if not inv.change({item:qty}):
		return false
	return debit(row[buffer_name],{item:qty})
static func transfer(source:Dictionary,dest:Dictionary,item:String,qty:int)->bool:
	if is_same(source,dest) or qty<=0 or not Recipes.accepts(dest.kind,item) or count(source.output,item)<qty or total(dest.input)+qty>CAPACITY:
		return false
	debit(source.output,{item:qty})
	push(dest.input,{item:qty})
	return true
static func integer(v:Variant,low:int,high:int)->bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and v>=low and v<=high
static func valid_buffer(raw:Variant,kind:String,output:bool)->bool:
	if not raw is Dictionary or raw.size()>CAPACITY:
		return false
	for id in raw:
		if not id is String or not integer(raw[id],1,CAPACITY):
			return false
		if not (Recipes.produces(kind,id) if output else Recipes.accepts(kind,id)):
			return false
	return total(raw)<=CAPACITY
static func valid(row:Variant,kind:String,elapsed:float)->bool:
	if not row is Dictionary or row.get("kind")!=kind or not Recipes.KINDS.has(kind):
		return false
	if not valid_buffer(row.get("input"),kind,false) or not valid_buffer(row.get("output"),kind,true):
		return false
	if not row.get("selected") is String or row.selected not in Recipes.for_kind(kind) or not row.get("active") is String:
		return false
	var finish:Variant=row.get("finish")
	if not (finish is int or finish is float) or not is_finite(float(finish)) or finish<0:
		return false
	if row.active=="":
		return finish==0
	if row.active!=row.selected or not Recipes.RECIPES.has(row.active) or finish<=0:
		return false
	var recipe:Dictionary=Recipes.RECIPES[row.active]
	return finish<=elapsed+float(recipe.time)+0.1 and total(row.output)+total(recipe.out)<=CAPACITY
