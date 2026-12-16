# Limitações e próximos riscos

- Esta é uma pré-alfa de mundo regional, não o Alfa 1.
- Mundo finito de 81 regiões; variedade ampliada com cinco classes adicionais, porém arquitetura dos galpões compartilha estrutura e ainda requer diferenciação artística. Edifícios da origem mantêm posição fixa; ainda faltam bairros, indústrias, cavernas e mais biomas.
- Primeira variante de infectado e combate corpo a corpo disponíveis; ainda sem agricultura, pesca ou veículos dirigíveis.
- Inventário por pilhas físicas, drag-and-drop, equipamento e barra rápida funcionais. Condição, proteção e reparos iniciais disponíveis; faltam validade e maior variedade de equipamentos. A mão/torso escolhem automaticamente a unidade utilizável de melhor condição quando há várias do mesmo ID. O arraste foi validado por callbacks de controles, não por interação gráfica em dispositivo.
- Máquinas representam as receitas iniciais de ferro; não há sistema de energia, dutos ou esteiras.
- Corte de árvores e descanso são interações simplificadas; desgaste de ferramentas integrado, sem ciclo natural de reposição.
- IA usa cone/percepção sonora e desvios locais, sem caminho global em obstáculos complexos. Os parâmetros de combate/desgaste são provisórios e precisam de balanceamento; os infectados iniciais têm locais fixos e não reaparecem quando derrotados.
- Natação e mergulho funcionais; animações específicas ainda pendentes. Sonolência, exposição e clima são simulação simplificada; falta integração com agricultura, fraturas, infecção/intoxicação e alimentos perecíveis.
- Custo da geração síncrona de uma região por quadro ainda precisa de medição e otimização em hardware. Pontes e estradas iniciais não foram validadas com veículo.
- Arte e HUD precisam de validação com renderização real; câmera em primeira pessoa sem mãos e sem representação da ferramenta, sons ambiente/efeitos integrados, mas mix, qualidade visual e animações de interação ainda precisam de avaliação em hardware.
- Garrafas e água bruta ocupam pilhas independentes: beber exige espaço para preservar o recipiente; cozinha inicial é fixa e processa somente água. O tratamento é uma regra fictícia de jogo, não um procedimento real de potabilidade.
- Construção: primeira implementação horizontal, com encaixes dentro do setor, inclinação pequena e mobiliário centralizado. Sem segundo piso, telhado inclinado, escadas, destruição estrutural em cascata ou ataques dos infectados à base; peças dependentes ficam com 1 HP até liberarem sustentação. Limites e custos provisórios; avaliação visual e de toque pendente.
- Controles touch digitais implementados, não testados em dispositivo. APK e executável requerem templates/SDK externos.
- O teste legado terrain_022 pressupõe declives rasos também debaixo d'água; a profundidade introduzida depois quebra esse pressuposto. Testes novos distinguem superfície seca e água profunda.
