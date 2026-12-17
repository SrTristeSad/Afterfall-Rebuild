extends Node3D
## Presentation only. Every visible material derives from the authoritative
## machine buffers or active recipe. No pickups, collisions or resource writes.
const Art=preload("res://systems/world/furniture_art.gd")
const Model=preload("res://components/model_fit.gd")
const Machine=preload("res://systems/industry/machine.gd")
const Recipes=preload("res://systems/industry/recipes.gd")
const Catalog=preload("res://data/item_catalog.gd")
const METAL=Color("#687576")
const DARK=Color("#293332")
const HOT={"hot_iron":Color("#ff7f31"),"hot_steel":Color("#ffb64e"),"hot_aluminum":Color("#ffe7b4"),"hot_copper":Color("#ff5934"),"hot_plastic":Color("#e4c050"),"hot_glass":Color("#6be3c9")}
const RANGE_SQUARED=34.0*34.0
var kind:String
var status:Label3D
var lamp:MeshInstance3D
var progress_fill:MeshInstance3D
var moving:Node3D
var moving_second:Node3D
var active_fx:Node3D
var workpiece:Node3D
var input_display:Node3D
var output_display:Node3D
var last_input:Dictionary={}
var last_output:Dictionary={}
var active_id:String=""
var fx_items:Array[MeshInstance3D]=[]
var lamp_material:StandardMaterial3D
var current_state:String=""
var legacy_mold_until:float=-1.0
var legacy_mold_count:int=0
var input_at:Vector3
var output_at:Vector3
var work_at:Vector3
var front:float
var width:float

func part(parent:Node3D,at:Vector3,size:Vector3,color:Color,round_part:bool=false)->MeshInstance3D:
	return Art.add_part(parent,at,size,color,1.0,Vector3.ZERO,null,round_part)

func pivot(at:Vector3)->Node3D:
	var node:=Node3D.new()
	add_child(node)
	node.position=at
	return node

func setup(machine_kind:String)->void:
	kind=machine_kind
	var sz:Vector3=Art.SIZES[kind]
	width=sz.x
	front=-sz.z*0.5 if kind=="furnace" else sz.z*0.5
	input_at=Vector3(-sz.x*0.32,0.37,front+signf(front)*0.12)
	output_at=Vector3(sz.x*0.32,0.37,front+signf(front)*0.12)
	# Small trays are only displays; the structure retains its original collision.
	for x in [-1.0,1.0]:
		part(self,Vector3(x*sz.x*0.32,0.34,front+signf(front)*0.10),Vector3(sz.x*0.30,0.055,0.24),DARK)
	input_display=pivot(input_at)
	output_display=pivot(output_at)
	status=Label3D.new()
	status.name="MachineStatus"
	status.position=Vector3(0,sz.y+0.29,0)
	status.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	status.font_size=28
	status.pixel_size=0.0045
	status.outline_size=5
	status.modulate=Color("#e9f0dc")
	add_child(status)
	lamp=part(self,Vector3(sz.x*0.39,sz.y*0.68,front+signf(front)*0.025),Vector3(0.085,0.085,0.05),Color("#426557"))
	lamp_material=lamp.material_override
	lamp_material.emission_enabled=true
	part(self,Vector3(0,sz.y*0.79,front+signf(front)*0.023),Vector3(sz.x*0.40,0.065,0.048),DARK)
	progress_fill=part(self,Vector3(0,sz.y*0.79,front+signf(front)*0.05),Vector3(sz.x*0.38,0.042,0.025),Color("#e5ad59"))
	active_fx=pivot(Vector3.ZERO)
	match kind:
		"furnace":
			work_at=Vector3(0,0.49,-0.48)
			moving=pivot(Vector3(0,0.49,-0.48))
			var hot:=part(moving,Vector3.ZERO,Vector3(0.48,0.34,0.035),Color("#f68428"))
			var mat:StandardMaterial3D=hot.material_override
			mat.emission_enabled=true
			mat.emission=Color("#ff7620")
			mat.emission_energy_multiplier=1.6
			for i in 3:
				fx_items.append(part(active_fx,Vector3(0,1.18,0),Vector3(0.15,0.19,0.15),Color("#77796e"),true))
		"recycler":
			work_at=Vector3(0,0.83,0.40)
			moving=pivot(Vector3(0,1.04,0.36))
			part(moving,Vector3.ZERO,Vector3(0.39,0.13,0.17),METAL)
			part(moving,Vector3(0,-0.10,0),Vector3(0.16,0.12,0.15),DARK)
			part(self,Vector3(0,0.76,0.36),Vector3(0.45,0.07,0.25),DARK)
			fx_items.append(part(active_fx,Vector3(0,0.88,0.43),Vector3(0.065,0.19,0.065),Color("#ffae40"),true))
		"processor":
			work_at=Vector3(0,1.52,0)
			moving=pivot(Vector3(-0.23,1.45,0))
			moving_second=pivot(Vector3(0.23,1.45,0))
			for roller in [moving,moving_second]:
				var drum:=part(roller,Vector3.ZERO,Vector3(0.28,0.61,0.28),METAL,true)
				drum.rotation.x=PI*0.5
				for j in 6:
					var tooth:=part(roller,Vector3(cos(TAU*j/6.0)*0.14,sin(TAU*j/6.0)*0.14,0),Vector3(0.08,0.075,0.58),DARK)
					tooth.rotation.z=TAU*j/6.0
			for i in 3: fx_items.append(part(active_fx,Vector3.ZERO,Vector3(0.065,0.06,0.07),METAL))
		"sawmill":
			work_at=Vector3(0,1.12,0.06)
			moving=pivot(Vector3(0,1.20,0))
			var disc:=part(moving,Vector3.ZERO,Vector3(0.49,0.045,0.49),METAL,true)
			disc.rotation.x=PI*0.5
			for i in 12:
				var angle:=TAU*i/12.0
				var tooth:=part(moving,Vector3(cos(angle)*0.24,sin(angle)*0.24,0),Vector3(0.075,0.065,0.052),Color("#9fa7a1"))
				tooth.rotation.z=angle
			for i in 3: fx_items.append(part(active_fx,Vector3.ZERO,Vector3(0.055,0.055,0.055),Color("#c69b61")))
		"mixer":
			work_at=Vector3(0,1.48,0)
			moving=pivot(Vector3(0,1.48,0))
			part(moving,Vector3.ZERO,Vector3(0.11,0.16,0.11),METAL,true)
			part(moving,Vector3(0,0.055,0),Vector3(0.54,0.07,0.10),DARK)
			part(moving,Vector3(0,0.055,0),Vector3(0.10,0.07,0.54),METAL)
			for i in 3: fx_items.append(part(active_fx,Vector3.ZERO,Vector3(0.075,0.09,0.075),Color("#9eb4a5"),true))
		"assembler":
			work_at=Vector3(0,0.91,0.31)
			moving=pivot(Vector3(0,1.22,0.34))
			part(moving,Vector3.ZERO,Vector3(0.34,0.21,0.24),METAL)
			part(moving,Vector3(0,-0.15,0),Vector3(0.16,0.14,0.16),DARK)
			part(self,Vector3(0,0.83,0.32),Vector3(0.53,0.08,0.50),DARK)
			for i in 3: fx_items.append(part(active_fx,Vector3.ZERO,Vector3(0.028,0.10,0.028),Color("#ffd17a")))
	workpiece=pivot(work_at)
	active_fx.hide()
	progress_fill.hide()
	if kind=="furnace": moving.hide()

func show_material(parent:Node3D,id:String,at:Vector3,size:float)->void:
	if HOT.has(id):
		var shape:=part(parent,at+Vector3.UP*size*0.12,Vector3(size,size*0.24,size),HOT[id],true)
		var mat:StandardMaterial3D=shape.material_override
		mat.emission_enabled=true
		mat.emission=HOT[id]
		mat.emission_energy_multiplier=0.75
	elif Catalog.has(id):
		Model.attach(parent,Catalog.definition(id).model,at,size,true)

func clear_display(parent:Node3D)->void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func set_stock(parent:Node3D,stock:Dictionary)->void:
	clear_display(parent)
	var ids:Array=stock.keys()
	ids.sort()
	# A bounded sample, not one mesh per unit. Labels report exact quantities.
	for i in mini(3,ids.size()):
		show_material(parent,str(ids[i]),Vector3((i-1)*0.105,0.04,0),0.12)

func set_active_item(id:String)->void:
	if id==active_id: return
	active_id=id
	clear_display(workpiece)
	if not id.is_empty(): show_material(workpiece,id,Vector3.ZERO,0.24)

func pulse_legacy_mold(elapsed:float,count:int)->void:
	legacy_mold_until=elapsed+0.85
	legacy_mold_count=count

func sync(row:Dictionary,elapsed:float,legacy:RefCounted=null)->void:
	var input:Dictionary=row.input
	var output:Dictionary=row.output
	var active:bool=not Machine.idle(row)
	var progress:float=Machine.progress(row,elapsed)
	var recipe:String=str(row.active)
	var material:String=""
	var quick:=false
	if active:
		material=str(Recipes.RECIPES[recipe]["in"].keys()[0])
	elif legacy!=null:
		# The original quick process is a separate existing inventory, not
		# silently merged into the advanced machine buffers.
		if kind=="furnace" and (legacy.charge>0 or (legacy.liquid>0 and input.is_empty() and output.is_empty())):
			quick=true
			input={"scrap_iron":legacy.charge} if legacy.charge>0 else {}
			output={"hot_iron":legacy.liquid} if legacy.liquid>0 else {}
			active=legacy.charge>0
			progress=1.0-legacy.remaining/legacy.DURATION if active else 0.0
			material="scrap_iron" if active else ""
		elif kind=="recycler" and (elapsed<legacy_mold_until or (legacy.liquid>0 and input.is_empty() and output.is_empty())):
			quick=true
			input={"hot_iron":legacy.liquid} if legacy.liquid>0 else {}
			output={}
			active=elapsed<legacy_mold_until
			progress=clampf(1.0-(legacy_mold_until-elapsed)/0.85,0.0,1.0) if active else 0.0
			material="iron_bar" if active else ""
	if input!=last_input:
		last_input=input.duplicate()
		set_stock(input_display,input)
	if output!=last_output:
		last_output=output.duplicate()
		set_stock(output_display,output)
	set_active_item(material)
	var next_state:="active" if active else ("ready" if not output.is_empty() else ("waiting" if not input.is_empty() else "idle"))
	if next_state!=current_state:
		current_state=next_state
		var color:Color={"active":Color("#ffb54c"),"ready":Color("#5fe49b"),"waiting":Color("#83abd1"),"idle":Color("#40594e")}[current_state]
		lamp_material.albedo_color=color
		lamp_material.emission=color
		lamp_material.emission_energy_multiplier=1.2 if current_state!="idle" else 0.1
	var message:=("RÁPIDO · " if quick else "")+("PROCESSANDO %d%%"%roundi(progress*100.0) if active else ("PRODUTO PRONTO" if not output.is_empty() else ("MATERIAL EM ESPERA" if not input.is_empty() else "PARADA")))+"\nEntrada %d  |  Saída %d"%[Machine.total(input),Machine.total(output)]
	if quick and kind=="recycler" and active: message+="\nMoldando %d barra(s)"%legacy_mold_count
	if status.text!=message: status.text=message
	progress_fill.visible=active
	progress_fill.scale.x=maxf(0.015,progress)
	progress_fill.position.x=-(1.0-progress)*width*0.19
	active_fx.visible=active
	workpiece.visible=active
	var wave:=0.5+sin(elapsed*TAU*1.3)*0.5 if active else 0.0
	workpiece.position=work_at
	match kind:
		"furnace":
			moving.visible=active
			moving.scale.y=0.9+wave*0.15
			workpiece.position.z=-0.56
			for i in fx_items.size():
				var t:=fposmod(elapsed*0.7+i/3.0,1.0)
				fx_items[i].position=Vector3(sin(t*4.0+i)*0.11,1.17+t*0.67,0)
				fx_items[i].scale=Vector3.ONE*(0.5+t*1.1)
		"recycler":
			moving.position.y=1.04-wave*0.14
			fx_items[0].scale.y=0.65+wave*0.4
		"processor":
			moving.rotation.z=elapsed*4.0 if active else 0.0
			moving_second.rotation.z=-moving.rotation.z
			workpiece.position.y=1.64-progress*0.24
			for i in fx_items.size():
				fx_items[i].position=Vector3((i-1)*0.11,1.55+sin(elapsed*7.0+i)*0.12,0.18)
		"sawmill":
			moving.rotation.z=elapsed*9.0 if active else 0.0
			workpiece.position.x=lerpf(-0.58,0.58,progress)
			for i in fx_items.size():
				fx_items[i].position=Vector3(0.13+i*0.05,1.22+absf(sin(elapsed*8.0+i))*0.27,0.14+i*0.04)
		"mixer":
			moving.rotation.y=elapsed*3.0 if active else 0.0
			workpiece.position.y=1.46
			for i in fx_items.size():
				var a:=elapsed*3.0+i*TAU/3.0
				fx_items[i].position=Vector3(cos(a)*0.25,1.53,sin(a)*0.25)
		"assembler":
			moving.position.y=1.22-wave*0.20
			for i in fx_items.size():
				fx_items[i].position=Vector3((i-1)*0.11,0.99+absf(sin(elapsed*11.0+i))*0.13,0.44)
