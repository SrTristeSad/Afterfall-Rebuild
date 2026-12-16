# Estado atual — 0.1.0

**Última implementação:** mundo procedural dividido em 81 regiões contínuas, com streaming e persistência regional, mantendo o ciclo jogável inicial. O documento AGENTS.md contém o prompt autoral original integralmente. Esta é a primeira pré-alfa, não o Alfa 1.

## Funcional
- Menu, nova semente, continuar e mundos separados.
- Sistema offline, terreno determinístico contínuo, rio, lago inicial, floresta, casas acessíveis, postos de recuperação, estradas e pontes. Nove regiões vizinhas ativas, com carga gradual.
- Movimento/corrida/pulo/natação superficial, animações do personagem e duas câmeras.
- HUD contextual PT-BR, bússola, mochila, necessidades, consumo e descanso básico.
- Recuperação finita de sucata; processamento com duração, molde sem perda em mochila cheia, fabricação de machado, coleta de madeira.
- Salvamento JSON v2 com migração de v1, autosave, gravação segura, backup, restauração de objetos cortados/coletados e processo industrial.
- Testes reais de execução headless e workflow CI configurado.

## Parcial
- Controles digitais de toque (não testados no aparelho).
- Inventário atômico por contagens, sem inventário físico visual completo.
- Ferimentos com módulo selecionado, sem combate.
- Estações fixas na oficina, somente ferro; sem colocação pelo jogador.

## Próxima tarefa
**0.1.1 — diversificar a exploração.** Ampliar os sítios por função (depósitos, oficinas, propriedades rurais), distribuição contextual de recursos e diversidade de relevo. Validar o acesso físico, evitar repetição excessiva, avaliar cena visualmente em Windows e executar a CI.

A geração regional é a fundação: cidades, fábricas, cavernas e os demais sítios previstos ainda não existem.

Depois, expandir catálogo, inventário, ameaças, construção, agricultura/ecossistema, indústria universal, automação e veículos, conforme ROADMAP.md/AGENTS.md.

## Decisões confirmadas
- Afterfall-Rebuild main; Dead Harvest exclusivamente como fonte de reaproveitamento.
- Godot 4/GDScript; single-player offline; Windows e Android; PT-BR.
- Sem mineração/jazidas/extrator de metal do solo. Sucata finita.
- Fornalha derrete; recicladora molda; automação opcional; estilo low-poly.
- Não publicar comercialmente nem mudar visibilidade sem aprovação.

## Decisões técnicas de balanceamento e apresentação (revisáveis)
- Regiões de 244 m, mundo finito de 2.196 × 2.196 m (81 regiões), janela 3 × 3, 12 slots de mochila, receita 1 madeira + até 4 sucatas, 8 s/lote.
- Oficina pré-existente para permitir ciclo jogável antes de construção.
- Paleta natural, formas das estações reaproveitadas, cabana de geometria própria.
- Compatibility renderer; Godot 4.8 disponível neste ambiente.
- Proposta: manter GDScript sem addons inicialmente e testar candidatos no marco necessário.

## Pendências
Ver KNOWN_ISSUES.md, TEST_REPORT.md e ASSET_SOURCES.md. Não alegar qualidade visual, FPS no PC/Android, build de plataforma ou execução CI sem evidência.
