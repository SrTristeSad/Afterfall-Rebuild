# Arquitetura atual

- `scenes/main.gd`: ciclo de menu, seleção de mundo e entrada; input map.
- `scenes/game_world.gd`: composição local dos sistemas e interações; relógio, HUD, persistência.
- `actors/player/`: CharacterBody, animações, câmeras e movimento.
- `systems/world/`: `world_layout.gd`: coordenadas, sementes, descritores; `world_terrain.gd`: campo de alturas global; `world_stream.gd`: carga/descarregamento, descoberta e estado por região; `exploration_sites.gd`: seleção aditiva de lotes, composição e saque contextual; `region.gd`: composição local, interação e IDs estáveis.
- `systems/environment/`: relógio visual e malhas de vegetação instanciadas.
- `systems/inventory/inventory.gd`: slots reais como fonte de verdade; transações agregadas compatíveis, transferências atômicas, layout e divisão. `equipment.gd` referencia itens reais, controla mão, mochila e atalhos.
- `systems/inventory/regional_storage.gd`: estoques determinísticos, alterações esparsas, drops e validação.
- `data/item_catalog.gd`: catálogo central inicial.
- `systems/survival/`: necessidades, consumo, recuperação/ferimentos.
- `systems/recycling/foundry.gd`: carga, produção temporizada e estoque fundido.
- `core/persistence/save_store.gd`: validação, gravação transacional, backup e múltiplas sementes.
- `interfaces/`: apresentação de HUD, inventário, pausa e controles iniciais por toque. `inventory_panel.gd`/ `inventory_slot.gd`: grades, inspeção, comandos e drag-and-drop sem estoque próprio.
- `assets/`, `shaders/`: arte, modelos e acabamento visual, sem regras de simulação.
- `tests/`: testes em Godot, inclusive integração da cena e física.

Não há dependências de servidor. O estado de cada região fica separado da cena; o mesmo ID local pode existir em regiões distintas. O perfil global e o cache de vegetação são compartilhados. O mundo contém uma única iluminação e uma janela de proximidade.
