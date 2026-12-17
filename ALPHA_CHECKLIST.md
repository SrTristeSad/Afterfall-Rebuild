# Auditoria dos critérios de Alfa — marco 0.10.10

Fonte: AGENTS.md, seção 36. Esta tabela não altera o planejamento autoral. Trata-se de evidência por sistema, **não** de uma certificação de Alfa nem substitui uma partida completa. A versão 0.8 foi aprovada no GitHub; 0.9 teve 966 e 0.9.1 teve 986 e 0.9.2 teve 1.077 verificações locais (regressão e jornada) sem falhas. Na 0.9.3, 1.124 verificações locais sem falhas; a jornada foi ampliada para indústria, corte, construção e plantio. Na 0.9.4 foram realizadas 1.144 verificações sem falhas, mas feedback autoral identificou deficiências de jogabilidade que impedem declarar Alfa. Na 0.9.5: 1.222 verificações sem falhas, incluindo os recursos recuperados. Na 0.9.6: 1.254 verificações sem falhas, incluindo grade livre, lotes e jornada. Na 0.9.7: 1.314 verificações sem falhas, incluindo os novos modelos modulares. Na 0.9.8: 1.361 verificações sem falhas, incluindo danos e desmontagem física. Na 0.9.9: 1.405 verificações sem falhas, incluindo desmontagem gradual e carcaças. Na 0.10.0: 1.441 verificações sem falhas, incluindo ciclo de fogo e extintor. Na 0.10.1: 1.480 verificações sem falhas, incluindo manutenção, melhorias e persistência. Na 0.10.2: 1.557 verificações sem falhas, incluindo personalização e visualização de instalação. Na 0.10.3: 1.566 verificações sem falhas, incluindo serviço visual e cancelamento. Na 0.10.4: 1.615 verificações sem falhas, incluindo inspeção contextual e sinais de defeitos. Na 0.10.5: 1.701 verificações sem falhas, incluindo transplante e montagem de chassi. Na 0.10.6: 1.805 verificações sem falhas, incluindo reciclagem e recuperação de objetos. Na 0.10.7: 1.904 verificações sem falhas, incluindo desmontagem progressiva e save parcial. Na 0.10.8: 2.157 verificações sem falhas, incluindo visual das seis máquinas e materiais das 49 receitas. Na 0.10.9: 2.249 verificações sem falhas, incluindo estações com compartimentos, retirada explícita, migração de estoques e jornada com a nova interface. Na 0.10.10: 2.270 verificações sem falhas, incluindo HUD a pé e de condução recuperado do legado. Ver TEST_REPORT.md.

| # | Critério | Situação / evidência |
|---|---|---|
| 1–2 | Menu e criação de mundo | Fluxo real aprovado. |
| 3–4 | Região procedural, entrar em edificações | Terreno, streaming, portas e edifícios físicos testados. |
| 5–6 | Encontrar alimentos/água, inventário/equipamentos | Coletas por mira, armazenamento, consumo e equipamento real testados. |
| 7 | Sobreviver vários dias | Cinco dias em cenário acelerado de integração; jornada nova de dois dias desde o menu com deslocamento, coletas, descanso, consumo e reload sem fixture. Falta playtest manual contínuo. |
| 8 | Enfrentar/evitar ameaças | Infectado e furtividade testados; variedade futura. |
| 9–10 | Casa/abrigo e repouso | Construção física, abrigo, cama e relógio testados. |
| 11–13 | Alimentos, pesca/caça e árvores plantáveis | Plantio por mira, crescimento, macieira, pesca e cervo caçado testados. |
| 14 | Reprodução natural da vegetação | Reprodução autônoma, quatro estágios de maturação e persistência validados. |
| 15 | Degradação e recuperação ambiental | Representativo: corte reduz fertilidade, retarda regeneração e deixa toco/mancha de solo; recuperação visual e fertilidade testadas. Poluição/erosão futuras. |
| 16–20 | Desmontagem, sucata, fornalha, recicladora, componentes | Recuperação finita e cadeia industrial real testadas. |
| 21–24 | Máquinas, eletricidade, água e automação | Protótipo funcional integrado de fábrica construída, energia e hidráulica, produção final testada. |
| 25–26 | Recuperar/dirigir veículo e transportar recursos | Marcos 0.8–0.10.1: coleta, serviço, direção, colisão, mudança de setor, porta-malas, desmontagem, incêndio, diagnóstico e melhorias mecânicas persistentes testados. |
| 27–29 | Salvar, fechar, carregar alterações | Gravação/backup, suspensão do aplicativo, retorno ao menu e continuar testados; veículo restaura motorista, carga e posição. Boot de PCK externo aprovado. |
| 30 | Sobrevivência sandbox contínua sem missões obrigatórias | Sem missões obrigatórias; jornada de dois dias por entradas e descanso, falta de água bloqueia repouso. Cinco dias integrados com fixtures; falta jornada completa sem fixtures e balanceamento em hardware. |

## Portões restantes para Alfa
- Jornada de dois dias desde o menu e escassez validadas sem fixtures; indústria, fundação e cultivo inicial agora integrados à mesma trajetória. Ampliar para automação, colheita madura e veículo sem injeção de recursos. Jogar em hardware.
- Telemetria CPU headless incorporada; reduzir picos de geração e medir quadro/memória/FPS em hardware, streaming e saves grandes.
- Perfis gráficos e entradas multi-toque implementados; cache de terreno e pipeline nativo adicionados. Validar controles e legibilidade, câmeras, animações, sons e desempenho no hardware-alvo (Windows/Android); CI 0.9.2 aprovou Windows e APK assinado; confirmar artefatos de cada nova execução e instalação real.
- Corrigir regressões e reavaliar cada critério. Não declarar Alfa apenas por existência dos subsistemas.
