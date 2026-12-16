extends Node3D
signal menu_requested
const Stream = preload("res://systems/world/world_stream.gd")
const Layout = preload("res://systems/world/world_layout.gd")
const Player = preload("res://actors/player/player.gd")
const Inventory = preload("res://systems/inventory/inventory.gd")
const Needs = preload("res://systems/survival/needs.gd")
const Foundry = preload("res://systems/recycling/foundry.gd")
const Save = preload("res://core/persistence/save_store.gd")
const HUD = preload("res://interfaces/hud.gd")
const Touch = preload("res://interfaces/touch_controls.gd")
const Catalog = preload("res://data/item_catalog.gd")

var region: Node3D
var stream: Node3D
var player: CharacterBody3D
var hud: CanvasLayer
var inventory := Inventory.new()
var needs := Needs.new()
var foundry := Foundry.new()
var seed_value: int
var elapsed: float = 0.0
var autosave: float = 0.0
var light_timer: float = 0.0
var current_target: Node3D
var closed: bool = false

func setup(world_seed: int, snapshot: Dictionary) -> void:
	seed_value = world_seed
	if not snapshot.is_empty():
		snapshot = Save.upgrade(snapshot)
		inventory.restore(snapshot.inventory)
		needs.restore(snapshot.needs)
		foundry.restore(snapshot.foundry)
		elapsed = float(snapshot.elapsed)
	var spawn := Vector3(0,0.15,9)
	if not snapshot.is_empty():
		var p: Array = snapshot.position
		spawn=Vector3(float(p[0]),float(p[1]),float(p[2]))
	stream=Stream.new()
	stream.name="WorldStream"
	add_child(stream)
	stream.setup(seed_value,snapshot.get("regions",{}),spawn)
	region=stream.active_region()
	player=Player.new()
	add_child(player)
	player.terrain=stream.profile
	player.position=stream.ground_at(0,9)+Vector3.UP*0.15 if snapshot.is_empty() else spawn
	player.rotation.y=0
	hud = HUD.new()
	add_child(hud)
	hud.close_requested.connect(toggle_pause)
	hud.selected_consumption.connect(consume)
	hud.save_requested.connect(save_world)
	hud.menu_requested.connect(return_to_menu)
	hud.interact_requested.connect(interact)
	hud.camera_requested.connect(player.toggle_camera)
	hud.inventory_requested.connect(toggle_inventory)
	if DisplayServer.is_touchscreen_available() or OS.has_feature("mobile"):
		var touch := Touch.new()
		add_child(touch)
		touch.setup(player,hud)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not DisplayServer.is_touchscreen_available() else Input.MOUSE_MODE_VISIBLE
	hud.notice("Explore a casa à sua frente. Recupere comida, água e sucata." if snapshot.is_empty() else "Mundo restaurado. " + stream.location())
	stream.update_light(elapsed)
	if needs.hp <= 0:
		player.active = false
		hud.open_pause(true)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if closed or player == null or not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("pause"):
		toggle_pause()
	elif event.is_action_pressed("inventory"):
		toggle_inventory()
	elif player.active and event.is_action_pressed("interact"):
		interact()
	elif player.active and event.is_action_pressed("camera"):
		player.toggle_camera()

func _physics_process(dt: float) -> void:
	if closed or hud == null:
		return
	if player.active:
		stream.set_focus(player.position)
		region=stream.active_region()
		elapsed += dt
		needs.advance(dt,player.is_exerting)
		foundry.step(dt)
		light_timer += dt
		autosave += dt
		if light_timer >= 1.0:
			stream.update_light(elapsed)
			light_timer = 0
		if autosave >= 60:
			save_world(false)
			autosave = 0
		if player.position.y < -9:
			var p: Vector3=player.position
			player.position=stream.ground_at(p.x,p.z)+Vector3.UP*0.4
			player.velocity = Vector3.ZERO
		if needs.hp <= 0:
			player.active = false
			hud.open_pause(true)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			save_world(false)
		current_target = player.target()
	else:
		current_target = null
	hud.render(needs, elapsed, player.rotation.y, target_label(),stream.location())

func target_label() -> String:
	if not is_instance_valid(current_target):
		return ""
	var title := str(current_target.get_meta("title"))
	match str(current_target.get_meta("action")):
		"furnace":
			title += " • %s" % ("%0.1fs restantes" % foundry.remaining if foundry.charge > 0 else "%d fundido | 1 madeira por lote" % foundry.liquid)
		"bench":
			title += " • 2 barras + 1 madeira → machado"
		"recycler":
			title += " • %d ferro fundido | 1 barra por molde" % foundry.liquid
	return "F  ·  " + title

func interact() -> void:
	if not player.active or not is_instance_valid(current_target) or not current_target.has_meta("target_id"):
		return
	var id := str(current_target.get_meta("target_id"))
	var action := str(current_target.get_meta("action"))
	var owner: Node3D=stream.region_for_target(current_target)
	if owner == null:
		return
	match action:
		"pickup", "salvage", "harvest_tree":
			if owner.collected.has(id):
				return
			if action == "harvest_tree" and inventory.amount("axe") <= 0:
				hud.notice("É necessário fabricar um machado na bancada.")
				return
			var delta: Dictionary = current_target.get_meta("payload")
			if inventory.change(delta):
				var parts: Array[String] = []
				for key in delta:
					parts.append("%s ×%d" % [Catalog.label(key), delta[key]])
				owner.mark_collected(id)
				current_target = null
				hud.notice("Recuperado: " + ", ".join(parts))
			else:
				hud.notice("Mochila cheia. O recurso permanece no mundo.")
		"door":
			owner.toggle_door()
		"rest":
			hud.notice("Descanso concluído." if needs.rest() else "Não é necessário descansar ou faltam suprimentos.")
		"furnace":
			hud.notice("Fundição iniciada. Aguarde o processamento." if foundry.start(inventory) else "Necessário: sucata de ferro, 1 madeira e capacidade livre.")
		"recycler":
			hud.notice("Barra de ferro moldada." if foundry.mold(inventory) else "Sem ferro fundido ou espaço na mochila.")
		"bench":
			if inventory.change({"iron_bar":-2,"wood":-1,"axe":1}):
				hud.notice("Machado fabricado. Use-o em árvores para conseguir madeira.")
			else:
				hud.notice("Necessário: duas barras de ferro, uma madeira e espaço na mochila.")

func consume(id: String) -> void:
	if needs.consume(inventory,id):
		hud.open_inventory(inventory)
		hud.notice("Consumido: " + Catalog.label(id))

func set_active(value: bool) -> void:
	player.active = value
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if value and not DisplayServer.is_touchscreen_available() else Input.MOUSE_MODE_VISIBLE
	for action in ["move_left","move_right","move_forward","move_back","jump","sprint"]:
		Input.action_release(action)

func toggle_inventory() -> void:
	if needs.hp <= 0:
		return
	if hud.selected_panel == "inventory":
		hud.close()
		set_active(true)
	elif hud.selected_panel.is_empty():
		hud.open_inventory(inventory)
		set_active(false)

func toggle_pause() -> void:
	if needs.hp <= 0:
		return
	if not hud.selected_panel.is_empty():
		hud.close()
		set_active(true)
	else:
		hud.open_pause()
		set_active(false)

func snapshot() -> Dictionary:
	var p: Vector3 = player.position
	return {"format": Save.FORMAT,"seed": seed_value,"position":[p.x,p.y,p.z], "elapsed":elapsed, "inventory":inventory.contents.duplicate(), "needs":needs.snapshot(),"regions":stream.snapshot_regions(),"foundry":foundry.snapshot()}

func save_world(announce: bool = true) -> bool:
	var ok := Save.write(seed_value,snapshot())
	if announce:
		hud.notice("Mundo salvo." if ok else "Falha ao salvar. Verifique o armazenamento.")
	return ok

func return_to_menu() -> void:
	if save_world(false):
		closed = true
		menu_requested.emit()
	else:
		hud.notice("Falha ao salvar. A partida continua aberta.")
