# Salvamento — formato 2

Um JSON por semente em `user://worlds`. Dados globais: semente, posição em coordenadas mundiais, tempo, necessidades, inventário e processo da fornalha. `regions` contém apenas alterações por chave de coordenada (ex.: `"0,0"`): IDs coletados/cortados e estado da porta. Independente de a região estar carregada.

O formato 1 é aceito e migrado automaticamente para a região `0,0`, preservando as alterações, o estoque e a posição existentes. Saves novos são formato 2; IDs locais repetidos em regiões distintas não colidem.

Salvar a cada 60 segundos de simulação, no menu Pausa e ao sair normalmente. Validação antes de gravar, arquivo temporário, rotação para .bak somente de cópia válida, fallback de leitura para backup. Validação de limites mundiais e coordenadas regionais. O mundo fechado não simula produção. Saves do Dead Harvest não são compatíveis.

O teste usa pasta exclusiva e descartável. Pendente: migrações futuras, vários mundos com a mesma semente, equipamentos individuais e estados futuros de construção/indústria/ecossistema.
