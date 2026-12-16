extends RefCounted
## Geometria das três estações iniciais, selecionada do Dead Harvest.
const SIZES := {"recycler":Vector3(1.25,1.25,0.9),"bench":Vector3(1.4,1.0,0.8),"furnace":Vector3(1.1,1.2,1.1),"processor":Vector3(1.45,1.5,1.12),"sawmill":Vector3(1.65,1.25,1.1),"mixer":Vector3(1.35,1.45,1.1),"assembler":Vector3(1.55,1.6,1.1)}
const WOOD := Color("8f6945")
const DARK := Color("62472f")
const EDGE := Color("b58a5c")
const METAL := Color("50595b")

static func add_part(parent: Node3D,at: Vector3,size: Vector3,tint: Color,factor: float,offset: Vector3,ghost: Material=null,round_part: bool=false) -> MeshInstance3D:
	var node:=MeshInstance3D.new()
	if round_part:
		var shape:=CylinderMesh.new()
		shape.height=size.y*factor
		shape.top_radius=size.x*factor*0.5
		shape.bottom_radius=shape.top_radius
		shape.radial_segments=10
		node.mesh=shape
	else:
		var shape:=BoxMesh.new()
		shape.size=size*factor
		node.mesh=shape
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=tint
	mat.roughness=0.87
	node.material_override=ghost if ghost!=null else mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	node.position=offset+at*factor
	return node

static func attach(parent: Node3D,kind: String,factor: float=1.0,offset: Vector3=Vector3.ZERO,ghost: Material=null) -> void:
	if not SIZES.has(kind): return
	var parts: Array=[]
	match kind:
		"recycler":
			var ochre:=Color("c1843c")
			parts.append([Vector3(0,0.12,0),Vector3(1.22,0.24,0.86),DARK])
			parts.append([Vector3(0,0.56,-0.08),Vector3(1.12,0.68,0.63),METAL])
			parts.append([Vector3(0,0.45,0.252),Vector3(0.85,0.27,0.06),DARK])
			parts.append([Vector3(0,0.31,0.32),Vector3(0.94,0.06,0.25),EDGE])
			for sign_x in [-1.0,1.0]:
				parts.append([Vector3(sign_x*0.55,0.99,0),Vector3(0.12,0.50,0.8),ochre])
				parts.append([Vector3(0,1.08,sign_x*0.36),Vector3(1.06,0.32,0.08),ochre])
				parts.append([Vector3(sign_x*0.23,1.05,0),Vector3(0.39,0.18,0.55),DARK])
			for i in range(6):
				parts.append([Vector3(-0.43+i*0.17,1.08,0.405),Vector3(0.08,0.14,0.018),DARK])
		"bench":
			for x in [-0.57,0.57]:
				for z in [-0.29,0.29]: parts.append([Vector3(x,0.44,z),Vector3(0.12,0.88,0.12),DARK])
			for i in range(5): parts.append([Vector3(0,0.93,-0.32+0.16*i),Vector3(1.4,0.14,0.155),WOOD.lightened(0.04*(i%3))])
			parts.append([Vector3(0,0.29,0),Vector3(1.18,0.09,0.60),EDGE])
			for z in [-0.29,0.29]: parts.append([Vector3(0,0.79,z),Vector3(1.25,0.16,0.10),DARK])
			parts.append([Vector3(0.53,0.86,-0.35),Vector3(0.22,0.15,0.16),METAL])
		"furnace":
			for i in range(5):
				for x in [-0.39,-0.13,0.13,0.39]:
					var tone: Color=Color("777169").lightened(0.045*((i+roundi(x*10)+10)%3))
					parts.append([Vector3(x,0.12+i*0.205,0.46),Vector3(0.25,0.195,0.17),tone])
					if i>2 or absf(x)>0.25: parts.append([Vector3(x,0.12+i*0.205,-0.46),Vector3(0.25,0.195,0.17),tone])
				for x in [-0.46,0.46]: parts.append([Vector3(x,0.12+i*0.205,0),Vector3(0.17,0.195,0.75),Color("706a62")])
			parts.append([Vector3(0,0.34,-0.37),Vector3(0.56,0.52,0.06),Color("282b2b")])
			parts.append([Vector3(0,1.09,0),Vector3(0.72,0.17,0.72),METAL,true])
		"processor","sawmill","mixer","assembler":
			var tint:Color={"processor":Color("#65756b"),"sawmill":Color("#b18a52"),"mixer":Color("#819b9c"),"assembler":Color("#7c8072")}[kind]
			var sz:Vector3=SIZES[kind]
			parts.append([Vector3(0,0.15,0),Vector3(sz.x,0.30,sz.z),METAL])
			for x in [-1.0,1.0]:
				parts.append([Vector3(x*(sz.x*0.5-0.10),0.65,0),Vector3(0.20,0.9,sz.z*0.85),tint.darkened(0.13)])
			parts.append([Vector3(0,0.68,0),Vector3(sz.x-0.24,0.56,sz.z-0.20),tint])
			parts.append([Vector3(0,0.56,sz.z*0.5-0.04),Vector3(sz.x*0.62,0.28,0.08),DARK])
			parts.append([Vector3(0,0.34,sz.z*0.5-0.065),Vector3(sz.x*0.7,0.10,0.13),METAL])
			match kind:
				"processor":
					parts.append([Vector3(0,1.14,0),Vector3(sz.x-0.18,0.40,sz.z-0.18),METAL])
					parts.append([Vector3(0,1.37,0),Vector3(sz.x-0.40,0.16,sz.z-0.40),DARK])
					for x in [-0.4,-0.2,0.0,0.2,0.4]:
						parts.append([Vector3(x,1.41,0),Vector3(0.1,0.10,0.56),tint])
				"sawmill":
					parts.append([Vector3(0,0.98,0),Vector3(sz.x,0.13,sz.z),METAL])
					for x in [-0.58,-0.3,0.0,0.3,0.58]:
						parts.append([Vector3(x,1.077,0),Vector3(0.14,0.10,0.85),WOOD])
					parts.append([Vector3(0,1.17,0),Vector3(0.53,0.16,0.16),Color("#878c8d"),true])
				"mixer":
					parts.append([Vector3(0,1.04,0),Vector3(0.92,0.70,0.92),tint,true])
					parts.append([Vector3(0,1.40,0),Vector3(0.96,0.10,0.96),METAL,true])
					parts.append([Vector3(0.12,1.43,0),Vector3(0.54,0.05,0.12),DARK])
				"assembler":
					for x in [-0.64,0.64]:
						parts.append([Vector3(x,1.18,0),Vector3(0.14,0.8,0.89),tint])
					parts.append([Vector3(0,1.51,0),Vector3(1.55,0.18,0.93),METAL])
					parts.append([Vector3(0,1.23,0),Vector3(0.30,0.38,0.34),tint])
			for i in range(3):
				parts.append([Vector3(sz.x*0.3-i*0.13,0.87,sz.z*0.5-0.015),Vector3(0.08,0.055,0.05),Color("#e0b361") if i==0 else Color("#404f4c")])
	for part in parts:
		add_part(parent,part[0],part[1],part[2],factor,offset,ghost,part.size()>3 and bool(part[3]))
