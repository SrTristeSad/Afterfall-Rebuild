extends RefCounted
## IDs estáveis. Catálogo inicial; todo objeto coletável tem uso declarado.
const ITEMS := {
	"apple": {"name": "Maçã", "category": "Alimentos", "stack": 8, "food": 18.0, "water": 5.0, "weight": 0.18, "model": "res://assets/food/apple.glb", "use": "Consumir para restaurar fome e um pouco de sede."},
	"canned_food": {"name": "Conserva", "category": "Alimentos", "stack": 6, "food": 32.0, "water": 2.0, "weight": 0.35, "model": "res://assets/food/can-small.glb", "use": "Consumir como alimento durável."},
	"clean_water": {"name": "Água potável", "category": "Bebidas", "stack": 6, "food": 0.0, "water": 35.0, "weight": 0.6, "model": "res://assets/survival/WaterBottle_1.fbx", "use": "Beber para recuperar hidratação."},
	"scrap_iron": {"name": "Sucata de ferro", "category": "Sucata", "stack": 12, "weight": 0.7, "model": "res://assets/car/debris-plate-a.glb", "use": "Fundir na fornalha universal para obter ferro líquido."},
	"wood": {"name": "Madeira", "category": "Recursos florestais", "stack": 10, "weight": 1.0, "model": "res://assets/survival/WoodLog.fbx", "use": "Combustível da fornalha inicial."},
	"iron_bar": {"name": "Barra de ferro", "category": "Metais recuperados", "stack": 12, "weight": 0.7, "model": "res://assets/items/iron_bar.tscn", "use": "Fabricar o machado na bancada."},
	"bandage": {"name":"Curativo","category":"Medicamentos","stack":8,"weight":0.08,"model":"res://assets/survival/Bandages.fbx","heal":18.0,"use":"Tratamento: recupera 18 de vida e reduz um grau de sangramento."},
	"medkit": {"name":"Kit médico","category":"Medicamentos","stack":3,"weight":0.8,"model":"res://assets/survival/FirstAidKit.fbx","heal":50.0,"use":"Tratamento: recupera 50 de vida e encerra sangramento."},
	"axe": {"name": "Machado recuperado", "category": "Ferramentas", "stack": 1, "weight": 1.4, "model": "res://assets/survival/Axe.fbx", "use": "Cortar árvores para recuperar madeira. Necessário na mochila."}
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
