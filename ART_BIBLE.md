# Art Bible — Bathroom Mayhem

Atualizado em: 2026-12-02

## Direção

Semirrealismo vetorial cinematográfico, **100% desenhado por código** em Godot, na mesma linguagem de IronVeil e HollowVeil: formas compostas, luz dramática, profundidade em camadas e pixel visível. Não usar sprites rasterizados como solução padrão.

O humor vem da situação e das reações, nunca do corpo dos personagens.

## Linguagem visual

- resolução interna 360 × 640, ampliada sem filtro;
- sem contorno: a forma se lê por massa, sombra e contraluz quente;
- cada parte tem base, sombra e uma linha de luz;
- luz 2D (`gfx/luz.gd`) com tremulação leve em postes e quiosques;
- `CanvasModulate` escurece a cena para o entardecer;
- pós-processamento (`gfx/post.gdshader`, do HollowVeil): brilho, gradação de cor, vinheta e grão; o pânico fecha e avermelha as bordas;
- o que não muda é desenhado uma vez só; só redesenha o que se mexe.

## Marca

- **Emblema** (`gfx/emblema.gd`): medalhão com moldura de azulejo verde-água e rebites de latão; dentro, a praia ao entardecer e Luana em silhueta correndo para o WC. É desenhado por código e vira o ícone do jogo.
- **Logo** (`gfx/logo.gd`): BATHROOM / MAYHEM em Noto Serif Display Black, com gradiente de pôr do sol (creme, laranja, coral) e contorno escuro; FULL PRESSURE em verde-água espaçado.
- **Página do itch.io**: mesma estrutura de IronVeil e HollowVeil (emblema no alto, título com gradiente, subtítulo, linha e trechos separados por ponto). Ver `docs/itch/PAGINA.md`.

## Paleta da praia

- céu: índigo no alto, magenta, laranja e dourado no horizonte;
- mar: reflexo do sol em faixas, espuma rosada;
- areia: caramelo que escurece em direção à câmera;
- luzes: amarelo quente; banheiro em verde-água;
- vegetação: verde fechado, quase silhueta.

## Camadas

| Camada | Conteúdo | Velocidade |
| --- | --- | --- |
| Céu | gradiente, estrelas, sol | fixa |
| Nuvens | faixas horizontais | 0,04× |
| Horizonte | ilhas, cidade com janelas acesas | 0,12× |
| Mar | ondas, reflexo, veleiro | 0,22× |
| Praia | areia, palmeiras, quiosques, guarda-sóis, postes, varal de lâmpadas | 1× (iluminada) |
| Primeiro plano | capim escuro | 1,35× |

## Luana

- adulta, cerca de 19 anos;
- corpo atlético (a versão chubby foi aposentada em 2026-12-02);
- pele clara com sardas, olhos azuis, piercing na ponte do nariz;
- cabelo preto em rabo de cavalo com mechas azuis e elástico turquesa;
- regata branca com barra turquesa, short turquesa e tênis branco;
- expressão acompanha a pressão: sobrancelhas aflitas, olhos arregalados, dentes cerrados, suor;
- braços alternam com as pernas; no aperto, a mão da frente vai à barriga.

## Outros personagens

- banhistas com pele, cabelo e roupa sorteados, em escala adulta;
- reações à queda: correr, vomitar ou chorar;
- gaivota, cachorro caramelo, banhista deitado e castelo com bandeirinha.

## Evitar

- sprites ou pixel art pintada à mão misturados ao desenho por código;
- realismo fotográfico;
- humor que humilhe o corpo de Luana;
- mudança de anatomia, cabelo ou rosto entre poses;
- texto dentro de props, exceto a placa "WC".
