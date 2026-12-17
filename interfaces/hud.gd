extends CanvasLayer
signal vehicle_action(action:String,key:String)
signal service_cancel_requested
var service_box:PanelContainer
var service_text:Label
var service_bar:ProgressBar
const VehicleData=preload("res://systems/vehicles/vehicle_data.gd")
const VehicleMechanics=preload("res://systems/vehicles/mechanics.gd")
const Dashboard=preload("res://interfaces/vehicle_dashboard.gd")
var dashboard:Control
var driving:bool=false
var vehicle_tab:int=0
var vehicle_focus:String=""
var vehicle_replay_available:bool=false
var controls:Label
signal network_action(action:String,args:Dictionary)
const Network=preload("res://systems/automation/network.gd")
signal industry_action(action:String,args:Dictionary)
const UI=preload("res://interfaces/ui_identity.gd")
const IndustryBoard=preload("res://interfaces/industry_board.gd")
var industry_board:Control
const Machine=preload("res://systems/industry/machine.gd")
const Recipes=preload("res://systems/industry/recipes.gd")
signal farm_action(action:String)
const Farm=preload("res://systems/agriculture/farm.gd")
signal build_menu_requested
signal build_rotate_requested
signal build_manage_requested
signal build_selected(kind:String)
signal structure_action(action:String)
signal audio_changed(key:String,value:float)
signal craft_grid_requested(cells:Array,width:int)
signal workbench_requested(action: String,id: String,index: int)
signal selected_consumption(id: String)
signal treatment_requested(id: String)
signal transfer_requested(id: String, quantity: int, deposit: bool)
signal drop_requested(id: String, quantity: int)
signal inventory_command(action: String,args: Dictionary)
signal quick_requested(index: int)
signal salvage_requested(action:String)
signal map_requested
signal close_requested
signal settings_requested
signal graphics_changed
signal attack_requested
signal save_requested
signal menu_requested
signal interact_requested
signal camera_requested
signal inventory_requested
const Building=preload("res://systems/construction/build_layout.gd")
const Catalog = preload("res://data/item_catalog.gd")
const InventoryPanel=preload("res://interfaces/inventory_panel.gd")
const Layout = preload("res://systems/world/world_layout.gd")
const Clock = preload("res://systems/environment/day_cycle.gd")
var survival_overlay:Control
var root: Control
var status: Label
var prompt: Label
var feedback: Label
var panel_feedback: Label
var back_button: Button
var reticle: Control
var panel: PanelContainer
var heading: Label
var list: VBoxContainer
var selected_panel: String = ""
var notice_timer: float = 0.0
var vehicle_tool_ready:bool=false
var quickbar: HBoxContainer
var quick_buttons: Array[Button]=[]
var quick_icons:Array[TextureRect]=[]
var quick_values:Array[Label]=[]
var compact_normal:StyleBoxFlat
var compact_selected:StyleBoxFlat
const Reticle=preload("res://interfaces/reticle.gd")
var inventory_view: VBoxContainer
var view_token: int=0
var build_palette:Label
const BUILD_GROUPS:={
	"Estrutura":["floor","wall","door","window","roof","ramp","fence","gate"],
	"Móveis":["chest","bed","bench"],
	"Indústria":["furnace","recycler","processor","sawmill","mixer","assembler"],
	"Logística":["belt","thermal_pipe","power_cable","water_pipe"],
	"Eletricidade":["solar","wind","generator","battery"],
	"Água":["rain_collector","water_pump","water_tank","irrigator"]
}

func _ready() -> void:
	root = Control.new()
	UI.apply(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var header := MarginContainer.new()
	header.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	header.offset_left = 24
	header.offset_top = 20
	header.offset_right = -24
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(header)
	survival_overlay=preload("res://interfaces/survival_overlay.gd").new()
	root.add_child(survival_overlay)
	survival_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var stack := VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(stack)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(row)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	status = Label.new()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_theme_font_size_override("font_size", 14)
	status.add_theme_color_override("font_outline_color", Color("#202923"))
	status.add_theme_constant_override("outline_size", 5)
	row.add_child(status)
	reticle=Reticle.new()
	reticle.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(reticle)
	reticle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	reticle.resized.connect(reticle.queue_redraw)
	prompt = Label.new()
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	prompt.offset_left = -360
	prompt.offset_right = 360
	prompt.offset_top = 26
	prompt.mouse_filter=Control.MOUSE_FILTER_IGNORE
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_constant_override("outline_size", 6)
	root.add_child(prompt)
	feedback = Label.new()
	feedback.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	feedback.offset_left = -500
	feedback.offset_right = 500
	feedback.offset_top = -169
	feedback.offset_bottom = -126
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.add_theme_constant_override("outline_size", 6)
	feedback.modulate = Color("#e5d5b0")
	root.add_child(feedback)
	controls = Label.new()
	controls.text = "WASD  Mover     Mouse  Interagir     TAB  Mochila     V  Câmera     M  Mapa     ESC  Pausa"
	controls.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	controls.offset_left = -420
	controls.offset_right = 420
	controls.offset_top = -20
	controls.offset_bottom=-2
	controls.mouse_filter=Control.MOUSE_FILTER_IGNORE
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.add_theme_font_size_override("font_size", 10)
	controls.add_theme_constant_override("outline_size", 4)
	root.add_child(controls)
	quickbar=HBoxContainer.new()
	quickbar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	quickbar.offset_left=-136
	quickbar.offset_right=136
	quickbar.offset_top=-78
	quickbar.offset_bottom=-23
	quickbar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	quickbar.add_theme_constant_override("separation",5)
	quickbar.alignment=BoxContainer.ALIGNMENT_CENTER
	root.add_child(quickbar)
	dashboard=Dashboard.new()
	root.add_child(dashboard)
	dashboard.mouse_filter=Control.MOUSE_FILTER_IGNORE
	dashboard.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dashboard.hide()
	# The compact survival hotbar from the legacy HUD, with Afterfall's own
	# four bindings instead of the incompatible old inventory.
	compact_normal=UI.panel_style(Color(0.05,0.07,0.06,0.66),Color(0.65,0.70,0.65,0.48),3.0,3)
	compact_selected=UI.panel_style(Color(0.05,0.07,0.06,0.66),Color("d8ddd4"),3.0,3,2)
	for i in range(4):
		var button:=Button.new()
		button.custom_minimum_size=Vector2(52,48)
		button.focus_mode=Control.FOCUS_NONE
		button.add_theme_stylebox_override("normal",compact_normal)
		button.add_theme_stylebox_override("disabled",compact_normal)
		button.add_theme_stylebox_override("hover",compact_selected)
		button.add_theme_stylebox_override("pressed",compact_selected)
		button.pressed.connect(func() -> void: quick_requested.emit(i))
		quickbar.add_child(button)
		quick_buttons.append(button)
		var content:=VBoxContainer.new()
		content.mouse_filter=Control.MOUSE_FILTER_IGNORE
		button.add_child(content)
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,4)
		content.add_theme_constant_override("separation",1)
		var top:=HBoxContainer.new()
		top.mouse_filter=Control.MOUSE_FILTER_IGNORE
		content.add_child(top)
		var key:=Label.new()
		key.text=str(i+1)
		key.mouse_filter=Control.MOUSE_FILTER_IGNORE
		key.add_theme_font_size_override("font_size",11)
		top.add_child(key)
		var image:=TextureRect.new()
		image.custom_minimum_size=Vector2(24,24)
		image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter=Control.MOUSE_FILTER_IGNORE
		top.add_child(image)
		quick_icons.append(image)
		var qty:=Label.new()
		qty.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		qty.add_theme_font_size_override("font_size",10)
		qty.mouse_filter=Control.MOUSE_FILTER_IGNORE
		content.add_child(qty)
		quick_values.append(qty)
	build_palette=Label.new()
	build_palette.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	build_palette.offset_left=-450
	build_palette.offset_right=450
	build_palette.offset_top=-112
	build_palette.offset_bottom=-42
	build_palette.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	build_palette.add_theme_constant_override("outline_size",5)
	build_palette.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(build_palette)
	build_palette.hide()
	panel = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -470
	panel.offset_right = 470
	panel.offset_top = -280
	panel.offset_bottom = 280
	var surface := StyleBoxFlat.new()
	surface.bg_color = UI.PANEL
	surface.border_color = UI.EDGE
	surface.set_border_width_all(1)
	surface.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", surface)
	root.add_child(panel)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	panel.add_child(body)
	heading = Label.new()
	heading.add_theme_font_size_override("font_size", 27)
	body.add_child(heading)
	var line := HSeparator.new()
	body.add_child(line)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	panel_feedback=Label.new()
	panel_feedback.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	panel_feedback.add_theme_color_override("font_color",Color("#e5d5b0"))
	panel_feedback.custom_minimum_size.y=22
	panel_feedback.hide()
	body.add_child(panel_feedback)
	back_button=Button.new()
	back_button.text="Voltar ao jogo"
	back_button.pressed.connect(func() -> void: close_requested.emit())
	body.add_child(back_button)
	panel.hide()

const Workbench=preload("res://systems/crafting/workbench.gd")

func render(needs: RefCounted, elapsed: float, yaw: float, target_label: String, location: String = "",weather:Dictionary={},covered:bool=false,crouched:bool=false,swimming:bool=false,movement:float=0.0) -> void:
	survival_overlay.visible=selected_panel.is_empty()
	status.visible=selected_panel.is_empty()
	controls.visible=selected_panel.is_empty() and not driving and not DisplayServer.is_touchscreen_available()
	survival_overlay.update_state(needs,yaw,driving,Clock.clock_text(elapsed),swimming,build_palette.visible)
	status.text=location
	if not weather.is_empty():
		status.text+=("\n" if not status.text.is_empty() else "")+"Dia %d • %s | %s • %.0f°C" % [weather.day,weather.season,weather.label,weather.temperature]
	var conditions:PackedStringArray=[]
	if covered:
		conditions.append("Abrigo")
	if crouched:
		conditions.append("Agachado")
	if needs.oxygen<99.0:
		conditions.append("O₂ %.0f%%" % needs.oxygen)
	if needs.wetness>=15:
		conditions.append("Molhado %.0f%%" % needs.wetness)
	if absf(needs.body_temperature-37.0)>0.8:
		conditions.append("Corpo %.1f°C" % needs.body_temperature)
	if needs.sleep_debt>=65:
		conditions.append("Sonolência")
	if not conditions.is_empty():
		status.text+="\n"+" · ".join(conditions)
	prompt.text = target_label
	prompt.visible = selected_panel.is_empty() and not driving
	reticle.visible = selected_panel.is_empty() and not driving
	reticle.update_state(0.0,not target_label.is_empty(),driving,clampf(movement,0.0,1.0))
	quickbar.visible=selected_panel.is_empty() and not driving and not build_palette.visible
	dashboard.visible=selected_panel.is_empty() and driving
	controls.text="TAB  Mochila   ·   B  Construir   ·   V  Câmera   ·   M  Mapa   ·   ESC  Pausa"
	feedback.offset_top=-244 if driving else -169
	feedback.offset_bottom=-201 if driving else -126

func _process(dt: float) -> void:
	notice_timer = maxf(0, notice_timer-dt)
	feedback.visible = notice_timer > 0 and selected_panel.is_empty()
	panel_feedback.visible=notice_timer>0 and not selected_panel.is_empty()

func notice(message: String) -> void:
	feedback.text = message
	panel_feedback.text=message
	notice_timer = 4.5

func clear_list() -> void:
	industry_board=null
	inventory_view=null
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()

func action_button(title: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size.y = 40
	button.pressed.connect(callback)
	list.add_child(button)
	return button

func render_quick(inventory: RefCounted,equipment: RefCounted) -> void:
	survival_overlay.update_equipment(inventory,equipment)
	for i in range(quick_buttons.size()):
		var key: String=equipment.quick[i]
		var b:=quick_buttons[i]
		quick_icons[i].texture=Catalog.icon(key) if key!="" else null
		var slot:int=inventory.best_usable_slot(key) if key!="" and Catalog.max_condition(key)>0 else -1
		quick_values[i].text=("%d%%"%roundi(100.0*inventory.slot(slot).condition/Catalog.max_condition(key)) if slot>=0 else str(inventory.amount(key))) if key!="" else "·"
		b.tooltip_text=Catalog.label(key) if key!="" else "Atribua na mochila"
		b.add_theme_stylebox_override("normal",compact_selected if key!="" and equipment.hand==key else compact_normal)
		b.disabled=key=="" or inventory.amount(key)<=0 or (Catalog.max_condition(key)>0 and slot<0)

func show_inventory(title: String,inventory: RefCounted,other: RefCounted,equipment: RefCounted) -> void:
	var side: String="bag"
	var index: int=-1
	if is_instance_valid(inventory_view) and selected_panel in ["inventory","storage"]:
		side=inventory_view.selected_side
		index=inventory_view.selected_index
	if other==null and side=="storage":
		side="bag"
		index=-1
	var next_panel:="inventory" if other==null else "storage"
	if selected_panel!=next_panel: list.get_parent().set_deferred("scroll_vertical",0)
	selected_panel=next_panel
	heading.text=title
	clear_list()
	view_token+=1
	inventory_view=InventoryPanel.new()
	list.add_child(inventory_view)
	inventory_view.command.connect(func(action: String,args: Dictionary) -> void: inventory_command.emit(action,args))
	if other==null:
		var shortcuts:=HBoxContainer.new()
		list.add_child(shortcuts)
		list.move_child(shortcuts,0)
		for option in ["Fabricação manual 2 × 2","Livro de receitas"]:
			var b:=Button.new()
			b.text=option
			b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			b.custom_minimum_size.y=42
			b.pressed.connect(func()->void:
				if option=="Livro de receitas": open_recipe_book(inventory,equipment)
				else: open_handcraft(inventory,equipment))
			shortcuts.add_child(b)
	inventory_view.setup(inventory,other,equipment,view_token,side,index)
	panel.show()

func open_recipe_book(inventory:RefCounted,equipment:RefCounted)->void:
	selected_panel="recipes"
	heading.text="Livro de receitas"
	clear_list()
	list.get_parent().set_deferred("scroll_vertical",0)
	action_button("Voltar à mochila",func()->void:open_inventory(inventory,equipment))
	var book:=preload("res://interfaces/recipe_book.gd").new()
	list.add_child(book)
	book.setup(inventory)
	panel.show()

func open_salvage(title:String,reward:Dictionary,condition:int,available:bool,equipped:bool)->void:
	selected_panel="salvage"
	heading.text="Desmontagem"
	clear_list()
	vehicle_label(title)
	if not reward.is_empty(): vehicle_label("Próxima etapa: "+Workbench.describe(reward))
	vehicle_label("Chave de desmontagem · %d/120"%condition if available else "Necessário: chave de desmontagem em boas condições.",Color("#a6dbb5") if equipped else Color("#f1a56d"))
	if available and not equipped:
		action_button("Equipar chave de desmontagem",func()->void:salvage_requested.emit("equip"))
	if not available:
		vehicle_label("Encontre a chave perto do carro abandonado inicial ou fabrique na grade manual: "+Workbench.describe(Workbench.RECIPES.salvage_wrench))
	var remove:=action_button("Desmontar próxima etapa",func()->void:salvage_requested.emit("strip"))
	remove.name="SalvageNext"
	remove.disabled=not equipped
	action_button("Cancelar",func()->void:close_requested.emit())
	panel.show()

func open_inventory(inventory: RefCounted,equipment: RefCounted=null) -> void:
	show_inventory("Inventário",inventory,null,equipment)

func open_storage(title: String,backpack: RefCounted,storage: RefCounted,equipment: RefCounted=null) -> void:
	show_inventory(title,backpack,storage,equipment)

func open_map(visited: Dictionary, focus: Vector2i) -> void:
	selected_panel="map"
	heading.text="Mapa regional  ·  %d/81 visitadas" % visited.size()
	clear_list()
	var orientation := Label.new()
	orientation.text="N ↑    O ←  → L    ↓ S   ·   Cada setor: 244 m"
	orientation.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	list.add_child(orientation)
	var map_grid := GridContainer.new()
	map_grid.columns=9
	map_grid.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	map_grid.add_theme_constant_override("h_separation",4)
	map_grid.add_theme_constant_override("v_separation",3)
	list.add_child(map_grid)
	var detail := Label.new()
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail.custom_minimum_size.y=46
	var names := {"origin":"R","forest":"B","house":"C","outpost":"P","depot":"D","garage":"O","rural":"F","clinic":"M","store":"S"}
	for z in range(-Layout.RADIUS,Layout.RADIUS+1):
		for x in range(-Layout.RADIUS,Layout.RADIUS+1):
			var coord:=Vector2i(x,z)
			var key:=Layout.key(coord)
			var data: Dictionary=visited.get(key,{})
			var cell:=Button.new()
			cell.custom_minimum_size=Vector2(42,31)
			cell.disabled=data.is_empty()
			if coord==focus:
				cell.text="●"
				cell.modulate=Color("#f3d397")
			elif not data.is_empty():
				cell.text=names.get(data.extra if not str(data.extra).is_empty() else data.kind,"·")
				cell.modulate=Color("#b6d7bb")
			else:
				cell.text="·"
				cell.modulate=Color("#66736d")
			if not data.is_empty():
				var description := "%s  —  %s%s" % [key,data.title," / "+str(data.extra_title) if not str(data.extra_title).is_empty() else ""]
				cell.tooltip_text=description
				cell.pressed.connect(func() -> void: detail.text=description)
				if coord==focus:
					detail.text="Você está em "+description
			map_grid.add_child(cell)
	list.add_child(detail)
	var legend := Label.new()
	legend.text="R Refúgio · B Bosque · C Casa · P Posto  |  D Depósito · O Oficina · F Rural · M Médico · S Mercearia"
	legend.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	legend.modulate=Color("#b8c3b5")
	list.add_child(legend)
	panel.show()

func open_pause(dead: bool = false,levels:Dictionary={}) -> void:
	selected_panel = "death" if dead else "pause"
	heading.text = "Você não sobreviveu" if dead else "Partida pausada"
	clear_list()
	if not dead:
		action_button("Salvar partida", func() -> void: save_requested.emit())
		action_button("Configurações gráficas", func() -> void: settings_requested.emit())
		for key in levels:
			var label:=Label.new()
			label.text="Volume ambiente" if key=="ambience" else "Volume efeitos"
			list.add_child(label)
			var slider:=HSlider.new()
			slider.min_value=0.0
			slider.max_value=1.0
			slider.step=0.05
			slider.value=levels[key]
			slider.custom_minimum_size.y=32
			list.add_child(slider)
			slider.value_changed.connect(func(value:float)->void: audio_changed.emit(key,value))
	action_button("Voltar ao menu", func() -> void: menu_requested.emit())
	panel.show()
	back_button.visible = not dead

func open_settings() -> void:
	selected_panel="settings"
	heading.text="Configurações gráficas e câmera"
	clear_list()
	var settings:=preload("res://interfaces/settings_panel.gd").new()
	list.add_child(settings)
	settings.setup()
	settings.changed.connect(func()->void:graphics_changed.emit())
	panel.show()

func close() -> void:
	selected_panel = ""
	panel.hide()
	back_button.show()


var crafting_board:Control
func make_craft_grid(inventory:RefCounted,width:int)->void:
	view_token+=1
	crafting_board=preload("res://interfaces/crafting_grid.gd").new()
	list.add_child(crafting_board)
	crafting_board.craft_requested.connect(func(cells:Array,side:int)->void:craft_grid_requested.emit(cells,side))
	crafting_board.setup(inventory,width,view_token)

func open_handcraft(inventory:RefCounted,equipment:RefCounted)->void:
	selected_panel="handcraft"
	heading.text="Fabricação manual"
	clear_list()
	list.get_parent().set_deferred("scroll_vertical",0)
	action_button("Voltar à mochila",func()->void:open_inventory(inventory,equipment))
	make_craft_grid(inventory,2)
	panel.show()

func open_workbench(inventory:RefCounted)->void:
	selected_panel="workbench"
	heading.text="Bancada de recuperação"
	clear_list()
	list.get_parent().set_deferred("scroll_vertical",0)
	make_craft_grid(inventory,3)
	var heading_service:=Label.new()
	heading_service.text="Manutenção e reaproveitamento"
	list.add_child(heading_service)
	for i in range(inventory.capacity):
		var item:Dictionary=inventory.slot(i)
		var id:String=item.get("id","")
		if not Workbench.REPAIRS.has(id) and not Workbench.DISMANTLE.has(id):
			continue
		var line:=Label.new()
		line.text="%s · espaço %d · condição %.2f%%"%[Catalog.label(id),i+1,100.0*float(item.condition)/Catalog.max_condition(id)]
		list.add_child(line)
		if Workbench.REPAIRS.has(id):
			var repair:=action_button("Reparar +%d — %s"%[Workbench.REPAIR_AMOUNT,Workbench.describe(Workbench.REPAIRS[id])],func()->void:workbench_requested.emit("repair",id,i))
			repair.disabled=not Workbench.service(inventory,i,"repair",false)
		var dismantle:=action_button("Desmontar → "+Workbench.describe(Workbench.DISMANTLE[id]),func()->void:workbench_requested.emit("dismantle",id,i))
		dismantle.disabled=not Workbench.service(inventory,i,"dismantle",false)
	panel.show()

func show_build_palette(kind:String)->void:
	build_palette.visible=kind!=""
	quickbar.visible=kind==""
	if kind=="vehicle_chassis":
		build_palette.text="CHASSI AUTOMOTIVO · clique posicionar · R girar · Esc cancelar"
	elif kind!="":
		build_palette.text="CONSTRUÇÃO  /  "+Building.ITEMS[kind].title+"\nRoda do mouse: trocar peça  ·  B: categorias  ·  Esc: sair"

func open_build_catalog(inventory:RefCounted)->void:
	selected_panel="build_catalog"
	heading.text="Construção"
	clear_list()
	var tabs:=TabContainer.new()
	tabs.custom_minimum_size.y=350
	list.add_child(tabs)
	for category in BUILD_GROUPS:
		var grid:=GridContainer.new()
		grid.name=category
		grid.columns=3
		tabs.add_child(grid)
		for kind in BUILD_GROUPS[category]:
			var definition:Dictionary=Building.ITEMS[kind]
			var costs:PackedStringArray=[]
			var affordable:=true
			for id in definition.cost:
				costs.append("%d/%d %s"%[inventory.amount(id),definition.cost[id],Catalog.label(id)])
				affordable=affordable and inventory.amount(id)>=definition.cost[id]
			var button:=Button.new()
			button.text=definition.title+"\n"+" + ".join(costs)
			button.custom_minimum_size=Vector2(265,88)
			button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			button.pressed.connect(func()->void:build_selected.emit(kind))
			button.modulate=Color.WHITE if affordable else Color("#b6aaa0")
			grid.add_child(button)
	panel.show()

func open_structure(row_data:Dictionary,can_remove:bool)->void:
	selected_panel="structure"
	heading.text=Building.ITEMS[row_data.kind].title
	clear_list()
	var label:=Label.new()
	label.text="Integridade: %d / %d" % [row_data.hp,Building.ITEMS[row_data.kind].hp]
	list.add_child(label)
	var repair:=action_button("Reparar +40 · 1 madeira",func()->void:structure_action.emit("repair"))
	repair.disabled=int(row_data.hp)>=int(Building.ITEMS[row_data.kind].hp)
	var refund:PackedStringArray=[]
	for id in Building.cost_delta(row_data.kind,true):
		refund.append("%d %s" % [Building.cost_delta(row_data.kind,true)[id],Catalog.label(id)])
	var remove:=action_button("Desmontar · recuperar "+", ".join(refund),func()->void:structure_action.emit("demolish"))
	remove.disabled=not can_remove
	if not can_remove:
		var reason:=Label.new()
		reason.text="Remova as peças sustentadas ou esvazie o recipiente primeiro."
		list.add_child(reason)
	if row_data.kind in Building.FURNITURE:
		var move:=action_button("Reposicionar",func()->void:structure_action.emit("move"))
		move.disabled=not can_remove
	panel.show()

func open_farm(row:Dictionary,inv:RefCounted)->void:
	selected_panel="farm"
	heading.text="Cultivo"
	clear_list()
	var status_label:=Label.new()
	status_label.text="%s · Progresso %d%%\nUmidade %d%% · Fertilidade %d%%" % ["Solo preparado" if row.kind=="" else Farm.CROPS[row.kind].title,roundi(row.progress*100.0),roundi(row.moisture*100.0),roundi(row.fertility*100.0)]
	list.add_child(status_label)
	if row.kind=="":
		for kind in Farm.CROPS:
			var crop:Dictionary=Farm.CROPS[kind]
			var b:=action_button("Plantar %s · %d sementes" % [crop.title,inv.amount(crop.seed)],func()->void:farm_action.emit("plant:"+kind))
			b.disabled=inv.amount(crop.seed)==0
		action_button("Desfazer canteiro vazio",func()->void:farm_action.emit("remove"))
	else:
		var harvest:=action_button("Colher frutos e recuperar sementes",func()->void:farm_action.emit("harvest"))
		harvest.disabled=row.progress<1.0
	var water:=action_button("Irrigar · 1 garrafa de água",func()->void:farm_action.emit("water"))
	water.disabled=row.moisture>=0.94 or inv.amount("raw_water")+inv.amount("clean_water")==0
	var fertilizer:=action_button("Adubar · 1 composto orgânico",func()->void:farm_action.emit("compost"))
	fertilizer.disabled=row.fertility>=0.95 or inv.amount("compost")==0
	panel.show()

func industry_line(message:String)->void:
	var line:=Label.new()
	line.text=message
	line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	list.add_child(line)

func open_industry(row:Dictionary,inv:RefCounted,links:Dictionary,elapsed:float,auto:int=0,power_status:String="")->void:
	selected_panel="industry"
	heading.text=Recipes.TITLES[row.kind]
	clear_list()
	view_token+=1
	industry_board=IndustryBoard.new()
	list.add_child(industry_board)
	industry_board.command.connect(func(action:String,args:Dictionary)->void:industry_action.emit(action,args))
	industry_board.setup(row,inv,links,elapsed,view_token,auto,power_status)
	panel.show()

func network_select(items:Dictionary,current:String,action:String,placeholder:String)->void:
	var options:=OptionButton.new()
	var ids:Array[String]=[""]
	options.add_item(placeholder)
	for id in items:
		ids.append(id)
		options.add_item(str(items[id]))
	var index:=ids.find(current)
	options.select(maxi(0,index))
	options.item_selected.connect(func(i:int)->void:network_action.emit(action,{"id":ids[i]}))
	list.add_child(options)

func open_network(row:Dictionary,view:Dictionary,inv:RefCounted)->void:
	selected_panel="network"
	heading.text=Network.TITLES[row.kind]
	clear_list()
	industry_line(("Ativo" if row.enabled else "Desligado")+" · "+str(view.status))
	action_button("Desligar" if row.enabled else "Ligar",func()->void:network_action.emit("toggle",{}))
	if row.kind in Network.ROUTES:
		industry_line("Origem e destino até 6 m da estação · uma unidade/2 s")
		network_select(view.source,row.source,"source","Selecionar origem")
		network_select(view.dest,row.dest,"dest","Selecionar destino")
		if row.kind!="water_pipe":
			var filters:Dictionary={}
			for item in view.filters:
				filters[item]=Recipes.label(item)
			network_select(filters,row.filter,"filter","Qualquer material compatível")
		industry_line("Esteira consome energia; dutos são passivos." if row.kind=="belt" else "Duto térmico exclusivo da fornalha à recicladora." if row.kind=="thermal_pipe" else "Transfere água bruta entre reservatórios e irrigadores.")
	match row.kind:
		"power_cable":
			industry_line("Conecta cabos e equipamentos a até 6 m. Desligar rompe este trecho.")
		"solar":
			industry_line("Gera 1–3 energia/2 s durante o dia. "+("Céu livre." if view.wet else "Cobertura bloqueia o sol."))
		"wind":
			industry_line("Gera 1–2 energia/2 s de acordo com o vento.")
		"generator":
			industry_line("Madeira %d/%d · Reserva %d/12 · 4 energia/2 s" % [row.fuel,Network.FUEL_CAP,row.reserve])
			var deposit:=action_button("Depositar 1 madeira",func()->void:network_action.emit("fuel_in",{}))
			deposit.disabled=inv.amount("wood")==0 or int(row.fuel)>=Network.FUEL_CAP
			var withdraw:=action_button("Retirar 1 madeira",func()->void:network_action.emit("fuel_out",{}))
			withdraw.disabled=int(row.fuel)==0
			if int(row.reserve)>0:
				action_button("Dissipar energia restante",func()->void:network_action.emit("drain",{}))
		"battery":
			industry_line("Carga %d/%d" % [row.charge,Network.BATTERY_CAP])
			if int(row.charge)>0:
				action_button("Descarregar bateria",func()->void:network_action.emit("drain",{}))
	if Network.WATER_CAP.has(row.kind):
		industry_line("Água bruta %d/%d" % [row.water,Network.WATER_CAP[row.kind]])
		if row.kind=="rain_collector":
			industry_line("Coleta durante a chuva. "+("Céu livre." if view.wet else "Coberto."))
		elif row.kind=="water_pump":
			industry_line("Bombeia com energia. "+("Água natural ao alcance." if view.wet else "Sem água natural a até 6 m."))
		elif row.kind=="irrigator":
			industry_line("Irriga plantios secos até 6 m, gastando uma unidade de água.")
		var deposit:=action_button("Esvaziar garrafa de água bruta",func()->void:network_action.emit("water_in",{}))
		deposit.disabled=inv.amount("raw_water")==0 or int(row.water)>=int(Network.WATER_CAP[row.kind])
		var take:=action_button("Encher garrafa com água bruta",func()->void:network_action.emit("water_out",{}))
		take.disabled=inv.amount("empty_bottle")==0 or int(row.water)==0
		if int(row.water)>0:
			action_button("Drenar água para o solo",func()->void:network_action.emit("drain",{}))
	panel.show()

func show_service_progress(title:String,progress:float)->void:
	if not is_instance_valid(service_box):
		service_box=PanelContainer.new()
		root.add_child(service_box)
		service_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		service_box.offset_left=-180
		service_box.offset_right=180
		service_box.offset_top=-210
		service_box.offset_bottom=-100
		var content:=VBoxContainer.new()
		service_box.add_child(content)
		service_text=Label.new()
		service_text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		content.add_child(service_text)
		service_bar=ProgressBar.new()
		service_bar.custom_minimum_size.y=18
		content.add_child(service_bar)
		var cancel:=Button.new()
		cancel.text="Cancelar / fechar"
		cancel.pressed.connect(func()->void:service_cancel_requested.emit())
		content.add_child(cancel)
	service_box.show()
	service_text.text=title
	service_bar.value=clampf(progress,0.0,1.0)*100.0

func hide_service_progress()->void:
	if is_instance_valid(service_box): service_box.hide()

func render_vehicle(car:Node3D,third_person:bool=true)->void:
	driving=is_instance_valid(car)
	if driving:
		dashboard.update_car(car,third_person)
	else:
		dashboard.clear()

func vehicle_tool_notice(bag:RefCounted)->void:
	if vehicle_tool_ready: return
	vehicle_label("Desmontagem requer uma chave de desmontagem equipada.",Color("#f1a56d"))
	if bag.best_usable_slot("salvage_wrench")>=0:
		action_button("Equipar chave",func()->void:vehicle_action.emit("equip_salvage",""))
	else:
		vehicle_label("Fabricação manual: "+Workbench.describe(Workbench.RECIPES.salvage_wrench))

func vehicle_button(row:Dictionary,cargo:RefCounted,bag:RefCounted,action:String,key:String,title:String)->void:
	var button:=action_button(title,func()->void:vehicle_action.emit(action,key))
	button.disabled=not VehicleData.service(row,cargo,bag,action,key,false) or (action in ["strip","recover_part","unmount","scrap"] and not vehicle_tool_ready)

func vehicle_label(title:String,color:Color=Color.WHITE)->void:
	var label:=Label.new()
	label.text=title
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.modulate=color
	list.add_child(label)

func vehicle_component(row:Dictionary,cargo:RefCounted,bag:RefCounted,key:String)->void:
	var condition:float=row.components[key]
	var title:String=VehicleMechanics.COMPONENT_NAMES[VehicleMechanics.COMPONENT_KEYS.find(key)]
	vehicle_label(title+" · "+VehicleData.condition_text(row,key),Color("#f1a56d") if condition<60.0 else Color("#a6dbb5"))
	var bar:=ProgressBar.new()
	bar.value=condition
	bar.show_percentage=false
	bar.custom_minimum_size.y=9
	list.add_child(bar)
	vehicle_button(row,cargo,bag,"repair",key,"Reparar +25 · "+Recipes.describe(VehicleData.COSTS[key]))
	vehicle_button(row,cargo,bag,"replace",key,"Instalar nova · "+Catalog.label(VehicleData.PARTS[key]))
	if VehicleData.RECOVERABLE.has(key):
		if condition>0.0:
			var message:String="Retirar componente utilizável para mochila"
			if key=="tank" and row.fuel>0.0: message+=" (descarta combustível)"
			vehicle_button(row,cargo,bag,"recover_part",key,message)
		else:
			for i in bag.capacity:
				var unit:Dictionary=bag.slot(i)
				if unit.get("id","")==VehicleData.RECOVERABLE[key]:
					vehicle_button(row,cargo,bag,"install_used",key+":"+str(i),"Instalar %s · %.2f%% · espaço %d"%[Catalog.label(unit.id),float(unit.condition)/100.0,i+1])
	if VehicleData.STRIP_OUTPUT.has(key):
		var strip:=action_button("Retirar peça para o chão",func()->void:vehicle_action.emit("strip_ground",key))
		strip.disabled=VehicleData.strip_reward(row,key)=="" or not vehicle_tool_ready

func open_vehicle_component(row:Dictionary,cargo:RefCounted,bag:RefCounted,key:String)->void:
	if row.components.chassis<=0.0 or not VehicleData.Mechanics.COMPONENT_KEYS.has(key):
		open_vehicle(row,cargo,bag,0)
		return
	vehicle_focus=key
	selected_panel="vehicle"
	heading.text=VehicleData.component_name(key)
	clear_list()
	vehicle_tool_notice(bag)
	vehicle_component(row,cargo,bag,key)
	if key.begins_with("tire_"):
		for related in ["wheels","suspension"]:
			var other:String=related
			action_button(VehicleData.component_name(other)+" · "+VehicleData.condition_text(row,other),func()->void:open_vehicle_component(row,cargo,bag,other))
	if key=="doors":
		action_button("Entrar no veículo",func()->void:vehicle_action.emit("enter",""))
	action_button("Diagnóstico geral",func()->void:open_vehicle(row,cargo,bag,0))
	panel.show()

func open_vehicle(row:Dictionary,cargo:RefCounted,bag:RefCounted,tab:int=-1)->void:
	vehicle_focus=""
	if row.components.chassis<=0.0:
		open_vehicle_wreck(row,cargo,bag)
		return
	if tab>=0: vehicle_tab=tab
	selected_panel="vehicle"
	heading.text=VehicleData.NAMES[row.kind]
	clear_list()
	vehicle_tool_notice(bag)
	var tabs:=GridContainer.new()
	tabs.columns=2
	list.add_child(tabs)
	var titles:=["Diagnóstico","Motor e elétrica","Rodas e chassi","Carroceria","Melhorias","Módulos e desmonte","Personalização"]
	for i in titles.size():
		var button:=Button.new()
		button.text=titles[i]
		button.custom_minimum_size.y=40
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.disabled=i==vehicle_tab
		button.pressed.connect(func()->void:open_vehicle(row,cargo,bag,i))
		tabs.add_child(button)
	if vehicle_replay_available:
		action_button("Ver instalação no carro",func()->void:vehicle_action.emit("replay_service",""))
	match vehicle_tab:
		0:
			var issues:=VehicleData.start_issues(row)
			vehicle_label("Pronto para ligar" if issues.is_empty() else "Partida bloqueada: "+", ".join(issues),Color("#a6dbb5") if issues.is_empty() else Color("#f1a56d"))
			if VehicleData.missing_wheels(row): vehicle_label("Roda ausente: instale um pneu para voltar a dirigir.",Color("#f1a56d"))
			for key in VehicleMechanics.COMPONENT_KEYS:
				if row.components[key]<60.0:
					vehicle_label("%s: %.0f%%"%[VehicleMechanics.COMPONENT_NAMES[VehicleMechanics.COMPONENT_KEYS.find(key)],row.components[key]])
			action_button("Entrar no veículo",func()->void:vehicle_action.emit("enter",""))
			action_button("Porta-malas · %d espaços"%cargo.capacity,func()->void:vehicle_action.emit("cargo",""))
			vehicle_button(row,cargo,bag,"refuel","","Abastecer 25 unidades · tanque %.0f%% · 1 galão"%row.fuel)
		1:
			var hood:=action_button("Abrir / fechar capô",func()->void:vehicle_action.emit("open_panel","Hood"))
			hood.disabled=not row.get("panels",{}).get("hood",true)
			for key in ["engine","battery","tank","radiator","lights"]:
				vehicle_component(row,cargo,bag,key)
		2:
			for key in ["tire_fl","tire_fr","tire_rl","tire_rr","suspension","wheels","chassis"]:
				vehicle_component(row,cargo,bag,key)
		3:
			for key in ["doors","windshield"]:
				vehicle_component(row,cargo,bag,key)
			for key in VehicleData.PANEL_PARTS:
				var label:String="Capô" if key=="hood" else "Tampa traseira"
				var part_name:String=VehicleData.PANEL_PARTS[key]
				var present:bool=row.get("panels",{}).get(key,true)
				var open:=action_button("Abrir / fechar "+label,func()->void:vehicle_action.emit("open_panel",part_name))
				open.disabled=not present
				var remove:=action_button("Desmontar "+label+" para o chão",func()->void:vehicle_action.emit("strip_ground",key))
				remove.disabled=not present or not vehicle_tool_ready
				vehicle_button(row,cargo,bag,"replace_panel",key,"Instalar "+label+" · 1 chapa de ferro")
			for side in ["Door_L","Door_R"]:
				var label:String="Porta esquerda" if side=="Door_L" else "Porta direita"
				var open:=action_button("Abrir / fechar "+label,func()->void:vehicle_action.emit("open_panel",side))
				open.disabled=row.components.doors<=0.0
		4:
			for key in VehicleData.Upgrades.DEFINITIONS:
				var definition:Dictionary=VehicleData.Upgrades.DEFINITIONS[key]
				var installed:=VehicleData.Upgrades.installed(row,key)
				vehicle_label(definition.name+(" · instalada" if installed else ""),Color("#a6dbb5") if installed else Color.WHITE)
				vehicle_label(definition.effect)
				if installed:
					vehicle_label("Eficiência da melhoria: %.0f%%"%[VehicleData.Upgrades.strength(row,key)*100.0])
				else:
					var missing:Array[String]=[]
					for part in definition.requires:
						if row.components[part]<VehicleData.Upgrades.MIN_CONDITION:
							missing.append(VehicleMechanics.COMPONENT_NAMES[VehicleMechanics.COMPONENT_KEYS.find(part)])
					if not missing.is_empty(): vehicle_label("Repare até 60%: "+", ".join(missing),Color("#f1a56d"))
					vehicle_button(row,cargo,bag,"upgrade",key,"Instalar · "+Recipes.describe(definition.cost))
		5:
			if row.kind=="pickup":
				vehicle_label("Módulo: "+VehicleData.MODULE_NAMES[row.module])
				if row.module=="":
					for key in VehicleData.MODULES:
						vehicle_button(row,cargo,bag,"mount",key,"Instalar "+VehicleData.MODULE_NAMES[key]+" · "+Recipes.describe(VehicleData.MODULES[key]))
				else:
					vehicle_button(row,cargo,bag,"unmount","","Retirar módulo · recuperar uma tábua")
			add_vehicle_scrap_button(row,cargo,bag)
		6:
			vehicle_label("Revestimento atual: "+VehicleData.Finish.OPTIONS[row.get("finish","original")].name)
			vehicle_label("Película de plástico recuperado · "+Recipes.describe(VehicleData.Finish.COST))
			if row.components.chassis<60.0: vehicle_label("Repare o chassi até 60% antes de aplicar.",Color("#f1a56d"))
			var palette:=GridContainer.new()
			palette.columns=2
			list.add_child(palette)
			for key in VehicleData.Finish.OPTIONS:
				var option:Dictionary=VehicleData.Finish.OPTIONS[key]
				var selected:bool=key==row.get("finish","original")
				var choice:=VBoxContainer.new()
				choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				palette.add_child(choice)
				var sample:=ColorRect.new()
				sample.color=Color(option.color)
				sample.custom_minimum_size.y=32
				sample.mouse_filter=Control.MOUSE_FILTER_IGNORE
				choice.add_child(sample)
				var apply:=Button.new()
				apply.text=option.name+(" ✓" if selected else "")
				apply.custom_minimum_size.y=40
				apply.disabled=not VehicleData.service(row,cargo,bag,"finish",key,false)
				apply.pressed.connect(func()->void:vehicle_action.emit("finish",key))
				choice.add_child(apply)

	panel.show()

func open_vehicle_wreck(row:Dictionary,cargo:RefCounted,bag:RefCounted)->void:
	selected_panel="vehicle"
	heading.text="Carcaça destruída"
	clear_list()
	if VehicleData.Fire.burning(row):
		heading.text="Veículo em chamas"
		var warning:=Label.new()
		warning.text="Fogo ativo · %.0f s restantes. Feche o painel e afaste-se para aguardar."%row.fire_remaining
		list.add_child(warning)
		vehicle_button(row,cargo,bag,"extinguish","","Usar extintor")
		panel.show()
		return
	vehicle_tool_notice(bag)
	var info:=Label.new()
	info.text="%d componentes restantes · retire as peças antes da estrutura"%VehicleData.wreck_parts_remaining(row)
	list.add_child(info)
	action_button("Retirar carga do porta-malas",func()->void:vehicle_action.emit("cargo",""))
	if row.module!="":
		vehicle_button(row,cargo,bag,"unmount","","Retirar módulo")
	for key in VehicleData.STRIP_OUTPUT.keys()+VehicleData.PANEL_PARTS.keys():
		var item:=VehicleData.strip_reward(row,key)
		var title:String="Capô" if key=="hood" else ("Tampa traseira" if key=="tailgate" else VehicleMechanics.COMPONENT_NAMES[VehicleMechanics.COMPONENT_KEYS.find(key)])
		var strip:=action_button(title+" · "+("retirada concluída" if item=="" else Catalog.label(item)),func()->void:vehicle_action.emit("strip_ground",key))
		strip.disabled=item=="" or not vehicle_tool_ready
	vehicle_label("Componentes internos sobreviventes · recuperação opcional")
	for key in ["engine","battery","tank","radiator"]:
		var condition:float=row.components[key]
		if condition<=0.0: continue
		var title:String="Recuperar %s · %.2f%%"%[VehicleData.component_name(key),condition]
		vehicle_button(row,cargo,bag,"recover_part",key,title)
	add_vehicle_scrap_button(row,cargo,bag)
	panel.show()

func add_vehicle_scrap_button(row:Dictionary,cargo:RefCounted,bag:RefCounted)->void:
	var remaining:=VehicleData.wreck_parts_remaining(row)
	if remaining>0: vehicle_label("Faltam %d peças externas. Retire rodas, portas, faróis, capô e tampa na aba correspondente antes da estrutura final."%remaining)
	var dismantle:=action_button("Desmontar definitivamente…",func()->void:
		var confirm:=ConfirmationDialog.new()
		confirm.dialog_text="Desmontar o veículo em sucata? Esta ação não poderá ser desfeita."
		confirm.confirmed.connect(func()->void:
			vehicle_action.emit("scrap","")
			confirm.queue_free())
		confirm.canceled.connect(confirm.queue_free)
		add_child(confirm)
		confirm.popup_centered())
	dismantle.disabled=not vehicle_tool_ready or not VehicleData.service(row,cargo,bag,"scrap","",false)
