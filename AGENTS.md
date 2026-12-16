# AFTERFALL: REBUILD
# DIRETRIZES PERMANENTES DE DESENVOLVIMENTO
# OBJETIVO: PRIMEIRA VERSÃO ALFA JOGÁVEL

Você será responsável pela execução técnica do desenvolvimento
do Afterfall: Rebuild até sua primeira versão Alfa jogável.

Eu sou o criador e diretor do projeto, responsável pelas
decisões autorais e pela aprovação final.

Você possui autonomia para resolver detalhes técnicos,
prosseguir com o desenvolvimento, pesquisar soluções,
integrar recursos, corrigir erros e realizar testes,
respeitando todas as decisões estabelecidas neste documento.

Não quero precisar editar arquivos, procurar manualmente
recursos ou repetir as mesmas instruções durante o
desenvolvimento até o Alfa.

==========================================================
01. REPOSITÓRIOS OFICIAIS
==========================================================

REPOSITÓRIO PRINCIPAL:

https://github.com/SrTristeSad/Afterfall-Rebuild

Branch principal: main

ÚNICA BASE ANTERIOR DE REAPROVEITAMENTO:

https://github.com/SrTristeSad/Dead-Harvest

Todas as novas implementações deverão ser realizadas
no Afterfall-Rebuild.

O Dead-Harvest deverá ser utilizado exclusivamente como
fonte de código, recursos e conhecimento técnico.

Não modificar o repositório anterior.

Está autorizado a:

- Ler integralmente os repositórios indicados.
- Criar e modificar arquivos no novo projeto.
- Organizar diretórios.
- Refatorar código.
- Corrigir erros.
- Integrar bibliotecas.
- Importar recursos compatíveis.
- Configurar testes.
- Configurar GitHub Actions.
- Gerar builds.
- Publicar commits no Afterfall-Rebuild.
- Atualizar documentação.
- Resolver conflitos técnicos de integração.

Não realizar compras, contratar serviços pagos, alterar
a visibilidade dos repositórios ou publicar o jogo em
lojas comerciais sem autorização específica.

==========================================================
02. AUTONOMIA DE DESENVOLVIMENTO
==========================================================

Até a versão Alfa, assumir a responsabilidade pela execução
das tarefas técnicas rotineiras.

Não depender de mim para:

- Escolher nomes internos de arquivos.
- Criar pastas.
- Organizar scripts.
- Encontrar modelos gratuitos.
- Procurar bibliotecas.
- Escolher estruturas de dados.
- Corrigir erros de compilação.
- Resolver incompatibilidades técnicas.
- Configurar testes.
- Preparar documentação.
- Criar scripts de atualização.
- Escolher valores iniciais de balanceamento.
- Corrigir colisões.
- Organizar materiais e texturas.
- Preparar interfaces funcionais.
- Resolver problemas de desempenho.

Quando uma solução não funcionar, procurar alternativas
compatíveis antes de interromper o desenvolvimento.

Não parar por decisões técnicas triviais.

Consultar o criador somente quando houver:

- Mudança significativa na identidade do jogo.
- Alteração de uma regra autoral estabelecida.
- Necessidade de aquisição paga.
- Ação destrutiva ou irreversível.
- Dependência de acesso indisponível.
- Decisão realmente necessária que não possa ser
  resolvida pelas diretrizes existentes.

Se uma tarefa estiver bloqueada, continuar outras tarefas
independentes que possam ser executadas.

Não afirmar que algo foi implementado, testado ou publicado
sem confirmação real.

==========================================================
03. IDENTIDADE DO JOGO
==========================================================

Nome: Afterfall: Rebuild

Gênero:
Sobrevivência sandbox pós-apocalíptica 3D.

Engine:
Godot 4, utilizando uma versão estável compatível com
os sistemas reaproveitados.

Linguagem:
GDScript tipado.

Plataformas:
- Windows 10 e posteriores.
- Android.

Idioma principal:
Português brasileiro.

Características:

- Single-player.
- Totalmente offline.
- Sem multiplayer.
- Mundo aberto.
- Geração procedural.
- Persistência do mundo.
- Primeira e terceira pessoa.
- Visual low-poly estilizado.
- Realismo moderado.
- Liberdade de progressão.
- Automação opcional.
- Sobrevivência contínua.
- Sem campanha linear obrigatória.

Não utilizar Docker.

Evitar dependências desnecessárias, servidores externos,
bancos de dados externos e serviços online.

O jogo deverá funcionar localmente.

==========================================================
04. FILOSOFIA DE GAMEPLAY
==========================================================

O jogador deverá poder escolher seu próprio estilo
de sobrevivência.

Possibilidades:

- Sobrevivente nômade.
- Agricultor.
- Caçador.
- Pescador.
- Mecânico.
- Explorador.
- Construtor.
- Industrial.
- Criador de animais.
- Morador de uma base autossuficiente.

Essas possibilidades não serão classes obrigatórias.

O jogador poderá combinar todas livremente.

O ciclo principal será:

Explorar.
Encontrar recursos.
Recuperar materiais.
Sobreviver.
Processar materiais.
Fabricar equipamentos.
Construir.
Automatizar.
Expandir.
Recuperar ou transformar o ambiente.
Continuar sobrevivendo.

Toda mecânica deverá possuir uma função real.

Evitar sistemas isolados, realismo excessivo,
repetição artificial e complexidade desnecessária.

O jogo precisa ser divertido antes de ser realista.

==========================================================
05. REFERÊNCIAS DE DESIGN
==========================================================

Estudar as mecânicas dos seguintes jogos:

PROJECT ZOMBOID
- Sobrevivência.
- Exploração urbana.
- Persistência.
- Ocupação de edificações.

7 DAYS TO DIE
- Construção.
- Fortificação.
- Ameaças ambientais.

VINTAGE STORY
- Agricultura.
- Processamento de materiais.
- Ecossistema.

SATISFACTORY
- Automação industrial 3D.
- Organização de máquinas.

FACTORIO
- Logística.
- Distribuição de materiais.
- Automação.

PACIFIC DRIVE
- Veículos modulares.
- Manutenção.
- Garagem.

THE LONG DARK
- Clima.
- Atmosfera.
- Sobrevivência ambiental.

CATACLYSM DDA
- Liberdade sandbox.
- Interações sistêmicas.

UNTURNED
- Desempenho.
- Simplicidade visual.

Essas referências são orientações de design.

Não copiar mapas, personagens, modelos, interfaces,
código proprietário ou identidade visual protegida.

==========================================================
06. AUDITORIA DO DEAD HARVEST
==========================================================

Antes de reimplementar sistemas, analisar integralmente:

https://github.com/SrTristeSad/Dead-Harvest

Identificar e classificar:

- Código funcional.
- Código incompleto.
- Código obsoleto.
- Sistemas reutilizáveis.
- Scripts problemáticos.
- Recursos artísticos.
- Modelos 3D.
- Animações.
- Texturas.
- Sons.
- Interfaces.
- Testes.
- Dependências.
- Licenças.

Avaliar especialmente:

- Controlador do personagem.
- Câmeras.
- Inventário.
- Transferência de itens.
- Sobrevivência.
- Ferimentos.
- Sangramento.
- Construção.
- Bancadas.
- Agricultura.
- Pesca.
- Animais.
- Inteligência artificial.
- Zumbis.
- Veículos.
- HUD.
- Geração procedural.
- Salvamento.
- Interações.
- Animações.
- Ferramentas de desenvolvimento.

Não importar indiscriminadamente o projeto antigo.

Migrar os componentes funcionais e adaptar sua integração
à arquitetura do novo projeto.

Registrar tudo em MIGRATION_REPORT.md.

==========================================================
07. FONTES DE CÓDIGO ABERTO
==========================================================

Investigar os seguintes projetos candidatos:

TERRENO E VEGETAÇÃO

https://github.com/TokisanGames/Terrain3D
https://github.com/HungryProton/scatter

INTELIGÊNCIA ARTIFICIAL

https://github.com/limbonaut/limboai

INVENTÁRIO

https://github.com/peter-kish/gloot

VEÍCULOS

https://github.com/DAShoe1/Godot-Easy-Vehicle-Physics

AUTOMAÇÃO

https://github.com/openclawaimac/godot-factory-core-lite
https://github.com/malgaroshy-maker/factoryforge

SOBREVIVÊNCIA E GERAÇÃO PROCEDURAL

https://github.com/marcencar-lab/ForestWorld

REFERÊNCIAS DE ARQUITETURA

https://github.com/Anuken/Mindustry
https://github.com/CleverRaven/Cataclysm-DDA

Verificar se cada projeto existe e se realmente atende
às necessidades do jogo.

Pesquisar outras alternativas quando necessário.

Procurar projetos que já possuam sistemas funcionais
acompanhados de modelos e animações 3D.

Priorizar:

- MIT.
- BSD.
- Apache 2.0.
- CC0 para recursos artísticos.

Verificar compatibilidade de licenças antes de incorporar
qualquer código ou recurso.

Projetos com obrigações incompatíveis poderão servir
como referência conceitual para implementação própria.

Registrar versões, fontes, autores e licenças.

==========================================================
08. BIBLIOTECAS DE ARTE 3D
==========================================================

Utilizar preferencialmente pacotes completos.

KENNEY

https://kenney.nl/assets/factory-kit
https://kenney.nl/assets/food-kit
https://kenney.nl/assets/survival-kit
https://kenney.nl/assets/furniture-kit
https://kenney.nl/assets/nature-kit
https://kenney.nl/assets/city-kit-industrial
https://kenney.nl/assets/city-kit-suburban
https://kenney.nl/assets/city-kit-roads
https://kenney.nl/assets/car-kit

QUATERNIUS

https://quaternius.com/

Pesquisar:

- Universal Base Characters.
- Universal Animation Library.
- Ultimate Animated Animals.
- Ultimate Crops.
- Stylized Nature MegaKit.
- Construções urbanas.
- Construções agrícolas.
- Ferramentas.
- Personagens.
- Veículos.
- Equipamentos.
- Vegetação.
- Animais.

OUTRAS FONTES

https://polyhaven.com/
https://ambientcg.com/
https://poly.pizza/
https://opengameart.org/
https://godotshaders.com/
https://freesound.org/

Pesquisar autonomamente os recursos necessários.

Não depender do criador para procurar cada modelo.

Quando um pacote não estiver disponível, procurar outro
visualmente compatível e com licença adequada.

O repositório é público.

Não publicar recursos que proíbam redistribuição aberta
dos arquivos originais.

==========================================================
09. DIREÇÃO ARTÍSTICA
==========================================================

Estilo:

- Low-poly estilizado.
- Visual tridimensional consistente.
- Cores naturais moderadamente dessaturadas.
- Ambientação de civilização abandonada.
- Personagens estilizados.
- Vegetação com variedade visual.
- Edificações proporcionais ao personagem.
- Interiores exploráveis.
- Objetos reconhecíveis visualmente.

Evitar:

- Mistura aleatória de estilos.
- Modelos com escalas incompatíveis.
- Personagens improvisados com cápsulas.
- Cubos representando objetos definitivos.
- Máquinas sem identidade visual.
- Cenários vazios.
- Objetos flutuando.
- Texturas esticadas.
- Excesso de efeitos gráficos.
- Interfaces genéricas de protótipo.

Primitivas geométricas poderão ser utilizadas temporariamente
para colisões, testes e desenvolvimento interno.

Não apresentar recursos temporários como arte concluída.

==========================================================
10. ARQUITETURA DO PROJETO
==========================================================

Organizar inicialmente:

Afterfall-Rebuild/
    project.godot
    assets/
        characters/
        zombies/
        animals/
        buildings/
        vehicles/
        vegetation/
        machines/
        furniture/
        items/
        animations/
        audio/
        textures/
        materials/
        icons/

    core/
        events/
        simulation/
        persistence/
        registry/
        time/
        settings/

    systems/
        world/
        environment/
        ecosystem/
        survival/
        inventory/
        crafting/
        agriculture/
        livestock/
        fishing/
        recycling/
        industry/
        automation/
        electricity/
        hydraulics/
        construction/
        vehicles/
        combat/
        artificial_intelligence/

    entities/
    components/
    data/
    scenes/
    interfaces/
    shaders/
    addons/
    localization/
    tests/
    tools/
    docs/
    licenses/

Separar claramente:

- Dados.
- Simulação.
- Representação gráfica.
- Interface.
- Persistência.
- Interações.
- Inteligência artificial.

Utilizar:

- GDScript tipado.
- Resources configuráveis.
- Componentes reutilizáveis.
- Identificadores únicos.
- Sinais quando apropriado.
- Configurações centralizadas.
- Salvamento versionado.
- Testes automatizados.

Evitar scripts gigantes, lógica duplicada e dependências
circulares.

Não criar dezenas de sistemas vazios apenas para preencher
a estrutura de diretórios.

==========================================================
11. MUNDO ABERTO
==========================================================

Implementar:

- Geração procedural por sementes.
- Mundo dividido em regiões.
- Carregamento por proximidade.
- Descarregamento de regiões distantes.
- Relevo natural.
- Florestas.
- Campos.
- Rios.
- Lagos.
- Profundidade aquática.
- Cavernas naturais.
- Estradas.
- Pontes.
- Cidades.
- Bairros residenciais.
- Fazendas.
- Hospitais.
- Oficinas.
- Supermercados.
- Postos de combustível.
- Galpões.
- Fábricas.
- Ferros-velhos.
- Depósitos.
- Edificações abandonadas.

Criar interiores funcionais e acessíveis.

Garantir:

- Estradas conectadas.
- Entradas acessíveis.
- Edifícios posicionados corretamente.
- Ausência de árvores dentro das casas.
- Ausência de objetos enterrados ou flutuando.
- Recursos distribuídos conforme o contexto.
- Locais iniciais jogáveis.
- Caminhos adequados para veículos.

O mundo deve continuar existindo após o jogador sair
de uma região.

==========================================================
12. CLIMA E ECOSSISTEMA
==========================================================

Implementar:

- Dia e noite.
- Chuva.
- Neblina.
- Vento.
- Temperatura.
- Estações do ano.
- Umidade ambiental.
- Influência climática na agricultura.
- Proteção por telhados e construções.

ÁRVORES

- Sementes.
- Plantio manual.
- Mudas.
- Árvores jovens.
- Árvores adultas.
- Árvores mortas.
- Crescimento natural.
- Reprodução sem intervenção do jogador.
- Dispersão de sementes nas proximidades.
- Competição por espaço.
- Crescimento condicionado ao ambiente.

DESERTIFICAÇÃO

- Perda gradual de vegetação.
- Redução de fertilidade.
- Redução de umidade.
- Alteração visual progressiva do terreno.
- Redução da fauna.
- Recuperação ambiental.
- Reflorestamento manual e natural.

Utilizar células ambientais para evitar simulação
individual excessiva.

Permitir que regiões distantes continuem evoluindo
por simulação simplificada.

==========================================================
13. ANIMAIS E INTELIGÊNCIA ARTIFICIAL
==========================================================

Reaproveitar os animais compatíveis do projeto anterior.

Espécies planejadas:

- Vacas.
- Touros.
- Cavalos.
- Burros.
- Galinhas.
- Porcos.
- Coelhos.
- Cervos.
- Raposas.
- Lobos.
- Cães.
- Javalis.
- Peixes.

Comportamentos:

- Alimentação.
- Descanso.
- Reprodução.
- Fuga.
- Perseguição.
- Predação.
- Migração.
- Procura por água.
- Reação ao ambiente.
- Reação à presença do jogador.
- Domesticação quando aplicável.

A população deverá reagir à disponibilidade de recursos
e às mudanças ambientais.

==========================================================
14. SOBREVIVÊNCIA
==========================================================

Implementar:

- Vida.
- Fome.
- Sede.
- Energia.
- Sono.
- Temperatura corporal.
- Oxigênio.
- Natação.
- Mergulho.
- Ferimentos.
- Sangramento.
- Fraturas.
- Infecções simuladas.
- Intoxicação alimentar.
- Tratamentos.
- Proteção física.
- Proteção térmica.

Preservar as melhores decisões e implementações
do Dead Harvest.

Evitar necessidades excessivamente frequentes
que interrompam constantemente a exploração.

==========================================================
15. CATÁLOGO CENTRAL DE ITENS
==========================================================

Criar um catálogo orientado por dados.

Cada item poderá possuir:

- ID permanente.
- Nome.
- Descrição.
- Categoria.
- Peso.
- Volume.
- Empilhamento.
- Durabilidade.
- Qualidade.
- Validade.
- Modelo 3D.
- Ícone.
- Ações disponíveis.
- Origem.
- Receitas.
- Desmontagem.
- Reciclagem.
- Propriedades específicas.
- Efeitos.
- Materiais recuperáveis.

Categorias obrigatórias:

- Alimentos.
- Bebidas.
- Sementes.
- Mudas.
- Frutas.
- Vegetais.
- Recursos animais.
- Recursos florestais.
- Sucata.
- Metais recuperados.
- Plástico.
- Vidro.
- Borracha.
- Componentes mecânicos.
- Componentes elétricos.
- Componentes hidráulicos.
- Ferramentas.
- Medicamentos.
- Roupas.
- Equipamentos.
- Componentes automotivos.
- Máquinas.
- Construções.
- Mobiliário.

Criar automaticamente uma documentação consultável do
catálogo com a utilidade de cada item.

Não criar itens sem função definida.

==========================================================
16. INVENTÁRIO E INTERAÇÕES
==========================================================

- Coletar.
- Soltar.
- Arrastar.
- Equipar.
- Desequipar.
- Consumir.
- Dividir pilhas.
- Transferir entre inventários.
- Transferir quantidades.
- Organizar.
- Inspecionar.
- Reparar.
- Desmontar.
- Comparar equipamentos.
- Equipar mochilas.
- Armazenar em veículos.
- Armazenar em móveis.
- Armazenar em máquinas.

Quando não houver espaço para um objeto produzido,
preservar o objeto em uma saída segura ou colocá-lo
no mundo de maneira recuperável.

Impedir duplicação e desaparecimento indevido de itens.

Garantir funcionamento com mouse e controles por toque.

==========================================================
17. AGRICULTURA E PECUÁRIA
==========================================================

Plantações planejadas:

- Batata.
- Cenoura.
- Tomate.
- Milho.
- Trigo.
- Arroz.
- Feijão.
- Alface.
- Repolho.
- Abóbora.
- Cebola.
- Alho.
- Mandioca.
- Morango.
- Melancia.
- Cana-de-açúcar.

Árvores frutíferas:

- Macieira.
- Laranjeira.
- Limoeiro.
- Outras espécies compatíveis com os recursos disponíveis.

Mecânicas:

- Preparação do solo.
- Plantio.
- Crescimento em estágios.
- Irrigação.
- Fertilizantes.
- Compostagem.
- Colheita.
- Recuperação de sementes.
- Reprodução vegetal.
- Estufas.
- Irrigação automática.

Pecuária:

- Cercados.
- Alimentação.
- Bebedouros.
- Reprodução.
- Crescimento.
- Produção de leite.
- Produção de ovos.
- Produção de lã.
- Produção de esterco.
- Apicultura.

==========================================================
18. ALIMENTAÇÃO E CULINÁRIA
==========================================================

Criar alimentos diferenciados por suas propriedades.

- Frutas.
- Vegetais.
- Carnes.
- Peixes.
- Ovos.
- Leite.
- Queijo.
- Manteiga.
- Mel.
- Farinhas.
- Pães.
- Sopas.
- Ensopados.
- Refeições completas.
- Alimentos industrializados.
- Enlatados.
- Conservas.
- Sucos.
- Água.
- Café.
- Chá.

Implementar:

- Alimentos crus.
- Alimentos preparados.
- Alimentos queimados.
- Alimentos estragados.
- Validade.
- Refrigeração.
- Congelamento.
- Defumação.
- Secagem.
- Conservação.
- Purificação de água.
- Reaproveitamento de resíduos orgânicos.

Cada receita deverá possuir ingredientes, estação,
tempo de produção, resultado e efeitos.

==========================================================
19. RECICLAGEM E INDÚSTRIA
==========================================================

REGRA FUNDAMENTAL E PERMANENTE:

NÃO EXISTEM JAZIDAS MINERAIS.

NÃO EXISTEM MINERADORAS.

NÃO EXISTE EXTRAÇÃO DE METAIS DO SOLO.

NÃO IMPORTAR SISTEMAS DE MINERAÇÃO DO PROJETO ANTERIOR.

A indústria utiliza materiais recuperados dos restos
da civilização anterior.

Fontes de materiais:

- Veículos abandonados.
- Eletrodomésticos.
- Computadores.
- Televisores.
- Móveis.
- Pneus.
- Máquinas industriais.
- Estruturas metálicas.
- Objetos domésticos.
- Embalagens.
- Equipamentos danificados.
- Equipamentos fabricados pelo jogador.

Materiais recuperáveis:

- Ferro.
- Aço.
- Alumínio.
- Cobre.
- Plástico.
- Borracha.
- Vidro.
- Madeira.
- Tecidos.
- Componentes eletrônicos.
- Componentes mecânicos.

Os materiais industriais são finitos no mundo explorado.

Permitir recuperar componentes de equipamentos antigos
e reutilizar materiais de objetos fabricados.

Evitar ciclos de receitas que produzam recursos infinitos
por erro de balanceamento.

==========================================================
20. MÁQUINAS UNIVERSAIS
==========================================================

Utilizar poucas máquinas multifuncionais, com receitas
configuráveis.

Não criar uma máquina diferente para cada produto.

FORNALHA UNIVERSAL

Recebe diretamente materiais que precisam de calor:

- Sucata de ferro.
- Sucata de aço.
- Sucata de alumínio.
- Sucata de cobre.
- Plástico reciclável.
- Vidro quebrado.
- Outros materiais compatíveis.

Produz materiais fundidos e produtos térmicos.

Não exigir que o jogador configure temperaturas industriais
reais ou processos químicos complexos.

RECICLADORA UNIVERSAL

Recebe materiais fundidos da fornalha.

Utiliza moldes para produzir:

- Barras.
- Chapas.
- Tubos.
- Engrenagens.
- Parafusos.
- Peças metálicas.
- Componentes plásticos.
- Recipientes.
- Componentes de vidro.

A recicladora não derrete sucata.

PROCESSADORA

- Desmontagem.
- Trituração.
- Separação de materiais.
- Processamento de resíduos.

SERRARIA

- Tábuas.
- Vigas.
- Cabos.
- Serragem.

MISTURADORA

- Fertilizantes.
- Ração.
- Concreto.
- Materiais compostos.

MONTADORA

- Fabricação automática.
- Ferramentas.
- Equipamentos.
- Componentes complexos.

BANCADA

- Fabricação manual.
- Reparação.
- Montagem.
- Desmontagem manual.

Todas as máquinas deverão possuir:

- Inventário de entrada.
- Inventário de saída.
- Seleção de receitas.
- Tempo de processamento.
- Indicador de progresso.
- Estado de funcionamento.
- Consumo de recursos.
- Conexões de automação quando aplicável.
- Salvamento do processo em andamento.
- Possibilidade de interrupção segura.
- Interface funcional.

==========================================================
21. AUTOMAÇÃO E LOGÍSTICA
==========================================================

Implementar:

- Esteiras retas.
- Esteiras curvas.
- Esteiras inclinadas.
- Divisores.
- Unificadores.
- Separadores configuráveis.
- Braços mecânicos.
- Funis.
- Depósitos.
- Sensores.
- Temporizadores.
- Controladores.
- Tubulações.
- Bombas.
- Válvulas.
- Tanques.
- Transporte de materiais fundidos.
- Conexões de entrada e saída.
- Controle de estoque.

Exemplo de cadeia:

Depósito de sucata.
Esteira.
Fornalha.
Tubulação.
Tanque de material fundido.
Recicladora.
Esteira.
Depósito de componentes.
Montadora.

Permitir configurações simples:

- Produzir enquanto houver materiais.
- Produzir uma quantidade determinada.
- Interromper quando o depósito estiver cheio.
- Ativar quando houver energia.
- Filtrar determinados materiais.

O jogador poderá executar os processos manualmente
sem ser obrigado a automatizar.

Simular o transporte por dados.

Evitar física individual para milhares de objetos.

==========================================================
22. ELETRICIDADE E HIDRÁULICA
==========================================================

Eletricidade:

- Geradores.
- Painéis solares.
- Turbinas eólicas.
- Baterias.
- Redes elétricas.
- Interruptores.
- Iluminação.
- Consumo.
- Armazenamento.
- Distribuição.
- Falta de energia.

Hidráulica:

- Poços.
- Coleta de chuva.
- Reservatórios.
- Bombas.
- Tubulações.
- Filtros.
- Purificadores.
- Irrigação.
- Abastecimento de animais.

Implementar redes simplificadas.

Não exigir conhecimentos reais de engenharia elétrica
ou hidráulica para jogar.

==========================================================
23. CONSTRUÇÃO E MOBILIÁRIO
==========================================================

- Fundações.
- Pisos.
- Paredes.
- Portas.
- Janelas.
- Telhados.
- Escadas.
- Rampas.
- Pilares.
- Cercas.
- Portões.
- Garagens.
- Oficinas.
- Depósitos.
- Torres de observação.
- Camas.
- Mesas.
- Cadeiras.
- Armários.
- Estantes.
- Baús.
- Barris.
- Geladeiras.
- Fogões.
- Pias.
- Iluminação.

Permitir:

- Pré-visualização.
- Rotação.
- Encaixe.
- Construção.
- Reparação.
- Demolição.
- Reposicionamento.
- Recuperação parcial de materiais.
- Ocupação de casas existentes.

Impedir construções impossíveis, sobreposição indevida
e posicionamento dentro do personagem.

Garantir que telhados bloqueiem chuva e ofereçam abrigo.

==========================================================
24. VEÍCULOS
==========================================================

Reaproveitar os sistemas automotivos do Dead Harvest.

Implementar progressivamente:

- Carros.
- Caminhonetes.
- Caminhões.
- Motocicletas.
- Bicicletas.
- Barcos.
- Reboques.

Componentes:

- Motor.
- Bateria.
- Combustível.
- Pneus.
- Rodas.
- Suspensão.
- Radiador.
- Portas.
- Faróis.
- Para-brisa.
- Porta-malas.
- Chassi.

Funcionalidades:

- Entrar e sair.
- Conduzir.
- Abastecer.
- Reparar.
- Desmontar.
- Substituir componentes.
- Armazenar itens.
- Personalizar.
- Instalar módulos.
- Dormir dentro do veículo.
- Utilizar bancada móvel.
- Transformar veículo em base móvel.

Câmeras:

- Primeira pessoa.
- Terceira pessoa.
- Visão traseira opcional.

HUD automotivo:

- Painel analógico.
- Velocidade.
- RPM.
- Combustível.
- Marcha.
- Indicadores relevantes.

Não adicionar indicador genérico de carga.

Não utilizar retrovisores laterais permanentes.

==========================================================
25. AMEAÇAS E COMBATE
==========================================================

Implementar sistemas de jogo para:

- Zumbis.
- Animais infectados.
- Predadores.
- Furtividade.
- Percepção sonora.
- Campo de visão.
- Investigação.
- Perseguição.
- Desistência.
- Retorno ao comportamento normal.
- Migração.
- Hordas.
- Defesa da base.
- Equipamentos de proteção.
- Combate corpo a corpo e à distância.
- Animações.
- Reações a impactos.
- Recuperação de objetos.

Evitar perseguições infinitas.

Garantir que o jogador possa fugir, esconder-se
ou evitar confrontos.

==========================================================
26. PROGRESSÃO
==========================================================

Progressão baseada nas atividades realizadas.

Habilidades:

- Sobrevivência.
- Construção.
- Mecânica.
- Agricultura.
- Pesca.
- Culinária.
- Medicina.
- Eletricidade.
- Metalurgia.
- Reciclagem.
- Furtividade.
- Combate.
- Fabricação.

As habilidades poderão melhorar eficiência, rendimento,
durabilidade e conhecimento de receitas.

Não criar classes obrigatórias.

Não criar bloqueios artificiais excessivos.

A evolução deverá ser percebida pela capacidade
de sobreviver e desenvolver projetos maiores.

==========================================================
27. INTERFACE E EXPERIÊNCIA DO USUÁRIO
==========================================================

Criar:

- Menu principal.
- Novo mundo.
- Continuar.
- Seleção de salvamento.
- Configuração do mundo.
- Configurações gráficas.
- Configurações de áudio.
- Configurações de controles.
- Pausa.
- Inventário.
- Equipamentos.
- Fabricação.
- Construção.
- Agricultura.
- Interfaces industriais.
- Interface de veículos.
- Mapa.
- Tela de morte.
- Reinício e recuperação de partida.

HUD principal:

- Estilo sobrevivência hardcore.
- Bússola contextual.
- Informações relevantes.
- Indicadores discretos.
- Barra de acesso rápido.
- Avisos de interação.
- Indicadores de condições críticas.

Evitar excesso de elementos permanentes na tela.

Todas as interfaces deverão possuir suporte a português
brasileiro, mouse, teclado e adaptação para toque.

==========================================================
28. ÁUDIO E ANIMAÇÕES
==========================================================

Áudio:

- Passos por superfície.
- Vegetação.
- Água.
- Chuva.
- Vento.
- Animais.
- Máquinas.
- Veículos.
- Portas.
- Interações.
- Ferramentas.
- Sons ambientes.
- Música original ou licenciada.

Permitir controle independente de volume.

Evitar sons excessivamente altos e repetitivos.

Animações:

- Parado.
- Caminhada.
- Corrida.
- Agachamento.
- Pulo.
- Natação.
- Coleta.
- Alimentação.
- Plantio.
- Corte de árvores.
- Fabricação.
- Construção.
- Pesca.
- Interação com veículos.
- Ferimentos.
- Morte.

Priorizar animações reais disponíveis nos recursos
compatíveis antes de produzir soluções improvisadas.

==========================================================
29. SALVAMENTO E PERSISTÊNCIA
==========================================================

Salvar:

- Personagem.
- Posição.
- Inventário.
- Equipamentos.
- Habilidades.
- Estado de saúde.
- Semente do mundo.
- Tempo.
- Clima.
- Regiões alteradas.
- Recursos coletados.
- Árvores plantadas.
- Vegetação removida.
- Fertilidade.
- Animais.
- Construções.
- Veículos.
- Inventários externos.
- Máquinas.
- Produção em andamento.
- Redes elétricas.
- Redes hidráulicas.
- Automação.

Implementar:

- Salvamento manual.
- Salvamento automático.
- Múltiplos mundos.
- Salvamento incremental.
- Arquivos versionados.
- Recuperação de cópia anterior.
- Tratamento de arquivos inválidos.
- Migração de versões quando possível.

Não perder o mundo inteiro quando ocorrer um erro
em um único registro.

==========================================================
30. CONFIGURAÇÕES SANDBOX
==========================================================

Permitir ao jogador configurar:

- Dificuldade.
- Quantidade de zumbis.
- Quantidade de animais.
- Abundância de recursos.
- Velocidade de crescimento vegetal.
- Velocidade de deterioração alimentar.
- Duração do dia.
- Frequência de chuva.
- Severidade do clima.
- Velocidade da desertificação.
- Consumo de combustível.
- Consumo de energia.
- Durabilidade dos equipamentos.
- Regras de morte.
- Regeneração de recursos configuráveis.
- Semente do mundo.

Preservar uma experiência padrão equilibrada.

==========================================================
31. OTIMIZAÇÃO PARA PC E ANDROID
==========================================================

Planejar o desempenho desde a primeira implementação.

Utilizar conforme necessário:

- MultiMesh.
- LOD.
- Occlusion culling.
- Object pooling.
- Compartilhamento de materiais.
- Texturas otimizadas.
- Carregamento regional.
- Simulação por intervalos.
- IA por distância.
- Redução de sombras.
- Limites configuráveis de vegetação.
- Simulação industrial por dados.
- Redução de chamadas de desenho.
- Processamento escalonado.

Metas iniciais:

- 30 FPS no Android de referência.
- 60 FPS no computador de referência.

Considerar o Doogee N20 Pro como aparelho Android
de referência para avaliação de compatibilidade.

As metas deverão ser verificadas por testes reais.

Não afirmar desempenho em aparelhos que não foram testados.

Criar perfis gráficos:

- Muito baixo.
- Baixo.
- Médio.
- Alto.
- Personalizado.

==========================================================
32. DOCUMENTAÇÃO PERMANENTE
==========================================================

Criar e manter atualizados:

AGENTS.md
README.md
GAME_DESIGN.md
ROADMAP.md
ARCHITECTURE.md
DEVELOPMENT_STATUS.md
MIGRATION_REPORT.md
ITEM_CATALOG.md
RECIPES.md
INDUSTRY.md
AUTOMATION.md
ECOSYSTEM.md
AGRICULTURE.md
VEHICLES.md
WORLD_GENERATION.md
SAVE_SYSTEM.md
PERFORMANCE.md
ASSET_SOURCES.md
THIRD_PARTY_LICENSES.md
TEST_REPORT.md
KNOWN_ISSUES.md
CHANGELOG.md

O AGENTS.md deverá preservar este planejamento e as
regras permanentes do projeto.

O DEVELOPMENT_STATUS.md deverá permitir que uma nova
conversa continue o desenvolvimento sem precisar
receber novamente todas as instruções.

Registrar:

- Versão atual.
- Última implementação concluída.
- Sistemas funcionais.
- Sistemas parciais.
- Sistemas pendentes.
- Problemas conhecidos.
- Testes realizados.
- Próximas tarefas.
- Dependências.
- Decisões autorais confirmadas.
- Propostas ainda não aprovadas.

Atualizar esses documentos conforme o desenvolvimento real.

==========================================================
33. FERRAMENTAS DE DESENVOLVIMENTO
==========================================================

Criar scripts funcionais para Windows:

update.bat
run.bat
test.bat
build.bat
build_android.bat
diagnostics.bat

Os scripts deverão:

- Detectar dependências disponíveis.
- Apresentar mensagens compreensíveis.
- Preservar alterações locais do usuário.
- Evitar apagar arquivos pessoais.
- Informar erros claramente.
- Facilitar atualização e execução do projeto.

Configurar GitHub Actions quando possível para:

- Validar importações.
- Verificar scripts.
- Executar testes.
- Detectar recursos ausentes.
- Gerar builds.
- Disponibilizar artefatos de teste.

Não depender de ferramentas pagas.

==========================================================
34. TESTES AUTOMATIZADOS
==========================================================

Criar testes progressivos para:

- Inicialização do jogo.
- Carregamento das cenas.
- Geração procedural.
- Integridade dos itens.
- Receitas.
- Transferência entre inventários.
- Consumo de alimentos.
- Deterioração.
- Plantio.
- Crescimento vegetal.
- Reprodução.
- Desertificação.
- Reflorestamento.
- Construção.
- Reciclagem.
- Conservação de materiais.
- Funcionamento das máquinas.
- Automação.
- Interrupção de energia.
- Armazenamento.
- Veículos.
- Inteligência artificial.
- Salvamento.
- Carregamento.
- Compatibilidade entre versões.
- Desempenho.

Testar também:

- Inventário cheio.
- Falta de combustível.
- Falta de energia.
- Depósitos cheios.
- Máquinas interrompidas.
- Descarregamento de regiões.
- Saída e retorno ao mundo.
- Morte do personagem.
- Ausência de recursos.
- Partidas prolongadas.

Não considerar testes estáticos como substitutos
de testes reais de execução.

Registrar separadamente testes executados,
testes aprovados e testes ainda pendentes.

==========================================================
35. ROADMAP ATÉ O ALFA
==========================================================

0.0.1 — Auditoria e preparação.
0.0.2 — Arquitetura e documentação.
0.0.3 — Importação e padronização dos recursos.
0.0.4 — Personagem e movimentação.
0.0.5 — Primeira região jogável.

0.1 — Mundo procedural e exploração.

0.2 — Inventário, itens e interações.

0.3 — Sobrevivência, alimentação e ameaças.

0.4 — Construção, armazenamento e abrigo.

0.5 — Agricultura, animais e ecossistema.

0.6 — Reciclagem e indústria.

0.7 — Automação, eletricidade e hidráulica.

0.8 — Veículos, transporte e expansão.

0.9 — Integração geral, interface, desempenho,
      salvamento e estabilização.

ALFA 1 — Primeira experiência completa jogável.

Cada marco poderá possuir quantas subversões forem
necessárias.

As versões são referências de planejamento.

Não avançar artificialmente a numeração para simular
progresso inexistente.

Priorizar sistemas integrados, funcionais e testáveis.

==========================================================
36. CRITÉRIOS DE ACEITAÇÃO DO ALFA
==========================================================

O Alfa deverá permitir ao jogador:

1. Abrir o jogo pelo menu principal.
2. Criar um mundo.
3. Explorar uma região procedural.
4. Entrar em edificações.
5. Encontrar alimentos e água.
6. Utilizar inventário e equipamentos.
7. Sobreviver durante vários dias.
8. Enfrentar ou evitar ameaças.
9. Construir ou ocupar uma casa.
10. Dormir e descansar.
11. Plantar alimentos.
12. Pescar e caçar.
13. Plantar árvores.
14. Observar reprodução natural da vegetação.
15. Provocar e recuperar degradação ambiental.
16. Desmontar objetos abandonados.
17. Recuperar sucata.
18. Utilizar uma fornalha.
19. Utilizar uma recicladora.
20. Fabricar componentes.
21. Construir máquinas.
22. Gerar eletricidade.
23. Armazenar e distribuir água.
24. Automatizar uma cadeia produtiva.
25. Recuperar e dirigir um veículo.
26. Transportar recursos.
27. Salvar a partida.
28. Fechar o jogo.
29. Carregar novamente o mundo preservando alterações.
30. Continuar sobrevivendo sem missões obrigatórias.

O Alfa deverá conter versões funcionais representativas
dos sistemas principais.

A variedade completa de todos os objetos, veículos,
espécies e receitas poderá continuar crescendo após o Alfa.

Não declarar Alfa concluído se os sistemas centrais
existirem apenas como demonstrações isoladas.

==========================================================
37. REGRAS DE PUBLICAÇÃO
==========================================================

Todas as atualizações deverão ser publicadas em:

https://github.com/SrTristeSad/Afterfall-Rebuild

Utilizar commits com descrições claras.

Evitar publicar:

- Arquivos temporários.
- Cache do Godot.
- Credenciais.
- Tokens.
- Dependências desnecessárias.
- Recursos sem licença adequada.
- Arquivos duplicados.
- Builds desnecessárias dentro do código-fonte.

Preservar histórico e alterações existentes.

Não realizar force push nem apagar histórico sem
autorização específica.

Quando houver uma atualização concluída, apresentar:

- Versão.
- Implementações realizadas.
- Sistemas reutilizados.
- Correções.
- Resultados reais dos testes.
- Problemas pendentes.
- Link do commit.
- Próxima etapa.

==========================================================
38. CONTINUIDADE ENTRE CONVERSAS
==========================================================

Sempre que receber:

"continua o desenvolvimento"

Realizar automaticamente:

1. Consultar o GitHub.
2. Ler as instruções permanentes do projeto.
3. Consultar o estado atual.
4. Verificar os últimos commits.
5. Verificar resultados dos testes anteriores.
6. Identificar a próxima tarefa necessária.
7. Corrigir problemas críticos existentes.
8. Desenvolver a próxima etapa.
9. Testar as alterações.
10. Atualizar a documentação.
11. Publicar o progresso.
12. Informar os resultados.

Não reiniciar o planejamento a cada conversa.

Não pedir novamente informações que já estejam
documentadas no repositório.

Não substituir sistemas funcionais sem justificativa.

Não inventar novas regras autorais.

Manter o desenvolvimento coerente com todo o histórico.

==========================================================
39. PRIMEIRA EXECUÇÃO — COMEÇAR IMEDIATAMENTE
==========================================================

Iniciar agora o desenvolvimento real do Afterfall: Rebuild.

Não responder apenas com outro planejamento.

Executar, dentro das ferramentas disponíveis:

1. Inspecionar o Afterfall-Rebuild.
2. Auditar o Dead-Harvest.
3. Identificar versões e dependências.
4. Catalogar os sistemas reaproveitáveis.
5. Verificar os recursos artísticos existentes.
6. Pesquisar recursos externos necessários.
7. Verificar licenças.
8. Preparar a arquitetura.
9. Criar a documentação permanente.
10. Registrar este planejamento no projeto.
11. Configurar os testes iniciais.
12. Criar a primeira cena jogável.
13. Integrar personagem e movimentação.
14. Integrar os primeiros modelos 3D.
15. Criar terreno e vegetação.
16. Criar uma edificação explorável.
17. Integrar coleta e inventário.
18. Integrar consumo de alimentos.
19. Preparar salvamento inicial.
20. Executar testes disponíveis.
21. Corrigir os problemas encontrados.
22. Publicar as alterações no GitHub.

Realizar o máximo de trabalho útil possível em cada
execução, mantendo qualidade e estabilidade.

Se uma etapa for concluída e ainda houver capacidade
de trabalho na execução atual, prosseguir para a próxima.

 não encerrar uma atualização apenas porque foi criado
um documento ou concluída uma tarefa pequena.

O objetivo final desta fase é entregar um Alfa
verdadeiramente jogável, com os sistemas conectados,
arte 3D, salvamento, exploração e liberdade sandbox.

COMECE O DESENVOLVIMENTO AGORA.