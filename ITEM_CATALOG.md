# Catálogo de itens

Gerado por `godot --headless --path . -s tools/export_catalog.gd`. Fonte: `data/item_catalog.gd`.

| ID | Nome | Categoria | Pilha | Peso/uni. | Utilidade |
|---|---|---|---:|---:|---|
| apple | Maçã | Alimentos | 8 | 0.18 kg | Consumir para restaurar fome e um pouco de sede. |
| canned_food | Conserva | Alimentos | 6 | 0.35 kg | Consumir como alimento durável. |
| clean_water | Água potável | Bebidas | 6 | 0.60 kg | Beber para recuperar hidratação; mantém a garrafa vazia. |
| empty_bottle | Garrafa vazia | Recipientes | 6 | 0.08 kg | Encher mirando água superficial; reaproveitar após beber. |
| raw_water | Água bruta | Recursos | 6 | 0.60 kg | Recurso não potável no jogo. Tratar na cozinha de campo. |
| scrap_iron | Sucata de ferro | Sucata | 12 | 0.70 kg | Fundir na fornalha universal para obter ferro líquido. |
| wood | Madeira | Recursos florestais | 10 | 1.00 kg | Combustível, construção, fabricação e reparo. |
| iron_bar | Barra de ferro | Metais recuperados | 12 | 0.70 kg | Fabricar ferramentas e proteção, construir portas, portões e bancadas. |
| bandage | Curativo | Medicamentos | 8 | 0.08 kg | Tratamento: recupera 18 de vida e reduz um grau de sangramento. |
| medkit | Kit médico | Medicamentos | 3 | 0.80 kg | Tratamento: recupera 50 de vida e encerra sangramento. |
| backpack | Mochila de expedição | Equipamentos | 1 | 1.20 kg | Equipar para aumentar a capacidade de 12 para 20 espaços. |
| axe | Machado recuperado | Ferramentas | 1 | 1.40 kg | Cortar árvores e recuperar madeira. Desgasta com o uso e pode ser reparado. |
| cloth | Tecido recuperado | Materiais recuperados | 12 | 0.15 kg | Fabricar curativos, proteção, cama e realizar reparos. |
| vest | Colete improvisado | Equipamentos | 1 | 2.50 kg | Reduz dano de contato e desgaste progressivo até precisar de reparo. |

Pesos informativos. Capacidade: 12 espaços padrão, 20 com mochila de expedição equipada, 24 por recipiente. Pilhas reais, organização, transferência, equipamentos referenciados e atalhos. Machado e colete possuem condição individual (0–100); qualidade, validade e categorias adicionais serão integradas progressivamente.
