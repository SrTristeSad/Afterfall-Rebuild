# Limitações e próximos riscos

- Esta é uma pré-alfa de mundo regional, não o Alfa 1.
- Mundo finito de 81 regiões; variedade ampliada com cinco classes adicionais, porém arquitetura dos galpões compartilha estrutura e ainda requer diferenciação artística. Edifícios da origem mantêm posição fixa; ainda faltam bairros, indústrias, cavernas e mais biomas.
- Sem zumbis, combate, agricultura, pesca, clima completo, construção livre ou veículos dirigíveis.
- Inventário básico de quantidades com pilhas; recipientes e soltura persistente em piso seco estão funcionais; faltam drag-and-drop, equipamentos por slot, itens individualizados e barra rápida.
- Máquinas representam as receitas iniciais de ferro; não há sistema de energia, dutos ou esteiras.
- Corte de árvores e descanso são interações simplificadas; ferramentas ainda sem durabilidade, sem ciclo natural de reposição.
- A natação é de superfície; animações específicas e mergulho pendentes.
- Custo da geração síncrona de uma região por quadro ainda precisa de medição e otimização em hardware. Pontes e estradas iniciais não foram validadas com veículo.
- Arte e HUD precisam de validação com renderização real; câmera em primeira pessoa sem mãos, áudios e animações de interação pendentes.
- Controles touch digitais implementados, não testados em dispositivo. APK e executável requerem templates/SDK externos.
- O teste legado terrain_022 pressupõe declives rasos também debaixo d'água; a profundidade introduzida depois quebra esse pressuposto. Testes novos distinguem superfície seca e água profunda.
