extends Node3D
## Inspection and signs of wear are derived from persistent conditions.
## No collider or extra save state is introduced.
const Data=preload("res://systems/vehicles/vehicle_data.gd")
var car:Node3D
var targets:Dictionary={}
var wheel_scales:Dictionary={}
var glass_triangles:Array[Vector3]=[]
var crack_art:MeshInstance3D
var smoke:CPUParticles3D
var radiator_leak:CPUParticles3D
var tank_leak:CPUParticles3D
var oil_leak:CPUParticles3D
var fuel_tank:Node3D
var battery_cables:Node3D
var engine_support:Node3D
var rusty:Dictionary={}
var last_damage:Dictionary={}

func material(color:Color)->StandardMaterial3D:
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=0.85
	return mat

func bar(parent:Node3D,a:Vector3,b:Vector3,radius:float,color:Color)->void:
	var part:=MeshInstance3D.new()
	var mesh:=CylinderMesh.new()
	mesh.top_radius=radius
	mesh.bottom_radius=radius
	mesh.height=a.distance_to(b)
	mesh.radial_segments=8
	mesh.material=material(color)
	part.mesh=mesh
	parent.add_child(part)
	part.position=(a+b)*0.5
	part.quaternion=Quaternion(Vector3.UP,(b-a).normalized())

func particles(at:Vector3,cloud:bool,color:Color)->CPUParticles3D:
	var node:=CPUParticles3D.new()
	add_child(node)
	node.position=at
	node.emitting=false
	node.amount=10 if cloud else 8
	node.lifetime=1.5 if cloud else 0.6
	node.direction=Vector3.UP if cloud else Vector3.DOWN
	node.spread=28.0 if cloud else 9.0
	node.gravity=Vector3(0,0.45,0) if cloud else Vector3(0,-3.5,0)
	node.initial_velocity_min=0.15
	node.initial_velocity_max=0.65 if cloud else 0.3
	var mesh:=SphereMesh.new()
	mesh.radius=0.09 if cloud else 0.025
	mesh.height=mesh.radius*2.0
	mesh.radial_segments=8
	mesh.rings=4
	mesh.material=material(color)
	node.mesh=mesh
	return node

func setup(vehicle:Node3D)->void:
	car=vehicle
	var d:Vector3=car.dimensions
	for key in Data.VISIBLE_PARTS:
		targets[key]=[]
		for part_name in Data.VISIBLE_PARTS[key]:
			var part:Node3D=car.art.find_child(part_name,true,false)
			if part:
				targets[key].append(part)
				if key.begins_with("tire_"): wheel_scales[key]=part.scale
	for key in Data.PANEL_PARTS:
		targets[key]=[car.art.find_child(Data.PANEL_PARTS[key],true,false)]
	for key in car.details.components: targets[key]=[car.details.components[key]]
	var bay:Node3D=car.details.bay
	var battery:Node3D=car.details.components.battery
	battery_cables=Node3D.new()
	battery_cables.name="LooseBatteryCables"
	bay.add_child(battery_cables)
	battery_cables.position=battery.position
	bar(battery_cables,Vector3(-0.16,0.02,0),Vector3(-0.085,0.12,-0.05),0.018,Color("#993d35"))
	bar(battery_cables,Vector3(0.15,0.02,0),Vector3(0.085,0.11,-0.055),0.018,Color("#35373a"))
	bar(battery_cables,Vector3(-0.085,0.12,-0.05),Vector3(-0.085,0.15,-0.03),0.024,Color("#b1a28a"))
	bar(battery_cables,Vector3(0.085,0.11,-0.055),Vector3(0.085,0.14,-0.035),0.024,Color("#b1a28a"))
	var engine:Node3D=car.details.components.engine
	engine_support=Node3D.new()
	engine_support.name="EmptyEngineMounts"
	bay.add_child(engine_support)
	engine_support.position=engine.position
	for side in [-1.0,1.0]:
		bar(engine_support,Vector3(side*0.19,0,0.13),Vector3(side*0.19,0,-0.13),0.035,Color("#77716b"))
	smoke=particles(Vector3(0,d.y*0.72,-d.z*0.30),true,Color("#67615b"))
	radiator_leak=particles(to_local(car.details.components.radiator.global_position),false,Color("#7baa87"))
	tank_leak=particles(Vector3(0,d.y*0.20,d.z*0.35),false,Color("#ad8d54"))
	oil_leak=particles(Vector3(0,d.y*0.33,-d.z*0.30),false,Color("#5d483a"))
	# A filler cap supplies an accessible exterior target for the hidden tank.
	var fuel_cap:=Node3D.new()
	fuel_cap.name="FuelCap"
	add_child(fuel_cap)
	fuel_cap.position=Vector3(-d.x*0.35,d.y*0.47,d.z*0.31)
	bar(fuel_cap,Vector3(-0.015,0,0),Vector3(0.015,0,0),0.075,Color("#54595a"))
	targets.tank=[fuel_cap]
	fuel_tank=Node3D.new()
	fuel_tank.name="FuelTank"
	add_child(fuel_tank)
	fuel_tank.position=Vector3(0,d.y*0.14,d.z*0.33)
	bar(fuel_tank,Vector3(-d.x*0.20,0,0),Vector3(d.x*0.20,0,0),d.y*0.095,Color("#6e6a5e"))
	var body:=car.art.find_child("Body",true,false) as MeshInstance3D
	var arrays:Array=body.mesh.surface_get_arrays(1)
	var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
	for i in range(0,indices.size() if not indices.is_empty() else vertices.size(),3):
		var points:Array[Vector3]=[]
		for j in 3:
			var p:Vector3=to_local(body.to_global(vertices[indices[i+j] if not indices.is_empty() else i+j]))
			points.append(p)
		if (points[0]+points[1]+points[2]).z<0.0: glass_triangles.append_array(points)
	crack_art=MeshInstance3D.new()
	crack_art.name="WindshieldCracks"
	add_child(crack_art)
	var cracks:=ImmediateMesh.new()
	var mat:=material(Color("#d2dedb"))
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	cracks.surface_begin(Mesh.PRIMITIVE_LINES,mat)
	var center:=Vector2(d.x*0.10,d.y*0.77)
	var ends:=[Vector2(-0.25,0.11),Vector2(0.18,0.14),Vector2(0.21,-0.04),Vector2(-0.16,-0.12),Vector2(0.02,-0.13)]
	for delta:Vector2 in ends:
		var middle:=center+delta*0.48+Vector2(0.025,0.015)
		crack_segment(cracks,center,middle)
		crack_segment(cracks,middle,center+delta)
		crack_segment(cracks,middle,middle+Vector2(-0.045,0.045))
	cracks.surface_end()
	crack_art.mesh=cracks
	refresh()

func project_glass(point:Vector2)->Variant:
	var from:=Vector3(point.x,point.y,-car.dimensions.z)
	var closest:Variant=null
	for i in range(0,glass_triangles.size(),3):
		var hit:Variant=Geometry3D.ray_intersects_triangle(from,Vector3.BACK,glass_triangles[i],glass_triangles[i+1],glass_triangles[i+2])
		if hit!=null and (closest==null or hit.z<closest.z): closest=hit
	return closest

func crack_segment(mesh:ImmediateMesh,a:Vector2,b:Vector2)->void:
	var p:Variant=project_glass(a)
	var q:Variant=project_glass(b)
	if p==null or q==null: return
	mesh.surface_add_vertex(p+Vector3.FORWARD*0.006)
	mesh.surface_add_vertex(q+Vector3.FORWARD*0.006)

func refresh()->void:
	var c:Dictionary=car.record.components
	var live:bool=c.chassis>0.0
	visible=live
	battery_cables.visible=c.battery<=0.0
	engine_support.visible=c.engine<=0.0
	for key in wheel_scales:
		var wheel:Node3D=targets[key][0]
		var original:Vector3=wheel_scales[key]
		var factor:float=0.76 if c[key]>0.0 and c[key]<25.0 else 1.0
		wheel.scale=Vector3(original.x,original.y*factor,original.z)
	crack_art.visible=live and c.windshield>0.0 and c.windshield<60.0
	smoke.emitting=live and car.running and c.engine>0.0 and c.engine<30.0
	radiator_leak.emitting=live and c.radiator>0.0 and c.radiator<35.0 and (car.running or car.details.bay.visible)
	tank_leak.emitting=live and c.tank>0.0 and c.tank<35.0 and car.record.fuel>0.0
	oil_leak.emitting=smoke.emitting
	fuel_tank.visible=live and c.tank>0.0
	for key in ["engine","battery","radiator"]:
		var damaged:bool=c[key]>0.0 and c[key]<40.0
		if last_damage.get(key)==damaged: continue
		last_damage[key]=damaged
		var part:Node3D=car.details.components[key]
		var meshes:=part.find_children("*","MeshInstance3D",true,false)
		if part is MeshInstance3D: meshes.append(part)
		for mesh:MeshInstance3D in meshes:
			for i in mesh.get_surface_override_material_count():
				var token:=str(mesh.get_instance_id())+":"+str(i)
				if not rusty.has(token): rusty[token]=mesh.get_surface_override_material(i)
				var original:=mesh.mesh.surface_get_material(i) as StandardMaterial3D
				if damaged and original:
					var tint:=original.duplicate() as StandardMaterial3D
					tint.albedo_color=tint.albedo_color.lerp(Color("#806049"),0.6)
					mesh.set_surface_override_material(i,tint)
				else: mesh.set_surface_override_material(i,rusty[token])

func mesh_hit(node:Node3D,origin:Vector3,direction:Vector3)->float:
	var best:=INF
	var meshes:=node.find_children("*","MeshInstance3D",true,false)
	if node is MeshInstance3D: meshes.append(node)
	for mesh:MeshInstance3D in meshes:
		var a:=mesh.to_local(origin)
		var b:=mesh.to_local(origin+direction)-a
		var hit:Variant=mesh.get_aabb().grow(0.025).intersects_ray(a,b)
		if hit!=null:
			var distance:float=(mesh.to_global(hit)-origin).dot(direction)
			if distance>=0.0: best=minf(best,distance)
	return best

func pick(origin:Vector3,direction:Vector3)->String:
	if car.record.components.chassis<=0.0 or Data.Fire.burning(car.record): return ""
	var closest:=3.8
	var selected:=""
	for key in targets:
		if key in ["engine","battery","radiator"] and (not car.details.bay.visible or car.to_local(origin).z>car.dimensions.z*0.10): continue
		if key=="tank" and car.to_local(origin).x>0.0: continue
		if Data.PANEL_PARTS.has(key) and not car.record.panels.get(key,true): continue
		for node:Node3D in targets[key]:
			if not is_instance_valid(node): continue
			var distance:=mesh_hit(node,origin,direction)
			if distance<closest:
				closest=distance
				selected=key
	var from:=to_local(origin)
	var ray:=to_local(origin+direction)-from
	for i in range(0,glass_triangles.size(),3):
		var hit:Variant=Geometry3D.ray_intersects_triangle(from,ray,glass_triangles[i],glass_triangles[i+1],glass_triangles[i+2])
		if hit!=null:
			var distance:float=(to_global(hit)-origin).dot(direction)
			if distance>=0.0 and distance<closest:
				closest=distance
				selected="windshield"
	return selected
