# Testes — 0.1.1 (16/12/2026)

Ambiente: Godot 4.8 stable, Linux, headless. Suíte executa lógica, física e integração real das cenas; não é avaliação visual ou de FPS.

| Verificação | Resultado |
|---|---|
| tests/run_tests.gd | 179 verificações aprovadas, 0 falhas |
| Regressão 0.1.0: movimento, câmera, coleta, consumo, fundição, machado, natação, terreno, streaming, persistência, backup | Aprovada |
| Seleção determinística dos cinco tipos adicionais de sítio e criação de seus recursos, camas e estação | Aprovada na semente de teste |
| Travessia da rampa e acesso ao interior do depósito com física real; raycast para caixa | Aprovada |
| Interface de armazenamento: retirar/guardar quantidades, rejeitar transferência inválida, esvaziar recipiente | Aprovada |
| Soltura em superfície física, rejeição de posição ocupada, recuperação por raycast, conservação de itens | Aprovada |
| Descarregar/recarregar setor e mundo com recipiente vazio e drops | Aprovados |
| Curativo/kit: cura e redução/remoção de sangramento, consumo atômico | Aprovados |
| Mapa: descoberta apenas em setor visitado, persistência, abertura/fechamento | Aprovados |
| Migração dos formatos 1 e 2, rejeição de registros inválidos | Aprovadas |
| Importação dos seis modelos adicionados, exportação PCK e boot fora da pasta do projeto | Aprovados |
| GitHub Actions da 0.1.0 | Aprovada: https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49886997803 |
| GitHub Actions da 0.1.1 | Conferir execução do commit publicado |
| Windows, Android, FPS, avaliação visual, circulação de veículos, drag-and-drop e teste longitudinal | Não executados |

Reproduzir com `godot --headless --path . --editor --import` e `godot --headless --path . -s tests/run_tests.gd`, ou `test.bat`. Suíte em pasta descartável. A auditoria do legado permanece em MIGRATION_REPORT.md.
