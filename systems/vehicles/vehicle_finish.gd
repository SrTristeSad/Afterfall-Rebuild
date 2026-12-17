extends RefCounted
## A colored recycled-plastic wrap, not a new chemical processing chain.
const OPTIONS={
	"original":{"name":"Original","color":"#b9b9b9"},
	"olive":{"name":"Verde oliva","color":"#74805a"},
	"red":{"name":"Vermelho oxidado","color":"#a04d43"},
	"blue":{"name":"Azul petróleo","color":"#497b89"},
	"sand":{"name":"Areia","color":"#c2ae87"},
	"graphite":{"name":"Grafite","color":"#50565c"},
	"white":{"name":"Branco antigo","color":"#e4e0d3"}
}
const COST={"plastic_sheet":2,"cloth":1}

static func valid(value:Variant)->bool:
	return value is String and OPTIONS.has(value)
