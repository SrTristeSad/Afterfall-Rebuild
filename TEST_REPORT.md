# Testes — 0.3.0 (16/12/2026)

Godot 4.8 stable, Linux headless; lógica, física, cenas e callbacks reais dos controles. Não equivale a avaliação visual, auditiva ou de desempenho em dispositivo.

| Verificação | Resultado |
|---|---|
| tests/run_tests.gd | 311 verificações, 0 falhas |
| Regressão 0.0.5–0.2.1 (mundo, inventário, indústria, combate, equipamentos e salvamento) | Aprovada |
| Clima: reprodução determinística, chuva, umidade, vento, estação, alteração de neblina/iluminação | Aprovada |
| Abrigo: raycast sob telhado real, término de gotas no teto, quantidade limitada e interrupção em céu limpo | Aprovado |
| Fisiologia: molhar/secar, diferenças térmicas, sono/fadiga, oxigênio, dano por afogamento sem sangramento | Aprovada |
| Agachar/levantar: colisão/câmera reais; mergulho, submersão e retorno à superfície por entradas | Aprovados |
| Infectado: campo de visão, investigação sonora, perseguição/desistência, dano e derrota | Aprovados |
| Áudio: três camadas de ambiente, pool limitado, volumes separados; recursos importados | Aprovado tecnicamente; avaliação de audição pendente |
| Água: converter garrafa, consumo, custo de combustível, tempo, save de processo, bag cheia e conservação de recipientes | Aprovados |
| Coleta real na superfície por mira, cozinha 3D via F, retirada e consumo com retorno da garrafa | Aprovados |
| Save v6 e migração v1–v5: slots/equipamento durável normalizados, condições novas e cozinha | Aprovados |
| Importação, inicialização, exportação PCK e boot do pacote externo | Aprovados |
| GitHub Actions da versão 0.2.1 | Aprovada: https://github.com/SrTristeSad/Afterfall-Rebuild/actions/runs/49892700812 |
| GitHub Actions da versão 0.3.0 | Conferir execução do commit publicado |
| Windows/Android, FPS, qualidade visual/auditiva e gestos em hardware real | Pendentes |

Primeira rodada: 290 verificações, 1 falha na comparação de slots JSON (números decimais versus inteiros canônicos). Após normalizar os slots antes da comparação, 290/0. Rodada final acrescentou o ciclo de água e passou 311/0.

Reproduzir com `godot --headless --path . --editor --import` e `godot --headless --path . -s tests/run_tests.gd`, ou `test.bat`. Saves e preferências isolados. Catálogo gerado com `tools/export_catalog.gd`.
