extends RefCounted
## Global height field. All regions sample identical world-space lattice points.
## Legacy origin heights remain byte-for-byte unchanged; outside blends into
## a continuous seeded field over 40 metres, including the original river.
const Terrain = preload("res://systems/world/terrain.gd")
const Layout = preload("res://systems/world/world_layout.gd")
const BLEND := 40.0
var seed_value: int
var center := Terrain.new()
var broad := FastNoiseLite.new()
var detail := FastNoiseLite.new()
var descriptions: Dictionary = {}
var pad_heights: Dictionary = {}

func configure(world_seed: int) -> void:
	seed_value = world_seed
	center.generate(world_seed,true)
	broad.seed = int(world_seed & 0x7fffffff)
	broad.frequency = 0.0065
	broad.fractal_octaves = 3
	detail.seed = int((world_seed ^ 83843) & 0x7fffffff)
	detail.frequency = 0.024
	detail.fractal_octaves = 2
	descriptions.clear()
	pad_heights.clear()
	for z in range(-Layout.RADIUS,Layout.RADIUS+1):
		for x in range(-Layout.RADIUS,Layout.RADIUS+1):
			var coord := Vector2i(x,z)
			var site := Layout.site(world_seed,coord)
			descriptions[coord] = site
			if coord != Vector2i.ZERO and site.kind != "forest":
				var point: Vector2 = Layout.origin(coord)+site.at
				pad_heights[coord] = maxf(0.35,natural_height(point))

func natural_height(p: Vector2) -> float:
	var base := 3.0 + broad.get_noise_2d(p.x,p.y)*7.0 + detail.get_noise_2d(p.x,p.y)*1.5
	base = maxf(0.15,base)
	var river := absf(p.x-center.river_x(p.y))
	var width := 4.5+1.1*sin(p.y*0.046+center.river_phase)
	# Continuation of the original meander, dry banks and deeper channel.
	var bed := lerpf(-3.5,0.0,smoothstep(0.0,width+3.0,river))
	var bank := smoothstep(width+3.0,width+22.0,river)
	return base*bank+bed

func vertex_height(p: Vector2) -> float:
	var clamped := p.clamp(Vector2.ONE*-Layout.HALF,Vector2.ONE*Layout.HALF)
	var distance := p.distance_to(clamped)
	if distance <= 0.0001:
		return center.height_at(p.x,p.y)
	var height := natural_height(p)
	var coord := Layout.coord_for(p.x,p.y)
	if pad_heights.has(coord):
		var site: Dictionary = descriptions[coord]
		var local := p-Layout.origin(coord)
		var d := local.distance_to(site.at)
		# Flat building footprint with a gradual transition; never touches a region edge.
		height = lerpf(float(pad_heights[coord]), height, smoothstep(11.0,23.0,d))
	if distance < BLEND:
		height = lerpf(center.height_at(clamped.x,clamped.y),height,smoothstep(0.0,BLEND,distance))
	return height

func build(coord: Vector2i) -> RefCounted:
	if coord == Vector2i.ZERO:
		return center
	var terrain := Terrain.new()
	terrain.river_side = center.river_side
	terrain.river_phase = center.river_phase
	terrain.heights.resize(Terrain.SIDE*Terrain.SIDE)
	var base := Layout.origin(coord)
	for z in range(Terrain.SIDE):
		for x in range(Terrain.SIDE):
			var point := base + Vector2(x*Terrain.STEP-Layout.HALF,z*Terrain.STEP-Layout.HALF)
			terrain.heights[z*Terrain.SIDE+x] = vertex_height(point)
	return terrain

func height_at(x: float,z: float) -> float:
	# Same diagonal and interpolation as Terrain.make_mesh; works even when
	# the region is not instantiated. The global lattice is aligned to 2m.
	var p := Vector2(x,z).clamp(Vector2.ONE*-Layout.EDGE,Vector2.ONE*Layout.EDGE)
	var base := Vector2(floorf(p.x/Terrain.STEP),floorf(p.y/Terrain.STEP))*Terrain.STEP
	var uv := (p-base)/Terrain.STEP
	var a := vertex_height(base)
	var b := vertex_height(base+Vector2(Terrain.STEP,0))
	var c := vertex_height(base+Vector2(0,Terrain.STEP))
	var d := vertex_height(base+Vector2.ONE*Terrain.STEP)
	if uv.x+uv.y <= 1.0:
		return a+(b-a)*uv.x+(c-a)*uv.y
	return d+(c-d)*(1.0-uv.x)+(b-d)*(1.0-uv.y)

func water_depth(x: float,z: float) -> float:
	return maxf(0.0,Terrain.WATER_Y-height_at(x,z))

func movement_factor(position: Vector3,foot_offset: float,vehicle: bool=false) -> float:
	var depth := minf(water_depth(position.x,position.z),Terrain.WATER_Y-(position.y-foot_offset))
	if depth <= 0.04:
		return 1.0
	return lerpf(1.0,0.32 if vehicle else 0.56,smoothstep(0.04,0.65,depth))

func swimming(position: Vector3,foot_offset: float=0.9) -> bool:
	return water_depth(position.x,position.z)>Terrain.SWIM_DEPTH and position.y-foot_offset<Terrain.WATER_Y-0.10

func swim_vertical_speed(position: Vector3,previous: float,dt: float) -> float:
	return center.swim_vertical_speed(position,previous,dt)
