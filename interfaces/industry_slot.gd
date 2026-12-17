extends Button
## A station compartment. No stock is owned by the control.
signal deposit(source:int,id:String,qty:int)
signal take(qty:int)
var accepts:Array[String]=[]
var token:int
var amount:int
var item_id:String
var input_slot:bool
const Catalog=preload("res://data/item_catalog.gd")
const Recipes=preload("res://systems/industry/recipes.gd")
const UI=preload("res://interfaces/ui_identity.gd")
func setup(id:String,count:int,allowed:Array[String],generation:int,entry:bool,caption:String)->void:
	item_id=id
	amount=count
	accepts=allowed
	token=generation
	input_slot=entry
	custom_minimum_size=Vector2(112,68)
	focus_mode=Control.FOCUS_NONE
	expand_icon=true
	add_theme_constant_override("icon_max_width",38)
	text=("%d × "%count if count>0 else "")+caption
	tooltip_text=caption
	if Catalog.has(id): icon=Catalog.icon(id)
	elif Recipes.THERMAL.has(id):
		var hot:=GradientTexture2D.new()
		var gradient:=Gradient.new()
		gradient.colors=PackedColorArray([Color("#ffd17b"),Color("#b84d23")])
		hot.gradient=gradient
		hot.width=32
		hot.height=32
		icon=hot
	add_theme_stylebox_override("normal",UI.panel_style(Color("#19251e") if count==0 else Color("#344339"),UI.EDGE,5.0))
func _can_drop_data(_at:Vector2,data:Variant)->bool:
	return input_slot and data is Dictionary and data.get("generation")==token and data.get("side")=="bag" and data.get("source") is int and data.get("id") in accepts and data.get("qty") is int and data.qty>0
func _drop_data(_at:Vector2,data:Variant)->void:
	if _can_drop_data(Vector2.ZERO,data):
		deposit.emit(data.source,data.id,data.qty)
func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT and amount>0 and Catalog.has(item_id):
		take.emit(1)
		accept_event()
