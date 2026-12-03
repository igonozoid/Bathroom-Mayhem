# Bathroom Mayhem

Auto-runner 2D lateral para celular, em retrato: Luana precisa atravessar a praia e chegar ao banheiro antes que a pressão vença.

## Estado atual

- Engine: Godot 4.7 stable, renderizador Compatibility
- Resolução interna 360 × 640 (pixel visível), janela de 540 × 960 no desktop
- Visual: 100% desenhado por código, no estilo de IronVeil e HollowVeil
- Jogável do começo ao fim: abertura com menu e tutorial, corrida de 340 m, vitória no banheiro, derrota por obstáculo ou pressão, reinício por toque
- Builds de Windows, macOS, Linux e Android pelo GitHub Actions; tag `v*` publica no itch.io
- Testado no Linux; celular e navegador ainda não testados
- Branch de trabalho: `visual-codigo` (o `main` guarda o protótipo anterior em sprites)

## Como rodar

```bash
godot --path .
```

Toque/clique ou espaço: pular (segurar = mais alto) · arrastar para baixo ou seta para baixo: deslizar · toque duplo ou `F`: alívio · `R`: reiniciar.

## Estrutura

| Arquivo | Função |
| --- | --- |
| `fase_praia.tscn` | cena principal |
| `luana.gd` | movimento, controles, pressão e desenho da Luana |
| `gerenciador_praia.gd` | obstáculos, itens, banhistas, gaivotas e banheiro |
| `fundo_praia.gd` | praia ao entardecer em camadas, com luzes |
| `manchas.gd` | gotas e manchas que ficam na areia |
| `placar.gd` | HUD, recorde e tela de fim |
| `menu.gd` | abertura, menu e tutorial |
| `gfx/` | luz 2D, pós-processamento (shader do HollowVeil), emblema e logo |
| `fontes/` | Noto Serif Display Black, do logo (SIL OFL 1.1) |
| `icones/` | ícone do jogo, gerado a partir do emblema |
| `docs/itch/` | página do itch.io: textos, imagens e scripts que as geram |
| `tools/itch/` | captura das imagens da página pelo próprio jogo |
| `assets/` | sprites do protótipo anterior; não são usados pelo jogo |

## Documentação

- [Cânone do projeto](CANON.md)
- [Art Bible](ART_BIBLE.md)
- [Escopo](SCOPE.md)
- [Tarefas](TASKS.md)
- [Decisões](DECISIONS.md)
- [Histórico de mudanças](CHANGELOG.md)
- [Portões de qualidade](QUALITY_GATES.md)
- [Distribuição de testes](DISTRIBUTION.md)
- [Configuração do GitHub e itch.io](GIT_AND_ITCH_SETUP.md)
- [Página do itch.io](docs/itch/PAGINA.md)
- [Créditos e componentes de terceiros](THIRD_PARTY_NOTICES.md)
- [Manifesto de assets (arquivo)](ASSET_MANIFEST.md)
- [Entrada de referências do chat 00](references/from_chat_00/README.md)

Documentos históricos, superados pela direção atual: [plano de 7 dias](PLAN_7_DAYS.md), [recuperação](RECOVERY_PLAN.md), [reinício da produção visual](ART_PIPELINE_RESET.md), [plano de arte do prólogo](PROLOGUE_ART_PLAN.md) e [especificação de animação](CHARACTER_ANIMATION_SPEC.md).
