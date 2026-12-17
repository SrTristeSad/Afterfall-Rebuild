extends StaticBody3D
## Uses the original licensed meshes; no replacement of the style or textures.
const Model=preload("res://components/model_fit.gd")
const Salvage=preload("res://systems/recycling/prop_salvage.gd")
const Detachable=preload("res://actors/vehicles/detachable_part.gd")
var art:Node3D
var progress:=0
var profile_id:String
var prop_title:String
var base_reward:Dictionary
var collision:CollisionShape3D

func setup(id:String,path:String,size:float,by_width:bool,title:String,base:Dictionary,steps:int)->void:
	profile_id=Salvage.profile_id(id)
	prop_title=title
	base_reward=base
	progress=steps
	art=Model.attach(self,path,Vector3.ZERO,size,by_width)
	if id in ["casa_cadeira","deposito_estante_vazia"]:
		split_furniture()
	for i in progress:
		hide_stage(i)
	collision=CollisionShape3D.new()
	add_child(collision)
	refresh_collision()
	refresh_title()

# The original chair and bookcase are single meshes. Partition triangles
# along existing height bands, preserving all surface attributes/materials.
# Only these two known models are partitioned.
func is_upper(v:Vector3,bounds:AABB)->bool:
	var y:float=(v.y-bounds.position.y)/maxf(bounds.size.y,0.001)
	if profile_id=="casa_cadeira": return y>0.52
	return (y>0.375 and y<0.43) or (y>0.65 and y<0.70) or y>0.92

func split_furniture()->void:
	var meshes:=art.find_children("*","MeshInstance3D",true,false)
	if meshes.size()!=1: return
	var source:=meshes[0] as MeshInstance3D
	var bounds:=source.get_aabb()
	var pieces:Array[ArrayMesh]=[ArrayMesh.new(),ArrayMesh.new()]
	var used_bounds:Array[AABB]=[AABB(),AABB()]
	var found:Array[bool]=[false,false]
	for surface in source.mesh.get_surface_count():
		var original:Array=source.mesh.surface_get_arrays(surface)
		var vertices:PackedVector3Array=original[Mesh.ARRAY_VERTEX]
		var indices:PackedInt32Array=original[Mesh.ARRAY_INDEX] if original[Mesh.ARRAY_INDEX]!=null else PackedInt32Array(range(vertices.size()))
		var groups:Array[PackedInt32Array]=[PackedInt32Array(),PackedInt32Array()]
		for i in range(0,indices.size()-2,3):
			var a:int=indices[i]
			var b:int=indices[i+1]
			var c:int=indices[i+2]
			var center:Vector3=(vertices[a]+vertices[b]+vertices[c])/3.0
			# Chair back triangles can span the whole support vertically; classify
			# them by their highest vertex so no invisible top remains in collision.
			if profile_id=="casa_cadeira": center.y=maxf(vertices[a].y,maxf(vertices[b].y,vertices[c].y))
			var target:int=0 if is_upper(center,bounds) else 1
			for index in [a,b,c]:
				groups[target].append(index)
				var point:Vector3=vertices[index]
				used_bounds[target]=used_bounds[target].expand(point) if found[target] else AABB(point,Vector3.ZERO)
				found[target]=true
		for target in 2:
			if groups[target].is_empty(): continue
			var arrays:=original.duplicate()
			arrays[Mesh.ARRAY_INDEX]=groups[target]
			pieces[target].add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			pieces[target].surface_set_material(pieces[target].get_surface_count()-1,source.get_active_material(surface))
	if not found[0] or not found[1]: return
	for target in 2:
		var part:=MeshInstance3D.new()
		part.name="SalvageUpper" if target==0 else "SalvageLower"
		part.mesh=pieces[target]
		part.mesh.custom_aabb=used_bounds[target]
		part.set_meta("salvage_bounds",used_bounds[target])
		source.get_parent().add_child(part)
		part.transform=source.transform
	source.hide()

func stage_nodes(index:int)->Array:
	var nodes:Array=[]
	for node_name in Salvage.PROFILES[profile_id][index].nodes:
		var node:=art.find_child(node_name,true,false) as Node3D
		if is_instance_valid(node): nodes.append(node)
	return nodes

func hide_stage(index:int)->void:
	for part in stage_nodes(index): part.hide()

func next_reward()->Dictionary:
	return Salvage.reward(profile_id,progress,base_reward)

func detach_current()->void:
	if progress>=Salvage.PROFILES[profile_id].size(): return
	for part:Node3D in stage_nodes(progress):
		if not part.visible: continue
		var body:=Detachable.new()
		get_parent().add_child(body)
		var direction:Vector3=part.global_position-global_position
		direction.y=0.0
		if direction.length()<0.01: direction=global_transform.basis.z
		body.setup(part,self,direction.normalized()*0.8+Vector3.UP*0.7)
	hide_stage(progress)
	progress+=1
	refresh_collision()
	refresh_title()

func refresh_collision()->void:
	var bounds:=AABB()
	var found:=false
	for node in art.find_children("*","MeshInstance3D",true,false):
		var mesh:=node as MeshInstance3D
		if not mesh.is_visible_in_tree(): continue
		var box:AABB=mesh.get_meta("salvage_bounds",mesh.get_aabb())
		box=(global_transform.affine_inverse()*mesh.global_transform)*box
		bounds=bounds.merge(box) if found else box
		found=true
	if found:
		var shape:=BoxShape3D.new()
		shape.size=bounds.size.max(Vector3.ONE*0.04)
		collision.shape=shape
		collision.position=bounds.get_center()

func refresh_title()->void:
	var steps:Array=Salvage.PROFILES[profile_id]
	if progress>=steps.size(): return
	set_meta("title","%s · %s (%d/%d)"%[prop_title,steps[progress].name,progress+1,steps.size()])
	set_meta("payload",next_reward())
