# Testes — 0.10.16 (17/12/2026)

Godot 4.8 stable Linux headless: 1.217 regressão, 901 veículos, 21 interface veicular, 99 HUD legado, 22 usabilidade, 19 mãos físicas, 77 personagens, 54 reciclagem, 4.110 distribuição e 177 jornada. **6.697 verificações, zero falhas.** Testada seleção direta de falhas, navegação nos grupos, peças usadas pelo slot exato, exigência de ferramenta, painel de carcaças, seleção de alerta prioritário e restauração da largura do inventário. Em viewport 1280×720, painel veicular 720×560; visão geral inicial cabe sem rolagem e o inventário retorna a 940×560. Importação, inicialização e PCK de 5.786.820 bytes com boot externo concluídos. Renderização visual em hardware Windows/Android ainda pendente.

## Histórico 0.10.15

Godot 4.8 stable, Linux headless. Regressão: 1.217; jornada: 177; HUD legado: 99; usabilidade: 22; veículos: 901; personagens: 77; reciclagem: 54; distribuição: 4.110; mãos físicas: 19. **Total: 6.676 verificações, zero falhas.** A jornada completou 1.444,05 segundos de jogo, 23 descansos e terminou com 100 HP. A seleção física, condição individual, migração, visibilidade das mãos e modelos, consumo explícito e interação contextual são validados. Importação, boot e exportação PCK (5.783.572 bytes) com boot externo aprovados. A aparência renderizada, encaixe fino das mãos e controles em hardware Windows/Android ainda precisam de validação visual.

## Histórico 0.10.10

Godot 4.8 stable, Linux headless: 1.198 verificações de regressão, 799 de módulos, 174 de jornada e 99 de reintegração. **Total: 2.270 verificações sem falhas.** Os 21 novos testes avaliam mira contextual, atalhos compactos, alertas e anéis, layout de toque, estado real dos três mostradores, reversão, câmera, avisos de motor/combustível, alternância HUD a pé/veículo/inventário e ausência de alterações no inventário. Importação, exportação de PCK de 4.854.388 bytes e boot externo aprovados. Sem validação visual renderizada: servidor de exibição virtual não conseguiu iniciar neste ambiente; Windows/Android e FPS reais continuam pendentes.

## Histórico 0.10.9

Godot 4.8 stable, Linux headless: 1.198 verificações de regressão, 799 de módulos/indústria/interface, 174 de jornada e 78 de reintegração. **Total: 2.249 verificações sem falhas.** A regressão valida drag-and-drop, combustível separado, início e processamento no painel aberto, retirada explícita da barra, persistência dos estoques e migração do modo rápido respeitando a reserva de saída de lotes ativos. Testes modulares verificam débito do slot exato, compartimentos das seis máquinas e largura das interfaces para as 49 receitas com mochila de 20 slots. A jornada utiliza coleta, depósito, fabricação e recolhimento para obter ferramentas, sem fixtures. Importação, exportação PCK de 4.846.336 bytes e boot externo aprovados. Aparência final renderizada, controles em hardware e FPS Windows/Android ainda pendentes.

## Histórico 0.10.8

Godot 4.8 stable, Linux headless: 1.189 verificações de regressão, 721 de veículos/objetos modulares e indústria visual, 169 de jornada e 78 de reintegração. **Total: 2.157 verificações sem falhas.** Os testes verificam os seis mecanismos, quatro estados, todas as 49 receitas com seus modelos, carga térmica, bandejas limitadas, progresso, parada, cancelamento, retomada, ausência de colisão/alteração dos estoques e modo rápido. A regressão verifica ligação ao HUD, construção e restauração após streaming. Importação, exportação PCK de 4.820.932 bytes e boot externo aprovados. Renderização/áudio e FPS em hardware ainda não avaliados.

## Histórico 0.10.7

Godot 4.8 stable, Linux headless: 1.179 verificações de regressão, 478 de veículos/objetos modulares, 169 de jornada e 78 de reintegração. **Total: 1.904 verificações sem falhas.** Regressão geral verifica mira, mochila cheia, três etapas da geladeira, visibilidade individual das portas, distribuição de materiais, save parcial, rejeição de etapa fora da ordem e remoção definitiva. Testes modulares instanciam seis modelos, verificam as malhas e 17 etapas, restauração dos estados parciais, rendimento finito, redução da altura do colisor da cadeira e ausência de recompensa após conclusão. Importação, exportação PCK de 4.810.088 bytes e boot externo aprovados. Aparência e desempenho em hardware não avaliados.

## Histórico 0.10.6

Godot 4.8 stable, Linux headless: 1.174 verificações de regressão, 384 de veículos modulares, 169 de jornada e 78 de reintegração. **Total: 1.805 verificações sem falhas.** A regressão executa todas as 49 receitas e o ciclo fabricação/instalação/retirada/processamento do pneu sem ganho de material. Valida desmontagem de slot específico com condição individual, proteção contra falta de espaço, mira e remoção da geladeira física, persistência no save e recuperação de peças pelo HUD real em bancada e carcaça após extinguir o fogo. Importação, exportação PCK de 4.787.436 bytes e boot externo aprovados. Renderização, áudio e desempenho em hardware ainda pendentes.

## Histórico 0.10.5

Godot 4.8 stable, Linux headless: 1.079 verificações de regressão, 375 de veículos modulares, 169 de jornada e 78 de reintegração. **Total: 1.701 verificações sem falhas.** A regressão inclui a fabricação na montadora, retirada do chassi, prévia pelo inventário, confirmação física e validação do save. Testes modulares transferem motor, bateria, tanque, radiador e pneu preservando condição individual (inclusive 43,27%), bloqueiam duplicação e mochila cheia, completam o chassi e verificam partida/aceleração. Importação, exportação PCK de 4.785.724 bytes e boot externo aprovados. Renderização, contato da ferramenta e FPS em hardware ainda não avaliados.

## Histórico 0.10.4

Godot 4.8 stable, Linux headless: 1.049 verificações de regressão, 319 de veículos modulares, 169 de jornada e 78 de reintegração. **Total: 1.615 verificações sem falhas.** Regressão inclui clique no capô fechado, inspeção direta da bateria ausente, painel específico e retorno ao painel após a substituição. Testes modulares nos três modelos verificam volumes, cabos, motor ausente, fumaça e vazamentos, trincas, pneus, bocal do tanque e recuperação dos sinais. Importação, exportação PCK de 4.778.732 bytes e boot externo aprovados. Aparência final e FPS não verificados em hardware.

## Histórico 0.10.3

Godot 4.8 stable, Linux headless: 1.045 verificações de regressão, 274 de veículos modulares, 169 de jornada e 78 de reintegração. **Total: 1.566 verificações sem falhas.** A regressão verifica início sem consumo, câmera temporária, personagem durante o serviço, retorno da câmera, cancelamento atômico e resultado persistente. Teste modular verifica malha da ferramenta, movimento da mão, ausência de teletransporte e restauração de primeira pessoa. Importação, exportação PCK de 4.767.176 bytes e boot externo aprovados. Aparência final e precisão de contato não avaliadas em hardware.

## Histórico 0.10.2

Godot 4.8 stable, Linux headless: 1.041 verificações de regressão, 169 de jornada, 78 de reintegração e 269 de veículos modulares. **Total: 1.557 verificações sem falhas.** Cobertura adicional: cores pagas e persistentes, textura original imutável, detalhes preservados nos três modelos, capô e componentes, posição de encaixe, replay sem consumo, desgaste e carcaça carbonizada, validação de saves antigos/IDs inválidos. A primeira rodada identificou mutação da imagem compartilhada e foi corrigida por cópia antes de recolorir. Importação, exportação PCK de 4.757.716 bytes e boot externo aprovados. A aparência final, áudio e desempenho em hardware não foram validados.

## Histórico 0.10.1

Godot 4.8 stable, Linux headless: 1.036 verificações de regressão, 169 de jornada, 78 de reintegração e 197 de veículos modulares. **Total: 1.480 verificações sem falhas.** Testes abrangem diagnóstico, abas reais, reparo do motor, capô aberto, consumo exato dos materiais, bloqueio por condição/sem estoque, quatro melhorias, efeito real na aceleração, frenagem e consumo, ausência de roda, validação de save e melhoria restaurada em partida carregada. Importação, exportação PCK (4.744.512 bytes) e inicialização externa aprovadas. Aparência, clique físico e desempenho em hardware não testados.

## Histórico 0.10.0

Godot 4.8 stable, Linux headless: 1.031 verificações de regressão, 169 de jornada, 78 de reintegração e 163 de veículos modulares. **Total: 1.441 verificações sem falhas.** A regressão confirma dano real ao motorista, save queimando enquanto sentado, acesso ao porta-malas bloqueado, desembarque e uso do extintor via HUD. Testes modulares validam fogo contínuo, material carbonizado, temporizador, distância de dano, ausência de ferimento por corte, restauração visual, extinção natural e artificial. Exportação e boot PCK de 4.738.844 bytes aprovados. Aparência do fogo, som e FPS em hardware não verificados.

## Histórico 0.9.9

Godot 4.8 stable, Linux headless: 1.024 verificações de regressão, 169 de jornada, 78 de reintegração e 134 de veículos modulares. **Total: 1.405 verificações sem falhas.** Jornada recupera os seis ferros do doador em nove interações reais. Regressão verifica retirada e save parcial; testes modulares verificam reconstrução de peças ausentes, bloqueio por mochila cheia, economia original do ferro, carcaça explodida e painel de desmontagem final. PCK de 4.726.680 bytes exportado e inicializado. Renderização da explosão, áudio e FPS em hardware não verificados.

## Histórico 0.9.8

Godot 4.8 stable, Linux headless: 1.022 verificações de regressão, 161 de jornada, 78 de reintegração e 100 de veículos modulares. **Total: 1.361 sem falhas** nas rodadas finais. A primeira regressão detectou cobrança invertida da chapa de capô; corrigida e testada novamente. A validação modular inclui pivôs específicos dos modelos, malha deformada independente, desprendimento rígido, carcaça não recuperável como veículo, desmontagem final e campos opcionais do save. A regressão verifica material persistente no chão, retirada imediata do doador e reinstalação com custo. PCK de 4.720.224 bytes exportado e inicializado. Renderização, áudio e FPS em hardware não validados.

## Histórico 0.9.7

Godot 4.8 stable, Linux headless: 1.018 verificações de regressão, 161 de jornada, 78 de reintegração, 57 de modelos modulares. Total: **1.314 verificações sem falhas**. Os três GLBs foram instanciados, as peças verificadas, remoção e reposição de rodas/portas testadas; regressão confirma ausência física do carro doador após save/reload. PCK de 4.709.312 bytes exportado e inicializado. Prévias originais inspecionadas, mas renderização e FPS em hardware não foram testados.

## Histórico 0.9.6

Godot 4.8 stable, Linux headless. Regressão: 1.015 verificações; jornada: 161; reintegração: 78. **Total: 1.254 verificações, zero falhas.**

- Combinações exatas, falta de espaço e materiais, limite da grade manual, cobrança atômica, lote explícito e restauração da carga testados. A jornada usa callbacks de arraste (incluindo geração inválida), limpeza e clique; não é teste visual do mouse em hardware.
- A caminhada real mantém a recuperação finita, fundição de 4 sucatas, moldagem de 2 + 1 barras, fabricação de machado/enxada/semente, coleta e construção.
- Importação, boot, pacote PCK de 4.374.144 bytes e boot externo aprovados. Save v12 preservado. Windows e Android físicos não testados.

## Histórico 0.9.5

- Teste de reintegração: 78 verificações sem falhas, incluindo 12 modelos, cinco animações essenciais por modelo, política de comportamento, estado meteorológico da água, contato pelas quatro rodas e HUD. Não substitui inspeção visual, áudio ou FPS.
- Regressão: 1.001 verificações, zero falhas; jornada integrada: 143 verificações, zero falhas na rodada final. Total: 1.222 verificações. Importação e PCK de 4.365.536 bytes com boot externo headless aprovados.

## Histórico 0.9.4

Regressão: 1.001 verificações, zero falhas, incluindo seleção de carro próximo pela mira horizontal e entrada por clique esquerdo. Jornada ampliada: 143 verificações, zero falhas, com seleção de receita, colocação de cada insumo, alternância de peça por roda do mouse e confirmação por clique. Importação e PCK de 2.548.564 bytes com boot externo headless aprovados. Shader novo carregado pelo teste de jornada; aparência e desempenho não validados em renderização real.

## Histórico 0.9.3

Godot 4.8 stable, Linux headless. **Regressão: 1.000 verificações; jornada: 124 verificações; zero falhas no total.** O teste ampliado partiu de um mundo novo criado pelo menu e detectou a barreira física da oficina; a rampa resolveu a caminhada sem alterar posição por código de teste.

- Coleta de madeira e sucata por mira; oficina alcançada por movimento normal e rampa; fundição aguardada por 510 quadros físicos (8,5 s) sem avançar o relógio artificialmente; duas barras moldadas para machado e mais uma para enxada; ferramentas fabricadas e equipadas.
- Duas árvores cortadas, desgaste verificado, fundação construída com custo real; macieira plantada com semente recuperada de alimento. Crescimento positivo pelo relógio de repouso, não maturidade/colheita.
- Após 24 repousos: 1.482,68 s de relógio, 100 HP, 54,9 fome e 14,1 sede. Recarga confirma terreno, cultivo, inventário, ferramentas, sucata finita e fundição; falta de água impede repouso adicional.
- Exportação PCK de 2.547.980 bytes e boot externo headless aprovados. Logs finais de regressão, jornada, pacote e boot sem erros ou avisos.
- CI 49939348034 da 0.9.2 aprovou regressões, jornada, Windows, PCK e APK assinado (artefatos 17063637751, 17063204004 e 17063772893). Não equivale a instalação em hardware; assinatura é de teste e pode variar entre builds.

## Histórico 0.9.2

Godot 4.8 stable, Linux headless. **1.000 verificações de regressão e 77 de jornada, zero falhas na rodada final.** Save v12 preservado.

- Grade de altura equivalente ao avaliador canônico: todos os 15.129 pontos de cada um de seis setores, incluindo bordas, rio e locais; emendas e normais preservadas.
- Máscara de estradas: equivalência pixel a pixel em quatro setores, incluindo acessos particulares. Água compacta: todas as faces e UVs preservadas, setores secos sem superfície, redução de vértices.
- Benchmark 20 cargas: 79,66 ms geral, 103,65 ms frio, pico 124,85 ms, 7,69 ms quente. 3.542 vértices de água onde antes eram 45.387. Tempos headless, não FPS.
- Jornada desde criação pelo menu sem teleporte ou injeção de inventário, relógio ou necessidades: caminhada física, porta, alimentos e água por mira, consumo pelo HUD, 24 repousos de duas horas, 1.445,68 s de relógio (dois dias), 100 HP, 73,6 fome e 20,4 sede restantes, garrafas conservadas. Após reload, escassez bloqueou mais repouso. A jornada usa aceleração normal por dormir e execução fixed-fps, não playtest humano.
- O teste fixed-fps inicialmente exibiu aviso de recursos restantes na saída rápida. Encerramento explícito das vozes e espera real de 150 ms ao final da jornada eliminaram o aviso na rodada confirmada.
- Notificação de suspensão salva imediatamente e pausa mundo ativo; retorno pelo menu restaura inventário, relógio e coletas. Testada por callback de ciclo de vida, não por Android físico.
- Importação, boot, PCK de 2.542.892 bytes e boot externo headless aprovados.
- CI 49937604237: regressão e Windows aprovados, SDK instalado; Android interrompido porque ETC2/ASTC não estava habilitado. Configuração corrigida em 0.9.2. CI 49938837441 aprovou regressões, jornada, PCK e Windows; o APK foi exportado e assinado, mas a etapa estrita recusou o log por falta de ícone. Ícone provisório original integrado e importação/boot verificados; a CI 49939348034 confirmou os novos artefatos Windows e Android. Ainda não há validação de instalação, FPS ou jogabilidade em hardware.

## Histórico 0.9.1


Godot 4.8 stable, Linux headless. **986 verificações, zero falhas** na segunda execução após correção do cache. A primeira execução detectou duas falhas de reuso; o cache agora conserva o conjunto do setor ao descarregá-lo. Registros de jogo continuam no formato v12.

- Menu real: configurações, rejeição de semente inválida, criação de mundo pelo menu.
- Preferências: quatro presets, personalizado com limites e persistência, aplicação em mundo ativo e retorno à pausa.
- Toque: duas ações simultâneas, dois dedos sobre uma ação, liberação independente, arraste de câmera concomitante e liberação geral ao desativar o controle. Entradas e callbacks headless não substituem interação física.
- Streaming: telemetria e cache limitado, malha de colisão/terreno reaproveitada, continuidade da regressão de cinco dias (100 HP, 7 madeiras restantes).
- Benchmark independente: 20 cargas, média 87,95 ms, cinco hits, frio 114,20 ms, quente 9,22 ms, pico 129,07 ms. Não é FPS.
- CI 49937197705: regressão e PCK aprovados; EXE Windows x86_64 validado como PE32+ e artefato publicado. Android interrompido por ausência de sdkmanager no runner; workflow corrigido para provisionar o SDK de fonte oficial. A nova exportação deve ser confirmada pela CI. Nenhuma instalação ou avaliação em hardware foi feita localmente.

## Histórico 0.9.0


Godot 4.8 stable, Linux headless; lógica, física, cenas e callbacks reais dos controles. Não equivale a avaliação visual, auditiva ou de desempenho em dispositivo.

| Verificação | Resultado |
|---|---|
| tests/run_tests.gd | 966 verificações, 0 falhas |
| Regressão 0.0.5–0.6.0 (mundo, inventário, indústria, combate, equipamentos e salvamento) | Aprovada |
| Clima: reprodução determinística, chuva, umidade, vento, estação, alteração de neblina/iluminação | Aprovada |
| Abrigo: raycast sob telhado real, término de gotas no teto, quantidade limitada e interrupção em céu limpo | Aprovado |
| Fisiologia: molhar/secar, diferenças térmicas, sono/fadiga, oxigênio, dano por afogamento sem sangramento | Aprovada |
| Agachar/levantar: colisão/câmera reais; mergulho, submersão e retorno à superfície por entradas | Aprovados |
| Infectado: campo de visão, investigação sonora, perseguição/desistência, dano e derrota | Aprovados |
| Áudio: três camadas de ambiente, pool limitado, volumes separados; recursos importados | Aprovado tecnicamente; avaliação de audição pendente |
| Água: converter garrafa, consumo, custo de combustível, tempo, save de processo, bag cheia e conservação de recipientes | Aprovados |
| Coleta real na superfície por mira, cozinha 3D via F, retirada e consumo com retorno da garrafa | Aprovados |
| Construção: catálogo, prévia sem colisão, confirmação por mira, custos e rejeição de encaixes ocupados/personagem | Aprovada |
| Encaixe estrutural: pisos adjacentes, paredes, portas, janelas, suportes, cerca, portão, rampa, telhado que bloqueia chuva | Aprovado |
| Passagens: folha articulada, verificação do arco e colisão móvel | Aprovadas |
| Mobiliário: cama, bancada, baú, conteúdo protegido, rotação/desmontagem, restituição, integridade e reparo | Aprovado |
| Save v7 e migração v1–v6: construção, conteúdo e abertura por setor; gravação/leitura em JSON; cozinha ativa preservada | Aprovados |
| Agricultura: plantio, crescimento por relógio, irrigação e garrafa, adubo, colheita atômica, macieira perene e catchup regional | Aprovada |
| Solo e interface: preparação física por mira, desgaste da enxada, painel de sementes, irrigação, colheita e recarga de setor | Aprovados |
| Pesca: estoque finito, restauração, bloqueio por bag cheia; mira na margem, boia, tempo, retirada e desgaste | Aprovada |
| Cervo: cinco animações importadas, ataque por mira, carcaça, bloqueio por bag cheia, retirada e retorno | Aprovado |
| Cozinha de campo: preparo de peixe/carne, retirada sem perdas e compatibilidade de save | Aprovada |
| Ecossistema: corte reduz fertilidade local, registro persistente, regeneração e recuperação de estoque de pesca | Aprovado |
| Save v8, migração v7, campos inválidos rejeitados | Aprovados |
| Indústria 0.6: 34 receitas executadas, matérias térmicas restritas, capacidade, cancelamento, bag cheia, transferências incompatíveis | Aprovados |
| Oficina física, painel H, fundição de cobre, envio e molde, saída retirada pelo HUD | Aprovados |
| Seis máquinas construídas em terreno real, registro individual, proteção de lote e conteúdo | Aprovados |
| Save v9 e migração v8: produção persistente em JSON e streaming, validação de máquina órfã | Aprovados |
| Importação, inicialização, exportação PCK e boot do pacote externo | Aprovados |
| GitHub Actions da versão 0.2.1 | Aprovada: https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49892700812 |
| GitHub Actions da versão 0.3.0 | Aprovada: https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49895917349 |
| GitHub Actions da versão 0.4.0 | Aprovada: https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49897711289 |
| GitHub Actions da versão 0.5.0 | Aprovada: https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49899641043 |
| GitHub Actions da versão 0.6.0 | Aprovada: https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49903455198 |
| Automação: baú, esteiras, duto térmico, máquinas e lote contado; falta de energia, estoque cheio, item durável | Aprovados |
| Eletricidade: conexões, desligamento, geração, bateria, isolamento de redes, consumo e combustível | Aprovados |
| Hidráulica: bombeamento, chuva, reservatório, garrafas, transporte e irrigação com conservação | Aprovada (simulação) |
| Fábrica 3×3: construção física com 9 endpoints/dispositivos, mira no gerador, configuração pelos callbacks do HUD e produção real em estoque final | Aprovada |
| 12 dispositivos construíveis, bloqueio de remoção quando preenchidos | Aprovados |
| Save v10, migração v9, rejeição de referências órfãs e reload regional | Aprovados |
| GitHub Actions da versão 0.7.0 | Aprovada: https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49905444203 |
| Veículo: bateria recuperada por mira, combustível, painel H, substituição, reparo, desgaste e desmontagem finita | Aprovados |
| Quatro receitas adicionais de peças automotivas, com execução dos lotes nos testes de indústria | Aprovadas |
| Condução física com entrada WASD, freio, duas câmeras, faróis, colisão com parede e transição de setor | Aprovada |
| Porta-malas por slots, condição de ferramenta, transferência bilateral, módulo/capacidade, carga após streaming e reload | Aprovados |
| Caminhonete: instalação física de bancada/cama, painel real de fabricação e sono com avanço temporal | Aprovada |
| Save v11: migração v10, motorista e posição, estado mecânico e inventário; campos inválidos rejeitados; reload com motor desligado e saída segura | Aprovados |
| GitHub Actions da versão 0.8.0 | Aprovada: https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49907629235 |
| Sucessão: dispersão determinística, quatro estágios, maturidade, corte, cicatriz/fertilidade, recuperação, limites e streaming | Aprovada |
| Save v12; migração v11 e validação de nascimento futuro, posição, estado florestal | Aprovadas |
| Cinco dias virtuais acelerados: necessidades, cozinha, água com recipientes reutilizados, pesca renovável, repouso, estoque finito e estado integrado | Aprovados: HP 100, quatro águas consumidas, um peixe preparado, três repousos, sete madeiras restantes de dez |
| Geração regional otimizada: malha e emendas, transições físicas, métricas CPU headless | Aprovadas; 18 cargas, média 120,55 ms, pico 146,66 ms, 9 ativas |
| Benchmark independente de streaming | 20 cargas, média 130,79 ms, pico 174,24 ms, 9 ativas; não corresponde a FPS |
| GitHub Actions da versão 0.9.0 | Acompanhar execução do commit publicado |
| Windows/Android, FPS, qualidade visual/auditiva e gestos em hardware real | Pendentes |

Histórico 0.3.0: 290 verificações, 1 falha na comparação de slots JSON (números decimais versus inteiros canônicos). Após normalizar os slots antes da comparação, 290/0. Rodada final acrescentou o ciclo de água e passou 311/0.

Construção: primeira rodada 347/0, com aviso intermitente de referências ao encerrar. Repetição verbosa limpa. Rodada final com limpeza adicional e 43 verificações novas frente à 0.3.0: 354/0, sem erros de script, recursos retidos ou falhas. Pacote PCK de 1,9 MiB exportado e inicializado fora do projeto.

0.5.0: rodada inicial da agricultura 409/0. Rodada ampliada 431/1: cenário de teste exigia margem alta demais para a geometria de margem existente; corrigido o seletor de terreno de teste para localizar margem seca real. Rodada final 437/0, sem erros. Importação, inicialização, PCK 2,2 MiB e execução a partir de diretório externo aprovadas.

0.6.0: regressão com 505/0; rodada ampliada de indústria e integração 781/0. Importação, boot, exportação PCK de 2,3 MiB e inicialização externa aprovados; logs sem erros de script, falhas ou avisos.

0.7.0: erro inicial de inferência de tipo corrigido; duas rodadas de integração 808/1 por chave StringName na preparação dos materiais do teste de esteira (não era falha de colocação do jogo); correção e rodada completa 841/0. Importação final, inicialização, exportação PCK de 2,4 MiB e boot do pacote externo aprovados, sem erros/avisos nos logs finais.

0.8.0: regressão inicial 883/0; rodada ampliada interrompida por argumento de tipo incorreto no próprio teste de desgaste (910 verificações antes da interrupção). Corrigido para índice físico de slot. Rodada completa 939/0 sem erros/avisos. Importação, exportação de PCK de 2.520.836 bytes e boot externo aprovados.

0.9.0: primeira rodada 964/1 (a fixture incluía duas conservas, suficientes para não exigir pesca; ajustada para uma conserva). Segunda rodada 964/0. Otimização de malhas, seleção de célula de pesca realmente submersa e verificação do estado integrado: rodada final 966/0, sem erros de script ou falhas. Teste acelerado usa APIs reais com recursos iniciais definidos; não é partida inteira jogada por humano. Importação final, boot, PCK de 2.529.348 bytes e boot externo aprovados sem erros ou avisos.

Reproduzir com `godot --headless --path . --editor --import` e `godot --headless --path . -s tests/run_tests.gd`, ou `test.bat`. Saves e preferências isolados. Catálogo gerado com `tools/export_catalog.gd`.
