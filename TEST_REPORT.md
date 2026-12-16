# Testes — 0.2.1 (16/12/2026)

Godot 4.8 stable, Linux headless; lógica, física, cenas e callbacks reais dos controles. Não equivale a avaliação visual ou de desempenho em dispositivo.

| Verificação | Resultado |
|---|---|
| tests/run_tests.gd | 264 verificações, 0 falhas |
| Regressão 0.0.5–0.2.0 (exploração, indústria, sobrevivência, armazenamento, mapa, streaming, inventário e salvamento) | Aprovada |
| Bancada: painel interativo, fabricação, conservação de insumos, reparação e desmontagem | Aprovados |
| Durabilidade: quebra, preservação na transferência agregada e exata, movimento, organização, validação e registro de drop | Aprovados |
| Colete: proteção antes do sangramento, desgaste, quebra e tratamento com curativo fabricado | Aprovados |
| Infectado: importação das cinco animações, aquisição visual, perda do alvo, contato real, sangramento e ataque sob mira | Aprovados |
| Persistência: estado ferido serializável e infectado derrotado removido permanentemente; formato 5 e migração v1–v4, layout exato, mochila e condição legado | Aprovados |
| Importação, inicialização, exportação PCK e boot do pacote externo | Aprovados |
| GitHub Actions da versão 0.2.0 | Aprovada: https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49890941771 |
| GitHub Actions da versão 0.2.1 | Conferir execução do commit publicado |
| Windows/Android, FPS, aparência, animação e gestos em hardware real | Pendentes |

Reproduzir com `godot --headless --path . --editor --import` e `godot --headless --path . -s tests/run_tests.gd`, ou `test.bat`. Saves isolados. Catálogo gerado com `tools/export_catalog.gd`.
