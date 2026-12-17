extends SceneTree
## Reproduce CPU-side streaming timing (not rendered FPS).
const Stream=preload("res://systems/world/world_stream.gd")
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var world:=Stream.new()
	root.add_child(world)
	world.setup(638412,{},Vector3.ZERO)
	for at in [Vector3.ZERO,Vector3(250,0,0),Vector3(250,0,250),Vector3.ZERO]:
		world.set_focus(at)
		for i in range(15):
			await process_frame
	var water_vertices:=0
	var wet_sectors:=0
	for sector in world.regions.values():
		var mesh:ArrayMesh=sector.ground_bundle.water
		if mesh.get_surface_count()>0:
			wet_sectors+=1
			water_vertices+=mesh.surface_get_array_len(0)
	print("Water mesh vertices=%d (previous full grids=%d), wet sectors=%d"%[water_vertices,wet_sectors*123*123,wet_sectors])
	var stats:=world.generation_metrics()
	print("Stream regions=%d mean_ms=%.2f peak_ms=%.2f active=%d cache_hits=%d cache_size=%d cold_ms=%.2f warm_ms=%.2f"%[stats.count,stats.mean_ms,stats.peak_ms,stats.loaded,stats.cache_hits,stats.cache_size,stats.cold_mean_ms,stats.warm_mean_ms])
	world.queue_free()
	for i in range(5): await process_frame
	quit(0 if stats.loaded<=9 and stats.count>9 else 1)
