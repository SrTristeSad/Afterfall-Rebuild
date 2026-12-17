extends RefCounted
## Ordered, finite recovery. The last step pays the original remainder.
const PROFILES={
	"salvage_appliance":[{"name": "Painel de controle", "nodes": ["Upper"], "reward": {"salvaged_electronics": 1}},{"name": "Eletrodoméstico", "nodes": [], "reward": {}}],
	"salvage_tires":[{"name": "Pneu superior", "nodes": ["Upper"], "reward": {"salvaged_tire": 1}},{"name": "Pneus inferiores", "nodes": [], "reward": {}}],
	"salvage_rubble":[{"name": "Fragmentos soltos", "nodes": ["Upper"], "reward": {"recovered_rubble": 3}},{"name": "Base quebrada", "nodes": [], "reward": {}}],
	"salvage_pump":[{"name": "Motor", "nodes": ["Upper"], "reward": {"salvaged_motor": 1}},{"name": "Carcaça", "nodes": [], "reward": {}}],
	"salvage_seat":[{"name": "Estofamento", "nodes": ["Upper"], "reward": {"cloth": 5}},{"name": "Estrutura", "nodes": [], "reward": {}}],
	"salvage_pallet":[{"name": "Tábuas superiores", "nodes": ["Upper"], "reward": {"wood": 4}},{"name": "Base", "nodes": [], "reward": {}}],
	"salvage_barrel":[{"name": "Tampa", "nodes": ["Upper"], "reward": {"scrap_plastic": 2}},{"name": "Corpo do recipiente", "nodes": [], "reward": {}}],
	"salvage_window":[{"name": "Vidraça", "nodes": ["Upper"], "reward": {"scrap_glass": 4}},{"name": "Moldura", "nodes": [], "reward": {}}],
	"salvage_switchboard":[{"name": "Fiação e componentes", "nodes": ["Upper"], "reward": {"scrap_copper": 3, "salvaged_electronics": 1}},{"name": "Caixa metálica", "nodes": [], "reward": {}}],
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
# Suffix identifies a deterministic distinct field placement of a reusable profile.
static func profile_id(id:String)->String:
	if PROFILES.has(id): return id
	var base:=id.get_slice("@",0)
	var suffix:=id.get_slice("@",1)
	if not base.begins_with("salvage_") or not PROFILES.has(base) or not suffix.is_valid_int(): return ""
	if int(suffix)<0 or int(suffix)>5 or id!=base+"@"+str(int(suffix)): return ""
	return base

static func steps(id:String)->int:
	var key:=profile_id(id)
	return PROFILES[key].size() if not key.is_empty() else 0

static func marker(id:String,index:int)->String:
	return id+":salvage_"+str(index)

static func count(id:String,collected:Array)->int:
	var total:=steps(id)
	if total==0: return 0
	if collected.has(id): return total
	for i in total-1:
		if not collected.has(marker(id,i)): return i
	return total-1

static func reward(id:String,index:int,base:Dictionary)->Dictionary:
	var key:=profile_id(id)
	if key.is_empty() or index<0 or index>=PROFILES[key].size(): return {}
	if index==PROFILES[key].size()-1:
		var result:=base.duplicate(true)
		# Preserve the original two wood units of the shelf across both steps.
		if id=="deposito_estante_vazia": result.wood=1
		return result
	return PROFILES[key][index].reward.duplicate(true)

static func valid_markers(collected:Array)->bool:
	for tag:String in collected:
		if not tag.contains(":salvage_"): continue
		var id:=tag.get_slice(":salvage_",0)
		var suffix:=tag.get_slice(":salvage_",1)
		if steps(id)==0 or not suffix.is_valid_int(): return false
		var index:=int(suffix)
		if index<0 or index>=steps(id)-1 or tag!=marker(id,index): return false
		for earlier in index:
			if not collected.has(marker(id,earlier)): return false
	return true
