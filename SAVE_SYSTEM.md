# Salvamento — formato 5

Um JSON por semente em `user://worlds`. Dados globais: semente, posição em coordenadas mundiais, tempo, necessidades, processo da fornalha, setores visitados e inventário.

## Inventário e equipamentos
- `inventory_slots` é a lista de espaços físicos (12 padrão ou 20 com a mochila equipada); cada entrada é nula ou contém id e quantidade de uma pilha; ferramentas e coletes têm condição inteira 0–100, individual por slot.
- `inventory` continua como vista agregada de compatibilidade, validada contra a soma dos espaços. Quantidades ou equipamentos sem correspondência são rejeitados.
- `equipment` contém referência da mão, torso, mochila equipada e quatro atalhos. Nenhum equipamento duplica o item. A mochila em uso não pode ser removida sem desequipar e garantir capacidade suficiente.
- Recipientes regionais conservam totais em `containers` e a disposição exata em `container_slots`. Um recipiente esvaziado continua explicitamente vazio; reorganizações sem alteração de quantidade também são salvas.
- Drops em `drops` conservam item, quantidade e posição local e, para objeto durável, condição; recuperação remove o registro.

## Compatibilidade
Formatos 1, 2, 3 e 4 são lidos e migrados para 5: posições, estoques, portas, coletas, drops e descoberta preservados. O formato 4 mantém os espaços exatos e a mochila; objetos duráveis sem condição recebem condição máxima. Quantidades de formatos 1–3 são empilhadas deterministicamente em slots; machado possuído é equipado na mão e atribuído ao atalho 1, mantendo o uso anterior. Saves do Dead Harvest não são compatíveis. Infectado ferido/movido salva HP e posição local em `threat`; derrotado guarda ID em `collected`, sem reaparecimento.

Validação antes da gravação, temporário, rotação apenas de save válido e fallback de backup. Limite de leitura 8 MiB; 32 recipientes e 128 drops por região. Salvamento manual/auto a cada 60 segundos de simulação e ao voltar ao menu. Mundo fechado não simula produção; testes isolam seus saves.

Pendente: estados futuros de construção, ecossistema, veículos, máquinas individuais e recuperação parcial de registros inválidos.
