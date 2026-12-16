# Construção modular — 0.7.0

O ciclo conecta madeira cortada com machado e barras moldadas de sucata a uma base ocupável. Não há mineração nem criação gratuita de material.

1. Abra o catálogo com B, selecione a peça, mire em terreno/piso e ajuste a rotação em passos de 90 graus com R.
2. A prévia informa por cor e mensagem se o encaixe pode ser usado. F confirma; Esc cancela. Uma transação só consome materiais após reavaliar os requisitos.
3. Cada piso tem 4 × 4 m. Paredes, portas, janelas, cercas e portões compartilham bordas; não há duplicação de uma borda entre pisos vizinhos. O módulo de telhado tem dois apoios estruturais ou mais. Rampas exigem chão seco na saída.
4. F abre/fecha portas e portões, utiliza baú, cama e bancada. As folhas verificam obstáculos no arco de abertura e têm colisão real. H abre manutenção: reparo de até 40 HP por madeira; desmontagem recupera metade arredondada para baixo; móveis vazios podem ser reposicionados.
5. Cada setor guarda até 160 peças e 24 baús próprios (respeitando também o limite de 32 recipientes). Fundações devem estar em terreno seco e aproximadamente plano, não sobre obstáculos sólidos. O mesmo encaixe guarda um móvel por piso. Não é possível desmontar sustentação se houver peças dependentes, ou desmontar baú ou máquina com conteúdo. Até 24 máquinas construídas por setor compartilham os encaixes de mobiliário. Lotes ativos impedem desmontagem e reposicionamento; F abre o painel, H a manutenção.

| Peça | Materiais | Integridade |
|---|---|---:|
| Fundação/piso | 6 madeira | 120 |
| Parede | 5 madeira | 150 |
| Parede com porta | 7 madeira, 1 barra de ferro | 135 |
| Parede com janela | 6 madeira | 125 |
| Telhado plano | 6 madeira | 120 |
| Rampa | 3 madeira | 90 |
| Cerca | 3 madeira | 80 |
| Portão | 5 madeira, 1 barra de ferro | 110 |
| Baú (24 slots) | 5 madeira | 100 |
| Cama | 4 madeira, 2 tecido | 80 |
| Bancada | 6 madeira, 2 barras de ferro | 110 |
| Fornalha universal | 3 madeira, 3 barras de ferro | 160 |
| Recicladora universal | 4 madeira, 4 barras de ferro | 160 |
| Processadora | 3 madeira, 4 barras de ferro | 150 |
| Serraria | 4 madeira, 3 barras de ferro | 140 |
| Misturadora | 3 madeira, 3 barras de ferro | 150 |
| Montadora | 4 madeira, 3 barras de ferro, 2 engrenagens, 1 componente eletrônico | 160 |

### Infraestrutura adicional (0.7)

| Peça | Materiais | Integridade |
|---|---|---:|
| Esteira | 2 tábuas, 1 borracha, 1 engrenagem | 120 |
| Duto térmico | 2 tubos de ferro, 1 barra de aço | 150 |
| Cabo | 2 fios de cobre, 1 chapa plástica | 70 |
| Solar | 2 painéis de vidro, 1 chapa de alumínio, 1 componente eletrônico, 1 fio de cobre | 100 |
| Eólica | 2 chapas de alumínio, 1 componente mecânico, 2 fios de cobre | 130 |
| Gerador | 2 barras de aço, 1 componente mecânico, 2 fios de cobre | 150 |
| Bateria | 1 recipiente plástico, 1 barra de cobre, 1 componente eletrônico | 110 |
| Coletor de chuva | 2 chapas plásticas, 2 madeira | 90 |
| Bomba de água | 1 tubo de ferro, 1 engrenagem, 1 fio de cobre | 120 |
| Reservatório | 2 recipientes plásticos, 1 barra de ferro | 120 |
| Tubulação de água | 1 tubo de ferro, 1 borracha | 100 |
| Irrigador | 1 tubo de ferro, 1 chapa plástica | 80 |

Até 48 dispositivos de rede por setor. F abre configuração; H gerencia; estoque/carga protegem retirada, rotas são desconectadas ao mover/remover endpoints. [AUTOMATION.md](AUTOMATION.md) detalha a operação.

Valores técnicos iniciais, revisáveis por teste de jogabilidade. A arquitetura usa regras e registros independentes em `systems/construction/build_layout.gd`, validação física em `build_placement.gd` e geometria com colisão em `build_piece.gd`. O save v10 preserva encaixes, saúde, posição, ângulo, passagem e conteúdo dos baús. Telhados têm as mesmas colisões que o clima consulta; não é necessário declarar artificialmente que o abrigo está fechado.

Limitações: um pavimento, telhado plano, sem construção que cruza fronteiras de setores, sem ataque de infectados às estruturas e sem estabilidade simulada por física. As peças protegidas por suporte ou conteúdo não são destruídas automaticamente.
