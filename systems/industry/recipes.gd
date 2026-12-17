extends RefCounted
## Authorial rule: only recovered materials enter industry; heat and molding
## are separate. Thermal loads are machine-only, never player items.
const Catalog=preload("res://data/item_catalog.gd")
const KINDS:=["furnace","recycler","processor","sawmill","mixer","assembler"]
const TITLES:={"furnace":"Fornalha universal","recycler":"Recicladora universal","processor":"Processadora","sawmill":"Serraria","mixer":"Misturadora","assembler":"Montadora"}
const THERMAL:={"hot_iron":"Ferro fundido","hot_steel":"Aço fundido","hot_aluminum":"Alumínio fundido","hot_copper":"Cobre fundido","hot_plastic":"Plástico aquecido","hot_glass":"Vidro fundido"}
const RECIPES:={
	"melt_iron":{"kind":"furnace","title":"Fundir ferro","in":{"scrap_iron":2,"wood":1},"out":{"hot_iron":2},"time":8.0},
	"melt_steel":{"kind":"furnace","title":"Fundir aço","in":{"scrap_steel":2,"wood":1},"out":{"hot_steel":2},"time":10.0},
	"melt_aluminum":{"kind":"furnace","title":"Fundir alumínio","in":{"scrap_aluminum":2,"wood":1},"out":{"hot_aluminum":2},"time":8.0},
	"melt_copper":{"kind":"furnace","title":"Fundir cobre","in":{"scrap_copper":2,"wood":1},"out":{"hot_copper":2},"time":8.0},
	"heat_plastic":{"kind":"furnace","title":"Aquecer plástico recuperado","in":{"scrap_plastic":2,"wood":1},"out":{"hot_plastic":2},"time":6.0},
	"melt_glass":{"kind":"furnace","title":"Fundir vidro","in":{"scrap_glass":2,"wood":1},"out":{"hot_glass":2},"time":8.0},
	"iron_bar":{"kind":"recycler","title":"Molde: barra de ferro","in":{"hot_iron":1},"out":{"iron_bar":1},"time":4.0},
	"iron_plate":{"kind":"recycler","title":"Molde: chapa de ferro","in":{"hot_iron":2},"out":{"iron_plate":1},"time":5.0},
	"iron_pipe":{"kind":"recycler","title":"Molde: tubo de ferro","in":{"hot_iron":2},"out":{"iron_pipe":1},"time":5.0},
	"screws":{"kind":"recycler","title":"Molde: parafusos","in":{"hot_iron":1},"out":{"screws":2},"time":4.0},
	"steel_bar":{"kind":"recycler","title":"Molde: barra de aço","in":{"hot_steel":1},"out":{"steel_bar":1},"time":4.0},
	"gear":{"kind":"recycler","title":"Molde: engrenagem","in":{"hot_steel":2},"out":{"gear":1},"time":5.0},
	"aluminum_bar":{"kind":"recycler","title":"Molde: barra de alumínio","in":{"hot_aluminum":1},"out":{"aluminum_bar":1},"time":4.0},
	"aluminum_plate":{"kind":"recycler","title":"Molde: chapa de alumínio","in":{"hot_aluminum":2},"out":{"aluminum_plate":1},"time":5.0},
	"copper_bar":{"kind":"recycler","title":"Molde: barra de cobre","in":{"hot_copper":1},"out":{"copper_bar":1},"time":4.0},
	"copper_wire":{"kind":"recycler","title":"Molde: fio de cobre","in":{"hot_copper":1},"out":{"copper_wire":2},"time":4.0},
	"plastic_sheet":{"kind":"recycler","title":"Molde: chapa plástica","in":{"hot_plastic":1},"out":{"plastic_sheet":1},"time":4.0},
	"plastic_container":{"kind":"recycler","title":"Molde: recipiente plástico","in":{"hot_plastic":2},"out":{"plastic_container":1},"time":5.0},
	"glass_panel":{"kind":"recycler","title":"Molde: painel de vidro","in":{"hot_glass":1},"out":{"glass_panel":1},"time":4.0},
	"bottle":{"kind":"recycler","title":"Molde: garrafa vazia","in":{"hot_glass":1},"out":{"empty_bottle":1},"time":4.0},
	"appliance":{"kind":"processor","title":"Separar eletrodoméstico","in":{"salvaged_appliance":1},"out":{"scrap_steel":2,"scrap_aluminum":2,"scrap_plastic":2,"scrap_copper":2},"time":9.0},
	"electronics":{"kind":"processor","title":"Separar eletrônicos","in":{"salvaged_electronics":1},"out":{"electronic_parts":2,"scrap_copper":2,"scrap_plastic":2,"scrap_glass":2},"time":8.0},
	"tire":{"kind":"processor","title":"Triturar pneu","in":{"salvaged_tire":1},"out":{"rubber":1,"scrap_steel":1},"time":6.0},
	"motor":{"kind":"processor","title":"Desmontar mecanismo danificado","in":{"salvaged_motor":1},"out":{"mechanical_parts":2,"scrap_steel":2,"scrap_copper":2},"time":9.0},
	"recycle_engine":{"kind":"processor","title":"Desmontar motor automotivo","in":{"vehicle_engine":1},"out":{"scrap_steel":2,"scrap_copper":1,"mechanical_parts":1},"time":10.0},
	"recycle_battery":{"kind":"processor","title":"Reciclar bateria automotiva","in":{"vehicle_battery":1},"out":{"scrap_copper":1,"scrap_plastic":1,"electronic_parts":1},"time":8.0},
	"recycle_tank":{"kind":"processor","title":"Reciclar tanque vazio","in":{"vehicle_tank":1},"out":{"scrap_iron":2,"scrap_plastic":1},"time":7.0},
	"recycle_tire":{"kind":"processor","title":"Reciclar pneu utilizável","in":{"vehicle_tire":1},"out":{"rubber":1,"scrap_steel":1},"time":6.0},
	"recycle_chassis":{"kind":"processor","title":"Desmontar chassi não instalado","in":{"vehicle_chassis":1},"out":{"scrap_steel":3,"scrap_iron":5},"time":12.0},
	"recycle_industrial_motor":{"kind":"processor","title":"Desmontar motor industrial","in":{"industrial_motor":1},"out":{"scrap_steel":2,"scrap_copper":1,"mechanical_parts":1},"time":9.0},
	"recycle_circuit":{"kind":"processor","title":"Separar circuito montado","in":{"circuit":1},"out":{"electronic_parts":1,"scrap_plastic":1},"time":6.0},
	"recycle_kit":{"kind":"processor","title":"Separar kit de peças","in":{"repair_kit":1},"out":{"scrap_iron":1,"mechanical_parts":1},"time":6.0},
	"recycle_bottles":{"kind":"processor","title":"Triturar garrafas vazias","in":{"empty_bottle":2},"out":{"scrap_glass":1},"time":5.0},
	"recycle_can":{"kind":"processor","title":"Reciclar galão vazio","in":{"empty_fuel_can":1},"out":{"scrap_plastic":1},"time":5.0},
	"rubble":{"kind":"processor","title":"Triturar entulho recuperado","in":{"recovered_rubble":2},"out":{"crushed_rubble":2},"time":6.0},
	"planks":{"kind":"sawmill","title":"Serrar tábuas","in":{"wood":1},"out":{"plank":2,"sawdust":1},"time":6.0},
	"beam":{"kind":"sawmill","title":"Preparar viga","in":{"wood":2},"out":{"beam":1,"sawdust":2},"time":7.0},
	"compost":{"kind":"mixer","title":"Misturar composto orgânico","in":{"lettuce":1,"sawdust":1},"out":{"compost":1},"time":7.0},
	"feed":{"kind":"mixer","title":"Misturar ração vegetal","in":{"carrot":1,"lettuce":1},"out":{"animal_feed":2},"time":7.0},
	"concrete":{"kind":"mixer","title":"Misturar concreto reciclado","in":{"crushed_rubble":2,"raw_water":1},"out":{"concrete":1,"empty_bottle":1},"time":9.0},
	"engine":{"kind":"assembler","title":"Montar motor industrial","in":{"mechanical_parts":2,"gear":1,"copper_wire":2,"steel_bar":1},"out":{"industrial_motor":1},"time":12.0},
	"circuit":{"kind":"assembler","title":"Montar circuito","in":{"electronic_parts":2,"copper_wire":1,"plastic_sheet":1},"out":{"circuit":1},"time":10.0},
	"axe":{"kind":"assembler","title":"Montar machado","in":{"iron_bar":2,"wood":1},"out":{"axe":1},"time":8.0},
	"repair_kit":{"kind":"assembler","title":"Montar kit de peças","in":{"iron_plate":1,"screws":2,"mechanical_parts":1},"out":{"repair_kit":1},"time":8.0},
	"vehicle_engine":{"kind":"assembler","title":"Montar motor automotivo","in":{"industrial_motor":1,"steel_bar":2,"mechanical_parts":2},"out":{"vehicle_engine":1},"time":12.0},
	"vehicle_battery":{"kind":"assembler","title":"Montar bateria automotiva","in":{"copper_bar":2,"plastic_container":1,"electronic_parts":2},"out":{"vehicle_battery":1},"time":12.0},
	"vehicle_tank":{"kind":"assembler","title":"Montar tanque automotivo","in":{"iron_plate":2,"plastic_container":1},"out":{"vehicle_tank":1},"time":12.0},
	"vehicle_chassis":{"kind":"assembler","title":"Montar chassi automotivo","in":{"steel_bar":8,"iron_plate":4,"screws":4,"mechanical_parts":2},"out":{"vehicle_chassis":1},"time":24.0},
	"vehicle_tire":{"kind":"assembler","title":"Montar pneu utilizável","in":{"rubber":2,"steel_bar":1},"out":{"vehicle_tire":1},"time":12.0}
}
static func label(id:String)->String:
	return THERMAL.get(id,Catalog.label(id))
static func for_kind(kind:String)->Array[String]:
	var result:Array[String]=[]
	for id in RECIPES:
		if RECIPES[id].kind==kind:
			result.append(id)
	return result
static func accepts(kind:String,item:String)->bool:
	for id in RECIPES:
		if RECIPES[id].kind==kind and RECIPES[id]["in"].has(item):
			return true
	return false
static func produces(kind:String,item:String)->bool:
	for id in RECIPES:
		if RECIPES[id].kind==kind and RECIPES[id].out.has(item):
			return true
	return false
static func describe(items:Dictionary)->String:
	var parts:PackedStringArray=[]
	for id in items:
		parts.append("%d %s" % [items[id],label(id)])
	return " + ".join(parts)
