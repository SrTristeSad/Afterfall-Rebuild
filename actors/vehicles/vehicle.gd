extends CharacterBody3D
const Ground=preload("res://systems/vehicles/vehicle_ground.gd")
const Model=preload("res://components/model_fit.gd")
const Mechanics=preload("res://systems/vehicles/mechanics.gd")
const Data=preload("res://systems/vehicles/vehicle_data.gd")
const Terrain=preload("res://systems/world/terrain.gd")
const Layout=preload("res://systems/world/world_layout.gd")
var record:Dictionary
var id:String
var running:bool=false
var speed:float=0.0
var transmission:=Mechanics.transmission_reset()
var terrain_surface:Node3D
var tilt_root:Node3D
var art:Node3D
var module_art:Node3D
var dimensions:=Vector3(1.9,1.5,4.2)
var contact_cooldown:float=0.0
var headlights:Array[SpotLight3D]=[]
var lights_on:bool=false

func setup(key:String,row:Dictionary)->void:
	id=key
	record=row
	name=key
	var p:Array=row.position
	position=Vector3(p[0],p[1],p[2])
	rotation.y=float(row.yaw)
	collision_layer=1
	collision_mask=5
	floor_snap_length=0.6
	floor_max_angle=deg_to_rad(43)
	tilt_root=Node3D.new()
	add_child(tilt_root)
	art=Model.attach(tilt_root,Data.model_path(key),Vector3.ZERO,4.9 if row.kind=="pickup" else 4.2,true)
	if art:
		dimensions=art.get_meta("model_size")
		art.rotation.y=PI
	var col:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(dimensions.x*0.9,dimensions.y*0.90,dimensions.z*0.94)
	col.shape=shape
	col.position.y=shape.size.y*0.5+0.04
	add_child(col)
	set_meta("target_id",id)
	set_meta("action","vehicle")
	set_meta("title",Data.NAMES[row.kind]+" · entrar / H manutenção")
	refresh_module()
	refresh_parts()
	for side in [-1.0,1.0]:
		var lamp:=SpotLight3D.new()
		add_child(lamp)
		lamp.position=Vector3(dimensions.x*side*0.30,dimensions.y*0.42,-dimensions.z*0.49)
		lamp.rotation.x=-0.08
		lamp.spot_range=25.0
		lamp.spot_angle=38.0
		lamp.light_color=Color("#fff3d4")
		lamp.light_energy=2.0
		lamp.hide()
		headlights.append(lamp)

func refresh_parts()->void:
	if not is_instance_valid(art): return
	for component in Data.VISIBLE_PARTS:
		for node_name in Data.VISIBLE_PARTS[component]:
			var part:=art.find_child(node_name,true,false) as Node3D
			if part: part.visible=record.components[component]>0.0
	var shadow:=art.find_child("Shadow",true,false) as Node3D
	if shadow: shadow.hide()

func toggle_lights()->void:
	lights_on=not lights_on and record.components.lights>=10.0 and record.components.battery>=5.0
	for lamp in headlights:
		lamp.visible=lights_on

func refresh_module()->void:
	if is_instance_valid(module_art):
		module_art.get_parent().remove_child(module_art)
		module_art.queue_free()
	module_art=null
	if record.module=="":
		return
	module_art=Node3D.new()
	tilt_root.add_child(module_art)
	module_art.position=Vector3(0,dimensions.y*0.57,dimensions.z*0.26)
	match record.module:
		"bed":
			Model.attach(module_art,"res://assets/furniture/bedSingle.glb",Vector3.ZERO,1.5,true)
		"bench":
			Model.attach(module_art,"res://assets/furniture/desk.glb",Vector3.ZERO,1.15,true)
		"chest":
			Model.attach(module_art,"res://assets/furniture/cardboardBoxClosed.glb",Vector3.ZERO,1.1,true)

func toggle_engine()->bool:
	if running:
		stop()
		return true
	if not Data.can_start(record) or global_position.y<Terrain.WATER_Y-0.45:
		return false
	record.components=Mechanics.component_start(record.components)
	running=true
	return true

func stop()->void:
	running=false
	if lights_on: toggle_lights()
	transmission=Mechanics.transmission_reset()

func warning()->String:
	if record.fuel<=0.01: return "SEM COMBUSTÍVEL"
	if record.components.engine<10: return "MOTOR DANIFICADO"
	if not running and record.components.battery<5: return "BATERIA DESCARREGADA"
	if record.components.chassis<15: return "CHASSI CRÍTICO"
	if record.components.radiator<25: return "RADIADOR DANIFICADO"
	if record.components.tank<35: return "TANQUE DANIFICADO"
	for key in ["tire_fl","tire_fr","tire_rl","tire_rr"]:
		if record.components[key]<25: return "PNEU DANIFICADO"
	if record.fuel<15: return "RESERVA DE COMBUSTÍVEL"
	return "" if running else "MOTOR DESLIGADO"

func drive(dt:float,throttle:float,steer:float,brake:bool)->void:
	var c:Dictionary=record.components
	if global_position.y<Terrain.WATER_Y-0.45 or c.engine<10.0 or c.tank<=0.0 or record.fuel<=0.01:
		stop()
	var grip:float=0.35+0.65*minf(minf(c.tire_fl,c.tire_fr),minf(c.tire_rl,c.tire_rr))/100.0
	grip*=0.5+0.5*minf(c.suspension,c.wheels)/100.0
	var power:float=(0.40+0.60*float(c.engine)/100.0)*(0.60+0.40*float(c.chassis)/100.0)
	var grade:float=0.0
	var water_factor:float=1.0
	if is_instance_valid(terrain_surface):
		var contact:Dictionary=Ground.contact(terrain_surface,global_position,rotation.y,dimensions.x*0.35,dimensions.z*0.36,dimensions)
		grade=-float(contact.grade)
		var wanted:=Vector3(contact.pitch,0,contact.roll)
		tilt_root.rotation=tilt_root.rotation.lerp(wanted,clampf(dt*8.0,0.0,1.0))
		water_factor=terrain_surface.profile.movement_factor(global_position,0.0,true)
	var slope_factor:=clampf(1.0-maxf(0.0,grade*signf(throttle))*0.95,0.48,1.0)
	var desired:float=throttle*(13.0 if throttle>=0 else 4.0)*power*grip*slope_factor*water_factor if running and not brake else 0.0
	var accel:float=8.0 if brake or desired*speed<0.0 else (3.8*power if absf(desired)>absf(speed) else 2.5)
	speed=move_toward(speed,desired,accel*dt)
	if absf(speed)>0.18:
		rotate_y(steer*signf(speed)*grip*clampf(absf(speed)/2.0,0.15,1.0)*1.35*dt)
	var direction:Vector3=-global_transform.basis.z
	var before:=global_position
	velocity=direction*speed+Vector3.UP*(velocity.y-18.0*dt if not is_on_floor() else -0.7)
	move_and_slide()
	var displacement:=global_position-before
	var travel:float=Vector2(displacement.x,displacement.z).length()
	contact_cooldown=maxf(0,contact_cooldown-dt)
	var impact:float=0
	var normal:=Vector3.ZERO
	for i in range(get_slide_collision_count()):
		var n:=get_slide_collision(i).get_normal()
		if absf(n.y)<0.60 and absf(direction.dot(n))>0.25:
			if contact_cooldown<=0.0:
				impact=absf(speed)*absf(direction.dot(n))
				normal=global_transform.basis.inverse()*n
				contact_cooldown=0.65
			speed=0.0
	# Enforce finite world boundary without leaving valid save coordinates.
	position.x=clampf(position.x,-Layout.EDGE+2,Layout.EDGE-2)
	position.z=clampf(position.z,-Layout.EDGE+2,Layout.EDGE-2)
	record.components=Mechanics.component_step(c,travel,throttle,running,dt,impact,normal)
	refresh_parts()
	if lights_on:
		if not running: Mechanics.degrade(record.components,"battery",dt*0.04)
		if record.components.lights<10.0 or record.components.battery<5.0: toggle_lights()
	var leak:float=0.05*(1.0-float(c.tank)/35.0) if c.tank<35.0 else 0.0
	record.fuel=maxf(0.0,float(record.fuel)-dt*(leak+(0.025+Mechanics.BURN_RATE*absf(throttle) if running else 0.0)))
	transmission=Mechanics.transmission_step(transmission,speed,throttle,running,dt)
	capture()

func capture()->void:
	record.position=[position.x,position.y,position.z]
	record.yaw=wrapf(rotation.y,-PI,PI)

func exit_point()->Vector3:
	for local in [Vector3(dimensions.x*0.5+0.8,0,0),Vector3(-dimensions.x*0.5-0.8,0,0),Vector3(0,0,dimensions.z*0.5+0.8),Vector3(0,0,-dimensions.z*0.5-0.8)]:
		var at:Vector3=global_position+global_transform.basis*local
		var ray:=PhysicsRayQueryParameters3D.create(at+Vector3.UP*1.5,at-Vector3.UP*3.0,1,[get_rid()])
		var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty() or hit.normal.y<0.65 or hit.position.y<Terrain.WATER_Y-0.08:
			continue
		var shape:=CapsuleShape3D.new()
		shape.radius=0.36
		shape.height=1.76
		var query:=PhysicsShapeQueryParameters3D.new()
		query.shape=shape
		query.collision_mask=1|4
		query.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*0.94)
		if get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
			return hit.position+Vector3.UP*0.07
	# A submerged vehicle must never trap its occupant. Try a clear water-surface capsule.
	if global_position.y<Terrain.WATER_Y-0.45:
		for side in [-1.0,1.0]:
			var at:Vector3=global_position+global_transform.basis.x*side*(dimensions.x*0.5+0.9)
			at.y=Terrain.WATER_Y
			var shape:=CapsuleShape3D.new()
			shape.radius=0.36
			shape.height=1.76
			var query:=PhysicsShapeQueryParameters3D.new()
			query.shape=shape
			query.collision_mask=1|4
			query.transform=Transform3D(Basis.IDENTITY,at+Vector3.UP*0.9)
			if get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
				return at
	return Vector3.INF
