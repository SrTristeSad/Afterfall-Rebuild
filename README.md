# Afterfall: Rebuild — 0.10.16

Sobrevivência sandbox pós-apocalíptica 3D, single-player e offline. Projeto autoral de SrTristeSad, construído em Godot 4/GDScript. **Marco pré-alfa**: mundo regional explorável e cadeia inicial de reaproveitamento, não o Alfa 1.

## Recuperação de materiais no mundo

A versão 0.10.11 distribui nove objetos novos pelas estradas: painéis elétricos, janelas, contentores plásticos, paletes, bancos, bombas, entulho, pneus e eletrodomésticos. Abra as opções do objeto e confirme a etapa com a ferramenta equipada; o objeto perde suas partes e desaparece ao terminar. Recursos são finitos e a desmontagem permanece salva. Ferro, aço, alumínio, cobre, plástico, vidro, tecido, madeira, mecanismos, eletrônicos, pneus e entulho são recuperáveis; a indústria usa os mesmos slots e máquinas da versão anterior. Não existem jazidas metálicas.

A frota inclui dois veículos prontos para dirigir, dois que precisam somente de combustível e os três originais danificados. Além da frota original, cada setor visitado pode ter até dois veículos de campo, operacionais, sem combustível, avariados ou em carcaça. Oficinas e depósitos concentram veículos e sucata industrial; casas, lojas, clínicas e propriedades rurais têm objetos específicos. Setores habitados comportam até oito infectados individuais; bosques isolados têm menor densidade e a origem continua segura. Posições e condições são determinadas pela semente, com prioridade a solo seco, afastamento de entradas e estradas livres. Desmontagem, remoções e veículos deslocados são persistentes. O jogador e os infectados usam exclusivamente os modelos do pacote CC0 Ultimate Modular Men (fevereiro de 2022) de Quaternius, selecionado entre os dois anexos indicados pelo criador: vestimenta Adventurer para o jogador, e Worker/Casual Hoodie adaptados visualmente e animados como infectados. Não há uso dos modelos antigos de 2019.

## HUD de sobrevivência e condução

O HUD em partida recupera o estilo hardcore do Dead Harvest: bússola central, relógio à esquerda, clima e local à direita, mira contextual, dois espaços de mão (oito com mochila), equipamento atual e anéis de necessidades/ferimentos. Avisos aparecem conforme o estado real do personagem.

Ao dirigir, os três mostradores originais exibem combustível à esquerda, velocímetro e marcha no centro e RPM à direita. O painel apresenta apenas o aviso prioritário e o indicador dos faróis ligados. Os atalhos de motor, porta-malas e saída aparecem quando parado. A condição do chassi fica no diagnóstico. O retrovisor central tem moldura e só é renderizado na câmera interna. O inventário e as interfaces de trabalho continuam com o layout novo.

## Atalhos e receitas (Tab)

No inventário, os primeiros espaços são os mesmos espaços físicos do HUD. Arraste qualquer item para eles ou use Mover para escolher a posição. Sem mochila há dois; com mochila, oito (capacidade total permanece 12/20). Teclas 1–2/1–8, roda do mouse e Q selecionam; selecionar não consome. Clique direito no espaço livre do mundo usa alimento/remédio da mão ativa. Clique sobre um alvo mantém a interação contextual. As mãos exibem os modelos reais dos itens.

Abra **Livro de receitas** no topo da mochila: pesquisa por produto, ingrediente e estação; filtre fabricação manual, bancada, seis máquinas industriais, cozinha ou construção. A consulta informa materiais, resultado, duração industrial e ingredientes faltantes; não fabrica automaticamente. Nas grades manuais e de bancada, a lista de receitas fica acima da grade.

## Recuperação e manutenção de veículos

Mire diretamente no capô e clique para abri-lo. Mire na bateria, motor, radiador, roda, para-brisa, farol ou tampa de combustível para identificar condição e abrir o serviço daquele componente. H mantém o diagnóstico geral (ao mirar nas portas, H inspeciona as portas). Clique direito/F entra no veículo; clique esquerdo na porta ou região sem peça interativa também entra.

Reparar, substituir, aprimorar ou revestir um carro inicia um serviço no mundo com câmera de manutenção, personagem, ferramenta e barra de progresso. Esc ou o botão de cancelamento interrompe antes da conclusão sem consumir materiais. A câmera anterior e a aba de manutenção retornam ao final.

Mire em um veículo recuperável parado e pressione H. A visão geral indica combustível, chassi e bloqueios reais de partida/rodagem; clique no bloqueio para abrir a peça. Motor e elétrica, Rodas e chassi e Carroceria apresentam só os componentes e seu estado. Abra uma peça para reparar, instalar, recuperar ou desmontar; em Melhorias, monte reforço do motor, suspensão para terreno irregular, kit de frenagem ou regulagem econômica com materiais industriais. As melhorias exigem componentes com pelo menos 60% de condição e perdem eficiência com desgaste. Na aba Personalização, aplique uma película colorida reutilizando plástico e tecido, preservando a textura original. Abra o capô para examinar os componentes internos e use Ver último serviço para assistir ao último serviço sem gastar materiais. Consulte [VEHICLES.md](VEHICLES.md) para custos e efeitos.

### Transplante de peças e montagem do próprio carro

Mire em um motor, bateria, radiador, tanque ou pneu instalado e escolha **Retirar componente utilizável para mochila**. A peça usada ocupa um espaço individual da mochila e conserva sua condição. Em outro carro com o encaixe vazio, escolha a peça pelo slot e condição no painel. Peças novas continuam disponíveis na indústria; remover tanque descarta o combustível.

Na montadora, fabrique um chassi com 8 barras de aço, 4 chapas de ferro, 4 parafusos e 2 componentes mecânicos (24 s). Retire o produto e, no Tab, selecione **Montar chassi**. Mire no solo seco e plano; R gira e clique confirma a prévia verde. Instale motor, bateria, tanque, radiador, rodagem e demais componentes pelos serviços existentes. Abasteça para dirigir. O chassi usa a carroceria do compacto já existente; não é um modelo de quadro estrutural separado.

## Reciclagem de objetos e peças

A **chave de desmontagem** é encontrada perto do primeiro carro abandonado; também pode ser fabricada na grade manual 2 × 2 com 2 sucatas de ferro e 1 madeira. Equipe-a (inclusive pelo próprio painel de desmontagem). Cada etapa concluída consome 4 de 120 pontos de condição; a ferramenta quebra ao chegar a zero, pode ser reparada na bancada e não se desgasta em ações canceladas ou recusadas. Retirada de peças, módulos e estrutura de veículos também exige a chave. A estrutura final só fica disponível após retirar as peças externas; confirmação irreversível permanece. Recursos soltos podem ser recolhidos sem ferramenta. A bancada fixa continua permitindo desmontagem de itens em estoque por suas próprias ferramentas.


Mire em geladeiras, cadeiras e televisões danificadas das casas, estantes vazias e computadores dos depósitos ou caminhões abandonados das oficinas. O HUD mostra a próxima peça, o progresso e o material recuperável. Clique ou pressione H para abrir as opções; equipe a chave de desmontagem e escolha **Desmontar próxima etapa**; a peça se desprende visualmente, e o objeto restante mantém colisão e estado. A remoção final elimina a geometria; mochila cheia preserva a etapa. A desmontagem parcial e final persiste no save.

Peças automotivas novas, chassi excedente, motores industriais, circuitos, kits e embalagens vazias podem ser separados na **Processadora**. Peças usadas com desgaste individual são desmontadas pelo espaço exato da mochila na **Bancada de recuperação**, inclusive se quebradas. Em carcaças incendiadas, aguarde o fogo apagar ou use o extintor e recupere bateria e radiador sobreviventes pelo painel H (o fogo destrói motor e tanque na regra atual) antes do desmonte final.

O fluxo não cria metais: processadora separa materiais, fornalha recebe sucata, recicladora molda os produtos fundidos. Reaproveitar uma peça inteira conserva mais recursos do que destruí-la. Consulte [INDUSTRY.md](INDUSTRY.md).

### Máquinas industriais animadas

As seis máquinas (fornalha, recicladora, processadora, serraria, misturadora e montadora) mostram amostras de entrada e saída, luz de estado e andamento do lote no mundo. Aproxime-se para acompanhar a fundição, moldagem, trituração, corte, mistura ou montagem. Quando o lote termina, aparece o produto; recolha pelo painel de saída normal. As amostras não são pickups adicionais. O processo e as 49 receitas permanecem iguais.

## Configurações e Android

Os cinco perfis gráficos (Muito baixo, Baixo, Médio, Alto e Personalizado) estão no menu e na pausa. Ajustam sombras, chuva visual, vegetação decorativa, MSAA e limite de FPS; não mudam coleta, colisões ou simulação. Sensibilidade de câmera e preferências são salvas separadamente dos mundos.

No Android, segure movimento e corrida/pulo com dedos independentes; arraste uma área livre à direita para olhar; toque em Usar, Atacar, Mochila, Construir, Gerir, Mapa ou Pausa. Soltar um dedo não interrompe os demais. Abrir uma interface libera as ações mantidas.

O workflow [Godot validation](../../actions/workflows/validation.yml) tenta gerar EXE x86_64 e APK de teste ARMv7/ARM64 depois da regressão. Consulte os artefatos da execução aprovada. O APK usa assinatura de teste, não uma chave de loja; sem uma chave de teste estável configurada na CI, atualizar o APK pode exigir desinstalação (preserve os saves antes).

Ao enviar o aplicativo para segundo plano, a partida é pausada e salva imediatamente. Ao voltar, use a pausa para continuar.

## Jogar no Windows

1. Instale o Godot 4.8 (ou use o executável correspondente na pasta do projeto).
2. Clone este repositório e execute `run.bat`, ou importe `project.godot` no editor.
3. Crie um mundo com semente numérica (opcional) ou continue um mundo já salvo.

| Controle | Ação |
|---|---|
| WASD + mouse | Andar e olhar |
| Shift / espaço | Correr / pular (subir à superfície na água) |
| Ctrl | Agachar; manter pressionado na água profunda para mergulhar |
| Clique esquerdo | Uso contextual: coleta, ferramentas, combate, entrar no veículo, colocar peça |
| Clique direito / F | Interagir; sair do veículo quando parado |
| Clique esquerdo / G | Atacar infectado sob a mira a curta distância |
| Tab | Inventário visual: equipar, dividir, arrastar, consumir, tratar ou soltar |
| 1–2 / 1–8 | Selecionar espaço físico (com mochila: oito) |
| Q / roda | Trocar mãos / percorrer espaços |
| B | Catálogo de construção; selecione uma peça |
| R | Girar a prévia em 90° |
| Clique esquerdo (modo construção) | Confirmar encaixe verde; roda troca peça, B abre categorias, Esc cancela |
| H | Gerenciar a peça sob a mira: reparar, desmontar ou reposicionar móvel; painel industrial nas duas máquinas fixas |
| M | Mapa dos setores visitados |
| V | Alternar primeira/terceira pessoa |
| Esc | Pausar, salvar e retornar ao menu |

## Fabricação livre

Na mochila (Tab), abra **Fabricação manual 2 × 2** para curativo, composto e semente de maçã. Na bancada, a grade 3 × 3 permite todas as sete receitas. Selecione um espaço da mochila e clique na grade, ou arraste o material para ela. Cada gesto adiciona uma unidade; o botão direito limpa um espaço. Não é preciso selecionar receita: o resultado aparece quando os materiais totalizam a combinação exata, independentemente da posição. Clique no espaço de saída para consumir material e recolher o produto. A combinação é uma prévia; nenhuma matéria é debitada antes da retirada.

## O que experimentar

- Explore a casa em frente ao local inicial. Abra a porta, recupere maçãs, conservas, água e madeira; use a cama.
- Na estrada, mire no carro doador e interaja nove vezes, uma peça por vez (o HUD indica a próxima). O modelo perde rodas, luzes, portas, capô e tampa até a retirada da carcaça. Próximo dele, recupere bateria e galões. Siga para o norte até o automóvel recuperável (aprox. x=3, z=−30); H gerencia peças e abastece, clique entra, H liga o motor. WASD dirige, Espaço freia, R liga faróis, V troca câmera; Tab acessa porta-malas quando parado. No painel H, abra portas/capô/tampa; retire rodas, portas, luzes, capô e tampa para o chão e recolha o material. Impactos amassam a carroceria e podem soltar peças. Quando o chassi chega a zero por impacto, há explosão e incêndio com dano próximo; afaste-se até apagar ou use o extintor recuperável pelo painel H. Veja [VEHICLES.md](VEHICLES.md).
- Na oficina coberta, clique na fornalha. Arraste sucata de ferro da mochila para Matéria-prima e madeira para Combustível. Duas sucatas + uma madeira iniciam um lote de 8 s; aguarde com a janela aberta ou feche para explorar. Se restarem insumos, inicie outro lote manualmente ou configure automação.
- O ferro fundido permanece na saída da fornalha. Use Enviar para a recicladora próxima; escolha o molde e inicie o lote. A barra pronta fica no espaço de saída até clicar para recolher (botão direito recolhe uma unidade).
- H e clique abrem o mesmo painel nas máquinas fixas. A interface separa entrada, combustível (fornalha) e saída, com ícones e progresso. O estoque térmico antigo é migrado sem perdas.
- Automatize uma cadeia de baú → esteira → fornalha → duto térmico → recicladora → esteira → baú. F configura os dispositivos; um cabo une fonte elétrica e consumidores. Escolha repetição no painel de cada máquina.
- Colete chuva ou bombeie água perto de rios/lagos com eletricidade, transfira por tubulação para reservatórios e irrigadores. Use garrafas vazias para retirar água bruta. Consulte [AUTOMATION.md](AUTOMATION.md).
- Construa fornalha, recicladora, processadora, serraria, misturadora e montadora. F abre o painel de cada máquina; recupere eletrodomésticos, pneus, mecanismos, entulho e eletrônico em locais abandonados, separando materiais para moldagem. Consulte [INDUSTRY.md](INDUSTRY.md).
- Com duas barras e uma madeira, fabrique um machado na bancada. Mire nas árvores e interaja para conseguir madeira, consumindo 8 pontos de condição por corte.
- Caminhe pelas estradas conectadas para explorar casas isoladas, bosques e postos abandonados. O mapa finito possui 81 regiões e aproximadamente 4,82 km²; até nove regiões vizinhas permanecem carregadas.
- Explore também depósitos, oficinas mecânicas, mercearias, postos médicos e propriedades rurais. Abra caixas, armários e estantes com F; transfira unidades ou pilhas entre o recipiente e a mochila.
- Recupere a mochila de expedição em propriedades rurais. Equipe-a no inventário para expandir de 12 para 20 espaços. Selecione pilhas, arraste ao destino ou use Mover e toque no espaço de destino; quantidades específicas podem ser divididas ou transferidas.
- Mova alimentos, medicamentos, materiais ou o machado aos espaços de mão. O machado deve estar equipado na mão para cortar árvores.
- Recupere tecido em propriedades rurais e postos médicos; use a bancada para fabricar curativos, colete e reparar ou desmontar equipamento. A condição acompanha o item ao trocar de slot, guardar ou soltar.
- Ao seguir a estrada para a região (0,1), explore mais adiante: um infectado pode perseguir você quando avistado. Acerte de perto com machado ou punhos; equipe o colete para reduzir dano e use medicamentos para tratar ferimentos.
- Observe chuva, neblina, estações, dia/noite e conforto térmico. Telhados interrompem a chuva e protegem contra umidade; roupas molhadas secam gradualmente.
- Mergulhe com Ctrl e suba com Espaço; acompanhe oxigênio no HUD. Agachar diminui ruído e velocidade em terra. Infectados investigam sons e têm campo visual.
- Após beber água potável, mantenha a garrafa vazia. Mire na superfície de rio/lago e use F para encher; leve à cozinha de campo (ao lado da oficina). Trate até duas unidades com 1 madeira em 12 segundos e recolha individualmente com F. Deixe espaço para a garrafa vazia.
- Use a cama para descansar e avançar duas horas do jogo; ameaças próximas impedem descanso. Ajuste volumes ambiente/efeitos no menu de pausa.
- Construa uma base: B → Estrutura → fundação; mire em terreno seco e livre, clique confirma. A roda do mouse troca peças sem sair do modo. Estenda pisos vizinhos, gire paredes, portas, janelas e telhados com R. Duas paredes estruturais sustentam cada telhado, que protege da chuva.
- Monte baú, cama e bancada sobre pisos; utilize-os com F. H permite manutenção e desmontagem com recuperação parcial de materiais. Móveis vazios podem ser reposicionados. Consulte [CONSTRUCTION.md](CONSTRUCTION.md).
- Recupere sementes nas propriedades rurais. Fabrique enxada na bancada (1 madeira + 1 barra), equipe, mire em solo seco e use F. Abra o canteiro com F para plantar, irrigar, adubar e colher alimentos e novas sementes. Macieiras continuam produzindo após colher.
- Fabrique vara de pesca (2 madeira + 1 tecido), equipe e mire em água profunda próxima da margem. F lança a linha, espere 8 segundos, F recolhe; mover-se ou desequipar cancela. O trecho reconstitui seu estoque após um dia do jogo.
- Cervos animados habitam setores selecionados. Aproxime-se agachado para caçar; recupere carne da carcaça com F e prepare na cozinha juntamente com peixe ou água. Corte excessivo de árvores retarda a recuperação e reduz fertilidade local; observe tocos e solo exposto recuperando-se. Árvores adultas dispersam mudas silvestres que passam por quatro estágios de crescimento. Consulte [ECOSYSTEM.md](ECOSYSTEM.md).
- Use o mapa (M) para consultar setores já visitados; não revela automaticamente os vizinhos carregados.
- Solte itens em piso seco a partir da mochila; mire e use F para recuperá-los.
- Salve, feche e carregue o mundo: recursos recolhidos, árvores cortadas, porta, necessidades e produção persistem.

Nenhuma jazida, mineração, multiplayer, dependência de servidor ou compra. As estações iniciais estão disponíveis na oficina; construção modular inicial disponível; automação e veículos iniciais disponíveis; estruturas multiandar e variedade adicional virão.

## Desenvolvimento e testes

`test.bat` importa e executa a regressão e a jornada de dois dias (caminhada, recuperação, fundição, fabricação, corte, fundação, plantio e repouso sem injeção de recursos); `update.bat` atualiza sem apagar alterações locais; `diagnostics.bat` identifica dependências; `build.bat` e `build_android.bat` preparam exportações de teste com templates da engine e SDK Android quando disponíveis. Windows e APK de teste aprovados na [CI da 0.9.2](https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49939348034); instalação e desempenho em aparelho ainda não validados. Use Godot 4.8 para reproduzir a validação local.

Consulte [ALPHA_CHECKLIST.md](ALPHA_CHECKLIST.md) para a auditoria dos 30 critérios. Leia [AGENTS.md](AGENTS.md), [DEVELOPMENT_STATUS.md](DEVELOPMENT_STATUS.md), [ROADMAP.md](ROADMAP.md), [MIGRATION_REPORT.md](MIGRATION_REPORT.md) e [TEST_REPORT.md](TEST_REPORT.md).
