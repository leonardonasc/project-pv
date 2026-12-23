# pokevalley (nome provisório)

RPG 2D de fazenda, exploração e coleção de criaturas. Projeto para Windows em Godot 4 e GDScript.

## Executar

Abra `project.godot` no Godot 4 e pressione F5. A cena principal inicia na fazenda. As saídas leste (vilarejo e campos) e a porta da casa estão preparadas, mas ainda não levam a lugar nenhum. Os mapas técnicos da Fase 03 podem ser abertos por `scenes/levels/test_level.tscn` (F6).

Use WASD ou as setas para mover em quatro direções. A última tecla direcional pressionada tem prioridade. Segure Shift para correr e use a roda do mouse para ajustar o zoom.

O personagem e os cenários usam assets provisórios locais do Tiny Farm RPG. Os PNGs de terceiros permanecem fora do Git. MetroCity está preservado localmente para uso futuro. Consulte [ASSETS.md](docs/ASSETS.md) para autoria, créditos, licenças e organização.

## Verificações headless

```powershell
$godot = 'D:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe'
& $godot --headless --editor --path . --import --quit
& $godot --headless --path . --scene res://scenes/main.tscn --quit-after 2
& $godot --headless --path . --script tests/test_movement.gd
& $godot --headless --path . --script tests/test_world.gd
& $godot --headless --path . --script tests/test_farm.gd
```

As três suítes cobrem movimentação (57 verificações), infraestrutura de mapas (51) e fazenda (@@). A nova composição da fazenda aguarda aprovação visual com F5.

## Documentação

- [Game Design Document](docs/GDD.md)
- [Direção artística](docs/ART_DIRECTION.md)
- [Design do mundo](docs/WORLD_DESIGN.md)
- [Design técnico](docs/TECHNICAL_DESIGN.md)
- [Roadmap](docs/ROADMAP.md)
- [Decisões](docs/DECISIONS.md)
- [Backlog](docs/BACKLOG.md)
- [Assets, fontes e licenças](docs/ASSETS.md)

Leia [AGENTS.md](AGENTS.md) antes de futuras alterações. A Fase 04 exige autorização independente.

### Editar a fazenda no Godot
Abra `scenes/levels/farm.tscn` no editor 2D. Nada do cenário é gerado por script.

| Quero... | Como fazer |
|---|---|
| Abrir um caminho | Selecione `Ground/Grass`, aba TileMap > Terrains > **Abertura**, e pinte. A terra já está embaixo; as bordas se ajustam sozinhas. |
| Fechar um caminho | Mesma camada, terrain **Grama clara**. |
| Criar água | Pinte **Agua** em `Ground/Water` e **Abertura** nas mesmas células de `Ground/Grass`. A colisão vem do tile. |
| Trocar a cor da terra | `Ground/Soil`, terrains **Terra clara** / **Terra escura**. |
| Escurecer o chão da mata | `Ground/ForestFloor`, terrain **Grama escura**; **Abertura** desfaz. |
| Mudar cercas | `Fences`, terrain **Cerca**. O mourão quebrado fica na aba Tiles. |
| Mover ou apagar árvore, arbusto, pedra, objeto | Selecione a instância em `Trees`, `Bushes`, `Rocks` ou `Props`. |
| Adicionar um objeto | Arraste uma cena de `scenes/objects/` para dentro do grupo correspondente. |
| Mudar porta, janelas, chaminé, degraus | Expanda `Buildings/Farmhouse`: cada peça é um Sprite2D. Para mudar todas as casas, edite `scenes/objects/buildings/farmhouse.tscn`. |
| Mudar pontos de chegada | Mova os marcadores em `EntryPoints`. |
| Ligar uma saída a outro mapa | Preencha `Target Scene Path` no nó em `Passages`. |

Pinte aberturas e água com pelo menos 2 tiles de largura: os atlas não têm peças para faixas de 1 tile. Os retângulos em `ReservedAreas` só aparecem no editor. Ao mudar o tamanho do mapa, ajuste `Map Size Tiles` no nó `Farm` e as formas em `Boundaries`.
