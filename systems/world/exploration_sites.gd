extends RefCounted
## Additional destinations are additive to 0.1.0's original site layout:
## no existing house, outpost, seed, terrain, or local loot ID is repurposed.
const Layout = preload("res://systems/world/world_layout.gd")
const Terrain = preload("res://systems/world/terrain.gd")
const Furniture = preload("res://systems/world/furniture_art.gd")
const TYPES := ["depot","garage","rural","clinic","store"]
const TITLES := {"depot":"Depósito de distribuição","garage":"Oficina mecânica","rural":"Propriedade rural","clinic":"Posto médico","store":"Mercearia"}
const FOOTPRINT := Vector2(10,8)
const FIXED := {Vector2i(-1,0):"depot",Vector2i(0,-1):"rural",Vector2i(1,1):"garage",Vector2i(-1,1):"clinic",Vector2i(-1,-1):"store"}

static func choose(seed_value: int, coord: Vector2i, terrain: RefCounted) -> Dictionary:
	if coord==Vector2i.ZERO:
		return {}
	var rng := RandomNumberGenerator.new()
	rng.seed=seed_value^4387195
	if not FIXED.has(coord) and rng.randf()>0.63:
		return {}
	var kind: String=FIXED.get(coord,TYPES[rng.randi_range(0,TYPES.size()-1)])
	# The main northbound road is x=0 and the east/west road z=16.
	# Search stable dry building plots and the access strip from that road.
	var options: Array[Vector2]=[]
	for x in [-34,-26,-18,-12,12,18,26,34]:
		for z in [28,34,40]:
			options.append(Vector2(x,z))
	var shift := rng.randi_range(0,options.size()-1)
	var best: Dictionary={}
	var best_score := INF
	for i in range(options.size()):
		var at: Vector2=options[(i+shift)%options.size()]
		var low := INF
		var high := -INF
		var dry := true
		for z in range(-5,6):
			for x in range(-6,7):
				var h: float=terrain.height_at(at.x+x,at.y+z)
				low=minf(low,h)
				high=maxf(high,h)
				dry=dry and h>Terrain.WATER_Y+0.10
		if not dry or high-low>1.4:
			continue
		var approach: float=terrain.height_at(at.x,at.y-8)
		var road: float=terrain.height_at(at.x,16)
		if approach<Terrain.WATER_Y+0.10 or road<Terrain.WATER_Y+0.10 or absf(approach-high)>1.8:
			continue
		var score: float=high-low+absf(approach-high)*0.35+absf(float(at.y)-28.0)*0.006
		if score<best_score:
			best_score=score
			best={"kind":kind,"title":TITLES[kind],"at":at,"base":high+0.06,"low":low}
	return best

static func near(plan: Dictionary, p: Vector2, margin: float=2.0) -> bool:
	if plan.is_empty():
		return false
	var at: Vector2=plan.at
	return (absf(p.x-at.x)<FOOTPRINT.x/2+margin and absf(p.y-at.y)<FOOTPRINT.y/2+margin) or (absf(p.x-at.x)<2.0+margin and p.y>16.0-margin and p.y<at.y+margin)

static func build(region: Node3D, plan: Dictionary) -> void:
	if plan.is_empty():
		return
	var site := Node3D.new()
	site.name="Site_"+str(plan.kind)
	region.add_child(site)
	var at: Vector2=plan.at
	site.position=Vector3(at.x,float(plan.base),at.y)
	var concrete := Color("#777b72")
	var depth := float(plan.base)-float(plan.low)+0.18
	region.box(site,Vector3(0,0.12-depth/2,0),Vector3(10,depth,8),concrete)
	# Walkable ramp connects the raised slab to terrain; solid foundation
	# spans the full difference, rather than floating on an uneven parcel.
	var approach: float=region.terrain.height_at(at.x,at.y-8)
	var dy: float=float(plan.base)+0.12-approach
	var ramp: Node3D=region.box(site,Vector3(0,(approach-float(plan.base)+0.12)/2-0.07,-6),Vector3(2.8,0.14,sqrt(16+dy*dy)),concrete)
	ramp.rotation.x=-atan2(dy,4.0)
	var palettes := {"depot":Color("#7c8174"),"garage":Color("#757d80"),"rural":Color("#91765b"),"clinic":Color("#c5c6b9"),"store":Color("#b6a188")}
	var wall: Color=palettes[plan.kind]
	var roof := Color("#505b55")
	var trim := wall.darkened(0.25)
	region.box(site,Vector3(0,1.72,3.9),Vector3(10,3.2,0.20),wall)
	for x in [-4.9,4.9]:
		region.box(site,Vector3(x,1.72,0),Vector3(0.20,3.2,7.8),wall)
	for x in [-3.4,3.4]:
		region.box(site,Vector3(x,1.72,-3.9),Vector3(3.0,3.2,0.22),wall)
	region.box(site,Vector3(0,2.99,-3.9),Vector3(4,0.66,0.22),trim)
	# Roof overhang and ribs differentiate the light industrial structures.
	for side in [-1.0,1.0]:
		var panel: Node3D=region.box(site,Vector3(side*2.63,3.75,0),Vector3(5.62,0.14,8.65),roof)
		panel.rotation.z=-side*deg_to_rad(11)
		for i in range(7):
			region.box(panel,Vector3(0,0.09,-3.9+i*1.3),Vector3(5.62,0.055,0.08),roof.lightened(0.15),false)
	# Front opening is always traversable; both pillars and trim are solid.
	for x in [-1.9,1.9]:
		region.box(site,Vector3(x,1.45,-4.0),Vector3(0.18,2.65,0.30),trim)
	var sign := Label3D.new()
	sign.text=str(plan.title).to_upper()
	sign.font_size=64
	sign.pixel_size=0.0055
	sign.position=Vector3(0,3.13,-4.11)
	sign.rotation.y=PI
	sign.modulate=Color("#ece5d3")
	site.add_child(sign)
	match str(plan.kind):
		"depot":
			# Shelving, cartons and a loading-side salvage object.
			stash(region,site,"deposito_caixa",Vector3(-3.4,0.12,1.5),{"scrap_iron":5+posmod(region.seed_value,5),"wood":4,"clean_water":2})
			stash(region,site,"deposito_estoque",Vector3(3.4,0.12,2.3),{"scrap_iron":4,"canned_food":3})
			region.add_prop(site,"res://assets/furniture/bookcaseOpen.glb",Vector3(3.6,0.12,0),1.85)
			region.pickup("deposito_entulho","recovered_rubble",4,Vector3(-1.6,0.12,2.8),0.46,site)
			region.pickup("deposito_aparelho","salvaged_appliance",1,Vector3(0.2,0.12,2.8),0.55,site)
			region.pickup("deposito_placa","scrap_iron",3,Vector3(-3.2,0.12,-1.6),0.55,site)
		"garage":
			var truck: Node3D=region.add_prop(site,"res://assets/car/truck.glb",Vector3(1.9,0.12,0.6),5.8,true,true)
			truck.rotation.y=PI/2
			salvage(region,truck,"oficina_caminhao","Caminhão abandonado",{"scrap_iron":10+posmod(region.seed_value,5)})
			var bench := StaticBody3D.new()
			site.add_child(bench)
			bench.position=Vector3(-3.4,0.12,2.3)
			Furniture.attach(bench,"bench")
			var bounds: Vector3=Furniture.SIZES.bench
			region.collider(bench,Vector3(0,bounds.y/2,0),bounds)
			region.register_target(bench,"oficina_bancada","Bancada de recuperação","bench")
			stash(region,site,"oficina_pecas",Vector3(-3.5,0.12,-1.7),{"scrap_iron":4,"wood":3})
			region.pickup("oficina_pneu","salvaged_tire",1,Vector3(-1.7,0.12,-2.7),0.46,site)
			region.pickup("oficina_motor","salvaged_motor",1,Vector3(-3.2,0.12,0),0.46,site)
			region.pickup("oficina_parachoque","scrap_iron",4,Vector3(0,0.12,-2.8),0.85,site,"res://assets/car/debris-bumper.glb")
		"rural":
			stash(region,site,"rural_despensa",Vector3(-3.4,0.12,2.3),{"apple":4,"clean_water":4,"canned_food":2,"cloth":4})
			stash(region,site,"rural_lenha",Vector3(3.4,0.12,1.9),{"wood":8})
			region.pickup("rural_sementes_alface","seed_greens",3,Vector3(-3.4,1.08,-1.5),0.25,site)
			region.pickup("rural_sementes_cenoura","seed_carrot",3,Vector3(-2.9,1.08,-1.5),0.25,site)
			region.pickup("rural_sementes_tomate","seed_tomato",3,Vector3(-3.4,1.08,-1.15),0.25,site)
			var bed: Node3D=region.add_prop(site,"res://assets/furniture/bedSingle.glb",Vector3(3.4,0.12,-1.5),0.68)
			region.register_target(bed,"rural_cama","Cama da propriedade","rest")
			region.pickup("rural_mochila","backpack",1,Vector3(0.95,0.12,2.7),0.45,site)
			region.add_prop(site,"res://assets/furniture/table.glb",Vector3(-3.4,0.12,-1.5),0.92)
			region.pickup("rural_aparelho","salvaged_appliance",1,Vector3(0,0.12,0.5),0.45,site)
		"clinic":
			var desk: Node3D=region.add_prop(site,"res://assets/furniture/desk.glb",Vector3(-3.2,0.12,2.2),0.9)
			region.register_storage("clinica_medicamentos",desk,"Armário de medicamentos",{"bandage":3,"medkit":1})
			var bed: Node3D=region.add_prop(site,"res://assets/furniture/bedSingle.glb",Vector3(3.2,0.12,1.5),0.68)
			region.register_target(bed,"clinica_cama","Leito • descansar","rest")
			region.pickup("clinica_eletronico","salvaged_electronics",1,Vector3(-3.2,1.05,2.2),0.35,site)
			stash(region,site,"clinica_suprimentos",Vector3(-3.4,0.12,-1.4),{"clean_water":3,"bandage":1,"cloth":6})
		"store":
			var fridge: Node3D=region.add_prop(site,"res://assets/furniture/kitchenFridge.glb",Vector3(-3.9,0.12,2.1),1.85)
			region.register_storage("mercearia_geladeira",fridge,"Geladeira desligada",{"clean_water":5})
			var cabinet: Node3D=region.add_prop(site,"res://assets/furniture/bookcaseOpen.glb",Vector3(3.8,0.12,2.1),1.85)
			region.register_storage("mercearia_prateleira",cabinet,"Prateleira de conservas",{"canned_food":6,"apple":3})
			region.pickup("mercearia_aparelho","salvaged_appliance",1,Vector3(-1.4,0.12,2.8),0.45,site)
			region.pickup("mercearia_vidro","scrap_glass",3,Vector3(0.4,0.12,2.9),0.35,site)
			stash(region,site,"mercearia_caixa",Vector3(3.4,0.12,-1.7),{"canned_food":3,"clean_water":2})

static func stash(region: Node3D, parent: Node3D, id: String, at: Vector3, items: Dictionary) -> void:
	var crate: Node3D=region.add_prop(parent,"res://assets/furniture/cardboardBoxClosed.glb",at,0.73)
	region.register_storage(id,crate,"Caixa de armazenamento",items)

static func salvage(region: Node3D,node: Node3D,id: String,title: String,items: Dictionary) -> void:
	if not region.collected.has(id):
		region.register_target(node,id,title+" • recuperar sucata","salvage",items)
