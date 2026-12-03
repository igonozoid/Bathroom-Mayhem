# Distribuição de testes

Atualizado em: 2026-12-02

## Estratégia

- **GitHub privado:** código, documentação e histórico; trabalho atual no branch `visual-codigo`.
- **itch.io restrito:** canal de teste, só depois de uma build aprovada.
- **Linux x86-64:** teste local atual.
- **Android e navegador:** próximos alvos; o renderizador Compatibility já serve aos dois.
- **Play Store:** fora do escopo da primeira versão.

O GitHub não deve conter credenciais, keystores ou senhas.

## Presets

- `Linux Test`: executável ELF com `.pck` ao lado.
- `Android Test APK`: ARM64, retrato.

Os dois excluem `assets/`, `tools/` e `_original/`, que o jogo não usa.

## Geração pela linha de comando

Na raiz do projeto:

```bash
mkdir -p builds/linux
godot --headless --path . --export-debug "Linux Test" builds/linux/BathroomMayhem.x86_64
```

O arquivo `BathroomMayhem.pck` precisa ficar ao lado do executável.

## Roteiro mínimo de teste

- [ ] Executável abre fora do editor, em retrato.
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
