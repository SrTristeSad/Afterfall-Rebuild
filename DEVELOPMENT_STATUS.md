# Estado atual — 0.10.8

**Última implementação:** representação 3D animada das seis máquinas industriais, bandejas com amostras do catálogo, indicadores e progresso sincronizados ao lote real; modo rápido preservado e reconstrução visual ao carregar regiões. Anterior: desmontagem gradual de seis objetos do cenário, retirada física de portas/rodas, peças geométricas de cadeira/estante, TV e computador low-poly recuperáveis, colisão ajustada e save de progresso. Anterior: dez receitas adicionais de reciclagem, cinco desmontagens por slot na bancada, remoção persistente de móveis/eletrodomésticos/caminhão e recuperação de peças sobreviventes em carcaças frias. Correção de ciclo de duplicação industrial de pneus. Anterior: transplante de componentes usados com condição individual, montagem industrial e posicionamento de chassi, instalação progressiva, save compatível e condução após montagem. Anterior: inspeção por mira dos componentes, capô aberto por mouse, painel contextual, cabos e suportes vazios, fumaça, vazamentos, pneus murchos e trincas; tanque inspecionado pelo bocal. Anterior: serviço automotivo visual no mundo, com câmera temporária, ferramenta animada no personagem, progresso e consumo somente ao concluir. Anterior: revestimento pessoal persistente em seis cores mais original, compartimento do motor com componentes e representação visual das quatro melhorias; encaixe animado e replay do último serviço sem consumo; texturas originais preservadas. Anterior: diagnóstico e manutenção por categorias, quatro melhorias mecânicas persistentes com custos industriais e eficácia dependente do desgaste; roda ausente impede dirigir. Anterior: ciclo de explosão, incêndio contínuo, dano térmico e por explosão, extintor e carcaça reciclável; tempo de incêndio persistente em save. Anterior: desmontagem gradual de carros doadores (nove passos persistentes) e painel dedicado a carcaças explodidas, que exige retirar componentes restantes antes da estrutura final. Explosão visual sem dano radial naquele marco. Anterior: desmontagem física, pickups persistentes, dobradiças, deformação individual e estado de carcaça destruída; correção da retirada imediata do carro doador. Anterior: modelos modulares CC0, desmontagem de rodas/portas/luzes com alteração visual, correção da carcaça fantasma após recarga. Anterior: fabricação livre 2×2 e 3×3 reconhece combinações exatas, com arraste e clique, confirmação atômica e guia de receitas; fornalha e recicladora da origem têm escolha explícita de lote. Save v12 preservado. Anterior: retomada de recursos comprovados do Dead Harvest: 12 modelos animados de fauna, distribuição regional e política original, shader de água com condições meteorológicas, HUD circular/bússola/retrovisor central, inclinação e tração de veículo. Anterior: revisão de jogabilidade por feedback autoral: mouse, seleção contextual de veículos, ingredientes colocados manualmente na bancada, construção com categorias/troca persistente e água translúcida animada. Pendências prioritárias: relevo, personagens do pacote humano aprovado, densidade/variedade de fauna e infectados, navegação em edificações e decoração livre. Anterior: rampa acessível à oficina, animação ao coletar madeira e jornada sem fixtures integrando indústria, fabricação, construção e cultivo com sobrevivência. Anterior: geração otimizada de terreno/estradas/água, pausa e save ao suspender, jornada de dois dias com suprimentos coletados e correção de ETC2/ASTC para Android. Anterior: cinco perfis gráficos, preferências persistentes, toque nativo multi-dedos, cache regional limitado, testes e pipeline de builds nativas. Anterior: sucessão florestal, cicatrizes visuais, teste de cinco dias, telemetria/otimização de streaming e save v12. Anterior: veículos recuperáveis, direção, transporte, manutenção, módulos, câmeras e save v11. Anterior: automação industrial, redes elétricas e hidráulicas, 12 dispositivos construíveis, integração com estoques/receitas/cultivo e save v10. Anterior: indústria universal com seis máquinas construíveis, 34 receitas, materiais recuperados finitos, estoques individuais, transferências e save v9. Anterior: agricultura, primeira fauna terrestre, pesca e recuperação simplificada do ambiente; alimentos ligados à bancada, sobrevivência e cozinha. Mantidos todos os sistemas de mundo e armazenamento. O documento AGENTS.md contém o prompt autoral original integralmente. Esta é a pré-alfa 0.9, não o Alfa 1.

## Funcional
- Menu, nova semente, continuar e mundos separados.
- Sistema offline, terreno determinístico contínuo, rio, lago inicial, floresta, casas acessíveis, postos de recuperação, estradas e pontes. Nove regiões vizinhas ativas, com carga gradual.
- Movimento/corrida/pulo/natação e mergulho, animações do personagem e duas câmeras.
- HUD contextual PT-BR, bússola, mochila, necessidades, consumo e descanso básico.
- Recuperação finita de sucata; processamento com duração, molde sem perda em mochila cheia, fabricação de machado, coleta de madeira.
- Salvamento JSON v12 com migração de v1 a v11, autosave, gravação segura, backup, restauração de objetos cortados/coletados e processo industrial.
- Depósitos de distribuição, oficinas mecânicas, propriedades rurais, postos médicos e mercearias adicionados sobre terreno existente, com rampas e recursos contextuais.
- Recipientes de 24 espaços (pilhas), transferência bilateral por quantidade, estoque vazio persistente, soltura de itens e recuperação em piso seco.
- Curativos +18 vida e −1 nível de sangramento; kit médico +50 e encerra sangramento. Mapa de setores visitados, com detalhes do local.
- Inventário visual com ícones reaproveitados, seleção, inspeção e peso informativo, divisão, fusão, troca interna, organização, transferência por destino entre recipientes e soltura exata.
- Machado equipado na mão (auto-equipado ao fabricar, para manter o fluxo original). Mochila de expedição recuperável em propriedade rural, capacidade 20 e proteção contra retirada indevida.
- Quatro atalhos configuráveis para ações de alimento, medicamento e ferramenta; disponibilidade e equipamento sincronizados.
- Correção de acessórios embutidos no Sam: apenas o machado equipado permanece visível; mochila ancorada ao torso.
- Bancada com receitas de ferramentas, sementes, composto, reparo e desmontagem; tecido finito em recipientes rurais e médicos.
- Durabilidade individual de machado e colete preservada em transferências, drops e saves; quebra impede uso até reparar.
- Colete improvisado equipável com redução real de dano; combate com punhos/machado, infectados animados com visão, memória e retorno. Infectados derrotados não reaparecem.
- Clima derivado da semente/tempo: chuva, nuvens, neblina, vento, umidade, temperatura e quatro estações; colisões interrompem gotas em telhados; abrigo combate umidade e frio.
- Energia e sono afetam movimento; descanso adianta duas horas com custos de necessidades e progresso de processos. Oxigênio, afogamento sem sangramento, mergulho e recuperação de fôlego.
- Agachar reduz ruído e campo visual efetivo das ameaças. Infectado investiga sons, percebe por cone e contorna obstáculos simples.
- Áudio procedural do legado em OGG (11 efeitos/ambientes); volume de ambiente/efeitos controlável e persistido à parte. Passos secos/molhados, sons de infectado e combate.
- Coleta por mira na superfície de água, garrafa vazia conservada após consumo, cozinha de campo com tratamento de 12s, combustível e produto pronto persistentes.
- Construção: 29 peças modulares, encaixes compartilhados, prévias verdes/vermelhas, custos atômicos, validação de terreno e colisões, portas e portões com folhas móveis, telhados integrados à chuva, baús/camas/bancadas, reparo e desmontagem; estado persistente por região.
- Agricultura: quatro espécies cultiváveis (alface, cenoura, tomate, macieira), solo, enxada, água, fertilidade, semente, estágio visual, colheita, recuperação de sementes, composto e progressão regional pelo relógio de jogo.
- Pesca de margem, vara durável, boia, espera, estoque 3 peixes por trecho e recuperação virtual. Cervo animado em setores selecionados, fuga e caça, carcaça, carne e retorno após 3 dias. Peixe/carne preparados em lotes na cozinha existente.
- Árvore cortada pode retornar após dias se a célula permanece livre; concentração de cortes reduz fertilidade inicial de novos canteiros e retarda recuperação.
- Seis tipos de estações com lotes temporizados, cancelamento seguro, entradas/saídas de 40 unidades, conexão manual até 12 m e matérias fundidas nunca carregáveis na mochila; processo salvo individualmente; modo rápido inicial preservado.
- Automação opcional: esteiras configuráveis com filtro, dutos térmicos e aquáticos, lotes contínuos/quantidade definida; cabo, gerador de biomassa, painel solar, turbina, bateria; coleta de chuva, bomba de margem, reservatório e irrigador integrados ao cultivo.
- Frota global com 3 carros em 2 classes, 14 componentes independentes, recuperação de combustível e peças finitas, colisões, desgaste, inventário de 16/24/32 espaços, painel analógico, câmeras interna/externa, faróis e sons. Caminhonete com bancada, cama ou caixa de carga; save conserva posição e carga.
- Sucessão das árvores silvestres independente de corte, controle diário/limites de população e estágios visuais. Tocos, solo exposto e fertilidade alterada por corte, recuperação no relógio e streaming.
- Testes reais de execução headless e workflow CI configurado.

## Parcial
- Controles nativos por dedo e perfis gráficos testados por callbacks/eventos headless, ainda não testados no aparelho. Exportações Windows x86_64 e APK de teste ARMv7/ARM64 da 0.9.2 aprovadas em CI 49939348034, incluindo formato/assinatura; verificar artefatos de cada commit novo. Instalação física pendente.
- Inventário por slots com durabilidade em duas classes; faltam validade, catálogo extenso, reparos e proteção mais abrangentes. Modelos de equipamentos ainda precisam de avaliação visual.
- Combate e ferimentos integrados em escopo inicial: IA com evasão local mas sem navegação global, infectados de um tipo em locais selecionados; faltam outras ameaças, armas e variedade.
- Oficina original com modo rápido de ferro e painel universal independente; máquinas construíveis e cozinha fixa. Produção manual e automática; redes locais simplificadas, componentes industriais usados nos custos dos dispositivos. Sensores, divisão dedicada, válvulas, iluminação e outros usos pendentes. Fraturas, infecções, alimentos perecíveis, culinária de refeições e proteção térmica diversificada ainda pendentes.

## Próxima tarefa
**Próximo: integração visual das cadeias de automação e estabilização para Alfa 1.** Verificar movimento de materiais entre máquinas e depósitos, áudio industrial e legibilidade em partida real. Completar revisão de integração em partida real, balanceamento, hardware, arte, desempenho de geração e exportações instaláveis. O cenário acelerado de cinco dias verifica integração; a nova jornada de dois dias usa entradas do personagem e suprimentos reais, acelerando apenas pelo descanso previsto no jogo. Ainda falta playtest manual em hardware e ampliar a jornada sem fixtures da indústria/construção/cultivo para automação e veículos. Ainda faltam pecuária, domesticação, variedade de animais, alimentos, sistema ambiental completo e pesca visual subaquática.

A geração regional é a fundação: cidades extensas, fábricas e cavernas ainda não existem; propriedades rurais fornecem sementes e abrigo, e áreas livres podem ser cultivadas pelo jogador.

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
- 0.5.0: canteiros de 2 m, 96 por setor, crescimento em passos de 30 s, janela limitada de 480 passos na recuperação distante, cada trecho de água 12 m e três peixes, recuperação após 720 s; cervos em seis setores, retorno após 2.160 s; valores provisórios.
- 0.6.0: 40 unidades por buffer, 24 máquinas construídas por setor, alcance de transferência 12 m, receitas de 4–12 s; parâmetros provisórios.
- 0.7.0: passo de rede 2 s, 48 dispositivos por setor, alcance 6,1 m, bateria 40 energia, reservatório 40 água, histórico até 120 passos; balanceamento provisório.
- 0.8.0: três veículos iniciais, gasolina abstrata (capacidade 100; galão 25), 14 condições, 16/24/32 slots de transporte, 1 módulo por caminhonete; parâmetros provisórios.
- 0.9.0: uma tentativa bem-sucedida de reprodução por dia/setor, 32 árvores adicionais, maturidade após 3 dias, catchup de 6 dias, cicatrizes após corte e telemetria de geração. Valores provisórios.
- Proposta: manter GDScript sem addons inicialmente e testar candidatos no marco necessário.

## Pendências
Ver ALPHA_CHECKLIST.md, KNOWN_ISSUES.md, TEST_REPORT.md e ASSET_SOURCES.md. Não alegar qualidade visual, FPS no PC/Android, build de plataforma ou execução CI sem evidência.
