# Snake Math

## Sobre o projeto

Snake Math é um jogo sério educacional que combina a movimentação clássica do Snake com resolução de operações matemáticas. A cada rodada, duas respostas aparecem no campo e o jogador deve conduzir a cobra até a alternativa correta.

## Equipe

- Felipe Kock Mendonça
- Guilherme Peiter
- Matheus Tonolli Cordeiro

## Requisitos

- Godot Engine 4.2 ou superior (Godot 4.x)
- Não requer plugins, addons ou assets externos

## Como jogar sem instalar nada

Abra a versão web: **https://felipekockmendonca.github.io/snake_math/**

A pasta `docs/` contém o jogo exportado para navegador (é dela que o GitHub Pages publica).

**Windows:** extraia `executavel/SnakeMath_Windows.zip` e abra `SnakeMath.exe`. Não precisa instalar nada. Se o Windows mostrar o aviso do SmartScreen, clique em "Mais informações" e "Executar assim mesmo".

Para rodar a versão web no próprio computador, entre na pasta `docs/` e sirva os arquivos por HTTP (abrir o `index.html` com dois cliques não funciona):

```
cd docs
python -m http.server 8000
```

Depois acesse `http://localhost:8000` no navegador.

## Como executar pelo código-fonte

1. Abra o Godot Engine.
2. Importe o arquivo `project.godot` desta pasta.
3. Abra o projeto.
4. Execute com F5. Também é possível abrir uma cena e executar com F6.

## Controles

- WASD ou Setas: movimentar a cobra
- ESC: pausar ou continuar
- M: ligar ou desligar o som
- F11: tela cheia (versão desktop)

## História

No Reino dos Números, os sinais se embaralharam. Numi, a pequena cobra, ainda lembra o que cada sinal significa, e o jogador a guia até a resposta certa de cada conta.

## Mecânicas

- A partida começa com uma contagem 3, 2, 1 e mostra os controles na tela.
- Ao errar, o jogo mostra a conta resolvida e de qual operação veio o número escolhido (ex.: `8 - 6 = 2 • 14 seria 8 + 6`).
- Modos: Aventura (quatro capítulos, cada um com as suas operações), Treino + − e Treino × ÷, com velocidade Calma, Normal ou Rápida.
- A Aventura tem 4 capítulos de 10 acertos, cada um aberto por uma cena ilustrada: Vale da Soma (+ −), Torres da Multiplicação (×), Ponte da Divisão (÷ e termo faltando) e Núcleo Infernal (contas com duas operações, como `6 + 2 × 2`). Completar os 40 acertos mostra a cena final do reino restaurado.
- Os treinos terminam com 30 acertos.
- A partir do nível 3 as alternativas ficam mais próximas da resposta; no capítulo 3 aparecem contas com termo faltando (`8 + ? = 14`).
- A cada 5 acertos seguidos sem perder vida, Numi muda de cor.
- A história e o Como Jogar são apresentados em cenas ilustradas antes da primeira partida.
- O Game Over mostra os acertos por sinal e qual sinal treinar; na vitória, de 1 a 3 estrelas conforme as vidas que sobraram.
- O recorde do modo Aventura fica salvo no computador.
- A cobra anda automaticamente em uma grade, cresce ao acertar e não pode inverter a direção imediatamente.
- Cada operação possui exatamente duas respostas no campo: uma correta e uma alternativa plausível.
- Acertos concedem 10 pontos; erros matemáticos removem uma das três vidas.
- Colisões com parede ou com o próprio corpo custam uma vida e a cobra volta ao tamanho inicial.
- A cada cinco acertos o nível sobe e a velocidade aumenta com limite seguro; na Aventura, as operações novas chegam a cada capítulo.
- Divisões são sempre exatas e subtrações não geram resultado negativo.

## Modo demonstração

O preset de exportação `Windows Demo` gera uma versão em que o modo Aventura joga sozinho (piloto automático que busca o menor caminho até a resposta certa). Serve para apresentar o jogo do início ao fim; os modos de treino continuam jogáveis normalmente.

## Estrutura

- `scenes/`: menu, história, tutorial, escolha de modo, partida, final e Game Over.
- `scripts/mode_select.gd`: escolha de modo e velocidade.
- `scripts/intro.gd`, `scripts/ending.gd`: cenas de história e de final.
- `scripts/scene_art.gd`: ilustrações animadas da história e do Como Jogar, desenhadas por código.
- `scripts/sfx.gd`: efeitos sonoros e trilha gerados por código.
- `docs/`: versão exportada para navegador.
- `executavel/`: versão para Windows.
- `GDD_SnakeMath.md`: Game Design Document atualizado (a seção 18 lista os ajustes da versão final).
- `scripts/snake.gd`: movimento, crescimento, desenho e colisões da cobra.
- `scripts/math_manager.gd`: geração e validação das operações e alternativas.
- `scripts/game.gd`: integração, HUD, respostas, pontuação, vidas, níveis e pausa.
- `scripts/main_menu.gd`, `tutorial.gd` e `game_over.gd`: fluxo das interfaces.
- `scripts/ui_factory.gd`: identidade visual compartilhada.
- `scripts/background_fx.gd`, `scripts/burst.gd`: fundo animado e partículas.
- `scripts/game_state.gd`: resultado da partida, recorde salvo e registro da história já vista.

