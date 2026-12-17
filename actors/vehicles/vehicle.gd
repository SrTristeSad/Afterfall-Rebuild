extends CharacterBody3D
signal exploded(car:Node3D)
const Inspection=preload("res://actors/vehicles/vehicle_inspection.gd")
var inspection:Node3D
const FinishVisual=preload("res://actors/vehicles/vehicle_finish_visual.gd")
const ServiceDetails=preload("res://actors/vehicles/service_details.gd")
var details:Node3D
var current_finish:String=""
var last_service:Array[String]=[]
const Fire=preload("res://systems/vehicles/vehicle_fire.gd")
const FireVisual=preload("res://actors/vehicles/fire_visual.gd")
var fire_art:Node3D
signal part_broken(car:Node3D,key:String,item:String)
const BodyDamage=preload("res://actors/vehicles/body_damage.gd")
const Detachable=preload("res://actors/vehicles/detachable_part.gd")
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
var opened:Dictionary={}
var wreck_visual:bool=false
var original_body:Mesh
var missing_glass:bool=false
var glass_hidden_material:StandardMaterial3D
var previous_dents:Array=[]
const OPEN_ANGLES={"Door_L":Vector3(0,-65,0),"Door_R":Vector3(0,65,0),"Hood":Vector3(-55,0,0),"Tailgate":Vector3(75,0,0)}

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
		var body:=art.find_child("Body",true,false) as MeshInstance3D
		if body: original_body=body.mesh
		details=ServiceDetails.new()
		details.name="ServiceDetails"
		tilt_root.add_child(details)
		details.setup(self)
		inspection=Inspection.new()
		inspection.name="VehicleInspection"
		tilt_root.add_child(inspection)
		inspection.setup(self)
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
	refresh_fire()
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
	for key in Data.PANEL_PARTS:
		var panel:=art.find_child(Data.PANEL_PARTS[key],true,false) as Node3D
		if panel: panel.visible=record.get("panels",{}).get(key,true)
	refresh_dents()
	var finish:String=record.get("finish","original")
	if not wreck_visual and record.components.chassis>0.0 and current_finish!=finish:
		FinishVisual.apply(art,id,finish)
		current_finish=finish
	if record.components.chassis>0.0:
		var missing:bool=record.components.windshield<=0.0
		if missing!=missing_glass:
			missing_glass=missing
			var body:=art.find_child("Body",true,false) as MeshInstance3D
			if body and body.mesh.get_surface_count()>1:
				if missing:
					if glass_hidden_material==null:
						glass_hidden_material=StandardMaterial3D.new()
						glass_hidden_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
						glass_hidden_material.albedo_color=Color(1,1,1,0)
					body.set_surface_override_material(1,glass_hidden_material)
				else: body.set_surface_override_material(1,null)
	if is_instance_valid(details): details.refresh(self)
	if is_instance_valid(inspection): inspection.refresh()
	if record.components.chassis<=0.0 and not wreck_visual:
		mark_wreck_visual()
	var shadow:=art.find_child("Shadow",true,false) as Node3D
	if shadow: shadow.hide()

func refresh_fire()->void:
	if Fire.burning(record):
		set_meta("title","Carro em chamas · afaste-se / H extintor")
		if not is_instance_valid(fire_art):
			fire_art=FireVisual.new()
			add_child(fire_art)
			fire_art.setup(dimensions)
	elif is_instance_valid(fire_art):
		fire_art.hide()
		fire_art.queue_free()
		fire_art=null
		set_meta("title","Carcaça destruída · H desmontar")

func toggle_panel(part_name:String)->bool:
	if Fire.burning(record) or not OPEN_ANGLES.has(part_name) or not is_instance_valid(art): return false
	var part:=art.find_child(part_name,true,false) as Node3D
	if not is_instance_valid(part) or not part.visible: return false
	var is_open:bool=not opened.get(part_name,false)
	opened[part_name]=is_open
	if is_instance_valid(details): details.refresh(self)
	if is_instance_valid(inspection): inspection.refresh()
	var angle:Vector3=Vector3(-90,0,0) if part_name=="Tailgate" and record.kind=="pickup" else OPEN_ANGLES[part_name]
	var target:Vector3=angle if is_open else Vector3.ZERO
	create_tween().set_trans(Tween.TRANS_QUAD).tween_property(part,"rotation_degrees",target,0.35)
	return true

func play_service_visual(action:String,key:String)->void:
	if is_instance_valid(details) and details.animate_service(self,action,key):
		last_service=[action,key]

func replay_service_visual()->bool:
	if last_service.is_empty() or record.components.chassis<=0.0: return false
	var action:String=last_service[0]
	var key:String=last_service[1]
	if ((key in ["engine","battery","radiator"] and action in ["repair","replace"]) or (action=="upgrade" and key in ["engine_tune","eco_kit"])) and not opened.get("Hood",false):
		toggle_panel("Hood")
	play_service_visual(action,key)
	return true

func detach_visual(key:String,kick:Vector3=Vector3.ZERO)->void:
	if not is_instance_valid(art) or not is_instance_valid(get_parent()): return
	var names:Array=[Data.PANEL_PARTS[key]] if Data.PANEL_PARTS.has(key) else Data.VISIBLE_PARTS.get(key,[])
	for part_name in names:
		var source:=art.find_child(part_name,true,false) as Node3D
		if not is_instance_valid(source) or not source.visible: continue
		var out:=source.global_position-global_position
		out.y=0.0
		var body:=Detachable.new()
		get_parent().add_child(body)
		body.setup(source,self,kick+out.normalized()*1.5+Vector3.UP*1.3)
		source.hide()

func refresh_dents()->void:
	if original_body==null: return
	var dents:Array=record.get("dents",[0.0,0.0,0.0,0.0])
	if dents==previous_dents: return
	previous_dents=dents.duplicate()
	var mesh:=art.find_child("Body",true,false) as MeshInstance3D
	if mesh:
		mesh.mesh=original_body if dents==[0.0,0.0,0.0,0.0] else BodyDamage.deformed(original_body,dents)
		current_finish=""

func mark_wreck_visual()->void:
	wreck_visual=true
	for node in art.find_children("*","MeshInstance3D",true,false):
		var mesh:=node as MeshInstance3D
		if mesh.name=="Shadow": continue
		for i in mesh.get_surface_override_material_count():
			var material:=mesh.get_active_material(i) as StandardMaterial3D
			if material:
				var burnt:=material.duplicate() as StandardMaterial3D
				burnt.albedo_color=Color(0.25,0.21,0.18)
				mesh.set_surface_override_material(i,burnt)
	set_meta("title","Carcaça destruída · H desmontar")
	stop()

func wreck_smoke()->void:
	# Short, stylized explosion flash. The blast is visual only; the wreck
	# condition is the persistent authoritative consequence.
	var flash:=OmniLight3D.new()
	add_child(flash)
	flash.position=Vector3(0,dimensions.y*0.6,-dimensions.z*0.25)
	flash.light_color=Color("#ff9c35")
	flash.light_energy=5.0
	flash.omni_range=6.0
	var fade:=create_tween()
	fade.tween_property(flash,"light_energy",0.0,0.35)
	fade.tween_callback(flash.queue_free)
	var flame:=CPUParticles3D.new()
	add_child(flame)
	flame.position=flash.position
	flame.emitting=false
	flame.amount=16
	flame.lifetime=0.4
	flame.one_shot=true
	flame.explosiveness=1.0
	flame.spread=180
	flame.gravity=Vector3(0,2,0)
	flame.initial_velocity_min=1.0
	flame.initial_velocity_max=4.0
	var spark:=SphereMesh.new()
	spark.radius=0.18
	spark.height=0.36
	var hot:=StandardMaterial3D.new()
	hot.albedo_color=Color("#ff9a28")
	hot.emission_enabled=true
	hot.emission=Color("#ff7c12")
	spark.material=hot
	flame.mesh=spark
	flame.finished.connect(flame.queue_free)
	flame.emitting=true
	var smoke:=CPUParticles3D.new()
	add_child(smoke)
	smoke.position=Vector3(0,dimensions.y*0.6,-dimensions.z*0.3)
	smoke.emitting=false
	smoke.amount=24
	smoke.lifetime=1.8
	smoke.one_shot=true
	smoke.explosiveness=0.8
	smoke.direction=Vector3.UP
	smoke.spread=70.0
	smoke.gravity=Vector3(0,0.6,0)
	smoke.initial_velocity_min=0.8
	smoke.initial_velocity_max=2.5
	smoke.scale_amount_min=0.4
	smoke.scale_amount_max=1.4
	var ball:=SphereMesh.new()
	ball.radius=0.3
	ball.height=0.6
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("#40403c")
	ball.material=mat
	smoke.mesh=ball
	smoke.finished.connect(smoke.queue_free)
	smoke.emitting=true

func apply_impact(travel:float,throttle:float,dt:float,impact:float,normal:Vector3)->void:
	var previous:Dictionary=record.components
	record.components=Mechanics.component_step(previous,travel,throttle,running,dt,impact,normal)
	if impact>=3.0:
		if not record.has("dents"): record.dents=[0.0,0.0,0.0,0.0]
		# Imported model faces +Z; vehicle local forward is -Z.
		var side:int=(1 if normal.x>0.0 else 0) if absf(normal.x)>absf(normal.z) else (3 if normal.z>0.0 else 2)
		record.dents[side]=minf(1.0,float(record.dents[side])+clampf((impact-3.0)*0.055,0.0,0.5))
		for key in Data.VISIBLE_PARTS:
			if previous[key]>0.0 and record.components[key]<=0.0:
				detach_visual(key,global_transform.basis*normal*impact*0.3)
				var material:String="rubber" if key.begins_with("tire_") else Data.STRIP_OUTPUT[key]
				part_broken.emit(self,key,material)
		if previous.chassis>0.0 and record.components.chassis<=0.0:
			Fire.ignite(record)
			stop()
			speed=0.0
			wreck_smoke()
			exploded.emit(self)
	refresh_parts()
	refresh_fire()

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
	if is_instance_valid(inspection): inspection.refresh()
	if lights_on: toggle_lights()
	transmission=Mechanics.transmission_reset()

func warning()->String:
	if record.components.chassis<=0.0: return "CARCAÇA DESTRUÍDA"
	if record.fuel<=0.01: return "SEM COMBUSTÍVEL"
	if record.components.engine<10: return "MOTOR DANIFICADO"
	if not running and record.components.battery<5: return "BATERIA DESCARREGADA"
	if Data.missing_wheels(record): return "RODAGEM INCOMPLETA"
	if record.components.chassis<15: return "CHASSI CRÍTICO"
	if record.components.radiator<25: return "RADIADOR DANIFICADO"
	if record.components.tank<35: return "TANQUE DANIFICADO"
	for key in ["tire_fl","tire_fr","tire_rl","tire_rr"]:
		if record.components[key]<25: return "PNEU DANIFICADO"
	if record.fuel<15: return "RESERVA DE COMBUSTÍVEL"
	return "" if running else "MOTOR DESLIGADO"

func drive(dt:float,throttle:float,steer:float,brake:bool)->void:
	var c:Dictionary=record.components
	if global_position.y<Terrain.WATER_Y-0.45 or c.chassis<=0.0 or c.engine<10.0 or c.tank<=0.0 or record.fuel<=0.01:
		stop()
	var upgrades:Dictionary=Data.Upgrades.performance(record)
	var grip:float=0.35+0.65*minf(minf(c.tire_fl,c.tire_fr),minf(c.tire_rl,c.tire_rr))/100.0
	grip*=0.5+0.5*minf(c.suspension,c.wheels)/100.0
	grip*=float(upgrades.traction)
	var power:float=(0.40+0.60*float(c.engine)/100.0)*(0.60+0.40*float(c.chassis)/100.0)
	power*=float(upgrades.power)
	var grade:float=0.0
	var water_factor:float=1.0
	if is_instance_valid(terrain_surface):
		var contact:Dictionary=Ground.contact(terrain_surface,global_position,rotation.y,dimensions.x*0.35,dimensions.z*0.36,dimensions)
		grade=-float(contact.grade)
		var wanted:=Vector3(contact.pitch,0,contact.roll)
		tilt_root.rotation=tilt_root.rotation.lerp(wanted,clampf(dt*8.0,0.0,1.0))
		water_factor=terrain_surface.profile.movement_factor(global_position,0.0,true)
	var slope_factor:=clampf(1.0-maxf(0.0,grade*signf(throttle))*0.95*float(upgrades.slope),0.48,1.0)
	var desired:float=throttle*(13.0 if throttle>=0 else 4.0)*power*grip*slope_factor*water_factor if running and not brake and not Data.missing_wheels(record) else 0.0
	var accel:float=8.0*float(upgrades.brake) if brake or desired*speed<0.0 else (3.8*power if absf(desired)>absf(speed) else 2.5)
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
	apply_impact(travel,throttle,dt,impact,normal)
	if lights_on:
		if not running: Mechanics.degrade(record.components,"battery",dt*0.04)
		if record.components.lights<10.0 or record.components.battery<5.0: toggle_lights()
	var leak:float=0.05*(1.0-float(c.tank)/35.0) if c.tank<35.0 else 0.0
	record.fuel=maxf(0.0,float(record.fuel)-dt*(leak+((0.025+Mechanics.BURN_RATE*absf(throttle))*float(upgrades.consumption) if running else 0.0)))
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
