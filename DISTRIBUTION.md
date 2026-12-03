# Distribuição de testes

Atualizado em: 2026-12-02

## Estratégia

- **GitHub privado:** código, documentação e histórico; trabalho atual no branch `visual-codigo`.
- **itch.io restrito:** canal de teste, só depois de uma build aprovada.
- **Linux x86-64:** teste local atual.
- **Android e navegador:** próximos alvos; o renderizador Compatibility já serve aos dois.
- **Play Store:** fora do escopo da primeira versão.

O GitHub não deve conter credenciais, keystores ou senhas.

## Builds pelo GitHub

O workflow `.github/workflows/build.yml` exporta, a cada push em `main` ou `visual-codigo`:

| Preset | Saída |
| --- | --- |
| `Linux` | `BathroomMayhem.x86_64` (arquivo único, `.pck` embutido) |
| `Windows Desktop` | `BathroomMayhem.exe` (arquivo único) |
| `macOS` | `Bathroom Mayhem.app` universal (Intel e Apple Silicon), sem assinatura da Apple |
| `Android` | APK ARM; de depuração enquanto não houver keystore de release nos secrets |

Os builds ficam como artefato da execução. Numa tag `v*`, viram um Release no GitHub e vão ao
itch.io pelo butler (ver `docs/itch/PAGINA.md`).

Os presets excluem `assets/`, `docs/`, `references/`, `tools/` e `_original/`.

## Geração local

```bash
godot --headless --path . --export-release "Linux" build/linux/BathroomMayhem.x86_64
```

Precisa dos templates de exportação do Godot 4.7.2. Android exige também SDK e Java configurados no editor.

## Roteiro mínimo de teste

- [ ] Executável abre fora do editor, em retrato (Windows, macOS, Linux e Android).
- [ ] Luana corre sozinha para a direita, no terço esquerdo da tela.
- [ ] Toque curto dá pulo baixo; segurar dá pulo alto.
- [ ] Arrastar para baixo desliza, inclusive começando no ar.
- [ ] Toque duplo ou `F` aciona o alívio e espanta quem está perto.
- [ ] Papel e água baixam a pressão; café aumenta.
- [ ] Castelo, cachorro, banhista e gaivota derrubam Luana.
- [ ] Pressão cheia termina em "CODE BROWN!".
- [ ] Chegar ao banheiro mostra "SANTO TRONO!".
- [ ] Toque na tela de fim reinicia; o recorde se mantém ao reabrir o jogo.
- [ ] Desempenho estável por cinco partidas.

## Builds anteriores

O APK e o executável de 2026-09-19 são do protótipo em sprites e não devem ser distribuídos.
