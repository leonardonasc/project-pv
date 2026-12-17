# Design técnico

## Requisitos aprovados
Godot 4, GDScript, Windows. WASD e setas, caminhada padrão, corrida enquanto Shift estiver pressionado, movimento livre em quatro direções, animação em 4, câmera centralizada, zoom ajustável, transições instantâneas, personagem personalizável, tiles 16×16 e sprite aproximadamente 32×32. Colisões e oclusão de interiores precisam ser implementadas na fase correspondente.

## Fundação implementada — Fase 00 (baseline anterior à Fase 01)
- Godot instalado pela Steam: `D:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe`, versão `4.8.stable.steam.6b1d9928d`.
- O projeto declara Godot 4.8, renderer Compatibility (GL) e física Jolt; esses parâmetros foram preservados.
- A cena principal é `res://scenes/main.tscn`, com somente um nó raiz `Node2D`. É uma cena vazia provisória, sem gameplay ou arte.
- `scenes/` é a única pasta de estrutura criada nesta fase. `assets/`, `scripts/`, `resources/` e `tests/` ficam para quando forem necessários.
- `git init` criou o repositório. Após revisão dos arquivos, foi criado o primeiro commit local `1a8e0bc` (`chore: inicializa projeto Godot e documentação do jogo`); nenhum remoto foi criado. `.gitignore` ignora `.godot/` e `/android/`.
- Importação headless concluída com código de saída `0`: `godot.windows.opt.tools.64.exe --headless --editor --path <projeto> --import`.
- Inicialização explícita de `res://scenes/main.tscn` e encerramento após 2 iterações concluídos com código de saída `0`: `godot.windows.opt.tools.64.exe --headless --path <projeto> --scene res://scenes/main.tscn --quit-after 2 --log-file <projeto>/.godot/headless-validation.log`.
- O processo Godot imprimiu `ERROR: Failed to read the root certificate store.` em ambos os comandos. A importação e a cena mesmo assim terminaram com código `0`; o aviso está relacionado ao acesso ao armazenamento de certificados do ambiente e não indicou falha ao carregar o projeto/cena. O primeiro teste de execução também mostrou falha ao gravar em `user://logs`; repetir com `--log-file` dentro de `.godot/` removeu os erros de gravação do log.
- Git 2.46.0 está instalado. A Fase 00 foi entregue na branch `master`; a branch de trabalho da Fase 01 está descrita abaixo.
- Comandos reproduzíveis, usando o caminho absoluto do executável e do projeto, estão no README.md. Não é necessário alterar PATH nem configuração global.

## Movimentação e câmera — Fase 01
- Branch de trabalho: `feat/fase-01-movement`.
- A cena reutilizável `scenes/player.tscn` usa `CharacterBody2D`, `CollisionShape2D` retangular e script `scripts/player_controller.gd`. O deslocamento ocorre em `_physics_process()` por `move_and_slide()`.
- O Input Map do projeto associa WASD e setas a quatro ações direcionais e Shift à ação `run`. A movimentação é cardinal, livre e não alinhada à grade. Uma pilha de teclas físicas direcionais prioriza a tecla pressionada mais recentemente; ao soltá-la, retoma a última ainda mantida. Não há diagonal.
- Velocidades iniciais antes da validação manual: caminhada 120 px/s e corrida 200 px/s. Após aprovação manual, foram ajustadas para caminhada 48 px/s e corrida 72 px/s (multiplicador 1,5×). Os dois valores atuais seguem expostos e configuráveis no Inspector; são valores técnicos provisórios aprovados para esta iteração do protótipo.
- O atlas `assets/characters/player/provisional/player_directions.svg` é um placeholder original, sem asset externo, com quatro quadros estáticos de 32×32 na ordem baixo, esquerda, direita e cima. A direção dominante escolhe o quadro; a última orientação é mantida parado. Não há animação de caminhada nesta fase.
- `Camera2D` acompanha o protagonista sem suavização. Zoom inicial 2.0, limites 1.0–4.0 e passo 0.25; roda para cima aproxima e roda para baixo afasta. Todas são propriedades configuráveis no Inspector. O Sprite2D usa filtro nearest.
- A cena reutilizável `scenes/levels/test_level.tscn` usa grade desenhada em unidades de 16 px, cenário de 640×384 px, limites sólidos e três obstáculos retangulares sólidos. A arte do terreno e dos obstáculos é geométrica e provisória.
- `scenes/main.tscn` instancia o nível de teste e continua configurada como cena principal para F5. Na entrega da Fase 01 ainda não havia animação; a integração da Fase 02 está descrita na seção seguinte.
- Testes automatizados em `tests/test_movement.gd` verificam Input Map, quatro direções, prioridade/retomada das teclas, velocidades, corrida, quatro orientações e retenção da direção parada, configuração/seguimento da câmera, tamanho e filtro do sprite, zoom e limites, obstáculo e borda do cenário. Comando e resultados estão registrados no README.md.
- A movimentação e câmera da Fase 01 foram verificadas manualmente e seus comportamentos foram preservados na Fase 02.
- A verificação Godot continua imprimindo `ERROR: Failed to read the root certificate store.` neste ambiente, apesar de importação, testes e inicialização da cena terminarem com código `0`.

## Fase 02 — personagem e animações
- Implementado na branch `feat/fase-02-player-animation` usando `removed after user authorization (unused legacy Kettoman player PNG)`, folha Kettoman de 192×192 com 36 quadros de 32×32. O usuário confirmou a origem; a página oficial permite uso pessoal/comercial e proíbe revenda/redistribuição isolada. Ver termos e links em `docs/ASSETS.md`.
- `AnimatedSprite2D` utiliza `SpriteFrames` construído pelo controlador a partir de `AtlasTexture`, sem copiar/alterar o PNG. Foram configurados 12 estados: idle, walk e run em baixo/esquerda/direita/cima.
- Mapeamento visual adotado: idle nas linhas 0, 2 e 4 (dois quadros); caminhada nas linhas 1, 3 e 5 (seis quadros). A ordem inferida é baixo, lateral e costas. O movimento lateral é espelhado. Esse mapa não veio de documentação oficial; a animação resultante foi aprovada manualmente.
- O pacote não fornece run separado; a animação walk é reutilizada como run com `speed_scale = 1.5`. Velocidades da Fase 01 permanecem 48/72 px/s; câmera, zoom, Input Map e colisão foram preservados.
- Corrigido bug de caminhada: `set_facing_from_direction()` chamava `_update_animation()` e inferia corrida pelo estado anterior; durante caminhada, isso alternava `run_*` e `walk_*` em cada frame, reiniciando ambas. A escolha de orientação agora não troca estado/animação; `_physics_process()` atualiza uma vez por tick e `play()` só é chamado quando muda o nome.
- O jogador agora se move somente nas quatro direções cardinais; as animações direcionais existentes são preservadas e não há rotação/inclinação do sprite.
- O filtro nearest permanece aplicado ao AnimatedSprite2D durante mudanças de zoom. Foram mantidos sprite e colisão concentrada nos pés.
- Validação manual da Fase 02 aprovada pelo usuário, incluindo animações cardinais, velocidades, transições e colisões. A decisão posterior de movimentação cardinal foi implementada e também passou pelos testes automatizados.
- Testes headless automatizados cobrem 57 verificacoes de movimentacao cardinal, prioridade de teclas, animacao, avanço real de frames, transicoes, camera, zoom, nitidez e colisoes.
- The active local dependency is the Tiny Farm RPG player pack in `assets/characters/player/tiny_farm_rpg/`; its files are excluded from Git due to the source terms. See `docs/ASSETS.md`.

## Fase 03 — base reutilizável de mapas
- Branch `feat/fase-03-world-foundation`, baseada na `main` que já contém o commit da Fase 02.
- `scripts/world_map.gd` constrói mapas reutilizáveis com cinco `TileMapLayer`: `Terrain`, `Paths`, `Decoration`, `Vegetation` e `Solids`. Terreno e caminho usam `Grass_Tileset.png` como atlas com regiões de 16×16 px, sem margem/espaçamento; a célula verde opaca `(1,1)` preenche o terreno e a célula terrosa opaca `(1,8)` compõe a faixa do caminho. A camada de terreno é preenchida em todas as células jogáveis, com variações florais e tufos discretos de células opacas do mesmo atlas. Os caminhos de terra variam as peças do atlas e formam trilhas sinuosas conectadas às passagens.
- Árvores, arbustos e pedras usam recortes de `Sprite2D` medidos nos PNGs originais. As regiões de arbusto têm células de 32×32 com início em x/y=16,48,80; os limites opacos individuais foram conferidos para impedir corte. As seis pedras da folha 128×80 também foram delimitadas por componentes, e os retângulos não contêm fragmentos vizinhos. A origem do `CharacterBody2D` agora fica nos pés; `AnimatedSprite2D`, colisão e câmera recebem offsets compensados para manter inalterados o desenho, a caixa aprovada e o centro da câmera. Árvores/arbustos e jogador ordenam por suas bases. `StaticBody2D` mantém a colisão pequena no tronco. O cenário anterior cortava árvores ao assumir uma região de 48×32 e recortava arbustos em células 16×16.
- `MapTransition` usa `Area2D`, caminho de cena e ponto de chegada. As paredes de borda deixam uma abertura com folga para a área do gatilho. O pedido de troca é enfileirado para o fim da etapa de física; jogador, posição de chegada e limites de câmera são atualizados juntos, antes da renderização seguinte. A mesma câmera, zoom e orientação permanecem. O atraso de um frame na posição era a origem visual do salto/teleporte de câmera observado. Logs `[MapTransitionDiagnostic]` e `[MapMotionDiagnostic]` diferenciam trocas legítimas de deslocamentos inesperados.
- A câmera recebe limites por mapa. As cenas medem 36×24 e 32×20 tiles. Uma margem dinâmica de grama idêntica cobre a área visível além das bordas físicas, inclusive quando a janela muda de tamanho ou o viewport é maior que o mapa; não há substituição do terreno jogável por fundo liso.
- Testes automatizados em tests/test_world.gd cobrem terreno e atlas, dimensoes e regioes de sprites, colisao de troncos/obstaculos/limites, os dois gatilhos, chegadas sem reativacao, posicionamento, camera e bloqueio de transicoes repetidas (51 verificacoes). tests/test_movement.gd tem 57 verificacoes, total de 108.
- Os perfis ativos usam Tiny Farm RPG. As regioes completas das arvores foram medidas em Maple Tree.png. O pacote da água não foi integrado. Os dois mapas demonstrativos têm composições distintas e os indicadores mostram o mapa e a passagem. Somente os Area2D nas passagens ativam trocas; os pontos de chegada ficam afastados da passagem. Os logs do WorldManager distinguem transicao legitima de salto inesperado de jogador/camera.

## Propostas técnicas (não decisões de gameplay)
- Para fases futuras: TileMapLayer para mapas em camadas; colisão e ordenação por Y conforme necessário.
- Sprites em camadas para personalização, sincronizadas entre frames, seguem pendentes para a fase de personagem.
- Transições com identificadores de destino e pontos de entrada; evitar reativação imediata da transição.
- Oclusão dinâmica por paredes a prototipar; não confundir com simples escurecimento do cômodo inteiro.
- Recursos `.tres` e outras pastas só devem ser criados se uma fase autorizada precisar deles.
- Ignorar cache .godot/ no Git, não confundir com project.godot. Preservar arquivos .uid quando gerados pela engine.

## Pendente
Resolução definitiva, valores finais de movimento e zoom após playtest, dimensões de mapas além do cenário de teste, volumes finais de colisão, configuração visual definitiva, estratégia de testes mais ampla e exportação. As animações integradas e as velocidades atuais foram aprovadas para o protótipo; não inventar valores finais.

## Current prototype profile update (2026-12)
The current character scene references PlayerVisualProfile, which maps Tiny Farm RPG idle/walk sheets while leaving PlayerController movement, facing priority, cardinal speeds (48/72 px/s), input, camera zoom controls and collision shape in place. Idle has 4 frames; walk has 6; run reuses walk at 1.5x. The profile positions visible feet at the existing player origin. The former Kettoman spritesheet is no longer referenced.

WorldMap references WorldArtProfile. Terrain has the Tiny Farm spring grass atlas; paths have a distinct atlas source from the pack's road sheet. Every playable cell is filled with the measured opaque grass region. Mature and small maple trees use measured 32x48 regions from the category sheet and retain 11x3 px base collisions. The former temporary rock sprite and Bloomseed map crops are not used by the demo maps. Two distinct temporary demo layouts, their labels, and the existing Area2D transitions remain. Camera limits, player instance reuse, zoom/orientation preservation, boundaries and transition diagnostics remain covered by tests/test_world.gd.

## Phase 04 - playable farm
- scenes/main.tscn starts scenes/levels/farm.tscn, a FarmMap based on WorldMap. The two Phase 03 demo scenes remain intact.
- Footprint: 40x30 tiles (640x480 px), 30 percent less map area than the first farm draft. The scene uses a separate 16x16 Bloomseed grass atlas for dirt paths and shoreline, with sparse Tiny Farm spring grass variations.
- Bloomseed water uses the inspected 16x16 surface cell and matching soil cells define one-cell banks. Water collisions use the blue-pixel bounds within each surface cell. The manually authored `House` uses region Rect2(145,2.0098782,79,96.3792) and its existing 59x32 collider; Y-sort origin is at the visual bottom center.
- Two east boundary gaps lead from the organic dirt trail to the prepared village and wilderness exits. The prepared house doorway and gates have Area2D shapes and destination metadata but no scene paths or active transition scripts.
- Forest-edge maples use the approved 11x3 px trunk hitboxes at offset (+0.5,-4.5). Bushes are decorative and non-solid. No other decorative solid bodies are present. Player collision, animations, speeds, camera zoom, and Y-sort remain unchanged.
- tests/test_farm.gd verifies the single player sprite, hitbox and camera, movement values, farm camera bounds, marker-based spawn, persisted map layers, the manual house transform and collider, and that startup does not overwrite the scene. The 57 movement and 51 world checks remain separate suites.
- The new composition still requires manual visual review. No house interior or destination maps are included.

### Editor-authored farm scene
`scenes/levels/farm.tscn` now stores its `TileMapLayer` cell data, object instances, collisions, map limits, transition Areas and `EntryPoints` markers directly. `FarmMap` no longer generates terrain or objects at runtime; it reads `EntryPoints/PlayerSpawn` to place the player and applies camera limits from the scene's serialized `map_size_tiles`. This keeps edits made in the 2D editor when launching the game. `scenes/levels/farm_reference.tscn` is the static snapshot of the composition before manual editing.

Reusable TileSets live in `resources/world/tilesets/`: `farm_terrain.tres`, `farm_paths.tres`, and `farm_water.tres` provide the grass, dirt and water atlases. The six map layers are direct children of Farm and can be painted with Godot's TileMap tools. Reusable object scenes are in `scenes/objects/` (`maple_tree_large.tscn`, `maple_tree_small.tscn`, `farmhouse.tscn`, three bush variants, and `rock.tscn`). Their Sprite2D regions, StaticBody2D nodes and collision shapes are available for editing; tree base hitboxes remain 11x3 px at (+0.5,-4.5) px.

For manual edits, open `scenes/levels/farm.tscn` in the 2D editor. Select `Terrain`, `Paths`, or `Water` and use the TileMap painting controls; drag object scene instances in the scene tree or instantiate another scene from `scenes/objects/`. Select each object's `CollisionShape2D` or polygon in the scene tree to adjust its shape. Move the markers under `EntryPoints` to change the player spawn or return positions, and resize the Area2D collision shapes to adjust passages. When the map footprint changes, edit the Farm root's `map_size_tiles` property; this controls the camera limits at runtime. The boundary bodies remain visible/editable under the Farm root.
