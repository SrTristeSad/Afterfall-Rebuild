# Desempenho

Renderer Compatibility, sem servidor e com modelos low-poly. Janela regional 3 × 3 (até 9 regiões após estabilização), com descarregamento de cenas distantes e carga gradual de vizinhos, uma região por quadro. Colisões de terreno e troncos limitadas às regiões carregadas; árvores e arbustos em MultiMesh, catálogo de malhas e material de vento compartilhados. Uma única iluminação, perfil global de alturas e armazenamento esparso de alterações. A produção inicial usa contadores, sem física por unidade de material.

Construção usa uma cena física por peça, com tábuas agrupadas por material e pivô (malhas estáticas agrupadas por peça), uma única prévia sem colisão e limite inicial de 160 peças por setor. Ainda falta perfil específico de grandes bases.

A criação de cada região é síncrona; ainda pode causar picos de quadro. Há telemetria do tempo de geração no headless; falta medir memória e FPS em hardware e avaliar alocação gradual mais fina/LOD. Metas continuam 60 FPS no PC de referência e 30 FPS no Doogee N20 Pro; headless confirma lógica e física, não as metas gráficas.

Cultivo e pesca usam dados regionais limitados (96 canteiros, 128 células de pesca) e malhas de cultivo compartilhadas por estágio. Evolução é discreta em passos de 30 s, revisão por setor a cada segundo, catchup histórico limitado a 480 passos. Um cervo ativo em cada um de seis setores específicos, IA atualizada apenas no setor focal e dentro de 55 m. GLB do cervo compactado para aproximadamente 628 KiB.

- 0.6: até 24 máquinas construídas por setor (mais duas fixas na origem); buffers agregados, produção verificada no passo regional de 1 s, sem física ou nós individuais para cada unidade de matéria-prima.

- 0.7: até 48 dispositivos de rede por região, passo 2 s e histórico limitado a 120 passos; componentes de cabos calculados uma vez por avanço e estoque agregado sem física por item. Conexões esquemáticas usam um MultiMesh por setor, atualizado quando a configuração muda.

- 0.8: frota de três registros globais, carros instanciados apenas em regiões carregadas; um veículo conduzido recebe física e desgaste por quadro, dois SpotLight3D quando os faróis estão ativos, três vozes de áudio reutilizadas. Sem física por peça ou por item de carga.

- 0.9: amostragem direta da grade para vértices/normais, índices de terreno pré-alocados e influência do rio calculada por linha. Mantém triangulação, alturas e normais de borda compartilhadas. Telemetria: `godot --headless --path . -s tools/benchmark_stream.gd` mede quantidade, média/pico do tempo de criação e setores ativos. A sucessão só é processada em mudança de dia, com até 32 árvores/setor e 6 dias de catchup; cicatrizes não adicionam colisores.

A suíte integrada do 0.9 mediu 18 cargas: média 120,55 ms, pico 146,66 ms (9 ativas). Benchmark independente: 20 cargas, média 130,79 ms, pico 174,24 ms (9 ativas). A rodada anterior às otimizações da malha, no mesmo ambiente mas sem controle rigoroso de carga, registrou média 141,64 ms e pico 160,87 ms. São tempos de construção CPU em headless, não medições de FPS; picos ainda exigem redução.
