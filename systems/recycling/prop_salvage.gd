extends RefCounted
## Ordered, finite recovery. The last step pays the original remainder.
const PROFILES={
	"casa_tv":[
		{"name":"Tela de vidro","nodes":["Screen"],"reward":{"scrap_glass":1}},
		{"name":"Eletrônica e gabinete","nodes":[],"reward":{}}
	],
	"deposito_computador":[
		{"name":"Tampa lateral","nodes":["SidePanel"],"reward":{"scrap_steel":1}},
		{"name":"Placa-mãe e componentes","nodes":["Mainboard"],"reward":{"salvaged_electronics":1}},
		{"name":"Gabinete metálico","nodes":[],"reward":{}}
	],
	"casa_geladeira":[
		{"name":"Porta do congelador","nodes":["doorFreezer"],"reward":{"scrap_iron":1}},
		{"name":"Porta principal","nodes":["doorFridge"],"reward":{"scrap_iron":1}},
		{"name":"Gabinete e mecanismo","nodes":[],"reward":{}}
	],
	"casa_cadeira":[
		{"name":"Encosto","nodes":["SalvageUpper"],"reward":{"wood":1}},
		{"name":"Assento e pés","nodes":[],"reward":{}}
	],
	"deposito_estante_vazia":[
		{"name":"Prateleiras","nodes":["SalvageUpper"],"reward":{"wood":1}},
		{"name":"Estrutura lateral","nodes":[],"reward":{}}
	],
	"oficina_caminhao":[
		{"name":"Roda dianteira direita","nodes":["wheel-front-right"],"reward":{"salvaged_tire":1}},
		{"name":"Roda dianteira esquerda","nodes":["wheel-front-left"],"reward":{"salvaged_tire":1}},
		{"name":"Roda traseira direita","nodes":["wheel-back-right"],"reward":{"salvaged_tire":1}},
		{"name":"Roda traseira esquerda","nodes":["wheel-back-left"],"reward":{"salvaged_tire":1}},
		{"name":"Carroceria e chassi","nodes":[],"reward":{}}
	]
}
static func marker(id:String,index:int)->String:
	return id+":salvage_"+str(index)

static func count(id:String,collected:Array)->int:
	if not PROFILES.has(id): return 0
	if collected.has(id): return PROFILES[id].size()
	for i in PROFILES[id].size()-1:
		if not collected.has(marker(id,i)): return i
	return PROFILES[id].size()-1

static func reward(id:String,index:int,base:Dictionary)->Dictionary:
	if not PROFILES.has(id) or index<0 or index>=PROFILES[id].size(): return {}
	if index==PROFILES[id].size()-1:
		var result:=base.duplicate(true)
		# Preserve the original two wood units of the shelf across both steps.
		if id=="deposito_estante_vazia": result.wood=1
		return result
	return PROFILES[id][index].reward.duplicate(true)

static func valid_markers(collected:Array)->bool:
	for tag:String in collected:
		if not tag.contains(":salvage_"): continue
		var id:=tag.get_slice(":salvage_",0)
		var suffix:=tag.get_slice(":salvage_",1)
		if not PROFILES.has(id) or not suffix.is_valid_int(): return false
		var index:=int(suffix)
		if index<0 or index>=PROFILES[id].size()-1 or tag!=marker(id,index): return false
		for earlier in index:
			if not collected.has(marker(id,earlier)): return false
	return true
