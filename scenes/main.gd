extends Node
const Game = preload("res://scenes/game_world.gd")
const Save = preload("res://core/persistence/save_store.gd")
const Prefs = preload("res://core/settings/preferences.gd")
const UI=preload("res://interfaces/ui_identity.gd")
const Settings = preload("res://interfaces/settings_panel.gd")
var menu: Control
var settings_page: PanelContainer
var seed_input: LineEdit
var message: Label
var worlds: OptionButton
var game: Node3D

func _ready() -> void:
	setup_input()
	Prefs.read()
	show_menu()

func setup_input() -> void:
	var keys := {"move_forward":KEY_W, "move_back":KEY_S, "move_left":KEY_A,"move_right":KEY_D,"sprint":KEY_SHIFT,"jump":KEY_SPACE,"crouch":KEY_CTRL,"build_menu":KEY_B,"build_rotate":KEY_R,"build_manage":KEY_H,"interact":KEY_F,"attack":KEY_G,"camera":KEY_V,"inventory":KEY_TAB,"map":KEY_M,"pause":KEY_ESCAPE,"quick_1":KEY_1,"quick_2":KEY_2,"quick_3":KEY_3,"quick_4":KEY_4,"quick_5":KEY_5,"quick_6":KEY_6,"quick_7":KEY_7,"quick_8":KEY_8,"switch_hand":KEY_Q}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var key := InputEventKey.new()
		key.physical_keycode = keys[action]
		if not InputMap.action_has_event(action,key):
			InputMap.action_add_event(action,key)
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	if not InputMap.action_has_event("attack",click):
		InputMap.action_add_event("attack",click)
	var use_click:=InputEventMouseButton.new()
	use_click.button_index=MOUSE_BUTTON_RIGHT
	if not InputMap.action_has_event("interact",use_click):
		InputMap.action_add_event("interact",use_click)


func show_menu() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu = Control.new()
	UI.apply(menu)
	add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("#17241e")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.add_child(background)
	var side := ColorRect.new()
	side.color = Color("#23352b")
	side.anchor_right = 0.38
	side.anchor_bottom = 1.0
	menu.add_child(side)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	margin.offset_left = -320
	margin.offset_right = 320
	margin.offset_top = -280
	margin.offset_bottom = 280
	menu.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 13)
	margin.add_child(box)
	var title := Label.new()
	title.text = "AFTERFALL"
	title.add_theme_font_size_override("font_size", 70)
	title.add_theme_color_override("font_color", Color("#e8e0ce"))
	box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "R E B U I L D     /     "+str(ProjectSettings.get_setting("application/config/version"))
	subtitle.add_theme_font_size_override("font_size", 22)
	subtitle.modulate = Color("#b1c3a8")
	box.add_child(subtitle)
	box.add_child(HSeparator.new())
	var label := Label.new()
	label.text = "Novo mundo"
	box.add_child(label)
	seed_input = LineEdit.new()
	seed_input.placeholder_text = "Semente numérica (vazio = aleatória)"
	seed_input.max_length = 12
	box.add_child(seed_input)
	var start := Button.new()
	start.text = "Criar mundo"
	start.custom_minimum_size.y = 48
	start.pressed.connect(new_world)
	box.add_child(start)
	var existing := Label.new()
	existing.text = "Mundos existentes"
	box.add_child(existing)
	worlds = OptionButton.new()
	for seed_value in Save.list_worlds():
		worlds.add_item("Mundo %d" % seed_value)
		worlds.set_item_metadata(worlds.item_count-1, seed_value)
	box.add_child(worlds)
	var resume := Button.new()
	resume.text = "Continuar"
	resume.disabled = worlds.item_count == 0
	resume.custom_minimum_size.y = 48
	resume.pressed.connect(continue_world)
	box.add_child(resume)
	message = Label.new()
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.modulate = Color("#e3bf95")
	box.add_child(message)
	var settings := Button.new()
	settings.text = "Configurações"
	settings.custom_minimum_size.y = 40
	settings.pressed.connect(show_settings)
	box.add_child(settings)
	var quit := Button.new()
	quit.text = "Sair"
	quit.pressed.connect(func() -> void: get_tree().quit())
	box.add_child(quit)

func show_settings() -> void:
	if is_instance_valid(settings_page):
		return
	menu.hide()
	settings_page=PanelContainer.new()
	add_child(settings_page)
	settings_page.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	settings_page.offset_left=-320
	settings_page.offset_right=320
	settings_page.offset_top=-315
	settings_page.offset_bottom=315
	var box:=VBoxContainer.new()
	settings_page.add_child(box)
	var title:=Label.new()
	title.text="Configurações gráficas e câmera"
	box.add_child(title)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var settings:=Settings.new()
	settings.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(settings)
	settings.setup()
	var back:=Button.new()
	back.text="Voltar"
	box.add_child(back)
	back.pressed.connect(func()->void:
		settings_page.queue_free()
		settings_page=null
		menu.show())

func new_world() -> void:
	var raw := seed_input.text.strip_edges()
	if not raw.is_empty() and not raw.is_valid_int():
		message.text = "Informe uma semente numérica."
		return
	var seed_value := randi_range(1,2147483647) if raw.is_empty() else raw.to_int()
	if FileAccess.file_exists(Save.path_for(seed_value)) or FileAccess.file_exists(Save.path_for(seed_value)+".bak"):
		message.text = "Essa semente já tem um mundo salvo. Escolha outra ou continue a partida."
		return
	enter_world(seed_value,{})

func continue_world() -> void:
	if worlds.selected < 0:
		return
	var seed_value := int(worlds.get_item_metadata(worlds.selected))
	var data := Save.read(seed_value)
	if data.is_empty():
		message.text = "Não foi possível recuperar o mundo."
		return
	enter_world(seed_value,data)

func enter_world(seed_value: int, data: Dictionary) -> void:
	menu.queue_free()
	menu = null
	game = Game.new()
	add_child(game)
	game.menu_requested.connect(leave_world)
	game.setup(seed_value,data)

func leave_world() -> void:
	game.audio.shutdown()
	game.queue_free()
	game = null
	show_menu()

func _notification(what: int) -> void:
	if not is_instance_valid(game):
		return
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		game.save_world(false)
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		game.suspend_for_background()
