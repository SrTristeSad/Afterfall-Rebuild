extends Button
signal assigned(source:int,id:String)
signal cleared
const Catalog=preload("res://data/item_catalog.gd")
var generation:int
var bag:RefCounted
func _can_drop_data(_position:Vector2,data:Variant)->bool:
	if not data is Dictionary or data.get("generation")!=generation or data.get("side")!="bag" or not data.get("source") is int: return false
	var item:Dictionary=bag.slot(data.source)
	return not item.is_empty() and item.id==data.get("id") and Catalog.quickable(item.id)
func _drop_data(position:Vector2,data:Variant)->void:
	if _can_drop_data(position,data): assigned.emit(data.source,data.id)
func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT:
		cleared.emit()
		accept_event()
