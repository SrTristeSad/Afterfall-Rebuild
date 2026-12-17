extends Button
## Adapted from the legacy carry-slot drag contract. The payload carries
## a view generation and stack identity; it never contains editable stock.
signal moved(from_side: String,source: int,to_side: String,destination: int,qty: int,id: String)
const Catalog=preload("res://data/item_catalog.gd")
var side: String
var slot_index: int
var item: Dictionary={}
var generation: int

func configure(which: String,index: int,data: Dictionary,token: int,selected: bool) -> void:
	side=which
	slot_index=index
	item=data.duplicate()
	generation=token
	custom_minimum_size=Vector2(62,55)
	expand_icon=true
	icon_alignment=HORIZONTAL_ALIGNMENT_LEFT
	add_theme_constant_override("icon_max_width",32)
	focus_mode=Control.FOCUS_NONE
	modulate=Color.WHITE
	icon=null
	if not item.is_empty():
		icon=Catalog.icon(item.id)
		text=str(item.qty)
		tooltip_text="%s ×%d" % [Catalog.label(item.id),item.qty]
		if item.has("condition"):
			text="%d%%" % roundi(100.0*float(item.condition)/Catalog.max_condition(item.id))
			tooltip_text+=" · Condição %d/%d" % [item.condition,Catalog.max_condition(item.id)]
			if item.condition==0:
				modulate=Color("#b5a093")
	else:
		text="·"
		tooltip_text="Espaço vazio"
		modulate=Color("#8c9a91")
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#303d35") if not selected else Color("#45594a")
	style.border_color=Color("#c9b47c") if selected else Color("#56675f")
	style.set_border_width_all(2 if selected else 1)
	style.set_content_margin_all(5)
	style.set_corner_radius_all(3)
	add_theme_stylebox_override("normal",style)

func drag_payload() -> Dictionary:
	return {} if item.is_empty() else {"source":slot_index,"side":side,"id":item.id,"qty":item.qty,"generation":generation}

func _get_drag_data(_position: Vector2) -> Variant:
	if item.is_empty():
		return null
	var preview:=Label.new()
	preview.text=tooltip_text
	preview.add_theme_color_override("font_color",Color("#f5e0ac"))
	preview.add_theme_constant_override("outline_size",6)
	set_drag_preview(preview)
	return drag_payload()

func _can_drop_data(_position: Vector2,data: Variant) -> bool:
	return data is Dictionary and data.get("generation")==generation and data.get("side") in ["bag","storage"] and data.get("source") is int and data.get("id") is String and data.get("qty") is int and not (data.side==side and data.source==slot_index)

func _drop_data(_position: Vector2,data: Variant) -> void:
	if _can_drop_data(Vector2.ZERO,data):
		moved.emit(data.side,data.source,side,slot_index,data.qty,data.id)
