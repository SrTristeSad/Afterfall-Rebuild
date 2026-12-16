# Testes — 0.2.0 (16/12/2026)

Godot 4.8 stable, Linux headless; lógica, física, cenas e callbacks reais dos controles. Não equivale a avaliação visual ou de desempenho em dispositivo.

| Verificação | Resultado |
|---|---|
| tests/run_tests.gd | 230 verificações, 0 falhas |
| Regressão das versões 0.0.5–0.1.1 (exploração, indústria, sobrevivência, armazenamento, mapa, streaming, salvamento) | Aprovada |
| Pilhas reais, divisão, fusão, troca, organização, transferência exata, overflow atômico | Aprovadas |
| Recipientes: disposição mesmo sem mudança de total, vazio e drops persistentes | Aprovados |
| Equipamento: expansão 12→20, retirada segura, proteção da mochila equipada, limpeza de mão sem item | Aprovados |
| Recuperação da mochila na propriedade rural por raycast, grade de 20 espaços, ancoragem no torso | Aprovados |
| Machado equipado e acessórios indevidos ocultos | Aprovados por estado das malhas |
| Atalhos: atribuição, consumo em tempo de jogo, equipar ferramenta | Aprovados |
| Drag-and-drop: payload/geração e callback entre slots e entre inventários; seleção de destino por toque | Aprovados por chamada dos controles reais; gesto físico não testado |
| Save v4, layout exato, descarregamento, migração v1/v2/v3, validação de slots e equipamento | Aprovados |
| Importação, exportação PCK e boot externo | Aprovados em execução final |
| GitHub Actions 0.1.1 | Aprovada: https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49888568809 |
| GitHub Actions 0.2.0 | Conferir execução do commit publicado |
| Windows/Android, FPS, teste de aparência do equipamento e gestos em aparelho | Pendentes |

Reproduzir com `godot --headless --path . --editor --import` e `godot --headless --path . -s tests/run_tests.gd`, ou `test.bat`. Saves isolados. Catálogo gerado com `tools/export_catalog.gd`.
