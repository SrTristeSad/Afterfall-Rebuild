extends CanvasLayer
## Cada dedo possui uma ação independente; arraste livre à direita controla a câmera.
var player: CharacterBody3D
var hud: CanvasLayer
var root: Control
var fingers: Dictionary = {}
var holds: Dictionary = {}
var controls: Array[Button] = []
var bindings: Dictionary = {}
var jump_button:Button
var use_button:Button
var enabled:bool=false
var previous_emulation:bool=true

func setup(p: CharacterBody3D, h: CanvasLayer) -> void:
	player = p
	hud = h
	layer=2
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	for item in [["▲", "move_forward", 88, -222], ["◀", "move_left", 20, -154], ["▼", "move_back", 88, -154], ["▶", "move_right", 156, -154]]:
		bindings[button(str(item[0]),Vector2(float(item[2]),float(item[3])),false)]=str(item[1])
	use_button=button("Usar",Vector2(-118,-168),true)
	bindings[use_button]=func()->void:hud.interact_requested.emit()
	jump_button=button("Pular",Vector2(-205,-96),true)
	bindings[jump_button]="jump"
	bindings[button("Mochila",Vector2(-118,-96),true)]=func()->void:hud.inventory_requested.emit()
	bindings[button("Câmera",Vector2(-205,-168),true)]=func()->void:hud.camera_requested.emit()
	bindings[button("Baixar",Vector2(-292,-96),true)]="crouch"
	bindings[button("Correr",Vector2(-292,-168),true)]="sprint"
	bindings[button("Construir",Vector2(-380,-96),true)]=func()->void:hud.build_menu_requested.emit()
	bindings[button("Girar",Vector2(-380,-168),true)]=func()->void:hud.build_rotate_requested.emit()
	bindings[button("Gerir",Vector2(-380,-240),true)]=func()->void:hud.build_manage_requested.emit()
	bindings[button("Atacar",Vector2(-292,-240),true)]=func()->void:hud.attack_requested.emit()
	bindings[button("Mapa",Vector2(-205,-240),true)]=func()->void:hud.map_requested.emit()
	bindings[button("Pausa",Vector2(-118,-240),true)]=func()->void:hud.close_requested.emit()
	set_enabled(player.active)

func button(title: String, at: Vector2, right: bool) -> Button:
	var b := Button.new()
	b.text = title
	b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT if right else Control.PRESET_BOTTOM_LEFT)
	b.offset_left = at.x
	b.offset_top = at.y
	b.offset_right = at.x+66
	b.offset_bottom = at.y+65
	b.modulate.a = 0.78
	b.mouse_filter=Control.MOUSE_FILTER_IGNORE
	b.focus_mode=Control.FOCUS_NONE
	root.add_child(b)
	controls.append(b)
	return b

func set_enabled(value:bool)->void:
	if enabled==value:
		return
	enabled=value
	if enabled:
		previous_emulation=Input.emulate_mouse_from_touch
		Input.emulate_mouse_from_touch=false
	else:
		release_all()
		Input.emulate_mouse_from_touch=previous_emulation
	if is_instance_valid(root):
		root.visible=enabled

func press_finger(index:int,at:Vector2)->void:
	release_finger(index)
	for b in controls:
		if b.is_visible_in_tree() and b.get_global_rect().has_point(at):
			var binding:Variant=bindings[b]
			if binding is String:
				fingers[index]=binding
				holds[binding]=int(holds.get(binding,0))+1
				Input.action_press(binding)
			else:
				fingers[index]="tap"
				binding.call()
			return
	for i in range(hud.quick_buttons.size()):
		var b:Button=hud.quick_buttons[i]
		if b.is_visible_in_tree() and b.get_global_rect().has_point(at):
			fingers[index]="tap"
			hud.quick_requested.emit(i)
			return
	fingers[index]="look" if at.x>get_viewport().get_visible_rect().size.x*0.48 else "ignored"

func release_finger(index:int)->void:
	if not fingers.has(index):
		return
	var action:String=fingers[index]
	fingers.erase(index)
	if holds.has(action):
		holds[action]-=1
		if holds[action]<=0:
			holds.erase(action)
			Input.action_release(action)

func release_all()->void:
	for action in holds:
		Input.action_release(action)
	holds.clear()
	fingers.clear()

func _input(event:InputEvent)->void:
	if not enabled or not is_instance_valid(player) or not player.active:
		return
	if event is InputEventScreenTouch:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.canceled:
			press_finger(event.index,event.position)
		else:
			release_finger(event.index)
	elif event is InputEventScreenDrag:
		get_viewport().set_input_as_handled()
		if fingers.get(event.index,"")=="look":
			player.look(event.relative*1.6)

func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
		release_all()

func _exit_tree()->void:
	set_enabled(false)

func _process(_dt: float) -> void:
	if is_instance_valid(player):
		set_enabled(player.active)
		jump_button.text="Frear" if player.driving else "Pular"
		use_button.text="Sair" if player.driving else "Usar"
