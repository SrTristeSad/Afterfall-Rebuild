extends RefCounted
## Deterministic 9 × 9 region coordinate system. The origin preserves v0.0.5.
const SIZE := 244.0
const HALF := SIZE / 2.0
const RADIUS := 4
const EDGE := SIZE * (RADIUS + 0.5)
const MAX_REGIONS := (2 * RADIUS + 1) * (2 * RADIUS + 1)

static func coord_for(x: float, z: float) -> Vector2i:
	return Vector2i(floori((x + HALF)/SIZE), floori((z + HALF)/SIZE))

static func inside(coord: Vector2i) -> bool:
	return absi(coord.x) <= RADIUS and absi(coord.y) <= RADIUS

static func origin(coord: Vector2i) -> Vector2:
	return Vector2(coord) * SIZE

static func key(coord: Vector2i) -> String:
	return "%d,%d" % [coord.x, coord.y]

static func coord_from_key(value: String) -> Vector2i:
	var parts := value.split(",")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return Vector2i(9999,9999)
	var coord := Vector2i(parts[0].to_int(),parts[1].to_int())
	return coord if key(coord) == value else Vector2i(9999,9999)

static func region_seed(world_seed: int, coord: Vector2i) -> int:
	# Preserve the exact original RNG sequence and IDs in the origin.
	if coord == Vector2i.ZERO:
		return world_seed
	return world_seed ^ (coord.x * 73856093) ^ (coord.y * 19349663) ^ 83492791

static func site(world_seed: int, coord: Vector2i) -> Dictionary:
	if coord == Vector2i.ZERO:
		return {"kind":"origin", "at":Vector2.ZERO, "title":"Refúgio inicial", "tree_count":520}
	var rng := RandomNumberGenerator.new()
	rng.seed = region_seed(world_seed,coord) ^ 275347
	var roll := rng.randf()
	# Neighboring regions guarantee an initial reachable destination.
	var kind := "forest" if roll < 0.34 else ("house" if roll < 0.70 else "outpost")
	if coord == Vector2i(0,1):
		kind = "outpost"
	elif coord == Vector2i(1,0):
		kind = "house"
	var side := -1.0 if rng.randf() < 0.5 else 1.0
	var at := Vector2(side * rng.randf_range(17,25), rng.randf_range(-40,-27))
	var names := {"forest":"Bosque", "house":"Casa isolada", "outpost":"Posto de recuperação"}
	return {"kind":kind,"at":at,"title":names[kind],"tree_count":rng.randi_range(155,245)}

static func neighborhood(coord: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for z in range(-1,2):
		for x in range(-1,2):
			var candidate := coord + Vector2i(x,z)
			if inside(candidate):
				result.append(candidate)
	result.sort_custom(func(a: Vector2i,b: Vector2i) -> bool:
		var da := (a-coord).length_squared()
		var db := (b-coord).length_squared()
		return da < db if da != db else (a.y < b.y if a.y != b.y else a.x < b.x))
	return result
