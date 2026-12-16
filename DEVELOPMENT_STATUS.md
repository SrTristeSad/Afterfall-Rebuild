# Estado atual — 0.0.5

**Última implementação:** primeira região jogável, com ciclo completo de exploração, coleta, sobrevivência simples, reciclagem, fabricação e corte de árvores. O documento AGENTS.md contém o prompt autoral original integralmente. Esta é a primeira pré-alfa, não o Alfa 1.

## Funcional
- Menu, nova semente, continuar e mundos separados.
- Sistema offline, terreno determinístico, floresta, casa com porta e interior, oficina e carro estático.
- Movimento/corrida/pulo/natação superficial, animações do personagem e duas câmeras.
- HUD contextual PT-BR, bússola, mochila, necessidades, consumo e descanso básico.
- Recuperação finita de sucata; processamento com duração, molde sem perda em mochila cheia, fabricação de machado, coleta de madeira.
- Salvamento JSON v1, autosave, gravação segura, backup, restauração de objetos cortados/coletados e processo industrial.
- Testes reais de execução headless e workflow CI configurado.

## Parcial
- Controles digitais de toque (não testados no aparelho).
- Inventário atômico por contagens, sem inventário físico visual completo.
- Ferimentos com módulo selecionado, sem combate.
- Estações fixas na oficina, somente ferro; sem colocação pelo jogador.

## Próxima tarefa
**0.1.0 — regiões e streaming.** Separar definição de terreno em coordenadas regionais e preservar IDs. Construir novos sítios com estradas conectadas e ocupação estável. Usar testes para continuidade do terreno e descarregamento/recarregamento sem duplicação. Antes de ampliar arte, avaliar cena visualmente em Windows e executar a CI.

Depois, expandir catálogo, inventário, ameaças, construção, agricultura/ecossistema, indústria universal, automação e veículos, conforme ROADMAP.md/AGENTS.md.

## Decisões confirmadas
- Afterfall-Rebuild main; Dead Harvest exclusivamente como fonte de reaproveitamento.
- Godot 4/GDScript; single-player offline; Windows e Android; PT-BR.
- Sem mineração/jazidas/extrator de metal do solo. Sucata finita.
- Fornalha derrete; recicladora molda; automação opcional; estilo low-poly.
- Não publicar comercialmente nem mudar visibilidade sem aprovação.

## Decisões técnicas de balanceamento e apresentação (revisáveis)
- Região inicial 244 m, 12 slots de mochila, receita 1 madeira + até 4 sucatas, 8 s/lote.
- Oficina pré-existente para permitir ciclo jogável antes de construção.
- Paleta natural, formas das estações reaproveitadas, cabana de geometria própria.
- Compatibility renderer; Godot 4.8 disponível neste ambiente.
- Proposta: manter GDScript sem addons inicialmente e testar candidatos no marco necessário.

## Pendências
Ver KNOWN_ISSUES.md, TEST_REPORT.md e ASSET_SOURCES.md. Não alegar qualidade visual, FPS no PC/Android, build de plataforma ou execução CI sem evidência.
