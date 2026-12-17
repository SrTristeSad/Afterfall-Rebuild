extends VBoxContainer
signal command(action: String,args: Dictionary)
const Slot=preload("res://interfaces/inventory_slot.gd")
const Catalog=preload("res://data/item_catalog.gd")
var backpack: RefCounted
var external: RefCounted
var equipment: RefCounted
var generation: int
var selected_side: String="bag"
var selected_index: int=-1
var move_pending: Dictionary={}
var details: VBoxContainer
var grid_host: HBoxContainer
var buttons: Dictionary={}
var quick_row:HBoxContainer

func setup(bag: RefCounted,container: RefCounted,gear: RefCounted,token: int,side: String="",index: int=-1) -> void:
	backpack=bag
	external=container
	equipment=gear
	generation=token
	if side in ["bag","storage"]:
		selected_side=side
		selected_index=index
	add_theme_constant_override("separation",12)
	if gear!=null:
		var gear_line:=Label.new()
		gear_line.text="MÃO: %s     |     MOCHILA: %s" % [Catalog.label(gear.hand) if gear.hand!="" else "Vazia",Catalog.label(gear.backpack) if gear.backpack!="" else "Padrão"]
		gear_line.add_theme_font_size_override("font_size",15)
		gear_line.modulate=Color("#e2d6b9")
		add_child(gear_line)
	if gear!=null: make_quickbar()
	grid_host=HBoxContainer.new()
	grid_host.add_theme_constant_override("separation",16)
	add_child(grid_host)
	make_grid("bag","Mochila",bag)
	if container!=null:
		make_grid("storage","Recipiente",container)
	add_child(HSeparator.new())
	details=VBoxContainer.new()
	details.add_theme_constant_override("separation",8)
	add_child(details)
	show_details()

func make_quickbar()->void:
	var label:=Label.new()
	label.text="MÃOS · %d espaços reais · arraste ou selecione Mover para trocar"%equipment.quick_count()
	add_child(label)
	quick_row=HBoxContainer.new()
	quick_row.add_theme_constant_override("separation",5)
	add_child(quick_row)

func configure_cell(cell:Button,side:String,index:int,inv:RefCounted)->void:
	cell.configure(side,index,inv.slot(index),generation,side==selected_side and index==selected_index)
	if side=="bag" and equipment!=null and index<equipment.quick_count():
		cell.text="%d · %s"%[index+1,cell.text]
		cell.name="QuickBind%d"%(index+1)

func get_inventory(side: String) -> RefCounted:
	return backpack if side=="bag" else external

func make_grid(side: String,title: String,inv: RefCounted) -> void:
	var column:=VBoxContainer.new()
	column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation",7)
	grid_host.add_child(column)
	var row:=HBoxContainer.new()
	column.add_child(row)
	var label:=Label.new()
	label.text="%s  %d/%d" % [title,inv.slots_used(),inv.capacity]
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size",19)
	row.add_child(label)
	var organize:=Button.new()
	organize.text="Organizar"
	organize.pressed.connect(func() -> void: command.emit("organize",{"side":side}))
	row.add_child(organize)
	var grid:=GridContainer.new()
	grid.columns=6
	grid.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation",5)
	grid.add_theme_constant_override("v_separation",5)
	column.add_child(grid)
	buttons[side]=[]
	for i in range(inv.capacity):
		var cell:=Slot.new()
		configure_cell(cell,side,i,inv)
		cell.pressed.connect(func() -> void: select_slot(side,i))
		cell.moved.connect(func(a: String,src: int,b: String,dst: int,qty: int,id: String) -> void:
			selected_side=b
			selected_index=dst
			command.emit("move",{"side":a,"index":src,"target_side":b,"target_index":dst,"qty":qty,"id":id}))
		if side=="bag" and equipment!=null and i<equipment.quick_count(): quick_row.add_child(cell)
		else: grid.add_child(cell)
		buttons[side].append(cell)

func select_slot(side: String,index: int) -> void:
	if not move_pending.is_empty():
		var args:=move_pending.duplicate()
		args.target_side=side
		args.target_index=index
		move_pending.clear()
		if args.side!=side or args.index!=index:
			selected_side=side
			selected_index=index
			command.emit("move",args)
			return
	selected_side=side
	selected_index=index
	for key in buttons:
		for i in range(buttons[key].size()):
			var b: Button=buttons[key][i]
			configure_cell(b,key,i,get_inventory(key))
	show_details()

func make_action(parent: HBoxContainer,label: String,callback: Callable) -> void:
	var button:=Button.new()
	button.text=label
	button.custom_minimum_size.y=38
	parent.add_child(button)
	button.pressed.connect(callback)

func show_details() -> void:
	for child in details.get_children():
		details.remove_child(child)
		child.queue_free()
	var inv:=get_inventory(selected_side)
	var item: Dictionary=inv.slot(selected_index) if inv!=null else {}
	var heading:=Label.new()
	if item.is_empty():
		heading.text="Selecione uma pilha. Arraste para mover, ou use Mover e toque no destino."
		heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		details.add_child(heading)
		return
	var id: String=item.id
	var definition:=Catalog.definition(id)
	heading.text="%s ×%d  ·  %s  ·  %.2f kg/un" % [definition.name,item.qty,definition.category,float(definition.weight)]
	if item.has("condition"):
		heading.text+="  ·  Condição %.2f%%" % (float(item.condition)/100.0) if id.begins_with("used_vehicle_") else "  ·  Condição %d/%d" % [item.condition,Catalog.max_condition(id)]
	heading.add_theme_font_size_override("font_size",18)
	details.add_child(heading)
	var description:=Label.new()
	description.text=definition.use
	description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	description.modulate=Color("#b8c3b5")
	details.add_child(description)
	var actions:=HBoxContainer.new()
	actions.add_theme_constant_override("separation",7)
	details.add_child(actions)
	var qty:=SpinBox.new()
	qty.min_value=1
	qty.max_value=item.qty
	qty.step=1
	qty.value=1
	qty.custom_minimum_size=Vector2(76,38)
	actions.add_child(qty)
	var context={"side":selected_side,"index":selected_index,"id":id}
	make_action(actions,"Mover",func() -> void:
		move_pending=context.duplicate()
		move_pending.qty=int(qty.value)
		heading.text="Escolha o espaço de destino (ou toque no mesmo para cancelar).")
	if int(item.qty)>1:
		make_action(actions,"Dividir",func() -> void:
			var args:=context.duplicate()
			args.qty=int(qty.value)
			command.emit("split",args))
	if external!=null:
		make_action(actions,"Guardar" if selected_side=="bag" else "Retirar",func() -> void:
			var args:=context.duplicate()
			args.qty=int(qty.value)
			command.emit("transfer",args))
	if selected_side=="bag" and external==null:
		make_action(actions,"Soltar",func() -> void:
			var args:=context.duplicate()
			args.qty=int(qty.value)
			command.emit("drop",args))
		if id=="vehicle_chassis":
			make_action(actions,"Montar chassi",func()->void:command.emit("place_chassis",context))
		if Catalog.edible(id) or Catalog.medicine(id):
			make_action(actions,"Usar",func() -> void: command.emit("use",context))
	if selected_side=="bag" and equipment!=null and definition.has("equip"):
		var equipped: bool=(equipment.hand==id and equipment.selected==selected_index) or equipment.backpack==id or equipment.torso==id
		make_action(actions,"Desequipar" if equipped else "Equipar",func() -> void: command.emit("unequip" if equipped else "equip",context))
	if selected_side=="bag" and equipment!=null:
		var bind_row:=HBoxContainer.new()
		details.add_child(bind_row)
		var label:=Label.new()
		label.text="Mover para:"
		bind_row.add_child(label)
		for i in equipment.quick_count():
			make_action(bind_row,"%d%s" % [i+1," ✓" if selected_index==i else ""],func() -> void:
				var args:=context.duplicate()
				args.quick=i
				command.emit("bind",args))
