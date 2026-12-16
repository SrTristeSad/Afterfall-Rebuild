extends RefCounted
## Placement uses the real physics world, not merely grid occupancy.
const Build=preload("res://systems/construction/build_layout.gd")
const Terrain=preload("res://systems/world/terrain.gd")
const DeviceArt=preload("res://systems/automation/device_art.gd")
const Furniture=preload("res://systems/world/furniture_art.gd")
const Storage=preload("res://systems/inventory/regional_storage.gd")

static func floor_height(region:Node3D,cell:Vector2i,records:Dictionary)->Dictionary:
	var lo:=INF
	var hi:=-INF
	for x in [-1.85,0.0,1.85]:
		for z in [-1.85,0.0,1.85]:
			var y:float=region.ground_at(cell.x*Build.CELL+x,cell.y*Build.CELL+z).y
			lo=minf(lo,y)
			hi=maxf(hi,y)
	var top:=hi+0.20
	for side in range(4):
		var other:Dictionary=records.get(Build.key(cell+Build.DIRECTIONS[side],"floor",0),{})
		if not other.is_empty():
			top=float(other.y)
			break
	if lo<Terrain.WATER_Y+0.10:
		return {"y":top,"reason":"Fundação precisa de terreno seco."}
	if hi-lo>0.55 or top<hi+0.10 or top>lo+0.80:
		return {"y":top,"reason":"Terreno muito inclinado ou desnível."}
	return {"y":top,"reason":""}

static func candidate(region:Node3D,cell:Vector2i,kind:String,turn:int,ignore_id:String="")->Dictionary:
	var records:Dictionary=Build.without(region.buildings,ignore_id)
	var floor_data:=floor_height(region,cell,records)
	var anchor:Dictionary=records.get(Build.key(cell,"floor",0),{})
	var y:float=float(anchor.y) if not anchor.is_empty() and kind!="floor" else floor_data.y
	var row:=Build.record(kind,cell,turn,y)
	var message:=Build.reason(records,row)
	if message.is_empty() and kind=="floor":
		message=floor_data.reason
	if message.is_empty() and kind=="chest" and region.storage.inventories.size()>=Storage.MAX_CONTAINERS and ignore_id.is_empty():
		message="Limite de recipientes neste setor."
	if message.is_empty() and kind=="ramp":
		var at:=Build.position_of(row)
		var side:Vector2i=Build.DIRECTIONS[turn]
		var landing:=at+Vector3(side.x,0,side.y)*1.78
		var ground:float=region.ground_at(landing.x,landing.z).y
		if ground<Terrain.WATER_Y+0.10 or ground>y-0.10 or ground<y-0.65:
			message="A saída da rampa precisa de chão seco e próximo."
	if message.is_empty():
		message=physics_reason(region,row,ignore_id)
	return {"row":row,"reason":message}

static func physics_reason(region:Node3D,row:Dictionary,ignore_id:String="")->String:
	var center:=Vector3.ZERO
	var size:=Vector3.ONE
	match str(row.kind):
		"floor":
			center=Vector3(0,1.80,0)
			size=Vector3(3.76,3.54,3.76)
		"wall","door","window":
			center=Vector3(0,1.30,0)
			size=Vector3(3.60,2.49,0.18)
		"fence","gate":
			center=Vector3(0,0.64,0)
			size=Vector3(3.59,1.20,0.18)
		"roof":
			center=Vector3(0,Build.HEIGHT+0.08,0)
			size=Vector3(3.82,0.12,3.82)
		"ramp":
			center=Vector3(0,0.48,-0.94)
			size=Vector3(1.61,0.94,1.70)
		"chest":
			center=Vector3(0,0.41,0)
			size=Vector3(1.36,0.76,0.86)
		"bed":
			center=Vector3(0,0.36,0)
			size=Vector3(1.22,0.65,2.25)
		"bench":
			center=Vector3(0,0.51,0)
			size=Vector3(1.42,0.96,0.84)
	if row.kind in Build.MACHINE_KINDS:
		var bounds:Vector3=Furniture.SIZES[row.kind]
		center=Vector3(0,bounds.y*0.5+0.015,0)
		size=bounds+Vector3(-0.02,-0.04,-0.02)
	if DeviceArt.SIZES.has(row.kind):
		var bounds:Vector3=DeviceArt.SIZES[row.kind]
		center=Vector3(0,bounds.y*0.5+0.015,0)
		size=bounds+Vector3(-0.02,-0.04,-0.02)
	var basis:=Basis(Vector3.UP,float(row.turn)*PI/2.0)
	var shape:=BoxShape3D.new()
	shape.size=size
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=shape
	query.transform=region.global_transform*Transform3D(basis,Build.position_of(row)+basis*center)
	query.collision_mask=7
	query.collide_with_areas=true
	if region.build_nodes.has(ignore_id):
		query.exclude=[region.build_nodes[ignore_id].get_rid()]
	var overlaps:=region.get_world_3d().direct_space_state.intersect_shape(query,1)
	return "" if overlaps.is_empty() else "Espaço ocupado por personagem, objeto ou construção."
