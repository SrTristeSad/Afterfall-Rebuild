extends CharacterBody3D
const Model=preload("res://components/model_fit.gd")
const Policy=preload("res://systems/ecosystem/wildlife_policy.gd")
const ANIMALS=[
	["Deer","deer","Cervo",1.36],["Stag","deer","Veado",1.60],
	["Alpaca","alpaca","Alpaca",1.44],["Bull","bull","Touro",1.56],
	["Cow","cow","Vaca",1.52],["Donkey","donkey","Burro",1.35],
	["Fox","fox","Raposa",0.73],["Horse","horse","Cavalo",1.60],
	["Horse_White","horse","Cavalo branco",1.60],["Husky","dog","Husky",0.92],
	["ShibaInu","dog","Shiba Inu",0.70],["Wolf","wolf","Lobo",0.98]
]
var animal_index:int=0
var provoked:float=0.0
var attack_clock:float=0.0
var animation:AnimationPlayer

func animal_name()->String:
	return ANIMALS[animal_index][2]

var home:=Vector3.ZERO
var hp:=24
var mode:="idle"
var age:float=0.0
var flee:float=0.0
var dirtied:bool=false
func _ready()->void:
	collision_layer=1
	collision_mask=5
	var shape:=CapsuleShape3D.new()
	var scale_factor:float=float(ANIMALS[animal_index][3])/1.36
	shape.radius=0.48*scale_factor
	shape.height=1.26*scale_factor
	var col:=CollisionShape3D.new()
	col.shape=shape
	col.position.y=0.69*scale_factor
	add_child(col)
	var model:=Model.attach(self,"res://assets/wildlife/"+ANIMALS[animal_index][0]+".glb",Vector3.ZERO,float(ANIMALS[animal_index][3]))
	if model!=null:
		model.rotation.y=PI
		var players:=model.find_children("*","AnimationPlayer",true,false)
		if not players.is_empty():
			animation=players[0]
			for key in animation.get_animation_list():
				if str(key).get_file() in ["Idle","Walk","Gallop","Eating"]:
					animation.get_animation(key).loop_mode=Animation.LOOP_LINEAR
			play("Idle")
func play(wanted:String)->void:
	if animation==null:
		return
	for key in animation.get_animation_list():
		if str(key).get_file()==wanted and animation.current_animation!=key:
			animation.play(key,0.18)
			return
func step(dt:float,player:CharacterBody3D,terrain:RefCounted)->int:
	if hp<=0:
		return 0
	var offset:=player.global_position-global_position
	var distance:=Vector2(offset.x,offset.z).length()
	if distance>55.0:
		return 0
	age+=dt
	var direction:=Vector3.ZERO
	var speed:=0.0
	provoked=maxf(0.0,provoked-dt)
	attack_clock=maxf(0.0,attack_clock-dt)
	var intent:int=Policy.decide(ANIMALS[animal_index][1],false,distance<(2.7 if player.crouching else 10.0),provoked>0)
	if intent==Policy.Intent.FLEE:
		flee=3.5
	flee=maxf(0.0,flee-dt)
	if intent==Policy.Intent.ATTACK and global_position.distance_to(home)<24.0:
		mode="attack"
		direction=Vector3(offset.x,0,offset.z).normalized()
		speed=3.1 if distance>1.4 else 0.0
		if distance<=1.4 and absf(offset.y)<1.1 and attack_clock<=0.0:
			var ray:=PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*0.7,player.global_position+Vector3.UP*0.9,5,[get_rid()])
			var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
			if hit.is_empty() or hit.collider==player:
				attack_clock=1.4
				play("Attack" if ANIMALS[animal_index][1] in ["wolf","dog","fox"] else "Attack_Headbutt")
				return 8
	elif flee>0.0:
		mode="flee"
		direction=Vector3(-offset.x,0,-offset.z).normalized()
		speed=4.8
	elif fmod(age,14.0)<7.0:
		var target:=home+Vector3(cos(age*0.10),0,sin(age*0.10))*7.0
		direction=Vector3(target.x-global_position.x,0,target.z-global_position.z).normalized()
		mode="walk"
		speed=1.15
	else:
		mode="graze"
	# Keep the animal on dry, gentle ground and near its regional territory.
	if direction.length_squared()>0.0:
		var look:=global_position+direction*1.5
		if terrain.water_depth(look.x,look.z)>0.10 or absf(terrain.height_at(look.x,look.z)-global_position.y)>0.8 or look.distance_to(home)>25.0:
			direction=Vector3(home.x-global_position.x,0,home.z-global_position.z).normalized()
			look=global_position+direction*1.5
			if terrain.water_depth(look.x,look.z)>0.10 or absf(terrain.height_at(look.x,look.z)-global_position.y)>0.8:
				direction=Vector3.ZERO
		if direction.length_squared()>0.0:
			rotation.y=lerp_angle(rotation.y,atan2(-direction.x,-direction.z),minf(1.0,dt*9.0))
	velocity.x=direction.x*speed
	velocity.z=direction.z*speed
	velocity.y=-3.0 if is_on_floor() else velocity.y-dt*12.0
	move_and_slide()
	if mode!="attack" or attack_clock<0.9:
		play("Gallop" if mode in ["flee","attack"] and direction.length_squared()>0.0 else ("Walk" if mode=="walk" and direction.length_squared()>0.0 else "Eating"))
	return 0
func take_hit(amount:int)->bool:
	if hp<=0:
		return false
	hp=maxi(0,hp-amount)
	dirtied=true
	flee=5.0
	provoked=10.0
	if hp==0:
		mode="dead"
		play("Death")
	return hp==0
