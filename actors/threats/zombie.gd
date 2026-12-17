extends CharacterBody3D
## An isolated, finite regional threat. Sight is blocked by solid scenery.
const Model=preload("res://components/model_fit.gd")
const MAX_HP:=54
const CONTACT_DAMAGE:=9
const NOTICE_RANGE:=14.0
const GIVE_UP_RANGE:=24.0
const STRIKE_RANGE:=1.45
const MEMORY:=4.0
const FIELD_DOT:=0.25
const INVESTIGATE_SECONDS:=3.5
const Terrain=preload("res://systems/world/terrain.gd")
var variant:int=0
var hp:int=MAX_HP
var home:=Vector3.ZERO
var last_seen:=Vector3.ZERO
var memory:float=0.0
var cooldown:float=0.0
var hit_timer:float=0.0
var animation:AnimationPlayer
var mode:String="idle"
var dirty:bool=false
var investigation:float=0.0
var heard_at:=Vector3.ZERO
var detour_side:float=1.0

func _ready() -> void:
	collision_layer=1
	collision_mask=5
	var col:=CollisionShape3D.new()
	var shape:=CapsuleShape3D.new()
	shape.radius=0.34
	shape.height=1.7
	col.shape=shape
	col.position.y=0.85
	add_child(col)
	var art:=Model.attach(self,"res://assets/characters/modular/Infected_Worker.glb" if variant==0 else "res://assets/characters/modular/Infected_Hoodie.glb",Vector3.ZERO,1.75)
	if art!=null:
		art.rotation.y=PI
		var players:=art.find_children("*","AnimationPlayer",true,false)
		if not players.is_empty():
			animation=players[0] as AnimationPlayer
			for key in animation.get_animation_list():
				if str(key).get_file() in ["Idle","Walk","Run"]:
					animation.get_animation(key).loop_mode=Animation.LOOP_LINEAR
			play("Idle")

func play(wanted: String,restart: bool=false) -> void:
	if animation==null:
		return
	for key in animation.get_animation_list():
		if str(key).get_file()==wanted:
			if restart or animation.current_animation!=key:
				animation.play(key,0.12)
			return

func sees(player: Node3D) -> bool:
	var query:=PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*1.4,player.global_position+Vector3.UP*1.3,5,[get_rid()])
	var hit:=get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.collider==player

func step(dt: float,player: CharacterBody3D,visibility:float=1.0,noise_bonus:float=0.0) -> int:
	if hp<=0:
		return 0
	cooldown=maxf(0,cooldown-dt)
	hit_timer=maxf(0,hit_timer-dt)
	var offset:=player.global_position-global_position
	var distance:=Vector2(offset.x,offset.z).length()
	var direction_to_player:=Vector3(offset.x,0,offset.z).normalized()
	var facing:float=(-global_transform.basis.z).dot(direction_to_player)
	var range_factor:=clampf(visibility,0.45,1.0)*(0.67 if player.crouching else 1.0)
	var los:=false
	if distance<=GIVE_UP_RANGE:
		los=absf(offset.y)<3 and sees(player)
	var visible:=los and distance<= (GIVE_UP_RANGE if memory>0 else NOTICE_RANGE)*range_factor and (memory>0 or distance<=2.5 or facing>=FIELD_DOT)
	investigation=maxf(0,investigation-dt)
	if visible:
		memory=MEMORY
		investigation=0.0
		last_seen=player.global_position
	else:
		memory=maxf(0,memory-dt)
		var hearing_radius:float=maxf(player.noise_radius,noise_bonus)*(1.0 if los else 0.42)
		if distance<=hearing_radius and distance>0.01 and global_position.distance_to(home)<=30.0:
			heard_at=player.global_position
			investigation=INVESTIGATE_SECONDS
	if global_position.distance_to(home)>32.0:
		memory=0
		investigation=0
	var destination:=last_seen if memory>0 else (heard_at if investigation>0 else home)
	var heading:=destination-global_position
	heading.y=0
	var strike:=visible and distance<=STRIKE_RANGE and absf(offset.y)<1.2
	var speed:=2.0 if memory>0 else 1.1
	var moving:=not strike and heading.length()>0.6
	if moving:
		dirty=true
		var direction:=steer(heading.normalized())
		rotation.y=atan2(-direction.x,-direction.z)
		velocity.x=direction.x*speed
		velocity.z=direction.z*speed
	else:
		velocity.x=0
		velocity.z=0
		if strike:
			rotation.y=atan2(-offset.x,-offset.z)
	velocity.y=-0.5 if is_on_floor() else maxf(-12,velocity.y-18.0*dt)
	move_and_slide()
	if position.y < -8:
		global_position=home+Vector3.UP*0.2
		velocity=Vector3.ZERO
		memory=0
	if strike and cooldown<=0 and hit_timer<=0:
		mode="attack"
		cooldown=1.5
		hit_timer=0.65
		play("Punch",true)
		return CONTACT_DAMAGE
	if hit_timer<=0:
		mode="chase" if memory>0 else ("investigate" if investigation>0 else ("return" if moving else "idle"))
		play("Run" if moving and memory>0 else ("Walk" if moving else "Idle"))
	return 0

func take_hit(amount: int) -> bool:
	dirty=true
	hp=maxi(0,hp-maxi(0,amount))
	if hp>0:
		hit_timer=0.35
		play("ReceiveHit",true)
	return hp==0

func snapshot() -> Dictionary:
	return {"hp":hp,"position":[position.x,position.y,position.z]}

func clear_direction(direction:Vector3)->bool:
	var start:=global_position+Vector3.UP*0.78
	var ray:=PhysicsRayQueryParameters3D.create(start,start+direction*1.7,1,[get_rid()])
	if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
		return false
	var owner:=get_parent()
	var local:=position+direction*1.4
	var ground:Vector3=owner.ground_at(local.x,local.z)
	return ground.y>Terrain.WATER_Y-0.25 and absf(ground.y-position.y)<1.4

func steer(desired:Vector3)->Vector3:
	# Cheap local avoidance; opposite side is a fallback, not full navigation.
	if clear_direction(desired):
		return desired
	for angle in [45.0,80.0,120.0]:
		for side in [detour_side,-detour_side]:
			var candidate:=desired.rotated(Vector3.UP,deg_to_rad(angle*side))
			if clear_direction(candidate):
				detour_side=side
				return candidate
	return Vector3.ZERO
