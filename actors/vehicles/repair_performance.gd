extends Node3D
## Physical work presentation. State and costs remain in the world transaction.
const Data=preload("res://systems/vehicles/vehicle_data.gd")
var camera:Camera3D
var character:CharacterBody3D
var skeleton:Skeleton3D
var tool:Node3D
var original_pose:Dictionary={}
var previous_yaw:float
var target:Vector3
var work_side:Vector3
var phase:float=0.0
var finish:bool=false

func mesh_box(parent:Node3D,at:Vector3,size:Vector3,color:Color,angle:float=0.0)->void:
	var part:=MeshInstance3D.new()
	var mesh:=BoxMesh.new()
	mesh.size=size
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.metallic=0.65
	mat.roughness=0.38
	mesh.material=mat
	part.mesh=mesh
	parent.add_child(part)
	part.position=at
	part.rotation.z=angle

func setup(player:CharacterBody3D,car:Node3D,key:String,action:String)->void:
	character=player
	previous_yaw=player.rotation.y
	var d:Vector3=car.dimensions
	var local:Vector3=car.to_local(player.global_position)
	var desired:=Vector3(clampf(local.x,-d.x*0.34,d.x*0.34),d.y*0.55,clampf(local.z,-d.z*0.40,d.z*0.40))
	if key in ["engine","battery","radiator","engine_tune","eco_kit","hood"]: desired=Vector3(0,d.y*0.62,-d.z*0.30)
	elif key.begins_with("tire_"):
		var part:Node3D=car.art.find_child(Data.VISIBLE_PARTS[key][0],true,false)
		if is_instance_valid(part): desired=car.to_local(part.global_position)+Vector3.UP*0.12
	elif key in ["tank","tailgate"]: desired.z=d.z*0.38
	target=car.to_global(desired)
	var direction:=target-player.global_position
	direction.y=0
	if direction.length()<0.1: direction=-car.global_transform.basis.z
	direction=direction.normalized()
	player.rotation.y=atan2(-direction.x,-direction.z)
	player.servicing=true
	player.update_wrench_view()
	player.noise_radius=0.0
	player.is_exerting=false
	player.model.show()
	if is_instance_valid(player.axe_visual): player.axe_visual.hide()
	if is_instance_valid(player.wrench_visual): player.wrench_visual.hide()
	player.play_animation("Idle")
	if is_instance_valid(player.animation):
		player.animation.advance(0)
		player.animation.stop(true)
	var bones:Array=player.model.find_children("*","Skeleton3D",true,false)
	if not bones.is_empty():
		skeleton=bones[0]
		for i in skeleton.get_bone_count():
			original_pose[i]=skeleton.get_bone_pose(i)
	tool=Node3D.new()
	tool.name="ServiceTool"
	add_child(tool)
	finish=action=="finish"
	if finish:
		mesh_box(tool,Vector3.ZERO,Vector3(0.16,0.055,0.105),Color("#d1ab76"))
	else:
		var steel:=Color("#a0a9ac")
		mesh_box(tool,Vector3(0,0,0.12),Vector3(0.036,0.028,0.25),steel)
		mesh_box(tool,Vector3(0,0,0.255),Vector3(0.09,0.028,0.033),steel)
		mesh_box(tool,Vector3(-0.042,0,0.285),Vector3(0.025,0.028,0.068),steel)
		mesh_box(tool,Vector3(0.042,0,0.285),Vector3(0.025,0.028,0.068),steel)
	camera=Camera3D.new()
	camera.name="ServiceCamera"
	add_child(camera)
	camera.fov=65.0
	camera.near=0.08
	camera.far=player.camera.far
	# Frame the actual player and working surface; avoid moving/teleporting
	# the gameplay body. Use a ray to keep the camera outside walls.
	work_side=Vector3(-direction.z,0,direction.x)
	var focus:Vector3=(player.global_position+target)*0.5+Vector3.UP*0.48
	var requested:Vector3=player.global_position-direction*1.75+work_side*1.6+Vector3.UP*1.7
	var ray:=PhysicsRayQueryParameters3D.create(focus,requested,1,[player.get_rid(),car.get_rid()])
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	camera.global_position=hit.position+hit.normal*0.18 if not hit.is_empty() else requested
	if camera.global_position.distance_to(focus)<0.4: camera.global_position=player.camera.global_position
	camera.look_at(focus)
	camera.make_current()
	pose(0.0)

func aim_bone(bone:String,child:String,at:Vector3)->void:
	var b:=skeleton.find_bone(bone)
	var c:=skeleton.find_bone(child)
	if b<0 or c<0: return
	var pose_now:=skeleton.get_bone_global_pose(b)
	var from:Vector3=skeleton.get_bone_global_pose(c).origin-pose_now.origin
	var to:Vector3=skeleton.to_local(at)-pose_now.origin
	if from.length()<0.001 or to.length()<0.001: return
	var turn:=Quaternion(from.normalized(),to.normalized())
	pose_now.basis=Basis(turn)*pose_now.basis
	skeleton.set_bone_global_pose(b,pose_now)
	skeleton.force_update_all_bone_transforms()

func pose(seconds:float)->void:
	phase=seconds
	if not is_instance_valid(skeleton): return
	for i in original_pose: skeleton.set_bone_pose(i,original_pose[i])
	skeleton.force_update_all_bone_transforms()
	var heading:Vector3=-character.global_transform.basis.z
	var center:Vector3=character.global_position+Vector3.UP*0.86+heading*0.66
	var height:float=clampf(target.y-character.global_position.y,0.40,1.08)
	var wrist:Vector3=Vector3(center.x,character.global_position.y+height,center.z)+work_side*(0.11+sin(seconds*9.0)*0.12)
	var elbow:Vector3=wrist-heading*0.22-Vector3.UP*0.10+work_side*0.22
	aim_bone("UpperArm.R","LowerArm.R",elbow)
	var right_hand: String="Wrist.R" if skeleton.find_bone("Wrist.R")>=0 else ("Fist.R" if skeleton.find_bone("Fist.R")>=0 else "Middle1.R")
	var left_hand: String="Wrist.L" if skeleton.find_bone("Wrist.L")>=0 else ("Fist.L" if skeleton.find_bone("Fist.L")>=0 else "Middle1.L")
	aim_bone("LowerArm.R",right_hand,wrist)
	aim_bone("UpperArm.L","LowerArm.L",center-work_side*0.25-Vector3.UP*0.2)
	aim_bone("LowerArm.L",left_hand,wrist-work_side*0.32)
	var hand:=skeleton.find_bone(right_hand)
	if hand>=0:
		tool.global_position=skeleton.to_global(skeleton.get_bone_global_pose(hand).origin)
		var aim:Vector3=target-tool.global_position
		if aim.length()>0.05:
			tool.look_at(tool.global_position-aim.normalized(),Vector3.UP)
			tool.rotate_object_local(Vector3.FORWARD,sin(seconds*9.0)*0.6)

func release()->void:
	if is_instance_valid(character):
		if is_instance_valid(skeleton):
			for i in original_pose: skeleton.set_bone_pose(i,original_pose[i])
		character.servicing=false
		character.rotation.y=previous_yaw
		character.play_animation("Idle")
		character.apply_camera_mode()
		character.camera.make_current()
		if is_instance_valid(character.axe_visual): character.axe_visual.visible=character.equipped_hand=="axe"
		if is_instance_valid(character.wrench_visual): character.wrench_visual.visible=character.equipped_hand=="salvage_wrench"
	queue_free()
