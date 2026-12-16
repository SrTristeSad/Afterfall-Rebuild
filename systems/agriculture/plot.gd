extends Area3D
const Farm=preload("res://systems/agriculture/farm.gd")
var row:Dictionary
var art:RefCounted
var vegetation:RefCounted
var mesh:MeshInstance3D
var tree_mesh:MeshInstance3D
var shape_node:CollisionShape3D
var shown_stage:=-2
var shown_kind:=""
func configure(data:Dictionary,crops:RefCounted,trees:RefCounted)->void:
	row=data
	art=crops
	vegetation=trees
	collision_layer=2
	collision_mask=0
func _ready()->void:
	mesh=MeshInstance3D.new()
	add_child(mesh)
	tree_mesh=MeshInstance3D.new()
	add_child(tree_mesh)
	shape_node=CollisionShape3D.new()
	shape_node.shape=BoxShape3D.new()
	add_child(shape_node)
	refresh()
func refresh()->void:
	var phase:=Farm.stage(row)
	if shown_stage!=phase or shown_kind!=row.kind:
		shown_stage=phase
		shown_kind=row.kind
		mesh.mesh=art.mesh_for(row.kind if row.kind!="apple" else "",phase if row.kind!="apple" else -1)
		tree_mesh.visible=row.kind=="apple"
		if tree_mesh.visible:
			tree_mesh.mesh=vegetation.tree(false,1)
			tree_mesh.material_override=vegetation.wind_material()
			var height:float=[0.5,1.1,2.0,3.3][maxi(0,phase)]
			tree_mesh.scale=Vector3.ONE*height
		var h:float=1.4 if row.kind=="apple" else (0.36 if phase<2 else 0.65)
		shape_node.shape.size=Vector3(1.45,h,1.45)
		shape_node.position.y=h/2.0
	var title:String="Solo preparado" if row.kind=="" else Farm.CROPS[row.kind].title
	if row.kind!="":
		title+=" · %d%%" % roundi(float(row.progress)*100.0)
	set_meta("title",title+" · umidade %d%%" % roundi(float(row.moisture)*100.0))
