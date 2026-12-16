# Testes — 0.0.5 (16/12/2026)

Ambiente local: Godot 4.8 stable, Linux, modo headless. Testes de lógica, importação e física com execução real. Não representam medição de FPS nem validação visual/dispositivo.

| Verificação | Resultado |
|---|---|
| Importação dos modelos GLTF, GLB, FBX e texturas | Aprovada |
| Inicialização da cena/menu | Aprovada |
| tests/run_tests.gd | 93 verificações aprovadas, 0 falhas |
| Teste de movimento real, raycasts, porta, coleta, interface, consumo | Aprovado |
| Fundição temporizada, molde, overflow, conservação e receita de machado | Aprovado |
| Corte de árvore persistente, natação de superfície, terreno determinístico | Aprovado |
| Gravação, backup corrompido, novo carregamento e múltiplas sementes | Aprovado |
| Auditoria legado: compile_all_test.gd | 332 verificações de scripts, 0 falhas |
| Auditoria legado: movimento, ferimentos e vegetação | Aprovados |
| Auditoria legado: recycling_and_crafting_test.gd | 269 verificações, 0 falhas |
| Auditoria legado: terrain_022_test.gd | 224 falhas de declive em água profunda, nenhuma em terra seca; ver MIGRATION_REPORT |
| Pacote PCK | Gerado e inicializado pela engine fora do projeto |
| GitHub Actions | Configuração incluída; resultado remoto deve ser conferido |
| Windows / Android / FPS / qualidade visual | Não executados neste ambiente |

O teste principal isola a pasta de salvamento própria. Reproduzir com `godot --headless --path . --editor --import` e `godot --headless --path . -s tests/run_tests.gd`, ou `test.bat`.
