extends VBoxContainer
const Catalog=preload("res://data/item_catalog.gd")
const Workbench=preload("res://systems/crafting/workbench.gd")
const Grid=preload("res://systems/crafting/craft_grid.gd")
const Industry=preload("res://systems/industry/recipes.gd")
const Kitchen=preload("res://systems/food/kitchen.gd")
const Build=preload("res://systems/construction/build_layout.gd")
var bag:RefCounted
var entries:Array[Dictionary]=[]
var results:VBoxContainer
var search:LineEdit
var category:OptionButton

func setup(inventory:RefCounted,initial:String="Todas")->void:
	bag=inventory
	add_theme_constant_override("separation",8)
	for id in Workbench.RECIPES:
		var station:="Manual 2 × 2" if id in Grid.HAND_RECIPES else "Bancada 3 × 3"
		entries.append({"title":Catalog.label(id),"station":station,"in":Workbench.RECIPES[id],"out":{id:1}})
	for id in Industry.RECIPES:
		var recipe:Dictionary=Industry.RECIPES[id]
		entries.append({"title":recipe.title,"station":Industry.TITLES[recipe.kind],"in":recipe["in"],"out":recipe.out,"time":recipe.time})
	for id in Build.ITEMS:
		var row:Dictionary=Build.ITEMS[id]
		entries.append({"title":row.title,"station":"Construção (B)","in":row.cost,"out":{}})
	for pair in [["raw_water","clean_water"],["raw_fish","cooked_fish"],["raw_meat","cooked_meat"]]:
		entries.append({"title":Catalog.label(pair[1]),"station":"Cozinha de campo","in":{pair[0]:1,"wood":1},"out":{pair[1]:1},"time":Kitchen.DURATION})
	search=LineEdit.new()
	search.placeholder_text="Pesquisar produto, ingrediente ou estação…"
	add_child(search)
	category=OptionButton.new()
	category.add_item("Todas")
	for station in ["Manual 2 × 2","Bancada 3 × 3"]+Industry.TITLES.values()+["Construção (B)","Cozinha de campo"]:
		category.add_item(station)
		if station==initial: category.select(category.item_count-1)
	add_child(category)
	results=VBoxContainer.new()
	results.add_theme_constant_override("separation",8)
	add_child(results)
	search.text_changed.connect(func(_value:String)->void:refresh())
	category.item_selected.connect(func(_index:int)->void:refresh())
	refresh()

func refresh()->void:
	for child in results.get_children():
		results.remove_child(child)
		child.queue_free()
	var query:=search.text.strip_edges().to_lower()
	var filter:=category.get_item_text(category.selected)
	for entry in entries:
		if filter!="Todas" and entry.station!=filter: continue
		var inputs:String=Industry.describe(entry["in"])
		var outputs:String=Industry.describe(entry.out)
		if not query.is_empty() and not (entry.title+" "+entry.station+" "+inputs+" "+outputs).to_lower().contains(query): continue
		var panel:=PanelContainer.new()
		results.add_child(panel)
		var content:=VBoxContainer.new()
		panel.add_child(content)
		var title:=Label.new()
		title.text=entry.title+" · "+entry.station
		title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		content.add_child(title)
		var line:=Label.new()
		line.text="Entrada: "+inputs
		line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		content.add_child(line)
		if not outputs.is_empty():
			var output:=Label.new()
			output.text="Saída: "+outputs+(" · %.0f s"%entry.time if entry.has("time") else "")
			output.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			content.add_child(output)
		var missing:Array[String]=[]
		for id in entry["in"]:
			if Industry.THERMAL.has(id): missing.append(Industry.label(id)+" (transferir da fornalha)")
			elif bag.amount(id)<entry["in"][id]: missing.append("%d × %s"%[entry["in"][id]-bag.amount(id),Catalog.label(id)])
		var status:=Label.new()
		status.text="Na mochila: materiais suficientes" if missing.is_empty() else "Faltam: "+", ".join(missing)
		status.modulate=Color("#a6dbb5") if missing.is_empty() else Color("#f1a56d")
		status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		content.add_child(status)
	if results.get_child_count()==0:
		var empty:=Label.new()
		empty.text="Nenhuma receita encontrada."
		results.add_child(empty)
