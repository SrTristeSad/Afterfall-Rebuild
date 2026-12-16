# Testes — 0.1.0 (16/12/2026)

Ambiente: Godot 4.8 stable, Linux, headless. Suíte executa lógica, física e integração real das cenas, sem renderização de jogo.

| Verificação | Resultado |
|---|---|
| tests/run_tests.gd | 124 verificações aprovadas, 0 falhas |
| Movimento, câmera, interações, consumo, fundição, receita, corte e natação em águas abertas | Aprovados |
| Geração regional determinística, mudança de semente, três bordas de terreno exatamente coincidentes e normais de borda | Aprovados |
| Travessia real de região e continuidade de colisão | Aprovadas |
| Janela de nove regiões, descarregamento, recarga e posição global restaurada | Aprovados |
| Porta e coleta na casa vizinha, IDs locais independentes, estado mantido após descarregamento e reload completo | Aprovados |
| Formato 2, migração do arquivo v1, limite de coordenadas e recuperação por backup | Aprovados |
| Importação e pacote PCK | Exportado e inicializado fora do projeto |
| GitHub Actions da 0.0.5 | Aprovada: https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49885501921 |
| GitHub Actions da 0.1.0 | Conferir execução do commit publicado |
| Windows, Android, FPS, avaliação visual e circulação de veículos | Não executados neste ambiente |

Reproduzir com `godot --headless --path . --editor --import` e `godot --headless --path . -s tests/run_tests.gd`, ou `test.bat`. O teste principal usa pasta de salvamento isolada e descartável. A auditoria do legado permanece em MIGRATION_REPORT.md.
