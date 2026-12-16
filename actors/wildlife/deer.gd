extends CharacterBody3D
const Model=preload("res://components/model_fit.gd")
var animation:AnimationPlayer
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
	shape.radius=0.48
	shape.height=1.26
	var col:=CollisionShape3D.new()
	col.shape=shape
	col.position.y=0.69
	add_child(col)
	var model:=Model.attach(self,"res://assets/wildlife/Deer.glb",Vector3.ZERO,1.36)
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
func step(dt:float,player:CharacterBody3D,terrain:RefCounted)->void:
	if hp<=0:
		return
	var offset:=player.global_position-global_position
	var distance:=Vector2(offset.x,offset.z).length()
	if distance>55.0:
		return
	age+=dt
	var direction:=Vector3.ZERO
	var speed:=0.0
	if distance<(2.7 if player.crouching else 10.0):
		flee=3.5
	flee=maxf(0.0,flee-dt)
	if flee>0.0:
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
	play("Gallop" if mode=="flee" and direction.length_squared()>0.0 else ("Walk" if mode=="walk" and direction.length_squared()>0.0 else "Eating"))
func take_hit(amount:int)->bool:
	if hp<=0:
		return false
	hp=maxi(0,hp-amount)
	dirtied=true
	flee=5.0
	if hp==0:
		mode="dead"
		play("Death")
	return hp==0
