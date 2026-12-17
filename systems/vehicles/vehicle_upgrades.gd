extends RefCounted
## Permanent upgrades, built from the existing industrial chain. Effects weaken with wear.
const DEFINITIONS={
	"engine_tune":{"name":"Motor reforçado","cost":{"steel_bar":2,"gear":2,"mechanical_parts":1},"requires":["engine","radiator","chassis"],"effect":"Até +18% potência e velocidade"},
	"offroad":{"name":"Suspensão para terreno irregular","cost":{"steel_bar":2,"rubber":2,"mechanical_parts":2},"requires":["suspension","wheels","chassis","tire_fl","tire_fr","tire_rl","tire_rr"],"effect":"Até +10% tração e menor perda em subidas"},
	"brake_kit":{"name":"Kit de frenagem","cost":{"steel_bar":2,"gear":1,"mechanical_parts":2},"requires":["wheels","suspension","chassis"],"effect":"Até +30% força de frenagem"},
	"eco_kit":{"name":"Regulagem econômica","cost":{"circuit":1,"iron_pipe":1,"mechanical_parts":2},"requires":["engine","tank","radiator"],"effect":"Até -20% consumo do motor"}
}
const MIN_CONDITION=60.0

static func valid(value:Variant)->bool:
	if not value is Dictionary: return false
	for key in value:
		if not DEFINITIONS.has(key) or not value[key] is bool or not value[key]: return false
	return true

static func installed(row:Dictionary,key:String)->bool:
	return row.get("upgrades",{}).get(key,false)

static func requirement(row:Dictionary,key:String)->bool:
	if not DEFINITIONS.has(key) or row.scrapped or row.components.chassis<=0.0: return false
	for component in DEFINITIONS[key].requires:
		if row.components[component]<MIN_CONDITION: return false
	return true

static func strength(row:Dictionary,key:String)->float:
	if not installed(row,key) or row.components.chassis<=0.0: return 0.0
	var result:=1.0
	for component in DEFINITIONS[key].requires:
		result=minf(result,float(row.components[component])/100.0)
	return result

static func performance(row:Dictionary)->Dictionary:
	return {"power":1.0+0.18*strength(row,"engine_tune"),
		"traction":1.0+0.10*strength(row,"offroad"),
		"slope":1.0-0.30*strength(row,"offroad"),
		"brake":1.0+0.30*strength(row,"brake_kit"),
		"consumption":1.0-0.20*strength(row,"eco_kit")}
