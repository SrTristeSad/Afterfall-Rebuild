# Salvamento — formato 3

Um JSON por semente em `user://worlds`. Dados globais: semente, posição em coordenadas mundiais, tempo, necessidades, inventário e processo da fornalha. `visited` registra setores efetivamente visitados e o tipo de sítio secundário. `regions` contém somente alterações por chave de coordenada (ex.: `"0,0"`): IDs coletados/cortados, estado da porta, recipientes alterados e itens soltos.

Recipientes inicializam com estoque determinístico; um recipiente esvaziado grava explicitamente `{}`, impedindo reposição indevida. Cada drop registra item, quantidade e posição local; recuperação remove o registro em vez de adicionar um ID a coletados, permitindo reutilização segura do ID. Máximo de 32 recipientes e 128 drops por região no esquema. O limite de leitura é 8 MiB; campos e dimensões são validados.

Os saves de formato 1 e 2 são aceitos e migrados automaticamente, preservando estoque, posição, portas e coletas existentes. Os mapas legados não guardavam setores visitados; apenas os setores alterados/atuais podem ser inferidos. Novos arquivos são formato 3. Saves do Dead Harvest não são compatíveis.

Salvar a cada 60 segundos de simulação, no menu Pausa e ao sair normalmente. Validação antes de gravar, arquivo temporário, rotação para .bak somente de cópia válida e fallback. O mundo fechado não simula produção. Testes usam pasta descartável.

Pendente: inventários com equipamentos individuais, construções, máquinas separadas, ecossistema, recuperação parcial de registros inválidos e múltiplos mundos com a mesma semente.
