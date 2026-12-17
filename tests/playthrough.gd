extends SceneTree
## Deterministic new-world journey: no position/needs/stock/clock injection.
## The agent walks via input, aims via the camera, interacts via HUD signals
## and advances game time only by the player's ordinary bed interaction.
const Save=preload("res://core/persistence/save_store.gd")
const Audio=preload("res://systems/audio/world_audio.gd")
const Prefs=preload("res://core/settings/preferences.gd")
const SEED=638412
var checks:int=0
var failures:int=0
var main:Node
var world:Node3D

func _initialize()->void:
	call_deferred("run")

func check(ok:bool,label:String)->bool:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: journey "+label)
	return ok

func frames(n:int)->void:
	for i in range(n):
		await physics_frame
		await process_frame

func turn(yaw:float,pitch:float=0.0)->void:
	var p:CharacterBody3D=world.player
	p.look(Vector2(-wrapf(yaw-p.rotation.y,-PI,PI),p.pitch-pitch)/(0.0027*p.look_sensitivity))

func walk(at:Vector2)->bool:
	var p:CharacterBody3D=world.player
	var arrived:=false
	for i in range(280):
		var delta:=at-Vector2(p.position.x,p.position.z)
		if delta.length()<0.22:
			arrived=true
			break
		turn(atan2(-delta.x,-delta.y))
		Input.action_press("move_forward")
		await frames(1)
	Input.action_release("move_forward")
	await frames(12)
	return check(arrived and at.distance_to(Vector2(p.position.x,p.position.z))<0.55,"walk to %s (at %s)"%[at,p.position])

func interact(id:String)->bool:
	if not world.region.targets.has(id):
		return check(false,"missing target "+id)
	var target:Node3D=world.region.targets[id]
	var point:=target.global_position
	for child in target.get_children():
		if child is CollisionShape3D:
			point=child.global_position
			break
	var delta:Vector3=point-world.player.view.global_position
	turn(atan2(-delta.x,-delta.z),atan2(delta.y,Vector2(delta.x,delta.z).length()))
	await frames(2)
	if not check(world.player.target()==target,"visible ray "+id+" (at %s, got %s)"%[world.player.position,world.player.target()]):
		return false
	world.hud.interact_requested.emit()
	await frames(2)
	return true

func eat_or_drink(id:String)->bool:
	var previous:int=world.inventory.amount(id)
	world.hud.inventory_requested.emit()
	await frames(2)
	world.hud.selected_consumption.emit(id)
	await frames(2)
	world.hud.inventory_requested.emit()
	await frames(2)
	return check(world.inventory.amount(id)==previous-1,"consume collected "+id)

func run()->void:
	var token:="%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	Save.directory="user://afterfall_journey_"+token
	Audio.prefs_path="user://afterfall_journey_audio_"+token+".cfg"
	Prefs.path="user://afterfall_journey_graphics_"+token+".cfg"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frames(3)
	main.seed_input.text=str(SEED)
	main.new_world()
	await frames(12)
	world=main.game
	if not check(world!=null and world.inventory.contents.is_empty(),"fresh world, empty backpack"):
		await finish()
		return
	if not await walk(Vector2(0,4.7)) or not await interact("casa_porta") or not check(world.region.door_open,"open real door") or not await walk(Vector2(0,-0.9)):
		await finish()
		return
	for id in ["casa_agua","casa_conserva","casa_maca"]:
		if not await interact(id):
			await finish()
			return
	check(world.inventory.amount("apple")==2 and world.inventory.amount("canned_food")==2 and world.inventory.amount("clean_water")==3,"finite house supplies collected")
	if not await walk(Vector2(0,-1.65)) or not await interact("casa_cama"):
		await finish()
		return
	# Use the ordinary two-hour rest action until food/water require attention.
	var sleep_count:=1
	for i in range(30):
		if world.elapsed>=1440.0:
			break
		if world.needs.water<45.0 and world.inventory.amount("clean_water")>0:
			if not await eat_or_drink("clean_water"):
				break
		if world.needs.food<55.0:
			var id:="apple" if world.inventory.amount("apple")>0 else "canned_food"
			if world.inventory.amount(id)>0 and not await eat_or_drink(id):
				break
		var before:float=world.elapsed
		if not await interact("casa_cama"):
			break
		if not check(world.elapsed>=before+59.9,"rest advanced game time"):
			break
		sleep_count+=1
	check(world.elapsed>=1440.0 and world.needs.hp>0,"two days survived through real bed/food/water interactions")
	check(world.inventory.amount("empty_bottle")==3-world.inventory.amount("clean_water"),"all used bottles conserved")
	# Simulate the application's lifecycle signal; no simulated player time
	# may elapse in the pause screen, and an immediate save must exist.
	main.notification(NOTIFICATION_APPLICATION_PAUSED)
	var paused_elapsed:float=world.elapsed
	await frames(10)
	check(not world.player.active and world.hud.selected_panel=="pause" and world.elapsed==paused_elapsed,"background pauses gameplay")
	check(not Save.read(SEED).is_empty(),"background saves immediately")
	var before_save:Dictionary=world.snapshot()
	world.hud.menu_requested.emit()
	await frames(4)
	check(main.game==null and main.worlds.item_count==1,"exit to menu saved real world")
	main.continue_world()
	await frames(12)
	world=main.game
	if check(world!=null,"continue from menu"):
		check(world.region.door_open and not world.region.targets.has("casa_maca") and not world.region.targets.has("casa_conserva") and not world.region.targets.has("casa_agua"),"collected supplies and door persist")
		check(world.inventory.contents==before_save.inventory and world.elapsed>=float(before_save.elapsed) and world.elapsed-float(before_save.elapsed)<2.0,"inventory and clock persisted")
		print("Journey: %.2f seconds game time, %d rests, %.1f HP, %.1f food, %.1f water."%[world.elapsed,sleep_count,world.needs.hp,world.needs.food,world.needs.water])
		# Scarcity is enforced rather than permitting unlimited rest.
		for i in range(5):
			if world.needs.water<10.0:
				break
			if not await interact("casa_cama"):
				break
		check(world.needs.water<10.0 and world.inventory.amount("clean_water")==0,"collected water eventually exhausted")
		var scarce:float=world.elapsed
		if await interact("casa_cama"):
			check(world.elapsed-scarce<1.0 and world.needs.hp>0.0,"rest refused when supplies are insufficient")
	await finish()

func finish()->void:
	if is_instance_valid(main):
		if is_instance_valid(world):
			world.audio.shutdown()
		main.queue_free()
	main=null
	world=null
	await frames(12)
	# Fixed-fps deliberately runs faster than wall time; give Godot's audio
	# mixer time to release stopped Ogg playback before terminating the process.
	OS.delay_msec(150)
	await frames(12)
	var directory:=DirAccess.open(Save.directory)
	if directory:
		for file in directory.get_files():
			DirAccess.remove_absolute(Save.directory.path_join(file))
		DirAccess.remove_absolute(Save.directory)
	DirAccess.remove_absolute(Audio.prefs_path)
	DirAccess.remove_absolute(Prefs.path)
	print("Afterfall journey: %d verificações, %d falhas."%[checks,failures])
	call_deferred("quit",1 if failures else 0)
