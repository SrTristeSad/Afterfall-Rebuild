extends CanvasLayer
signal selected_consumption(id: String)
signal close_requested
signal save_requested
signal menu_requested
signal interact_requested
signal camera_requested
signal inventory_requested
const Catalog = preload("res://data/item_catalog.gd")
const Clock = preload("res://systems/environment/day_cycle.gd")
var root: Control
var status: Label
var prompt: Label
var feedback: Label
var reticle: Label
var panel: PanelContainer
var heading: Label
var list: VBoxContainer
var bars: Dictionary = {}
var selected_panel: String = ""
var notice_timer: float = 0.0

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
	feedback.offset_top = -122
	feedback.offset_bottom = -80
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.add_theme_constant_override("outline_size", 6)
	feedback.modulate = Color("#e5d5b0")
	root.add_child(feedback)
	var controls := Label.new()
	controls.text = "WASD  Mover     F  Interagir     TAB  Mochila     V  Câmera     ESC  Pausa"
	controls.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	controls.offset_left = -420
	controls.offset_right = 420
	controls.offset_top = -42
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.add_theme_font_size_override("font_size", 16)
	controls.add_theme_constant_override("outline_size", 4)
	root.add_child(controls)
	panel = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -310
	panel.offset_right = 310
	panel.offset_top = -235
	panel.offset_bottom = 235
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
	var back := Button.new()
	back.text = "Voltar ao jogo"
	back.pressed.connect(func() -> void: close_requested.emit())
	body.add_child(back)
	panel.hide()

func render(needs: RefCounted, elapsed: float, yaw: float, target_label: String, location: String = "") -> void:
	bars.VIDA.value = needs.hp
	bars.FOME.value = needs.food
	bars.SEDE.value = needs.water
	bars.ENERGIA.value = needs.energy
	var directions := ["N", "NE", "L", "SE", "S", "SO", "O", "NO"]
	var index := posmod(roundi(-rad_to_deg(yaw) / 45.0), 8)
	status.text = "%s   |   %s%s" % [directions[index], Clock.clock_text(elapsed), "\n"+location if not location.is_empty() else ""]
	prompt.text = target_label
	prompt.visible = selected_panel.is_empty()
	reticle.visible = selected_panel.is_empty()

func _process(dt: float) -> void:
	notice_timer = maxf(0, notice_timer-dt)
	feedback.visible = notice_timer > 0

func notice(message: String) -> void:
	feedback.text = message
	notice_timer = 4.5

func clear_list() -> void:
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

func open_inventory(inventory: RefCounted) -> void:
	selected_panel = "inventory"
	heading.text = "Mochila  ·  %d/%d espaços" % [inventory.slots_used(), inventory.capacity]
	clear_list()
	if inventory.contents.is_empty():
		var empty := Label.new()
		empty.text = "Nenhum item. Explore a casa e os arredores."
		list.add_child(empty)
	for id in inventory.contents:
		var key := str(id)
		var definition := Catalog.definition(key)
		var name_label := Label.new()
		name_label.text = "%s  ×%d  ·  %s" % [definition.name, inventory.amount(key), definition.category]
		list.add_child(name_label)
		var detail := Label.new()
		detail.text = str(definition.use)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail.modulate = Color("#b8c3b5")
		list.add_child(detail)
		if Catalog.edible(key):
			action_button("Consumir " + Catalog.label(key), func() -> void: selected_consumption.emit(key))
		panel.show()
	panel.show()

func open_pause(dead: bool = false) -> void:
	selected_panel = "death" if dead else "pause"
	heading.text = "Você não sobreviveu" if dead else "Partida pausada"
	clear_list()
	if not dead:
		action_button("Salvar partida", func() -> void: save_requested.emit())
	action_button("Voltar ao menu", func() -> void: menu_requested.emit())
	panel.show()
	panel.get_child(0).get_child(3).visible = not dead

func close() -> void:
	selected_panel = ""
	panel.hide()
	panel.get_child(0).get_child(3).show()
