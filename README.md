# pokevalley (nome provisório)

RPG 2D de fazenda, exploração e coleção de criaturas. Projeto para Windows em Godot 4 e GDScript.

## Executar

Abra `project.godot` no Godot 4 e pressione F5. O menu principal tem três espaços de save: escolha um para continuar ou criar um personagem. A partida começa dentro da casa, ao lado da cama. Ande até a porta para entrar ou sair da casa: a passagem é automática. A leste da fazenda ficam a loja de sementes, o armazém e a entrada da mina de testes. As duas saídas no fim das ruas, para o caminho rural e os campos silvestres, estão fechadas. Os mapas técnicos da Fase 03 podem ser abertos por `scenes/levels/test_level.tscn` (F6).

Use WASD ou as setas para mover em quatro direções. A última tecla direcional pressionada tem prioridade. Segure Shift para correr e use Ctrl + roda do mouse para ajustar o zoom. O **mouse** escolhe o alvo: o botão esquerdo usa a ferramenta ou o item da mão, o direito interage com baú, cama e plantas maduras. **E** abre o inventário.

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
& $godot --headless --path . --script tests/test_clock.gd
& $godot --headless --path . --script tests/test_farming.gd
& $godot --headless --path . --script tests/test_regrowth.gd
& $godot --headless --path . --script tests/test_storage.gd
& $godot --headless --path . --script tests/test_targeting.gd
& $godot --headless --path . --script tests/test_resources.gd
& $godot --headless --path . --script tests/test_controls.gd
& $godot --headless --path . --script tests/test_settings.gd
& $godot --headless --path . --script tests/test_crop_debug.gd
& $godot --headless --path . --script tests/test_furniture.gd
& $godot --headless --path . --script tests/test_decorations.gd
& $godot --headless --path . --script tests/test_interface.gd
& $godot --headless --path . --script tests/test_save.gd
& $godot --headless --path . --script tests/test_barrels.gd
& $godot --headless --path . --script tests/test_carry.gd
& $godot --headless --path . --script tests/test_drought.gd
& $godot --headless --path . --script tests/test_economy.gd
& $godot --headless --path . --script tests/test_fences.gd
& $godot --headless --path . --script tests/test_identity.gd
& $godot --headless --path . --script tests/test_journey.gd
& $godot --headless --path . --script tests/test_regions.gd
& $godot --headless --path . --script tests/test_title.gd
& $godot --headless --path . --script tests/test_vitals.gd
& $godot --headless --path . --script tests/test_weather.gd
& $godot --headless --fixed-fps 60 --path . --script tests/test_cycle.gd
```

As trinta e sete suítes cobrem menu principal e saves, vida e stamina, cheats, clima e estações, mapa do mundo, casas do vilarejo, economia, regiões, identidade dos objetos, morte de plantas, movimentação, mapas, fazenda, casa e transição, passos, orientação, inventário, hotbar, ferramentas, relógio e estações, cultivo, renovação de recursos, baú, mira pelo mouse, pedras e madeira, controles, configurações, barras de debug, móveis, decorações, transporte de objetos, cercas, barris de loot, escala da interface, ícones e emotes, arquivos de save e o ciclo rural inteiro jogado por teclado durante 15 dias. As suítes nunca usam o save nem as preferências do jogador.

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
| Mudar cercas | Instâncias de `scenes/objects/decorations/fence.tscn` ou `fence_damaged.tscn` em `Fences`, uma por tile: X = coluna × 16 + 8, Y = linha × 16 + 13. Elas se ligam sozinhas ao abrir o jogo. |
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
3. A passagem ativa quando o personagem toca a área de detecção. Ajuste a forma no filho `CollisionShape2D` (clique direito > Filhos Editáveis). Para uma porta, deixe a área dentro do vão, para que passar em frente não a ative; `Activation` pode exigir também uma direção. Quem chega dentro da área precisa sair e voltar para ativá-la.

A velocidade e as voltas da animação ficam em `scenes/ui/screen_transition.tscn`.

### Adicionar sons de passos
Abra `resources/audio/footstep_library.tres`. Para mais variações, acrescente streams ao randomizer da superfície. Para uma superfície nova, crie um item com um `id` e use o mesmo texto no dado `surface` dos tiles ou em uma `SurfaceZone`.

### Controles de inventário e ferramentas
| Ação | Controle |
|---|---|
| Abrir e fechar o inventário | E, I ou Tab (Esc fecha) |
| Escolher o slot da hotbar | 1 a 8, roda do mouse ou clique |
| Usar a ferramenta no alvo sob o mouse | Botão esquerdo ou Espaço |
| Plantar | Semente na hotbar + botão esquerdo |
| Colher, abrir o baú, dormir | Botão direito sobre o alvo, com o aviso na tela |
| Entrar e sair da casa | Andar até a porta |
| Pegar um móvel, decoração ou cerca | Botão esquerdo; ele vai para cima da cabeça e dá para andar |
| Colocar o que está carregando | Botão esquerdo |
| Girar, carregando ou com o item na mão | R |
| Guardar na mochila o que está carregando | Trocar de slot da hotbar |
| Desistir e devolver ao lugar | Esc |
| Colocar um objeto da mochila | Escolha-o na hotbar e clique com o botão esquerdo |
| Reparar uma cerca danificada | Botão direito, com 2 madeiras |
| Quebrar um barril de loot (não pode ser pego) | Machado, dois golpes |
| Pausa e configurações | Esc ou botão de engrenagem (Esc continua) |
| Abrir e fechar o mapa | M, com o Mapa na mochila; ou Mapa na mão + botão esquerdo |
| Mover um item | Arrastar |
| Passar a pilha entre baú e inventário | Clique duplo |
| Mover metade da pilha | Shift + arrastar |
| Dividir a pilha | Botão direito sobre o slot |
| Zoom da câmera | Ctrl + roda do mouse |

### Criar um item
1. Em `resources/items/materials/`, crie um recurso `ItemData` com um `id` único e definitivo. Para ferramentas, use `ToolData` em `resources/items/tools/`.
2. Acrescente-o a `resources/items/item_catalog.tres`.

A capacidade da mochila, o tamanho da hotbar e os itens iniciais ficam no nó `Inventory` de `scenes/player.tscn`.

### Tornar um objeto coletável
Em `farm.tscn`, arraste uma cena de `scenes/objects/harvestable/` para dentro do objeto. Para torná-lo decorativo ou estrutural, apague esse nó. Valores provisórios:

| Cena | Para | Resistência | Rende | Volta em |
|---|---|---|---|---|
| `tree_large` / `tree` | Árvore grande / pequena | 6 / 4 | 5 / 3 madeiras | 7 dias |
| `stump_large` / `stump` | Toco grande / pequeno | 3 / 2 | 2 / 1 madeiras | 7 dias |
| `log` / `branch` | Tronco caído / galho | 2 / 1 | 2 / 1 madeiras | 7 dias |
| `sapling` | Muda | 1 | 1 madeira | 7 dias |
| `rock_large` | Pedra grande, exige ferro | 6 | 5 pedras | 5 dias |
| `rock` | Pedra pequena | 3 | 2 pedras | 5 dias |
| `bush` | Arbusto | 1 | nada | 3 dias |

No Inspector: `Durability` é a resistência, e cada golpe tira dela o `Power` da ferramenta; `Fixed Blows` fixa o número de golpes; `Minimum Tier` é a ferramenta mais fraca que serve; `Leaves` é o que sobra no lugar. `Regrow Days` define em quantos dias ele volta; 0 = nunca.

Bordos, mudas e a árvore florida são coletáveis; as árvores redondas (`TreeDark`, `TreeLight`) formam a borda da mata e não são. Ao acrescentar uma árvore, siga a regra da espécie.

O mouse seleciona o objeto pelos pixels do `Sprite2D`. O `CollisionShape2D` do `Harvestable` ou do `InteractionPoint` é a base no chão, usada só para medir o alcance, e a colisão física é a do próprio objeto.

### Móveis, decorações, cercas e barris
O nó `Movable` (`scenes/objects/furniture/movable.tscn`) dentro do objeto define o que o clique faz. Sem ele, o objeto é fixo, como a lareira e as janelas.

| `Item` | Comportamento |
|---|---|
| vazio | Muda de lugar, mas não pode ser guardado. É o caso do baú, que leva o conteúdo |
| um `DecorationData` | Também pode ser guardado na mochila, com o que estiver em cima, e volta pela hotbar |

`Places`, no `DecorationData`, diz se ele vale em interiores, ao ar livre ou nos dois.

No mapa, ligue `Furniture Editable` e informe `Floor Objects`, `Rugs`, `Wall Objects` (nós que recebem o que for colocado) e `Wall Area` (face da parede, em pixels). `Furniture Grid` é o passo do alinhamento. Ao ar livre, ligue `Outdoors` e defina `Furniture Reach`, o alcance em tiles (0 = sem limite).

Em `Movable`:
1. `Kind`: `FLOOR` (chão), `RUG` (por baixo dos outros), `SMALL` (chão ou tampo) ou `WALL` (só na parede).
2. `Footprint`: parte do chão que o objeto ocupa, em relação à origem dele. Não inclua a altura do desenho. Vazio, vale a colisão; em `WALL`, vale o desenho. Uma área que entre na parede impede de encostar.
3. `Surface Width` e `Surface Height`: tampo para objetos `SMALL`.
4. `Facing Set`: orientações, uma `FacingData` por direção que tenha desenho próprio (`resources/furniture/`). Vazio, o objeto não gira. `Facing` é a orientação em que a cena está desenhada.

Cada área é independente: desenho no `Sprite2D`, colisão no `CollisionShape2D`, interação no `InteractionPoint`, ocupação em `Footprint`, âncora na origem. F3 mostra todas.

Um ponto de chegada com `Beside` acompanha o móvel, como o de acordar ao lado da cama. Com `Beside Group`, passa a acompanhar o próximo móvel do grupo se o atual for guardado. Posições são salvas pelo caminho do nó: não o renomeie depois de publicar.

#### Criar uma decoração
1. Crie um `DecorationData` em `resources/items/decorations/`, com `Id`, nome, ícone, categoria `Decoration` e `Scene Path`.
2. Na cena do objeto, inclua `Movable` e aponte `Item` para esse recurso.
3. Acrescente o item a `resources/items/item_catalog.tres`; sem isso ele não volta ao carregar o jogo.

#### Cercas
Em `fence.tscn`: `Condition` é o estado, `Repair Material` e `Repair Cost` são o custo do reparo. Nada se deteriora com o tempo.

#### Barris de loot e novo dia
- `resources/loot/farm_barrel.tres` é a tabela: itens, peso e quantidades, e quantos itens diferentes saem por barril.
- `resources/loot/farm_daily_barrels.tres` é a regra diária: quantidade por dia, máximo no mapa, superfícies e distâncias.
- Para outra região, crie outras tabelas e regras e acrescente as regras em `Daily Spawns` no nó do mapa. O item da regra pode ser qualquer `DecorationData`.
- Um barril decorativo é uma cena sem `Harvestable`, como `barrel_open.tscn`.

### Criar um emote
Os balões estão em `resources/emotes/emote_catalog.tres`. Para outro personagem ou criatura, crie um `Node2D` com o script `EmoteBubble` no topo da cabeça, escolha um catálogo e chame `play("heart")`.

### Mostrar um comando na interface
Use o script `InputHint` em um `HBoxContainer`, com a `Action` e o texto: o ícone vem do Input Map. Os desenhos disponíveis estão em `scripts/ui/input_icons.gd`.

### Criar um nível de ferramenta
1. Acrescente o nível em `Tier` e o nome em `TIER_NAMES`, em `scripts/tools/tool_data.gd`.
2. Duplique uma ferramenta em `resources/items/tools/`, com outro `id`, e ajuste `Tier`, `Power`, `Reach` e as folhas.
3. Acrescente-a a `item_catalog.tres`.

### Ajudas de debug
Tudo fica em `resources/debug/debug_settings.tres` e só vale em builds de debug, nunca em uma exportação de produção:
- `Crop Progress Bars`: barra e dias de crescimento acima de cada plantação.
- `Selection Areas`: contorno do que o mouse seleciona (azul), da base que mede o alcance (amarelo) e da colisão (vermelho). F3 liga e desliga durante o jogo.
- `Test Items`: itens entregues ao abrir a partida com F5 se o jogador ainda não os tiver. Hoje, a picareta de ferro.

### Configurações
São dois tamanhos, de 50% a 150%: um para a interface do jogo e outro para os menus. Intervalo e padrões ficam no topo de `scripts/settings/interface_settings.gd`. A aba Cheats só aparece em builds de debug.

As preferências ficam em `%APPDATA%\Godot\app_userdata\pokevalley\settings.cfg`, separadas do save. Os volumes padrão estão em `scripts/settings/audio_settings.gd`. Uma categoria nova é uma `SettingsPage` dentro de `Pages`, em `scenes/ui/settings_menu.tscn`; o botão dela aparece sozinho.

### Tipografia
A fonte é a Super Mario Bros. NES, definida em `resources/ui/pokevalley_theme.tres`. Use tamanhos múltiplos de 8 (hoje 16 para textos e 24 para títulos); `UiRoot` desenha as letras já no tamanho em que aparecem. Para trocar a fonte, mude `Default Font` no Theme. Na importação, deixe suavização, hinting e posição por subpixel desligados.

### Definir onde a enxada funciona
Um tile é arável quando está dentro de uma forma de `Field/Zones` e o terreno dele tem o dado `tillable` no TileSet. Hoje são a grama clara e a terra escura; caminhos ficam de fora.

### O ciclo do dia
O dia vai das 06:00 à 00:00 em 15 minutos reais. À meia-noite o personagem volta para casa sozinho. O relógio para com janelas abertas e durante transições. Duração do dia, das estações e a lista de estações ficam em `resources/world/calendar.tres`; as cores do dia, em `resources/world/daylight.tres`; quanto cada mapa escurece, em `Daylight Strength` no nó do mapa.

### Criar uma cultura
1. Crie o item da colheita em `resources/items/produce/`.
2. Crie um `CropData` em `resources/crops/`, com dias, folha de sprites e, se quiser, estações. `Regrow Days` maior que 0 torna a colheita recorrente.
3. Crie um `SeedData` em `resources/items/seeds/` que aponte para a cultura (duplique uma semente existente).
4. Acrescente a cultura a `crop_catalog.tres` e os dois itens a `item_catalog.tres`.

### Criar um baú
Coloque `scenes/objects/furniture/storage_chest.tscn` no mapa e dê a ele um `Storage Id` único. `Capacity` e `Starting Items` são configuráveis.

### Save
O jogo salva ao fim de cada dia em `%APPDATA%\Godot\app_userdata\pokevalley\save_1.json` a `save_3.json`, um por espaço do menu, com a cópia do dia anterior em `.bak`. Para começar de novo, use um espaço vazio ou **Apagar** no menu principal. Um mapa aberto direto com F6 não lê nem grava saves.

### Criar uma loja ou um personagem
1. Dê `Buy Price` e `Sell Price` ao item (grupo Comércio). O de compra tem de ser maior que o de venda.
2. Crie um `ShopData` em `resources/economy/`: o que vende, que categorias compra e o estoque diário, se houver.
3. Crie um `NpcData` em `resources/npcs/` com nome, folha, falas e um `ShopService` apontando para a loja.
4. Ponha `scenes/npcs/npc.tscn` no mapa com esse `Data`. Atrás de um balcão, preencha `Counter Depth`.

Nome, ícone e saldo inicial da moeda ficam em `resources/economy/currency.tres`.

### Mato alto
Ponha `scenes/objects/nature/tall_grass.tscn` no mapa e ajuste `Zone Id`, `Size Tiles` e `Pattern Seed`. Hoje a zona só avisa quem entra e sai.

### Clima, estações e sons de fundo
Chances de chuva, tempestade e neve, e cores da folhagem e do chão de cada estação ficam em `resources/world/calendar.tres`. Para os sons de fundo, ponha em `assets/audio/ambience/` os arquivos `day`, `night`, `rain`, `thunder` e `snow` (ogg, mp3 ou wav) e abra o projeto no Godot uma vez para importá-los.

### Mapas fechados
Por enquanto estão abertas a fazenda, com as lojas e a mina de testes, e a casa do jogador. `Closed Maps`, em `scenes/world_manager.tscn`, lista os mapas fechados: tire um dali para reabrir a passagem e mostrá-lo no mapa, e refaça os desenhos com `scripts/dev/render_map_pictures.gd`.

## Créditos obrigatórios
Assets - From: Sprout Lands - By: Cup Nooble (https://cupnooble.itch.io). Os demais créditos estão em `assets/licenses/readme.md` e `docs/ASSETS.md`.
