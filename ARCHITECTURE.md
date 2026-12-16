# Arquitetura atual

- `scenes/main.gd`: ciclo de menu, seleção de mundo e entrada; input map.
- `scenes/game_world.gd`: composição local dos sistemas e interações; relógio, HUD, persistência.
- `actors/player/`: CharacterBody, animações, câmeras e movimento.
- `systems/world/`: região, terreno e composição das estações; IDs estáveis de objetos.
- `systems/environment/`: relógio visual e malhas de vegetação instanciadas.
- `systems/inventory/inventory.gd`: transações atômicas de quantidades e limite por pilhas.
- `data/item_catalog.gd`: catálogo central inicial.
- `systems/survival/`: necessidades, consumo, recuperação/ferimentos.
- `systems/recycling/foundry.gd`: carga, produção temporizada e estoque fundido.
- `core/persistence/save_store.gd`: validação, gravação transacional, backup e múltiplas sementes.
- `interfaces/`: apresentação de HUD, inventário, pausa e controles iniciais por toque.
- `assets/`, `shaders/`: arte, modelos e acabamento visual, sem regras de simulação.
- `tests/`: testes em Godot, inclusive integração da cena e física.

Não há dependências de servidor. Nesta versão a coordenação do mundo ainda é direta; introduzir divisão regional antes de ampliar o volume de conteúdo.
