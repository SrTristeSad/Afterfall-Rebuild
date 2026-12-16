extends SceneTree
## Generate the readable catalogue from the authoritative registry.
const Catalog=preload("res://data/item_catalog.gd")

func _initialize() -> void:
	var lines:=PackedStringArray([
		"# Catálogo de itens", "",
		"Gerado por `godot --headless --path . -s tools/export_catalog.gd`. Fonte: `data/item_catalog.gd`.", "",
		"| ID | Nome | Categoria | Pilha | Peso/uni. | Utilidade |",
		"|---|---|---|---:|---:|---|"])
	for id in Catalog.ITEMS:
		var entry: Dictionary=Catalog.ITEMS[id]
		lines.append("| %s | %s | %s | %d | %.2f kg | %s |" % [id,entry.name,entry.category,entry.stack,entry.weight,entry.use])
	lines.append("")
	lines.append("Pesos informativos. Capacidade: 12 espaços padrão, 20 com mochila de expedição equipada, 24 por recipiente. Pilhas reais, organização, transferência, equipamentos referenciados e atalhos. Machado e colete possuem condição individual (0–100); qualidade, validade e categorias adicionais serão integradas progressivamente.")
	lines.append("")
	var f:=FileAccess.open("res://ITEM_CATALOG.md",FileAccess.WRITE)
	if f==null:
		printerr("Não foi possível gerar ITEM_CATALOG.md")
		quit(1)
		return
	f.store_string("\n".join(lines))
	f.close()
	print("Catálogo: %d itens." % Catalog.ITEMS.size())
	quit()
