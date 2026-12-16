extends RefCounted
## Adaptado de Dead Harvest: normaliza modelos pelo limite real, preservando cena e animações.
static func attach(parent: Node3D, path: String, pos: Vector3, size: float, by_width: bool = false, mesh_filter: String = "") -> Node3D:
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("Modelo indisponível: " + path)
		return null
	var pivot := Node3D.new()
	parent.add_child(pivot)
	var item := packed.instantiate() as Node3D
	pivot.add_child(item)
	var bounds := AABB()
	var found := false
	var meshes: Array[Node] = item.find_children("*", "MeshInstance3D", true, false)
	if item is MeshInstance3D:
		meshes.append(item)
	for child in meshes:
		var mesh := child as MeshInstance3D
		if not mesh_filter.is_empty() and mesh.name!=mesh_filter:
			continue
		var box: AABB = (pivot.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
		bounds = bounds.merge(box) if found else box
		found = true
	if not found:
		pivot.queue_free()
		push_error("Modelo sem malha: " + path)
		return null
	var span: float = maxf(bounds.size.x, bounds.size.z) if by_width else bounds.size.y
	var factor := size / maxf(span, 0.001)
	item.scale *= factor
	item.position -= Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z) * factor
	pivot.set_meta("model_size", bounds.size * factor)
	pivot.position = pos
	return pivot
