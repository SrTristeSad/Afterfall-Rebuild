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
signal foundry_requested(action:String,qty:int)
signal workbench_requested(action: String,id: String,index: int)
signal selected_consumption(id: String)
signal treatment_requested(id: String)
signal transfer_requested(id: String, quantity: int, deposit: bool)
signal drop_requested(id: String, quantity: int)
signal inventory_command(action: String,args: Dictionary)
signal quick_requested(index: int)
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
var reticle: Label
var panel: PanelContainer
var heading: Label
var list: VBoxContainer
var bars: Dictionary = {}
var selected_panel: String = ""
var notice_timer: float = 0.0
var quickbar: HBoxContainer
var quick_buttons: Array[Button]=[]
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
	for item in [["VIDA", Color("#c78978")], ["FOME", Color("#c0a36f")], ["SEDE", Color("#83aeb9")], ["ENERGIA", Color("#9fac89")]]:
		var column := VBoxContainer.new()
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(column)
		column.hide()
		var label := Label.new()
		label.text = item[0]
		label.add_theme_font_size_override("font_size",12)
		label.modulate = Color("#e6e1d6")
		column.add_child(label)
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(96, 8)
		bar.show_percentage = false
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0.08, 0.1, 0.09, 0.84)
		var fill := StyleBoxFlat.new()
		fill.bg_color = item[1]
		bar.add_theme_stylebox_override("background", bg)
		bar.add_theme_stylebox_override("fill", fill)
		column.add_child(bar)
		bars[item[0]] = bar
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	status = Label.new()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_theme_font_size_override("font_size", 17)
	status.add_theme_color_override("font_outline_color", Color("#202923"))
	status.add_theme_constant_override("outline_size", 5)
	row.add_child(status)
	reticle = Label.new()
	reticle.text = "·"
	reticle.add_theme_font_size_override("font_size", 38)
	reticle.add_theme_constant_override("outline_size", 4)
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	reticle.offset_left = -18
	reticle.offset_right = 18
	reticle.offset_top = -24
	reticle.offset_bottom = 24
	root.add_child(reticle)
	prompt = Label.new()
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	prompt.offset_left = -360
	prompt.offset_right = 360
	prompt.offset_top = 32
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
	controls.offset_top = -34
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.add_theme_font_size_override("font_size", 16)
	controls.add_theme_constant_override("outline_size", 4)
	root.add_child(controls)
	quickbar=HBoxContainer.new()
	quickbar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	quickbar.offset_left=-186
	quickbar.offset_right=186
	quickbar.offset_top=-112
	quickbar.offset_bottom=-45
	quickbar.add_theme_constant_override("separation",5)
	quickbar.alignment=BoxContainer.ALIGNMENT_CENTER
	root.add_child(quickbar)
	dashboard=Dashboard.new()
	root.add_child(dashboard)
	dashboard.mouse_filter=Control.MOUSE_FILTER_IGNORE
	dashboard.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	dashboard.offset_left=-177
	dashboard.offset_right=177
	dashboard.offset_top=-190
	dashboard.offset_bottom=-35
	dashboard.hide()
	for i in range(4):
		var button:=Button.new()
		button.custom_minimum_size=Vector2(86,60)
		button.focus_mode=Control.FOCUS_NONE
		button.expand_icon=true
		button.add_theme_constant_override("icon_max_width",28)
		button.pressed.connect(func() -> void: quick_requested.emit(i))
		quickbar.add_child(button)
		quick_buttons.append(button)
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
	surface.bg_color = Color("#202924")
	surface.border_color = Color("#56675f")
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
const Wounds=preload("res://systems/survival/wounds.gd")

func render(needs: RefCounted, elapsed: float, yaw: float, target_label: String, location: String = "",weather:Dictionary={},covered:bool=false,crouched:bool=false) -> void:
	survival_overlay.visible=selected_panel.is_empty()
	survival_overlay.update_state(needs,yaw,driving)
	bars.VIDA.value = needs.hp
	bars.FOME.value = needs.food
	bars.SEDE.value = needs.water
	bars.ENERGIA.value = needs.energy
	var directions := ["N", "NE", "L", "SE", "S", "SO", "O", "NO"]
	var index := posmod(roundi(-rad_to_deg(yaw) / 45.0), 8)
	status.text = "%s   |   %s%s" % [directions[index], Clock.clock_text(elapsed), "\n"+location if not location.is_empty() else ""]
	if not weather.is_empty():
		status.text+="\nDia %d • %s | %s • %.0f°C" % [weather.day,weather.season,weather.label,weather.temperature]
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
	var wound:=Wounds.description(needs.wound_state)
	if not wound.is_empty():
		status.text+="\n"+wound
	prompt.text = target_label
	prompt.visible = selected_panel.is_empty()
	reticle.visible = selected_panel.is_empty() and not driving
	quickbar.visible=selected_panel.is_empty() and not driving and not build_palette.visible
	dashboard.visible=selected_panel.is_empty() and driving
	controls.text="W/S  Acelerar/ré     A/D  Direção     Espaço  Frear     H  Motor     V  Câmera     Clique dir.  Sair" if driving else "WASD  Mover     Mouse  Interagir     TAB  Mochila     V  Câmera     M  Mapa     ESC  Pausa"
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
	for i in range(quick_buttons.size()):
		var key: String=equipment.quick[i]
		var b:=quick_buttons[i]
		b.text="%d  %s" % [i+1,str(inventory.amount(key)) if key!="" else "·"]
		b.icon=Catalog.icon(key) if key!="" else null
		b.tooltip_text=Catalog.label(key) if key!="" else "Atribua na mochila"
		b.modulate=Color("#f3d397") if key!="" and equipment.hand==key else Color.WHITE
		b.disabled=key=="" or inventory.amount(key)<=0

func show_inventory(title: String,inventory: RefCounted,other: RefCounted,equipment: RefCounted) -> void:
	var side: String="bag"
	var index: int=-1
	if is_instance_valid(inventory_view) and selected_panel in ["inventory","storage"]:
		side=inventory_view.selected_side
		index=inventory_view.selected_index
	if other==null and side=="storage":
		side="bag"
		index=-1
	selected_panel="inventory" if other==null else "storage"
	heading.text=title
	clear_list()
	view_token+=1
	inventory_view=InventoryPanel.new()
	list.add_child(inventory_view)
	inventory_view.command.connect(func(action: String,args: Dictionary) -> void: inventory_command.emit(action,args))
	inventory_view.setup(inventory,other,equipment,view_token,side,index)
	if other==null:
		action_button("Fabricação manual 2 × 2",func()->void:open_handcraft(inventory,equipment))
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


func open_foundry(forge:RefCounted,inventory:RefCounted,mode:String)->void:
	selected_panel=mode
	heading.text="Fornalha de recuperação" if mode=="foundry" else "Recicladora · molde de ferro"
	clear_list()
	industry_line("Ferro fundido disponível %d / %d"%[forge.liquid,forge.CAPACITY])
	if mode=="foundry":
		industry_line("Sucata de ferro na mochila: %d  ·  Madeira combustível: %d"%[inventory.amount("scrap_iron"),inventory.amount("wood")])
		if forge.charge>0:
			industry_line("Fundindo %d unidades · %.1f s restantes. Volte ao jogo para avançar o processo."%[forge.charge,forge.remaining])
		else:
			for i in range(1,mini(4,mini(forge.CAPACITY-forge.liquid,inventory.amount("scrap_iron")))+1):
				var start:=action_button("Fundir %d sucata + 1 madeira"%i,func()->void:foundry_requested.emit("start",i))
				start.disabled=inventory.amount("wood")<1
	else:
		for i in range(1,forge.liquid+1):
			var mold:=action_button("Moldar %d barra(s)"%i,func()->void:foundry_requested.emit("mold",i))
			mold.disabled=not inventory.can_change({"iron_bar":i})
	panel.show()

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
	action_button("Voltar à mochila",func()->void:open_inventory(inventory,equipment))
	make_craft_grid(inventory,2)
	panel.show()

func open_workbench(inventory:RefCounted)->void:
	selected_panel="workbench"
	heading.text="Bancada de recuperação"
	clear_list()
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
	industry_line("Entrada %d/%d · Saída %d/%d" % [Machine.total(row.input),Machine.CAPACITY,Machine.total(row.output),Machine.CAPACITY])
	var ids:=Recipes.for_kind(row.kind)
	var options:=OptionButton.new()
	for id in ids:
		options.add_item(Recipes.RECIPES[id].title)
	options.select(ids.find(row.selected))
	options.disabled=not Machine.idle(row)
	options.item_selected.connect(func(i:int)->void:industry_action.emit("select",{"recipe":ids[i]}))
	list.add_child(options)
	var recipe:Dictionary=Recipes.RECIPES[row.selected]
	industry_line("%s → %s · %.0fs" % [Recipes.describe(recipe["in"]),Recipes.describe(recipe.out),recipe.time])
	if Machine.idle(row):
		var start:=action_button("Iniciar lote",func()->void:industry_action.emit("start",{}))
		start.disabled=not Machine.can_start(row)
	else:
		industry_line("Processando: %d%% · %.1fs restantes (tempo de jogo)" % [roundi(Machine.progress(row,elapsed)*100),maxf(0.0,float(row.finish)-elapsed)])
		action_button("Cancelar e devolver matéria-prima",func()->void:industry_action.emit("cancel",{}))
	industry_line("Automação · "+("contínua" if auto<0 else "%d lotes restantes" % auto if auto>0 else "desligada"))
	industry_line(power_status+" · 2 energia/lote automático")
	action_button("Repetir continuamente",func()->void:industry_action.emit("repeat",{"count":-1}))
	action_button("Produzir 5 lotes",func()->void:industry_action.emit("repeat",{"count":5}))
	action_button("Desligar repetição",func()->void:industry_action.emit("repeat",{"count":0}))
	industry_line("Depositar da mochila")
	for item in inv.contents:
		if not Recipes.accepts(row.kind,item) or Catalog.max_condition(item)>0:
			continue
		var n:=mini(inv.amount(item),Machine.CAPACITY-Machine.total(row.input))
		if n<=0:
			continue
		action_button("+1 "+Recipes.label(item),func()->void:industry_action.emit("deposit",{"item":item,"qty":1}))
		if n>1:
			action_button("+%d %s" % [n,Recipes.label(item)],func()->void:industry_action.emit("deposit",{"item":item,"qty":n}))
	for buffer in ["input","output"]:
		industry_line("Entrada armazenada" if buffer=="input" else "Produtos prontos")
		if row[buffer].is_empty():
			industry_line("Vazio")
		for item in row[buffer]:
			var qty:int=int(row[buffer][item])
			industry_line("%s ×%d" % [Recipes.label(item),qty])
			if Catalog.has(item):
				action_button("Retirar 1",func()->void:industry_action.emit("withdraw",{"buffer":buffer,"item":item,"qty":1}))
				if qty>1:
					action_button("Retirar %d" % qty,func()->void:industry_action.emit("withdraw",{"buffer":buffer,"item":item,"qty":qty}))
			if buffer=="output":
				var found:=false
				for dest in links:
					var link:Dictionary=links[dest]
					if not Recipes.accepts(link.kind,item):
						continue
					found=true
					var n:=mini(qty,int(link.free))
					var button:=action_button("Enviar %d → %s" % [n,link.title],func()->void:industry_action.emit("transfer",{"dest":dest,"item":item,"qty":n}))
					button.disabled=n<=0
				if not found and Recipes.THERMAL.has(item):
					industry_line("Aproxime uma recicladora (até 12 m) para transferir.")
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

func render_vehicle(car:Node3D)->void:
	driving=is_instance_valid(car)
	if driving:
		dashboard.update_car(car)

func vehicle_button(row:Dictionary,cargo:RefCounted,bag:RefCounted,action:String,key:String,title:String)->void:
	var button:=action_button(title,func()->void:vehicle_action.emit(action,key))
	button.disabled=not VehicleData.service(row,cargo,bag,action,key,false)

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
		strip.disabled=VehicleData.strip_reward(row,key)==""

func open_vehicle_component(row:Dictionary,cargo:RefCounted,bag:RefCounted,key:String)->void:
	if row.components.chassis<=0.0 or not VehicleData.Mechanics.COMPONENT_KEYS.has(key):
		open_vehicle(row,cargo,bag,0)
		return
	vehicle_focus=key
	selected_panel="vehicle"
	heading.text=VehicleData.component_name(key)
	clear_list()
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
				remove.disabled=not present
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
		strip.disabled=item==""
	vehicle_label("Componentes internos sobreviventes · recuperação opcional")
	for key in ["engine","battery","tank","radiator"]:
		var condition:float=row.components[key]
		if condition<=0.0: continue
		var title:String="Recuperar %s · %.2f%%"%[VehicleData.component_name(key),condition]
		vehicle_button(row,cargo,bag,"recover_part",key,title)
	add_vehicle_scrap_button(row,cargo,bag)
	panel.show()

func add_vehicle_scrap_button(row:Dictionary,cargo:RefCounted,bag:RefCounted)->void:
	var dismantle:=action_button("Desmontar definitivamente…",func()->void:
		var confirm:=ConfirmationDialog.new()
		confirm.dialog_text="Desmontar o veículo em sucata? Esta ação não poderá ser desfeita."
		confirm.confirmed.connect(func()->void:
			vehicle_action.emit("scrap","")
			confirm.queue_free())
		confirm.canceled.connect(confirm.queue_free)
		add_child(confirm)
		confirm.popup_centered())
	dismantle.disabled=not VehicleData.service(row,cargo,bag,"scrap","",false)
