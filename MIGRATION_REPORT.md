# Auditoria e migração — 0.0.5

## Auditoria complementar 0.9.5

- Base confirmada: Dead-Harvest 785feb8d5242271a912046bfb6ba10856be34e7c. Revisão direta de wildlife_actor/policy/population, water_appearance/water.gdshader, sheltered_rain, survival_hud, vehicle_ground/contact e build_menu/wheel.
- Integrados nesta revisão: política de animais e 11 modelos adicionais compactados, shader e ajustes meteorológicos originais de água, desenhos da bússola/indicadores e retrovisor central, contato do terreno pelas rodas e tração. Chuva sheltered_rain já tinha sido reaproveitada na 0.3.0.
- Ainda não migrados integralmente: reprodução, ecologia de população, infecção, domesticação, leite, colisão veicular com animais, tombamento, construção multinível/decoração, mãos e equipamentos em primeira pessoa, grid livre de fabricação, modelos humanos aprovados (não presentes na revisão auditada). Não importar mineração, multiplayer, objetivos obrigatórios ou sistemas incompatíveis.


**Origem única:** [Dead Harvest, commit 785feb8d5242271a912046bfb6ba10856be34e7c](https://github.com/SrTristeSad/Dead-Harvest/tree/785feb8d5242271a912046bfb6ba10856be34e7c). O projeto informa 0.89.8 no project.godot, mas o HEAD já contém fundição de sucata, água, energia e higiene. O Afterfall estava vazio, em main. Não houve alteração de arquivos rastreados nem publicação no repositório anterior.

## Inventário exato

- 619 arquivos rastreados (54.202.779 bytes).
- 333 GDScripts: 170 de jogo e 163 de testes.
- 53 FBX, 35 GLB, 19 glTF, 25 WAV, 42 SVG, 12 PNG.
- [Inventário integral com hash, tamanho, referências e triagem preliminar](docs/dead_harvest_inventory.tsv), gerado a partir da árvore Git.
- O inventário cobre **todos os arquivos**, mas não equivale a uma revisão funcional manual de cada um. A auditoria detalhada por subsistema continua antes de cada migração.

## Migração selecionada

| Origem | Destino/uso |
|---|---|
| player_movement.gd | actors/player/movement.gd — aceleração, salto com buffer |
| terrain.gd + rural_bridge.gd + rural_paths.gd | systems/world — grade, sementes, água, auxílio de caminhos |
| day_cycle.gd | systems/environment — ciclo visual |
| vegetation_visuals.gd | systems/environment — malhas de árvores e arbustos |
| wounds.gd | systems/survival — ferimentos e pulsos de sangramento, integrado a necessidades (combate futuro) |
| furniture_art.gd | systems/world — somente três estações; removidos casos e referências não usados |
| trecho de world.gd | components/model_fit.gd — ajuste de escala dos modelos |
| shaders de terreno, água submersa e vento | shaders/ — caminhos adaptados |
| modelos selecionados e licenças | assets/ e licenses/ — preservação CC0, sem importar tudo |

## Avaliação dos subsistemas antigos

| Sistema legado | Decisão |
|---|---|
| Movimento, terreno, vegetação, ferimentos, relógio | Compilar e testar; selecionados e integrados. |
| Regras, inventário, carry_slots, crafting, save_store | Funcionais em vários testes, mas acoplados a regras antigas; novo contrato atômico, catálogo e formato de save. |
| Fundição/recycling/foundry_panel | Fluxo de sucata já funcional; reaplicada a separação de sucata, líquido e produto, capacidade e preservação. Sem importar world.gd/survival.gd monolíticos. |
| Câmeras, primeira pessoa, HUD e UI antigos | Referência de controles e aparência; adaptar de forma gradual, novo HUD mínimo. |
| Construção, abrigos, móveis, portas | Módulos build*, site_door, shelter_rain; avaliar arquitetura e migração na 0.4. |
| Agricultura, pesca, animais | homestead, crop_visuals, fish_population, wildlife*; recursos licenciados candidatos, requisitos novos de ecossistema exigem dados regionais. |
| Inteligência artificial e zumbis | actor, zombie_motion, zombie_perception, zombie_activity; adaptar à região e IA simplificada a distância. |
| Veículos | vehicle_survival, vehicle_contact, vehicle_ground, roadside_vehicles; candidatos na 0.8. |
| Eletricidade e água | power, water_network, water_station; avaliar redes existentes antes da automação. |
| Áudio, animações e efeitos | Candidatos: validar origem dos WAVs e parâmetros em jogo. |
| Rede, multiplayer, mineração, objetivos obrigatórios, pedreiras | Não migrar. Referências de mineração no legado não fazem parte das regras de Afterfall. |

## 0.1.1: recipientes, tratamento e novos locais

- Reutilizados seis modelos do legado, provenientes dos pacotes CC0 listados em ASSET_SOURCES.md.
- A implementação antiga de inventário possui conceitos úteis de transferência, mas depende das regras monolíticas do legado; mantido o contrato atômico atual e estendido com recipientes regionais independentes e recuperação de drops. GLoot não incorporado nesta etapa para evitar substituir o contrato já testado e criar dependência sem necessidade; avaliar recursos adicionais na 0.2.
- Reutilizado o módulo `wounds.gd` migrado anteriormente: curativo e kit tratam a severidade e restauram vida com valores autorais do Dead Harvest. Nenhum sistema de mineração, objetivos ou multiplayer do legado foi incorporado.

## 0.2.0: inventário e equipamentos

- Analisados `carry_slots.gd`, `carry_slot_button.gd` e `inventory_view.gd` do legado. O padrão de arraste foi adaptado para duas grades e payload validado; as regras de slots foram reimplementadas no contrato atual sem copiar o catálogo antigo de mineração.
- O item equipado é uma referência a uma pilha possuída, sem duplicar estoque. A mochila de expedição usa modelo CC0 do legado; ícones são recursos autorais reaproveitados.
- O modelo Sam importado traz acessórios visíveis por padrão. Filtrada a malha corporal ao normalizar altura; ocultadas as armas/instrumentos não equipados. Machado utiliza o acessório ligado ao esqueleto original, sem importar armas ou combate do legado.

## Evidência de execução

No Godot 4.8, validados 332 scripts do legado sem falhas de compilação; testes de movimento, ferimentos e vegetação aprovados. Reciclagem/fabricação: 269 verificações, 0 falhas. O teste legado de terreno 0.22 falhou em 224 pares de vértices: análise constatou 224 pares submersos, zero pares secos e zero pares de transição. A grade de água profunda é intencional e foi preservada; no Afterfall o teste de inclinação seca e a natação de superfície foram acrescentados.

A licença e a versão dos addons externos candidatos foram pesquisadas; nenhum foi incorporado ainda. Consulte ASSET_SOURCES.md e THIRD_PARTY_LICENSES.md.

## 0.8.0 — veículos

- Reutilizado núcleo de transmissão e desgaste de `game/vehicle_survival.gd` do legado, adaptando direção, 14 componentes e custos ao inventário universal. `vehicle_contact`/ `vehicle_ground` eram acoplados ao mundo antigo; adotada física CharacterBody3D sobre o terreno/colisores atuais e estados globais independentes das regiões.
- Sedan/truck e cama, mesa e caixa CC0 já presentes. Sons procedurais vehicle_engine, vehicle_roll e vehicle_start convertidos para OGG mono 22,05 kHz. Sem nova dependência externa.

## 0.10.9 — reaproveitamento visual da interface

Tema `game/ui_identity.gd` e 11 ícones originais recuperados do Dead Harvest. HUD circular, bússola e retrovisor anteriormente adaptados permanecem; condição de ferramenta e proteção recuperada da lógica visual do legado com dados locais. Não foi transplantado o inventário inteiro do legado, pois depende de `rules`, `carry_slots`, `loot` e estado de partida incompatíveis. Recriada a interface industrial sobre os buffers persistentes e slots de mochila do Afterfall; as demais telas continuam necessitando revisão específica.

## 0.10.10 — HUD em partida

Reaproveitamento direto de `game/reticle.gd` e das rotinas gráficas de `game/survival_hud.gd` e `game/inventory_view.gd` (barra compacta), adaptadas ao estado local de sobrevivência, equipamento e veículo. O painel de inventário do legado não foi transplantado por decisão do autor. A interface de condução usa o desenho original de três mostradores, sem dependências do modelo de partida antigo, sem inventar indicadores para sistemas ausentes.
