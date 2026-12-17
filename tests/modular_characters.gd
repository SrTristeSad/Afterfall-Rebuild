extends SceneTree
const Player=preload("res://actors/player/player.gd")
const Zombie=preload("res://actors/threats/zombie.gd")
var checks:=0
var failures:=0
func verify(value:bool,message:String)->void:
	checks+=1
	if not value:
		failures+=1
		push_error(message)
func _initialize()->void: call_deferred("run")
func bone_position(rig:Skeleton3D,bone:String)->Vector3:
	return rig.to_global(rig.get_bone_global_pose(rig.find_bone(bone)).origin)
func check_opaque(model:Node3D)->void:
	for node in model.find_children("*","MeshInstance3D",true,false):
		if node.name=="Axe": continue
		for i in node.mesh.get_surface_count():
			var mat:Material=node.get_active_material(i)
			verify(mat is StandardMaterial3D and mat.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED and is_equal_approx(mat.albedo_color.a,1.0),"solid garment stays visible: "+str(node.name))
func run()->void:
	var player:=Player.new()
	root.add_child(player)
	check_opaque(player.model)
	var rig:Skeleton3D=player.model.find_children("*","Skeleton3D",true,false)[0]
	for clip in ["Idle","Walk","Run","Punch","SwordSlash","Duck","DuckWalk","Jump","ReceiveHit","Death"]:
		verify(player.animation.has_animation(clip),"missing survivor clip "+clip)
	player.animation.play("Idle")
	player.animation.advance(0.1)
	rig.force_update_all_bone_transforms()
	var head:=bone_position(rig,"Head")
	var foot:=bone_position(rig,"Foot.L")
	player.animation.play("Duck")
	player.animation.advance(0.1)
	rig.force_update_all_bone_transforms()
	verify(head.y-bone_position(rig,"Head").y>0.35,"crouch bends the humanoid instead of scaling")
	verify(foot.distance_to(bone_position(rig,"Foot.L"))<0.03,"crouch preserves planted foot")
	verify(is_instance_valid(player.axe_visual),"equippable axe exists")
	player.set_equipment("axe","backpack","vest")
	verify(player.axe_visual.visible and is_instance_valid(player.pack_visual) and is_instance_valid(player.torso_visual),"gear binds to new skeleton")
	player.set_equipment("","","")
	verify(not player.axe_visual.visible,"axe unequip")
	for i in [0,1]:
		var zombie:=Zombie.new()
		zombie.variant=i
		root.add_child(zombie)
		check_opaque(zombie)
		var expected:String="Worker" if i==0 else "Casual"
		for part in ["Body","Head","Legs","Feet"]:
			verify(zombie.find_child(expected+"_"+part,true,false)!=null,"infected clothing "+expected+" "+part)
		for clip in ["Idle","Walk","Run","Punch","ReceiveHit","Death"]:
			verify(zombie.animation.has_animation(clip),"infected clip "+clip)
		var zrig:Skeleton3D=zombie.find_children("*","Skeleton3D",true,false)[0]
		zombie.animation.play("Walk")
		zombie.animation.advance(0.15)
		zrig.force_update_all_bone_transforms()
		var shoulder:=bone_position(zrig,"UpperArm.R")
		var wrist:=bone_position(zrig,"Wrist.R")
		verify(wrist.z<shoulder.z-0.20,"infected walk reaches forward")
		zombie.take_hit(8)
		verify(zombie.hp==46 and zombie.animation.current_animation=="ReceiveHit","hit reaction on approved model")
		zombie.queue_free()
	player.queue_free()
	await process_frame
	print("Modular characters: %d checks, %d failures."%[checks,failures])
	quit(1 if failures else 0)
