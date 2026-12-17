# Receitas atuais — 0.9.6

| Estação | Entrada | Tempo | Saída |
|---|---|---|---|
| Fornalha | 1–4 sucata de ferro, 1 madeira | 8 segundos | 1–4 ferro fundido |
| Recicladora | 1–12 ferro fundido (por escolha e estoque) | Imediato | 1–12 barras de ferro |
| Bancada | 2 barras, 1 madeira | Imediato | 1 machado |
| Mochila 2×2 ou bancada 3×3 | 2 tecidos recuperados | Imediato | 1 curativo |
| Bancada | 4 tecidos, 2 barras | Imediato | 1 colete improvisado |
| Reparo | Machado + 1 barra, 1 madeira | Imediato | Até +40 condição |
| Reparo | Colete + 2 tecidos, 1 barra | Imediato | Até +40 condição |
| Desmontagem | 1 machado | Imediato | 1 sucata de ferro |
| Desmontagem | 1 colete | Imediato | 1 sucata de ferro, 1 tecido |
| Superfície de água | 1 garrafa vazia | Interação | 1 água bruta |
| Cozinha de campo | 1–2 águas brutas, 1 madeira | 12 segundos | 1–2 águas potáveis, prontas para retirar |
| Consumir água | 1 água potável, espaço para recipiente | Imediato | +35 hidratação, 1 garrafa vazia |
| Árvore | Machado equipado e utilizável | Interação | 4 madeiras, árvore removida; −8 condição |

Na grade 2×2 também são permitidos composto e semente de maçã; todas as sete receitas manuais podem ser feitas na grade 3×3. O reconhecimento é pelo total exato de cada ingrediente, não por desenho espacial. Arrastar ou clicar adiciona uma unidade; clicar com o botão direito limpa o espaço. A grade é um rascunho, sem estoque próprio. Somente confirmar executa a transação.

As receitas/serviços da bancada são definidos em `systems/crafting/workbench.gd`. Tecido finito em despensas e postos médicos; estoques alterados no save não são reabastecidos. Equipamento quebrado pode ser reparado; desmontagem é irreversível e recupera menos material do que a fabricação. Parâmetros iniciais de balanceamento, não definitivos.

Não gerar metal de terra, árvores ou eventos repetidos. Estoque cheio rejeita sem perda. Aço, cobre, alumínio, vidro e plástico têm processamento no painel universal. As 49 receitas industriais e seus limites estão em [INDUSTRY.md](INDUSTRY.md); as duas primeiras linhas desta tabela mantêm o modo rápido da oficina original.

O tratamento de água é uma abstração de jogo. A água bruta não é consumível. A cozinha usa recipientes existentes e guarda até 6 produtos/em processamento. A água não cria recipientes nem metais.

As 29 peças e seus custos de construção, reparo e desmontagem estão em [CONSTRUCTION.md](CONSTRUCTION.md).

## Cultivo, pesca e caça
- Enxada: 1 madeira + 1 barra. Vara: 2 madeira + 1 tecido. Ambos reparáveis na bancada.
- 2 alfaces → 1 composto orgânico. 1 maçã → 1 semente de macieira.
- Na cozinha: 1 peixe cru ou 1 carne crua + 1 madeira, 12 s → 1 preparado. Saída aguardando coleta sem perda.

## Veículos (montadora, 12 s cada, exceto chassi)
- Chassi automotivo: 8 barras de aço + 4 chapas de ferro + 4 parafusos + 2 componentes mecânicos, 24 s na montadora. Posicionar pela mochila e instalar componentes.
- Motor automotivo: 1 motor industrial + 2 barras de aço + 2 componentes mecânicos.
- Bateria automotiva: 2 barras de cobre + 1 recipiente plástico + 2 componentes eletrônicos.
- Tanque automotivo: 2 chapas de ferro + 1 recipiente plástico.
- Pneu utilizável: 2 borrachas + 1 barra de aço.
- Galão de combustível: apenas recuperação finita, enche 25 unidades do tanque e devolve galão vazio. Sem fabricação de combustível nesta versão.
