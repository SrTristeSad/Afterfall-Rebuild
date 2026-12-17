# Auditoria dos critérios de Alfa — marco 0.9.1

Fonte: AGENTS.md, seção 36. Esta tabela não altera o planejamento autoral. Trata-se de evidência por sistema, **não** de uma certificação de Alfa nem substitui uma partida completa. A versão 0.8 foi aprovada no GitHub; 0.9 teve 966 e 0.9.1 teve 986 verificações locais sem falhas. Ver TEST_REPORT.md.

| # | Critério | Situação / evidência |
|---|---|---|
| 1–2 | Menu e criação de mundo | Fluxo real aprovado. |
| 3–4 | Região procedural, entrar em edificações | Terreno, streaming, portas e edifícios físicos testados. |
| 5–6 | Encontrar alimentos/água, inventário/equipamentos | Coletas por mira, armazenamento, consumo e equipamento real testados. |
| 7 | Sobreviver vários dias | Cinco dias virtuais em cenário acelerado com comida, água, pesca, cozinha e repouso, sem reiniciar necessidades. Falta playtest manual contínuo. |
| 8 | Enfrentar/evitar ameaças | Infectado e furtividade testados; variedade futura. |
| 9–10 | Casa/abrigo e repouso | Construção física, abrigo, cama e relógio testados. |
| 11–13 | Alimentos, pesca/caça e árvores plantáveis | Plantio por mira, crescimento, macieira, pesca e cervo caçado testados. |
| 14 | Reprodução natural da vegetação | Reprodução autônoma, quatro estágios de maturação e persistência validados. |
| 15 | Degradação e recuperação ambiental | Representativo: corte reduz fertilidade, retarda regeneração e deixa toco/mancha de solo; recuperação visual e fertilidade testadas. Poluição/erosão futuras. |
| 16–20 | Desmontagem, sucata, fornalha, recicladora, componentes | Recuperação finita e cadeia industrial real testadas. |
| 21–24 | Máquinas, eletricidade, água e automação | Protótipo funcional integrado de fábrica construída, energia e hidráulica, produção final testada. |
| 25–26 | Recuperar/dirigir veículo e transportar recursos | Marco 0.8: coleta, serviço, direção, colisão, mudança de setor e porta-malas persistente testados. |
| 27–29 | Salvar, fechar, carregar alterações | Gravação/backup e reconstrução do mundo testados; veículo restaura motorista, carga e posição. Boot de PCK externo aprovado. |
| 30 | Sobrevivência sandbox contínua sem missões obrigatórias | Sem missões obrigatórias; cinco dias acelerados sobrevividos com consumo real e estado anterior preservado. Falta sessão jogada e balanceamento. |

## Portões restantes para Alfa
- Executar partida real de vários dias a partir do menu, com recursos finitos, construção, cultivo, indústria, automação, veículo e reload; testar situação de escassez.
- Telemetria CPU headless incorporada; reduzir picos de geração e medir quadro/memória/FPS em hardware, streaming e saves grandes.
- Perfis gráficos e entradas multi-toque implementados; cache de terreno e pipeline nativo adicionados. Validar controles e legibilidade, câmeras, animações, sons e desempenho no hardware-alvo (Windows/Android); confirmar artefatos de cada execução e instalação real.
- Corrigir regressões e reavaliar cada critério. Não declarar Alfa apenas por existência dos subsistemas.
