# Estado atual — 0.4.0

**Última implementação:** construção modular e móveis utilizáveis, armazenamento, manutenção, suporte e abrigo real integrados à sobrevivência ambiental. Mantidos todos os sistemas de mundo e armazenamento. O documento AGENTS.md contém o prompt autoral original integralmente. Esta é a primeira pré-alfa, não o Alfa 1.

## Funcional
- Menu, nova semente, continuar e mundos separados.
- Sistema offline, terreno determinístico contínuo, rio, lago inicial, floresta, casas acessíveis, postos de recuperação, estradas e pontes. Nove regiões vizinhas ativas, com carga gradual.
- Movimento/corrida/pulo/natação e mergulho, animações do personagem e duas câmeras.
- HUD contextual PT-BR, bússola, mochila, necessidades, consumo e descanso básico.
- Recuperação finita de sucata; processamento com duração, molde sem perda em mochila cheia, fabricação de machado, coleta de madeira.
- Salvamento JSON v6 com migração de v1/v2/v3/v4/v5, autosave, gravação segura, backup, restauração de objetos cortados/coletados e processo industrial.
- Depósitos de distribuição, oficinas mecânicas, propriedades rurais, postos médicos e mercearias adicionados sobre terreno existente, com rampas e recursos contextuais.
- Recipientes de 24 espaços (pilhas), transferência bilateral por quantidade, estoque vazio persistente, soltura de itens e recuperação em piso seco.
- Curativos +18 vida e −1 nível de sangramento; kit médico +50 e encerra sangramento. Mapa de setores visitados, com detalhes do local.
- Inventário visual com ícones reaproveitados, seleção, inspeção e peso informativo, divisão, fusão, troca interna, organização, transferência por destino entre recipientes e soltura exata.
- Machado equipado na mão (auto-equipado ao fabricar, para manter o fluxo original). Mochila de expedição recuperável em propriedade rural, capacidade 20 e proteção contra retirada indevida.
- Quatro atalhos configuráveis para ações de alimento, medicamento e ferramenta; disponibilidade e equipamento sincronizados.
- Correção de acessórios embutidos no Sam: apenas o machado equipado permanece visível; mochila ancorada ao torso.
- Bancada com três receitas, reparo e desmontagem; tecido finito em recipientes rurais e médicos.
- Durabilidade individual de machado e colete preservada em transferências, drops e saves; quebra impede uso até reparar.
- Colete improvisado equipável com redução real de dano; combate com punhos/machado, infectados animados com visão, memória e retorno. Infectados derrotados não reaparecem.
- Clima derivado da semente/tempo: chuva, nuvens, neblina, vento, umidade, temperatura e quatro estações; colisões interrompem gotas em telhados; abrigo combate umidade e frio.
- Energia e sono afetam movimento; descanso adianta duas horas com custos de necessidades e progresso de processos. Oxigênio, afogamento sem sangramento, mergulho e recuperação de fôlego.
- Agachar reduz ruído e campo visual efetivo das ameaças. Infectado investiga sons, percebe por cone e contorna obstáculos simples.
- Áudio procedural do legado em OGG (11 efeitos/ambientes); volume de ambiente/efeitos controlável e persistido à parte. Passos secos/molhados, sons de infectado e combate.
- Coleta por mira na superfície de água, garrafa vazia conservada após consumo, cozinha de campo com tratamento de 12s, combustível e produto pronto persistentes.
- Construção: 11 peças modulares, encaixes compartilhados, prévias verdes/vermelhas, custos atômicos, validação de terreno e colisões, portas e portões com folhas móveis, telhados integrados à chuva, baús/camas/bancadas, reparo e desmontagem; estado persistente por região.
- Testes reais de execução headless e workflow CI configurado.

## Parcial
- Controles digitais de toque (não testados no aparelho).
- Inventário por slots com durabilidade em duas classes; faltam validade, catálogo extenso, reparos e proteção mais abrangentes. Modelos de equipamentos ainda precisam de avaliação visual.
- Combate e ferimentos integrados em escopo inicial: IA com evasão local mas sem navegação global, infectados de um tipo em locais selecionados; faltam outras ameaças, armas e variedade.
- Estações fixas de fornalha/recicladora e cozinha, somente ferro e tratamento de água; bancada construível pelo jogador. Fraturas, infecções, alimentos perecíveis, culinária de refeições e proteção térmica diversificada ainda pendentes.

## Próxima tarefa
**Próximo: 0.5.0 (agricultura, animais e ecossistema).** Implementar plantio, crescimento, colheita, ciclo de alimentos e fauna inicial, integrando clima, ferramentas, base e inventário. Continuar ampliação de construção e sobrevivência nos marcos seguintes.

A geração regional é a fundação: cidades extensas, fábricas, cavernas e agricultura ativa ainda não existem; a propriedade rural é um abrigo/estoque inicial, não uma fazenda funcional.

Depois, expandir catálogo, inventário, ameaças, construção, agricultura/ecossistema, indústria universal, automação e veículos, conforme ROADMAP.md/AGENTS.md.

## Decisões confirmadas
- Afterfall-Rebuild main; Dead Harvest exclusivamente como fonte de reaproveitamento.
- Godot 4/GDScript; single-player offline; Windows e Android; PT-BR.
- Sem mineração/jazidas/extrator de metal do solo. Sucata finita.
- Fornalha derrete; recicladora molda; automação opcional; estilo low-poly.
- Não publicar comercialmente nem mudar visibilidade sem aprovação.

## Decisões técnicas de balanceamento e apresentação (revisáveis)
- Regiões de 244 m, mundo finito de 2.196 × 2.196 m (81 regiões), janela 3 × 3, 12 slots padrão, 20 com mochila equipada, 24 por recipiente, até 128 pilhas soltas por região, receita 1 madeira + até 4 sucatas, 8 s/lote.
- Oficina pré-existente para permitir ciclo jogável antes de construção.
- Paleta natural, formas das estações reaproveitadas, cabana de geometria própria.
- Compatibility renderer; Godot 4.8 disponível neste ambiente.
- Balanceamento 0.3.0: 5 dias por estação, dia de 720s, oxigênio −7/s submerso, tratamento de água até 2 unidades em 12s por madeira, descanso de 2h virtuais. Valores provisórios.
- Construção 0.4.0: módulos 4 m × 4 m, pé-direito 2,6 m, 160 peças por setor, 1 móvel por célula, cobertura requer 2 bordas estruturais; custos, reparo e restituição provisórios.
- Proposta: manter GDScript sem addons inicialmente e testar candidatos no marco necessário.

## Pendências
Ver KNOWN_ISSUES.md, TEST_REPORT.md e ASSET_SOURCES.md. Não alegar qualidade visual, FPS no PC/Android, build de plataforma ou execução CI sem evidência.
