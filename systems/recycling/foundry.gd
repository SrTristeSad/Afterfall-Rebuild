extends RefCounted
## Primeira cadeia: sucata -> ferro fundido (interno) -> barra.
## A fornalha e a recicladora são estações diferentes.
const DURATION := 8.0
const CAPACITY := 12
var liquid: int = 0
var charge: int = 0
var remaining: float = 0.0

func start(inventory: RefCounted,requested:int=0) -> bool:
	if charge > 0 or liquid >= CAPACITY:
		return false
	var amount: int = mini(CAPACITY - liquid, mini(inventory.amount("scrap_iron"), 4))
	if requested!=0:
		if requested<1 or requested>amount:
			return false
		amount=requested
	if amount <= 0 or not inventory.change({"scrap_iron": -amount, "wood": -1}):
		return false
	charge = amount
	remaining = DURATION
	return true

func step(dt: float) -> void:
	if charge == 0:
		return
	remaining = maxf(0, remaining - maxf(0, dt))
	if remaining <= 0.0:
		liquid += charge
		charge = 0

func mold(inventory: RefCounted,qty:int=1) -> bool:
	if qty<=0 or liquid<qty or not inventory.change({"iron_bar": qty}):
		return false
	liquid -= qty
	return true

func snapshot() -> Dictionary:
	return {"liquid": liquid, "charge": charge, "remaining": remaining}

func restore(data: Dictionary) -> bool:
	for key in ["liquid", "charge", "remaining"]:
		if not (data.get(key) is int or data.get(key) is float) or not is_finite(float(data[key])):
			return false
	var l := int(data.liquid)
	var c := int(data.charge)
	var r := float(data.remaining)
	if float(l) != float(data.liquid) or float(c) != float(data.charge) or l < 0 or c < 0 or l + c > CAPACITY or c > 4 or r < 0 or r > DURATION or (c == 0 and r != 0) or (c > 0 and r <= 0):
		return false
	liquid = l
	charge = c
	remaining = r
	return true
