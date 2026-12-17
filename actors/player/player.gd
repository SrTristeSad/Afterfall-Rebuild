extends CharacterBody3D
const Movement = preload("res://actors/player/movement.gd")
const Model = preload("res://components/model_fit.gd")
const Terrain=preload("res://systems/world/terrain.gd")
var movement := Movement.new()
var view: Node3D
var camera: Camera3D
var arm: SpringArm3D
var model: Node3D
var animation: AnimationPlayer
var third_person: bool = false
var driving:bool=false
var vehicle_third:bool=true
var vehicle_height:float=1.55
var active: bool = true
var servicing:bool=false
var pitch: float = -0.08
var speed: float = 4.2
var touch_vector := Vector2.ZERO
var terrain: RefCounted
var is_exerting: bool = false
var swimming: bool = false
var underwater:bool=false
var crouching:bool=false
var stamina_factor:float=1.0
var capsule_shape:CapsuleShape3D
var body_collision:CollisionShape3D
var noise_radius:float=0.0
var axe_visual: Node3D
var wrench_visual: Node3D
var wrench_first:Node3D
var pack_visual: Node3D
var equipped_hand: String=""
var equipped_pack: String=""
var equipped_torso:String=""
var torso_visual:Node3D
var attack_animation_timer:float=0.0
const Catalog=preload("res://data/item_catalog.gd")
const Hands=preload("res://actors/player/first_person_hands.gd")
var right_anchor:Node3D
var left_anchor:Node3D
var right_view:Node3D
var left_view:Node3D
var held_first:Node3D
var held_third:Node3D
var support_third:Node3D
var held_key:String="~"
var support_key:String="~"
var swing_left:bool=false
var using_item:bool=false

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	var col := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule_shape=capsule
	body_collision=col
	capsule.height = 1.76
	capsule.radius = 0.36
	col.shape = capsule
	col.position.y = 0.88
	add_child(col)
	view = Node3D.new()
	view.position.y = 1.60
	add_child(view)
	camera = Camera3D.new()
	camera.fov = 78.0
	camera.near = 0.08
	camera.far = 260.0
	view.add_child(camera)
	camera.current = true
	wrench_first=Model.attach(camera,"res://assets/items/salvage_wrench.tscn",Vector3(0.27,-0.23,-0.54),0.27,true)
	wrench_first.rotation=Vector3(-0.65,0.2,-0.32)
	wrench_first.hide()
	wrench_first.reparent(camera,false)
	# The separate camera-space rigs do not affect player collision or targeting.
	arm = SpringArm3D.new()
	arm.spring_length = 3.4
	arm.collision_mask = 1
	arm.margin = 0.12
	view.add_child(arm)
	model = Model.attach(self, "res://assets/characters/modular/Survivor.glb", Vector3.ZERO, 1.76)
	if model != null:
		model.rotation.y = PI
		var skeletons:=model.find_children("*","Skeleton3D",true,false)
		if not skeletons.is_empty():
			var skeleton:Skeleton3D=skeletons[0]
			if skeleton.find_bone("Wrist.R")>=0:
				var anchor:=BoneAttachment3D.new()
				anchor.bone_name="Wrist.R"
				skeleton.add_child(anchor)
				right_anchor=anchor
				axe_visual=Model.attach(anchor,"res://assets/survival/Axe.fbx",Vector3.ZERO,0.55)
				axe_visual.hide()
				wrench_visual=Model.attach(anchor,"res://assets/items/salvage_wrench.tscn",Vector3.ZERO,0.32,true)
				wrench_visual.hide()
			if skeleton.find_bone("Wrist.L")>=0:
				left_anchor=BoneAttachment3D.new()
				left_anchor.bone_name="Wrist.L"
				skeleton.add_child(left_anchor)
		model.hide()
		var players := model.find_children("*", "AnimationPlayer", true, false)
		if not players.is_empty():
			animation = players[0] as AnimationPlayer
			for key in animation.get_animation_list():
				if str(key).get_file() in ["Idle", "Walk", "Run", "Duck", "DuckWalk"]:
					animation.get_animation(key).loop_mode = Animation.LOOP_LINEAR
			play_animation("Idle")
	update_hands("","")
	update_wrench_view()

func set_equipment(hand: String,pack: String,torso: String="",held:String="~",support:String="") -> void:
	equipped_hand=hand
	update_hands(hand if held=="~" else held,support)
	if is_instance_valid(axe_visual):
		axe_visual.visible=hand=="axe" and not servicing
	if is_instance_valid(wrench_visual):
		wrench_visual.visible=hand=="salvage_wrench" and not servicing
	update_wrench_view()
	set_torso(torso)
	if equipped_pack==pack:
		return
	equipped_pack=pack
	if is_instance_valid(pack_visual):
		pack_visual.queue_free()
		pack_visual=null
	if pack!="" and model!=null:
		var skeletons:=model.find_children("*","Skeleton3D",true,false)
		if not skeletons.is_empty():
			var skeleton: Skeleton3D=skeletons[0]
			var bone:=skeleton.find_bone("Torso")
			if bone>=0:
				# Attach at the animated torso while preserving world-scale prop sizing.
				var anchor:=BoneAttachment3D.new()
				anchor.bone_name="Torso"
				skeleton.add_child(anchor)
				var body_basis: Basis=model.global_transform.basis
				var desired:=Transform3D(body_basis,model.to_global(Vector3(0,0.88,-0.24)))
				var rest_world: Transform3D=skeleton.global_transform*skeleton.get_bone_global_rest(bone)
				anchor.transform=skeleton.get_bone_global_pose(bone)
				var mount:=Node3D.new()
				anchor.add_child(mount)
				mount.transform=rest_world.affine_inverse()*desired
				Model.attach(mount,"res://assets/survival/Backpack.fbx",Vector3.ZERO,0.5)
				pack_visual=anchor

func set_torso(torso: String) -> void:
	if equipped_torso==torso:
		return
	equipped_torso=torso
	if is_instance_valid(torso_visual):
		torso_visual.queue_free()
	torso_visual=null
	if torso=="" or model==null:
		return
	var skeletons:=model.find_children("*","Skeleton3D",true,false)
	if skeletons.is_empty():
		return
	var skeleton:Skeleton3D=skeletons[0]
	var bone:=skeleton.find_bone("Torso")
	if bone<0:
		return
	var anchor:=BoneAttachment3D.new()
	anchor.bone_name="Torso"
	skeleton.add_child(anchor)
	var desired:=Transform3D(model.global_transform.basis.rotated(Vector3.UP,PI),model.to_global(Vector3(0,0.82,0.19)))
	var rest_world:Transform3D=skeleton.global_transform*skeleton.get_bone_global_rest(bone)
	anchor.transform=skeleton.get_bone_global_pose(bone)
	var mount:=Node3D.new()
	anchor.add_child(mount)
	mount.transform=rest_world.affine_inverse()*desired
	Model.attach(mount,"res://assets/items/vest.tscn",Vector3.ZERO,0.48)
	torso_visual=anchor

# Restore the original glove/sleeve rig, attaching Afterfall catalogue models
# to it instead of duplicating the legacy inventory or player controller.
func prop(parent:Node3D,id:String,pos:Vector3,first:bool)->Node3D:
	if not is_instance_valid(parent) or id=="": return null
	var path:String=Catalog.definition(id).get("model","")
	if path=="" or not ResourceLoader.exists(path): return null
	var tall:bool=id in ["axe","hoe","rod"]
	var size:float=(0.45 if first else 0.55) if tall else (0.19 if first else 0.25)
	var result:=Model.attach(parent,path,pos,size,not tall)
	if is_instance_valid(result):
		result.rotation=Vector3(-0.42,0.18,-0.32) if first else Vector3.ZERO
	return result

func remove_visual(node:Node3D)->void:
	if is_instance_valid(node):
		node.hide()
		node.queue_free()

func update_hands(main:String,support:String)->void:
	if main!=held_key:
		held_key=main
		remove_visual(right_view)
		remove_visual(held_third)
		right_view=Hands.new()
		camera.add_child(right_view)
		right_view.position=Vector3(0.23,-0.29,-0.59)
		right_view.configure("resource:"+main,Vector3.ZERO)
		# The independent support rig below owns the left arm.
		right_view.left_arm.hide()
		right_view.left_cuff.hide()
		right_view.left_hand.hide()
		held_first=prop(right_view,main,Vector3(0,-0.01,-0.04),true) if main!="salvage_wrench" else null
		held_third=prop(right_anchor,main,Vector3.ZERO,false) if main not in ["axe","salvage_wrench"] else null
	if support!=support_key:
		support_key=support
		remove_visual(left_view)
		remove_visual(support_third)
		left_view=Hands.new()
		camera.add_child(left_view)
		left_view.position=Vector3(-0.23,-0.29,-0.59)
		left_view.configure_support(Vector3.ZERO)
		prop(left_view,support,Vector3(0,-0.01,-0.04),true)
		support_third=prop(left_anchor,support,Vector3.ZERO,false)

func animate_use()->void:
	using_item=true
	swing_left=false
	attack_animation_timer=0.55

func animate_attack(axe: bool,support:bool=false) -> void:
	using_item=false
	swing_left=support
	attack_animation_timer=0.55
	play_animation("SwordSlash" if axe else "Punch")

var look_sensitivity:float=1.0

func look(relative: Vector2) -> void:
	if driving:
		return
	rotate_y(-relative.x * 0.0027 * look_sensitivity)
	pitch = clampf(pitch-relative.y * 0.0027 * look_sensitivity, -1.35, 1.35)
	view.rotation.x = pitch

func set_driving(car:Node3D,enabled:bool)->void:
	driving=enabled
	velocity=Vector3.ZERO
	swimming=false
	underwater=false
	crouching=false
	is_exerting=false
	capsule_shape.height=1.76
	body_collision.position.y=0.88
	collision_layer=0 if enabled else 4
	collision_mask=0 if enabled else 1
	if enabled:
		arm.add_excluded_object(car.get_rid())
		vehicle_height=car.dimensions.y
	else:
		arm.remove_excluded_object(car.get_rid())
	apply_camera_mode()

func update_wrench_view()->void:
	var first:bool=not third_person and not driving and not servicing
	for node in [right_view,left_view]:
		if is_instance_valid(node): node.visible=first
	if is_instance_valid(wrench_first):
		wrench_first.visible=held_key=="salvage_wrench" and first
	for node in [held_third,support_third]:
		if is_instance_valid(node): node.visible=not servicing
	if is_instance_valid(axe_visual): axe_visual.visible=equipped_hand=="axe" and not servicing
	if is_instance_valid(wrench_visual): wrench_visual.visible=equipped_hand=="salvage_wrench" and not servicing

func update_hand_motion()->void:
	if not is_instance_valid(right_view) or not is_instance_valid(left_view): return
	var arc:float=sin(PI*clampf(attack_animation_timer/0.55,0.0,1.0))
	var stride:float=sin(Time.get_ticks_msec()*0.009)*minf(Vector2(velocity.x,velocity.z).length()*0.004,0.035)
	right_view.position=Vector3(0.23,-0.29+stride,-0.59)
	left_view.position=Vector3(-0.23,-0.29-stride,-0.59)
	right_view.rotation.x=0.0
	left_view.rotation.x=0.0
	var active_view:Node3D=left_view if swing_left else right_view
	active_view.rotation.x=-arc*0.85
	active_view.position.y+=arc*(0.18 if using_item else 0.08)
	active_view.position.z-=arc*0.13
	if is_instance_valid(wrench_first):
		wrench_first.position=right_view.position+Vector3(0.04,0.06,0.05)
		wrench_first.rotation.x=-0.65+right_view.rotation.x

func apply_camera_mode()->void:
	if driving:
		var h:float=vehicle_height
		view.position=Vector3(0,h+0.55,0) if vehicle_third else Vector3(-0.30,h*0.85+0.25,-0.15)
		view.rotation.x=-0.18 if vehicle_third else -0.04
		arm.spring_length=5.5
		var destination:Node3D=arm if vehicle_third else view
		if camera.get_parent()!=destination:
			camera.reparent(destination,false)
	else:
		view.position=Vector3(0,1.60,0)
		view.rotation.x=pitch
		arm.spring_length=3.4
		var destination:Node3D=arm if third_person else view
		if camera.get_parent()!=destination:
			camera.reparent(destination,false)
	camera.position=Vector3.ZERO
	camera.rotation=Vector3.ZERO
	if model:
		model.visible=not driving and third_person
	update_wrench_view()

func toggle_camera() -> void:
	if servicing: return
	if driving:
		vehicle_third=not vehicle_third
		apply_camera_mode()
		return
	third_person = not third_person
	camera.reparent(arm if third_person else view, false)
	camera.position = Vector3.ZERO
	camera.rotation = Vector3.ZERO
	if model:
		model.visible = third_person
	update_wrench_view()

func _unhandled_input(event: InputEvent) -> void:
	if not active or servicing:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(event.relative)
	if event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.48:
		look(event.relative * 1.6)

func _physics_process(dt: float) -> void:
	if not active or driving or servicing:
		velocity = Vector3.ZERO
		return
	var direction := Input.get_vector("move_left", "move_right", "move_forward", "move_back") + touch_vector
	direction = direction.limit_length()
	var world_direction := global_transform.basis * Vector3(direction.x, 0, direction.y)
	if terrain:
		swimming = terrain.swimming(global_position + Vector3.UP * 0.88, 0.88)
	update_posture(Input.is_action_pressed("crouch") and not swimming)
	is_exerting = Input.is_action_pressed("sprint") and direction.length() > 0.1 and not crouching and not swimming and stamina_factor>0.65
	var pace := Movement.pace(speed*stamina_factor, 0, is_exerting,crouching)
	if terrain:
		pace *= terrain.movement_factor(global_position + Vector3.UP * 0.88, 0.88)
	noise_radius=(2.5 if crouching else (13.0 if is_exerting else (8.0 if swimming else 5.5))) if direction.length()>0.1 else 0.0
	var flat := Movement.horizontal(Vector2(velocity.x, velocity.z), Vector2(world_direction.x, world_direction.z), pace, is_on_floor(), dt)
	velocity.x = flat.x
	velocity.z = flat.y
	if swimming:
		movement.reset(Input.is_action_pressed("jump"))
		if Input.is_action_pressed("crouch") and not Input.is_action_pressed("jump"):
			velocity.y=move_toward(velocity.y,-2.15,dt*12.0)
		elif Input.is_action_pressed("jump"):
			velocity.y=move_toward(velocity.y,2.9 if global_position.y+0.88<Terrain.SWIM_CENTER else 0.0,dt*12.0)
		else:
			velocity.y = terrain.swim_vertical_speed(global_position + Vector3.UP * 0.88, velocity.y, dt)
	elif movement.jump_requested(Input.is_action_pressed("jump"), is_on_floor(), not crouching, dt):
		velocity.y = Movement.JUMP_SPEED
	elif not is_on_floor():
		velocity.y = maxf(-Movement.TERMINAL_SPEED, velocity.y-Movement.GRAVITY*dt)
	else:
		velocity.y = -0.2
	move_and_slide()
	underwater=terrain!=null and terrain.water_depth(global_position.x,global_position.z)>0.25 and view.global_position.y<Terrain.WATER_Y-0.04
	attack_animation_timer=maxf(0,attack_animation_timer-dt)
	update_hand_motion()
	if attack_animation_timer>0:
		return
	if swimming:
		play_animation("Walk" if direction.length() > 0.1 else "Idle")
	elif crouching:
		play_animation("DuckWalk" if direction.length()>0.1 else "Duck")
	elif not is_on_floor():
		play_animation("Jump")
	elif direction.length() > 0.1:
		play_animation("Run" if is_exerting else "Walk")
	else:
		play_animation("Idle")

func play_animation(wanted: String) -> void:
	if animation == null:
		return
	for key in animation.get_animation_list():
		if str(key).get_file() == wanted:
			if animation.current_animation != key:
				animation.play(key, 0.15)
			return

func target() -> Node3D:
	if driving:
		return null
	# Interaction ray starts at eyes even in third person; avoid through-wall selection.
	var origin := view.global_position
	var direction := -view.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 3.5, 3, [get_rid()])
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	var node := hit.collider as Node3D
	return node if node != null and node.has_meta("target_id") else null

func update_posture(want:bool) -> void:
	if want==crouching:
		return
	if not want:
		# Refuse to stand beneath an obstruction. Keep our feet fixed.
		var probe:=CapsuleShape3D.new()
		probe.height=0.70
		probe.radius=0.30
		var query:=PhysicsShapeQueryParameters3D.new()
		query.shape=probe
		query.transform=Transform3D(Basis.IDENTITY,global_position+Vector3.UP*1.46)
		query.collision_mask=1
		query.exclude=[get_rid()]
		if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
			return
	crouching=want
	capsule_shape.height=1.16 if want else 1.76
	body_collision.position.y=capsule_shape.height*0.5
	view.position.y=1.03 if want else 1.60
	# Gameplay posture remains independent of the imported animation set.
