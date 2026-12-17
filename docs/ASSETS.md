# Inventário de assets

Inventário resumido de `assets/`, inspecionada sem alterar sua estrutura. Há 147 PNGs, 1 GIF, 1 SVG provisório da Fase 01 e 1 metadado `.import`.

## Personagem candidato

Os quatro PNGs de `assets/characters/player/` são spritesheets de um personagem humanoide em pixel art:

| Arquivo | Dimensões | Grade aparente | Observação visual |
|---|---:|---:|---|
| `character.png` | 224×544 | 7×17 quadros de 32×32 | Maior variedade de poses; movimento e ações com ferramentas/objetos em várias orientações. |
| `character1.png` | 192×192 | 6×6 quadros de 32×32 | Variante azul/ciano; poses e ciclos direcionais curtos. |
| `character2.png` | 192×192 | 6×6 quadros de 32×32 | Variante clara/laranja; poses direcionais. |
| `character3.png` | 192×192 | 6×6 quadros de 32×32 | Variante escura/violeta; poses direcionais. |

Visualmente há quadros de frente, costas e laterais, além de sequências de movimento. Recomendo `character.png` para primeiro candidato de integração por apresentar a maior variedade aparente. Confirmar no material de origem o mapeamento exato das linhas, direções, ações, taxa de quadros e licença antes de integrar. As variantes menores parecem relacionadas, mas isso não está confirmado por metadados.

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

Não foram encontrados arquivos com nomes license/licence, README ou copyright dentro de `assets/`. Origem e licenças dos pacotes, incluindo uso no jogo, atribuição e redistribuição, permanecem **não confirmadas**. Não presumir autorização de integração, publicação ou redistribuição: confirmar a página de origem e os termos de cada pacote primeiro. O pacote Kenney foi descartado e não foi encontrado nem utilizado.

## Recomendação

Usar `character.png` como candidato a protagonista somente após confirmar licença e mapa de animações. Considerar tilesets e props para protótipos após confirmar a grade e a licença. Manter nomes e caminhos existentes. Animais, inimigos, ferramentas, armas e ícones ficam sem integração até autorização da fase e das mecânicas correspondentes.
