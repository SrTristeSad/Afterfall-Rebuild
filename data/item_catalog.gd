extends RefCounted
## IDs estáveis. Catálogo inicial; todo objeto coletável tem uso declarado.
const ITEMS := {
	"salvage_wrench":{"icon":"tool","equip":"hand","name":"Chave de desmontagem","category":"Ferramentas","stack":1,"durability":120,"weight":0.7,"model":"res://assets/items/salvage_wrench.tscn","use":"Equipe para desmontar móveis, objetos e veículos. Cada etapa desgasta a ferramenta; repare na bancada."},
	"apple": {"icon":"eat","name": "Maçã", "category": "Alimentos", "stack": 8, "food": 18.0, "water": 5.0, "weight": 0.18, "model": "res://assets/food/apple.glb", "use": "Consumir para restaurar fome e um pouco de sede."},
	"canned_food": {"icon":"eat","name": "Conserva", "category": "Alimentos", "stack": 6, "food": 32.0, "water": 2.0, "weight": 0.35, "model": "res://assets/food/can-small.glb", "use": "Consumir como alimento durável."},
	"clean_water": {"icon":"water","name": "Água potável", "category": "Bebidas", "stack": 6, "food": 0.0, "water": 35.0, "weight": 0.6, "model": "res://assets/survival/WaterBottle_1.fbx", "use": "Beber para recuperar hidratação; mantém a garrafa vazia."},
	"empty_bottle": {"icon":"water","name":"Garrafa vazia","category":"Recipientes","stack":6,"weight":0.08,"model":"res://assets/survival/WaterBottle_2.fbx","use":"Encher mirando água superficial; reaproveitar após beber."},
	"raw_water": {"icon":"dirty_water","name":"Água bruta","category":"Recursos","stack":6,"weight":0.6,"model":"res://assets/survival/WaterBottle_3.fbx","use":"Recurso não potável no jogo. Tratar na cozinha de campo."},
	"scrap_iron": {"icon":"metal","name": "Sucata de ferro", "category": "Sucata", "stack": 12, "weight": 0.7, "model": "res://assets/car/debris-plate-a.glb", "use": "Fundir na fornalha universal para obter ferro líquido."},
	"wood": {"icon":"wood","name": "Madeira", "category": "Recursos florestais", "stack": 10, "weight": 1.0, "model": "res://assets/survival/WoodLog.fbx", "use": "Combustível, construção, fabricação e reparo."},
	"iron_bar": {"icon":"metal","name": "Barra de ferro", "category": "Metais recuperados", "stack": 12, "weight": 0.7, "model": "res://assets/items/iron_bar.tscn", "use": "Fabricar ferramentas e proteção, construir portas, portões e bancadas."},
	"bandage": {"icon":"bandage","name":"Curativo","category":"Medicamentos","stack":8,"weight":0.08,"model":"res://assets/survival/Bandages.fbx","heal":18.0,"use":"Tratamento: recupera 18 de vida e reduz um grau de sangramento."},
	"medkit": {"icon":"medkit","name":"Kit médico","category":"Medicamentos","stack":3,"weight":0.8,"model":"res://assets/survival/FirstAidKit.fbx","heal":50.0,"use":"Tratamento: recupera 50 de vida e encerra sangramento."},
	"backpack": {"name":"Mochila de expedição","category":"Equipamentos","stack":1,"weight":1.2,"model":"res://assets/survival/Backpack.fbx","equip":"backpack","icon":"backpack","use":"Equipar para aumentar a capacidade de 12 para 20 espaços."},
	"axe": {"icon":"axe","equip":"hand","name": "Machado recuperado", "category": "Ferramentas", "stack": 1, "durability":100, "weight": 1.4, "model": "res://assets/survival/Axe.fbx", "use": "Cortar árvores e recuperar madeira. Desgasta com o uso e pode ser reparado."},
	"cloth": {"icon":"cloth","name":"Tecido recuperado","category":"Materiais recuperados","stack":12,"weight":0.15,"model":"res://assets/items/cloth.tscn","use":"Fabricar curativos, proteção, cama e realizar reparos."},
	"vest": {"icon":"vest","name":"Colete improvisado","category":"Equipamentos","stack":1,"weight":2.5,"durability":100,"protection":0.25,"model":"res://assets/items/vest.tscn","equip":"torso","use":"Reduz dano de contato e desgaste progressivo até precisar de reparo."},
	"seed_greens":{"name":"Sementes de alface","category":"Sementes","model":"res://assets/farm/seeds.tscn","stack":20,"weight":0.02,"use":"Plantar em solo preparado.","icon":"seed"},
	"seed_carrot":{"name":"Sementes de cenoura","category":"Sementes","model":"res://assets/farm/seeds.tscn","stack":20,"weight":0.02,"use":"Plantar em solo preparado.","icon":"seed"},
	"seed_tomato":{"name":"Sementes de tomate","category":"Sementes","model":"res://assets/farm/seeds.tscn","stack":20,"weight":0.02,"use":"Plantar em solo preparado.","icon":"seed"},
	"seed_apple":{"name":"Sementes de macieira","category":"Sementes","model":"res://assets/farm/seeds.tscn","stack":20,"weight":0.02,"use":"Plantar macieira em solo preparado.","icon":"seed"},
	"compost":{"name":"Composto orgânico","category":"Agricultura","model":"res://assets/farm/compost.tscn","stack":8,"weight":0.3,"use":"Recuperar fertilidade do solo.","icon":"seed"},
	"lettuce":{"name":"Alface","category":"Alimentos","model":"res://assets/farm/lettuce.tscn","stack":10,"weight":0.15,"use":"Consumir ou transformar em composto.","icon":"eat","food":10.0,"water":5.0},
	"carrot":{"name":"Cenoura","category":"Alimentos","model":"res://assets/farm/carrot.tscn","stack":10,"weight":0.2,"use":"Consumir ou transformar em composto.","icon":"eat","food":16.0,"water":3.0},
	"tomato":{"name":"Tomate","category":"Alimentos","model":"res://assets/farm/tomato.tscn","stack":10,"weight":0.17,"use":"Consumir ou transformar em composto.","icon":"eat","food":12.0,"water":8.0},
	"hoe":{"name":"Enxada improvisada","category":"Ferramentas","model":"res://assets/farm/hoe.tscn","stack":1,"weight":1.3,"use":"Equipar para preparar solo seco com F.","icon":"axe","equip":"hand","durability":100},
	"rod":{"name":"Vara de pesca improvisada","category":"Ferramentas","model":"res://assets/farm/rod.tscn","stack":1,"weight":0.5,"use":"Equipar e mirar água da margem; F para pescar.","icon":"rod","equip":"hand","durability":100},
	"raw_fish":{"name":"Peixe cru","category":"Alimentos","model":"res://assets/fish/ArmoredCatfish.glb","stack":5,"weight":0.45,"use":"Preparar na cozinha de campo antes de consumir.","icon":"fish"},
	"cooked_fish":{"name":"Peixe preparado","category":"Alimentos","model":"res://assets/farm/cooked_fish.tscn","stack":6,"weight":0.35,"use":"Consumir para recuperar fome.","icon":"fish","food":36.0,"water":0.0},
	"raw_meat":{"icon":"eat","name":"Carne crua","category":"Alimentos","stack":6,"weight":0.6,"model":"res://assets/farm/raw_meat.tscn","use":"Preparar na cozinha de campo."},
	"cooked_meat":{"icon":"eat","name":"Carne preparada","category":"Alimentos","stack":6,"weight":0.5,"model":"res://assets/farm/cooked_meat.tscn","use":"Consumir para recuperar fome.","food":38.0,"water":0.0},
	"scrap_steel":{"name":"Sucata de aço","category":"Sucata","model":"res://assets/industry/steel.tscn","stack":12,"weight":0.45,"use":"Fundir na fornalha.","icon":"metal"},
	"scrap_aluminum":{"name":"Sucata de alumínio","category":"Sucata","model":"res://assets/industry/aluminum.tscn","stack":12,"weight":0.45,"use":"Fundir na fornalha.","icon":"metal"},
	"scrap_copper":{"name":"Sucata de cobre","category":"Sucata","model":"res://assets/industry/copper.tscn","stack":12,"weight":0.45,"use":"Fundir na fornalha.","icon":"metal"},
	"scrap_plastic":{"name":"Plástico recuperado","category":"Sucata","model":"res://assets/industry/plastic.tscn","stack":12,"weight":0.45,"use":"Aquecer na fornalha.","icon":"metal"},
	"scrap_glass":{"name":"Vidro quebrado","category":"Sucata","model":"res://assets/industry/glass.tscn","stack":12,"weight":0.45,"use":"Fundir na fornalha.","icon":"glass"},
	"salvaged_appliance":{"name":"Eletrodoméstico danificado","category":"Objetos recuperados","model":"res://assets/industry/appliance.tscn","stack":4,"weight":1.2,"use":"Separar na processadora.","icon":"metal"},
	"salvaged_electronics":{"name":"Eletrônico danificado","category":"Objetos recuperados","model":"res://assets/industry/electronics.tscn","stack":4,"weight":1.2,"use":"Desmontar na processadora.","icon":"metal"},
	"salvaged_tire":{"name":"Pneu danificado","category":"Objetos recuperados","model":"res://assets/industry/tire.tscn","stack":4,"weight":1.2,"use":"Triturar na processadora.","icon":"vehicle_tire"},
	"salvaged_motor":{"name":"Mecanismo danificado","category":"Objetos recuperados","model":"res://assets/industry/motor.tscn","stack":4,"weight":1.2,"use":"Desmontar na processadora.","icon":"vehicle_engine"},
	"recovered_rubble":{"name":"Entulho recuperado","category":"Objetos recuperados","model":"res://assets/industry/rubble.tscn","stack":4,"weight":1.2,"use":"Triturar na processadora.","icon":"stone"},
	"crushed_rubble":{"name":"Entulho triturado","category":"Materiais industriais","model":"res://assets/industry/rubble.tscn","stack":12,"weight":0.45,"use":"Misturar concreto reciclado.","icon":"stone"},
	"electronic_parts":{"name":"Componentes eletrônicos","category":"Componentes","model":"res://assets/industry/electronics.tscn","stack":12,"weight":0.45,"use":"Fabricar circuitos.","icon":"metal"},
	"mechanical_parts":{"name":"Componentes mecânicos","category":"Componentes","model":"res://assets/industry/motor.tscn","stack":12,"weight":0.45,"use":"Montar máquinas e motores.","icon":"metal"},
	"rubber":{"name":"Borracha reciclada","category":"Materiais industriais","model":"res://assets/industry/rubber.tscn","stack":12,"weight":0.45,"use":"Material para futuras peças e vedações.","icon":"metal"},
	"steel_bar":{"name":"Barra de aço","category":"Metais recuperados","model":"res://assets/industry/steel_bar.tscn","stack":12,"weight":0.45,"use":"Fabricar componentes e máquinas.","icon":"metal"},
	"aluminum_bar":{"name":"Barra de alumínio","category":"Metais recuperados","model":"res://assets/industry/aluminum_bar.tscn","stack":12,"weight":0.45,"use":"Fabricar componentes.","icon":"metal"},
	"copper_bar":{"name":"Barra de cobre","category":"Metais recuperados","model":"res://assets/industry/copper_bar.tscn","stack":12,"weight":0.45,"use":"Reserva de cobre recuperado.","icon":"metal"},
	"iron_plate":{"name":"Chapa de ferro","category":"Componentes","model":"res://assets/industry/plate.tscn","stack":12,"weight":0.45,"use":"Montar e reparar máquinas.","icon":"metal"},
	"aluminum_plate":{"name":"Chapa de alumínio","category":"Componentes","model":"res://assets/industry/aluminum_plate.tscn","stack":12,"weight":0.45,"use":"Fabricar componentes leves.","icon":"metal"},
	"iron_pipe":{"name":"Tubo de ferro","category":"Componentes","model":"res://assets/industry/pipe.tscn","stack":12,"weight":0.45,"use":"Material para tubulações.","icon":"pipe_kit"},
	"screws":{"name":"Parafusos","category":"Componentes","model":"res://assets/industry/screws.tscn","stack":12,"weight":0.45,"use":"Montar kits e equipamentos.","icon":"metal"},
	"gear":{"name":"Engrenagem","category":"Componentes","model":"res://assets/industry/gear.tscn","stack":12,"weight":0.45,"use":"Montar mecanismos.","icon":"metal"},
	"copper_wire":{"name":"Fio de cobre","category":"Componentes","model":"res://assets/industry/wire.tscn","stack":12,"weight":0.45,"use":"Montar circuitos e motores.","icon":"metal"},
	"plastic_sheet":{"name":"Chapa plástica","category":"Componentes","model":"res://assets/industry/plastic.tscn","stack":12,"weight":0.45,"use":"Montar circuitos e equipamentos.","icon":"metal"},
	"plastic_container":{"name":"Recipiente plástico","category":"Componentes","model":"res://assets/industry/container.tscn","stack":12,"weight":0.45,"use":"Construir armazenamento e redes de água.","icon":"metal"},
	"glass_panel":{"name":"Painel de vidro","category":"Componentes","model":"res://assets/industry/glass_panel.tscn","stack":12,"weight":0.45,"use":"Material de construção.","icon":"glass"},
	"plank":{"name":"Tábua","category":"Materiais industriais","model":"res://assets/industry/plank.tscn","stack":12,"weight":0.45,"use":"Produzir estruturas e equipamentos.","icon":"wood"},
	"beam":{"name":"Viga de madeira","category":"Materiais industriais","model":"res://assets/industry/beam.tscn","stack":12,"weight":0.45,"use":"Produzir estruturas e equipamentos.","icon":"wood"},
	"sawdust":{"name":"Serragem","category":"Materiais industriais","model":"res://assets/industry/sawdust.tscn","stack":12,"weight":0.45,"use":"Misturar composto orgânico.","icon":"wood"},
	"animal_feed":{"name":"Ração vegetal","category":"Materiais industriais","model":"res://assets/industry/feed.tscn","stack":12,"weight":0.45,"use":"Produção para futura pecuária.","icon":"wood"},
	"concrete":{"name":"Concreto reciclado","category":"Materiais industriais","model":"res://assets/industry/concrete.tscn","stack":12,"weight":0.45,"use":"Material de construção.","icon":"metal"},
	"industrial_motor":{"name":"Motor industrial","category":"Componentes","model":"res://assets/industry/engine.tscn","stack":12,"weight":0.45,"use":"Montar máquinas e transporte.","icon":"vehicle_engine"},
	"circuit":{"name":"Circuito montado","category":"Componentes","model":"res://assets/industry/circuit.tscn","stack":12,"weight":0.45,"use":"Montar controladores.","icon":"metal"},
	"repair_kit":{"name":"Kit de peças","category":"Componentes","model":"res://assets/industry/kit.tscn","stack":12,"weight":0.45,"use":"Reparo e montagem industrial.","icon":"tool"},
	"used_vehicle_engine":{"name":"Motor recuperado","category":"Veículos","model":"res://assets/industry/engine.tscn","stack":1,"durability":10000,"weight":5.0,"use":"Instalar no compartimento do motor vazio, mantendo a condição recuperada.","icon":"vehicle_engine"},
	"used_vehicle_battery":{"name":"Bateria recuperada","category":"Veículos","model":"res://assets/vehicles/battery.tscn","stack":1,"durability":10000,"weight":2.5,"use":"Instalar em um compartimento de bateria vazio.","icon":"vehicle_battery"},
	"used_vehicle_tank":{"name":"Tanque recuperado","category":"Veículos","model":"res://assets/industry/container.tscn","stack":1,"durability":10000,"weight":2.0,"use":"Instalar em veículo sem tanque. Não contém combustível.","icon":"vehicle_tank"},
	"used_vehicle_radiator":{"name":"Radiador recuperado","category":"Veículos","model":"res://assets/industry/plate.tscn","stack":1,"durability":10000,"weight":2.0,"use":"Instalar em veículo sem radiador.","icon":"metal"},
	"used_vehicle_tire":{"name":"Pneu recuperado","category":"Veículos","model":"res://assets/industry/tire.tscn","stack":1,"durability":10000,"weight":2.0,"use":"Instalar num cubo vazio, mantendo a condição recuperada.","icon":"vehicle_tire"},
	"vehicle_chassis":{"name":"Chassi automotivo","category":"Veículos","model":"res://assets/industry/beam.tscn","stack":1,"weight":12.0,"use":"Selecionar Montar chassi na mochila e posicionar em terreno seco e livre.","icon":"metal"},
	"vehicle_engine":{"name":"Motor automotivo","category":"Veículos","model":"res://assets/industry/engine.tscn","stack":4,"weight":5.0,"use":"Substituir motor do veículo.","icon":"vehicle_engine"},
	"vehicle_battery":{"name":"Bateria automotiva","category":"Veículos","model":"res://assets/vehicles/battery.tscn","stack":4,"weight":2.5,"use":"Substituir bateria; permite partida.","icon":"vehicle_battery"},
	"vehicle_tank":{"name":"Tanque automotivo","category":"Veículos","model":"res://assets/industry/container.tscn","stack":4,"weight":2.0,"use":"Substituir tanque danificado.","icon":"vehicle_tank"},
	"vehicle_tire":{"name":"Pneu utilizável","category":"Veículos","model":"res://assets/industry/tire.tscn","stack":4,"weight":2.0,"use":"Substituir um dos quatro pneus.","icon":"vehicle_tire"},
	"fuel_can":{"name":"Galão de combustível","category":"Veículos","model":"res://assets/vehicles/fuel_can.tscn","stack":4,"weight":2.5,"use":"Abastecer 25 unidades; recuperado em quantidade finita.","icon":"fuel"},
	"fire_extinguisher":{"name":"Extintor","category":"Veículos","model":"res://assets/vehicles/fire_extinguisher.tscn","stack":1,"weight":2.0,"use":"Apagar um incêndio automotivo no painel de manutenção. Cilindro recuperado como sucata de aço.","icon":"metal"},
	"empty_fuel_can":{"name":"Galão vazio","category":"Veículos","model":"res://assets/vehicles/empty_fuel_can.tscn","stack":4,"weight":0.35,"use":"Recipiente devolvido após abastecer.","icon":"fuel"}
}

static func has(id: String) -> bool:
	return ITEMS.has(id)

static func definition(id: String) -> Dictionary:
	return ITEMS.get(id, {})

static func label(id: String) -> String:
	return str(definition(id).get("name", id))

static func max_stack(id: String) -> int:
	return int(definition(id).get("stack", 0))

static func edible(id: String) -> bool:
	return definition(id).has("food")

static func medicine(id: String) -> bool:
	return definition(id).has("heal")


static func quickable(id: String) -> bool:
	return edible(id) or medicine(id) or definition(id).get("equip","")=="hand"

static func icon(id: String) -> Texture2D:
	var name: String=definition(id).get("icon","")
	return load("res://assets/ui/"+name+".svg") as Texture2D if not name.is_empty() else null

static func max_condition(id: String) -> int:
	return int(definition(id).get("durability",0))

static func valid_condition(id: String,value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and value>=0 and value<=max_condition(id)
