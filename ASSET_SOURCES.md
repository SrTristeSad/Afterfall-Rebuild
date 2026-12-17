# Fontes de recursos

Arte incorporada por reaproveitamento seletivo do Dead Harvest (revisão fixada em MIGRATION_REPORT.md):
- [Kenney Food Kit 2.0](https://kenney.nl/assets/food-kit): maçã e conserva, textura original CC0.
- [Kenney Furniture Kit 2.0](https://kenney.nl/assets/furniture-kit): cama, armário, cadeira, geladeira, mesa, estante; CC0.
- [Kenney Car Kit 3.1](https://kenney.nl/assets/car-kit): sedan, chapa de sucata e textura; CC0.
- [Quaternius](https://quaternius.com/): personagem Sam animado (Ultimate Platformer Pack, conforme licença do projeto anterior), modelos de sobrevivência (garrafa, madeira, machado). CC0 conforme arquivos de licença preservados.
- 0.1.1: adições a partir da mesma revisão e licenças CC0 já arquivadas: Kenney Car Kit (`truck.glb`, `debris-bumper.glb`), Furniture Kit (`cardboardBoxClosed.glb`, `desk.glb`), Quaternius Survival (`Bandages.fbx`, `FirstAidKit.fbx`). Geometria dos galpões e rampas criada no projeto.
- 0.2.0: modelo CC0 `Backpack.fbx` (Quaternius Survival) e oito ícones SVG do próprio Dead Harvest (axe, backpack, bandage, eat, medkit, metal, water, wood), do mesmo commit auditado. O Sam contém acessórios originais; todos são ocultados exceto o machado equipado.
- Vegetação, terreno e geometria das estações: autoria/código do Dead Harvest autorizado para reaproveitamento.
- Casa e barra de ferro: geometria própria da versão atual. Não são recursos de jogos proprietários.

- 0.9.5: 11 modelos adicionais derivados da mesma coleção original CC0 Quaternius Ultimate Animated Animals July 2021: Alpaca, Bull, Cow, Donkey, Fox, Horse, Horse_White, Husky, ShibaInu, Stag e Wolf. Arquivos de origem registrados em assets/wildlife/PROVENANCE.json; GLBs derivados via tools/compact_wildlife.py com malhas, esqueletos, Idle, Walk, Gallop, Eating, Death e ataque. Deer.glb preexistente preservado. Os hashes originais não são hashes dos GLBs compactados.

## Triagem de dependências (16/12/2026)

| Projeto | Licença pública identificada | Aplicação / decisão inicial |
|---|---|---|
| [Terrain3D](https://github.com/TokisanGames/Terrain3D) | MIT | Terreno regional editável; GDExtension C++, testar renderer e Android antes de adotar. |
| [ProtonScatter](https://github.com/HungryProton/scatter) | MIT ([Godot Asset Store](https://store.godotengine.org/asset/hungryproton/protonscatter/)) | Colocação de props; versão atual marcada instável. Alternativa às ferramentas próprias. |
| [LimboAI](https://github.com/limbonaut/limboai) | MIT | Árvores de comportamento/máquinas de estado e demo; avaliar exportação 4.8. |
| [GLoot](https://github.com/peter-kish/gloot) | MIT ([LICENSE](https://github.com/peter-kish/gloot/blob/master/LICENSE)) | Inventário de Godot (4.4+), protótipos e pilhas; avaliar migração na 0.2. |
| [Godot Easy Vehicle Physics](https://github.com/DAShoe1/Godot-Easy-Vehicle-Physics) | MIT | Veículos raycast para Godot 4.2+; candidato ao marco 0.8. |
| [Factory Core Lite](https://github.com/openclawaimac/godot-factory-core-lite) | MIT | GDScript tipado, esteiras, máquinas, divisores e testes; prioridade para investigar em 0.7. |
| [FactoryForge](https://github.com/malgaroshy-maker/factoryforge) | MIT | Simulador de fábrica/PLC 3D; evitar dependências de PLC; avaliar arte separadamente. |
| [ForestWorld](https://github.com/marcencar-lab/ForestWorld) | MIT | Geração procedural de sobrevivência Godot 4.7; avaliar código offline e origem dos assets. |
| [Mindustry](https://github.com/Anuken/Mindustry) | GPL-3.0 | Referência conceitual de logística, sem copiar código. |
| [Cataclysm-DDA](https://github.com/CleverRaven/Cataclysm-DDA) | CC BY-SA 3.0 principal; exceções próprias | Referência conceitual sistêmica, sem importar código ou conteúdo. |

Existência e licenças acima verificadas em páginas públicas/documentos do projeto. Nenhum desses addons foi ainda incorporado: antes de importar, fixar revisão, auditar arquivos e recursos separadamente, executar teste de compatibilidade. Deste modo evitamos dependências nativas prematuras e conteúdo sem licença individual confirmada.

- 0.2.1: modelo animado Zombie_Basic e atlas, derivados do mesmo acervo CC0 (Quaternius Zombie/Ultimate Platformer Pack); GLB compactado com cinco animações utilizadas, malhas e esqueleto preservados. Tecido/colete em geometria low-poly e respectivos ícones criados para Afterfall; composição provisória sujeita a validação visual.

- 0.3.0: Quaternius Survival CC0, do mesmo repositório autorizado: Bonfire, Pot, WaterBottle_2 e WaterBottle_3 (FBX). Onze sons originais procedurais do Dead Harvest, gerados pelos scripts do legado e convertidos com FFmpeg de WAV para OGG mono 22,05 kHz. Sem áudio externo ou música comercial. Chuva/clock, movimento e percepção adaptados do legado e integrados à arquitetura regional.

- 0.4.0: geometria autoral/procedural de tábuas, ferragens, encaixes e mobiliário do Afterfall; cama CC0 e modelo de bancada já presentes no acervo autorizado. Layout compartilhado adaptado da construção do Dead Harvest, sem importação de cenas ou dependências de mineração.

- 0.5.0: cultivos e iconografia de vara adaptados do Dead Harvest; estágios visuais procedurais reaproveitados. ArmoredCatfish.glb, Quaternius LowPoly Models CC0, byte a byte do acervo anterior. Deer.glb derivado do Deer.gltf do pacote Ultimate Animated Animals July 2021 CC0, arquivo autoral fornecido ao legado, cinco clips selecionados e amostrados via tools/compact_deer.py; geometria/esqueleto preservados. Modelos simples de alimentos, enxada, vara e sementes e ícone de semente gerados no projeto.

- 0.10.7: dois modelos originais de TV e computador em cenas modulares `assets/industry/*_salvage.tscn`; meshes de cadeira/estante Kenney particionados em execução, sem mudança dos arquivos licenciados.
- 0.6.0: 30 cenas de itens em `assets/industry/` geradas internamente com primitivas low-poly; modelagem original das quatro novas estações em `furniture_art.gd`, sem novos recursos de terceiros.

- 0.7.0: doze dispositivos low-poly originais em `systems/automation/device_art.gd`, conexões esquemáticas instanciadas. Factory Core Lite: README e LICENSE MIT (Joey Vice) verificados no GitHub; simulação em ticks, esteiras e máquinas adequadas como referência, mas é um kit 2D com energia stub e modelo de save próprio. FactoryForge: README e LICENSE MIT (Mahamed Algaroshy) conferidos; C#/Mono, Python e PLC/simulação física não se encaixam no Afterfall offline leve. Optou-se por implementar GDScript próprio sobre estoques/IDs/save existentes, sem importar código, sprites ou dependências desses projetos.

- 0.8.0: sedan/truck do Kenney Car Kit e cama/mesa/caixa do Furniture Kit já importados. Três sons procedurais automotivos do Dead Harvest convertidos WAV → OGG por FFmpeg, sem áudio externo. Três novos modelos low-poly próprios (bateria, galões cheio/vazio).

- 0.9.0: mudas reutilizam as malhas de vegetação autorais já incorporadas; solo exposto e tocos são novas primitivas geradas no próprio projeto. Nenhum recurso de terceiro adicional.

- 0.9.7: [Rally Cars Low Poly 3D Models](https://github.com/kayquer/rally-cars-low-poly-3d-models), Kayque Rotondo, CC0 1.0. Três GLBs originais (Brigadeiro, Rapadura e Cuscuz), texturas incorporadas extraídas pelo Godot. Licença em `licenses/Rally-Cars-CC0.txt`. Eixo frontal +Z; os carros dirigíveis são rotacionados para -Z. Sombra plana original desativada.

- 0.9.8: conceito de componente soltável de Go3DGoGodot (MIT), adaptado do Godot 3 ao Godot 4: `actors/vehicles/detachable_part.gd`. Deformação própria por quatro direções inspirada na técnica descrita pelo projeto [Car Crash Simulator](https://github.com/lightcodegit/carcrashsimulator), sem importar seu código.

- 0.10.9: tema compartilhado `game/ui_identity.gd` e 11 ícones do acervo autorizado Dead Harvest (dirty_water, fish, fuel, glass, pipe_kit, stone, tool, vehicle_battery, vehicle_engine, vehicle_tank, vehicle_tire); reutilização sem novos recursos externos.

- 0.10.11: Quaternius **Ultimate Animated Character Pack – Nov 2019**, ZIP fornecido pelo criador. Casual_Male, Zombie_Male e Zombie_Female derivados do glTF original via tools/compact_humanoids.py (nove clips, rig e malhas preservados). Licença original CC0 em licenses/Quaternius-Ultimate-Animated-Characters-CC0.txt. Nove novos objetos modulares em assets/industry/salvage_*.tscn são geometria original low-poly do projeto.

- 0.10.12: correção autoral: **Quaternius Ultimate Modular Men – Feb 2022** (ZIP fornecido pelo criador, CC0). Adventurer, Worker e Casual_Hoodie dos FBX Individual Characters; importação Blender 4.3, seleção de clips, remoção do acessório de mochila embutido, criação das poses de agachamento e marcha infectada, ajuste de cores/alpha e compactação via tools/export_modular_characters.py e tools/compact_modular_characters.py. Licença original em licenses/Quaternius-Ultimate-Modular-Men-CC0.txt. Os três GLBs de 2019 usados por engano na 0.10.11 foram removidos. Universal Base Characters Standard foi avaliado, mas não integrado nesta versão.

- 0.10.14: chave de desmontagem em assets/items/salvage_wrench.tscn, geometria low-poly própria e ícone tool.svg já recuperado do Dead Harvest. Nenhum novo asset externo.

- 0.10.15: rig procedural de luvas e mangas de `game/first_person_hands.gd` do Dead Harvest (785feb8), reutilizado em `actors/player/first_person_hands.gd`. Modelos existentes do catálogo; nenhum novo recurso externo.
