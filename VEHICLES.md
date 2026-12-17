# Veículos — 0.8.0

A frota representativa tem três unidades persistentes: dois sedãs e uma caminhonete. Os carros abandonados que já forneciam sucata continuam como doadores estáticos. Nenhum veículo ou combustível volta a surgir após ser consumido/desmontado.

## Recuperar o primeiro veículo
1. Perto do carro de sucata inicial, recupere a bateria automotiva e os dois galões de combustível.
2. Siga pela estrada norte até o sedã estacionado ao lado do caminho, aproximadamente (3, −30) no setor inicial.
3. Mire no sedã e pressione H. Substitua a bateria descarregada; o motor ainda tem desgaste, mas fica utilizável. Abasteça com um galão (25 unidades, devolve recipiente vazio).
4. F entra no veículo. H liga o motor; W/S aceleram e engatam ré; A/D esterçam; Espaço freia. F só permite sair com velocidade baixa e espaço de desembarque livre (ou superfície livre se submerso).
5. V alterna câmera externa/primeira pessoa. R alterna faróis. Tab abre porta-malas depois de parar. H desliga o motor; desligue-o antes de economizar combustível. O motor também desliga ao desembarcar.
6. Procure veículos e combustível adicional em setores vizinhos. As localizações iniciais são fixadas por setor com adequação à altura do terreno: sedã (0,0), caminhonete (0,1), outro sedã (1,0).

## Manutenção e transporte
- Condições de 0–100: motor, bateria, tanque, quatro pneus, chassi, radiador, suspensão, rodas, portas, faróis e para-brisa. Motor abaixo de 10%, bateria abaixo de 5% ou tanque vazio/inoperante impedem partida. Motor, chassi, suspensão, rodas e pneus afetam andamento; radiador danificado acelera o desgaste; tanque danificado perde combustível; impactos afetam componentes conforme direção. Faróis danificados ou bateria esgotada impedem iluminação. Portas/para-brisa possuem condição, mas ainda não têm malha danificada ou abertura animada.
- Reparar concede até +25 pontos mediante materiais; substituir usa peça ou componente industrial correspondente. Não há recuperação gratuita ou criação de combustível.
- A montadora produz motor automotivo, bateria, tanque e pneu; outras manutenções utilizam componentes já fabricáveis. Estoque cheio ou falta de materiais recusa a ação atomicamente.
- Porta-malas: 16 espaços no sedã, 24 na caminhonete, 32 se instalada caixa de carga. Usa exatamente o mesmo inventário por slots, com arraste/seleção, transferência e condições individuais.
- H fora permite instalar **um** módulo na caminhonete: bancada (3 tábuas + 2 barras de ferro), cama (2 tábuas + 3 tecidos) ou caixa de carga (3 tábuas + 2 parafusos). Remoção restitui uma tábua, sem perder estoque; caixa cheia demais impede retirada.
- B no veículo parado abre a bancada real ou descansa duas horas com cama instalada. Ameaças próximas impedem descanso; fome/sede/relógio e processos continuam integrados.
- Desmontagem definitiva requer porta-malas vazio e módulo retirado, confirmação e espaço na mochila; restitui sucata de ferro/aço, mecanismo e pneus recuperáveis. Sem respawn.
- Motor ligado consome combustível; o áudio usa RPM e velocidade e obedece ao volume de efeitos. Infectados atraídos pelo ruído podem danificar chassi; proteção diminui quando ele chega a condição crítica.

## Implementação
Condução arcade por CharacterBody3D, aceleração/frenagem, marcha automática com histerese, ré, colisões e obstáculos físicos, aderência/desgaste, gravidade, limite do mundo. Reaproveitamento do núcleo de transmissão e desgaste de `vehicle_survival.gd` do Dead Harvest, adaptado ao inventário e save de Afterfall. Modelos CC0 Kenney já importados; áudio procedural do legado. HUD analógico de velocidade/RPM, combustível, marcha e avisos, sem indicador genérico de carga ou retrovisores laterais permanentes.

A frota é global, não pertence a um setor. Só cria malha/colisão de veículos próximos, mantém os ocupados durante mudanças de setor, e conserva posição, rotação, combustível, condição, módulos, espaços e desmontagem no save v11 (migrado para v12 na 0.9). Ao continuar sentado, motor desligado e velocidade zero. O jogador mantém necessidades; veículo protege da exposição à chuva. Veículos estacionados e mundo fechado não simulam desgaste/consumo.

**Limites:** física de rodas/suspensão e inclinação visual ainda simplificadas, câmera interna sem cockpit completo, portas/para-brisa sem animação de dano, sem pintura, reboque, barcos, caminhões, motos ou bicicletas. Balanceamento de custos/consumo provisório. Pontes variadas, encostas, física visual, controles touch, áudio e FPS ainda precisam de validação em hardware real.

## Modelos modulares — 0.9.7

Brigadeiro (hatchback), Rapadura (perua) e Cuscuz (caminhonete) substituem a arte ativa dos veículos; IDs de save e capacidades permanecem. Modelos GLB CC0 com portas, capô, tampa traseira, rodas, interior e luzes separados. No painel H, rodas individuais, conjunto de portas e luzes podem ser retirados, rendendo componentes recicláveis; o valor zero oculta a peça e a substituição a restaura. A desmontagem final retira a carcaça da simulação. Carros doadores já recuperados não são instanciados novamente. Capô/tampa ainda não têm ações individuais, não há sistema de explosão/queima nem animação de desmontagem. A caminhonete mantém a pintura original de rali.

## Desmontagem física e danos — 0.9.8

H abre a manutenção de um carro parado. Abrir ou fechar portas, capô e tampa traseira usa pivôs do modelo; o painel fecha para observar a animação. Retirar peça reserva uma unidade de material em uma posição seca e livre próxima (não entra automaticamente na mochila); o modelo desprendido recebe física por três segundos. O pickup separado é persistente e recolhível, mesmo depois de fechar o jogo. Se nenhum lugar aceitar o material, o desmonte manual não é efetuado. Impactos que zeram peças visíveis podem soltar material danificado; se a posição não aceitar um pickup, o impacto destrói esse material.

Capô e tampa persistem individualmente; portas ainda são recuperadas em conjunto. Amassados de quatro direções modificam a malha da carroceria individualmente, com limite de 10–12% por dimensão; não alteram o colisor. Reparo de chassi reduz amassados e substituição limpa. Chassi zerado deixa carcaça escurecida, fumaça breve, motor e tanque inutilizados; não é possível reativá-la, mas é possível recuperar materiais e desmontá-la. Não há explosão de área ou incêndio propagável.

O save v12 permanece válido; campos opcionais `panels` (dois booleanos) e `dents` (quatro fatores 0–1) têm padrões para saves anteriores. As duas carcaças doadoras fixas da origem e do posto são retiradas de imediato e definitivamente após recuperação de sucata; ainda usam a coleta integral, não a mecânica gradual da frota.

## Desmontagem gradual — 0.9.9

Carros doadores fixos da origem e postos não são dirigíveis. Interaja com o mouse ou F para retirar a próxima peça: roda dianteira esquerda, direita, traseira esquerda, direita, luzes, portas, capô, tampa traseira, carcaça. O modelo perde a peça e o efeito físico temporário mostra sua separação. Os materiais entram na mochila; se ela não comportar o resultado, nada muda. As quatro rodas dão pneus danificados, as luzes dão componentes eletrônicos, e o ferro mantém sua quantidade anterior (6 na origem; 4–7 no posto). As etapas são registradas em `collected` com sufixo `:part_N` e o ID original só é gravado após o último passo. Save v12 permanece compatível.

Quando um carro dirigível chega a chassi zero por impacto, aparece um flash alaranjado, partículas e fumaça. O motor e o tanque são inutilizados e a carcaça escurecida permanece. H abre o painel exclusivo de recuperação: retire cada componente visível restante (materiais persistentes no chão), esvazie o porta-malas e desmonte o módulo instalado antes de confirmar a estrutura final. O desmonte final ainda usa a mochila. Componentes já destruídos ou retirados não rendem novamente. Não há dano radial, fogo propagável ou simulação de combustão.

## Ciclo de incêndio — 0.10.0

Chassi zerado por impacto dispara explosão visual, dano radial único de até 24 HP no jogador e fogo contínuo de 15–40 segundos de jogo, conforme a reserva anterior. Combustível zerado; motor e tanque inutilizados. Calor causa até 4 HP/s, caindo com a distância; não gera sangramento por corte. Valores são abstrações de balanceamento, não simulação real. A explosão e o calor afetam apenas o jogador, sem propagação ou dano estrutural a entidades vizinhas.

Durante as chamas, H mostra somente a opção de usar extintor. Desmontagem, reparo, porta-malas e descanso por perto são bloqueados. Um extintor de uso único está na área da oficina inicial; ao usar consome o item e devolve uma sucata de aço do cilindro. Alternativamente, feche o painel e afaste-se enquanto o fogo se extingue em tempo de jogo. Depois, permanece a carcaça escurecida, desmontável por peças.

O campo opcional `fire_remaining` (0–40) preserva o incêndio em save v12. O relógio avança mesmo fora do setor enquanto o mundo está em jogo; fechar o jogo ou abrir menus pausa o tempo. A explosão inicial não é repetida após reload. Se o save ocorreu com jogador sentado no veículo já destruído, o jogo tenta desembarque seguro.

## Oficina de recuperação e melhorias — 0.10.1

H abre seis abas: diagnóstico, motor e elétrica, rodas e chassi, carroceria, melhorias, módulos e desmonte. Diagnóstico informa bloqueios de partida e componentes críticos. Repare com materiais (+25 pontos, máximo 100) ou substitua com a peça correspondente. Uma roda ausente exige substituição e impede tração; é permitido ligar o motor para diagnóstico. Motor, bateria e radiador abrem o capô existente ao receber serviço. A peça removida volta a aparecer quando reinstalada. As ações não modificam os modelos existentes.

Melhorias permanentes exigem pelo menos 60% de condição nos componentes relacionados, veículo não destruído e materiais reais na mochila. Cada melhoria só é instalada uma vez, sem níveis cumulativos. Bônus proporcionais à menor condição dos componentes relacionados; são restaurados ao repará-los.

| Melhoria | Materiais | Efeito em condição máxima |
|---|---|---|
| Motor reforçado | 2 barras de aço, 2 engrenagens, 1 componente mecânico | +18% potência (aceleração e velocidade almejada) |
| Suspensão para terreno irregular | 2 barras de aço, 2 borrachas, 2 componentes mecânicos | +10% tração e até 30% menos penalidade de subida |
| Kit de frenagem | 2 barras de aço, 1 engrenagem, 2 componentes mecânicos | +30% desaceleração de frenagem |
| Regulagem econômica | 1 circuito, 1 tubo de ferro, 2 componentes mecânicos | −20% consumo do motor (não corrige vazamentos do tanque) |

As melhorias não têm malhas adicionais nem animação própria de instalação. O serviço ocorre imediatamente com materiais da cadeia existente; pintura e detalhamento do motor ainda pendentes. Valores são iniciais e revisáveis. Save v12 compatível (campo opcional upgrades).

## Personalização e oficina visual — 0.10.2

Na aba **Personalização**, selecione original, verde oliva, vermelho oxidado, azul petróleo, areia, grafite ou branco antigo. Cada mudança custa 2 chapas plásticas e 1 tecido; chassi deve ter pelo menos 60% de condição. É um revestimento de película colorida feito com materiais recuperados, não uma receita de tinta química. Reaplicar a mesma cor é bloqueado; restaurar o revestimento original também custa materiais. A seleção persiste no save v12. A textura base é copiada antes de recolorir, preservando as regiões de acabamento contrastante e as malhas separadas. Vidros, faróis e pneus mantêm seus materiais. A carbonização de uma carcaça prevalece sobre qualquer acabamento.

O compartimento estilizado do motor é visível com capô aberto ou retirado. Motor, bateria e radiador acompanham a condição (zero oculta a peça). As melhorias possuem representações: admissão reforçada, controlador econômico, molas/amortecedores e pinças de freio próximos às rodas. Rodas removidas ocultam seus detalhes correspondentes. As representações não alteram o colisor ou a física existente.

Reparo/substituição de componentes visíveis (motor, bateria, radiador, rodas, luzes e portas), reinstalação de painéis e instalação de melhorias animam o encaixe por 0,65 s. Os reparos sem malha específica mantêm a apresentação anterior. Serviços internos abrem o capô automaticamente. Use **Ver instalação no carro** para fechar o painel e rever o último encaixe sem efetuar outra transação; o replay é temporário, não salvo. Serviços continuam instantâneos e atômicos (a animação é apresentação, não um processo de fabricação com duração). Ao entrar no veículo, painéis que estavam abertos se fecham.

A arte original dos três carros foi mantida. As peças internas usam recursos da indústria existente e geometria low-poly própria; não constituem uma simulação mecânica detalhada. A avaliação de aparência em hardware e as animações manuais específicas de ferramenta ainda são pendentes.

## Trabalho de manutenção visual — 0.10.3

Selecionar um reparo, substituição, melhoria ou revestimento fecha temporariamente o menu e inicia uma sequência no próprio mundo: câmera externa de trabalho, pose procedural dos braços do personagem e ferramenta modelada (chave mecânica ou aplicador). Serviços de motor abrem o capô; a câmera enquadra a parte escolhida e o jogador, sem teletransportá-lo. Sons acompanham a sequência. A pose dos braços é calculada a partir da direção da peça, não uma animação de contato exato com cada parafuso.

Reparo dura 2,4 s, outras instalações/revestimento 3,2 s, seguidos de 0,8 s para observar o resultado. A interface exibe progresso; Esc ou o botão de cancelar encerra a sequência. Relógio, clima, necessidades e ameaças continuam ativos. A ação é validada no início e novamente ao concluir, utilizando a transação de inventário existente. Cancelamento ou dano antes da conclusão não consome materiais nem altera condição/peça. Suspensão do jogo cancela trabalho incompleto antes de salvar; o save não precisa de formato novo. Ao concluir, a peça é restaurada/recolocada e o menu volta à aba anterior. Animação de encaixe de 0.10.2 permanece disponível para revisão.

A câmera é temporária e retorna à preferência de primeira/terceira pessoa. O personagem, as texturas do veículo e os modelos anteriores são preservados. A execução gráfica e o contato exato entre ferramenta e peça precisam de avaliação de hardware; a sequência não é captura de movimento profissional.

## Inspeção física e sintomas — 0.10.4

- Mire no capô e clique para abrir/fechar. Só com capô aberto ou ausente é possível inspecionar motor, bateria e radiador. Mesmo uma peça ausente pode ser selecionada pelo espaço onde deveria estar. O texto contextual informa condição e necessidade de substituição.
- Clique em um componente para abrir apenas o serviço daquele componente; o painel contém os materiais reais para reparo ou substituição, e volta à peça após o trabalho. Diagnóstico geral permanece disponível. Portas preservam entrada por clique; H abre inspeção das portas. Clique direito/F entra no veículo. No pneu, há atalhos para rodas e suspensão.
- Bateria ausente: cabos desconectados. Motor ausente: suportes vazios. Peças internas críticas: material de desgaste. Motor abaixo de 30% em funcionamento: fumaça e gotas de óleo. Radiador abaixo de 35%: gotas quando motor funciona ou capô aberto; tanque abaixo de 35% com combustível: vazamento visual. Tampa de combustível no lado traseiro esquerdo permite inspecionar o tanque mesmo vazio/ausente.
- Pneus entre 0 e 25% ficam visualmente achatados; zero retira a roda. Para-brisa abaixo de 60% recebe trincas projetadas na geometria do vidro; amassados de carroceria continuam derivados dos impactos. Manutenção restaura os sinais de acordo com a condição. Peças ausentes (motor, bateria, radiador, tanque, pneus, portas e luzes) exigem substituição em vez de reaparecer pelo reparo.
- Não são novos campos de save: todos os sinais são derivados da condição existente. Efeitos e escalas são estilizados, não alteram colisores, nem adicionam consumo além da mecânica existente. A seleção usa volumes das malhas e projeção no vidro; não é inspeção física interna perfeita nem substitui playtest visual.


## Transplante e montagem — 0.10.5

- Em um veículo recuperável e parado, abra inspeção do componente e retire motor, bateria, radiador, tanque ou um pneu. O trabalho no mundo tem duração de 3,2 s, cancelável antes da transação. A peça deixa o veículo e entra na mochila como unidade usada com condição individual (resolução de 0,01%). Mochila cheia bloqueia sem perda. O tanque removido descarta combustível; a carroceria fica no mundo.
- Inspecione o encaixe vazio em outro veículo; selecione a unidade usada por slot e condição. A instalação consome exatamente aquela unidade e restaura sua condição original, sem repará-la de graça. Peças novas continuam disponíveis e reparo posterior segue os custos existentes. Carros doadores estáticos permanecem fontes de reciclagem; em novos mundos o sedã distante possui bateria usada para transplante.
- Montadora: 8 barras de aço, 4 chapas de ferro, 4 parafusos e 2 componentes mecânicos, 24 s. Na mochila selecione o chassi e **Montar chassi**; R gira, clique confirma, Esc cancela. O solo deve estar seco, aproximadamente plano, dentro do setor carregado e sem interseção de objetos.
- Chassi novo usa a carroceria compacta existente, sem modelo de quadro estrutural separado. Todos os demais componentes, capô, tampa e combustível começam ausentes; montagem visível ocorre com serviços, peças novas/usadas e materiais já existentes. Rodas, pneus e suspensão são necessários para rodagem, motor/bateria/tanque/combustível para partida. Vidro ausente fica invisível. Não há exigência de acabamento cosmético para dirigir.
- Até 32 chassis fabricados por mundo, IDs estáveis, inclusive os já desmontados; save v12 preserva peças, condições, posição, cargo e demais dados. Nenhuma alteração retroativa na bateria de mundos existentes.

## Reciclagem de peças (0.10.6)

Motor, bateria, tanque, radiador e pneu usados e não instalados podem ser desmontados na bancada pelo espaço exato da mochila, preservando outras unidades. Peças novas e chassis excedentes são aceitos pela processadora. Consulte INDUSTRY.md para rendimentos.

Após extinguir o incêndio, o painel de carcaça permite recuperar componentes internos que ainda têm condição positiva (na regra atual, a explosão destrói motor e tanque, portanto bateria e radiador são os sobreviventes possíveis). O serviço de 3,2 s conserva a condição e não pode ser repetido para o mesmo encaixe. Retirada interna é opcional antes do desmonte final; painéis, pneus e demais partes externas ainda seguem a regra anterior. Fogo ativo impede qualquer recuperação.

## HUD de condução (0.10.10)

Desenho original recuperado do Dead Harvest: combustível analógico à esquerda, velocímetro central com marcha e leitura digital, RPM analógico à direita. A linha de estado inclui condição do chassi e faróis reais; avisos de combustível e mecânica não são duplicados. V alterna câmera externa/interna; somente a câmera interna tem retrovisor central de baixa resolução (280 px de largura lógica máxima, render de 256 × 88 a até 15 Hz). Ao abrir inventário/porta-malas ou sair do veículo, o painel some. Apenas anéis críticos do motorista permanecem durante condução; não há indicador de carga ou retrovisores laterais. A interface de manutenção não foi modificada neste marco.

## Interface compacta — 0.10.16

H abre a visão geral: estado de partida/rodagem, combustível, chassi, entrada, porta-malas e grupos de peças. Não há uma lista de todas as ações. Clique em um bloqueio para inspecionar diretamente a peça responsável, ou escolha um grupo para ver a condição de cada componente. Só a tela da peça exibe reparo, instalação nova/usada, retirada, abertura ou abastecimento aplicáveis. Voltar retorna à origem da inspeção; o serviço visual retorna ao mesmo componente. Carcaças apresentam apenas partes recuperáveis, não as já desmontadas. Chave, confirmação, pré-requisitos e materiais continuam obrigatórios. Melhorias aparecem em cartões. Durante a direção os instrumentos do legado permanecem, com um único aviso prioritário e instruções no carro parado.
