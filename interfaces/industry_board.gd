extends VBoxContainer
## Slot-based station screen; all transfers are commands validated by the world.
signal command(action:String,args:Dictionary)
const UI=preload("res://interfaces/ui_identity.gd")
const Slot=preload("res://interfaces/industry_slot.gd")
const Bag=preload("res://interfaces/inventory_slot.gd")
const Recipes=preload("res://systems/industry/recipes.gd")
const Machine=preload("res://systems/industry/machine.gd")
const Catalog=preload("res://data/item_catalog.gd")
var row:Dictionary
var inventory:RefCounted
var links:Dictionary
var token:int
var selected:int=-1
var bag_buttons:Array[Button]=[]
var progress:ProgressBar
var state:Label
var storage_signature:Array=[]
func label_at(parent:Control,message:String,heading:bool=false)->Label:
	var label:=Label.new()
	label.text=message
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if heading:
		label.add_theme_color_override("font_color",UI.ACCENT)
		label.add_theme_font_size_override("font_size",18)
	parent.add_child(label)
	return label
func button(parent:Control,message:String,callback:Callable,enabled:bool=true)->Button:
	var b:=Button.new()
	b.text=message
	b.pressed.connect(callback)
	b.disabled=not enabled
	parent.add_child(b)
	return b
func setup(data:Dictionary,inv:RefCounted,available:Dictionary,elapsed:float,generation:int,auto:int,power:String)->void:
	row=data
	inventory=inv
	links=available
	token=generation
	add_theme_constant_override("separation",12)
	var recipe:Dictionary=Recipes.RECIPES[row.selected]
	var layout:=HBoxContainer.new()
	layout.add_theme_constant_override("separation",20)
	add_child(layout)
	var left:=VBoxContainer.new()
	left.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	layout.add_child(left)
	label_at(left,"Mochila  %d/%d"%[inv.slots_used(),inv.capacity],true)
	var bag:=GridContainer.new()
	bag.columns=4
	left.add_child(bag)
	for i in inv.capacity:
		var cell:=Bag.new()
		cell.configure("bag",i,inv.slot(i),token,false)
		cell.pressed.connect(func()->void: select_bag(i))
		bag.add_child(cell)
		bag_buttons.append(cell)
	label_at(left,"Arraste uma pilha para a entrada ou selecione e clique para colocar 1 unidade.")
	label_at(left,"Clique na saída para recolher. Botão direito retira 1 unidade.")
	var right:=VBoxContainer.new()
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	layout.add_child(right)
	label_at(right,"Receita / molde",true)
	var options:=OptionButton.new()
	var ids:=Recipes.for_kind(row.kind)
	for id in ids: options.add_item(Recipes.RECIPES[id].title)
	options.select(ids.find(row.selected))
	options.disabled=not Machine.idle(row)
	options.item_selected.connect(func(i:int)->void:command.emit("select",{"recipe":ids[i]}))
	right.add_child(options)
	var station:=HBoxContainer.new()
	station.add_theme_constant_override("separation",10)
	right.add_child(station)
	var entry:=VBoxContainer.new()
	entry.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	station.add_child(entry)
	label_at(entry,"Entrada",true)
	for id in recipe["in"]:
		label_at(entry,"Combustível" if row.kind=="furnace" and id=="wood" else "Matéria-prima")
		input_cell(entry,id,int(recipe["in"][id]))
	var arrow:=Label.new()
	arrow.text="→"
	arrow.add_theme_font_size_override("font_size",28)
	arrow.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	station.add_child(arrow)
	var out:=VBoxContainer.new()
	out.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	station.add_child(out)
	label_at(out,"Saída",true)
	var products:Array=recipe.out.keys()
	for id in row.output:
		if id not in products: products.append(id)
	for id in products:
		output_cell(out,id)
	progress=ProgressBar.new()
	progress.custom_minimum_size.y=24
	right.add_child(progress)
	state=label_at(right,"")
	button(right,"Iniciar lote",func()->void:command.emit("start",{}),Machine.can_start(row))
	if not Machine.idle(row):
		button(right,"Cancelar lote",func()->void:command.emit("cancel",{}))
	# Preserve non-selected materials deposited earlier or by automation.
	for id in row.input:
		if not recipe["in"].has(id):
			label_at(right,"Estoque adicional · "+Recipes.label(id))
			input_cell(right,id,0)
	var extras:=VBoxContainer.new()
	add_child(extras)
	label_at(extras,"Automação",true)
	label_at(extras,("Contínua" if auto<0 else "%d lotes restantes"%auto if auto>0 else "Desligada")+" · "+power+" · 2 energia/lote automático")
	var auto_row:=HBoxContainer.new()
	extras.add_child(auto_row)
	button(auto_row,"Contínua",func()->void:command.emit("repeat",{"count":-1}))
	button(auto_row,"5 lotes",func()->void:command.emit("repeat",{"count":5}))
	button(auto_row,"Desligar",func()->void:command.emit("repeat",{"count":0}))
	storage_signature=signature()
	update_progress(elapsed)
func signature()->Array:
	return [row.input.duplicate(),row.output.duplicate(),row.active,row.selected,inventory.slots_snapshot()]
func update_progress(elapsed:float)->void:
	progress.value=Machine.progress(row,elapsed)*100.0
	state.text=("Produzindo · %.1f s restantes"%maxf(0.0,float(row.finish)-elapsed) if not Machine.idle(row) else ("Produto pronto para retirar" if not row.output.is_empty() else "Aguardando materiais"))+"\nEntrada %d/%d · Saída %d/%d"%[Machine.total(row.input),Machine.CAPACITY,Machine.total(row.output),Machine.CAPACITY]
func select_bag(index:int)->void:
	selected=index
	for i in bag_buttons.size(): bag_buttons[i].modulate=Color("#e9c27a") if i==index else Color.WHITE
func input_cell(parent:Control,id:String,needed:int)->void:
	var count:=int(row.input.get(id,0))
	var slot:=Slot.new()
	var allowed:Array[String]=[]
	if Catalog.has(id): allowed.append(id)
	slot.name="Input_"+id
	slot.setup(id,count,allowed,token,true,Recipes.label(id)+(" / %d"%needed if needed>0 else ""))
	parent.add_child(slot)
	slot.deposit.connect(func(source:int,item:String,qty:int)->void:command.emit("deposit_slot",{"source":source,"item":item,"qty":qty,"target":id}))
	slot.pressed.connect(func()->void:
		if selected>=0 and inventory.slot(selected).get("id","")==id:
			command.emit("deposit_slot",{"source":selected,"item":id,"qty":1,"target":id})
		elif count>0 and Catalog.has(id):
			command.emit("withdraw",{"buffer":"input","item":id,"qty":count}))
	slot.take.connect(func(qty:int)->void:command.emit("withdraw",{"buffer":"input","item":id,"qty":qty}))
func output_cell(parent:Control,id:String)->void:
	var count:=int(row.output.get(id,0))
	var slot:=Slot.new()
	slot.name="Output_"+id
	slot.setup(id,count,[],token,false,Recipes.label(id))
	parent.add_child(slot)
	slot.disabled=count==0 or not Catalog.has(id)
	slot.pressed.connect(func()->void:command.emit("withdraw",{"buffer":"output","item":id,"qty":count}))
	slot.take.connect(func(qty:int)->void:command.emit("withdraw",{"buffer":"output","item":id,"qty":qty}))
	if count>0:
		for dest in links:
			var link:Dictionary=links[dest]
			if Recipes.accepts(link.kind,id):
				var qty:=mini(count,int(link.free))
				button(parent,"Enviar %d → %s"%[qty,link.title],func()->void:command.emit("transfer",{"dest":dest,"item":id,"qty":qty}),qty>0)
		if Recipes.THERMAL.has(id): label_at(parent,"Material quente: transferir à recicladora.")
