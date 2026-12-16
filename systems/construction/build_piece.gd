extends StaticBody3D
## Visible timber panels share the same authoritative collision envelope;
## frame/leaf are distinct so doors and gates actually open.
const Layout=preload("res://systems/construction/build_layout.gd")
const Model=preload("res://components/model_fit.gd")
const DeviceArt=preload("res://systems/automation/device_art.gd")
const Furniture=preload("res://systems/world/furniture_art.gd")
const WOOD:=Color("#9a7955")
const DARK:=Color("#5c4937")
const TRIM:=Color("#716857")
const METAL:=Color("#6f7776")
var row:Dictionary={}
var preview:bool=false
var tint:StandardMaterial3D
var leaf:Node3D
var leaf_shape:CollisionShape3D
var hinge:=Vector3.ZERO
var leaf_offset:=Vector3.ZERO

func configure(data:Dictionary,ghost:bool=false)->void:
	row=data
	preview=ghost
	collision_layer=0 if ghost else 1
	collision_mask=0
	if ghost:
		tint=StandardMaterial3D.new()
		tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		tint.albedo_color=Color(0.36,0.78,0.46,0.48)

func _ready()->void:
	rotation.y=float(row.turn)*PI/2.0
	match str(row.kind):
		"floor":
			deck(Vector3(0,-0.10,0),Vector3(3.98,0.20,3.98))
			for x in [-1.62,1.62]:
				for z in [-1.62,1.62]:
					part(self,Vector3(x,-0.37,z),Vector3(0.24,0.56,0.24),DARK,false)
		"roof":
			deck(Vector3(0,Layout.HEIGHT+0.075,0),Vector3(4.04,0.15,4.04))
			box(self,Vector3(0,Layout.HEIGHT+0.163,0),Vector3(4.04,0.025,4.04),Color("#626f70"),false)
		"wall":
			panel(Vector3(0,Layout.HEIGHT*0.5,0),Vector3(3.94,Layout.HEIGHT,0.19))
		"door":
			panel(Vector3(-1.35,1.30,0),Vector3(1.24,2.60,0.19))
			panel(Vector3(1.35,1.30,0),Vector3(1.24,2.60,0.19))
			panel(Vector3(0,2.40,0),Vector3(1.46,0.40,0.19))
			make_leaf(1.42,2.16)
		"window":
			panel(Vector3(0,0.47,0),Vector3(3.94,0.94,0.19))
			panel(Vector3(0,2.30,0),Vector3(3.94,0.60,0.19))
			for x in [-1.43,1.43]:
				panel(Vector3(x,1.47,0),Vector3(1.08,1.06,0.19))
			box(self,Vector3(0,0.93,0),Vector3(1.86,0.07,0.28),DARK,true)
		"fence":
			fence_panel(self,3.94,1.30)
			collider(Vector3(0,0.66,0),Vector3(3.94,1.32,0.15))
		"gate":
			for x in [-1.84,1.84]:
				box(self,Vector3(x,0.73,0),Vector3(0.25,1.46,0.25),DARK,true)
			make_leaf(3.40,1.32)
		"ramp":
			var pivot:=Node3D.new()
			add_child(pivot)
			pivot.position=Vector3(0,-0.20,-0.90)
			pivot.rotation.x=-atan2(0.38,1.8)
			for i in range(6):
				box(pivot,Vector3(0,0,-0.75+i*0.30),Vector3(1.65,0.12,0.29),WOOD.lightened(0.035*(i%3)),false)
			collider(pivot.position,Vector3(1.65,0.12,1.84),pivot.rotation.x)
		"chest":
			box(self,Vector3(0,0.36,0),Vector3(1.25,0.66,0.75),WOOD,true)
			box(self,Vector3(0,0.74,0),Vector3(1.32,0.12,0.82),DARK,false)
			for x in [-0.48,0.48]:
				box(self,Vector3(x,0.40,0),Vector3(0.10,0.76,0.78),TRIM,false)
			box(self,Vector3(0,0.60,0.40),Vector3(0.16,0.15,0.045),METAL,false)
		"bed":
			var model:=Model.attach(self,"res://assets/furniture/bedSingle.glb",Vector3.ZERO,0.66)
			if model!=null:
				var bounds:Vector3=model.get_meta("model_size")
				collider(Vector3(0,bounds.y*0.5,0),bounds)
		"bench":
			Furniture.attach(self,"bench",1.0,Vector3.ZERO,tint if preview else null)
			collider(Vector3(0,0.5,0),Furniture.SIZES.bench)
		"furnace","recycler","processor","sawmill","mixer","assembler":
			Furniture.attach(self,row.kind,1.0,Vector3.ZERO,tint if preview else null)
			var bounds:Vector3=Furniture.SIZES[row.kind]
			collider(Vector3(0,bounds.y*0.5,0),bounds)
	if DeviceArt.SIZES.has(row.kind):
		DeviceArt.attach(self,row.kind,tint if preview else null)
		var bounds:Vector3=DeviceArt.SIZES[row.kind]
		collider(Vector3(0,bounds.y*0.5,0),bounds)
	batch_boards()
	if preview:
		for mesh in find_children("*","MeshInstance3D",true,false):
			mesh.material_override=tint
			mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func material(color:Color)->Material:
	if preview:
		return tint
	var m:=StandardMaterial3D.new()
	m.albedo_color=color
	m.roughness=0.88
	return m

func box(parent:Node3D,at:Vector3,size:Vector3,color:Color,solid:bool=false)->void:
	var mesh:=MeshInstance3D.new()
	var shape:=BoxMesh.new()
	shape.size=size
	mesh.mesh=shape
	mesh.set_meta("build_board",true)
	mesh.material_override=material(color)
	parent.add_child(mesh)
	mesh.position=at
	if solid:
		collider(at,size)

func collider(at:Vector3,size:Vector3,angle:float=0.0)->CollisionShape3D:
	if preview:
		return null
	var col:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=size
	col.shape=shape
	add_child(col)
	col.position=at
	col.rotation.x=angle
	return col

func part(parent:Node3D,at:Vector3,size:Vector3,color:Color,solid:bool)->void:
	box(parent,at,size,color,solid)

func deck(at:Vector3,size:Vector3)->void:
	box(self,at-Vector3.UP*0.035,Vector3(size.x,size.y-0.07,size.z),DARK)
	for i in range(10):
		var z:float=(float(i)+0.5)*size.z/10.0-size.z*0.5
		box(self,at+Vector3(0,0.035,z),Vector3(size.x,0.07,size.z/10.0-0.009),WOOD.lightened(0.03*(i%3)))
	collider(at,size)

func panel(at:Vector3,size:Vector3)->void:
	box(self,at,Vector3(size.x,size.y,size.z*0.55),DARK)
	var count:=maxi(1,ceili(size.y/0.29))
	for i in range(count):
		var y:float=(float(i)+0.5)*size.y/count-size.y*0.5
		box(self,at+Vector3(0,y,0),Vector3(size.x-0.012,size.y/count-0.012,size.z*0.86),WOOD.lightened(0.028*(i%3)))
	for x in [-1.0,1.0]:
		box(self,at+Vector3(x*(size.x*0.5-0.055),0,0),Vector3(0.11,size.y,size.z),DARK)
	collider(at,size)

func fence_panel(parent:Node3D,width:float,height:float)->void:
	var count:=ceili(width/0.33)
	for i in range(count):
		var x:float=(i+0.5)*width/count-width*0.5
		box(parent,Vector3(x,height*0.5,0),Vector3(0.17,height,0.08),WOOD.lightened(0.03*(i%3)))
	for y in [0.30,height-0.27]:
		box(parent,Vector3(0,y,0),Vector3(width,0.14,0.15),DARK)

func make_leaf(width:float,height:float)->void:
	hinge=Vector3(-width*0.5,0,0)
	leaf_offset=Vector3(width*0.5,height*0.5+0.025,0)
	leaf=Node3D.new()
	add_child(leaf)
	leaf.position=hinge
	var face:=Node3D.new()
	leaf.add_child(face)
	face.position.x=width*0.5
	if row.kind=="gate":
		fence_panel(face,width,height)
	else:
		for i in range(7):
			box(face,Vector3((i+0.5)*width/7.0-width*0.5,height*0.5+0.025,0),Vector3(width/7.0-0.008,height,0.11),WOOD.lightened(0.04*(i%3)))
		for y in [0.22,height-0.20]:
			box(face,Vector3(0,y,0),Vector3(width,0.12,0.15),DARK)
		box(face,Vector3(width*0.36,1.05,0.11),Vector3(0.13,0.08,0.06),METAL)
	leaf_shape=collider(hinge+leaf_offset,Vector3(width,height,0.15))
	set_open(bool(row.open))

func set_open(opened:bool)->void:
	row.open=opened
	if leaf==null:
		return
	leaf.rotation.y=-PI*0.5 if opened else 0.0
	if leaf_shape!=null:
		leaf_shape.position=hinge+leaf_offset.rotated(Vector3.UP,leaf.rotation.y)
		leaf_shape.rotation.y=leaf.rotation.y

func show_valid(valid:bool)->void:
	if tint!=null:
		tint.albedo_color=Color(0.33,0.80,0.45,0.48) if valid else Color(0.85,0.24,0.18,0.48)

func batch_boards()->void:
	# Per-piece batches reduce the count of draw calls, while swing leaves
	# keep their own pivot and stay individually animated.
	var groups:Dictionary={}
	for node in find_children("*","MeshInstance3D",true,false):
		if not node.has_meta("build_board"):
			continue
		var parent:Node3D=node.get_parent()
		var key:String="%d:%s" % [parent.get_instance_id(),node.material_override.albedo_color.to_html()]
		if not groups.has(key):
			groups[key]=[]
		groups[key].append(node)
	for group in groups.values():
		if group.size()<2:
			continue
		var parent:Node3D=group[0].get_parent()
		var surface:=SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for piece in group:
			surface.append_from(piece.mesh,0,piece.transform)
		var merged:=MeshInstance3D.new()
		merged.mesh=surface.commit()
		merged.material_override=group[0].material_override
		parent.add_child(merged)
		for piece in group:
			parent.remove_child(piece)
			piece.free()

func can_toggle()->bool:
	if leaf_shape==null:
		return false
	var angle:=0.0 if row.open else -PI*0.5
	var probe:=BoxShape3D.new()
	probe.size=leaf_shape.shape.size-Vector3(0.05,0.05,0.035)
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=probe
	query.collision_mask=5
	query.exclude=[get_rid()]
	# Check the entire swing, not merely the endpoint.
	for i in range(1,7):
		var sample:=lerpf(leaf.rotation.y,angle,float(i)/6.0)
		query.transform=global_transform*Transform3D(Basis(Vector3.UP,sample),hinge+leaf_offset.rotated(Vector3.UP,sample))
		if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
			return false
	return true
