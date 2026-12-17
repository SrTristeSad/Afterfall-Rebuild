extends Node3D
## Holds one shared world profile, one sky, and at most the 3×3 local window.
## Changes are data, captured before any scene is detached.
const Layout = preload("res://systems/world/world_layout.gd")
const Profile = preload("res://systems/world/world_terrain.gd")
const Sites = preload("res://systems/world/exploration_sites.gd")
const Region = preload("res://systems/world/region.gd")
const Vegetation = preload("res://systems/environment/vegetation_visuals.gd")
const Clock = preload("res://systems/environment/day_cycle.gd")
const Weather=preload("res://systems/environment/weather.gd")
const WaterAppearance=preload("res://systems/environment/water_appearance.gd")
const Terrain=preload("res://systems/world/terrain.gd")

var profile := Profile.new()
var vegetation := Vegetation.new()
var regions: Dictionary = {}
var state_by_key: Dictionary = {}
var pending: Array[Vector2i] = []
var desired: Array[Vector2i] = []
var visited: Dictionary = {}
var focus := Vector2i(999,999)
var world_seed: int
var ecology_time:float=0.0
var region_load_count:int=0
var region_load_total_usec:int=0
var region_load_peak_usec:int=0
var sky: ProceduralSkyMaterial
var sun: DirectionalLight3D
var environment: Environment
var weather:Dictionary={}
var water_state:Dictionary={}
var rain:MultiMeshInstance3D
var graphics:Dictionary={}
const CACHE_LIMIT=12
var terrain_cache:Dictionary={}
var cache_order:Array[Vector2i]=[]
var cache_hits:int=0
var warm_load_usec:int=0
var cold_load_usec:int=0

func setup(seed_value: int, states: Dictionary, spawn: Vector3, discovery: Dictionary = {},elapsed:float=0.0) -> void:
	ecology_time=elapsed
	world_seed=seed_value
	state_by_key=states.duplicate(true)
	visited=discovery.duplicate()
	for key in states:
		if not visited.has(key):
			visited[key]=""
	profile.configure(world_seed)
	make_sky()
	rain=Weather.make_rain(self)
	set_focus(spawn)

func set_focus(position_value: Vector3) -> void:
	var coord := Layout.coord_for(position_value.x,position_value.z)
	coord = coord.clamp(Vector2i.ONE*-Layout.RADIUS,Vector2i.ONE*Layout.RADIUS)
	if coord == focus:
		return
	focus=coord
	desired=Layout.neighborhood(focus)
	# Ensure a loaded collision surface before the player's next movement.
	if not regions.has(focus):
		load_region(focus)
	visited[Layout.key(focus)]=regions[focus].extra_site.get("kind","")
	pending.clear()
	for key in desired:
		if not regions.has(key):
			pending.append(key)

func _process(_dt: float) -> void:
	# Detach old nodes before adding more to cap scene memory. In normal play
	# the current and adjacent regions were already prefetched.
	for coord in regions.keys():
		if not desired.has(coord):
			unload_region(coord)
	if not pending.is_empty():
		var coord: Vector2i=pending.pop_front()
		if desired.has(coord) and not regions.has(coord):
			load_region(coord)

func load_region(coord: Vector2i) -> void:
	if not Layout.inside(coord) or regions.has(coord):
		return
	var started:=Time.get_ticks_usec()
	var region := Region.new()
	region.vegetation=vegetation
	var warm:=terrain_cache.has(coord)
	if warm:
		region.ground_bundle=terrain_cache[coord]
		cache_hits+=1
		cache_order.erase(coord)
	region.name="Region_%d_%d" % [coord.x,coord.y]
	var offset := Layout.origin(coord)
	add_child(region)
	region.position=Vector3(offset.x,0,offset.y)
	region.setup(world_seed,coord,profile,state_by_key.get(Layout.key(coord),{}))
	regions[coord]=region
	WaterAppearance.apply(region.water_material,water_state)
	remember_ground(coord,region.ground_bundle)
	if not graphics.is_empty():
		region.set_shrub_density(graphics.shrubs)
	var duration:=Time.get_ticks_usec()-started
	if warm:
		warm_load_usec+=duration
	else:
		cold_load_usec+=duration
	region_load_count+=1
	region_load_total_usec+=duration
	region_load_peak_usec=maxi(region_load_peak_usec,duration)

func generation_metrics()->Dictionary:
	return {"count":region_load_count,"mean_ms":float(region_load_total_usec)/1000.0/maxi(1,region_load_count),"peak_ms":float(region_load_peak_usec)/1000.0,"loaded":regions.size(),"cache_hits":cache_hits,"cache_size":terrain_cache.size(),"warm_mean_ms":float(warm_load_usec)/1000.0/maxi(1,cache_hits),"cold_mean_ms":float(cold_load_usec)/1000.0/maxi(1,region_load_count-cache_hits)}

func remember_ground(coord:Vector2i,bundle:Dictionary)->void:
	cache_order.erase(coord)
	terrain_cache[coord]=bundle
	cache_order.append(coord)
	if cache_order.size()>CACHE_LIMIT:
		terrain_cache.erase(cache_order.pop_front())

func apply_graphics(prefs:Dictionary)->void:
	graphics=prefs.duplicate()
	sun.shadow_enabled=prefs.shadows
	sun.directional_shadow_max_distance=float(prefs.distance)
	rain.set_budget(prefs.rain)
	refresh_water(ecology_time)
	for sector in regions.values():
		sector.set_shrub_density(prefs.shrubs)

func step_ecology(elapsed:float)->void:
	ecology_time=elapsed
	for sector in regions.values():
		sector.step_ecology(elapsed)

func refresh_machine_visuals(elapsed:float,observer:Vector3,legacy:RefCounted)->void:
	for sector in regions.values():
		sector.refresh_machine_visuals(elapsed,observer,legacy)

func capture(coord: Vector2i) -> void:
	if not regions.has(coord):
		return
	var region: Node3D = regions[coord]
	var key := Layout.key(coord)
	var snapshot: Dictionary=region.state_snapshot()
	if not snapshot.is_empty():
		state_by_key[key]=snapshot
	else:
		state_by_key.erase(key)

func unload_region(coord: Vector2i) -> void:
	if not regions.has(coord):
		return
	capture(coord)
	var region: Node3D=regions[coord]
	remember_ground(coord,region.ground_bundle)
	regions.erase(coord)
	remove_child(region)
	region.queue_free()

func active_region() -> Node3D:
	return regions.get(focus)

func region_for_target(target: Node3D) -> Node3D:
	if not is_instance_valid(target):
		return null
	var coord: Vector2i=target.get_meta("region_coord",Vector2i(999,999))
	return regions.get(coord)

func snapshot_regions() -> Dictionary:
	for coord in regions.keys():
		capture(coord)
	return state_by_key.duplicate(true)

# Wheel contacts use the same bridge/terrain surface as the regional physics.
func surface_height_at(x:float,z:float)->float:
	var coord:=Layout.coord_for(x,z)
	var sector:Node3D=regions.get(coord)
	if is_instance_valid(sector):
		var offset:=Layout.origin(coord)
		return sector.terrain.surface_height_at(x-offset.x,z-offset.y)
	return profile.height_at(x,z)

func ground_at(x: float,z: float) -> Vector3:
	return Vector3(x,profile.height_at(x,z),z)

func location() -> String:
	var desc: Dictionary=profile.descriptions.get(focus,{})
	return "%s · %d,%d" % [desc.get("title","Região"),focus.x,focus.y]

func map_data() -> Dictionary:
	var result: Dictionary={}
	for key in visited:
		var coord:=Layout.coord_from_key(key)
		if not Layout.inside(coord):
			continue
		var desc: Dictionary=profile.descriptions[coord]
		var kind: String=visited[key]
		result[key]={"kind":desc.kind,"title":desc.title,"extra":kind,"extra_title":Sites.TITLES.get(kind,"")}
	return result

func make_sky() -> void:
	var world_env := WorldEnvironment.new()
	environment=Environment.new()
	environment.background_mode=Environment.BG_SKY
	var sky_res := Sky.new()
	sky=ProceduralSkyMaterial.new()
	sky.sun_angle_max=16.0
	sky_res.sky_material=sky
	environment.sky=sky_res
	environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_sky_contribution=0.25
	environment.fog_enabled=true
	environment.fog_light_color=Color("#b6c6bc")
	environment.fog_density=0.0028
	world_env.environment=environment
	add_child(world_env)
	sun=DirectionalLight3D.new()
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=55.0
	add_child(sun)
	update_light(0)

func update_light(elapsed: float) -> void:
	var light := Clock.sample(elapsed)
	weather=Weather.sample(world_seed,elapsed)
	var cloud:float=weather.cloud
	var overcast:=Color("#778b91")
	sky.sky_top_color=light.top.lerp(overcast,cloud*0.64)
	sky.sky_horizon_color=light.horizon.lerp(overcast.lightened(0.18),cloud*0.56)
	sky.ground_bottom_color=light.ground
	sky.ground_horizon_color=light.horizon
	sun.light_color=light.sun_color
	sun.light_energy=light.sun_energy*(1.0-cloud*0.72)
	sun.rotation_degrees=Vector3(-float(light.elevation),float(light.azimuth),0)
	environment.ambient_light_color=light.ambient_color
	environment.ambient_light_energy=light.ambient_energy*(1.0-cloud*0.22)
	environment.fog_density=0.0028+float(weather.fog)
	environment.fog_light_color=light.horizon.lerp(Color("#acb9ba"),cloud)
	refresh_water(elapsed)

func refresh_water(elapsed:float)->void:
	var quality:int=0 if graphics.get("rain",240)<=60 else (2 if graphics.get("rain",240)>=360 else 1)
	water_state=WaterAppearance.sample(world_seed,elapsed,weather,sun.light_energy,sky.sky_horizon_color,quality)
	for sector in regions.values():
		WaterAppearance.apply(sector.water_material,water_state)

func sheltered_at(at: Vector3) -> bool:
	# Start above the player's head; only solid roofs, bridges and overhangs.
	var ray:=PhysicsRayQueryParameters3D.create(at+Vector3.UP*1.2,at+Vector3.UP*14.0,1)
	return not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func step_rain(at: Vector3,dt:float,underwater:bool) -> void:
	if rain!=null:
		rain.step(at,get_world_3d().direct_space_state,0.0 if underwater else float(weather.get("rain",0.0)),dt)

func water_view(underwater:bool) -> void:
	# Fog is global but only changed for this local single-player camera.
	if underwater:
		environment.fog_density=0.18
		environment.fog_light_color=Color("#365b62")
	else:
		environment.fog_density=0.0028+float(weather.get("fog",0.0))
		environment.fog_light_color=sky.sky_horizon_color
