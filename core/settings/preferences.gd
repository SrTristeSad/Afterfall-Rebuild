extends RefCounted
## Preferências locais: independentes dos mundos e sem efeito na simulação.
const IDS = ["very_low", "low", "medium", "high", "custom"]
const NAMES = ["Muito baixo", "Baixo", "Médio", "Alto", "Personalizado"]
const PRESETS = {
	"very_low": {"shadows":false,"distance":25,"rain":60,"shrubs":25,"msaa":0,"fps":30},
	"low": {"shadows":true,"distance":30,"rain":120,"shrubs":50,"msaa":0,"fps":30},
	"medium": {"shadows":true,"distance":55,"rain":240,"shrubs":100,"msaa":0,"fps":60},
	"high": {"shadows":true,"distance":90,"rain":360,"shrubs":100,"msaa":2,"fps":60}
}
static var path := "user://graphics.cfg"
static var current: Dictionary = {}

static func preset(id: String) -> Dictionary:
	var result: Dictionary = PRESETS.get(id,PRESETS.medium).duplicate()
	result.profile = id if PRESETS.has(id) else "medium"
	result.sensitivity = 1.0
	return result

static func normalized(data: Dictionary) -> Dictionary:
	var id := str(data.get("profile","medium"))
	var result := preset(id)
	if id == "custom":
		result.profile = id
		for key in ["distance","rain","shrubs","msaa","fps"]:
			var raw: Variant = data.get(key,result[key])
			if raw is int or raw is float:
				result[key] = int(raw)
		result.distance = clampi(result.distance,20,100)
		result.rain = clampi(result.rain,0,360)
		result.shrubs = clampi(result.shrubs,0,100)
		result.msaa = 2 if result.msaa == 2 else 0
		result.fps = 30 if result.fps == 30 else 60
		result.shadows = bool(data.get("shadows",true))
	var sensitivity: Variant = data.get("sensitivity",1.0)
	if sensitivity is float or sensitivity is int:
		result.sensitivity = clampf(float(sensitivity),0.4,2.5)
	return result

static func read() -> Dictionary:
	var fallback := preset("low" if OS.has_feature("mobile") else "medium")
	var cfg := ConfigFile.new()
	if cfg.load(path) == OK:
		for key in cfg.get_section_keys("graphics") if cfg.has_section("graphics") else []:
			fallback[key] = cfg.get_value("graphics",key)
	current = normalized(fallback)
	return current.duplicate()

static func values() -> Dictionary:
	return read() if current.is_empty() else current.duplicate()

static func save(data: Dictionary) -> bool:
	current = normalized(data)
	var cfg := ConfigFile.new()
	for key in current:
		cfg.set_value("graphics",key,current[key])
	return cfg.save(path) == OK
