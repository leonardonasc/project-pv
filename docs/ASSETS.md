# Inventário de assets

Inventário resumido de `assets/`, inspecionada sem alterar sua estrutura. Há 147 PNGs, 1 GIF, 1 SVG provisório da Fase 01 e 1 metadado `.import`.

## Personagem integrado

Os quatro PNGs mantidos em `assets/characters/player/` são spritesheets de personagens humanoides em pixel art. `character1.png`, `character2.png` e `character3.png` foram confirmados pelo usuário como pertencentes ao pacote Kettoman. O jogo integra `kettoman/character1.png`, sem alterar o PNG original:

| Arquivo | Dimensões | Grade aparente | Observação visual |
|---|---:|---:|---|
| `bloomseed/character.png` | 224×544 | 14×34 quadros aparentes de 16×16 | Bloomseed; não integrado. |
| `kettoman/character1.png` | 192×192 | 6×6 quadros de 32×32 | Personagem escolhido (ciano/laranja). |
| `kettoman/character2.png` | 192×192 | 6×6 quadros de 32×32 | Variante clara/laranja, não integrada. |
| `kettoman/character3.png` | 192×192 | 6×6 quadros de 32×32 | Variante escura/violeta, não integrada. |

Na inspeção visual ampliada da folha Kettoman, as linhas 0, 2 e 4 parecem conter dois quadros de idle; as linhas 1, 3 e 5 contêm seis quadros de caminhada. A leitura implementada é: linha 0 baixo, linha 2 lateral, linha 4 costas; linhas 1/3/5 correspondem às mesmas direções para caminhada. O lateral é espelhado para esquerda/direita. Este mapeamento visual está funcional e coberto por testes de grade/estado, mas ainda precisa de conferência manual dentro do jogo.

## Ambiente e cenários

`assets/environments/Tilesets/` contém `ALL_Tileset.png` (624×528), `Cliff_Tileset.png` (208×192), `Grass_Tileset.png` (304×336), `Tilled_Ground_Tileset.png` (176×96), `Water_Tileset.png` (320×368) e `Preview_Water_Tileset.gif` (prévia animada). Sugerem tiles de terreno, grama, terra arada, água e desníveis; confirmar tamanho de tile e layout ao importar.

Também há props estáticos (árvores, arbustos, pedras, cercas, barris, móveis e objetos), props animados (baús e itens aquáticos) e estrutura (paredes/pisos, portas, janelas e degraus). São recursos potenciais para protótipos de cenário; não autorizam mecânicas de baú, agricultura ou interação.

## Outras categorias

- `mobs/Animals/`: galinha e vaca com arquivos nomeados idle, walk, eat, pet e sleep.
- `mobs/Enemies/`: Bat e Slime com arquivos nomeados idle/walk, alert, attack, hit, jump/leap e death. Não são autorização para combate ou para definir criaturas do universo.
- `icons/Icons.png` (112×96), ícones de ferramentas (128×80) e armas (80×48).
- `equipment/Tools/`: machado, enxada, picareta, foice e regador em variantes Wood/Iron/Gold e direções Down/Side/Up; folhas de 4 ou 5 quadros.
- `equipment/Weapons/`: espada com sequências Slash e Stab, variantes e direções.
- `provisional/`: `interior free.png` (160×80) e o placeholder original `player_directions.svg` com metadados de importação.

## Licença e uso

**Kettoman — 3 Free Pixel Characters Pack (32x32):** origem confirmada pelo usuário na [página oficial](https://kettoman.itch.io/free-pixel-characters-pack-32x32). A página autoriza uso pessoal e comercial; proíbe redistribuir ou revender os assets isolados ou dentro de outro pacote. A página não exige atribuição. Os PNGs originais permanecem locais e não foram adicionados ao commit.

**Bloomseed — Cocophany:** os termos da [página oficial](https://cocophany.itch.io/bloomseed) permitem produtos comerciais, exigem crédito (exemplo indicado pela autora: “Assets from Bloomseed by Cocophany”) e proíbem redistribuir/vender o pacote ou conteúdo mesmo modificado. Não integrado.

**Cozy Interiors LITE — glintapps:** a página oficial informa uso pessoal/comercial sem atribuição, proíbe revenda/redistribuição dos arquivos e veda uso para treinamento de IA. Fonte: [página oficial](https://glintapps.itch.io/cozy-interiors-lite-free).

Não foram encontrados arquivos locais de licença; os termos acima foram confirmados nas páginas oficiais. Não incluir os arquivos gráficos originais nos commits ou redistribuí-los separadamente. O pacote Kenney foi descartado e não foi utilizado.

## Recomendação

Usar o Kettoman `character1.png` para o protagonista. Validar manualmente o mapeamento visual durante jogo. Considerar tilesets e props para protótipos após confirmar a grade e a licença. Manter nomes e caminhos existentes. Animais, inimigos, ferramentas, armas e ícones ficam sem integração até autorização da fase e das mecânicas correspondentes.
