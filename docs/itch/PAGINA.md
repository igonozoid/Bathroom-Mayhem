# Página do itch.io — Bathroom Mayhem: Full Pressure

Textos e configurações prontos para copiar em **itch.io → Create new project**
(<https://itch.io/game/new>). Já existe um rascunho em
`https://igonoz.itch.io/bathroom-mayhem-full-pressure`: use **Edit game** nele.

## Campos principais

| Campo | Valor |
|---|---|
| **Title** | Bathroom Mayhem: Full Pressure |
| **Project URL** | `bathroom-mayhem-full-pressure` |
| **Short description / tagline** | Luana tem 340 metros de praia até o banheiro. A pressão só sobe. Um auto-runner de uma mão, todo feito por código. |
| **Classification** | Games |
| **Kind of project** | Downloadable (Windows, macOS, Linux e Android); HTML quando a versão de navegador for testada |
| **Release status** | In development |
| **Pricing** | No payments (grátis) — ou "Donate" |
| **Genre** | Action |
| **Tags** | `runner`, `endless-runner`, `comedy`, `2d`, `pixel-art`, `godot`, `mobile`, `one-button`, `beach`, `funny` |
| **AI generation disclosure** | Sim: código, arte desenhada por código e textos foram criados com ajuda de IA (Claude). |
| **Custom noun** | jogo |
| **Languages** | Portuguese (Brazil) |
| **Inputs** | Touchscreen, Keyboard, Mouse |
| **Content** | Humor escatológico cartunesco (sem nada explícito) |
| **Cover image** | `imagens/capa_630x500.png` |
| **Screenshots** | os dois GIFs e as telas `imagens/tela_*.png` (720 × 1280, em retrato) |
| **Visibility** | Draft até conferir tudo; depois Restricted (teste fechado) ou Public |

### Tema (Edit theme, na barra do topo da página)

| Opção | Valor |
|---|---|
| Banner (Header image) | `imagens/banner_960x300.png` |
| Background image | `imagens/fundo_512.png` (repetir) |
| BG color | `#140c1e` |
| BG2 color (fundo do conteúdo) | `#1e1428` |
| Text color | `#ffe9c8` |
| Link color | `#6fe0d2` |
| Button color | `#e9813f` |
| Fonte do título / do texto | Playfair Display (a mais próxima da fonte do logo) / Lato |
| Layout | conteúdo à esquerda, capturas na coluna da direita |

### Descrição formatada

Em **Edit game → Description**, troque para o modo HTML e cole `descricao.html`.

O repositório é privado, então as imagens não podem vir do GitHub: envie
`imagens/gif_corrida.gif` e `imagens/gif_desastre.gif` pelo botão de imagem do editor
e troque os dois `src="..."` do HTML pelos endereços que o itch.io gerar.

### Ícone e emblema

- `imagens/icone_1024.png`: ícone do jogo e avatar.
- `imagens/emblema_512.png` e `imagens/logo.png` (fundo transparente): para posts e devlogs.

### Arquivos para download

O GitHub Actions envia os builds sozinho a cada tag `v*` (veja abaixo). Depois do primeiro
envio, dê nomes legíveis em **Uploads**: "Bathroom Mayhem — Windows (64 bits)", "— macOS
(Intel e Apple Silicon)", "— Linux (64 bits)" e "— Android (APK)", e confira a plataforma de cada um.

---

## Descrição (texto puro, se preferir não usar o HTML)

### Português

**Luana só precisava achar um banheiro.**

Um encontro na praia, um fim de tarde lindo e uma emergência intestinal das grandes. Entre ela e o
banheiro: 340 metros de areia, castelos, cachorros, banhistas deitados, gaivotas em voo rasante — e
um quiosque vendendo café.

**Bathroom Mayhem: Full Pressure** é um auto-runner 2D jogado em retrato, com uma mão só.

- **Arraste para cima** para pular (segure para ir mais alto), **arraste para baixo** para deslizar sob as
  gaivotas e dê **toque duplo** para um *peido de alívio*.
- **A pressão só sobe.** Papel higiênico e água de coco ajudam; café é péssima ideia.
- **O alívio tem preço:** baixa a pressão, custa dignidade e espanta quem estiver por perto.
- **Perder também é espetáculo:** os banhistas correm, vomitam ou choram, e as gaivotas fogem.
- Dignidade, papel, caos e recorde no fim de cada corrida. Reinício instantâneo.
- Praia ao entardecer com **luz dinâmica**, na mesma linguagem visual de *IronVeil* e *HollowVeil*.

Tudo — personagens, cenário, luz e interface — é desenhado por código, sem nenhuma imagem pronta.

### English

**Luana just needed a bathroom.**

A beach date, a gorgeous sunset and a serious gut emergency. Between her and the restroom: 340
meters of sand, sandcastles, dogs, sunbathers, low-flying seagulls — and a kiosk selling coffee.

**Bathroom Mayhem: Full Pressure** is a one-handed 2D auto-runner played in portrait.

- **Swipe up** to jump (hold to go higher), **swipe down** to slide under seagulls, **double-tap**
  for a *relief fart*.
- **The pressure only rises.** Toilet paper and coconut water help; coffee is a terrible idea.
- **Relief has a price:** it lowers the pressure, costs dignity and scares everyone nearby.
- **Losing is a show too:** beachgoers run, throw up or cry, and the seagulls flee.
- Dignity, paper, mayhem and best distance after every run. Instant restart.
- A sunset beach with **dynamic lighting**, in the same visual language as *IronVeil* and *HollowVeil*.

Everything — characters, scenery, lighting and UI — is drawn in code, with no image files.

### Controles / Controls

| Ação | Toque | Teclado |
|---|---|---|
| Pular / jump | arrastar para cima (segure: mais alto) | espaço ou ↑ |
| Deslizar / slide | arrastar para baixo | ↓ |
| Alívio / relief | toque duplo | F |
| Reiniciar / restart | toque na tela de fim | R |

### Instalação / Installation

- **Windows**: extraia e abra `BathroomMayhem.exe` (SmartScreen: *Mais informações → Executar assim mesmo*).
- **macOS**: clique com o botão direito em *Bathroom Mayhem.app → Abrir* na primeira vez.
- **Linux**: `./BathroomMayhem.x86_64`
- **Android**: instale o APK permitindo "apps desconhecidos".

### Créditos

Design, código, arte desenhada por código e textos: IGNF Lab, com Claude (Anthropic).
Feito em Godot 4. Fonte do logo: Noto Serif Display (SIL OFL 1.1).

---

## Envio automático dos builds (GitHub → itch.io)

O workflow `.github/workflows/build.yml` gera Windows, macOS, Linux e Android em todo push e, a
cada tag `v*`, publica um Release no GitHub e envia os builds com o **butler** nos canais
`windows`, `osx`, `linux` e `android`. Configuração única:

1. Variável com o destino (já feita): `gh variable set ITCH_GAME --body "igonoz/bathroom-mayhem-full-pressure"`.
2. Chave do itch.io como secret (nunca no código): gere em **itch.io → Settings → API keys** e rode
   `gh secret set BUTLER_API_KEY -R igonozoid/Bathroom-Mayhem` (cole a chave quando pedir).
3. Publique uma versão: `git tag v0.3.0 && git push origin v0.3.0`.

Sem os secrets de assinatura Android (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_ALIAS`,
`ANDROID_KEYSTORE_PASSWORD`), o APK sai em modo de depuração, que instala normalmente por sideload.

## Como refazer as imagens

```bash
godot --path . --fixed-fps 60 res://tools/itch/captura.tscn
python3 docs/itch/make_itch_art.py
```

O primeiro comando abre uma janela, joga sozinho e grava os quadros em `docs/itch/quadros/`
(ignorada pelo Git). Rode-o numa cópia do projeto com outro `config/name` se não quiser que a
corrida automática grave um recorde no seu save.
