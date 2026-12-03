# Histórico de mudanças

Mudanças relevantes no projeto e em sua documentação.

## 2026-12-03

### Adicionado

- Cinco quedas diferentes (castelo, cachorro, banhista, gaivota e Code Brown), com o corpo girando e poses esdrúxulas no chão.
- Sons de grito, vômito, choro, peido de verdade, jato jorrando, latido, ronco de quem dorme, "yep!" e "opa!"; cada um se anuncia ao aparecer.
- Respingos que grudam na tela e escorrem, poeira, estrelinhas, brilhos e nuvem de peido (adaptados do IRONVEIL); vibração no celular.
- Barra de pressão grossa e animada, com barriguinha aflita, e mapa de avanço até o WC com a marca do recorde.
- Menu com configurações e sair; pausa (botão, Esc, P, "voltar" do Android, app em segundo plano).
- Busto com balanço.
- Versão 0.3.0 no GitHub e no itch.io.
- 0.3.1: o APK pede a permissão de vibrar; sem ela o Android fechava o jogo na primeira queda.

- Som todo gerado por código (`audio/som.gd`): trilha praiana em loop que fica abafada no menu, acelera com a pressão e freia como fita na queda; ondas do mar; efeitos de pulo, deslize, itens, gaivota, ronco, coração, alívio, queda, vitória e descarga; botão de som no menu.
- Destaque dos perigos à frente: anel vermelho pulsando no chão e placa de "!"; halo vermelho no café.

### Mudado

- Pulo agora é arrastar para cima; o toque duplo dá o peido sem pular junto.
- Praia na hora dourada: céu azul, mar turquesa, areia clara, menos vinheta.
- A gaivota entra alta, contra o céu, e mergulha em curva até a altura da cabeça, com sombra no chão e contorno escuro.

## 2026-12-02

### Mudado

- Jogo refeito sem sprites: tudo é desenhado por código no estilo de IronVeil e HollowVeil (praia ao entardecer, luz 2D, pós-processamento, 360 × 640 com pixel visível, renderizador Compatibility).
- Luana redesenhada com corpo atlético e rabo de cavalo; fica no terço esquerdo da tela.
- Mecânicas trazidas do protótipo anterior: pulo curto e longo, deslize (o gesto agora cancela o pulo), pressão, alívio por toque duplo, papel, água de coco, café, castelo, cachorro, banhista, gaivota e banheiro a 340 m.
- Placar com distância, recorde salvo, dignidade, papel e caos; reinício por toque.
- Documentação atualizada para a direção nova: README, cânone, Art Bible, escopo, tarefas, decisões, distribuição e página do itch.io; planos antigos da fase em sprites removidos.
- Exportação deixa de empacotar `assets/` e `tools/`.
- Repositório voltou a ser privado.
- Builds de Windows, macOS, Linux e Android pelo GitHub Actions, com Release e envio ao itch.io a cada tag `v*`; versão 0.2.0.
- Abertura com emblema e logo desenhados por código, menu e tutorial; ícone novo.
- Página do itch.io no padrão de IronVeil e HollowVeil: capa, banner, fundo, emblema, logo, ícone, oito telas, dois GIFs e textos em `docs/itch/`, gerados pelo próprio jogo (`tools/itch/captura.tscn`) e por `docs/itch/make_itch_art.py`.
- `scenes/main.tscn` e `scripts/main.gd` saíram do jogo; o protótipo em sprites fica no histórico.
- Material dos chats de conceito (`references/`), artes antigas (`assets/`) e o manifesto delas saíram do repositório; ficam só na máquina do autor.

## 2026-09-18

### Adicionado

- estrutura inicial de documentação;
- escopo provisório para uma versão publicável;
- backlog priorizado;
- registro de decisões.
- projeto Godot 4.7 editável com cena principal e script de gameplay;
- atlas original de sprites com temática de banheiro;
- protótipo vertical com movimento, coleta, obstáculos, perigo e reinício;
- `.gitignore` para arquivos gerados pelo Godot e builds locais.
- configuração mobile em retrato com resolução lógica 540 × 960;
- controle virtual por toque/arraste e reinício por toque;
- HUD responsivo com ancoragem e margens para telas móveis.
- preset `Android Test APK` para builds ARM64 de desenvolvimento;
- estratégia de distribuição por itch.io restrito/não listado e código no GitHub privado;
- roteiro mínimo de instalação e teste em aparelho físico.
- ambiente local de exportação Android sem `sudo`;
- primeiro APK ARM64 de teste, assinado e verificado.
- portões de qualidade e modo de captura visual automatizada pelo renderizador real.
- correção de tiles cortados na borda e aumento de contraste das instruções móveis após inspeção visual.
- direção estética oficial em cartoon 2D tropical;
- folha-base de 12 poses da Luana com identidade canônica;
- tileset e props de Beach Run;
- logo `Bathroom Mayhem: Full Pressure`, ícone Android e atlas de HUD;
- ícone do aplicativo configurado no projeto Godot.
- background vertical inicial de Beach Run e atlas de efeitos de movimento/Pressure.

## 2026-09-19

### Corrigido

- cânone restaurado como auto-runner 2D lateral sempre para a direita;
- joystick/arraste marcados como direção descartada;
- APK top-down marcado como obsoleto para avaliação de gameplay;
- controles canônicos registrados: tap, hold, swipe down e duplo toque.
- cena principal reconstruída como auto-runner lateral em retrato; joystick e movimento livre removidos do código.
- loop inicial de Pressure, pulo variável, slide, Controlled Relief, coleta, falha, sucesso e reinício implementado.
- escala de Luana reduzida e caixas de colisão recalibradas para abrir a visão frontal em retrato.
- ciclo terrestre limitado a três poses coerentes da folha com alfa real, removendo os recortes instáveis.

### Adicionado

- `CANON.md` como fonte de verdade local;
- pasta local de referências do conceito, sem importação pelo Godot;
- pranchas recuperadas de Luana, Zaya, Rebecca, Nina e Theo organizadas como referências canônicas;
- manifesto e hashes SHA-256 para auditoria do arquivo.
- auditoria das imagens de referência do conceito;
- catálogo visual por imagem com separação entre cânone, conceito, estudo, referência narrativa, contradição e duplicata;
- identificação de 44 conteúdos únicos, uma duplicata exata e versões contraditórias de Rebecca/Aurora;
- seleção explícita das referências que podem orientar o vertical slice.
- configuração inicial de Git/Git LFS com exclusão da engine portátil, builds e segredos;
- licença proprietária e registro inicial de componentes de terceiros;
- rascunho completo da página de teste no itch.io;
- roteiro de criação dos projetos GitHub/itch.io e script de publicação com bloqueio do APK obsoleto.
- repositório privado `igonozoid/Bathroom-Mayhem` criado e sincronizado na branch `main`;
- referências visuais enviadas via Git LFS com verificação íntegra;
- página `bathroom-mayhem-full-pressure` criada no itch.io em modo Draft, ainda sem APK.
- obstáculos de gameplay com leitura própria: turista distraído (pulo), cachorro (pulo) e gaivota (slide).
- sprites transparentes de cachorro e gaivota integrados em `assets/art/obstacles/`.
- APK ARM64 de teste renovado em `builds/android/BathroomMayhem-test.apk` após a revisão visual.
- quatro sprites V2 transparentes da Luana: dois de corrida, pulo curto e pulo longo.
- splash, menu principal e tutorial de gestos antes da corrida.
- parallax de praia em três velocidades e animação visual de turista, cachorro e gaivota.
- dois quadros adicionais de corrida para ciclo de quatro fases da Luana.
- quatro quadros adicionais para expandir a corrida da Luana para oito fases.

### Alterado

- pulo curto e prolongado agora usam impulso, sustentação e sprites diferentes.
- fluxo de PC cobre splash, menu, tutorial, reinício e gameplay com Enter/Espaço, seta para baixo, F e R.
- força e sustentação de pulo aumentadas para superar obstáculos com margem legível.
- referências do conceito organizadas por pasta, sem arquivos PNG soltos na raiz.
- versão de APK reclassificada como protótipo técnico, não candidata à publicação, por falta de coesão visual e revisão em tela real.
- cenário Beach Run V2 e turista V2 integrados para substituir fundo vazio e obstáculo desenhado em código.

### Alterado

- conceito anterior foi marcado para revisão após uma mudança drástica de direção.
