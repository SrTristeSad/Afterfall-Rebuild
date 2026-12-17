extends Button
## Drop from the displayed backpack, or click to place the selected source.
var board:Control
var index:int
func _can_drop_data(_at:Vector2,data:Variant)->bool:
	return is_instance_valid(board) and board.can_drop(index,data)
func _drop_data(_at:Vector2,data:Variant)->void:
	if _can_drop_data(Vector2.ZERO,data):
		board.place(index,int(data.source))
func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT:
		board.clear_cell(index)
		accept_event()
