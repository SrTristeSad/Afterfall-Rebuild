# Desempenho

Renderer Compatibility, sem servidor e com modelos low-poly. Janela regional 3 × 3 (até 9 regiões após estabilização), com descarregamento de cenas distantes e carga gradual de vizinhos, uma região por quadro. Colisões de terreno e troncos limitadas às regiões carregadas; árvores e arbustos em MultiMesh, catálogo de malhas e material de vento compartilhados. Uma única iluminação, perfil global de alturas e armazenamento esparso de alterações. A produção inicial usa contadores, sem física por unidade de material.

A criação de cada região é síncrona; ainda pode causar picos de quadro. Falta medir tempo de geração, memória, FPS em hardware e avaliar alocação gradual mais fina/LOD. Metas continuam 60 FPS no PC de referência e 30 FPS no Doogee N20 Pro; headless confirma lógica e física, não as metas gráficas.
