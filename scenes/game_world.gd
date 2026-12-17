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
const Farm=preload("res://systems/agriculture/farm.gd")
const Fish=preload("res://systems/ecosystem/fish_stock.gd")
const Building=preload("res://systems/construction/build_layout.gd")
const BuildPlacement=preload("res://systems/construction/build_placement.gd")
const BuildPiece=preload("res://systems/construction/build_piece.gd")
const Kitchen=preload("res://systems/food/kitchen.gd")
const Terrain=preload("res://systems/world/terrain.gd")
const WorldAudio=preload("res://systems/audio/world_audio.gd")

const Network=preload("res://systems/automation/network.gd")
var network_owner:Node3D
var network_id:String=""
const Machine=preload("res://systems/industry/machine.gd")
var industry_owner:Node3D
var industry_id:String=""

const Fleet=preload("res://systems/vehicles/vehicle_fleet.gd")
const VehicleData=preload("res://systems/vehicles/vehicle_data.gd")
var fleet:Node3D
var driver_id:String=""
var vehicle_storage_id:String=""
var vehicle_service_id:String=""
const RepairPerformance=preload("res://actors/vehicles/repair_performance.gd")
var service_job:Dictionary={}
var service_performance:Node3D
const Prefs=preload("res://core/settings/preferences.gd")
var touch: CanvasLayer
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
var salvage_owner:Node3D
var salvage_id:String=""
const SALVAGE_TOOL="salvage_wrench"
const SALVAGE_WEAR=4
var storage_owner: Node3D
var storage_id: String = ""
var closed: bool = false
var attack_cooldown:float=0.0
var covered:bool=false
var shelter_timer:float=0.0
var audio:Node
var noise_timer:float=0.0
var build_kind:String=""
var chassis_preview:Node3D
const ChassisModel=preload("res://components/model_fit.gd")
var build_turn:int=0
var build_owner:Node3D
var build_candidate:Dictionary={}
var build_preview:StaticBody3D
var build_preview_signature:String=""
var move_id:String=""
var move_coord:=Vector2i(999,999)
var management_owner:Node3D
var management_id:String=""
var farm_owner:Node3D
var farm_id:String=""
var fish_at:=Vector3.INF
var fish_origin:=Vector3.ZERO
var fish_timer:float=0.0
var fish_marker:MeshInstance3D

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
	stream.setup(seed_value,snapshot.get("regions",{}),spawn,snapshot.get("visited",{}),elapsed)
	region=stream.active_region()
	fleet=Fleet.new()
	add_child(fleet)
	fleet.setup(stream,snapshot.get("vehicles",{}))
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
	hud.build_menu_requested.connect(toggle_build_menu)
	hud.build_rotate_requested.connect(rotate_build)
	hud.build_manage_requested.connect(manage_structure)
	hud.build_selected.connect(select_build)
	hud.farm_action.connect(farm_action)
	hud.industry_action.connect(industry_action)
	hud.network_action.connect(network_action)
	hud.vehicle_action.connect(vehicle_action)
	hud.service_cancel_requested.connect(cancel_vehicle_work)
	hud.structure_action.connect(structure_action)
	hud.audio_changed.connect(audio.set_level)
	hud.selected_consumption.connect(consume)
	hud.treatment_requested.connect(treat)
	hud.transfer_requested.connect(transfer_storage)
	hud.inventory_command.connect(inventory_command)
	hud.workbench_requested.connect(workbench_command)
	hud.craft_grid_requested.connect(craft_grid_command)
	hud.quick_requested.connect(use_quick)
	hud.salvage_requested.connect(salvage_command)
	hud.drop_requested.connect(drop_item)
	hud.map_requested.connect(toggle_map)
	hud.save_requested.connect(save_world)
	hud.menu_requested.connect(return_to_menu)
	hud.interact_requested.connect(use_held_or_interact)
	hud.attack_requested.connect(attack_target)
	hud.settings_requested.connect(hud.open_settings)
	hud.graphics_changed.connect(apply_settings)
	hud.camera_requested.connect(player.toggle_camera)
	hud.inventory_requested.connect(toggle_inventory)
	if DisplayServer.is_touchscreen_available() or OS.has_feature("mobile"):
		touch = Touch.new()
		add_child(touch)
		touch.setup(player,hud)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not DisplayServer.is_touchscreen_available() else Input.MOUSE_MODE_VISIBLE
	apply_settings()
	hud.notice("Explore a casa à sua frente. Recupere comida, água e sucata." if snapshot.is_empty() else "Mundo restaurado. " + stream.location())
	stream.update_light(elapsed)
	sync_equipment()
	if snapshot.get("driven_vehicle","")!="" and needs.hp>0:
		var saved_car:Node3D=fleet.cars.get(snapshot.driven_vehicle)
		if is_instance_valid(saved_car) and saved_car.record.components.chassis<=0.0:
			# A save made during a crash must not spawn the occupant inside
			# the solid wreck. Restore the seat, then permit safe evacuation.
			driver_id=snapshot.driven_vehicle
			player.set_driving(saved_car,true)
			player.position=saved_car.position
			exit_vehicle()
		else:
			enter_vehicle(snapshot.driven_vehicle)
	if needs.hp <= 0:
		set_active(false)
		hud.open_pause(true)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if closed or player == null or not event.is_pressed() or event.is_echo():
		return
	if not service_job.is_empty():
		if event.is_action_pressed("pause"): cancel_vehicle_work()
		return
	if player.active and not build_kind.is_empty() and build_kind!="vehicle_chassis" and move_id.is_empty() and event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		var pieces:Array=Building.ITEMS.keys()
		var offset:int=1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1
		build_kind=pieces[posmod(pieces.find(build_kind)+offset,pieces.size())]
		build_turn=0
		hud.show_build_palette(build_kind)
		refresh_build_preview()
		return
	if event.is_action_pressed("pause"):
		toggle_pause()
	elif event.is_action_pressed("build_menu"):
		toggle_build_menu()
	elif player.active and event.is_action_pressed("build_rotate"):
		rotate_build()
	elif player.active and event.is_action_pressed("build_manage"):
		manage_structure()
	elif event.is_action_pressed("inventory"):
		toggle_inventory()
	elif event.is_action_pressed("map"):
		toggle_map()
	elif player.active and event.is_action_pressed("interact"):
		if event is InputEventMouseButton: use_held_or_interact()
		else: interact()
	elif player.active and event.is_action_pressed("attack"):
		if event is InputEventMouseButton:
			primary_action()
		else:
			attack_target()
	elif player.active and event.is_action_pressed("camera"):
		player.toggle_camera()
	elif player.active and driver_id=="":
		if event.is_action_pressed("switch_hand"):
			equipment.switch_hand(inventory)
			sync_equipment()
			return
		if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			equipment.cycle(inventory,1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
			sync_equipment()
			return
		for i in range(equipment.quick_count()):
			if event.is_action_pressed("quick_%d" % (i+1)):
				use_quick(i)
				break

func _physics_process(dt: float) -> void:
	if closed or hud == null:
		return
	if player.active or hud.selected_panel=="industry":
		if driver_id!="":
			var car:Node3D=fleet.cars[driver_id]
			car.drive(dt,Input.get_axis("move_back","move_forward"),Input.get_axis("move_right","move_left"),Input.is_action_pressed("jump"))
			player.position=car.position
			player.rotation.y=car.rotation.y
			player.noise_radius=13.0 if car.running else 0.0
		stream.set_focus(player.position)
		fleet.reconcile(driver_id)
		region=stream.active_region()
		elapsed += dt
		var hazard:Dictionary=fleet.step_fire(dt,player.position+Vector3.UP*0.7)
		if hazard.blast>0.0:
			needs.receive_heat(hazard.blast)
			audio.effect("impact")
			hud.notice("Explosão! Afaste-se do veículo.")
		if hazard.heat>0.0:
			needs.receive_heat(hazard.heat)
			if hazard.blast<=0.0: hud.notice("Calor intenso! Afaste-se das chamas.")
		stream.step_ecology(elapsed)
		step_fishing(dt)
		shelter_timer-=dt
		if shelter_timer<=0.0:
			covered=driver_id!="" or stream.sheltered_at(player.position)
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
		if is_instance_valid(region.deer):
			var animal_damage:int=region.deer.step(dt,player,stream.profile)
			if animal_damage>0 and driver_id=="":
				needs.receive_contact(animal_damage,inventory,equipment)
				sync_equipment()
				hud.notice(region.deer.animal_name()+" atacou você.")
		for actor in region.threats.values():
			var before_mode:String=actor.mode
			var visibility:float=clampf(1.0-float(stream.weather.fog)*24.0,0.55,1.0)
			var damage: int=actor.step(dt,player,visibility,11.0 if noise_timer>0 else 0.0)
			if actor.mode=="chase" and before_mode not in ["chase","attack"]:
				audio.threat_effect("alert",actor.global_position)
			if damage>0:
				audio.threat_effect("attack",actor.global_position)
				var actual:=needs.receive_contact(damage,inventory,equipment) if driver_id=="" else 0
				if driver_id!="":
					var components:Dictionary=fleet.records[driver_id].components
					components.chassis=maxf(0.0,float(components.chassis)-1.0)
					if components.chassis<15.0:
						actual=needs.receive_contact(damage,inventory,equipment)
				sync_equipment()
				hud.notice("Infectado atingiu você: −%d vida" % actual if driver_id=="" else "Infectado atingiu a carroceria.")
		step_vehicle_work(dt)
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
		if player.position.y < -9 and driver_id=="":
			var p: Vector3=player.position
			player.position=stream.ground_at(p.x,p.z)+Vector3.UP*0.4
			player.velocity = Vector3.ZERO
		if needs.hp <= 0:
			cancel_fishing()
			set_active(false)
			cancel_build()
			hud.open_pause(true)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			save_world(false)
		current_target = interaction_target() if player.active else null
		if player.active and not build_kind.is_empty():
			refresh_build_preview()
	else:
		current_target = null
	migrate_legacy_foundry()
	if hud.selected_panel=="industry" and is_instance_valid(industry_owner) and industry_owner.machines.has(industry_id):
		var batch:Dictionary=industry_owner.machines[industry_id]
		Machine.step(batch,elapsed)
		if is_instance_valid(hud.industry_board):
			if hud.industry_board.storage_signature!=hud.industry_board.signature():
				refresh_industry()
			else:
				hud.industry_board.update_progress(elapsed)
	stream.refresh_machine_visuals(elapsed,player.position,foundry)
	audio.paused=not player.active
	audio.step(dt,player,stream.weather,elapsed,covered)
	audio.vehicle_mix(fleet.cars.get(driver_id))
	hud.render_vehicle(fleet.cars.get(driver_id),player.vehicle_third)
	hud.render(needs, elapsed, player.rotation.y, target_label(),stream.location(),stream.weather,covered,player.crouching,player.swimming,player.velocity.length()/5.0)
	hud.survival_overlay.update_rearview(fleet.cars.get(driver_id),not player.vehicle_third,dt)

func target_label() -> String:
	if not service_job.is_empty(): return ""
	if driver_id!="":
		return "H motor · Clique dir. sair · V câmera · Espaço frear · R faróis · Tab porta-malas · B módulo"
	if build_kind=="vehicle_chassis":
		return "Chassi · "+str(build_candidate.get("reason","Mire no solo"))+"
Clique posicionar · R girar · Esc cancelar"
	if not build_kind.is_empty():
		var title:String=Building.ITEMS[build_kind].title
		var message:String=build_candidate.get("reason","Mire em uma superfície.")
		return "%s · %s\nClique esq. confirmar · R girar · B catálogo · Esc cancelar" % [title,"Encaixe válido" if message.is_empty() else message]
	if fish_at.is_finite():
		return "Clique · Recolher peixe" if fish_timer<=0.0 else "Pescando · %.1f s" % fish_timer
	if not is_instance_valid(current_target):
		var held:String=equipment.active_item(inventory)
		if player.active and (Catalog.edible(held) or Catalog.medicine(held)): return "Clique dir. · Usar "+Catalog.label(held)
		if player.active and equipment.hand=="rod" and fish_point().is_finite():
			return "Clique · Lançar linha de pesca"
		if player.active and equipment.hand=="hoe" and soil_point().is_finite():
			return "Clique · Preparar solo para plantio"
		if player.active and can_fill_water():
			return "Clique · Encher garrafa com água bruta" if inventory.amount("empty_bottle")>0 else "Água superficial • precisa de garrafa vazia"
		return ""
	if current_target.get_meta("action","")=="vehicle": return vehicle_target_label(current_target)
	var title := str(current_target.get_meta("title"))
	if current_target.has_meta("build_id"):
		title+=" · H gerenciar"
	if current_target.has_meta("industry_id") and not current_target.has_meta("build_id"):
		title+=" · H ou clique para abrir"
	match str(current_target.get_meta("action")):
		"kitchen":
			title += " • %d água / %d peixe / %d carne" % [kitchen.ready,kitchen.fish_ready,kitchen.meat_ready] if kitchen.ready+kitchen.fish_ready+kitchen.meat_ready>0 else (" • %.0fs" % kitchen.remaining if kitchen.pending+kitchen.fish_pending+kitchen.meat_pending>0 else " • água / peixe / carne + madeira")
		"threat":
			title += " • atacar (clique esq.)"
		"bench":
			title += " • fabricar, reparar, desmontar"
		"salvage","prop_salvage","donor_salvage":
			return title+" · Clique/H opções de desmontagem"
	return "Clique  ·  " + title

# The eye ray is precise for small objects; a nearby low car may sit entirely
# beneath that ray. Allow its visible side to be selected within a forward cone.
func interaction_target()->Node3D:
	var direct:Node3D=player.target()
	if is_instance_valid(direct) or driver_id!="":
		return direct
	var origin:Vector3=player.view.global_position
	var forward:Vector3=-player.view.global_transform.basis.z
	var best:Node3D=null
	var best_distance:=4.5
	for car in fleet.cars.values():
		var center:Vector3=car.global_position+Vector3.UP*car.dimensions.y*0.5
		var toward:Vector3=center-origin
		var distance:float=toward.length()
		if distance<0.1 or distance>=best_distance or forward.dot(toward/distance)<0.48:
			continue
		var ray:=PhysicsRayQueryParameters3D.create(origin,center,1,[player.get_rid()])
		var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.get("collider")!=car:
			continue
		best=car
		best_distance=distance
	return best

func aimed_vehicle_part(car:Node3D)->String:
	if not is_instance_valid(car) or not is_instance_valid(car.inspection): return ""
	return car.inspection.pick(player.view.global_position,-player.view.global_transform.basis.z)

func vehicle_target_label(car:Node3D)->String:
	if car.record.components.chassis<=0.0: return str(car.get_meta("title"))
	var part:=aimed_vehicle_part(car)
	if part.is_empty(): return "Clique · Entrar no veículo | H diagnóstico"
	var name:=VehicleData.component_name(part)
	if part in ["hood","tailgate"]:
		return name+" · Clique abrir/fechar | H diagnóstico"
	var state:=VehicleData.condition_text(car.record,part)
	var action:="H inspecionar · Clique entrar" if part=="doors" else "Clique inspecionar · H diagnóstico"
	return name+" · "+state+"
"+action

func primary_action()->void:
	if not service_job.is_empty(): return
	if not player.active:
		return
	current_target=interaction_target()
	if driver_id!="":
		return
	if not build_kind.is_empty() or fish_at.is_finite():
		interact()
		return
	if is_instance_valid(current_target):
		var action:String=current_target.get_meta("action","")
		if action=="vehicle" and current_target.record.components.chassis>0.0:
			var part:=aimed_vehicle_part(current_target)
			if part in ["hood","tailgate"]:
				current_target.toggle_panel(VehicleData.PANEL_PARTS[part])
				return
			if part!="" and part!="doors":
				open_vehicle_service(current_target.id,part)
				return
		if action=="threat" or (action=="wildlife" and current_target.hp>0):
			attack_target()
		else:
			interact()
		return
	interact()

func interact() -> void:
	if not service_job.is_empty(): return
	if not player.active:
		return
	if driver_id!="":
		exit_vehicle()
		return
	if not build_kind.is_empty():
		confirm_build()
		return
	if fish_at.is_finite():
		finish_fishing()
		return
	if not is_instance_valid(current_target):
		if equipment.hand=="rod" and fish_point().is_finite():
			start_fishing()
			return
		if equipment.hand=="hoe" and soil_point().is_finite():
			prepare_soil()
			return
		if can_fill_water():
			hud.notice("Garrafa cheia de água bruta." if Kitchen.fill(inventory) else "Precisa de uma garrafa vazia e espaço.")
			sync_equipment()
		return
	if not current_target.has_meta("target_id"):
		return
	var id := str(current_target.get_meta("target_id"))
	var action := str(current_target.get_meta("action"))
	if action=="vehicle":
		enter_vehicle(id)
		return
	var owner: Node3D=stream.region_for_target(current_target)
	if owner == null:
		return
	match action:
		"network":
			open_network(owner,id)
		"industry":
			open_industry(owner,id)
		"wildlife":
			if current_target.hp>0:
				attack_target()
			elif owner.harvest_deer(inventory,elapsed):
				current_target=null
				sync_equipment()
				hud.notice("Carne recuperada. Prepare na cozinha.")
			else:
				hud.notice("Mochila cheia; carcaça preservada.")
		"farm":
			farm_owner=owner
			farm_id=id
			Farm.advance(owner.plots[id],seed_value,elapsed)
			hud.open_farm(owner.plots[id],inventory)
			set_active(false)
		"build_door":
			if current_target.can_toggle():
				current_target.set_open(not current_target.row.open)
				hud.notice("Passagem aberta." if current_target.row.open else "Passagem fechada.")
			else:
				hud.notice("A passagem está obstruída.")
		"build_piece":
			manage_structure()
		"threat":
			attack_target()
		"donor_salvage","prop_salvage","salvage":
			open_salvage(owner,id)
		"pickup", "harvest_tree", "drop_pickup":
			if owner.collected.has(id):
				return
			if action == "harvest_tree" and (equipment.active_index(inventory,"axe")<0 or equipment.hand!="axe"):
				hud.notice("Equipe um machado na mão para cortar árvores.")
				return
			var delta: Dictionary = current_target.get_meta("payload")
			var added: bool=inventory.add_record(str(delta.keys()[0]),int(delta.values()[0]),int(current_target.get_meta("condition",-1))) if action=="drop_pickup" else inventory.change(delta)
			if added:
				if action=="harvest_tree":
					owner.note_tree_cut(id,elapsed)
					player.animate_attack(true)
					inventory.wear(equipment.active_index(inventory,"axe"),8)
					audio.effect("impact")
					noise_timer=0.8
				var parts: Array[String] = []
				for key in delta:
					parts.append("%s ×%d" % [Catalog.label(key), delta[key]])
				if action=="salvage":
					player.animate_attack(false)
					audio.effect("impact")
					noise_timer=0.8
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
			if fleet.fire_near(player.position):
				hud.notice("Incêndio próximo. Não é seguro descansar.")
			elif region.threat_near(player.global_position,14.0):
				hud.notice("Não é seguro descansar com uma ameaça por perto.")
			elif needs.rest():
				# Two in-game hours. Industry advances, time/weather remain deterministic.
				elapsed+=60.0
				fleet.step_fire(60.0,player.position)
				stream.step_ecology(elapsed)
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
			elif kitchen.fish_ready>0:
				hud.notice("Peixe preparado recolhido." if kitchen.collect_fish(inventory) else "Mochila cheia; peixe permanece na cozinha.")
			elif kitchen.meat_ready>0:
				hud.notice("Carne preparada recolhida." if kitchen.collect_meat(inventory) else "Mochila cheia; alimento permanece na cozinha.")
			elif kitchen.pending>0 or kitchen.fish_pending>0 or kitchen.meat_pending>0:
				hud.notice("Preparo em andamento.")
			elif inventory.amount("raw_water")>0:
				hud.notice("Tratamento iniciado." if kitchen.start(inventory) else "Necessário: água bruta e madeira.")
			elif inventory.amount("raw_fish")>0:
				hud.notice("Peixe no fogo." if kitchen.start_fish(inventory) else "Necessário: peixe cru + madeira.")
			else:
				hud.notice("Carne no fogo." if kitchen.start_meat(inventory) else "Necessário: água bruta, peixe ou carne + madeira.")
			sync_equipment()
		"furnace","recycler":
			open_industry(owner,id)
		"bench":
			hud.open_workbench(inventory)
			set_active(false)

func migrate_legacy_foundry()->void:
	# Old saves may contain a charged quick furnace. Finish it normally,
	# then move its thermal stock into the same persistent output as new lots.
	if foundry.liquid<=0 or not stream.regions.has(Vector2i.ZERO): return
	var origin:Node3D=stream.regions[Vector2i.ZERO]
	if not origin.machines.has("furnace"): return
	var row:Dictionary=origin.machines.furnace
	var reserved:=Machine.total(preload("res://systems/industry/recipes.gd").RECIPES[row.active].out) if not Machine.idle(row) else 0
	var n:=mini(foundry.liquid,Machine.CAPACITY-Machine.total(row.output)-reserved)
	if n>0 and Machine.push(row.output,{"hot_iron":n}):
		foundry.liquid-=n

func salvage_tool_ready()->bool:
	return equipment.active_index(inventory,SALVAGE_TOOL)>=0

func wear_salvage_tool()->void:
	inventory.wear(equipment.active_index(inventory,SALVAGE_TOOL),SALVAGE_WEAR)
	sync_equipment()

func equip_salvage_tool()->bool:
	if not equipment.equip(inventory,SALVAGE_TOOL): return false
	sync_equipment()
	return true

func open_salvage(owner:Node3D,id:String)->void:
	if not is_instance_valid(owner) or not owner.targets.has(id): return
	var target:Node3D=owner.targets[id]
	if target.get_meta("action","") not in ["salvage","prop_salvage","donor_salvage"]: return
	if player.global_position.distance_to(target.global_position)>5.5: return
	salvage_owner=owner
	salvage_id=id
	var slot:int=equipment.active_index(inventory,SALVAGE_TOOL) if salvage_tool_ready() else inventory.best_usable_slot(SALVAGE_TOOL)
	hud.open_salvage(str(target.get_meta("title")),target.get_meta("payload",{}),int(inventory.slot(slot).get("condition",0)),slot>=0,salvage_tool_ready())
	set_active(false)

func salvage_command(action:String)->void:
	if hud.selected_panel!="salvage" or not is_instance_valid(salvage_owner) or not salvage_owner.targets.has(salvage_id) or needs.hp<=0: return
	var target:Node3D=salvage_owner.targets[salvage_id]
	if player.global_position.distance_to(target.global_position)>5.5: return
	if action=="equip":
		equip_salvage_tool()
		open_salvage(salvage_owner,salvage_id)
		return
	if action!="strip" or not salvage_tool_ready():
		hud.notice("Equipe uma chave de desmontagem em boas condições.")
		return
	var reward:Dictionary={}
	match str(target.get_meta("action","")):
		"prop_salvage": reward=salvage_owner.strip_prop(salvage_id,inventory)
		"donor_salvage": reward=salvage_owner.strip_donor(salvage_id,inventory)
		"salvage":
			var delta:Dictionary=target.get_meta("payload",{})
			if not delta.is_empty() and inventory.change(delta):
				reward=delta
				salvage_owner.mark_collected(salvage_id)
	if reward.is_empty():
		hud.notice("Mochila cheia ou etapa indisponível; objeto preservado.")
		return
	wear_salvage_tool()
	player.animate_attack(false)
	audio.effect("impact")
	noise_timer=0.8
	if salvage_owner.targets.has(salvage_id):
		open_salvage(salvage_owner,salvage_id)
	else:
		current_target=null
		hud.close()
		set_active(true)
	hud.notice("Recuperado: "+Workbench.describe(reward))

func craft_grid_command(cells:Array,width:int)->void:
	var expected:int=3 if hud.selected_panel=="workbench" else (2 if hud.selected_panel=="handcraft" else 0)
	if width!=expected or needs.hp<=0:
		return
	var id:String=preload("res://systems/crafting/craft_grid.gd").fabricate(inventory,cells,width)
	if id=="":
		hud.notice("Combinação inválida, materiais insuficientes ou mochila cheia.")
		return
	if Catalog.definition(id).get("equip","")=="hand":
		if equipment.hand.is_empty(): equipment.equip(inventory,id)
	sync_equipment()
	if width==3: hud.open_workbench(inventory)
	else: hud.open_handcraft(inventory,equipment)
	hud.notice("Fabricado: "+Catalog.label(id))

func workbench_command(action: String,id: String,index: int) -> void:
	if hud.selected_panel!="workbench" or needs.hp<=0:
		return
	var ok:=false
	if inventory.slot(index).get("id","")==id:
		ok=Workbench.service(inventory,index,action)
	if ok:
		sync_equipment()
		hud.open_workbench(inventory)
	hud.notice("Concluído: "+Catalog.label(id) if ok else "Materiais insuficientes, item inválido ou falta de espaço.")

func open_storage(owner: Node3D,id: String) -> void:
	if not owner.storage.inventories.has(id):
		return
	vehicle_storage_id=""
	storage_owner=owner
	storage_id=id
	refresh_storage()
	set_active(false)

func refresh_storage() -> void:
	if vehicle_storage_id!="":
		hud.open_storage("Porta-malas · "+VehicleData.NAMES[fleet.records[vehicle_storage_id].kind],inventory,fleet.cargo[vehicle_storage_id],equipment)
		return
	var external: RefCounted=storage_owner.storage.inventories[storage_id]
	var title: String=str(storage_owner.targets[storage_id].get_meta("title"))
	hud.open_storage(title,inventory,external,equipment)

func transfer_storage(id: String, qty: int, deposit: bool) -> void:
	var external:RefCounted=active_inventory("storage")
	if external==null:
		return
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
		player.set_equipment(equipment.hand,equipment.backpack,equipment.torso,equipment.active_item(inventory),equipment.support_item(inventory))
	if is_instance_valid(hud):
		hud.vehicle_tool_ready=salvage_tool_ready()
		hud.render_quick(inventory,equipment)

func active_inventory(side: String) -> RefCounted:
	if side=="bag":
		return inventory
	if side=="storage" and hud.selected_panel=="storage" and vehicle_storage_id!="":
		return fleet.cargo.get(vehicle_storage_id)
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
		source.organize(equipment.quick_count() if source==inventory else 0)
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
		"place_chassis":
			if source==inventory and hud.selected_panel=="inventory" and id=="vehicle_chassis":
				cancel_build()
				build_kind="vehicle_chassis"
				build_turn=0
				hud.show_build_palette(build_kind)
				hud.close()
				set_active(true)
			return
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
				ok=equipment.equip(inventory,id,index)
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
				ok=equipment.place_quick(inventory,index,int(args.get("quick",-1)))
	if ok:
		refresh_items()
	else:
		hud.notice("Ação recusada: confira quantidade, espaço e equipamento.")

func use_quick(index:int)->void:
	if not service_job.is_empty() or not player.active or driver_id!="" or not hud.selected_panel.is_empty() or needs.hp<=0: return
	if equipment.activate(inventory,index): sync_equipment()

func use_held()->bool:
	if not player.active or driver_id!="" or not service_job.is_empty() or not build_kind.is_empty() or needs.hp<=0: return false
	var id:String=equipment.active_item(inventory)
	if not Catalog.edible(id) and not Catalog.medicine(id): return false
	var ok:bool=needs.consume(inventory,id,equipment.selected) if Catalog.edible(id) else needs.treat(inventory,id,equipment.selected)
	if ok:
		player.animate_use()
		sync_equipment()
		hud.notice(Catalog.label(id))
	else: hud.notice("Não é possível usar agora.")
	return true

func use_held_or_interact()->void:
	if driver_id=="" and build_kind.is_empty() and not fish_at.is_finite():
		var target:Node3D=interaction_target()
		if is_instance_valid(target) and target.get_meta("action","") in ["threat","wildlife"] and equipment.support_index(inventory,"axe")>=0:
			attack_target(true)
			return
		if not is_instance_valid(target) and use_held(): return
		current_target=target
	interact()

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
	if not value:
		cancel_fishing()
	player.active = value
	if is_instance_valid(touch):
		touch.set_enabled(value)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if value and not DisplayServer.is_touchscreen_available() else Input.MOUSE_MODE_VISIBLE
	for action in ["move_left","move_right","move_forward","move_back","jump","sprint","crouch"]:
		Input.action_release(action)

func apply_settings() -> void:
	var prefs:=Prefs.values()
	stream.apply_graphics(prefs)
	get_viewport().msaa_3d=Viewport.MSAA_2X if prefs.msaa==2 else Viewport.MSAA_DISABLED
	player.look_sensitivity=prefs.sensitivity
	if DisplayServer.get_name()!="headless":
		Engine.max_fps=prefs.fps

func toggle_inventory() -> void:
	if not service_job.is_empty(): return
	if not build_kind.is_empty():
		cancel_build()
	if needs.hp <= 0:
		return
	if hud.selected_panel in ["inventory","storage"]:
		storage_owner=null
		storage_id=""
		vehicle_storage_id=""
		hud.close()
		set_active(true)
	elif hud.selected_panel in ["handcraft","recipes"]:
		hud.open_inventory(inventory,equipment)
	elif hud.selected_panel.is_empty():
		if driver_id!="":
			open_vehicle_cargo(driver_id)
			return
		hud.open_inventory(inventory,equipment)
		set_active(false)

func toggle_map() -> void:
	if not service_job.is_empty(): return
	if not build_kind.is_empty():
		cancel_build()
	if needs.hp<=0:
		return
	if hud.selected_panel=="map":
		hud.close()
		set_active(true)
	elif hud.selected_panel.is_empty():
		hud.open_map(stream.map_data(),stream.focus)
		set_active(false)

func toggle_pause() -> void:
	if not service_job.is_empty():
		cancel_vehicle_work()
		return
	if fish_at.is_finite():
		cancel_fishing()
		return
	if not build_kind.is_empty():
		cancel_build()
		return
	if needs.hp <= 0:
		return
	if hud.selected_panel=="settings":
		hud.open_pause(false,audio.levels)
		return
	if not hud.selected_panel.is_empty():
		storage_owner=null
		storage_id=""
		vehicle_storage_id=""
		hud.close()
		set_active(true)
	else:
		hud.open_pause(false,audio.levels)
		set_active(false)

func suspend_for_background() -> bool:
	# Android backgrounding (or desktop suspension) may happen between
	# autosaves. Stop input/game time and persist without dismissing a modal.
	if closed or not is_instance_valid(player) or not is_instance_valid(hud):
		return false
	if player.active:
		if not service_job.is_empty(): cancel_vehicle_work(false)
		cancel_fishing()
		cancel_build()
		if needs.hp>0.0:
			hud.open_pause(false,audio.levels)
		else:
			hud.open_pause(true)
		set_active(false)
	return save_world(false)

func snapshot() -> Dictionary:
	var p: Vector3 = player.position
	return {"vehicles":fleet.snapshot(),"driven_vehicle":driver_id,"format": Save.FORMAT,"seed": seed_value,"position":[p.x,p.y,p.z], "elapsed":elapsed, "inventory":inventory.contents,"inventory_slots":inventory.slots_snapshot(),"equipment":equipment.snapshot(), "needs":needs.snapshot(),"regions":stream.snapshot_regions(),"visited":stream.visited.duplicate(),"foundry":foundry.snapshot(),"kitchen":kitchen.snapshot()}

func save_world(announce: bool = true) -> bool:
	var ok := Save.write(seed_value,snapshot())
	if announce:
		hud.notice("Mundo salvo." if ok else "Falha ao salvar. Verifique o armazenamento.")
	return ok

func return_to_menu() -> void:
	if not service_job.is_empty(): cancel_vehicle_work(false)
	if save_world(false):
		closed = true
		menu_requested.emit()
	else:
		hud.notice("Falha ao salvar. A partida continua aberta.")

func attack_target(support:bool=false) -> bool:
	if not service_job.is_empty(): return false
	if driver_id!="" or not player.active or attack_cooldown>0 or needs.hp<=0 or not build_kind.is_empty():
		return false
	var target:Node3D=player.target()
	if not is_instance_valid(target):
		return false
	if target.has_meta("build_id"):
		var owner:Node3D=stream.region_for_target(target)
		var axe_slot:=equipment.support_index(inventory,"axe") if support else equipment.active_index(inventory,"axe")
		if owner!=null and axe_slot>=0 and player.global_position.distance_to(target.global_position)<4.0:
			var id:String=target.get_meta("build_id")
			if owner.damage_build(id,24):
				inventory.wear(axe_slot,4)
				player.animate_attack(true)
				audio.effect("impact")
				attack_cooldown=0.75
				noise_timer=0.8
				sync_equipment()
				hud.notice("Peça danificada.")
				return true
		return false
	if target.get_meta("action","")=="wildlife":
		if target.hp<=0 or player.global_position.distance_to(target.global_position)>2.8:
			return false
		var axe_slot:=equipment.support_index(inventory,"axe") if support else equipment.active_index(inventory,"axe")
		var damage:=24 if axe_slot>=0 else 6
		if damage==24:
			inventory.wear(axe_slot,4)
		player.animate_attack(damage==24,support)
		audio.effect("swing")
		attack_cooldown=0.75
		noise_timer=0.8
		if target.take_hit(damage):
			target.set_meta("title","Carcaça de "+target.animal_name()+" · recuperar carne")
			hud.notice(target.animal_name()+" abatido. Clique para recuperar carne.")
		sync_equipment()
		return true
	if target.get_meta("action","")!="threat":
		return false
	if player.global_position.distance_to(target.global_position)>2.3:
		hud.notice("Aproxime-se para atacar.")
		return false
	var owner:Node3D=stream.region_for_target(target)
	if owner==null or owner.threats.get(str(target.get_meta("target_id","")))!=target:
		return false
	var damage:=8
	var index:=equipment.support_index(inventory,"axe") if support else equipment.active_index(inventory,"axe")
	if index>=0:
		damage=24
		inventory.wear(index,4)
	player.animate_attack(damage==24,support)
	audio.effect("swing")
	noise_timer=0.8
	attack_cooldown=0.75
	if target.take_hit(damage):
		audio.threat_effect("death",target.global_position)
		owner.remove_threat(str(target.get_meta("target_id")))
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

func toggle_build_menu()->void:
	if not service_job.is_empty(): return
	if needs.hp<=0:
		return
	if driver_id!="" and hud.selected_panel.is_empty():
		var car:Node3D=fleet.cars[driver_id]
		if absf(car.speed)>0.5:
			hud.notice("Pare o veículo.")
		elif car.record.module=="bench":
			car.stop()
			hud.open_workbench(inventory)
			set_active(false)
		elif car.record.module=="bed":
			car.stop()
			rest_in_vehicle()
		else:
			hud.notice("Instale uma bancada ou cama na caminhonete.")
		return
	if hud.selected_panel=="build_catalog":
		hud.close()
		set_active(true)
		return
	if not hud.selected_panel.is_empty():
		return
	hud.open_build_catalog(inventory)
	set_active(false)

func select_build(kind:String)->void:
	if hud.selected_panel!="build_catalog" or not Building.ITEMS.has(kind):
		return
	cancel_build()
	build_kind=kind
	build_turn=0
	hud.show_build_palette(kind)
	hud.close()
	set_active(true)

func rotate_build()->void:
	if not service_job.is_empty(): return
	if driver_id!="":
		fleet.cars[driver_id].toggle_lights()
		return
	if player.active and not build_kind.is_empty():
		build_turn=posmod(build_turn+1,4)
		refresh_build_preview()

func cancel_build()->void:
	if is_instance_valid(chassis_preview): chassis_preview.queue_free()
	chassis_preview=null
	build_kind=""
	if is_instance_valid(hud):
		hud.show_build_palette("")
	move_id=""
	move_coord=Vector2i(999,999)
	build_candidate={}
	build_owner=null
	build_preview_signature=""
	if is_instance_valid(build_preview):
		build_preview.queue_free()
	build_preview=null

func refresh_build_preview()->void:
	if build_kind=="vehicle_chassis":
		refresh_chassis_preview()
		return
	build_candidate={"reason":"Mire em uma superfície dentro do alcance."}
	build_owner=null
	var origin:Vector3=player.view.global_position
	var direction:Vector3=-player.view.global_transform.basis.z
	var ray:=PhysicsRayQueryParameters3D.create(origin,origin+direction*Building.REACH,1,[player.get_rid()])
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		if is_instance_valid(build_preview):
			build_preview.hide()
		return
	var point:Vector3=hit.position
	var coord:Vector2i=Layout.coord_for(point.x,point.z)
	var owner:Node3D=stream.regions.get(coord)
	if owner==null:
		if is_instance_valid(build_preview):
			build_preview.hide()
		return
	var cell:=Building.cell_at(owner.to_local(point))
	var body:Node=hit.collider
	if build_kind!="floor" and body.has_meta("build_id"):
		var source_id:String=body.get_meta("build_id")
		if owner.buildings.has(source_id):
			cell=Building.cell_of(owner.buildings[source_id])
	var ignored_id:=move_id if coord==move_coord else ""
	build_candidate=BuildPlacement.candidate(owner,cell,build_kind,build_turn,ignored_id)
	if not move_id.is_empty() and coord!=move_coord:
		build_candidate.reason="Reposicione no mesmo setor."
	elif move_id.is_empty() and build_candidate.reason.is_empty():
		for item in Building.ITEMS[build_kind].cost:
			if inventory.amount(item)<Building.ITEMS[build_kind].cost[item]:
				build_candidate.reason="Materiais insuficientes."
				break
	build_owner=owner
	var row:Dictionary=build_candidate.row
	var signature:="%s:%d" % [build_kind,build_turn]
	if not is_instance_valid(build_preview) or build_preview_signature!=signature:
		if is_instance_valid(build_preview):
			build_preview.queue_free()
		build_preview=BuildPiece.new()
		build_preview.configure(row.duplicate(true),true)
		add_child(build_preview)
		build_preview_signature=signature
	build_preview.global_position=owner.to_global(Building.position_of(row))
	build_preview.show_valid(build_candidate.reason.is_empty())
	build_preview.show()

func refresh_chassis_preview()->void:
	build_candidate={"reason":"Mire em solo livre."}
	var origin:Vector3=player.view.global_position
	var ray:=PhysicsRayQueryParameters3D.create(origin,origin-player.view.global_transform.basis.z*Building.REACH,1,[player.get_rid()])
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		if is_instance_valid(chassis_preview): chassis_preview.hide()
		return
	var at:Vector3=hit.position
	var yaw:float=build_turn*PI*0.5
	var reason:String=fleet.placement_reason(at,yaw)
	if inventory.amount("vehicle_chassis")==0: reason="Chassi ausente na mochila."
	build_candidate={"reason":reason,"at":at,"yaw":yaw}
	if not is_instance_valid(chassis_preview):
		chassis_preview=Node3D.new()
		add_child(chassis_preview)
		var model:=ChassisModel.attach(chassis_preview,VehicleData.model_path("sedan_0"),Vector3.ZERO,4.2,true)
		model.rotation.y=PI
		for mesh:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			mesh.visible=mesh.name=="Body"
			var mat:=StandardMaterial3D.new()
			mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			mesh.material_override=mat
	chassis_preview.position=at
	chassis_preview.rotation.y=yaw
	for mesh:MeshInstance3D in chassis_preview.find_children("*","MeshInstance3D",true,false):
		mesh.material_override.albedo_color=Color(0.4,0.9,0.55,0.55) if reason=="" else Color(0.9,0.3,0.25,0.55)
	chassis_preview.show()

func confirm_build()->bool:
	if build_kind.is_empty() or not player.active:
		return false
	if build_kind=="vehicle_chassis":
		refresh_chassis_preview()
		if build_candidate.reason!="":
			hud.notice(build_candidate.reason)
			return false
		var id:String=fleet.place_chassis(build_candidate.at,build_candidate.yaw,inventory)
		if id=="": return false
		cancel_build()
		sync_equipment()
		hud.notice("Chassi construído. Instale componentes pelo menu ou pela mira.")
		return true
	refresh_build_preview()
	if not is_instance_valid(build_owner) or not build_candidate.get("reason","").is_empty():
		hud.notice(build_candidate.get("reason","Posição inválida."))
		return false
	var moving:=not move_id.is_empty()
	var ok:bool=build_owner.move_build(move_id,build_candidate.row) if moving else build_owner.place_build(build_candidate.row,inventory)
	if ok:
		audio.effect("impact")
		noise_timer=0.8
		sync_equipment()
		hud.notice("Peça reposicionada." if moving else "Peça construída.")
		if moving:
			cancel_build()
		else:
			refresh_build_preview()
	else:
		hud.notice("Não foi possível construir; posição ou materiais mudaram.")
	return ok

func manage_structure()->void:
	if not service_job.is_empty(): return
	if not player.active or not build_kind.is_empty():
		return
	if driver_id!="":
		var car:Node3D=fleet.cars[driver_id]
		var ok:bool=car.toggle_engine()
		if ok and car.running:
			audio.vehicle_start()
		hud.notice(("Motor ligado." if car.running else "Motor desligado.") if ok else "Falha na partida: "+car.warning())
		return
	var target:Node3D=interaction_target()
	if not is_instance_valid(target):
		return
	if target.get_meta("action","") in ["salvage","prop_salvage","donor_salvage"]:
		open_salvage(stream.region_for_target(target),str(target.get_meta("target_id")))
		return
	if target.get_meta("action","")=="vehicle":
		open_vehicle_service(str(target.get_meta("target_id")), "doors" if aimed_vehicle_part(target)=="doors" else "")
		return
	if target.has_meta("industry_id") and not target.has_meta("build_id"):
		open_industry(stream.region_for_target(target),str(target.get_meta("industry_id")))
		return
	if not target.has_meta("build_id"):
		return
	var owner:Node3D=stream.region_for_target(target)
	var id:String=target.get_meta("build_id")
	if owner==null or not owner.buildings.has(id):
		return
	management_owner=owner
	management_id=id
	hud.open_structure(owner.buildings[id],owner.can_remove_build(id))
	set_active(false)

func structure_action(action:String)->void:
	if hud.selected_panel!="structure" or not is_instance_valid(management_owner) or not management_owner.buildings.has(management_id):
		return
	var owner:=management_owner
	var id:=management_id
	var row:Dictionary=owner.buildings[id]
	match action:
		"repair":
			hud.notice("Reparo concluído." if owner.repair_build(id,inventory) else "Requer madeira e uma peça danificada.")
			hud.open_structure(row,owner.can_remove_build(id))
		"demolish":
			if owner.demolish_build(id,inventory):
				hud.close()
				set_active(true)
				hud.notice("Desmontado. Parte dos recursos recuperada.")
			else:
				hud.notice("Esvazie o recipiente, libere espaço ou remova peças dependentes.")
		"move":
			if row.kind not in Building.FURNITURE or not owner.can_remove_build(id):
				return
			cancel_build()
			build_kind=row.kind
			build_turn=int(row.turn)
			move_id=id
			move_coord=owner.coord
			hud.close()
			set_active(true)
	sync_equipment()

func soil_point()->Vector3:
	if player.swimming or player.underwater:
		return Vector3.INF
	var start:Vector3=player.view.global_position
	var ray:=PhysicsRayQueryParameters3D.create(start,start-player.view.global_transform.basis.z*3.5,1,[player.get_rid()])
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or hit.normal.y<0.7:
		return Vector3.INF
	var at:Vector3=hit.position
	if absf(at.y-stream.profile.height_at(at.x,at.z))>0.12:
		return Vector3.INF
	return at

func prepare_soil()->bool:
	var at:=soil_point()
	if not at.is_finite():
		return false
	var owner:Node3D=stream.regions.get(Layout.coord_for(at.x,at.z))
	if owner==null or equipment.hand!="hoe":
		return false
	var cell:=Farm.cell_at(owner.to_local(at))
	var trial:Dictionary=owner.soil_candidate(cell)
	var ok:bool=trial.reason.is_empty() and owner.prepare_soil(cell,inventory,elapsed,equipment.active_index(inventory,"hoe"))
	hud.notice("Solo preparado." if ok else ("Enxada indisponível." if trial.reason.is_empty() else trial.reason))
	sync_equipment()
	return ok

func farm_action(action:String)->void:
	if hud.selected_panel!="farm" or not is_instance_valid(farm_owner) or not farm_owner.plots.has(farm_id):
		return
	var row:Dictionary=farm_owner.plots[farm_id]
	var ok:=false
	if action.begins_with("plant:"):
		ok=Farm.plant(row,action.substr(6),inventory)
	else:
		match action:
			"water": ok=Farm.water(row,inventory)
			"compost": ok=Farm.compost(row,inventory)
			"harvest": ok=Farm.harvest(row,inventory)
			"remove":
				if farm_owner.remove_empty_plot(farm_id):
					hud.close()
					set_active(true)
					return
	farm_owner.plot_nodes[farm_id].refresh()
	sync_equipment()
	hud.open_farm(row,inventory)
	hud.notice("Cultivo atualizado." if ok else "Requisitos não satisfeitos ou mochila cheia.")

func fish_point()->Vector3:
	if player.swimming or player.underwater:
		return Vector3.INF
	var start:Vector3=player.view.global_position
	var direction:Vector3=-player.view.global_transform.basis.z
	if direction.y>=-0.04:
		return Vector3.INF
	var dist:float=(Terrain.WATER_Y-start.y)/direction.y
	if dist<0.7 or dist>9.0:
		return Vector3.INF
	var point:=start+direction*dist
	if stream.profile.water_depth(point.x,point.z)<0.42:
		return Vector3.INF
	var ray:=PhysicsRayQueryParameters3D.create(start,point,1,[player.get_rid()])
	return point if get_world_3d().direct_space_state.intersect_ray(ray).is_empty() else Vector3.INF

func start_fishing()->bool:
	var point:=fish_point()
	if not point.is_finite() or equipment.hand!="rod" or equipment.active_index(inventory,"rod")<0:
		return false
	var owner:Node3D=stream.regions.get(Layout.coord_for(point.x,point.z))
	if owner==null or not Fish.available(owner.fish_cells,Fish.key(owner.to_local(point)),elapsed):
		hud.notice("Trecho sem peixes disponíveis. Tente outra margem.")
		return false
	fish_at=point
	fish_origin=player.global_position
	fish_timer=8.0
	fish_marker=MeshInstance3D.new()
	var sphere:=SphereMesh.new()
	sphere.radius=0.075
	sphere.height=0.15
	fish_marker.mesh=sphere
	var color:=StandardMaterial3D.new()
	color.albedo_color=Color("#d45e39")
	fish_marker.material_override=color
	add_child(fish_marker)
	fish_marker.global_position=point+Vector3.UP*0.04
	hud.notice("Linha lançada. Aguarde a fisgada.")
	return true

func step_fishing(dt:float)->void:
	if not fish_at.is_finite():
		return
	if not player.active or player.swimming or equipment.hand!="rod" or player.global_position.distance_to(fish_origin)>1.6 or equipment.active_index(inventory,"rod")<0:
		cancel_fishing()
		return
	fish_timer=maxf(0.0,fish_timer-dt)
	if is_instance_valid(fish_marker):
		fish_marker.global_position.y=fish_at.y+0.04+sin(elapsed*5.0)*(0.025 if fish_timer>0 else 0.11)

func finish_fishing()->bool:
	if not fish_at.is_finite() or fish_timer>0.0 or equipment.hand!="rod" or player.global_position.distance_to(fish_origin)>1.6:
		return false
	var owner:Node3D=stream.regions.get(Layout.coord_for(fish_at.x,fish_at.z))
	var slot:=equipment.active_index(inventory,"rod")
	if owner==null or slot<0:
		cancel_fishing()
		return false
	if not Fish.catch_fish(owner.fish_cells,Fish.key(owner.to_local(fish_at)),elapsed,inventory):
		hud.notice("Mochila cheia ou estoque esgotado.")
		return false
	inventory.wear(slot,4)
	cancel_fishing()
	sync_equipment()
	hud.notice("Peixe recolhido. Prepare na cozinha de campo.")
	return true

func cancel_fishing()->void:
	fish_at=Vector3.INF
	fish_timer=0.0
	if is_instance_valid(fish_marker):
		fish_marker.queue_free()
	fish_marker=null

func open_industry(owner:Node3D,id:String)->void:
	if not is_instance_valid(owner) or not owner.machines.has(id):
		return
	industry_owner=owner
	industry_id=id
	migrate_legacy_foundry()
	Machine.step(owner.machines[id],elapsed)
	refresh_industry()
	set_active(false)

func refresh_industry()->void:
	hud.open_industry(industry_owner.machines[industry_id],inventory,industry_owner.machine_links(industry_id),elapsed,int(industry_owner.network.repeat.get(industry_id,0)),industry_owner.network_status(industry_id))

func industry_action(action:String,args:Dictionary)->void:
	if hud.selected_panel!="industry" or not is_instance_valid(industry_owner) or not industry_owner.machines.has(industry_id):
		return
	var row:Dictionary=industry_owner.machines[industry_id]
	var ok:bool=false
	var item:String=str(args.get("item",""))
	var qty:int=int(args.get("qty",0))
	match action:
		"repeat":
			var count:=int(args.get("count",0))
			if count>=-1 and count<=999:
				if count==0:
					industry_owner.network.repeat.erase(industry_id)
				else:
					industry_owner.network.repeat[industry_id]=count
				ok=true
		"select":
			ok=Machine.select(row,str(args.get("recipe","")))
		"start":
			ok=Machine.start(row,elapsed)
		"cancel":
			ok=Machine.cancel(row)
			if ok:
				industry_owner.network.repeat.erase(industry_id)
		"deposit":
			ok=Machine.deposit(row,inventory,item,qty)
		"deposit_slot":
			var target:String=str(args.get("target",""))
			if target==item:
				ok=Machine.deposit_slot(row,inventory,int(args.get("source",-1)),item,qty)
				if ok and row.kind=="furnace" and Machine.can_start(row):
					Machine.start(row,elapsed)
		"withdraw":
			ok=Machine.withdraw(row,inventory,str(args.get("buffer","")),item,qty)
		"transfer":
			ok=industry_owner.transfer_machine(industry_id,str(args.get("dest","")),item,qty)
	hud.notice("Operação concluída." if ok else "Operação indisponível: verifique material, espaço ou processo.")
	sync_equipment()
	refresh_industry()


func open_network(owner:Node3D,id:String)->void:
	if not is_instance_valid(owner) or not owner.network.devices.has(id):
		return
	network_owner=owner
	network_id=id
	hud.open_network(owner.network.devices[id],owner.network_view(id),inventory)
	set_active(false)

func network_action(action:String,args:Dictionary)->void:
	if hud.selected_panel!="network" or not is_instance_valid(network_owner) or not network_owner.network.devices.has(network_id):
		return
	var ok:bool=network_owner.network_command(network_id,action,args,inventory)
	if ok and action in ["toggle","source","dest"]:
		network_owner.refresh_network_visuals()
	hud.notice("Rede atualizada." if ok else "Operação indisponível.")
	sync_equipment()
	hud.open_network(network_owner.network.devices[network_id],network_owner.network_view(network_id),inventory)


func enter_vehicle(id:String)->bool:
	if driver_id!="" or not fleet.cars.has(id) or needs.hp<=0:
		return false
	var car:Node3D=fleet.cars[id]
	if car.record.components.chassis<=0.0:
		hud.notice("Carcaça destruída. Use H para desmontar.")
		return false
	if player.position.distance_to(car.position)>6.0:
		return false
	cancel_fishing()
	cancel_build()
	for part in car.opened.keys():
		if car.opened[part]: car.toggle_panel(part)
	driver_id=id
	player.set_driving(car,true)
	player.position=car.position
	player.rotation.y=car.rotation.y
	current_target=null
	hud.close()
	set_active(true)
	hud.notice("H para ligar o motor. "+car.warning())
	return true

func exit_vehicle()->bool:
	if driver_id=="":
		return false
	var car:Node3D=fleet.cars[driver_id]
	if absf(car.speed)>0.7:
		hud.notice("Freie antes de sair.")
		return false
	var at:Vector3=car.exit_point()
	if not at.is_finite():
		hud.notice("Não há desembarque seguro deste lado.")
		return false
	car.stop()
	car.speed=0.0
	car.capture()
	driver_id=""
	player.position=at
	player.set_driving(car,false)
	hud.notice("Veículo estacionado.")
	return true

func open_vehicle_service(id:String,key:String="")->void:
	if not service_job.is_empty(): return
	if driver_id!="" or not fleet.cars.has(id):
		return
	vehicle_service_id=id
	hud.vehicle_tool_ready=salvage_tool_ready()
	hud.vehicle_replay_available=not fleet.cars[id].last_service.is_empty()
	if key!="":
		hud.open_vehicle_component(fleet.records[id],fleet.cargo[id],inventory,key)
	else:
		hud.open_vehicle(fleet.records[id],fleet.cargo[id],inventory,0)
	set_active(false)

func open_vehicle_cargo(id:String)->void:
	if fleet.cars.has(id) and VehicleData.Fire.burning(fleet.records[id]):
		hud.notice("Não abra o porta-malas enquanto o veículo estiver em chamas.")
		return
	if not fleet.cars.has(id) or absf(fleet.cars[id].speed)>0.5:
		hud.notice("Pare para acessar o porta-malas.")
		return
	fleet.cars[id].speed=0.0
	vehicle_storage_id=id
	storage_owner=null
	storage_id=""
	refresh_storage()
	set_active(false)

func vehicle_action(action:String,key:String)->void:
	if hud.selected_panel!="vehicle" or not fleet.cars.has(vehicle_service_id) or driver_id!="":
		return
	var id:String=vehicle_service_id
	var car:Node3D=fleet.cars[id]
	if action=="equip_salvage":
		if equip_salvage_tool():
			if hud.vehicle_focus!="": hud.open_vehicle_component(car.record,fleet.cargo[id],inventory,hud.vehicle_focus)
			else: hud.open_vehicle(car.record,fleet.cargo[id],inventory)
		return
	if action in ["strip_ground","strip","recover_part","scrap","unmount"] and not salvage_tool_ready():
		hud.notice("Equipe a chave de desmontagem antes de retirar peças.")
		return
	if VehicleData.Fire.burning(car.record):
		if action!="extinguish": return
		if player.position.distance_to(car.position)>5.5:
			hud.notice("Aproxime-se para usar o extintor.")
			return
		if VehicleData.service(car.record,fleet.cargo[id],inventory,"extinguish"):
			car.refresh_fire()
			sync_equipment()
			hud.close()
			set_active(true)
			hud.notice("Incêndio apagado. Carcaça liberada para desmontagem.")
		else:
			hud.notice("Necessário um extintor e espaço para o cilindro recuperado.")
		return
	if action=="replay_service":
		if car.replay_service_visual():
			hud.close()
			set_active(true)
			hud.notice("Visualização do último serviço; nenhum material consumido.")
		return
	if action=="enter":
		enter_vehicle(id)
		return
	if action=="cargo":
		open_vehicle_cargo(id)
		return
	if action=="open_panel":
		if fleet.cars[id].toggle_panel(key):
			hud.close()
			set_active(true)
		return
	if action=="strip_ground":
		if fleet.strip_to_ground(id,key):
			wear_salvage_tool()
			hud.close()
			set_active(true)
			player.animate_attack(false)
			audio.effect("impact")
			hud.notice("Peça retirada. Recolha o material no chão.")
		else:
			hud.notice("Sem espaço seguro no chão ou peça já retirada.")
		return
	if action in ["repair","replace","replace_panel","upgrade","finish","recover_part","install_used"]:
		begin_vehicle_work(car,action,key)
		return
	var row:Dictionary=fleet.records[id]
	var ok:bool=VehicleData.service(row,fleet.cargo[id],inventory,action,key)
	if ok:
		if action in ["strip","scrap","unmount"]: wear_salvage_tool()
		sync_equipment()
		if row.scrapped:
			fleet.reconcile()
			hud.close()
			set_active(true)
			hud.notice("Veículo desmontado definitivamente.")
			return
		fleet.cars[id].refresh_module()
		fleet.cars[id].refresh_parts()
		if hud.vehicle_focus!="": hud.open_vehicle_component(row,fleet.cargo[id],inventory,hud.vehicle_focus)
		else: hud.open_vehicle(row,fleet.cargo[id],inventory)
	hud.notice("Serviço concluído." if ok else "Serviço recusado; confira peças, espaço e estado.")

func begin_vehicle_work(car:Node3D,action:String,key:String)->void:
	if not service_job.is_empty() or player.position.distance_to(car.position)>5.5 or needs.hp<=0.0: return
	if not VehicleData.service(car.record,fleet.cargo[car.id],inventory,action,key,false):
		hud.notice("Confira peças, espaço e estado.")
		return
	var part:String=VehicleData.part_key(key)
	var duration:float=2.4 if action=="repair" else 3.2
	var title:String="Reparando" if action=="repair" else ("Retirando" if action=="recover_part" else ("Aplicando revestimento" if action=="finish" else "Instalando"))
	if VehicleData.Mechanics.COMPONENT_KEYS.has(part):
		title+=" "+VehicleData.component_name(part).to_lower()
	elif VehicleData.Upgrades.DEFINITIONS.has(key): title+=" "+VehicleData.Upgrades.DEFINITIONS[key].name.to_lower()
	elif key in ["hood","tailgate"]: title+=" "+("capô" if key=="hood" else "tampa traseira")
	if ((action in ["repair","replace","recover_part","install_used"] and part in ["engine","battery","radiator"]) or (action=="upgrade" and key in ["engine_tune","eco_kit"])) and not car.opened.get("Hood",false):
		car.toggle_panel("Hood")
	service_job={"id":car.id,"action":action,"key":key,"duration":duration,"time":0.0,"hp":needs.hp,"tab":hud.vehicle_tab,"focus":hud.vehicle_focus,"committed":false,"title":title,"sound":-1}
	hud.close()
	set_active(true)
	service_performance=RepairPerformance.new()
	add_child(service_performance)
	service_performance.setup(player,car,part,action)
	if is_instance_valid(touch): touch.set_enabled(false)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	hud.show_service_progress(title+" · Esc cancela",0.0)

func step_vehicle_work(dt:float)->void:
	if service_job.is_empty(): return
	var id:String=service_job.id
	var car:Node3D=fleet.cars.get(id)
	if not is_instance_valid(car) or needs.hp<service_job.hp or player.position.distance_to(car.position)>5.5:
		cancel_vehicle_work(false)
		return
	if VehicleData.Fire.burning(car.record) or (car.record.components.chassis<=0.0 and service_job.action!="recover_part"):
		cancel_vehicle_work(false)
		return
	service_job.time+=dt
	if not service_job.committed:
		service_performance.pose(service_job.time)
		var beat:int=floori(service_job.time/0.6)
		if beat!=service_job.sound:
			service_job.sound=beat
			audio.effect("impact")
			noise_timer=maxf(noise_timer,0.5)
		hud.show_service_progress(service_job.title+" · Esc cancela",service_job.time/service_job.duration)
		if service_job.time>=service_job.duration:
			# Recheck inventory and car state at commit; unfinished service
			# never consumes a part or modifies the authoritative save.
			if (service_job.action=="recover_part" and not salvage_tool_ready()) or not VehicleData.service(car.record,fleet.cargo[id],inventory,service_job.action,service_job.key):
				cancel_vehicle_work()
				return
			service_job.committed=true
			if service_job.action=="recover_part": wear_salvage_tool()
			car.refresh_parts()
			if service_job.action=="install_used":
				car.play_service_visual("replace",VehicleData.part_key(service_job.key))
			else:
				car.play_service_visual(service_job.action,service_job.key)
			sync_equipment()
			hud.show_service_progress("Serviço concluído",1.0)
	elif service_job.time>=service_job.duration+0.8:
		cancel_vehicle_work(true)

func cancel_vehicle_work(reopen:bool=true)->void:
	if service_job.is_empty(): return
	var job:=service_job
	service_job={}
	if is_instance_valid(service_performance):
		service_performance.release()
		service_performance=null
	hud.hide_service_progress()
	var car:Node3D=fleet.cars.get(job.id)
	if reopen and is_instance_valid(car) and needs.hp>0.0:
		vehicle_service_id=job.id
		hud.vehicle_replay_available=not car.last_service.is_empty()
		if job.focus!="":
			hud.open_vehicle_component(car.record,fleet.cargo[job.id],inventory,job.focus)
		else:
			hud.open_vehicle(car.record,fleet.cargo[job.id],inventory,job.tab)
		set_active(false)
	else:
		set_active(needs.hp>0.0)
	hud.notice("Serviço concluído." if job.committed else "Serviço interrompido. Nenhum material consumido.")

func rest_in_vehicle()->void:
	# Same sleep clock and costs as a stationary bed.
	if fleet.fire_near(player.position):
		hud.notice("Incêndio próximo. Não é seguro descansar.")
		return
	if region.threat_near(player.global_position,14.0):
		hud.notice("Não é seguro descansar com uma ameaça por perto.")
		return
	if not needs.rest():
		hud.notice("Não é necessário descansar ou faltam suprimentos.")
		return
	elapsed+=60.0
	fleet.step_fire(60.0,player.position)
	stream.step_ecology(elapsed)
	var conditions:Dictionary=stream.weather.duplicate()
	conditions.sheltered=true
	needs.advance(60.0,false,conditions)
	foundry.step(60.0)
	kitchen.step(60.0)
	stream.update_light(elapsed)
	hud.notice("Você descansou por duas horas na cama móvel.")
