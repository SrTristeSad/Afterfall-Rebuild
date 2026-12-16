# Salvamento

Formato JSON v1, um arquivo por semente em `user://worlds`. Registra semente, posição, tempo, necessidades, inventário, objetos consumidos, árvores removidas, porta e estoque/processo da fornalha. Salvar a cada 60 segundos de simulação, no menu Pausa e ao sair normalmente.

Validação antes da gravação, escrita em arquivo temporário, rotação para .bak apenas de cópia válida, fallback de leitura para backup. O mundo fechado não simula produção. O save anterior do Dead Harvest não é carregado (projeto e esquema diferentes).

Os testes usam pasta exclusiva e descartável; não modificam os mundos do jogador. Pendente: formato regional incremental, migrações futuras, vários mundos com a mesma semente, equipamentos individuais.
