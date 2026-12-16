extends Node3D
signal menu_requested
const Stream = preload("res://systems/world/world_stream.gd")
const Layout = preload("res://systems/world/world_layout.gd")
const Player = preload("res://actors/player/player.gd")
const Equipment=preload("res://systems/inventory/equipment.gd")
const Inventory = preload("res://systems/inventory/inventory.gd")
const Needs = preload("res://systems/survival/needs.gd")
const Foundry = preload("res://systems/recycling/foundry.gd")
const Save = preload("res://core/persistence/save_store.gd")
const HUD = preload("res://interfaces/hud.gd")
const Touch = preload("res://interfaces/touch_controls.gd")
const Storage = preload("res://systems/inventory/regional_storage.gd")
const Workbench=preload("res://systems/crafting/workbench.gd")
const Catalog = preload("res://data/item_catalog.gd")
const Kitchen=preload("res://systems/food/kitchen.gd")
const Terrain=preload("res://systems/world/terrain.gd")
const WorldAudio=preload("res://systems/audio/world_audio.gd")

var region: Node3D
var stream: Node3D
var player: CharacterBody3D
var hud: CanvasLayer
var inventory := Inventory.new()
var equipment := Equipment.new()
var needs := Needs.new()
var foundry := Foundry.new()
var kitchen:=Kitchen.new()
var seed_value: int
var elapsed: float = 0.0
var autosave: float = 0.0
var light_timer: float = 0.0
var current_target: Node3D
var storage_owner: Node3D
var storage_id: String = ""
var closed: bool = false
var attack_cooldown:float=0.0
var covered:bool=false
var shelter_timer:float=0.0
var audio:Node
var noise_timer:float=0.0

func setup(world_seed: int, snapshot: Dictionary) -> void:
	seed_value = world_seed
	if not snapshot.is_empty():
		snapshot = Save.upgrade(snapshot)
		inventory.capacity=Equipment.expected_capacity(snapshot.equipment)
		inventory.restore_slots(snapshot.inventory_slots)
		equipment.restore(snapshot.equipment,inventory)
		needs.restore(snapshot.needs)
		foundry.restore(snapshot.foundry)
		kitchen.restore(snapshot.kitchen)
		elapsed = float(snapshot.elapsed)
	var spawn := Vector3(0,0.15,9)
	if not snapshot.is_empty():
		var p: Array = snapshot.position
		spawn=Vector3(float(p[0]),float(p[1]),float(p[2]))
	stream=Stream.new()
	stream.name="WorldStream"
	add_child(stream)
	stream.setup(seed_value,snapshot.get("regions",{}),spawn,snapshot.get("visited",{}))
	region=stream.active_region()
	player=Player.new()
	add_child(player)
	player.terrain=stream.profile
	player.position=stream.ground_at(0,9)+Vector3.UP*0.15 if snapshot.is_empty() else spawn
	player.rotation.y=0
	audio=WorldAudio.new()
	add_child(audio)
	hud = HUD.new()
	add_child(hud)
	hud.close_requested.connect(toggle_pause)
	hud.audio_changed.connect(audio.set_level)
	hud.selected_consumption.connect(consume)
	hud.treatment_requested.connect(treat)
	hud.transfer_requested.connect(transfer_storage)
	hud.inventory_command.connect(inventory_command)
	hud.workbench_requested.connect(workbench_command)
	hud.quick_requested.connect(use_quick)
	hud.drop_requested.connect(drop_item)
	hud.map_requested.connect(toggle_map)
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
	sync_equipment()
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
	elif event.is_action_pressed("map"):
		toggle_map()
	elif player.active and event.is_action_pressed("interact"):
		interact()
	elif player.active and event.is_action_pressed("attack"):
		attack_target()
	elif player.active and event.is_action_pressed("camera"):
		player.toggle_camera()
	elif player.active:
		for i in range(4):
			if event.is_action_pressed("quick_%d" % (i+1)):
				use_quick(i)
				break

func _physics_process(dt: float) -> void:
	if closed or hud == null:
		return
	if player.active:
		stream.set_focus(player.position)
		region=stream.active_region()
		elapsed += dt
		shelter_timer-=dt
		if shelter_timer<=0.0:
			covered=stream.sheltered_at(player.position)
			shelter_timer=0.25
		var conditions:Dictionary=stream.weather.duplicate()
		conditions["sheltered"]=covered
		conditions["swimming"]=player.swimming
		conditions["underwater"]=player.underwater
		conditions["insulation"]=0.22 if equipment.torso=="vest" else 0.0
		needs.advance(dt,player.is_exerting,conditions)
		player.stamina_factor=needs.stamina_factor()
		stream.step_rain(player.camera.global_position,dt,player.underwater)
		attack_cooldown=maxf(0,attack_cooldown-dt)
		noise_timer=maxf(0,noise_timer-dt)
		if is_instance_valid(region.threat):
			var before_mode:String=region.threat.mode
			var visibility:float=clampf(1.0-float(stream.weather.fog)*24.0,0.55,1.0)
			var damage: int=region.threat.step(dt,player,visibility,11.0 if noise_timer>0 else 0.0)
			if region.threat.mode=="chase" and before_mode not in ["chase","attack"]:
				audio.threat_effect("alert",region.threat.global_position)
			if damage>0:
				audio.threat_effect("attack",region.threat.global_position)
				var actual:=needs.receive_contact(damage,inventory,equipment)
				sync_equipment()
				hud.notice("Infectado atingiu você: −%d vida" % actual)
		foundry.step(dt)
		kitchen.step(dt)
		light_timer += dt
		autosave += dt
		if light_timer >= 1.0:
			stream.update_light(elapsed)
			light_timer = 0
		stream.water_view(player.camera.global_position.y<-0.16 and stream.profile.water_depth(player.camera.global_position.x,player.camera.global_position.z)>0.25)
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
	audio.paused=not player.active
	audio.step(dt,player,stream.weather,elapsed,covered)
	hud.render(needs, elapsed, player.rotation.y, target_label(),stream.location(),stream.weather,covered,player.crouching)

func target_label() -> String:
	if not is_instance_valid(current_target):
		if player.active and can_fill_water():
			return "F · Encher garrafa com água bruta" if inventory.amount("empty_bottle")>0 else "Água superficial • precisa de garrafa vazia"
		return ""
	var title := str(current_target.get_meta("title"))
	match str(current_target.get_meta("action")):
		"furnace":
			title += " • %s" % ("%0.1fs restantes" % foundry.remaining if foundry.charge > 0 else "%d fundido | 1 madeira por lote" % foundry.liquid)
		"kitchen":
			title += " • %d água pronta" % kitchen.ready if kitchen.ready>0 else (" • %.0fs" % kitchen.remaining if kitchen.pending>0 else " • tratar até 2 águas + 1 madeira")
		"threat":
			title += " • atacar (F / clique)"
		"bench":
			title += " • fabricar, reparar, desmontar"
		"recycler":
			title += " • %d ferro fundido | 1 barra por molde" % foundry.liquid
	return "F  ·  " + title

func interact() -> void:
	if not player.active:
		return
	if not is_instance_valid(current_target):
		if can_fill_water():
			hud.notice("Garrafa cheia de água bruta." if Kitchen.fill(inventory) else "Precisa de uma garrafa vazia e espaço.")
			sync_equipment()
		return
	if not current_target.has_meta("target_id"):
		return
	var id := str(current_target.get_meta("target_id"))
	var action := str(current_target.get_meta("action"))
	var owner: Node3D=stream.region_for_target(current_target)
	if owner == null:
		return
	match action:
		"threat":
			attack_target()
		"pickup", "salvage", "harvest_tree", "drop_pickup":
			if owner.collected.has(id):
				return
			if action == "harvest_tree" and (inventory.best_usable_slot("axe")<0 or equipment.hand!="axe"):
				hud.notice("Equipe um machado na mão para cortar árvores.")
				return
			var delta: Dictionary = current_target.get_meta("payload")
			var added: bool=inventory.add_record(str(delta.keys()[0]),int(delta.values()[0]),int(current_target.get_meta("condition",-1))) if action=="drop_pickup" else inventory.change(delta)
			if added:
				if action=="harvest_tree":
					inventory.wear(inventory.best_usable_slot("axe"),8)
					audio.effect("impact")
					noise_timer=0.8
				var parts: Array[String] = []
				for key in delta:
					parts.append("%s ×%d" % [Catalog.label(key), delta[key]])
				if action == "drop_pickup":
					owner.remove_drop(id)
				else:
					owner.mark_collected(id)
				current_target = null
				sync_equipment()
				hud.notice("Recuperado: " + ", ".join(parts))
			else:
				hud.notice("Mochila cheia. O recurso permanece no mundo.")
		"storage":
			open_storage(owner,id)
		"door":
			owner.toggle_door()
		"rest":
			if is_instance_valid(region.threat) and region.threat.global_position.distance_to(player.global_position)<14.0:
				hud.notice("Não é seguro descansar com uma ameaça por perto.")
			elif needs.rest():
				# Two in-game hours. Industry advances, time/weather remain deterministic.
				elapsed+=60.0
				var rest_conditions:Dictionary=stream.weather.duplicate()
				rest_conditions.sheltered=stream.sheltered_at(player.position)
				needs.advance(60.0,false,rest_conditions)
				foundry.step(60.0)
				kitchen.step(60.0)
				stream.update_light(elapsed)
				hud.notice("Descansou por duas horas; energia recuperada.")
			else:
				hud.notice("Não é necessário descansar ou faltam suprimentos.")
		"kitchen":
			if kitchen.ready>0:
				hud.notice("Água potável recolhida." if kitchen.collect(inventory) else "Mochila cheia; água permanece na cozinha.")
			elif kitchen.pending>0:
				hud.notice("Tratamento em andamento.")
			else:
				hud.notice("Tratamento iniciado." if kitchen.start(inventory) else "Necessário: água bruta e madeira.")
			sync_equipment()
		"furnace":
			hud.notice("Fundição iniciada. Aguarde o processamento." if foundry.start(inventory) else "Necessário: sucata de ferro, 1 madeira e capacidade livre.")
		"recycler":
			hud.notice("Barra de ferro moldada." if foundry.mold(inventory) else "Sem ferro fundido ou espaço na mochila.")
			sync_equipment()
		"bench":
			hud.open_workbench(inventory)
			set_active(false)

func workbench_command(action: String,id: String,index: int) -> void:
	if hud.selected_panel!="workbench" or needs.hp<=0:
		return
	var ok:=false
	if action=="craft":
		ok=Workbench.craft(inventory,id)
		if ok and id=="axe":
			if equipment.hand.is_empty():
				equipment.equip(inventory,id)
			if equipment.quick[0].is_empty():
				equipment.bind(inventory,id,0)
	elif inventory.slot(index).get("id","")==id:
		ok=Workbench.service(inventory,index,action)
	if ok:
		sync_equipment()
		hud.open_workbench(inventory)
	hud.notice("Concluído: "+Catalog.label(id) if ok else "Materiais insuficientes, item inválido ou falta de espaço.")

func open_storage(owner: Node3D,id: String) -> void:
	if not owner.storage.inventories.has(id):
		return
	storage_owner=owner
	storage_id=id
	refresh_storage()
	set_active(false)

func refresh_storage() -> void:
	var external: RefCounted=storage_owner.storage.inventories[storage_id]
	var title: String=str(storage_owner.targets[storage_id].get_meta("title"))
	hud.open_storage(title,inventory,external,equipment)

func transfer_storage(id: String, qty: int, deposit: bool) -> void:
	if hud.selected_panel!="storage" or not is_instance_valid(storage_owner) or not storage_owner.storage.inventories.has(storage_id):
		return
	var external: RefCounted=storage_owner.storage.inventories[storage_id]
	var source: RefCounted=inventory if deposit else external
	var target: RefCounted=external if deposit else inventory
	if deposit and not equipment.can_remove(inventory,id,qty):
		hud.notice("Desequipe a mochila equipada antes de guardá-la.")
		return
	if source.transfer_to(target,id,qty):
		sync_equipment()
		refresh_storage()
	else:
		hud.notice("Transferência recusada. Confira quantidade e espaço.")

func drop_item(id: String,qty: int,slot_index: int=-1) -> bool:
	if hud.selected_panel!="inventory" or not Catalog.has(id) or qty<=0 or inventory.amount(id)<qty:
		return false
	# Pick a physical surface just ahead. A wall cannot be passed through,
	# and a submerged or occupied placement is refused without losing stock.
	if not equipment.can_remove(inventory,id,qty):
		hud.notice("Desequipe a mochila equipada antes de soltá-la.")
		return false
	var space := get_world_3d().direct_space_state
	var origin: Vector3=player.position+Vector3.UP*1.1
	var forward: Vector3=-player.global_transform.basis.z
	var target:=origin+forward*1.7
	var wall_query:=PhysicsRayQueryParameters3D.create(origin,target,1,[player.get_rid()])
	if not space.intersect_ray(wall_query).is_empty():
		hud.notice("Não há espaço livre à frente para soltar.")
		return false
	var ground_query:=PhysicsRayQueryParameters3D.create(target,target-Vector3.UP*3.0,1,[player.get_rid()])
	var hit:=space.intersect_ray(ground_query)
	if hit.is_empty() or hit.normal.y<0.65 or hit.position.y < -0.12+0.04:
		hud.notice("Escolha uma superfície seca e estável para soltar.")
		return false
	var point: Vector3=hit.position+Vector3.UP*0.025
	var coord:=Layout.coord_for(point.x,point.z)
	var owner: Node3D=stream.regions.get(coord)
	if owner==null or not Layout.inside(coord):
		return false
	var at: Vector3=owner.to_local(point)
	for data in owner.storage.drops.values():
		var p: Array=data.position
		if at.distance_to(Vector3(p[0],p[1],p[2]))<0.55:
			hud.notice("Já existe um objeto aqui. Escolha outro espaço.")
			return false
	# Reserve a persistent record before changing inventory. Roll back the
	# reservation if the second side unexpectedly fails.
	var condition:=-1
	if Catalog.max_condition(id)>0:
		if qty!=1:
			return false
		if slot_index<0:
			for i in range(inventory.capacity):
				if inventory.slot(i).get("id","")==id:
					slot_index=i
					break
		var item:=inventory.slot(slot_index)
		if item.get("id","")!=id:
			return false
		condition=int(item.condition)
	var key: String=owner.storage.add_drop(id,qty,at,condition)
	if key.is_empty():
		hud.notice("Limite de objetos soltos nesta região. Use um recipiente.")
		return false
	if not (inventory.take_slot(slot_index,id,qty) if slot_index>=0 else inventory.change({id:-qty})):
		owner.storage.drops.erase(key)
		return false
	owner.spawn_drop(key)
	sync_equipment()
	hud.open_inventory(inventory,equipment)
	hud.notice("Solto: %s ×%d" % [Catalog.label(id),qty])
	return true

func sync_equipment() -> void:
	equipment.sync(inventory)
	if is_instance_valid(player):
		player.set_equipment(equipment.hand,equipment.backpack,equipment.torso)
	if is_instance_valid(hud):
		hud.render_quick(inventory,equipment)

func active_inventory(side: String) -> RefCounted:
	if side=="bag":
		return inventory
	if side=="storage" and hud.selected_panel=="storage" and is_instance_valid(storage_owner):
		return storage_owner.storage.inventories.get(storage_id)
	return null

func refresh_items() -> void:
	sync_equipment()
	if hud.selected_panel=="storage":
		refresh_storage()
	elif hud.selected_panel=="inventory":
		hud.open_inventory(inventory,equipment)

func inventory_command(action: String,args: Dictionary) -> void:
	if hud.selected_panel not in ["inventory","storage"]:
		return
	var side: String=args.get("side","")
	var source:=active_inventory(side)
	if source==null:
		return
	if action=="organize":
		source.organize()
		refresh_items()
		return
	var index: int=int(args.get("index",-1))
	var item: Dictionary=source.slot(index)
	if item.is_empty() or item.id!=args.get("id",""):
		return
	var id: String=item.id
	var qty: int=int(args.get("qty",1))
	var ok:=false
	match action:
		"move":
			var target:=active_inventory(args.get("target_side",""))
			if target!=null and (source!=inventory or target==inventory or equipment.can_remove(inventory,id,qty)):
				ok=source.move_slot(target,index,int(args.get("target_index",-1)),qty)
		"split":
			ok=source.split(index,qty)
		"transfer":
			var target:=active_inventory("storage" if side=="bag" else "bag")
			if target!=null and (source!=inventory or equipment.can_remove(inventory,id,qty)):
				ok=source.transfer_slot(target,index,qty)
		"drop":
			if source==inventory and hud.selected_panel=="inventory":
				drop_item(id,qty,index)
			return
		"equip":
			if source==inventory:
				ok=equipment.equip(inventory,id)
		"unequip":
			if source==inventory:
				ok=equipment.unequip(inventory,id)
				if not ok:
					hud.notice("Libere espaços antes de retirar a mochila.")
					return
		"use":
			if source==inventory and hud.selected_panel=="inventory":
				ok=needs.consume(inventory,id,index) if Catalog.edible(id) else needs.treat(inventory,id,index)
		"bind":
			if source==inventory:
				ok=equipment.bind(inventory,id,int(args.get("quick",-1)))
		"unbind":
			if source==inventory:
				for i in range(4):
					if equipment.quick[i]==id:
						equipment.bind(inventory,"",i)
						ok=true
	if ok:
		refresh_items()
	else:
		hud.notice("Ação recusada: confira quantidade, espaço e equipamento.")

func use_quick(index: int) -> void:
	if not player.active or not hud.selected_panel.is_empty() or needs.hp<=0 or index<0 or index>=4:
		return
	var id: String=equipment.quick[index]
	if id.is_empty() or inventory.amount(id)<=0:
		return
	var ok:=false
	if Catalog.edible(id):
		ok=needs.consume(inventory,id)
	elif Catalog.medicine(id):
		ok=needs.treat(inventory,id)
	elif equipment.hand==id:
		ok=equipment.unequip(inventory,id)
	else:
		ok=equipment.equip(inventory,id)
	if ok:
		sync_equipment()
		hud.notice(Catalog.label(id))
	else:
		hud.notice("Ação indisponível.")

func treat(id: String) -> void:
	if hud.selected_panel!="inventory":
		return
	if needs.treat(inventory,id):
		sync_equipment()
		hud.open_inventory(inventory,equipment)
		hud.notice("Tratamento: "+Catalog.label(id))
	else:
		hud.notice("Tratamento desnecessário ou item indisponível.")

func consume(id: String) -> void:
	if hud.selected_panel!="inventory":
		return
	if needs.consume(inventory,id):
		sync_equipment()
		hud.open_inventory(inventory,equipment)
		hud.notice("Consumido: " + Catalog.label(id))

func set_active(value: bool) -> void:
	player.active = value
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if value and not DisplayServer.is_touchscreen_available() else Input.MOUSE_MODE_VISIBLE
	for action in ["move_left","move_right","move_forward","move_back","jump","sprint","crouch"]:
		Input.action_release(action)

func toggle_inventory() -> void:
	if needs.hp <= 0:
		return
	if hud.selected_panel in ["inventory","storage"]:
		storage_owner=null
		storage_id=""
		hud.close()
		set_active(true)
	elif hud.selected_panel.is_empty():
		hud.open_inventory(inventory,equipment)
		set_active(false)

func toggle_map() -> void:
	if needs.hp<=0:
		return
	if hud.selected_panel=="map":
		hud.close()
		set_active(true)
	elif hud.selected_panel.is_empty():
		hud.open_map(stream.map_data(),stream.focus)
		set_active(false)

func toggle_pause() -> void:
	if needs.hp <= 0:
		return
	if not hud.selected_panel.is_empty():
		storage_owner=null
		storage_id=""
		hud.close()
		set_active(true)
	else:
		hud.open_pause(false,audio.levels)
		set_active(false)

func snapshot() -> Dictionary:
	var p: Vector3 = player.position
	return {"format": Save.FORMAT,"seed": seed_value,"position":[p.x,p.y,p.z], "elapsed":elapsed, "inventory":inventory.contents,"inventory_slots":inventory.slots_snapshot(),"equipment":equipment.snapshot(), "needs":needs.snapshot(),"regions":stream.snapshot_regions(),"visited":stream.visited.duplicate(),"foundry":foundry.snapshot(),"kitchen":kitchen.snapshot()}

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

func attack_target() -> bool:
	if not player.active or attack_cooldown>0 or needs.hp<=0:
		return false
	var target:Node3D=player.target()
	if not is_instance_valid(target) or target.get_meta("action","")!="threat":
		return false
	if player.global_position.distance_to(target.global_position)>2.3:
		hud.notice("Aproxime-se para atacar.")
		return false
	var owner:Node3D=stream.region_for_target(target)
	if owner==null or owner.threat!=target:
		return false
	var damage:=8
	var index:=inventory.best_usable_slot("axe")
	if equipment.hand=="axe" and index>=0:
		damage=24
		inventory.wear(index,4)
	player.animate_attack(damage==24)
	audio.effect("swing")
	noise_timer=0.8
	attack_cooldown=0.75
	if target.take_hit(damage):
		audio.threat_effect("death",target.global_position)
		owner.remove_threat()
		current_target=null
		hud.notice("Infectado neutralizado.")
	else:
		audio.threat_effect("hurt",target.global_position)
		hud.notice("Golpe acertou o infectado.")
	sync_equipment()
	return true

func can_fill_water()->bool:
	if player.underwater:
		return false
	var origin:Vector3=player.view.global_position
	var direction:Vector3=-player.view.global_transform.basis.z
	if direction.y>=-0.06:
		return false
	var distance:float=(Terrain.WATER_Y-origin.y)/direction.y
	if distance<=0.0 or distance>3.5:
		return false
	var surface:=origin+direction*distance
	if stream.profile.water_depth(surface.x,surface.z)<0.15:
		return false
	var ray:=PhysicsRayQueryParameters3D.create(origin,surface,1,[player.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
