# Indústria universal — revisão 0.10.9

A economia continua baseada exclusivamente em recuperação: nenhum metal sai do solo. Sucata e objetos abandonados são recursos finitos. Carros, depósitos, oficinas mecânicas, propriedades rurais, clínicas e mercearias oferecem itens recuperáveis distintos.

## Fluxo jogável

- Oficina original: clique ou H abrem a mesma estação universal. O processo rápido antigo não tem mais interface própria. Saves antigos com lote carregado continuam fundindo; o estoque térmico legado é movido para a saída da fornalha conforme a capacidade disponível, respeitando a reserva de lote ativo.
- Construa fundações e as seis estações no catálogo **B**, respeitando custos e encaixes. Clique ou F abre o painel industrial das máquinas novas; **H** gerencia manutenção e reposicionamento.
- Selecione a receita; arraste a pilha da mochila para o espaço correspondente, ou selecione o slot e clique para depositar uma unidade. A fornalha distingue matéria-prima e combustível (madeira); não aceita uma entrada na outra. O primeiro lote começa quando os dois requisitos estão completos após depósito pela interface. Lotes seguintes podem ser iniciados pelo botão; repetição automatizada mantém suas regras elétricas. A capacidade de entrada de 40 unidades é compartilhada.
- O tempo de jogo continua enquanto a janela industrial estiver aberta (o jogador não se move; necessidades e ameaças continuam). Na pausa real e demais interfaces, as regras de pausa permanecem. A saída só é movimentada ao clicar para retirar ou enviar à estação compatível/automação. Clique retira a pilha; botão direito retira uma unidade sólida. O resultado da bancada manual aparece no espaço de saída antes do clique que confirma consumo e recolhimento.
- Ferro, aço, alumínio, cobre, plástico aquecido e vidro fundido **não entram na mochila**. Somente a fornalha os produz; transfira diretamente para a recicladora, que somente molda. Os dutos térmicos construíveis da 0.7 também transportam essas unidades automaticamente.
- Cada máquina possui 40 unidades de entrada e 40 de saída. A saída é reservada no início do lote. Cancelamento retorna a matéria-prima se couber; estoque cheio não destrói produtos nem consome insumos. Máquina com conteúdo ou lote ativo não pode ser removida ou reposicionada.
- Cada setor permite até 24 máquinas construídas; a origem também tem a fornalha e recicladora fixas. Saves registram seleção, entradas, saídas, lote e prazo individuais. Ao recarregar uma região, os lotes amadurecidos pelo relógio virtual são finalizados; não há progresso com o jogo fechado.

## Estações
| Estação | Receitas | Função |
|---|---:|---|
| Fornalha | 6 | Fundir ferro, aço, alumínio, cobre, vidro e aquecer plástico; consome madeira. |
| Recicladora | 14 | Moldar barras, chapas, tubos, parafusos, engrenagens, fios, recipientes, painéis e garrafas. |
| Processadora | 15 | Separar objetos danificados, peças novas, motores, circuitos, kits e embalagens; fornece sucata e componentes. |
| Serraria | 2 | Tábuas, vigas e serragem de madeira. |
| Misturadora | 3 | Composto, ração vegetal, concreto reciclado; devolve a garrafa. |
| Montadora | 9 | Motor industrial, circuito, machado, kit de peças e cinco componentes automotivos. |

**49 receitas industriais** em `systems/industry/recipes.gd`, com duração de 4–24 segundos. Vários componentes já são recursos de construção e produção; outros serão utilizados no marco de automação e veículos. Custos, capacidades, duração e alcance são parâmetros técnicos provisórios.

A partir de 0.7, existem energia, esteiras, tubos térmicos e repetição opcional por lote. Veja [AUTOMATION.md](AUTOMATION.md). Pendente: braços, sensores, tanques térmicos, calor e perdas térmicas, modelagem/validação estética mais detalhada e automação opcional. Processamento manual continua possível.

## Peças automotivas (0.8.0)
Cinco receitas da montadora para veículos: motor automotivo, bateria, tanque e pneu (12 s), além do chassi (24 s); consulte RECIPES.md e VEHICLES.md. O combustível automotivo é recuperado, não fabricado.

## Reciclagem de objetos e equipamentos (0.10.6)

Geladeiras sem armazenamento nas casas, cadeiras, estantes vazias nos depósitos e caminhões abandonados nas oficinas são objetos sólidos recuperáveis. A mira mostra o resultado, a coleta é atômica e remove geometria/colisão; o ID em `collected` evita reaparecimento. Geladeira de mercearia e demais recipientes de armazenamento continuam disponíveis para evitar destruição de conteúdo. Na 0.10.6 a desmontagem era instantânea; substituída pelo fluxo progressivo abaixo na 0.10.7.

| Entrada na processadora | Saída | Tempo |
|---|---|---:|
| Motor automotivo | 2 sucatas de aço + 1 cobre + 1 componente mecânico | 10 s |
| Bateria automotiva | 1 sucata de cobre + 1 plástico + 1 componente eletrônico | 8 s |
| Tanque automotivo vazio | 2 sucatas de ferro + 1 plástico | 7 s |
| Pneu utilizável ou danificado | 1 borracha + 1 sucata de aço | 6 s |
| Chassi não instalado | 3 sucatas de aço + 5 de ferro | 12 s |
| Motor industrial | 2 sucatas de aço + 1 cobre + 1 componente mecânico | 9 s |
| Circuito | 1 componente eletrônico + 1 plástico | 6 s |
| Kit de peças | 1 sucata de ferro + 1 componente mecânico | 6 s |
| 2 garrafas vazias | 1 vidro quebrado | 5 s |
| Galão vazio | 1 plástico | 5 s |

Na bancada, as unidades usadas com desgaste não entram nos buffers agregados da indústria. Selecione diretamente o slot pelo percentual de condição e confirme a desmontagem: motor, bateria, tanque e pneu retornam os mesmos materiais acima; radiador retorna 1 sucata de ferro. Unidades quebradas também são recicláveis. Não se perde nem se altera outra unidade; se os produtos não couberem, a ação é recusada. As quantidades são parâmetros de jogo, não um procedimento físico/químico real.

Como correção de economia, a receita de pneu danificado retorna 1 borracha e 1 aço, não 3/2. O ciclo fabricar → instalar → retirar → triturar consome mais borracha do que retorna; o aço exige nova fundição/moldagem. As receitas novas reutilizam as máquinas existentes, buffers e rede; não é necessária uma máquina exclusiva por peça. Saves v12 anteriores mantêm os materiais já produzidos; lotes ainda ativos usam a receita corrigida ao terminar.

## Desmontagem visual progressiva (0.10.7)

| Objeto | Etapas | Total recuperável |
|---|---|---|
| Geladeira doméstica | Porta congelador, porta principal, gabinete e mecanismo | 2 sucatas de ferro + 1 eletrodoméstico |
| Cadeira | Encosto, assento e pés | 2 madeiras |
| Estante vazia | Prateleiras, estrutura lateral | 2 madeiras |
| Caminhão | Quatro rodas separadas, carroceria/chassi | 4 pneus danificados + ferro já definido por semente (10–14) |
| Televisão | Tela, eletrônica/gabinete | 1 vidro quebrado + 1 eletrônico |
| Computador | Tampa, placa-mãe, gabinete | 2 sucatas de aço + 1 eletrônico |

Mire e clique no objeto do mundo: o HUD indica a próxima etapa e rendimento. O objeto só avança quando o inventário recebe os recursos. Malhas removidas se desprendem como efeito físico temporário (não são um segundo item coletável). A colisão simplificada acompanha o conjunto restante; a última etapa retira o objeto. A cadeira e a estante usam divisão geométrica por altura, não reconstrução de juntas de marcenaria. A peça solta dura 3 s; o progresso é persistente, o efeito transitório não. As máquinas e receitas existentes não foram alteradas. Volumes são balanceamento técnico inicial.


## Apresentação das máquinas (0.10.8)

| Máquina | Representação durante o lote |
|---|---|
| Fornalha | Abertura incandescente e vapor estilizado |
| Recicladora | Pistão do molde e material aquecido |
| Processadora | Rolos em sentidos opostos e fragmentos |
| Serraria | Disco com dentes em rotação e madeira avançando |
| Misturadora | Pás giratórias e partículas |
| Montadora | Prensa alternada e faíscas estilizadas |

A luz indica parada (verde escuro), material em espera (azul), processamento (âmbar) ou produto pronto (verde claro). O lote em andamento tem prioridade sobre a saída acumulada. O indicador mostra totais exatos dos buffers e o progresso real; a bandeja mostra até três tipos representativos, não todos os itens ou quantidades físicas. Produtos térmicos são pequenas formas luminosas de cor distinta. Apenas as interfaces existentes movimentam inventários; as malhas são cosméticas e não têm colisão.

Os efeitos usam o tempo da simulação e os dados de produção já existentes, inclusive lote cancelado/retomado, automático ou restaurado. Em 0.10.8 havia representação do modo rápido; em 0.10.9 ele foi retirado da interface e seu estoque migra para a fornalha universal. Não se persiste animação; ela é reconstruída do estado do lote. Detalhes são atualizados até 34 m do jogador. Nenhuma receita, custo, licença ou formato de save foi alterado. Áudio e avaliação visual em hardware ainda pendentes.
