extends Node3D
## Stylized engine bay and mechanical upgrades attached to the existing car.
const Model=preload("res://components/model_fit.gd")
const Data=preload("res://systems/vehicles/vehicle_data.gd")
var bay:Node3D
var components:Dictionary={}
var upgrades:Dictionary={}
var motion:Dictionary={}
var rest:Dictionary={}

func box(parent:Node3D,label:String,at:Vector3,size:Vector3,color:Color)->MeshInstance3D:
	var item:=MeshInstance3D.new()
	item.name=label
	var mesh:=BoxMesh.new()
	mesh.size=size
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=0.65
	mesh.material=mat
	item.mesh=mesh
	parent.add_child(item)
	item.position=at
	return item

func cylinder(parent:Node3D,label:String,at:Vector3,radius:float,height:float,color:Color)->MeshInstance3D:
	var item:=MeshInstance3D.new()
	item.name=label
	var mesh:=CylinderMesh.new()
	mesh.top_radius=radius
	mesh.bottom_radius=radius
	mesh.height=height
	mesh.radial_segments=12
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mesh.material=mat
	item.mesh=mesh
	parent.add_child(item)
	item.position=at
	return item

func coil(parent:Node3D,at:Vector3)->void:
	var ring:=MeshInstance3D.new()
	var mesh:=TorusMesh.new()
	mesh.inner_radius=0.055
	mesh.outer_radius=0.083
	mesh.rings=12
	mesh.ring_segments=8
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("#b56f3f")
	mesh.material=mat
	ring.mesh=mesh
	parent.add_child(ring)
	ring.position=at

func setup(car:Node3D)->void:
	var d:Vector3=car.dimensions
	bay=Node3D.new()
	bay.name="EngineBay"
	add_child(bay)
	# Fit the compartment to the exact hood of each model, including
	# the lower hatchback and taller pickup, rather than guessing scale.
	var hood:Node3D=car.art.find_child("Hood",true,false)
	var hood_mesh:MeshInstance3D=hood if hood is MeshInstance3D else hood.find_children("*","MeshInstance3D",true,false)[0]
	var bounds:AABB=(global_transform.affine_inverse()*hood_mesh.global_transform)*hood_mesh.get_aabb()
	bay.position=Vector3(bounds.get_center().x,bounds.end.y-d.y*0.32,bounds.get_center().z)
	box(bay,"Tray",Vector3(0,-0.045,0),Vector3(bounds.size.x*0.88,0.07,bounds.size.z*0.88),Color("#373c3e"))
	components.engine=Model.attach(bay,"res://assets/industry/engine.tscn",Vector3(-d.x*0.10,0,0),d.y*0.25)
	var engine:Node3D=components.engine
	if is_instance_valid(engine):
		for i in 3:
			cylinder(engine,"CylinderCap"+str(i),Vector3((i-1)*d.x*0.075,d.y*0.255,0),d.y*0.027,0.045,Color("#a0a3a2"))
		var pipe:=cylinder(engine,"Manifold",Vector3(0,d.y*0.14,d.z*0.031),0.042,d.x*0.28,Color("#6c7474"))
		pipe.rotation.z=PI/2
	components.battery=Model.attach(bay,"res://assets/vehicles/battery.tscn",Vector3(d.x*0.23,0,d.z*0.04),d.y*0.14)
	var radiator:=box(bay,"Radiator",Vector3(0,d.y*0.10,-bounds.size.z*0.39),Vector3(bounds.size.x*0.83,d.y*0.18,0.075),Color("#50565a"))
	components.radiator=radiator
	for i in 8:
		box(radiator,"Fin"+str(i),Vector3((i-3.5)*bounds.size.x*0.09,0,-0.045),Vector3(0.018,d.y*0.15,0.02),Color("#8b969a"))
	var intake:=Node3D.new()
	intake.name="ReinforcedIntake"
	bay.add_child(intake)
	intake.position=Vector3(-d.x*0.12,d.y*0.27,0.01)
	box(intake,"Intake",Vector3.ZERO,Vector3(d.x*0.30,0.075,0.18),Color("#a15e43"))
	for i in 3: box(intake,"Rib"+str(i),Vector3((i-1)*0.11,0.052,0),Vector3(0.07,0.035,0.17),Color("#c5a27a"))
	upgrades.engine_tune=[intake]
	var controller:=Model.attach(bay,"res://assets/industry/circuit.tscn",Vector3(d.x*0.24,d.y*0.10,-d.z*0.035),d.y*0.105)
	controller.name="EconomyController"
	upgrades.eco_kit=[controller]
	upgrades.offroad=[]
	upgrades.brake_kit=[]
	for key in ["tire_fl","tire_fr","tire_rl","tire_rr"]:
		var wheel:Node3D=car.art.find_child(Data.VISIBLE_PARTS[key][0],true,false)
		if wheel==null: continue
		# Position at the original hub, preserving the wheel mesh and dimensions.
		var hub:Vector3=to_local(wheel.global_position)
		var side:=signf(hub.x)
		var spring:=Node3D.new()
		spring.name="Spring_"+key
		add_child(spring)
		spring.position=hub+Vector3(-side*d.x*0.10,0.16,0)
		cylinder(spring,"Damper",Vector3.ZERO,0.035,0.26,Color("#b2a282"))
		for i in 5: coil(spring,Vector3(0,(i-2)*0.043,0))
		upgrades.offroad.append(spring)
		var wheel_mesh:=wheel as MeshInstance3D
		var half_width:float=d.x*0.04
		if is_instance_valid(wheel_mesh):
			var wheel_bounds:AABB=(global_transform.affine_inverse()*wheel_mesh.global_transform)*wheel_mesh.get_aabb()
			half_width=wheel_bounds.size.x*0.5
		var caliper:=box(self,"Caliper_"+key,hub+Vector3(side*(half_width+0.012),0.09,0.11),Vector3(0.06,0.14,0.14),Color("#b64e39"))
		upgrades.brake_kit.append(caliper)

func refresh(car:Node3D)->void:
	var row:Dictionary=car.record
	visible=row.components.chassis>0.0
	bay.visible=car.opened.get("Hood",false) or not row.get("panels",{}).get("hood",true)
	for key in components:
		if is_instance_valid(components[key]): components[key].visible=row.components[key]>0.0
	for key in upgrades:
		for i in upgrades[key].size():
			var part:Node3D=upgrades[key][i]
			part.visible=Data.Upgrades.installed(row,key)
			if key in ["offroad","brake_kit"]:
				part.visible=part.visible and row.components[["tire_fl","tire_fr","tire_rl","tire_rr"][i]]>0.0
			elif key=="engine_tune": part.visible=part.visible and row.components.engine>0.0
			elif key=="eco_kit": part.visible=part.visible and row.components.engine>0.0

func animate_part(part:Node3D,offset:Vector3)->bool:
	if not is_instance_valid(part) or not part.is_visible_in_tree(): return false
	var token:=part.get_instance_id()
	if motion.has(token) and motion[token].is_valid(): motion[token].kill()
	if not rest.has(token): rest[token]=part.position
	part.position=rest[token]+offset
	var tween:=create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(part,"position",rest[token],0.65)
	motion[token]=tween
	return true

func animate_service(car:Node3D,action:String,key:String)->bool:
	var animated:=false
	if action=="upgrade":
		for part in upgrades.get(key,[]):
			if animate_part(part,Vector3.UP*0.38): animated=true
	elif action in ["repair","replace"]:
		if components.has(key):
			animated=animate_part(components[key],Vector3.UP*0.42)
		elif Data.VISIBLE_PARTS.has(key):
			for name in Data.VISIBLE_PARTS[key]:
				var part:=car.art.find_child(name,true,false) as Node3D
				if part and animate_part(part,Vector3(signf(part.position.x)*0.24,0.12,0)): animated=true
	elif action=="replace_panel":
		var part:=car.art.find_child(Data.PANEL_PARTS[key],true,false) as Node3D
		animated=animate_part(part,Vector3.UP*0.28)
	return animated
