# Automação, eletricidade e hidráulica — 0.7.0

A automação é opcional. Os estoques e receitas industriais de 0.6 continuam funcionais manualmente, sem rede elétrica. O modo automático consome energia por lote iniciado; o calor da fornalha continua dependente da madeira da receita. Não há mineração ou geração espontânea de recursos industriais.

## Montagem e uso

1. Construa pisos secos, baús, máquinas e infraestrutura pelo catálogo **B**; mire e confirme com **F**. Cada equipamento ocupa uma célula de mobiliário. **H** gerencia integridade, retirada e reposicionamento.
2. Coloque uma esteira entre um baú e a fornalha. Abra a esteira com **F**, escolha origem/destino próximos (até 6,1 m de cada lado) e, se desejar, filtre o item.
3. Coloque um duto térmico entre a fornalha e a recicladora. Escolha as duas estações. O duto transfere apenas os seis materiais aquecidos; não recebe metal sólido. Uma esteira na saída da recicladora leva componentes a outro baú ou máquina compatível.
4. Construa um cabo elétrico próximo às máquinas e às esteiras. Conecte uma fonte: gerador com madeira depositada, painel solar exposto ao céu ou turbina eólica. Mais cabos a até 6,1 m estendem a rede; bateria acumula energia excedente.
5. Prepare o estoque do baú e as receitas das máquinas; escolha **Repetir continuamente** ou **Produzir 5 lotes** no painel industrial. Feche os menus para avançar o tempo. Pode desligar a repetição ou iniciar um lote manual.
6. Sem energia ou matéria-prima, produção automática e esteiras param sem perder estoque. Quando houver espaço, insumos e energia, retomam. Dutos térmicos e de água são passivos nesta implementação.

## Infraestrutura

| Dispositivo | Entrada / requisito | Operação |
|---|---|---|
| Esteira | 1 energia, item sólido compatível | Move 1 unidade/2 s entre baú/máquina e baú/máquina. |
| Duto térmico | Fornalha e recicladora | Move 1 unidade aquecida/2 s, nunca pela mochila. |
| Cabo | Trechos próximos habilitados | Topologia de componentes conectados, equipamento ligado ao cabo habilitado mais próximo. |
| Solar | Luz entre 6h–19h, céu livre | 1–3 energia/2 s, reduzida pelas nuvens. |
| Eólica | Vento do clima | 1–2 energia/2 s. |
| Gerador de biomassa | Madeira recuperável até 12 | 1 madeira → 12 energia, entregues até 4 por passo enquanto conectado e ligado. Desligue se não precisar. |
| Bateria | Rede elétrica | Armazena até 40 energia; débito apenas do componente conectado. |
| Coletor de chuva | Chuva real do clima, céu livre | 1 unidade de água bruta/2 s, até 12. |
| Bomba de água | Rio/lago dentro de 6 m e 1 energia | 1 unidade/2 s, até 12. |
| Reservatório | Garrafa bruta ou tubulação | Armazena até 40 unidades de água bruta, fornece água com garrafas existentes. |
| Tubulação | Fonte e destino hidráulicos | 1 unidade de água bruta/2 s. |
| Irrigador | Água armazenada, cultivo próximo | Consome 1 unidade para restaurar 45% da umidade do plantio mais seco abaixo de 55%, até 6,1 m. |

A água permanece bruta; use a cozinha de campo para tratá-la. Garrafas são preservadas nas trocas. Não há água nem energia de fundo em um dispositivo desconectado da fonte exigida. Fontes renováveis operam pelo clima e relógio do jogo.

## Persistência, regras e limites

- 48 dispositivos por região, dentro do limite geral de construções. Redes não cruzam fronteiras regionais. Cada ligação é visualizada por traços coloridos sem colisão (âmbar elétrica, laranja térmica, azul água e cinza logística); não representam simulação física de tubos/correias.
- A rede distribui energia produzida no passo e usa baterias apenas se faltar energia. Excedentes são armazenados até o limite. Equipamentos desconectados não recebem energia. Auto-lote exige 2 energia no início; o lote já iniciado termina mesmo com queda de energia.
- Estoques são debitados somente após validar destino. Esteiras não transportam itens com durabilidade individual; a transferência manual continua possível. Dutos térmicos são exclusivos dos materiais fundidos/aquecidos.
- Simulação por dados a cada 2 segundos de jogo; estado e relógio persistentes. Ao retornar a um setor ou avançar tempo rapidamente, até 120 passos (240 s) são simulados. Excedente histórico é descartado por limite de processamento, sem progresso fora do jogo.
- Máquinas preenchidas, baterias carregadas, tanques com água e geradores com combustível/energia interna não podem ser movidos/desmontados. O jogador pode retirar água/combustível ou dissipar/drenar explicitamente. Remover ou mover um endpoint desconecta suas rotas e exige reconfiguração.
- Receitas/custos em `build_layout.gd`; capacidades, intervalos e alcance são valores técnicos provisórios de jogabilidade, não medidas reais de engenharia.

Pendente: curvas e rampas de esteira com carga visual, divisores/unificadores dedicados e arbitragem configurável, braços/funis, tanques térmicos, sensores/temporizadores programáveis, válvulas/pressão e poços, purificação automática e bebedouros de animais, iluminação elétrica e avaliação visual/desempenho em dispositivo. O fluxo mínimo conectado funciona sem addon, servidor, PLC ou física individual por recurso.
