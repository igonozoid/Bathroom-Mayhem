# Cânone do projeto

Atualizado em: 2026-12-02

Este documento prevalece sobre protótipos temporários ou textos antigos que o contradigam.

## Produto

- **Franquia:** Bathroom Mayhem
- **Capítulo 1:** Full Pressure
- **Engine:** Godot 4.7, renderizador Compatibility
- **Plataforma de teste atual:** Linux x86-64
- **Plataformas futuras:** Android e navegador
- **Orientação:** retrato, mobile-first
- **Resolução interna:** 360 × 640, ampliada sem filtro (pixel visível); câmera com zoom para manter a física em 540 × 960
- **Gênero:** auto-runner/plataforma 2D de visão lateral
- **Stage inicial:** Beach Run, ao entardecer
- **Protagonista:** Luana

## Premissa

Luana marcou um encontro na praia, sofre uma emergência intestinal e precisa alcançar um banheiro atravessando uma praia cada vez mais caótica. O tom é satírico, acelerado e cartunesco.

## Loop

`RUN → JUMP → SLIDE → DODGE → COLLECT → MANAGE PRESSURE → CAUSE MAYHEM → REACH TOILET`

Luana corre automaticamente para a direita. O jogador não controla direção horizontal nem usa joystick virtual.

## Controles de uma mão

- arrastar para cima: pulo (segurar o dedo: pulo alto);
- arrastar para baixo: deslizar (no ar, derruba Luana e o deslize começa ao tocar o chão);
- toque duplo sem arrastar: peido de alívio (`Controlled Relief`), sem pular junto;
- botão II, Esc, P ou "voltar" do Android: pausa;
- toque na tela de resultado: reinício imediato.

Teclado, para desenvolvimento:

- espaço ou seta para cima: pulo (segurar = mais alto);
- seta para baixo: deslizar;
- `F`: `Controlled Relief`;
- `R`: reinício.

## Câmera

Luana fica no terço esquerdo da tela vertical, na metade inferior. O mundo se desloca para a esquerda, deixando espaço visível à frente e acima.

## Sistemas centrais

### Pressure

`CALMA → PRESSÃO → URGENTE → PÂNICO → CODE BROWN`

Começa em 16 e sobe 5,9 por segundo. Em 100, Luana cai (derrota "CODE BROWN!"). A pressão acelera a corrida, muda a expressão e, perto do fim, distorce as bordas da imagem.

### Itens

- papel higiênico: −4 de pressão e +1 papel;
- água de coco: −12;
- café: +14.

### Obstáculos

- castelo de areia, cachorro e banhista deitado: pular;
- gaivota: entra alta e mergulha até a altura da cabeça quando Luana se aproxima; deslizar ou pulo alto.

Perigos à frente ganham anel vermelho pulsando no chão e placa de "!"; o café ganha halo vermelho.

### Controlled Relief

Reduz 24 de pressão, custa 9 de Dignity e recarrega em 3 s. Espanta banhistas e gaivotas próximos; cada um soma Mayhem.

### Dignity e Mayhem

Pontuação humorística, mostrada no fim. Não funcionam como vida.

### Fim de partida

- banheiro a 340 m (50 px = 1 m): vitória "SANTO TRONO!";
- obstáculo ou Code Brown: Luana cai do jeito de cada obstáculo (castelo: de cara, bunda para cima; cachorro: cambalhota e sentada de pernas para o ar; banhista: estrela girando e escorpião; gaivota: de costas pedalando; Code Brown: trava de pernas cruzadas e explode), jorra, e a praia reage (banhistas correm, vomitam ou choram; gaivotas fogem).

## Pilares

1. Jogável confortavelmente com uma mão.
2. Urgência crescente e legível.
3. Humor físico e escatológico sempre cartunesco.
4. Perder também precisa ser divertido.
5. Reinício quase instantâneo.
6. Sessões curtas e rejogáveis.
7. O corpo de Luana nunca é a piada; a situação é.

## Estado do MVP

Feito: auto-run, pulo variável, deslize, Pressure, alívio, papel, água e café, quatro obstáculos, banhistas que reagem, banheiro com vitória, derrota, recorde e reinício por toque.

Também feito: menu com configurações (volumes, efeitos de tela, partículas, vibração, apagar recorde), pausa, barra de pressão animada com mapa de avanço; abertura com emblema e logo, menu e tutorial (mostrado na primeira partida); depois da primeira partida, o reinício vai direto para a corrida.

Som: trilha procedural que acelera com a pressão, ondas e efeitos para cada ação; liga e desliga no menu.

Falta: teste em celular, exportação e publicação.
