# Geração de mundo — 0.1.0

## Estrutura
- Mundo finito 9 × 9: 81 regiões de 244 × 244 m, grade de altura de 2 m. Extensão total: 2.196 × 2.196 m (≈ 4,82 km²). Bordas físicas somente no perímetro.
- Semente global + coordenada determinam terreno, sítio e recursos. A origem preserva seu terreno, casa, oficina, carro, semente e IDs anteriores. Algumas árvores na origem cedem espaço a novas estradas.
- Campo contínuo de altura em coordenadas globais, com transição de 40 m a partir do terreno legado; os vértices e normais de bordas são compartilhados. Colisão segue a mesma triangulação.
- Rio inicial estendido no eixo norte/sul; lago inicial conservado. Estradas cruzam fronteiras e dão acesso aos locais, com pontes nos trechos molhados detectados da via leste/oeste.
- Sítios vizinhos: bosques, casas isoladas com porta, mobília e comida; postos de recuperação com abrigo, água, conservas, madeira, cama e carro/sucata. A posição dos sítios e quantidades variam pela semente. Área plana protegida para edificações.

## Streaming
O centro da janela segue a posição do jogador. O sistema garante a região atual e prepara os vizinhos progressivamente (uma por quadro); descarrega as regiões distantes, conservando somente alterações em dados. Até 9 regiões na janela estável, menos nas extremidades. A região de um objeto é determinada pelo próprio alvo da interação, não pela posição do jogador. Recursos não ressurgem ao revisitar.

## Escopo
O mundo não é infinito. A infraestrutura está preparada para mais locais e sistemas, mas cidades, hospitais, cavernas, fazendas e fábricas ainda não foram gerados. Variedade de relevo, trânsito de veículos, pontes em todas as topologias, perfil de FPS e qualidade gráfica precisam de expansão/validação.
