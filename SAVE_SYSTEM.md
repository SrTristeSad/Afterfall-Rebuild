# Salvamento — formato 4

Um JSON por semente em `user://worlds`. Dados globais: semente, posição em coordenadas mundiais, tempo, necessidades, processo da fornalha, setores visitados e inventário.

## Inventário e equipamentos
- `inventory_slots` é a lista de espaços físicos (12 padrão ou 20 com a mochila equipada); cada entrada é nula ou contém id e quantidade de uma pilha.
- `inventory` continua como vista agregada de compatibilidade, validada contra a soma dos espaços. Quantidades ou equipamentos sem correspondência são rejeitados.
- `equipment` contém referência da mão, mochila equipada e quatro atalhos. Nenhum equipamento duplica o item. A mochila em uso não pode ser removida sem desequipar e garantir capacidade suficiente.
- Recipientes regionais conservam totais em `containers` e a disposição exata em `container_slots`. Um recipiente esvaziado continua explicitamente vazio; reorganizações sem alteração de quantidade também são salvas.
- Drops em `drops` conservam item, quantidade e posição local; recuperação remove o registro.

## Compatibilidade
Formatos 1, 2 e 3 são lidos e migrados para 4: posições, estoques, portas, coletas, drops e descoberta preservados. Quantidades legadas são empilhadas deterministicamente em slots; machado possuído é equipado na mão e atribuído ao atalho 1, mantendo o uso anterior. Saves do Dead Harvest não são compatíveis.

Validação antes da gravação, temporário, rotação apenas de save válido e fallback de backup. Limite de leitura 8 MiB; 32 recipientes e 128 drops por região. Salvamento manual/auto a cada 60 segundos de simulação e ao voltar ao menu. Mundo fechado não simula produção; testes isolam seus saves.

Pendente: estados futuros de construção, ecossistema, veículos, máquinas individuais e recuperação parcial de registros inválidos.
