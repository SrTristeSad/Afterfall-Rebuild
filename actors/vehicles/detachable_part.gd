extends RigidBody3D
## Port of the breakaway concept in Go3DGoGodot/Godot_Car_Damage_System
## (MIT, 2021; see licenses/Go3D-Car-Damage-MIT.txt).
## Godot 4: condition is authoritative; the freed attachment is a temporary
## physical visual. The actual material is reserved independently in the region.
var remaining:=3.0

func setup(source:Node3D,car:PhysicsBody3D,impulse:Vector3)->void:
	collision_layer=0
	collision_mask=1
	mass=8.0
	gravity_scale=1.0
	add_collision_exception_with(car)
	global_position=source.global_position
	var bounds:=AABB()
	var found:=false
	var meshes:=source.find_children("*","MeshInstance3D",true,false)
	if source is MeshInstance3D: meshes.append(source)
	for node in meshes:
		var original:=node as MeshInstance3D
		var visual:=MeshInstance3D.new()
		visual.mesh=original.mesh
		visual.material_override=original.material_override
		add_child(visual)
		visual.global_transform=original.global_transform
		var local_bounds: AABB=(global_transform.affine_inverse()*visual.global_transform)*visual.get_aabb()
		bounds=bounds.merge(local_bounds) if found else local_bounds
		found=true
	if found:
		var collider:=CollisionShape3D.new()
		var shape:=BoxShape3D.new()
		shape.size=bounds.size.abs().max(Vector3.ONE*0.06)
		collider.shape=shape
		collider.position=bounds.get_center()
		add_child(collider)
	linear_velocity=impulse
	angular_velocity=Vector3(0.6,1.2,0.4)

func _physics_process(delta:float)->void:
	remaining-=delta
	if remaining<=0.0: queue_free()
