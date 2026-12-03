# Registro de decisões

Este arquivo registra decisões que alteram escopo, arquitetura, prazo ou apresentação.

## Formato

### AAAA-MM-DD — Título

- **Decisão:** o que foi decidido.
- **Motivo:** por que foi decidido.
- **Impacto:** o que muda no projeto.
- **Revisitar:** condição que justificaria rever a decisão, ou “não”.

## Decisões

### 2026-09-18 — Sprint de 7 dias

- **Decisão:** produzir uma primeira versão publicável em 7 dias.
- **Motivo:** novo prazo do projeto.
- **Impacto:** priorizar um único loop completo, congelar funcionalidades no Dia 4 e reservar os últimos dias para estabilidade e publicação.
- **Revisitar:** somente se o prazo externo mudar.

### 2026-09-18 — Godot portable

- **Decisão:** iniciar com Godot 4.7 stable portable para Linux x86-64.
- **Motivo:** binário já disponível e validado no Dell.
- **Impacto:** a versão da engine deve permanecer fixa durante a sprint, salvo bloqueio crítico.
- **Revisitar:** apenas diante de incompatibilidade impeditiva.

### 2026-09-18 — Base de resolução mobile

- **Decisão:** usar 540 × 960 como resolução lógica, orientação retrato e escala expansível para outras proporções.
- **Motivo:** 9:16 fornece uma base leve e previsível para o protótipo, enquanto ancoragem e expansão acomodam telas móveis mais longas.
- **Impacto:** gameplay usa coordenadas lógicas; HUD fica ancorado; gestos de uma mão controlam ações e teclado serve apenas ao desenvolvimento.
- **Revisitar:** após testes em aparelhos 19.5:9 e 20:9 ou se a nova direção exigir paisagem.

### 2026-09-18 — Distribuição pré-loja

- **Decisão:** distribuir builds de teste como APK por uma página itch.io não listada ou restrita; manter o código em repositório GitHub privado.
- **Motivo:** permitir instalação rápida por testadores sem assumir agora o processo e as exigências da Play Store.
- **Impacto:** a sprint precisa de build Android de depuração, roteiro de instalação e teste físico; publicação em loja permanece fora do escopo.
- **Revisitar:** depois que a versão estiver estável e houver decisão sobre lançamento público.

### 2026-09-18 — Revisão antes de avanço

- **Decisão:** executar, observar e revisar cada marco antes de iniciar o seguinte.
- **Motivo:** evitar que erros técnicos ou visuais se acumulem durante a sprint curta.
- **Impacto:** compilação isolada não encerra uma tarefa; mudanças visuais exigem inspeção e builds Android exigem teste físico antes de distribuição.
- **Revisitar:** não.

### 2026-09-19 — Restaurar o auto-runner canônico

- **Decisão:** Luana corre automaticamente para a direita em visão lateral; remover movimentação livre e joystick virtual.
- **Motivo:** esta é a direção definida no conceito e necessária para controle confortável com uma mão.
- **Impacto:** o protótipo top-down atual e seu APK ficam obsoletos; código, cena e testes precisam ser reconstruídos para tap/hold/swipe/duplo toque.
- **Revisitar:** somente se um playtest físico demonstrar problema estrutural.

### 2026-12-02 — Visual desenhado por código, no estilo de IronVeil e HollowVeil

- **Decisão:** substituir os sprites em PNG por desenho 100% em código, com luz 2D, pós-processamento e resolução interna 360 × 640.
- **Motivo:** dar ao jogo a mesma identidade visual dos outros jogos do autor.
- **Impacto:** `assets/` deixa de ser usado pelo jogo e sai do repositório; Art Bible reescrita.
- **Revisitar:** não.

### 2026-12-02 — Luana atlética

- **Decisão:** Luana deixa de ser chubby; corpo atlético e rabo de cavalo.
- **Motivo:** a versão chubby desenhada por código ficou estranha; o autor liberou sair da ficha antiga.
- **Impacto:** cânone e Art Bible atualizados.
- **Revisitar:** só a pedido do autor.

### 2026-12-02 — Luana no terço esquerdo da tela

- **Decisão:** câmera adiantada 158 px; Luana fica à esquerda.
- **Motivo:** mais espaço para ver o que vem pela frente.
- **Impacto:** fundo e desenho dos elementos acompanham o mesmo deslocamento.
- **Revisitar:** não.

### 2026-12-02 — Deslize cancela o pulo

- **Decisão:** o toque pula na hora; arrastar para baixo no ar derruba Luana e o deslize começa ao tocar o chão.
- **Motivo:** no protótipo anterior o toque já pulava, e o deslize por gesto quase nunca acontecia.
- **Impacto:** deslize confiável com uma mão.
- **Revisitar:** após teste em celular.

### 2026-12-02 — Versão principal e repositório

- **Decisão:** a versão principal é a do branch `visual-codigo`; o `main` guarda o protótipo em sprites. O repositório voltou a ser privado.
- **Motivo:** escolha do autor.
- **Impacto:** trabalho novo vai para `visual-codigo`.
- **Revisitar:** quando o branch for integrado ao `main`.

### 2026-12-03 — Só o necessário no repositório

- **Decisão:** o repositório é público e guarda só o que o jogo e sua documentação precisam. Material dos chats de conceito e artes antigas ficam fora do GitHub e do itch.io.
- **Motivo:** escolha do autor.
- **Impacto:** `references/`, `assets/` e `ASSET_MANIFEST.md` saíram do Git e estão no `.gitignore`.
- **Revisitar:** não.
