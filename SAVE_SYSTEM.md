# Salvamento — formato 12

Um JSON por semente em `user://worlds`. Dados globais: semente, posição em coordenadas mundiais, tempo, necessidades, processo da fornalha e cozinha, setores visitados e inventário.

## Inventário e equipamentos
- `inventory_slots` é a lista de espaços físicos (12 padrão ou 20 com a mochila equipada); cada entrada é nula ou contém id e quantidade de uma pilha; ferramentas e coletes têm condição inteira 0–100, individual por slot.
- Peças automotivas usadas têm IDs próprios, pilha 1 e condição inteira de 1 a 10.000 (centésimos de percentual), inclusive em carga e drops; peças novas mantêm os IDs anteriores.
- `inventory` continua como vista agregada de compatibilidade, validada contra a soma dos espaços. Quantidades ou equipamentos sem correspondência são rejeitados.
- `equipment` contém referência derivada da mão ativa, torso, mochila equipada e índice `selected` (-1 quando livre); os dois/oito espaços reais residem em `inventory_slots`. O campo histórico `quick` é mantido para migração de saves anteriores sem `selected`. Nenhum equipamento duplica o item. A mochila em uso não pode ser removida sem desequipar e garantir capacidade suficiente.
- Recipientes regionais conservam totais em `containers` e a disposição exata em `container_slots`. Um recipiente esvaziado continua explicitamente vazio; reorganizações sem alteração de quantidade também são salvas.
- Drops em `drops` conservam item, quantidade e posição local e, para objeto durável, condição; recuperação remove o registro.

## Reciclagem de objetos
- IDs locais `casa_cadeira`, `casa_geladeira`, `deposito_estante_vazia`, `oficina_caminhao`, `casa_tv` e `deposito_computador` usam a lista `collected` existente. Marcadores `<id>:salvage_<etapa>` numerados a partir de zero guardam remoções parciais, sem lacunas; o ID base marca conclusão. Objetos completamente recuperados em versões antigas continuam ausentes. Nenhum campo ou migração adicional.

## Construção
- Cada região pode guardar até 160 registros em `buildings`. IDs derivam dos encaixes; dados incluem tipo, célula, rotação, altura, integridade e passagem aberta/fechada.
- Baús construídos usam os próprios IDs nos registros de recipientes; referências órfãs e estruturas sem apoio são rejeitadas.
- Migração do formato 6 preserva a cozinha ativa e fisiologia, inicializando construção vazia.

## Agricultura e ecossistema
- `plots`: até 96 canteiros por setor, célula, altura, espécie, umidade, fertilidade, estágio, relógio de simulação e árvore perene. Evolução usa apenas tempo virtual; na reentrada simula até 480 passos de 30 segundos.
- `fish_cells`: prazos individuais de reposição de três peixes por trecho; cast transitório não é salvo, pois ainda não consome estoque.
- `regrowth`: árvores cortadas e tempo para recuperação, com validação de ocupação. `animal`: cervo ferido/morto, posição ou prazo de retorno após retirar a carcaça.
- Cozinha guarda processos e saídas de água, peixe e carne. Migração anterior mantém água e construções e usa dados vazios para os novos sistemas.

## Indústria
- `machines`: registros das máquinas construídas, mais as duas fixas na origem quando alteradas. Cada registro contém tipo, entrada, saída, receita selecionada, receita ativa e prazo absoluto no relógio de jogo.
- Limites de 40 unidades por entrada/saída, até 26 registros na origem; validação de receitas, compatibilidade de materiais, prazo, referência da estrutura e capacidade reservada.
- Os saves v8 recebem registros industriais vazios; o campo global `foundry` permanece para o modo rápido da oficina. Produtos fundidos não são IDs de inventário.

## Infraestrutura
- `network` guarda `devices` (até 48, referenciados pelos IDs de construção), `repeat` (máquinas e lotes restantes ou -1 contínuo) e `tick` (tempo virtual em passos de 2 s).
- Dispositivos salvam tipo, habilitação; rotas guardam origem/destino/filtro, bateria a carga, gerador madeira/reserva, hidráulicos volume. Validação impede referências órfãs, tipos e capacidades inválidos; remoção desconecta rotas.
- V9 migra sem perder máquinas/estoques ou receitas; rede começa vazia. A topologia elétrica é reconstruída na carga a partir dos cabos e posições. Até 120 passos de histórico virtual por retorno/avanço.

- `woodland`: último dia processado, até 32 árvores silvestres com posição, dia de nascimento, espécie e variante. Estágio derivado pelo relógio, coordenadas/ID validados, corte não restaura árvore colhida. Cicatriz visual é reconstruída a partir de `regrowth`. V11 migra preservando frota e sistemas anteriores, com sucessão inicial vazia.

## Veículos
- `vehicles` contém três IDs originais estáveis e até 32 IDs de chassis construídos (`built_01` a `built_32`); posição global, yaw, combustível 0–100, 14 condições, módulo, desmontagem e slots físicos (16/24/32). Desmontados ficam registrados sem combustível/carga e nunca reaparecem.
- `finish` opcional dentro do veículo: ID de revestimento conhecido (original, olive, red, blue, sand, graphite, white). Registros antigos usam original; IDs desconhecidos são rejeitados. Animações de serviço não são persistidas; só o estado concluído.
- `upgrades` opcional dentro de cada veículo: mapa de IDs conhecidos com valor booleano verdadeiro. Veículos antigos recebem mapa vazio; rejeita IDs desconhecidos e tipos indevidos. Desmonte definitivo limpa as melhorias.
- `driven_vehicle` vazio ou ID existente e vivo, com posição do personagem próxima ao veículo. Motor e velocidade não persistem: ao carregar, veículo parado e motor desligado.
- v10 e anteriores recebem frota inicial ao abrir o mundo; bateria/combustível são recursos finitos por ID de coleta.

## Compatibilidade
Formatos 1 a 11 são lidos e migrados para 12: posições, estoques, portas, coletas, drops e descoberta preservados. Os formatos 4 e 5 mantêm os espaços exatos e a mochila; objetos duráveis sem condição recebem condição máxima. Quantidades de formatos 1–3 são empilhadas deterministicamente em slots; machado possuído é equipado em um espaço físico, mantendo o uso anterior. Formato 6 acrescenta oxigênio, temperatura corporal, umidade da roupa e dívida de sono; clima reconstruído pela semente e pelo tempo. Saves antigos recebem valores padrão dessas condições e cozinha vazia. A cozinha salva quantidade pendente/pronta e tempo restante; estoque pleno não perde produção. Preferências de áudio ficam em `user://audio.cfg`, fora dos mundos. Saves do Dead Harvest não são compatíveis. Infectado ferido/movido salva HP e posição local em `threat`; derrotado guarda ID em `collected`, sem reaparecimento.

Validação antes da gravação, temporário, rotação apenas de save válido e fallback de backup. Limite de leitura 8 MiB; 32 recipientes e 128 drops por região. Salvamento manual/auto a cada 60 segundos de simulação e ao voltar ao menu. Mundo fechado não simula produção; testes isolam seus saves.

Pendente: estados futuros de construção multiandar, ecossistema, redes entre setores e recuperação parcial de registros inválidos.
