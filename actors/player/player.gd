extends CharacterBody3D
const Movement = preload("res://actors/player/movement.gd")
const Model = preload("res://components/model_fit.gd")
var movement := Movement.new()
var view: Node3D
var camera: Camera3D
var arm: SpringArm3D
var model: Node3D
var animation: AnimationPlayer
var third_person: bool = false
var active: bool = true
var pitch: float = -0.08
var speed: float = 4.2
var touch_vector := Vector2.ZERO
var terrain: RefCounted
var is_exerting: bool = false
var swimming: bool = false

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	var col := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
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
	arm = SpringArm3D.new()
	arm.spring_length = 3.4
	arm.collision_mask = 1
	arm.margin = 0.12
	view.add_child(arm)
	model = Model.attach(self, "res://assets/characters/Characters_Sam.gltf", Vector3.ZERO, 1.76)
	if model != null:
		model.rotation.y = PI
		model.hide()
		var players := model.find_children("*", "AnimationPlayer", true, false)
		if not players.is_empty():
			animation = players[0] as AnimationPlayer
			for key in animation.get_animation_list():
				if str(key).get_file() in ["Idle", "Walk", "Run", "Jump_Idle"]:
					animation.get_animation(key).loop_mode = Animation.LOOP_LINEAR
			play_animation("Idle")

func look(relative: Vector2) -> void:
	rotate_y(-relative.x * 0.0027)
	pitch = clampf(pitch-relative.y * 0.0027, -1.35, 1.35)
	view.rotation.x = pitch

func toggle_camera() -> void:
	third_person = not third_person
	camera.reparent(arm if third_person else view, false)
	camera.position = Vector3.ZERO
	camera.rotation = Vector3.ZERO
	if model:
		model.visible = third_person

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(event.relative)
	if event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.48:
		look(event.relative * 1.6)

func _physics_process(dt: float) -> void:
	if not active:
		velocity = Vector3.ZERO
		return
	var direction := Input.get_vector("move_left", "move_right", "move_forward", "move_back") + touch_vector
	direction = direction.limit_length()
	var world_direction := global_transform.basis * Vector3(direction.x, 0, direction.y)
	is_exerting = Input.is_action_pressed("sprint") and direction.length() > 0.1
	var pace := Movement.pace(speed, 0, is_exerting)
	if terrain:
		pace *= terrain.movement_factor(global_position + Vector3.UP * 0.88, 0.88)
		swimming = terrain.swimming(global_position + Vector3.UP * 0.88, 0.88)
	var flat := Movement.horizontal(Vector2(velocity.x, velocity.z), Vector2(world_direction.x, world_direction.z), pace, is_on_floor(), dt)
	velocity.x = flat.x
	velocity.z = flat.y
	if swimming:
		movement.reset(Input.is_action_pressed("jump"))
		velocity.y = terrain.swim_vertical_speed(global_position + Vector3.UP * 0.88, velocity.y, dt)
	elif movement.jump_requested(Input.is_action_pressed("jump"), is_on_floor(), true, dt):
		velocity.y = Movement.JUMP_SPEED
	elif not is_on_floor():
		velocity.y = maxf(-Movement.TERMINAL_SPEED, velocity.y-Movement.GRAVITY*dt)
	else:
		velocity.y = -0.2
	move_and_slide()
	if swimming:
		play_animation("Walk" if direction.length() > 0.1 else "Idle")
	elif not is_on_floor():
		play_animation("Jump_Idle")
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
