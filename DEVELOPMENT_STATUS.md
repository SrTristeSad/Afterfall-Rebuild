# Estado atual — 0.2.0

**Última implementação:** inventário visual por espaços reais, pilhas independentes, arrastar/soltar e seleção por toque, equipamento de mão/mochila, barra rápida e migração de salvamentos. Mantidos todos os sistemas de mundo e armazenamento. O documento AGENTS.md contém o prompt autoral original integralmente. Esta é a primeira pré-alfa, não o Alfa 1.

## Funcional
- Menu, nova semente, continuar e mundos separados.
- Sistema offline, terreno determinístico contínuo, rio, lago inicial, floresta, casas acessíveis, postos de recuperação, estradas e pontes. Nove regiões vizinhas ativas, com carga gradual.
- Movimento/corrida/pulo/natação superficial, animações do personagem e duas câmeras.
- HUD contextual PT-BR, bússola, mochila, necessidades, consumo e descanso básico.
- Recuperação finita de sucata; processamento com duração, molde sem perda em mochila cheia, fabricação de machado, coleta de madeira.
- Salvamento JSON v4 com migração de v1/v2/v3, autosave, gravação segura, backup, restauração de objetos cortados/coletados e processo industrial.
- Depósitos de distribuição, oficinas mecânicas, propriedades rurais, postos médicos e mercearias adicionados sobre terreno existente, com rampas e recursos contextuais.
- Recipientes de 24 espaços (pilhas), transferência bilateral por quantidade, estoque vazio persistente, soltura de itens e recuperação em piso seco.
- Curativos +18 vida e −1 nível de sangramento; kit médico +50 e encerra sangramento. Mapa de setores visitados, com detalhes do local.
- Inventário visual com ícones reaproveitados, seleção, inspeção e peso informativo, divisão, fusão, troca interna, organização, transferência por destino entre recipientes e soltura exata.
- Machado equipado na mão (auto-equipado ao fabricar, para manter o fluxo original). Mochila de expedição recuperável em propriedade rural, capacidade 20 e proteção contra retirada indevida.
- Quatro atalhos configuráveis para ações de alimento, medicamento e ferramenta; disponibilidade e equipamento sincronizados.
- Correção de acessórios embutidos no Sam: apenas o machado equipado permanece visível; mochila ancorada ao torso.
- Testes reais de execução headless e workflow CI configurado.

## Parcial
- Controles digitais de toque (não testados no aparelho).
- Inventário por slots com compatibilidade de contagens; faltam durabilidade, equipamentos de proteção, reparos abrangentes e catálogo extenso. Modelo de mochila e ferramenta ainda precisam de avaliação visual.
- Ferimentos com módulo selecionado, sem combate.
- Estações fixas na oficina, somente ferro; sem colocação pelo jogador.

## Próxima tarefa
**Próximo: 0.2.1 / transição para 0.3.** Ampliar receitas e materiais contextualizados, preparar ferramentas/equipamentos de proteção e sua durabilidade; ligar ameaça, combate e ferimentos à saúde e à recuperação. Avaliar qualidade visual, desempenho e entradas em hardware; continuar expandindo o mundo.

A geração regional é a fundação: cidades extensas, fábricas, cavernas e agricultura ativa ainda não existem; a propriedade rural é um abrigo/estoque inicial, não uma fazenda funcional.

Depois, expandir catálogo, inventário, ameaças, construção, agricultura/ecossistema, indústria universal, automação e veículos, conforme ROADMAP.md/AGENTS.md.

## Decisões confirmadas
- Afterfall-Rebuild main; Dead Harvest exclusivamente como fonte de reaproveitamento.
- Godot 4/GDScript; single-player offline; Windows e Android; PT-BR.
- Sem mineração/jazidas/extrator de metal do solo. Sucata finita.
- Fornalha derrete; recicladora molda; automação opcional; estilo low-poly.
- Não publicar comercialmente nem mudar visibilidade sem aprovação.

## Decisões técnicas de balanceamento e apresentação (revisáveis)
- Regiões de 244 m, mundo finito de 2.196 × 2.196 m (81 regiões), janela 3 × 3, 12 slots padrão, 20 com mochila equipada, 24 por recipiente, até 128 pilhas soltas por região, receita 1 madeira + até 4 sucatas, 8 s/lote.
- Oficina pré-existente para permitir ciclo jogável antes de construção.
- Paleta natural, formas das estações reaproveitadas, cabana de geometria própria.
- Compatibility renderer; Godot 4.8 disponível neste ambiente.
- Proposta: manter GDScript sem addons inicialmente e testar candidatos no marco necessário.

## Pendências
Ver KNOWN_ISSUES.md, TEST_REPORT.md e ASSET_SOURCES.md. Não alegar qualidade visual, FPS no PC/Android, build de plataforma ou execução CI sem evidência.
