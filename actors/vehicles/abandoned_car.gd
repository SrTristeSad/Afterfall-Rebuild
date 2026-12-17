extends StaticBody3D
const Model=preload("res://components/model_fit.gd")
const Salvage=preload("res://systems/vehicles/donor_salvage.gd")
const Detachable=preload("res://actors/vehicles/detachable_part.gd")
var art:Node3D
var progress:int=0
var stock:int=6
var dimensions:Vector3

func setup(path:String,steps:int,metal:int)->void:
	stock=metal
	progress=steps
	art=Model.attach(self,path,Vector3.ZERO,4.2,true)
	dimensions=art.get_meta("model_size")
	var collider:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=dimensions
	collider.shape=shape
	collider.position.y=dimensions.y/2
	add_child(collider)
	var shadow:=art.find_child("Shadow",true,false) as Node3D
	if shadow: shadow.hide()
	for i in progress:
		set_part_visible(i,false)
	refresh_title()

func set_part_visible(index:int,visible:bool)->void:
	for node_name in Salvage.STEPS[index].nodes:
		var part:=art.find_child(node_name,true,false) as Node3D
		if part: part.visible=visible

func detach_current()->void:
	if progress>=Salvage.STEPS.size(): return
	for node_name in Salvage.STEPS[progress].nodes:
		var part:=art.find_child(node_name,true,false) as Node3D
		if not is_instance_valid(part) or not part.visible: continue
		var body:=Detachable.new()
		get_parent().add_child(body)
		var direction:=part.global_position-global_position
		direction.y=0.0
		body.setup(part,self,direction.normalized()*1.2+Vector3.UP)
	set_part_visible(progress,false)
	progress+=1
	refresh_title()

func refresh_title()->void:
	if progress>=Salvage.STEPS.size(): return
	set_meta("title","Desmontar: %s · %d/%d"%[Salvage.STEPS[progress].name,progress+1,Salvage.STEPS.size()])
