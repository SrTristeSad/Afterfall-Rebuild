extends CanvasLayer
## Controles digitais temporários para Android; gestos de câmera são do jogador.
var player: CharacterBody3D
var hud: CanvasLayer
var root: Control
var pressed: Dictionary = {}
var controls: Array[Button] = []
var jump_button:Button
var use_button:Button

func setup(p: CharacterBody3D, h: CanvasLayer) -> void:
	player = p
	hud = h
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	for item in [["▲", "move_forward", 88, -222], ["◀", "move_left", 20, -154], ["▼", "move_back", 88, -154], ["▶", "move_right", 156, -154]]:
		var b := button(str(item[0]), Vector2(float(item[2]), float(item[3])), false)
		var action := str(item[1])
		b.button_down.connect(func() -> void: Input.action_press(action))
		b.button_up.connect(func() -> void: Input.action_release(action))
	var interact := button("Usar", Vector2(-118,-168), true)
	use_button=interact
	interact.pressed.connect(func() -> void: hud.interact_requested.emit())
	var jump := button("Pular", Vector2(-205,-96), true)
	jump_button=jump
	jump.button_down.connect(func() -> void: Input.action_press("jump"))
	jump.button_up.connect(func() -> void: Input.action_release("jump"))
	button("Mochila", Vector2(-118,-96), true).pressed.connect(func() -> void: hud.inventory_requested.emit())
	button("Câmera", Vector2(-205,-168), true).pressed.connect(func() -> void: hud.camera_requested.emit())
	var crouch:=button("Baixar", Vector2(-292,-96), true)
	crouch.button_down.connect(func() -> void: Input.action_press("crouch"))
	crouch.button_up.connect(func() -> void: Input.action_release("crouch"))
	var sprint:=button("Correr", Vector2(-292,-168), true)
	sprint.button_down.connect(func() -> void: Input.action_press("sprint"))
	sprint.button_up.connect(func() -> void: Input.action_release("sprint"))
	button("Construir", Vector2(-380,-96),true).pressed.connect(func()->void:hud.build_menu_requested.emit())
	button("Girar",Vector2(-380,-168),true).pressed.connect(func()->void:hud.build_rotate_requested.emit())
	button("Gerir",Vector2(-380,-240),true).pressed.connect(func()->void:hud.build_manage_requested.emit())
	button("Mapa", Vector2(-205,-240), true).pressed.connect(func() -> void: hud.map_requested.emit())
	button("Pausa", Vector2(-118,-240), true).pressed.connect(func() -> void: hud.close_requested.emit())

func button(title: String, at: Vector2, right: bool) -> Button:
	var b := Button.new()
	b.text = title
	b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT if right else Control.PRESET_BOTTOM_LEFT)
	b.offset_left = at.x
	b.offset_top = at.y
	b.offset_right = at.x+66
	b.offset_bottom = at.y+65
	b.modulate.a = 0.78
	root.add_child(b)
	controls.append(b)
	return b

func _process(_dt: float) -> void:
	if root:
		root.visible = player.active
		jump_button.text="Frear" if player.driving else "Pular"
		use_button.text="Sair" if player.driving else "Usar"
