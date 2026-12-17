extends VBoxContainer
## Physical backpack slots and virtual work surface. The transaction remains
## in the game model, not in the controls.
signal craft_requested(cells:Array,width:int)
const Grid=preload("res://systems/crafting/craft_grid.gd")
const Workbench=preload("res://systems/crafting/workbench.gd")
const Catalog=preload("res://data/item_catalog.gd")
const Source=preload("res://interfaces/inventory_slot.gd")
const Cell=preload("res://interfaces/craft_cell.gd")
var inventory:RefCounted
var width:int
var token:int
var cells:Array[Dictionary]=[]
var buttons:Array[Button]=[]
var sources:Array[Button]=[]
var selected:int=-1
var output:Label
var craft:Button
var output_icon:TextureRect
func setup(inv:RefCounted,side:int,generation:int)->void:
	inventory=inv
	width=side
	token=generation
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",20)
	add_child(row)
	var left:=VBoxContainer.new()
	left.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(left)
	var title:=Label.new()
	title.text="Mochila · selecione ou arraste um material"
	left.add_child(title)
	var bag:=GridContainer.new()
	bag.columns=4
	left.add_child(bag)
	for i in range(inv.capacity):
		var source:=Source.new()
		source.configure("bag",i,inv.slot(i),token,false)
		source.pressed.connect(func()->void:
			selected=i
			refresh())
		bag.add_child(source)
		sources.append(source)
	var right:=VBoxContainer.new()
	row.add_child(right)
	var title_board:=Label.new()
	title_board.text="Grade de fabricação %d × %d"%[width,width]
	right.add_child(title_board)
	var slots:=GridContainer.new()
	slots.columns=width
	right.add_child(slots)
	for i in range(width*width):
		cells.append({})
		var cell:=Cell.new()
		cell.board=self
		cell.index=i
		cell.custom_minimum_size=Vector2(92,64)
		cell.expand_icon=true
		cell.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		cell.add_theme_constant_override("icon_max_width",30)
		cell.pressed.connect(func()->void:place(i,selected))
		slots.add_child(cell)
		buttons.append(cell)
	var clear:=Button.new()
	clear.text="Limpar grade"
	clear.pressed.connect(func()->void:
		for i in cells.size(): cells[i]={}
		refresh())
	right.add_child(clear)
	var result_row:=HBoxContainer.new()
	right.add_child(result_row)
	output_icon=TextureRect.new()
	output_icon.custom_minimum_size=Vector2(48,48)
	output_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	output_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	result_row.add_child(output_icon)
	output=Label.new()
	result_row.add_child(output)
	craft=Button.new()
	craft.text="Fabricar"
	craft.custom_minimum_size.y=42
	craft.pressed.connect(func()->void:craft_requested.emit(cells.duplicate(true),width))
	right.add_child(craft)
	var hint:=Label.new()
	hint.text="Cada clique ou arraste coloca 1 unidade. Botão direito limpa o espaço. Nenhum insumo é gasto antes de fabricar."
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(hint)
	var book:=Label.new()
	book.text="Receitas disponíveis"
	add_child(book)
	for id in Workbench.RECIPES:
		if width==2 and id not in Grid.HAND_RECIPES: continue
		var recipe:=Label.new()
		recipe.text=Catalog.label(id)+"  ←  "+Workbench.describe(Workbench.RECIPES[id])
		add_child(recipe)
	refresh()
func loaded(id:String)->int:
	return int(Grid.ingredients(cells,width).get(id,0))
func can_place(index:int,source:int)->bool:
	if index<0 or index>=cells.size() or source<0 or source>=inventory.capacity:
		return false
	var item:Dictionary=inventory.slot(source)
	if item.is_empty() or Catalog.max_condition(item.id)>0 or loaded(item.id)>=inventory.amount(item.id):
		return false
	return cells[index].is_empty() or (cells[index].id==item.id and cells[index].qty<99)
func can_drop(index:int,data:Variant)->bool:
	if not data is Dictionary or data.get("generation")!=token or data.get("side")!="bag" or not data.get("source") is int:
		return false
	var source:int=data.source
	return can_place(index,source) and inventory.slot(source).id==data.get("id")
func place(index:int,source:int)->void:
	if not can_place(index,source): return
	var id:String=inventory.slot(source).id
	cells[index]={"id":id,"qty":int(cells[index].get("qty",0))+1}
	refresh()
func clear_cell(index:int)->void:
	if index>=0 and index<cells.size():
		cells[index]={}
		refresh()
func refresh()->void:
	for i in buttons.size():
		var cell:Dictionary=cells[i]
		buttons[i].text="·" if cell.is_empty() else "%d × %s"%[cell.qty,Catalog.label(cell.id)]
		buttons[i].icon=null if cell.is_empty() else Catalog.icon(cell.id)
	for i in sources.size():
		var item:Dictionary=inventory.slot(i)
		sources[i].modulate=Color("#f4d598") if i==selected else Color.WHITE
		if not item.is_empty() and loaded(item.id)>=inventory.amount(item.id):
			sources[i].modulate=Color("#828982")
	var id:=Grid.result(cells,width)
	output.text="Sem combinação" if id=="" else Catalog.label(id)
	output_icon.texture=null if id=="" else Catalog.icon(id)
	craft.disabled=id=="" or not Workbench.craft(inventory,id,false)
