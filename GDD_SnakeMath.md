# Game Design Document — Snake Math

> Este documento apresenta a consolidação do Game Design Document do Snake Math com base no estado atual do projeto.

## 1. Identificação do projeto

| Item | Descrição |
|---|---|
| Nome | Snake Math |
| Tipo | Jogo sério educacional |
| Plataforma | Desktop (executável Windows) e navegador (exportação Web) |
| Engine | Godot Engine 4.x |
| Linguagem | GDScript |
| Resolução-base | 1280 × 720 pixels |

**Equipe, em ordem alfabética:**

- Felipe Kock Mendonça
- Guilherme Peiter
- Matheus Tonolli Cordeiro

## 2. Visão geral

Snake Math é um jogo educacional inspirado no Snake clássico. Durante a partida, a cobra se desloca continuamente por um campo quadriculado enquanto uma operação matemática é apresentada na interface. Duas respostas são posicionadas no campo, e o jogador responde conduzindo a cabeça da cobra até uma delas.

A matemática está integrada à movimentação e não constitui um questionário separado. O jogador precisa observar simultaneamente o símbolo da operação, comparar as alternativas, planejar o trajeto e evitar colisões. As operações trabalhadas são adição (`+`), subtração (`−`), multiplicação (`×`) e divisão (`÷`).

## 3. Objetivo educacional

O objetivo educacional principal não se limita ao cálculo de resultados. O jogo procura apoiar a compreensão do significado dos símbolos matemáticos por meio da comparação entre operações relacionadas.

Por exemplo, diante de `8 − 6 = ?`, podem ser apresentadas as alternativas `2` e `14`. O valor `2` corresponde à subtração indicada, enquanto `14` corresponde à adição dos mesmos números. Para realizar a escolha, o jogador deve reconhecer que `−` representa uma retirada ou subtração, distinguindo esse conceito daquele representado por `+`.

A geração de alternativas prioriza os pares pedagógicos:

- `+ ↔ −`: adição e subtração são apresentadas como operações opostas;
- `× ↔ ÷`: multiplicação e divisão são relacionadas como operações opostas.

Essa comparação ocorre dentro da própria mecânica do Snake, favorecendo repetição, reconhecimento visual e associação entre símbolo e operação.

## 4. Público-alvo

O jogo é destinado a estudantes em processo de aprendizagem ou reforço das quatro operações matemáticas básicas. Também pode ser utilizado em contextos educacionais que busquem exercitar o reconhecimento dos sinais, o cálculo mental e a tomada de decisão de maneira lúdica. O projeto atual não estabelece uma faixa etária específica.

## 2.1 História

No Reino dos Números, cada conta tinha a sua resposta, até o dia em que os sinais se embaralharam: somar virou tirar, multiplicar virou repartir. Numi, a pequena cobra, ainda lembra o que cada sinal significa. O jogador guia Numi até a resposta certa de cada conta para devolver a ordem ao reino. No modo Aventura, a jornada tem 4 capítulos de 10 acertos, cada um aberto por uma cena ilustrada, e 40 acertos restauram o reino: uma barra no topo da tela mostra o progresso e, ao completar a meta, o jogador recebe 50 pontos de bônus, assiste à cena final e vence o jogo.

## 2.2 Modos de jogo e velocidade

Antes da partida, o jogador escolhe o modo e a velocidade:

| Modo | Operações |
|---|---|
| Aventura | Quatro capítulos de 10 acertos, cada um com as suas operações (tabela abaixo). É o único modo com capítulos, meta do reino, cena final e recorde |
| Treino + − | Apenas adição e subtração; termina com 30 acertos |
| Treino × ÷ | Apenas multiplicação e divisão; termina com 30 acertos |

| Velocidade | Efeito no intervalo entre passos da cobra |
|---|---|
| Calma | 35% maior |
| Normal | Valores da tabela de progressão |
| Rápida | 20% menor |

### Capítulos da Aventura

| Capítulo | Acertos | Operações | Cena de entrada | Cor do campo |
|---|---|---|---|---|
| 1. Vale da Soma | 1 a 10 | Adição e subtração | Colinas com os sinais de juntar e tirar no céu | Azul |
| 2. Torres da Multiplicação | 11 a 20 | Adição, subtração e multiplicação (metade das contas é de multiplicar) | Torres cujas janelas se acendem | Violeta |
| 3. Ponte da Divisão | 21 a 30 | As quatro operações, com mais divisão, e contas com termo faltando | Ponte cujas tábuas voltam ao lugar em partes iguais | Verde-azulado |
| 4. Núcleo Infernal | 31 a 40 | Contas com duas operações | Núcleo vermelho com os sinais em órbita | Vermelho |

Ao entrar em um capítulo, a partida pausa e mostra a cena com o nome do capítulo e uma legenda. A cena fecha sozinha depois de alguns segundos ou com Enter ou clique, e uma contagem curta antecede a volta ao jogo. Numi mantém o tamanho, a pontuação e as vidas entre os capítulos. Se a partida terminar em Game Over, a tela informa até qual capítulo o jogador chegou.

A história é apresentada em uma tela de abertura exibida antes da primeira partida e disponível a qualquer momento pelo botão `HISTÓRIA` do menu. Ela dá contexto ao objetivo pedagógico: as duas respostas no campo representam o sinal certo e o sinal trocado.

## 5. Mecânica principal

A partida ocorre em uma grade de 30 colunas por 15 linhas, com células de 32 pixels. A cobra começa com quatro segmentos, desloca-se automaticamente e é comandada em quatro direções. A mudança direta para a direção oposta à atual é bloqueada, impedindo uma inversão imediata sobre o próprio corpo.

Uma operação é exibida no topo da tela e exatamente duas respostas surgem em células livres do campo: uma correta e uma incorreta. As posições são embaralhadas e escolhidas apenas entre células que não estão ocupadas pela cobra. Sempre que possível, cada resposta nasce a pelo menos 6 células da cabeça da cobra, fora da borda do campo e a pelo menos 4 células da outra resposta, para que o jogador tenha tempo de ler a conta antes de escolher.

A partida começa com uma contagem `3, 2, 1, VAI!`, durante a qual a cobra fica parada e a primeira conta já está visível. Os comandos de direção entram em uma fila de até dois movimentos, de modo que duas teclas pressionadas em sequência rápida não se perdem.

O jogador seleciona uma alternativa ao conduzir a cabeça da cobra até ela. Em caso de acerto:

- são adicionados 10 pontos;
- o contador de acertos aumenta em uma unidade;
- a cobra recebe um segmento de crescimento;
- aparece o feedback `CORRETO! +10` com a conta resolvida, um `+10` sobe do ponto onde a resposta foi coletada, o campo pisca em verde e toca um som de acerto;
- uma nova operação e duas novas respostas são geradas.

Em caso de erro:

- o contador de erros aumenta em uma unidade;
- uma vida é removida;
- a interface mostra a conta resolvida e de qual operação veio o número escolhido, por exemplo `Quase! 8 - 6 = 2 • 14 seria 8 + 6`;
- o campo pisca em vermelho, toca um som de erro e a cobra fica parada por 0,9 segundo para dar tempo de leitura;
- se ainda houver vidas, uma nova rodada matemática começa sem reiniciar a cobra.

A interface mantém visíveis pontuação, acertos, erros, nível, vidas e recorde. A partida tem fim: termina em vitória ao atingir a meta do modo (40 acertos na Aventura, 30 nos treinos) ou em Game Over quando as vidas acabam.

## 6. Loop principal

O ciclo de jogo implementado é:

1. Iniciar a partida com cobra, pontuação, nível e vidas em seus estados iniciais.
2. Gerar e exibir uma operação matemática.
3. Gerar exatamente duas respostas em posições livres do campo.
4. Movimentar continuamente a cobra enquanto o jogador escolhe uma direção.
5. Alcançar uma das respostas com a cabeça da cobra.
6. Processar acerto ou erro.
7. Atualizar pontuação, acertos, erros, vidas, nível e velocidade.
8. Gerar uma nova operação e novas respostas.
9. Repetir o ciclo até a perda de todas as vidas, seja por respostas erradas ou por colisões.

## 7. Operações matemáticas

As operações disponíveis dependem do nível. Todas trabalham apenas com resultados inteiros no estado atual.

| Operação | Geração da conta | Alternativa pedagógica prioritária |
|---|---|---|
| Adição (`+`) | Soma de dois inteiros positivos | Diferença não negativa entre os mesmos números |
| Subtração (`−`) | O segundo número não supera o primeiro, evitando resultado negativo | Soma dos mesmos números |
| Multiplicação (`×`) | Produto de dois fatores positivos | Divisão exata entre os mesmos números, quando possível |
| Divisão (`÷`) | O dividendo é construído pelo produto do divisor com um resultado inteiro | Produto dos mesmos números |

Na adição, o sistema testa as duas ordens da subtração e seleciona a primeira diferença não negativa que seja distinta da resposta correta. Na subtração, utiliza prioritariamente a soma.

Na multiplicação, a divisão é aceita como alternativa somente quando for exata e inteira. Se nenhuma divisão adequada for possível, são testados, nessa ordem, a soma e a subtração dos mesmos operandos. Para uma divisão correta, o produto dos operandos é a primeira alternativa considerada, seguido de soma e subtração caso seja necessário.

Todo candidato deve ser não negativo e diferente da resposta correta. Se nenhuma operação alternativa produzir um valor válido, o sistema recorre à geração anterior como fallback: valores próximos, proporcionais ou relacionados ao operando. Essa etapa também impede que as duas respostas sejam iguais.

Exemplos coerentes com a implementação:

| Operação apresentada | Resposta correta | Alternativa baseada na operação oposta |
|---|---:|---:|
| `8 − 6` | 2 | 14 (`8 + 6`) |
| `7 + 3` | 10 | 4 (`7 − 3`) |
| `6 × 3` | 18 | 2 (`6 ÷ 3`) |
| `12 ÷ 3` | 4 | 36 (`12 × 3`) |

## 8. Progressão e dificuldade

O nível é calculado a partir do total de respostas corretas: inicia em 1 e aumenta em uma unidade a cada cinco acertos. Assim, os acertos de 0 a 4 correspondem ao nível 1, de 5 a 9 ao nível 2, de 10 a 14 ao nível 3, e assim sucessivamente.

| Elemento | Comportamento confirmado |
|---|---|
| Operações na Aventura | Definidas pelo capítulo, conforme a tabela de capítulos |
| Operações nos treinos | O par escolhido, em todos os níveis |
| Faixa de adição/subtração | O limite superior é `15 + 5 × nível`, limitado a 60 |
| Fatores de multiplicação | Limite `7 + nível`, limitado a 15 |
| Divisor da divisão | Limite `5 + nível`, limitado a 12 |
| Resultado da divisão | Limite `6 + nível`, limitado a 15 |
| Velocidade inicial | Um passo a cada 0,22 segundo |
| Aumento de velocidade | Redução de 0,014 segundo no intervalo a cada nível |
| Limite de velocidade | Intervalo mínimo de 0,105 segundo por passo |
| Ajuste de velocidade | Os intervalos acima são multiplicados por 1,35 (Calma), 1,0 (Normal) ou 0,8 (Rápida) |

Ao subir de nível, um aviso aparece sobre o campo (`NÍVEL 2 • Multiplicação liberada!`, `NÍVEL 3 • Divisão liberada!` e, nos seguintes, `Mais rápido!`), acompanhado de um som próprio.

O nível controla a velocidade e a faixa numérica; as operações da Aventura dependem do capítulo. Como a Aventura termina aos 40 acertos, o nível máximo alcançado é o 8 (7 nos treinos). A faixa numérica e a velocidade respeitam os limites da tabela.

### 8.1 Variedade das contas e proximidade das alternativas

| A partir de | O que muda |
|---|---|
| Nível 1 | A alternativa errada é sempre o resultado da operação oposta com os mesmos números (ex.: `8 - 6` → 2 ou 14) |
| Nível 3 | 25% das alternativas erradas passam a ser um valor próximo da resposta; a proporção sobe para 50% no nível 4 e 75% do nível 5 em diante |
| Capítulo 3 da Aventura, ou nível 4 nos treinos | 35% das contas pedem o termo que falta (ex.: `8 + ? = 14`); a alternativa errada típica é operar os dois números visíveis |
| Capítulo 4 da Aventura | Núcleo Infernal: contas com duas operações, como `6 + 2 × 2`, `3 × 8 + 5` e `3 × 8 - 3` |

Os valores próximos reproduzem erros comuns de cálculo: vizinhos imediatos (±1, ±2), dezena errada (±10), dígitos invertidos (47 e 74) e, na multiplicação, o resultado da tabuada vizinha. No Núcleo Infernal, a alternativa errada é o resultado de quem ignora a ordem das operações (ex.: `6 + 2 × 2` → 10 ou 16), e o erro explica: `16 seria (6 + 2) × 2`. O campo fica com borda e fundo avermelhados e a trilha toca mais rápido durante esse capítulo.

### 8.2 Sequência de acertos e cores

O jogo conta os acertos seguidos sem perder vida e mostra o número no topo da tela. A cada 5 acertos seguidos, Numi e a borda do campo mudam de cor neon: verde, ciano, violeta, rosa e dourado. Perder uma vida zera a sequência e a cor volta ao verde.

## 9. Sistema de vidas e Game Over

Cada partida começa com três vidas. Uma resposta matemática incorreta retira uma vida, mas não encerra a partida enquanto ainda restarem vidas. Quando a contagem chega a zero, ocorre Game Over.

Colidir com um limite do campo ou com o próprio corpo também custa uma vida. Se ainda restarem vidas, Numi volta à posição e ao tamanho iniciais, uma nova conta é gerada e há uma contagem curta (`2, 1, VAI!`) antes de a cobra voltar a andar; pontuação, acertos e nível são mantidos. Ao terminar, o jogo registra pontuação, acertos, erros, nível alcançado e motivo da derrota, apresentando essas informações na tela de Game Over. A tela também mostra os acertos por sinal (por exemplo `+ 4/4  - 6/7  × 8/8  ÷ 5/7`) e uma dica indicando o sinal com mais erros. A maior pontuação do modo Aventura é salva localmente (`user://snakemath.cfg`) e a tela indica `NOVO RECORDE!` quando ela é superada.

O botão `JOGAR NOVAMENTE` abre uma nova instância da cena de partida. A opção `REINICIAR`, presente no menu de pausa, recarrega a cena atual. Nos dois casos, cobra, operação, respostas, pontuação, contadores, vidas, nível e velocidade retornam ao estado inicial.

## 10. Controles

| Ação | Teclas |
|---|---|
| Mover para cima | `W` ou seta para cima |
| Mover para baixo | `S` ou seta para baixo |
| Mover para a esquerda | `A` ou seta para a esquerda |
| Mover para a direita | `D` ou seta para a direita |
| Pausar ou continuar | `ESC` |
| Ligar ou desligar o som | `M` |
| Tela cheia (desktop) | `F11` |

Na tela de tutorial, `ESC` também retorna ao menu principal. Os botões das interfaces podem ser acionados pelo sistema padrão de foco e interação da Godot.

## 11. Interface

O projeto possui sete cenas de interface:

- **Menu principal:** apresenta título, subtítulo, recorde, equipe e os botões `JOGAR`, `HISTÓRIA`, `COMO JOGAR` e `SAIR` (este último apenas na versão desktop).
- **História:** quatro cenas ilustradas, desenhadas por código, com a imagem abrindo aos poucos (como uma câmera se afastando) e uma legenda embaixo: o reino em ordem, os sinais embaralhados, Numi despertando e a missão. As cenas avançam sozinhas ou com `CONTINUAR`; a última tem o botão `COMEÇAR`.
- **Final:** exibida ao vencer no modo Aventura, mostra o reino novamente em ordem antes da tela de resultado.
- **Escolha do modo:** oferece `AVENTURA`, `TREINO + −`, `TREINO × ÷` e o botão de velocidade.
- **Cena de capítulo:** sobreposta à partida no início de cada capítulo da Aventura, com ilustração, nome e legenda.
- **Como Jogar:** cinco passos, cada um com uma cena animada e um texto curto: mover Numi (com as teclas acendendo), levar Numi até a resposta, olhar o sinal (`8 - 6` → 2 certo, 14 com o sinal trocado), as 3 vidas e a meta do reino. Na primeira vez, aparece automaticamente depois da história; depois fica disponível no menu.
- **Partida:** reúne identidade do jogo, operação atual, pontuação, nível, acertos, erros, vidas, recorde, progresso do reino (ou nome do modo de treino), campo quadriculado, contagem inicial, dica de controles nos primeiros segundos, aviso de nível e feedback temporário de acerto ou erro.
- **Game Over:** apresenta o motivo do encerramento, pontuação final, acertos, erros, nível alcançado, acertos por sinal, dica de treino, recorde e as opções de jogar novamente, trocar de modo ou retornar ao menu. Quando a meta de 30 acertos foi atingida, o título passa a ser `VITÓRIA!` e o jogador recebe de 1 a 3 estrelas, uma por vida que sobrou.

Durante a pausa, uma camada escura cobre a partida e apresenta `JOGO PAUSADO`, com os botões `CONTINUAR`, `REINICIAR` e `MENU PRINCIPAL`. Enquanto a árvore do jogo está pausada, a cobra deixa de se movimentar.

As respostas são desenhadas como objetos circulares azulados com contorno ciano e número central. Elas surgem com uma breve animação de escala e mantêm uma pulsação sutil. Os feedbacks de acerto e erro desaparecem gradualmente.

## 11.1 Áudio

Todos os sons são gerados por código em `scripts/sfx.gd`, sem arquivos externos: clique de botão, contagem inicial, acerto, erro, subida de nível, Game Over, novo recorde e uma trilha calma em loop. A trilha toca em volume baixo para não competir com a leitura das contas. A tecla `M` liga ou desliga todo o áudio.

## 12. Direção visual

A identidade visual utiliza fundo azul-escuro, painéis em tons de azul, textos claros e cores de destaque funcionais. O verde identifica a marca e a cobra; o ciano destaca elementos informativos e contornos; o amarelo evidencia pontuação e nível; e o vermelho-rosado comunica erro e Game Over.

Os componentes são produzidos com recursos nativos da Godot, incluindo `Control`, `PanelContainer`, `ColorRect`, `Label`, `Button` e `StyleBoxFlat`. Os painéis e botões utilizam cantos arredondados, bordas e estados visuais de interação. A cobra possui cabeça verde-clara com olhos e corpo alternado em dois tons de verde, diferenciando visualmente suas partes.

### 12.1 Efeitos visuais

Todos os efeitos são desenhados por código, sem imagens externas:

- **Numi:** blocos bem arredondados que andam de célula em célula, com a ponta da cauda menor, brilho neon discreto e olhos voltados para a direção do movimento; pisca em vermelho ao perder vida.
- **Respostas:** halo neon, anel giratório e leve flutuação; ao serem coletadas, encolhem e somem. As duas respostas têm sempre a mesma aparência, para a cor não indicar a correta.
- **Acerto e erro:** estouro de partículas, `+10` subindo, clarão no campo e, no erro e na colisão, tremor de tela.
- **Campo e painéis:** borda com brilho neon que acompanha a cor da sequência, fundo com a cor do capítulo e tudo vermelho no Núcleo Infernal; a conta "salta" a cada rodada nova.
- **Fundo:** manchas de luz em movimento, poeira luminosa e os quatro sinais flutuando, em todas as telas.
- **Transições:** cada tela surge do escuro; o pause desfoca a partida atrás do menu.
- **Títulos e botões:** halo neon da própria cor.

O jogo também pausa sozinho quando a janela perde o foco.

## 13. Estrutura técnica

O projeto é organizado em `scenes/` e `scripts/`, sem dependências externas.

| Arquivo | Responsabilidade principal |
|---|---|
| `scenes/MainMenu.tscn` | Cena inicial do projeto |
| `scenes/Game.tscn` | Cena da partida |
| `scenes/Tutorial.tscn` | Cena de instruções |
| `scenes/GameOver.tscn` | Cena de resultado final |
| `scenes/Intro.tscn` | Cena de abertura com a história |
| `scenes/ModeSelect.tscn` | Cena de escolha de modo e velocidade |
| `scenes/Ending.tscn` | Cena final da vitória no modo Aventura |
| `scripts/main_menu.gd` | Construção e navegação do menu |
| `scripts/game.gd` | Estado da partida, HUD, respostas, pontuação, vidas, níveis e pausa |
| `scripts/snake.gd` | Movimento, corpo, crescimento, desenho e colisões da cobra |
| `scripts/math_manager.gd` | Geração de operações, resultados e alternativas |
| `scripts/answer_token.gd` | Aparência e animação das respostas no campo |
| `scripts/tutorial.gd` | Conteúdo e navegação do tutorial |
| `scripts/game_over.gd` | Apresentação do resultado e opções finais |
| `scripts/game_state.gd` | Dados finais entre as cenas, modo e velocidade escolhidos, desempenho por sinal, recorde salvo e registro de que a história já foi vista |
| `scripts/intro.gd` | Texto e navegação da história |
| `scripts/mode_select.gd` | Escolha de modo e velocidade |
| `scripts/ending.gd` | Cena final |
| `scripts/scene_art.gd` | Cenas ilustradas da história, do Como Jogar e do final, desenhadas por código |
| `scripts/sfx.gd` | Geração e reprodução dos efeitos sonoros e da trilha |
| `scripts/ui_factory.gd` | Paleta, estilos e componentes reutilizáveis da interface |
| `scripts/background_fx.gd` | Fundo animado de todas as telas |
| `scripts/burst.gd` | Partículas de acerto, erro e colisão |

O fluxo principal é `MainMenu → Intro → Tutorial (os dois apenas na primeira vez) → ModeSelect → Game → Ending (na vitória do modo Aventura) → GameOver`, com retorno possível ao menu e acesso independente ao tutorial e à história. `GameState` e `Sfx` são configurados como autoload; `GameState` existe para preservar os dados da partida durante a transição para a tela final. As cenas mantêm apenas seus nós-raiz; suas interfaces são construídas pelos scripts associados.

## 14. Regras do jogo

- O jogador controla a direção de uma cobra que se move automaticamente.
- A cobra não pode inverter imediatamente para a direção oposta.
- Uma operação matemática permanece visível durante cada rodada.
- Exatamente duas respostas são apresentadas dentro do campo.
- As respostas não surgem sobre a cobra nem na mesma célula, e evitam nascer coladas na cabeça, na parede ou uma na outra.
- A cobra só começa a andar depois da contagem inicial.
- A resposta correta concede 10 pontos, aumenta o contador de acertos e faz a cobra crescer.
- A resposta incorreta aumenta o contador de erros, remove uma vida e explica de qual conta veio o número escolhido.
- A partida começa com três vidas.
- Bater em uma parede ou no próprio corpo remove uma vida e devolve a cobra ao tamanho inicial.
- Atingir zero vida causa Game Over.
- A Aventura tem 4 capítulos de 10 acertos; completar os 40 restaura o reino, concede 50 pontos de bônus e encerra a partida em vitória.
- Os treinos terminam em vitória com 30 acertos.
- O último capítulo da Aventura, o Núcleo Infernal, usa contas de duas operações.
- A cada 5 acertos seguidos sem perder vida, a cor de Numi e do campo muda.
- O nível aumenta a cada cinco acertos.
- No modo Aventura, novas operações são introduzidas conforme o nível; em todos os modos a velocidade aumenta.

## 15. Objetivos de design

O Snake Math combina aprendizado e entretenimento ao inserir o conteúdo matemático em uma mecânica conhecida. A repetição de operações busca reforçar o reconhecimento dos símbolos, enquanto alternativas derivadas de operações opostas favorecem comparação conceitual. O movimento contínuo acrescenta tomada rápida de decisão e planejamento espacial.

O crescimento da cobra aumenta gradualmente o desafio de navegação. Em paralelo, níveis liberam operações e elevam a velocidade, criando uma percepção contínua de progresso. Pontuação e contadores oferecem retorno objetivo, enquanto feedbacks visuais tornam imediatamente compreensíveis as consequências de cada escolha.

### 15.1 Fundamentação

O projeto segue o princípio de integração intrínseca descrito por Habgood e Ainsworth (2011): o conteúdo a aprender faz parte da mecânica principal, em vez de aparecer como um questionário separado da ação. No Snake Math, responder é o próprio ato de conduzir a cobra, e a alternativa errada nasce de um erro conceitual real (sinal trocado, ordem das operações).

## 16. Estado atual do projeto

No estado atual analisado do projeto, estão implementados:

- menu principal funcional e tela de instruções;
- Snake com movimentação automática em grade, crescimento e bloqueio de inversão;
- suporte simultâneo a WASD e setas direcionais;
- geração das quatro operações matemáticas com resultados inteiros;
- exatamente duas respostas por rodada e posicionamento em células livres;
- alternativas incorretas orientadas por operações matemáticas opostas;
- pontuação, contadores de acerto e erro, três vidas e progressão por níveis;
- aumento gradual e limitado da velocidade;
- colisões com paredes e com o próprio corpo;
- pausa, continuação, reinício e retorno ao menu;
- Game Over com estatísticas e motivo do encerramento;
- identidade visual e áudio construídos sem assets ou dependências externas;
- história de abertura, contagem inicial e dica de controles na partida;
- explicação do erro com a operação de origem da alternativa;
- efeitos sonoros, trilha e tecla para silenciar;
- aviso de subida de nível e destaque visual de acerto e erro;
- recorde salvo localmente;
- posicionamento seguro das respostas e fila de comandos de direção;
- modos Aventura e Treino por par de operações, com três velocidades;
- Aventura em 4 capítulos com cenas de entrada, cores próprias e meta de 40 acertos, com barra de progresso, cena final e tela de vitória;
- Núcleo Infernal com contas de duas operações;
- contas com termo faltando e alternativas mais próximas conforme o nível;
- cores neon que mudam com a sequência de acertos;
- história e Como Jogar em cenas ilustradas;
- colisões que custam uma vida em vez de encerrar a partida;
- acertos por sinal e dica de treino no Game Over;
- tela cheia com `F11`;
- estrelas na vitória conforme as vidas restantes;
- exportação Web para jogar no navegador e executável para Windows.

## 17. Possibilidades de evolução / funcionalidades ainda não implementadas

As ideias abaixo são possibilidades futuras e **não fazem parte do estado atual implementado**:

- histórico de desempenho além do recorde;
- relatórios educacionais salvos entre partidas;
- acessibilidade ampliada, incluindo remapeamento de teclas e modos de contraste;
- controle independente de volume para trilha e efeitos;
- treino focado em uma única operação;
- perfis de jogador e acompanhamento de evolução;
- variações de campo e obstáculos para ampliar a diversidade das partidas.

Essas possibilidades podem orientar etapas futuras sem alterar a proposta central: ensinar operações e seus símbolos por meio da interação direta com a mecânica do Snake.

## 18. Ajustes da versão final (N3)

O grupo não recebeu a ficha técnica da outra equipe nem a devolutiva do professor. Os ajustes abaixo vieram dos testes do próprio grupo com a versão anterior.

| Problema observado na versão anterior | Ajuste na versão final | Efeito para quem joga |
|---|---|---|
| O jogo não apresentava personagem nem motivo para as contas | Tela de história com Numi e o Reino dos Números | O objetivo ganha contexto antes da primeira partida |
| A cobra já saía andando, sem tempo de ler a primeira conta | Contagem `3, 2, 1, VAI!` e dica de controles na tela | Quem joga pela primeira vez entende o que fazer antes de se mover |
| Respostas podiam nascer coladas na cabeça da cobra ou na parede | Distância mínima da cabeça, da borda e entre as respostas | A escolha passa a depender da conta, não da sorte |
| O erro mostrava apenas o número correto | Mensagem com a conta resolvida e a operação que gera a alternativa errada, mais uma pausa curta | O erro reforça a diferença entre os sinais, que é o objetivo pedagógico |
| Não havia som | Efeitos, trilha em loop e tecla `M` para silenciar | Acerto, erro e subida de nível ficam perceptíveis sem olhar para o texto |
| A subida de nível passava despercebida | Aviso sobre o campo dizendo qual operação foi liberada | O jogador sabe por que as contas mudaram |
| A pontuação se perdia ao fim da partida | Recorde salvo e exibido no menu, na partida e no Game Over | Há um motivo para jogar de novo |
| Duas teclas rápidas eram ignoradas | Fila de até dois comandos de direção | Curvas fechadas respondem como o jogador espera |
| A história pedia "devolver a ordem ao reino", mas a partida não tinha meta nem fim | Aventura em 4 capítulos de 10 acertos, com cena de entrada em cada um, barra do reino, cena final e tela de vitória | O jogador sabe o que está tentando alcançar e o jogo se fecha |
| O "Como jogar" era uma tela só de texto | Cinco passos com cenas animadas, mostrados antes da primeira partida | Quem joga pela primeira vez vê o que fazer em vez de ler |
| A história era só texto | Quatro cenas ilustradas com a imagem abrindo aos poucos e legenda | O universo e o conflito ficam visíveis antes da partida |
| As contas tinham sempre o mesmo formato e alternativas muito distantes | Uma operação nova por capítulo, termo faltando a partir do capítulo 3, alternativas próximas a partir do nível 3 e Núcleo Infernal com duas operações | A dificuldade matemática cresce junto com a velocidade |
| O visual era de blocos parados, sem movimento nem brilho | Cobra em blocos arredondados com olhos, brilho neon, partículas, tremor de tela, fundo animado e transições | O jogo fica mais agradável de olhar e cada ação tem resposta visível |
| Jogar bem não mudava nada na tela | Sequência de acertos visível, com cores neon que mudam a cada 5 acertos seguidos | Jogar sem errar é recompensado visualmente |
| Bater na parede encerrava a partida mesmo com 3 vidas | Colisão custa uma vida e Numi recomeça pequena | Quem está aprendendo erra o controle sem perder todo o progresso |
| Só existia um jeito de jogar | Modos Aventura, Treino + − e Treino × ÷, com velocidade Calma, Normal ou Rápida | Dá para praticar só o conteúdo em que há dificuldade, no ritmo de cada um |
| O Game Over mostrava apenas totais | Acertos por sinal e dica de qual sinal treinar | O resultado aponta onde melhorar |
| Só era possível jogar pelo editor da Godot | Exportação Web e executável para Windows | O jogo abre no navegador ou com dois cliques, sem instalar a Godot |
