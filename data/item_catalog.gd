extends RefCounted
## IDs estáveis. Catálogo inicial; todo objeto coletável tem uso declarado.
const ITEMS := {
	"apple": {"icon":"eat","name": "Maçã", "category": "Alimentos", "stack": 8, "food": 18.0, "water": 5.0, "weight": 0.18, "model": "res://assets/food/apple.glb", "use": "Consumir para restaurar fome e um pouco de sede."},
	"canned_food": {"icon":"eat","name": "Conserva", "category": "Alimentos", "stack": 6, "food": 32.0, "water": 2.0, "weight": 0.35, "model": "res://assets/food/can-small.glb", "use": "Consumir como alimento durável."},
	"clean_water": {"icon":"water","name": "Água potável", "category": "Bebidas", "stack": 6, "food": 0.0, "water": 35.0, "weight": 0.6, "model": "res://assets/survival/WaterBottle_1.fbx", "use": "Beber para recuperar hidratação; mantém a garrafa vazia."},
	"empty_bottle": {"icon":"water","name":"Garrafa vazia","category":"Recipientes","stack":6,"weight":0.08,"model":"res://assets/survival/WaterBottle_2.fbx","use":"Encher mirando água superficial; reaproveitar após beber."},
	"raw_water": {"icon":"water","name":"Água bruta","category":"Recursos","stack":6,"weight":0.6,"model":"res://assets/survival/WaterBottle_3.fbx","use":"Recurso não potável no jogo. Tratar na cozinha de campo."},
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
	"raw_fish":{"name":"Peixe cru","category":"Alimentos","model":"res://assets/fish/ArmoredCatfish.glb","stack":5,"weight":0.45,"use":"Preparar na cozinha de campo antes de consumir.","icon":"eat"},
	"cooked_fish":{"name":"Peixe preparado","category":"Alimentos","model":"res://assets/farm/cooked_fish.tscn","stack":6,"weight":0.35,"use":"Consumir para recuperar fome.","icon":"eat","food":36.0,"water":0.0},
	"raw_meat":{"icon":"eat","name":"Carne crua","category":"Alimentos","stack":6,"weight":0.6,"model":"res://assets/farm/raw_meat.tscn","use":"Preparar na cozinha de campo."},
	"cooked_meat":{"icon":"eat","name":"Carne preparada","category":"Alimentos","stack":6,"weight":0.5,"model":"res://assets/farm/cooked_meat.tscn","use":"Consumir para recuperar fome.","food":38.0,"water":0.0}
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
