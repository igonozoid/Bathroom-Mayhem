# Escopo da versão publicável

Atualizado em: 2026-12-02

## Objetivo

Uma versão curta e publicável de Bathroom Mayhem: o jogo inicia, comunica a proposta rapidamente, permite vencer ou perder e oferece reinício claro.

## Alvo

- Plataforma de teste: Linux x86-64; depois Android e navegador.
- Orientação: retrato, resolução interna 360 × 640.
- Gameplay: auto-runner 2D lateral; Luana corre sempre para a direita.
- Controles: toque curto, toque segurado, arrastar para baixo e toque duplo; sem joystick.
- Teclado: apenas para desenvolvimento no desktop.
- Margem segura: 18 px lógicos para HUD.

## Critérios mínimos de publicação

- [ ] Executa na plataforma-alvo sem depender do editor.
- [x] Fluxo completo com abertura: início, gameplay, fim e reinício.
- [x] Fluxo de partida: gameplay, vitória ou derrota e reinício.
- [x] Controles apresentados ao jogador (aviso no começo da corrida).
- [x] Não há bloqueios conhecidos no caminho principal.
- [ ] Interface legível em 9:16, 19.5:9 e 20:9.
- [ ] Controles por toque testados em aparelho real.
- [x] Sem controle horizontal manual ou joystick.
- [x] Auto-run, pulo variável, deslize e alívio funcionam no Linux.
- [ ] HUD respeita recortes de tela em aparelho real.
- [ ] Áudio com controle de volume, se incluído.
- [ ] Créditos e licenças registrados para a build final.
- [ ] Build final testada fora da pasta do projeto.
- [x] Página de publicação com descrição, imagens e instruções (falta montar no itch.io).

## Fora do escopo por padrão

- multiplayer;
- contas, servidor ou ranking on-line;
- múltiplos modos de jogo;
- narrativa extensa;
- várias fases ou personagens jogáveis;
- sistemas persistentes além do recorde;
- polimento que não afete clareza, estabilidade ou publicação.

## Definition of Done

Uma tarefa só está concluída quando funciona no fluxo real do jogo, foi verificada e não introduz erro impeditivo conhecido.
