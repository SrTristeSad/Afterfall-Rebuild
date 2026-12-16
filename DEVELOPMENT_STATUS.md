# Estado atual — 0.1.1

**Última implementação:** cinco classes adicionais de locais, recipientes persistentes com saque finito, transferência por quantidade, itens soltos recuperáveis, tratamento e mapa de exploração. Mantidos os 81 setores e a cadeia inicial. O documento AGENTS.md contém o prompt autoral original integralmente. Esta é a primeira pré-alfa, não o Alfa 1.

## Funcional
- Menu, nova semente, continuar e mundos separados.
- Sistema offline, terreno determinístico contínuo, rio, lago inicial, floresta, casas acessíveis, postos de recuperação, estradas e pontes. Nove regiões vizinhas ativas, com carga gradual.
- Movimento/corrida/pulo/natação superficial, animações do personagem e duas câmeras.
- HUD contextual PT-BR, bússola, mochila, necessidades, consumo e descanso básico.
- Recuperação finita de sucata; processamento com duração, molde sem perda em mochila cheia, fabricação de machado, coleta de madeira.
- Salvamento JSON v3 com migração de v1/v2, autosave, gravação segura, backup, restauração de objetos cortados/coletados e processo industrial.
- Depósitos de distribuição, oficinas mecânicas, propriedades rurais, postos médicos e mercearias adicionados sobre terreno existente, com rampas e recursos contextuais.
- Recipientes de 24 espaços (pilhas), transferência bilateral por quantidade, estoque vazio persistente, soltura de itens e recuperação em piso seco.
- Curativos +18 vida e −1 nível de sangramento; kit médico +50 e encerra sangramento. Mapa de setores visitados, com detalhes do local.
- Testes reais de execução headless e workflow CI configurado.

## Parcial
- Controles digitais de toque (não testados no aparelho).
- Inventário atômico por contagens e recipientes, UI de quantidade; arrastar, equipamentos, pilhas físicas independentes e barra rápida ainda pendentes.
- Ferimentos com módulo selecionado, sem combate.
- Estações fixas na oficina, somente ferro; sem colocação pelo jogador.

## Próxima tarefa
**Próximo: 0.2 — inventário e interações.** Evoluir pilhas, equipamentos, arrastar/soltar, barra rápida e catálogo orientado por ações. Preparar a saúde e as ameaças para 0.3, aproveitando os locais e recipientes concretos. Avaliar qualidade visual, desempenho e entradas em hardware; continuar expandindo mundo (cidades, fábricas, cavernas) durante os marcos pertinentes.

A geração regional é a fundação: cidades extensas, fábricas, cavernas e agricultura ativa ainda não existem; a propriedade rural é um abrigo/estoque inicial, não uma fazenda funcional.

Depois, expandir catálogo, inventário, ameaças, construção, agricultura/ecossistema, indústria universal, automação e veículos, conforme ROADMAP.md/AGENTS.md.

## Decisões confirmadas
- Afterfall-Rebuild main; Dead Harvest exclusivamente como fonte de reaproveitamento.
- Godot 4/GDScript; single-player offline; Windows e Android; PT-BR.
- Sem mineração/jazidas/extrator de metal do solo. Sucata finita.
- Fornalha derrete; recicladora molda; automação opcional; estilo low-poly.
- Não publicar comercialmente nem mudar visibilidade sem aprovação.

## Decisões técnicas de balanceamento e apresentação (revisáveis)
- Regiões de 244 m, mundo finito de 2.196 × 2.196 m (81 regiões), janela 3 × 3, 12 slots de mochila, 24 por recipiente, até 128 pilhas soltas por região, receita 1 madeira + até 4 sucatas, 8 s/lote.
- Oficina pré-existente para permitir ciclo jogável antes de construção.
- Paleta natural, formas das estações reaproveitadas, cabana de geometria própria.
- Compatibility renderer; Godot 4.8 disponível neste ambiente.
- Proposta: manter GDScript sem addons inicialmente e testar candidatos no marco necessário.

## Pendências
Ver KNOWN_ISSUES.md, TEST_REPORT.md e ASSET_SOURCES.md. Não alegar qualidade visual, FPS no PC/Android, build de plataforma ou execução CI sem evidência.
