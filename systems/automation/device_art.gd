extends RefCounted
const Art=preload("res://systems/world/furniture_art.gd")
const SIZES:={"belt":Vector3(3.3,0.48,0.86),"thermal_pipe":Vector3(3.3,0.65,0.46),"power_cable":Vector3(0.75,1.65,0.75),"solar":Vector3(1.9,1.3,1.45),"wind":Vector3(1.6,2.38,0.7),"generator":Vector3(1.3,1.1,0.9),"battery":Vector3(1.05,0.9,0.75),"rain_collector":Vector3(1.5,1.35,1.35),"water_pump":Vector3(0.95,0.8,0.85),"water_tank":Vector3(1.35,1.5,1.35),"water_pipe":Vector3(3.3,0.40,0.40),"irrigator":Vector3(0.67,0.7,0.67)}
const STEEL:=Color("#657171")
const DARK:=Color("#343c3d")
const WATER:=Color("#518caa")
const POWER:=Color("#c6a04e")
static func block(parent:Node3D,at:Vector3,size:Vector3,color:Color,ghost:Material=null,round_part:bool=false)->MeshInstance3D:
	return Art.add_part(parent,at,size,color,1.0,Vector3.ZERO,ghost,round_part)
static func attach(parent:Node3D,kind:String,ghost:Material=null)->void:
	match kind:
		"belt":
			block(parent,Vector3(0,0.24,0),Vector3(3.3,0.22,0.86),STEEL,ghost)
			for x in range(11):
				block(parent,Vector3(-1.5+x*0.30,0.38,0),Vector3(0.26,0.12,0.70),DARK.lightened(0.04*(x%2)),ghost)
			for x in [-1.25,1.25]:
				block(parent,Vector3(x,0.1,0),Vector3(0.16,0.2,0.65),DARK,ghost)
		"thermal_pipe","water_pipe":
			var color:=Color("#bc7949") if kind=="thermal_pipe" else WATER
			var height:=0.43 if kind=="thermal_pipe" else 0.23
			var pipe:=block(parent,Vector3(0,height,0),Vector3(0.30,3.3,0.30),color,ghost,true)
			pipe.rotation.z=PI/2.0
			for x in [-1.45,0.0,1.45]:
				var collar:=block(parent,Vector3(x,height,0),Vector3(0.42,0.16,0.42),STEEL,ghost,true)
				collar.rotation.z=PI/2.0
				block(parent,Vector3(x,height/2.0,0),Vector3(0.14,height,0.34),DARK,ghost)
		"power_cable":
			block(parent,Vector3(0,0.11,0),Vector3(0.72,0.22,0.72),DARK,ghost)
			block(parent,Vector3(0,0.80,0),Vector3(0.12,1.4,0.12),STEEL,ghost)
			block(parent,Vector3(0,1.50,0),Vector3(0.70,0.10,0.14),POWER,ghost)
			for x in [-0.28,0.28]:
				block(parent,Vector3(x,1.58,0),Vector3(0.15,0.16,0.15),Color("#c6d3d3"),ghost,true)
		"solar":
			block(parent,Vector3(0,0.12,0),Vector3(1.3,0.24,1.1),STEEL,ghost)
			block(parent,Vector3(0,0.58,0),Vector3(0.15,0.94,0.15),STEEL,ghost)
			var panel:=block(parent,Vector3(0,1.01,0),Vector3(1.85,0.10,1.42),STEEL,ghost)
			panel.rotation.x=-0.28
			for x in range(5):
				for z in range(3):
					var cell:=block(parent,Vector3(-0.72+x*0.36,1.09+(z-1)*0.13,(z-1)*0.41),Vector3(0.32,0.035,0.39),Color("#294e78"),ghost)
					cell.rotation.x=-0.28
		"wind":
			block(parent,Vector3(0,0.12,0),Vector3(0.6,0.24,0.6),DARK,ghost)
			block(parent,Vector3(0,0.93,0),Vector3(0.14,1.82,0.14),STEEL,ghost)
			block(parent,Vector3(0,1.83,0),Vector3(0.33,0.27,0.48),Color("#deded0"),ghost)
			for i in range(3):
				var a:=TAU*i/3.0
				var blade:=block(parent,Vector3(sin(a)*0.40,1.83+cos(a)*0.40,0.30),Vector3(0.12,0.75,0.06),Color("#d8dcd4"),ghost)
				blade.rotation.z=-a
		"generator","battery":
			var size:Vector3=SIZES[kind]
			block(parent,Vector3(0,size.y*0.43,0),Vector3(size.x,size.y*0.86,size.z),DARK,ghost)
			block(parent,Vector3(0,size.y*0.9,0),Vector3(size.x,size.y*0.18,size.z),POWER if kind=="generator" else STEEL,ghost)
			for x in [-0.30,0.30]:
				block(parent,Vector3(x,size.y*0.53,size.z*0.51),Vector3(0.25,0.18,0.05),POWER,ghost)
			if kind=="generator":
				block(parent,Vector3(-0.46,0.84,-0.32),Vector3(0.16,0.5,0.16),STEEL,ghost,true)
		"rain_collector","water_tank":
			var size:Vector3=SIZES[kind]
			block(parent,Vector3(0,size.y*0.42,0),Vector3(size.x*0.83,size.y*0.84,size.z*0.83),WATER,ghost,true)
			for y in [0.24,0.86]:
				block(parent,Vector3(0,y,0),Vector3(size.x*0.87,0.12,size.z*0.87),STEEL,ghost,true)
			block(parent,Vector3(0,size.y-0.07,0),Vector3(size.x,0.14,size.z),DARK if kind=="rain_collector" else WATER.lightened(0.12),ghost,true)
			block(parent,Vector3(0,0.25,size.z*0.45),Vector3(0.15,0.15,0.30),STEEL,ghost)
		"water_pump","irrigator":
			var size:Vector3=SIZES[kind]
			block(parent,Vector3(0,0.13,0),Vector3(size.x,0.26,size.z),STEEL,ghost)
			block(parent,Vector3(0,size.y*0.55,0),Vector3(size.x*0.62,size.y*0.70,size.z*0.62),WATER,ghost,true)
			block(parent,Vector3(0,size.y*0.88,0),Vector3(size.x*0.90,0.13,0.15),STEEL,ghost)
