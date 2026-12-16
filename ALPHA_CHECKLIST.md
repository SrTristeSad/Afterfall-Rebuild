# Auditoria dos critérios de Alfa — marco 0.8.0

Fonte: AGENTS.md, seção 36. Esta tabela não altera o planejamento autoral. Trata-se de evidência por sistema, **não** de uma certificação de Alfa nem substitui uma partida completa. A última suíte local executou 939 verificações sem falhas.

| # | Critério | Situação / evidência |
|---|---|---|
| 1–2 | Menu e criação de mundo | Fluxo real aprovado. |
| 3–4 | Região procedural, entrar em edificações | Terreno, streaming, portas e edifícios físicos testados. |
| 5–6 | Encontrar alimentos/água, inventário/equipamentos | Coletas por mira, armazenamento, consumo e equipamento real testados. |
| 7 | Sobreviver vários dias | Necessidades e relógio funcionam; falta teste de partida integrada de vários dias. |
| 8 | Enfrentar/evitar ameaças | Infectado e furtividade testados; variedade futura. |
| 9–10 | Casa/abrigo e repouso | Construção física, abrigo, cama e relógio testados. |
| 11–13 | Alimentos, pesca/caça e árvores plantáveis | Plantio por mira, crescimento, macieira, pesca e cervo caçado testados. |
| 14 | Reprodução natural da vegetação | Parcial: regeneração de árvores cortadas, sem dispersão natural ou expansão populacional autônoma. |
| 15 | Degradação e recuperação ambiental | Parcial: corte reduz fertilidade, retarda regeneração; composto melhora solo. Visual, poluição e erosão pendentes. |
| 16–20 | Desmontagem, sucata, fornalha, recicladora, componentes | Recuperação finita e cadeia industrial real testadas. |
| 21–24 | Máquinas, eletricidade, água e automação | Protótipo funcional integrado de fábrica construída, energia e hidráulica, produção final testada. |
| 25–26 | Recuperar/dirigir veículo e transportar recursos | Novo nesta versão: coleta, serviço, direção, colisão, mudança de setor e porta-malas persistente testados. |
| 27–29 | Salvar, fechar, carregar alterações | Gravação/backup e reconstrução do mundo testados; veículo restaura motorista, carga e posição. Boot de PCK externo aprovado. |
| 30 | Sobrevivência sandbox contínua sem missões obrigatórias | Sem missões obrigatórias; validar em sessão longa e balanceamento real. |

## Portões para 0.9 e Alfa
- Completar reprodução natural representativa, não apenas reposição da árvore cortada; integrar degradação e recuperação ao estado visual.
- Executar sessão integrada de vários dias com recursos finitos, construção, cultivo, indústria, automação, veículo e reload; testar situação de falta de recursos/combustível.
- Medir geração regional, tempo de quadro, memória e estabilidade de streaming e saves extensos.
- Validar controles e legibilidade, câmeras, animações, sons e desempenho no hardware-alvo (Windows/Android); preparar exportações instaláveis.
- Corrigir regressões e reavaliar cada critério. Não declarar Alfa apenas por existência dos subsistemas.
