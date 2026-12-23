# pokevalley (nome provisório)

RPG 2D de fazenda, exploração e coleção de criaturas. Projeto para Windows em Godot 4 e GDScript.

## Executar

Abra `project.godot` no Godot 4 e pressione F5. A cena principal inicia na fazenda. Ande para cima na porta da casa para entrar e para baixo na passagem para sair. As saídas leste (vilarejo e campos) estão preparadas, mas ainda não levam a lugar nenhum. Os mapas técnicos da Fase 03 podem ser abertos por `scenes/levels/test_level.tscn` (F6).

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
& $godot --headless --path . --script tests/test_house.gd
& $godot --headless --path . --script tests/test_footsteps.gd
& $godot --headless --path . --script tests/test_orientation.gd
& $godot --headless --path . --script tests/test_inventory.gd
& $godot --headless --path . --script tests/test_hud.gd
& $godot --headless --path . --script tests/test_tools.gd
```

As nove suítes cobrem movimentação (57 verificações), infraestrutura de mapas (51), fazenda (46), casa e transição (31), passos (25), orientação do personagem (22), inventário (47), hotbar e janela do inventário (28) e ferramentas (61).

## Documentação

- [Game Design Document](docs/GDD.md)
- [Direção artística](docs/ART_DIRECTION.md)
- [Design do mundo](docs/WORLD_DESIGN.md)
- [Design técnico](docs/TECHNICAL_DESIGN.md)
- [Roadmap](docs/ROADMAP.md)
- [Decisões](docs/DECISIONS.md)
- [Backlog](docs/BACKLOG.md)
- [Assets, fontes e licenças](docs/ASSETS.md)

Leia [AGENTS.md](AGENTS.md) antes de futuras alterações. Cada fase exige autorização própria.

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

### Editar a casa
Abra `scenes/levels/farmhouse_interior.tscn`. Pinte `Room/Floor` com os terrains de piso e `Room/Walls` com as peças de parede, que já têm colisão. Os móveis em `Furniture`, `WallDecor`, `Rugs` e `TableTop` são cenas de `scenes/objects/furniture/`: mova, apague ou arraste novas.

### Ligar dois mapas
1. No mapa de destino, crie em `EntryPoints` um Marker2D com o script `entry_point.gd`, por exemplo `FromVillage`, e escolha `Facing`.
2. No mapa de origem, coloque `scenes/objects/map_passage.tscn` em `Passages` e preencha `Target Scene Path` e `Target Entry` (`from_village`).
3. Em `Activation`, use `TOUCH` para saídas abertas ou uma direção para portas.

A velocidade e as voltas da animação ficam em `scenes/ui/screen_transition.tscn`.

### Adicionar sons de passos
Abra `resources/audio/footstep_library.tres`. Para mais variações, acrescente streams ao randomizer da superfície. Para uma superfície nova, crie um item com um `id` e use o mesmo texto no dado `surface` dos tiles ou em uma `SurfaceZone`.

### Controles de inventário e ferramentas
| Ação | Controle |
|---|---|
| Abrir e fechar o inventário | I ou Tab (Esc fecha) |
| Escolher o slot da hotbar | 1 a 8, roda do mouse ou clique |
| Usar a ferramenta na direção do personagem | Botão esquerdo ou Espaço |
| Mover um item | Arrastar |
| Mover metade da pilha | Shift + arrastar |
| Dividir a pilha | Botão direito |
| Zoom da câmera | Ctrl + roda do mouse |

### Criar um item
1. Em `resources/items/materials/`, crie um recurso `ItemData` com um `id` único e definitivo. Para ferramentas, use `ToolData` em `resources/items/tools/`.
2. Acrescente-o a `resources/items/item_catalog.tres`.

A capacidade da mochila, o tamanho da hotbar e os itens iniciais ficam no nó `Inventory` de `scenes/player.tscn`.

### Tornar um objeto coletável
Em `farm.tscn`, arraste `tree.tscn`, `rock.tscn` ou `bush.tscn` de `scenes/objects/harvestable/` para dentro do objeto. No Inspector, ajuste resistência, item, quantidade e o que sobra no lugar (`Leaves`). Objetos sem esse nó são decorativos.

### Definir onde a enxada funciona
Um tile é arável quando está dentro de uma forma de `Field/Zones` e o terreno dele tem o dado `tillable` no TileSet. Hoje são a grama clara e a terra escura; caminhos ficam de fora.
