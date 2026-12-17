extends RefCounted
## Low-cost deformation from the four cumulative impact directions. The imported
## mesh is immutable; rebuilt visual arrays belong only to this vehicle.
static func deformed(original:Mesh,dents:Array)->ArrayMesh:
	var result:=ArrayMesh.new()
	var box:=original.get_aabb()
	for i in original.get_surface_count():
		var arrays:Array=original.surface_get_arrays(i)
		var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		for j in vertices.size():
			var v:=vertices[j]
			var x:=clampf((v.x-box.position.x)/maxf(box.size.x,0.001),0.0,1.0)
			var z:=clampf((v.z-box.position.z)/maxf(box.size.z,0.001),0.0,1.0)
			v.x+=box.size.x*0.12*(float(dents[0])*pow(1.0-x,4)-float(dents[1])*pow(x,4))
			v.z+=box.size.z*0.10*(float(dents[2])*pow(1.0-z,4)-float(dents[3])*pow(z,4))
			vertices[j]=v
		arrays[Mesh.ARRAY_VERTEX]=vertices
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		result.surface_set_material(i,original.surface_get_material(i))
	return result
