# Indústria universal — revisão 0.9.6

A economia continua baseada exclusivamente em recuperação: nenhum metal sai do solo. Sucata e objetos abandonados são recursos finitos. Carros, depósitos, oficinas mecânicas, propriedades rurais, clínicas e mercearias oferecem itens recuperáveis distintos.

## Fluxo jogável

- Oficina original: **F** ou clique direito abre o painel do processo rápido de ferro: escolha 1–4 sucatas + 1 madeira, aguarde 8 s de jogo e escolha quantas barras moldar na recicladora. O estoque antigo permanece. **H** abre o painel universal independente da mesma estação física. Os dois estoques não se misturam, para preservar a continuidade de saves e o início do jogo.
- Construa fundações e as seis estações no catálogo **B**, respeitando custos e encaixes. **F** abre o painel industrial das máquinas novas; **H** gerencia manutenção e reposicionamento.
- Selecione receita, deposite matéria-prima da mochila, inicie um lote e feche o painel. Tempo de jogo, inclusive descanso, avança a produção; o menu aberto pausa. Reabra para retirar saídas ou enviá-las a outra máquina compatível no mesmo setor, a até 12 m.
- Ferro, aço, alumínio, cobre, plástico aquecido e vidro fundido **não entram na mochila**. Somente a fornalha os produz; transfira diretamente para a recicladora, que somente molda. Os dutos térmicos construíveis da 0.7 também transportam essas unidades automaticamente.
- Cada máquina possui 40 unidades de entrada e 40 de saída. A saída é reservada no início do lote. Cancelamento retorna a matéria-prima se couber; estoque cheio não destrói produtos nem consome insumos. Máquina com conteúdo ou lote ativo não pode ser removida ou reposicionada.
- Cada setor permite até 24 máquinas construídas; a origem também tem a fornalha e recicladora fixas. Saves registram seleção, entradas, saídas, lote e prazo individuais. Ao recarregar uma região, os lotes amadurecidos pelo relógio virtual são finalizados; não há progresso com o jogo fechado.

## Estações
| Estação | Receitas | Função |
|---|---:|---|
| Fornalha | 6 | Fundir ferro, aço, alumínio, cobre, vidro e aquecer plástico; consome madeira. |
| Recicladora | 14 | Moldar barras, chapas, tubos, parafusos, engrenagens, fios, recipientes, painéis e garrafas. |
| Processadora | 5 | Separar eletrodomésticos, eletrônicos, pneus, motores, entulho; fornece sucata e componentes. |
| Serraria | 2 | Tábuas, vigas e serragem de madeira. |
| Misturadora | 3 | Composto, ração vegetal, concreto reciclado; devolve a garrafa. |
| Montadora | 4 | Motor industrial, circuito, machado e kit de peças. |

**39 receitas industriais** em `systems/industry/recipes.gd`, com duração de 4–24 segundos. Vários componentes já são recursos de construção e produção; outros serão utilizados no marco de automação e veículos. Custos, capacidades, duração e alcance são parâmetros técnicos provisórios.

A partir de 0.7, existem energia, esteiras, tubos térmicos e repetição opcional por lote. Veja [AUTOMATION.md](AUTOMATION.md). Pendente: braços, sensores, tanques térmicos, calor e perdas térmicas, modelagem/validação estética mais detalhada e automação opcional. Processamento manual continua possível.

## Peças automotivas (0.8.0)
Cinco receitas da montadora para veículos: motor automotivo, bateria, tanque e pneu (12 s), além do chassi (24 s); consulte RECIPES.md e VEHICLES.md. O combustível automotivo é recuperado, não fabricado.
