extends RefCounted
## Finite, ordered donor salvage. The base ID is recorded only after the
## last step, while the step IDs preserve partially stripped models.
const STEPS=[
	{"name":"Roda dianteira esquerda","nodes":["Wheel_FL"],"item":"salvaged_tire","qty":1},
	{"name":"Roda dianteira direita","nodes":["Wheel_FR"],"item":"salvaged_tire","qty":1},
	{"name":"Roda traseira esquerda","nodes":["Wheel_RL"],"item":"salvaged_tire","qty":1},
	{"name":"Roda traseira direita","nodes":["Wheel_RR"],"item":"salvaged_tire","qty":1},
	{"name":"Faróis e lanternas","nodes":["Headlights","Taillights"],"item":"electronic_parts","qty":1},
	{"name":"Portas","nodes":["Door_L","Door_R"],"item":"scrap_iron","qty":1},
	{"name":"Capô","nodes":["Hood"],"item":"scrap_iron","qty":1},
	{"name":"Tampa traseira","nodes":["Tailgate"],"item":"scrap_iron","qty":1},
	{"name":"Carcaça","nodes":["Body","Interior"],"item":"scrap_iron","qty":0}
]
static func marker(id:String,index:int)->String:
	return id+":part_"+str(index)
static func count(id:String,collected:Array)->int:
	if collected.has(id): return STEPS.size()
	for i in STEPS.size()-1:
		if not collected.has(marker(id,i)): return i
	return STEPS.size()-1
static func reward(index:int,metal:int)->Dictionary:
	if index<0 or index>=STEPS.size(): return {}
	var part:Dictionary=STEPS[index]
	return {part.item:maxi(1,metal-3) if index==STEPS.size()-1 else part.qty}
