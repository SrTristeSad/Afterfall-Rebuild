# Changelog

## 0.10.16 — interface veicular simplificada
- Visão geral compacta com combustível, chassi, bloqueios clicáveis, entrada e porta-malas. Estado de cada componente em grade; ações de manutenção e remoção aparecem somente na peça selecionada.
- Desmontagem mostra apenas peças restantes, mantém confirmação final e chave obrigatória. Melhorias em cartões, navegação de retorno e serviço preservam a seleção.
- HUD em movimento preserva três instrumentos e retrovisor do legado, mostra só o aviso prioritário e faróis ligados; instruções contextuais no carro parado. Nenhuma alteração a custos, mecânica, inventário ou save.

## 0.10.15 — mãos e HUD físico do Dead Harvest
- Espaços reais compartilhados entre HUD e mochila: dois sem mochila e oito equipada; capacidade 12/20 preservada. Seleção por teclas, roda e Q, consumo explícito, durabilidade da cópia selecionada e organização sem alterar a barra.
- Rig original de luvas e mangas reaproveitado na primeira pessoa, modelos do catálogo nas duas mãos, vínculo com pulsos em terceira pessoa e visibilidade contextual na condução e manutenção.
- Saves v12 anteriores migram referências para espaços físicos sem perder itens. Grades de fabricação, livro de receitas, máquinas e reciclagem preservados.

## 0.10.14 — desmontagem, atalhos e receitas
- Interação com recicláveis e doadores abre opções sem retirar material. Chave de desmontagem equipada exigida; 4 pontos de desgaste por etapa bem-sucedida, 120 de condição máxima. Receita manual e ferramenta inicial recuperável.
- Veículos: ferramenta exigida para desmontagem, retirada de componentes e módulos; estrutura final bloqueada enquanto houver peças externas.
- Mochila: quatro atalhos por clique/arraste, limpeza por botão direito, atribuição automática de novas ferramentas a espaços livres; condição no HUD.
- Livro de receitas pesquisável e categorizado, disponível no Tab, sem fabricação automática; consulta de receitas movida para o topo das grades.
- Save v12 compatível e distribuição, HUD de sobrevivência, personagens e carros preservados.

## 0.10.13 — distribuição contextual do mundo
- Recicláveis adicionais por tipo de local, com duas etapas e IDs individuais.
- Veículos de campo determinísticos, com modelos modulares existentes e quatro condições mecânicas; surgem ao visitar setores, permanecem deslocados ou desmontados.
- Maior densidade de infectados nos destinos habitados, grupos menores nos bosques e origem segura.
- Solo seco, inclinação e afastamento de acessos, construções e objetos considerados. Saves v12 e recursos anteriores preservados.

## 0.10.10 — recuperação do HUD em partida e condução
- Reaproveitada a mira original do Dead Harvest (ponto contextual/crosshair), bússola, disposição de anéis, relógio, equipamento e barra de atalhos compacta. Alertas de vida, fome, sede, oxigênio, energia, sangramento e desgaste usam dados reais.
- Painel automotivo original de três mostradores: combustível, velocidade/marcha e RPM, estado de faróis/chassi, avisos mecânicos e indicação da câmera. Retrovisor central com moldura responsiva, somente na primeira pessoa.
- HUD a pé, HUD automotivo e janelas de trabalho alternam visibilidade; no carro somente condições críticas do motorista aparecem. Ajuste de posição dos anéis para toque.
- Inventário, bancada, fornalha, recicladora, menus e sistemas de jogo da 0.10.9 preservados. Nenhum novo asset externo ou mudança de save.

## 0.10.9 — estações por espaços de entrada e saída
- Nova interface industrial com mochila, arraste de pilhas, seleção por clique/toque, espaços de matéria-prima, combustível e produto, progresso ao vivo, retirada explícita e transferência térmica.
- Oficina fixa abre o mesmo sistema universal por clique/F/H. Retirado o molde rápido que entregava barras diretamente; lotes e ferro fundido de saves antigos são preservados e migrados.
- Bancada com espaço de resultado clicável e consulta de receitas recolhível. Tema original Dead Harvest reaproveitado globalmente, ícones específicos recuperados e indicadores de condição de ferramenta/colete no HUD.
- Processamento continua com painel industrial aberto. Receitas universais, limites de estoque, automação e save v12 preservados; a antiga fundição rápida de quatro sucatas por uma madeira deixa de existir.

## 0.10.8 — apresentação industrial no mundo
- Seis máquinas com mecanismos móveis distintos, amostras de materiais de entrada/saída, luz de estado, contagem e progresso do lote. Efeitos de calor, vapor, fragmentos, corte, mistura e prensa.
- Formas térmicas luminosas representam materiais internos; amostras de produtos reutilizam modelos do catálogo. Carga visual limitada a três tipos por bandeja; contagens exatas no indicador.
- Acompanham lotes manuais/automatizados, cancelamento e retorno de regiões, inclusive modo rápido da oficina original. Sem alteração de inventário, receitas ou formato de save.
- Detalhes visíveis até 34 m; malhas de apresentação sem colisão ou pickups, sem recursos externos novos.

## 0.10.7 — desmontagem visual progressiva de objetos
- Seis tipos de objeto com 17 etapas distintas: geladeira (2 portas e gabinete), cadeira (encosto e base), estante (prateleiras e estrutura), caminhão (4 rodas e carroceria), televisão (tela e gabinete) e computador (tampa, placa-mãe e gabinete).
- Malhas originais de portas e rodas se desprendem como visual físico temporário; cadeira e estante usam partição de triângulos do modelo licenciado. Novos modelos low-poly próprios para eletrônicos. Colisor é ajustado ao conjunto restante; o último clique remove o objeto.
- Cada etapa tem rendimento explícito, transação atômica, marcador persistente e reconstrução visual. Saves v12 permanecem compatíveis, inclusive objetos já coletados. A validação rejeita marcadores fora da ordem.
- Materiais finitos por objeto, sem respawn: portas da geladeira e rodas do caminhão geram sucata adicional, cadeira gera duas madeiras ao total; estante mantém duas madeiras. Eletrônicos entram na processadora existente.

## 0.10.6 — reciclagem de equipamentos e objetos do cenário
- Dez receitas adicionais da processadora: cinco peças automotivas, três equipamentos industriais e duas embalagens; total 49 receitas. Sucata segue para a fornalha e moldes para a recicladora.
- Cinco componentes usados podem ser desmontados por slot na bancada, conservando as demais unidades e bloqueando transação quando falta espaço.
- Cadeiras, geladeiras e estantes vazias reais tornam-se recuperáveis; caminhões coletados deixam de permanecer como geometria sem interação. IDs de coleta persistem; recipientes de armazenamento permanecem intactos.
- Recuperação opcional de componentes internos sobreviventes em carcaças após extinção do fogo, com serviço temporizado.
- Corrigido ciclo de criação de recursos por fabricação, retirada e trituração de pneus: agora recupera 1 borracha e 1 sucata de aço, inclusive em lotes ativos ao migrar. Save v12 mantido.

## 0.10.5 — transplante de peças e construção de veículos
- Motor, bateria, radiador, tanque e pneus podem ser retirados como unidades usadas e instalados em encaixes vazios de outro veículo, preservando condição individual. Serviço temporizado e atômico; tanque retirado perde o combustível.
- Montadora fabrica chassi, mochila inicia posicionamento com modelo translúcido, rotação e colisão. Carro construído começa sem componentes e combustível, aceita peças novas/usadas e salva posição, carga e condição.
- Limite inicial de 32 chassis construídos por mundo; save v12 permanece compatível. Carroceria compacta reaproveitada, sem modelo de esqueleto próprio.
- Rodas/suspensão/vidro ausentes exigem instalação, vidro ausente fica invisível e desmontagem não gera motor já retirado. Uma bateria usada no sedã distante é disponibilizada em novos mundos.

## 0.10.4 — inspeção física das peças e sinais de falha
- Mira identifica compartimentos e componentes individuais; capô/tampa traseira abrem pelo mouse, clique inspeciona a peça em vez da lista inteira. Portas preservam entrada por clique e inspeção por H; diagnóstico geral preservado.
- Cabos soltos sem bateria, suportes vazios sem motor, desgaste visual interno, fumaça e óleo de motor crítico em funcionamento, vazamentos de radiador e tanque, pneus visualmente murchos e trincas projetadas no vidro real.
- Tampa de abastecimento e tanque visual; rodas/suspensão acessíveis pelo pneu. Peças ausentes exigem substituição, nunca reparo gratuito com materiais.
- Visual derivado de condições existentes e restaurado após manutenção, sem alteração de save.

## 0.10.3 — manutenção executada visualmente
- Serviço no mundo com câmera de trabalho temporária, pose articulada do personagem e chave mecânica 3D; aplicador para revestimento. Capô aberto nos serviços internos.
- Progresso de 2,4–3,2 segundos, com encaixe visual ao finalizar; saída da câmera e retorno à aba de manutenção. O relógio e as ameaças continuam ativos.
- A transação e os materiais só mudam ao concluir; cancelar, sofrer dano ou suspender antes do término preserva peças e estado do carro.
- A apresentação usa o personagem e os modelos existentes; não teletransporta o jogador. Sem captura de movimento de mecânico e sem ajuste exato de contato ferramenta/parafuso.

## 0.10.2 — personalização e oficina visual
- Sete opções de revestimento (original e seis cores), amostras na interface, custo de duas chapas plásticas e um tecido, requisito de chassi a 60%. Save v12 compatível.
- Recolorimento da textura de carroceria e peças móveis, preservando regiões de acabamento, vidros e faróis. Textura original imutável e restauração disponível; amassados e carbonização continuam funcionando.
- Compartimento do motor com motor, bateria, radiador e melhoria de admissão/controlador econômico; amortecedores e molas e pinças de freio associados às rodas.
- Animação física curta de encaixe das peças e botão para rever serviço no mundo sem custo. Capô se abre para serviço interno e fecha ao entrar no veículo.
- Modelos automotivos anteriores mantidos. Revestimento é uma abstração de adesivagem com plástico recuperado, não pintura química.

## 0.10.1 — oficina de recuperação e melhorias
- Diagnóstico de partida e manutenção por categorias, barras de condição, custos e requisitos de instalação explícitos.
- Quatro melhorias com materiais industriais: motor reforçado, suspensão para terreno irregular, kit de frenagem e regulagem econômica. Afetam a condução, não acumulam níveis e perdem eficácia quando componentes se desgastam.
- Motor/bateria/radiador abrem o capô ao receber serviço; reparo e instalação têm retorno sonoro. Roda fisicamente ausente impede tração.
- Melhorias persistentes no save v12; saves anteriores recebem conjunto vazio.

## 0.10.0 — ciclo de incêndio automotivo
- Explosão de chassi destruído consome combustível, gera flash, chamas contínuas, fumaça e dano de proximidade ao jogador (sem sangramento por corte).
- Incêndio dura 15–40 segundos de jogo, continua em setores descarregados e salva o tempo restante. Porta-malas, manutenção, desmonte e descanso próximo bloqueados até apagar.
- Extintor recuperável na oficina, uso pelo H, consumo atômico e retorno de sucata de aço do cilindro.
- Carcaça carbonizada permanece reciclável após o fogo. Não há propagação de incêndio a outras entidades.

## 0.9.9 — desmonte gradual de doadores e carcaças
- Carros abandonados da origem e dos postos têm nove etapas físicas: quatro rodas, luzes, portas, capô, tampa traseira e estrutura final. A próxima peça aparece no HUD; materiais entram na mochila por interação atômica.
- Estoque original de ferro preservado (6 na origem, 4–7 nos postos); rodas e eletrônicos adicionais recuperáveis. O modelo parcial é reconstruído pelo save.
- Carcaça destruída tem painel exclusivo de desmontagem. Todos os componentes restantes devem ser retirados antes da estrutura; peças quebradas por colisão não rendem novamente.
- Flash, partículas e fumaça ao zerar o chassi por impacto. Explosão visual sem dano radial ou propagação.

## 0.9.8 — desmontagem física e carcaças
- Dobradiças de portas, capô e tampa traseira animadas; capô/tampa removíveis e reinstaláveis.
- Desmonte manual deposita material persistente no chão e desprende visual físico; falha de colocação preserva a peça. Impactos podem soltar componentes danificados.
- Amassados por quatro direções persistem; chassi crítico zerado escurece e inutiliza a carcaça, que permanece reciclável.
- Carros doadores somem imediatamente após coleta, inclusive colisão. Save v12 compatível com campos opcionais.

## 0.9.7 — veículos modulares
- Três modelos originais CC0 de Kayque Rotondo: Brigadeiro, Rapadura e Cuscuz. Rodas, portas, capô, tampa traseira, faróis e interior separados.
- Retirada de rodas, portas e luzes via manutenção; modelo acompanha remoção/substituição. Corrigida recriação visual e colisão dos carros doadores desmontados ao recarregar.
- Saves v12 e IDs da frota preservados; ainda não há explosão de carros nem remoção individual de capô e tampa.

## 0.9.6 — fabricação livre e reciclagem
- Fabricação manual 2×2 na mochila e bancada 3×3 com espaços de ingredientes, arraste de pilhas e colocação de uma unidade por clique. Resultado reconhecido por combinação exata, sem escolher a receita antes.
- Prévia e remoção de ingredientes não movimentam estoque; fabricação única e atômica, recusada se houver falta de insumos ou espaço. Guia de receitas continua consultável.
- Fornalha original aceita quantidade escolhida de 1–4 sucatas com 1 madeira; recicladora original molda quantidades de barras escolhidas, sem descarregar metal fundido na mochila.
- Manutenção, indústria universal e save v12 preservados.

## 0.9.5 — recuperação da base Dead Harvest
- Reaproveitamento efetivo de todos os 12 modelos animados Quaternius do pacote autoral anterior; 11 GLBs adicionais com seis clips, sem substitutos. Distribuição determinística de espécies em mais setores, mantendo os seis territórios de cervo originais.
- Política de fuga e defesa/predadores derivada de wildlife_policy.gd; ataques por contato confirmado, carcaças e persistência regional preservados. Ainda uma criatura por setor; reprodução, infecção, domesticação, leite e rebanhos pendentes.
- Shader original da água com fluxo, espuma, chuva e vento, globalizado para a grade regional, qualidade por perfil. Chuva com raycasts de abrigo já reaproveitada.
- HUD recupera bússola graduada e círculos de necessidades; espelho traseiro central de baixa resolução apenas em primeira pessoa ao dirigir. Painel analógico Afterfall mantido.
- Cálculo legado de contato em quatro rodas: inclinação visual e redução progressiva de tração em subida/água. Colisor e direção arcade preservados.
- Save v12 mantido. Modelos e APIs verificados headless; visual, FPS e instalação em hardware pendentes.

## 0.9.4 — revisão de jogabilidade
- Mouse: clique esquerdo contextual para coleta, ferramentas, combate, entrada no veículo e colocação de peças; clique direito interage/sai do carro. F e G continuam como atalhos.
- Seleção de carro baixo próximo com cone frontal e raycast livre de obstáculos, sem permitir entrada através de paredes.
- Bancada: seleção do resultado, colocação/retirada manual de unidades de cada ingrediente; consumo atômico somente após confirmar.
- Construção: abas por categoria e grade, modo persistente com troca pela roda do mouse, confirmação com clique. Decorações livres ainda pendentes.
- Superfície de água com transparência dependente da profundidade e ondulações visuais; física e relevo preservados.
- Save v12 mantido. Revisão visual em hardware, personagens, densidade, IA e relevo ainda pendentes.

## 0.9.3 — 16/12/2026
- Rampa física de acesso à oficina inicial elimina o degrau que impedia entrada por caminhada normal; colisor e cobertura mantidos.
- Corte de árvore bem-sucedido reproduz a animação de ataque com ferramenta.
- Jornada nova desde o menu ampliada: recuperar sucata, caminhar até a oficina, fundir pelo tempo normal, moldar, fabricar/equipar machado e enxada, cortar árvores, construir fundação e plantar macieira; crescimento e persistência conferidos. Save v12 mantido.
- CI da 0.9.2 confirmou Windows x86_64 e APK de teste ARMv7/ARM64 assinado, além do PCK: execução 49939348034.

## 0.9.2 — 16/12/2026
- Otimização da grade de altura por linha e interior de setor; avaliador canônico preservado nas bordas e nos testes de equivalência.
- Máscaras de estradas comuns reaproveitadas; acessos locais independentes. Escolha de locais reutilizada quando revisitando um setor.
- Malha de água compacta: elimina vértices secos sem alterar triângulos usados, UVs ou a superfície física. Setores secos não geram superfície de água.
- Salvamento e pausa ao suspender o aplicativo, mantendo painéis já abertos; liberação explícita das vozes de áudio ao trocar de mundo.
- Jornada automatizada nova a partir do menu, sem alterar posição, estoques, necessidades ou relógio por fixture: coleta real, dois dias por descanso, escassez, persistência e recarga.
- Importação ETC2/ASTC exigida pelo Godot na exportação Android habilitada; ícone provisório original de aplicativo integrado. Save continua v12.

## 0.9.1 — 16/12/2026
- Cinco perfis gráficos persistentes, ajuste personalizado e sensibilidade, menu principal e pausa; redução de vegetação somente decorativa.
- Controle nativo de múltiplos dedos, ações independentes, ataque explícito, atalhos da mochila, arraste de câmera e limpeza de ações em pausa/perda de foco.
- Cache limitado a 12 conjuntos de terreno/colisão/máscara/água, com telemetria de hits e tempos frios/quentes; a simulação regional permanece independente.
- Testes de criação por menu, configurações, toque, cache e integração. Save continua v12.
- Pipeline de exportação Windows x86_64 e APK ARMv7/ARM64 de teste, verificação de formato/assinatura e checksums após regressão.

## 0.9.0 — 16/12/2026
- Sucessão florestal: dispersão diária determinística por árvores adultas, quatro estágios de crescimento, limite por setor, bloqueio de ocupação e pressão de desmatamento.
- Tocos e manchas de solo exposto persistentes dos cortes, recuperação da fertilidade e remoção visual das cicatrizes pelo relógio.
- Save v12, incluindo maturação e coordenadas das árvores novas; migração v11 e anteriores.
- Cenário acelerado de cinco dias integrando necessidades, pesca, cozinha, repouso, estoques, construção, cultivo, redes e veículos persistentes.
- Instrumentação do streaming e otimização de malha de terreno/água mantendo a geometria e emendas.

## 0.8.0 — 16/12/2026
- Dois sedãs e uma caminhonete recuperáveis com 14 componentes, partida, combustível finito, colisões, marcha automática, ré, desgaste, faróis e desmontagem irreversível.
- Porta-malas por slots, transferência preservando durabilidade, caixa de carga, cama e bancada móveis; quatro receitas automotivas e seis itens novos.
- HUD analógico sem indicador genérico de carga, duas câmeras, áudio de motor/rodagem/partida.
- Save v11 com frota global, posição, estado mecânico, módulo, slots e motorista; migração de v1–v10.

## 0.7.0 — 16/12/2026
- 12 novos dispositivos construíveis: esteira, duto térmico, cabo, solar, eólica, gerador de biomassa, bateria, coletor de chuva, bomba, reservatório, tubulação e irrigador.
- Logística automática por dados com filtros, transporte entre baús e máquinas, estoques cheios sem perda; produção contínua ou número de lotes com energia.
- Redes elétricas conectáveis/desligáveis, geração dependente de clima/combustível, carga e distribuição, conexões esquemáticas no mundo.
- Coleta/distribuição de água bruta, conservação de garrafas, irrigação de plantios secos.
- Save v10 com configuração, combustível, carga, água, repetição e relógio por setor, migração de v1–v9.

## 0.6.0 — 16/12/2026
- Seis máquinas construíveis, 34 receitas industriais, novos objetos recuperáveis e componentes com modelos 3D originais low-poly.
- Fundição direta de sucata metálica, plástico e vidro; molde separado e transferência de material térmico apenas entre estações próximas.
- Entradas/saídas individuais, seleção, duração, cancelamento seguro, retirada e transferência; lotes persistentes e proteção de máquinas ocupadas.
- Save v9, migração v1–v8; oficina rápida de ferro mantida, painel avançado por H; base para automação.

## 0.5.0 — 16/12/2026
- Enxada e vara fabricáveis/reparáveis, 14 novos itens, sementes nas propriedades rurais, composto e recuperação de sementes de maçã.
- Solo cultivável, alface/cenoura/tomate em quatro estágios, macieira perene, irrigação com retorno de garrafa, adubação, colheita atômica; umidade, temperatura, luminosidade e fertilidade alteram crescimento.
- Pesca de margem com mira, boia, 8 s de espera, retirada e desgaste de vara; estoque finito por trecho, recuperação pelo relógio.
- Cervo animado: pastagem, caminhada, fuga, caça, carcaça persistente; carne recuperável e retorno após dias. Cozinha de campo processa água, pescado e carne sem perder saídas.
- Regeneração de árvores cortadas, pressão local por desmatamento reduzindo fertilidade inicial e adiando retorno. Save v8 regional para cultivo, recuperação florestal, pesca e caça.

## 0.4.0 — 16/12/2026
- Construção de 11 peças, prévia rotativa por mira, grade compartilhada, validação de suporte, terreno seco, inclinação, colisão e custo.
- Portas e portões articulados, paredes com janelas, rampas de acesso; telhados bloqueiam chuva e protegem o jogador.
- Baú de 24 slots, cama de descanso e bancada de fabricação colocáveis; manutenção, dano, desmontagem com recuperação parcial e reposicionamento de móveis vazios.
- Save v7 com peças, altura, rotação, integridade, passagem e armazenamento por setor; migração dos formatos anteriores.

## 0.3.0 — 16/12/2026
- Clima determinístico: sol, nuvens, chuva, neblina, vento, umidade, temperatura, dias e quatro estações de cinco dias.
- Chuva local limitada por colisões de telhado; exposição, secagem, temperatura corporal, oxigênio e sono integrados ao jogo.
- Mergulho com Ctrl (Espaço para subir), agachamento com cápsula/câmera ajustados, fadiga moderada afeta velocidade.
- Descanso avança duas horas, necessidades e processos; ameaças próximas impedem descanso.
- Campo visual e percepção sonora dos infectados, investigação, redução por neblina/agachamento, evasão local de obstáculos e retorno ao ponto inicial.
- 11 sons reaproveitados e comprimidos em OGG; ambiente, passos, ações/combate e dois controles independentes de volume.
- Ciclo de garrafas reutilizáveis: água bruta coletada por mira na superfície; cozinha de campo trata com combustível, produto aguardando retirada sem duplicação/perda em bag cheia.
- Save v6 preserva condições fisiológicas e tratamento pendente/pronto, migração v1–v5, relógio reproduz clima. Versão do menu sincronizada com configuração.

## 0.2.1 — 16/12/2026
- Bancada de fabricação por lista de receitas, reparo e desmontagem com movimentações atômicas.
- Tecido finito recuperado em abrigos rurais e postos médicos; curativo e colete improvisado fabricáveis.
- Durabilidade por objeto (machado e colete), desgaste por corte/combate, quebra sem descarte automático, condição preservada em slots, recipientes e drops.
- Colete equipável no torso, redução de 25% do dano de contato antes da aplicação de sangramento.
- Primeiros infectados regionais animados, alcance, visibilidade, perseguição com desistência, combate corpo a corpo e persistência de inimigos feridos/derrotados.
- Save v5 com migração de v1–v4; layout e equipamento preservados.

## 0.2.0 — 16/12/2026
- Inventário por espaços reais, pilhas divisíveis, fusão, troca interna, organização e transferência por destino entre mochila/recipientes.
- Interface de grades e ícones do legado, arraste e seleção por toque, inspeção, ação e quantidade.
- Mochila de expedição recuperável/equipável (12 → 20 espaços), proteção contra perda de capacidade/estoque.
- Equipamento de mão; machado visível apenas quando equipado, acessórios indevidos ocultados; mochila ancorada ao torso.
- Quatro atalhos configuráveis para consumo, tratamento e ferramenta.
- Save v4 com slots e equipamento, migração dos formatos anteriores; catálogo gerado automaticamente.

## 0.1.1 — 16/12/2026
- Cinco novos destinos: depósito, oficina mecânica, propriedade rural, posto médico e mercearia.
- Lotes escolhidos em terreno seco, fundações, rampas e acessos; sítios originais preservados.
- Seis modelos 3D CC0 do legado selecionados e integrados.
- Recipientes com estoques finitos, 24 espaços, transferências bilaterais por quantidade ou pilha.
- Soltura e recuperação de pilhas na superfície seca, sem duplicação; persistência regional.
- Dois medicamentos consumíveis, redução de sangramento e recuperação de vida.
- Mapa de exploração (M/toque) com setores visitados.
- Save v3, migração de v1/v2.

## 0.1.0 — 16/12/2026
- Mundo finito dividido em 81 regiões; streaming por proximidade e descarregamento.
- Continuidade de terreno e normais, expansão do rio, estradas conectadas e pontes.
- Casas isoladas e postos de recuperação com itens finitos, portas e camas.
- Identidade de alvo regional; persistência JSON v2 e migração de saves v1.
- Compartilhamento de malhas de vegetação e uma única iluminação.
- HUD informa o setor atual; preservação do ciclo de reciclagem original.

## 0.0.5 — 16/12/2026
- Inicialização nova e offline; preservação integral de AGENTS.md.
- Região com terreno e vegetação procedural, estrada, casa acessível, oficina e carro abandonado.
- Personagem 3D animado, movimentação, duas câmeras, natação de superfície.
- Necessidades, inventário, coleta, consumo e descanso.
- Sucata finita → fundição → molde → barra → machado → madeira.
- Persistência versionada e recuperação por backup; menu e HUD PT-BR.
- Scripts Windows, export presets, testes e configuração CI.
- Nenhum sistema de mineração/multiplayer do projeto anterior incorporado.
