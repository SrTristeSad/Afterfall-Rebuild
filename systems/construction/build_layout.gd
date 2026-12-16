extends RefCounted
## Single-storey regional adaptation of the legacy shared-edge layout.
## A record's key is its occupied slot, independent of the piece's direction.
const CELL:=4.0
const HEIGHT:=2.6
const LIMIT:=29
const MAX_PIECES:=160
const MAX_CHESTS:=24
const REACH:=8.0
const DIRECTIONS:=[Vector2i(0,-1),Vector2i(-1,0),Vector2i(0,1),Vector2i(1,0)]
const EDGE_KINDS:=["wall","door","window","fence","gate"]
const SUPPORTS:=["wall","door","window"]
const MACHINE_KINDS:=["furnace","recycler","processor","sawmill","mixer","assembler"]
const MAX_MACHINES:=24
const Network=preload("res://systems/automation/network.gd")
const FURNITURE:=["chest","bed","bench","furnace","recycler","processor","sawmill","mixer","assembler","belt","thermal_pipe","power_cable","solar","wind","generator","battery","rain_collector","water_pump","water_tank","water_pipe","irrigator"]
const ITEMS:={
	"floor":{"title":"Fundação / piso","cost":{"wood":6},"hp":120},
	"wall":{"title":"Parede de madeira","cost":{"wood":5},"hp":150},
	"door":{"title":"Parede com porta","cost":{"wood":7,"iron_bar":1},"hp":135},
	"window":{"title":"Parede com janela","cost":{"wood":6},"hp":125},
	"roof":{"title":"Telhado plano","cost":{"wood":6},"hp":120},
	"ramp":{"title":"Rampa de acesso","cost":{"wood":3},"hp":90},
	"fence":{"title":"Cerca de madeira","cost":{"wood":3},"hp":80},
	"gate":{"title":"Portão de madeira","cost":{"wood":5,"iron_bar":1},"hp":110},
	"chest":{"title":"Baú de armazenamento","cost":{"wood":5},"hp":100},
	"bed":{"title":"Cama","cost":{"wood":4,"cloth":2},"hp":80},
	"bench":{"title":"Bancada de recuperação","cost":{"wood":6,"iron_bar":2},"hp":110},
	"furnace":{"title":"Fornalha universal","cost":{"wood":3,"iron_bar":3},"hp":160},
	"recycler":{"title":"Recicladora universal","cost":{"wood":4,"iron_bar":4},"hp":160},
	"processor":{"title":"Processadora","cost":{"wood":3,"iron_bar":4},"hp":150},
	"sawmill":{"title":"Serraria","cost":{"wood":4,"iron_bar":3},"hp":140},
	"mixer":{"title":"Misturadora","cost":{"wood":3,"iron_bar":3},"hp":150},
	"assembler":{"title":"Montadora","cost":{"wood":4,"iron_bar":3,"gear":2,"electronic_parts":1},"hp":160},
	"belt":{"title":"Esteira logística","cost":{"plank":2,"rubber":1,"gear":1},"hp":120},
	"thermal_pipe":{"title":"Duto térmico","cost":{"iron_pipe":2,"steel_bar":1},"hp":150},
	"power_cable":{"title":"Cabo elétrico","cost":{"copper_wire":2,"plastic_sheet":1},"hp":70},
	"solar":{"title":"Painel solar","cost":{"glass_panel":2,"aluminum_plate":1,"electronic_parts":1,"copper_wire":1},"hp":100},
	"wind":{"title":"Turbina eólica","cost":{"aluminum_plate":2,"mechanical_parts":1,"copper_wire":2},"hp":130},
	"generator":{"title":"Gerador de biomassa","cost":{"steel_bar":2,"mechanical_parts":1,"copper_wire":2},"hp":150},
	"battery":{"title":"Bateria","cost":{"plastic_container":1,"copper_bar":1,"electronic_parts":1},"hp":110},
	"rain_collector":{"title":"Coletor de chuva","cost":{"plastic_sheet":2,"wood":2},"hp":90},
	"water_pump":{"title":"Bomba de água","cost":{"iron_pipe":1,"gear":1,"copper_wire":1},"hp":120},
	"water_tank":{"title":"Reservatório","cost":{"plastic_container":2,"iron_bar":1},"hp":120},
	"water_pipe":{"title":"Tubulação de água","cost":{"iron_pipe":1,"rubber":1},"hp":100},
	"irrigator":{"title":"Irrigador","cost":{"iron_pipe":1,"plastic_sheet":1},"hp":80}
}

static func cell_at(at:Vector3)->Vector2i:
	return Vector2i(roundi(at.x/CELL),roundi(at.z/CELL))

static func cell_of(record:Dictionary)->Vector2i:
	return Vector2i(int(record.cell[0]),int(record.cell[1]))

static func edge(cell:Vector2i,turn:int)->Vector2i:
	return cell*2+DIRECTIONS[posmod(turn,4)]

static func key(cell:Vector2i,kind:String,turn:int)->String:
	var point:=cell
	var slot:=kind
	if kind in EDGE_KINDS or kind=="ramp":
		point=edge(cell,turn)
		slot="ramp" if kind=="ramp" else "edge"
	elif kind in FURNITURE:
		slot="furniture"
	return "build_%s_%d_%d" % [slot,point.x,point.y]

static func record(kind:String,cell:Vector2i,turn:int,y:float)->Dictionary:
	return {"kind":kind,"cell":[cell.x,cell.y],"turn":posmod(turn,4),"y":y,"hp":ITEMS[kind].hp,"open":false}

static func position_of(row:Dictionary)->Vector3:
	var cell:=cell_of(row)
	var at:=Vector3(cell.x*CELL,float(row.y),cell.y*CELL)
	if row.kind in EDGE_KINDS or row.kind=="ramp":
		var side:Vector2i=DIRECTIONS[int(row.turn)]
		at+=Vector3(side.x,0,side.y)*CELL*0.5
	return at

static func supports_for(records:Dictionary,cell:Vector2i,y:float)->int:
	var n:=0
	for side in range(4):
		var row:Dictionary=records.get(key(cell,"wall",side),{})
		if not row.is_empty() and row.kind in SUPPORTS and absf(float(row.y)-y)<0.04:
			n+=1
	return n

static func reason(records:Dictionary,row:Dictionary)->String:
	var kind:String=row.kind
	var cell:=cell_of(row)
	var turn:=int(row.turn)
	if absi(cell.x)>LIMIT or absi(cell.y)>LIMIT:
		return "Limite do setor."
	if records.size()>=MAX_PIECES:
		return "Limite de peças deste setor."
	if records.has(key(cell,kind,turn)):
		return "Encaixe ocupado."
	if kind=="chest":
		var count:=0
		for other in records.values():
			if other.kind=="chest":
				count+=1
		if count>=MAX_CHESTS:
			return "Limite de baús deste setor."
	if kind in MACHINE_KINDS:
		var count:=0
		for other in records.values():
			if other.kind in MACHINE_KINDS:
				count+=1
		if count>=MAX_MACHINES:
			return "Limite de máquinas no setor."
	if kind in Network.KINDS:
		var count:=0
		for other in records.values():
			if other.kind in Network.KINDS:
				count+=1
		if count>=Network.MAX_DEVICES:
			return "Limite de infraestrutura no setor."
	if kind=="floor":
		for side in range(4):
			var neighbor:Vector2i=cell+DIRECTIONS[side]
			# The ramp occupies the neighbor's landing.
			var ramp:Dictionary=records.get(key(cell,"ramp",side),{})
			if not ramp.is_empty() and cell_of(ramp)!=cell:
				return "Há uma rampa neste encaixe."
			var other:Dictionary=records.get(key(neighbor,"floor",0),{})
			if not other.is_empty() and absf(float(other.y)-float(row.y))>0.04:
				return "Piso vizinho com altura incompatível."
		return ""
	var floor_row:Dictionary=records.get(key(cell,"floor",0),{})
	if floor_row.is_empty():
		return "Construa uma fundação primeiro."
	if absf(float(row.y)-float(floor_row.y))>0.04:
		return "Altura incompatível com o piso."
	if kind=="roof" and supports_for(records,cell,float(row.y))<2:
		return "O telhado precisa de duas paredes de apoio."
	if kind in ["wall","window","fence"] and records.has(key(cell,"ramp",turn)):
		return "A rampa precisa de passagem livre."
	if kind=="ramp":
		var edge_row:Dictionary=records.get(key(cell,"wall",turn),{})
		if not edge_row.is_empty() and edge_row.kind not in ["door","gate"]:
			return "A rampa precisa de passagem livre."
		var neighbor:Vector2i=cell+DIRECTIONS[turn]
		if records.has(key(neighbor,"floor",0)):
			return "A rampa precisa de saída livre."
	return ""

static func without(records:Dictionary,id:String)->Dictionary:
	var result:=records.duplicate()
	result.erase(id)
	return result

static func removable(records:Dictionary,id:String)->bool:
	if not records.has(id):
		return false
	var candidate:=without(records,id)
	# Validate every remaining support after removing this piece.
	for other_id in candidate:
		var row:Dictionary=candidate[other_id]
		if not reason(without(candidate,other_id),row).is_empty():
			return false
	return true

static func cost_delta(kind:String,refund:bool=false)->Dictionary:
	var result:Dictionary={}
	for item in ITEMS[kind].cost:
		var n:int=ITEMS[kind].cost[item]
		if refund:
			if n>=2:
				result[item]=floori(float(n)/2)
		else:
			result[item]=-n
	return result

static func integer(value:Variant,low:int,high:int)->bool:
	return (value is int or value is float) and is_finite(float(value)) and floorf(float(value))==float(value) and value>=low and value<=high

static func valid_records(raw:Variant)->bool:
	if not raw is Dictionary or raw.size()>MAX_PIECES:
		return false
	for id in raw:
		var row:Variant=raw[id]
		if not id is String or not row is Dictionary or not row.get("kind") is String or not ITEMS.has(row.kind):
			return false
		var cell:Variant=row.get("cell")
		if not cell is Array or cell.size()!=2 or not integer(cell[0],-LIMIT,LIMIT) or not integer(cell[1],-LIMIT,LIMIT):
			return false
		if not integer(row.get("turn"),0,3) or not integer(row.get("hp"),1,int(ITEMS[row.kind].hp)):
			return false
		var y:Variant=row.get("y")
		if not (y is int or y is float) or not is_finite(float(y)) or y<-0.2 or y>50.0:
			return false
		if not row.get("open") is bool or (row.open and row.kind not in ["door","gate"]):
			return false
		if id!=key(cell_of(row),row.kind,int(row.turn)):
			return false
	for id in raw:
		if not reason(without(raw,id),raw[id]).is_empty():
			return false
	return true
