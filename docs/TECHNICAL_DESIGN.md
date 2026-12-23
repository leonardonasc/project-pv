# Design técnico

## Requisitos aprovados
Godot 4, GDScript, Windows. WASD e setas, caminhada padrão, corrida enquanto Shift estiver pressionado, movimento livre em quatro direções, animação em 4, câmera centralizada, zoom ajustável, transições animadas (instantâneas até a Fase 04), personagem personalizável, tiles 16×16 e sprite aproximadamente 32×32. Colisões e oclusão de interiores precisam ser implementadas na fase correspondente.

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

## Fase 04 — fazenda
Substitui as descrições anteriores desta fase. Nas seções da Fase 03, a montagem por código agora está em `scripts/demo_map.gd` (`DemoMap`).

### Estrutura de `scenes/levels/farm.tscn`
```
Farm (WorldMap, Y-sort)
|- Ground (z -10): Soil, Water, WaterDepth, WaterDetails, Grass, ForestFloor
|- Buildings / Trees / Bushes / Rocks / Props (Y-sort, instâncias de scenes/objects/)
|- Fences (TileMapLayer com Y-sort)
|- Player
|- Passages (MapTransition sem destino)
|- EntryPoints (Marker2D)
|- Boundaries (um corpo, várias formas)
`- ReservedAreas (ReferenceRect, só no editor)
```
- `farm_soil.tres`, `farm_grass.tres`, `farm_waterways.tres` e `farm_fences.tres` definem terrains. Os tiles de borda têm alternativas para as 47 combinações de vizinhança.
- Água e cercas têm colisão no próprio tile; substituem um corpo por célula de água.
- A origem de cada objeto fica na base, que é o ponto de Y-sort. Arbustos continuam sem colisão.
- A casa ordena pela base das paredes: a raiz não usa Y-sort, para que as peças sejam desenhadas juntas.

### Mapas e passagens
- `WorldMap` posiciona o jogador, aplica limites e zoom mínimo e resolve chegadas pelo nome: `from_village` procura `EntryPoints/FromVillage`. Novos pontos não exigem código.
- `MapTransition` com `target_scene_path` vazio não faz nada. Para conectar um mapa, preencha a cena e a entrada no Inspector.
- `WorldManager.diagnostics_enabled` começa desligado; ligado, volta a registrar trocas e saltos.

### Problemas corrigidos
- O jogador saía do mapa pelas saídas leste.
- Perder o foco da janela com uma direção pressionada deixava o personagem andando sozinho.
- O movimento ignorava o Input Map por comparar códigos de tecla fixos.
- O zoom mínimo mostrava a área fora do mapa.
- O diagnóstico buscava o jogador na árvore inteira a cada frame e imprimia em toda transição.
- Sprites novos nasciam borrados: o filtro nearest agora é o padrão do projeto.

### Preparação para fases futuras
Sem sistemas antecipados. `map_id` e nomes de nós estáveis servem à persistência; `ReservedAreas` marca espaço para plantio, construções e expansão; `Ground` separado dos objetos permite um CanvasModulate para dia e noite e camadas de plantio; NPCs e criaturas entram como filhos com Y-sort, com camadas de física próprias.

## Fase 05 — casa, transições e áudio
### Transição entre mapas
- `scenes/world_manager.tscn` é o autoload e contém `ScreenTransition`. Ordem: travar controles, cobrir a tela, trocar a cena, revelar, destravar. A cena de destino carrega em segundo plano durante a cobertura.
- O quadrado final tem lado igual à diagonal da tela, então a cobre em qualquer ângulo e resolução.
- Pedidos feitos durante uma troca são ignorados. O mesmo nó `Player` passa de um mapa ao outro, o que preserva perfil visual e zoom.
- `EntryPoint` define posição e orientação de chegada. `MapTransition.activation` define se a passagem abre ao encostar ou ao andar numa direção.
- `map_change_started` e `map_change_finished` servem a sistemas futuros, como salvar ao trocar de mapa.

### Superfícies e passos
- `WorldMap.surface_at()` responde a superfície de um ponto: primeiro `SurfaceZone`, depois o tile mais alto com o dado `surface`. Tiles de abertura na grama não têm o dado, então vale a terra abaixo. Nada depende do nome do mapa.
- `Footsteps` é um nó filho do jogador que lê o quadro da animação (contatos em 0 e 3) e o deslocamento real. `PlayerController` não o conhece.
- `FootstepLibrary` associa cada superfície a um `AudioStreamRandomizer`, que cuida de amostra, pitch e volume.
- Bus `SFX` em `default_bus_layout.tres`.

### Casa
`farmhouse_interior.tscn` usa a mesma estrutura da fazenda. As paredes têm colisão no tile. A área do mapa é maior que o cômodo para mantê-lo centralizado; `ReservedAreas/FutureExpansion` marca o lado previsto para crescer. Cama e baú têm um `InteractionPoint` com `interaction_id` e sinal, sem tecla ou sistema ligado.

### Camadas de física
1 cenário, 2 jogador, 3 interação, 4 superfície.

## Fases 06 e 07 — inventário e ferramentas
### Dependências
Dados (`ItemData`, `ToolData`) <- `Inventory` <- `PlayerInventory` <- interface e `ToolUser`. Nada aponta no sentido contrário: o inventário não conhece a interface nem as ferramentas.

### Inventário
- `ItemData` é a definição compartilhada; `ItemStack` é a quantidade em um slot; `ItemCatalog` converte ids em itens.
- `Inventory` é um objeto sem nó, com adicionar, remover, mover, dividir e mudar capacidade. Operações inválidas são recusadas sem alterar nada. `move()` aceita outro inventário como destino, o que serve a baús.
- `to_data()` e `load_data()` usam tipos compatíveis com JSON.
- `PlayerInventory` é filho do jogador, que atravessa os mapas, então a mochila vai junto.
- `PlayerHud` cria os slots a partir da capacidade. Cada `ItemSlot` lê a mochila ao desenhar e redesenha com `slot_changed`.

### Travas de controle
`PlayerController.set_lock(origem, valor)` permite que transição, inventário e ferramenta travem ao mesmo tempo. Os controles voltam quando todos soltarem.

### Ferramentas
- `ToolUser` cuida de tempo, animação, som, energia e trava. O que cada ferramenta faz fica em um `ToolAction`: `TillAction`, `WaterAction` ou `HarvestAction`.
- `aim()` escolhe e valida o alvo a cada passo de física, para o indicador, e de novo no impacto. `apply()` só roda com alvo válido.
- Melhorias futuras: outro `ToolData` com `tier`, `power`, `reach` e folhas de ferro ou ouro, que já existem nos assets.
- As folhas laterais das ferramentas apontam para a esquerda, ao contrário das do personagem.

### Terreno e coletáveis
- `FarmField` (nó `Field`) guarda terra preparada e regada em duas camadas de tiles. Para arar, exige zona, dado `tillable` no tile e célula sem objetos.
- `Harvestable` torna coletável o objeto pai e define ferramenta, resistência, item e sobra.
- `WorldManager` guarda `capture_state()` de cada mapa ao sair e o devolve ao voltar.

### Energia
`PlayerEnergy` guarda o valor e emite `changed`. `ToolUser` só gasta quando a ação tem efeito; ações recusadas emitem `use_refused` com o motivo.

### Camada de física
5 ferramentas: coletáveis e zonas de plantio.

## Fase 08 — ciclo rural
### Quem faz o quê
| Parte | Responsabilidade |
|---|---|
| `GameSession` (autoload) | Começo da partida, encerramento do dia e save |
| `GameClock` | Hora, dia e estação; pausas por sistema; sinais `day_changed`, `season_changed` e `day_time_over` |
| `WorldManager` | Troca de mapas e `map_states`, o estado de todos os mapas visitados |
| `FarmField` | Terra preparada, regada e plantada de um mapa |
| `CropData`, `SeedData` | Definição de culturas e sementes |
| `Interactor`, `InteractionPoint` | Tecla de interação e objetos que respondem a ela |
| `StorageChest` | Um `Inventory` próprio, salvo com o mapa pelo `storage_id` |
| `SaveFile` | Leitura e gravação seguras; não conhece o conteúdo |

### Passagem do dia
1. `end_day` recusa pedidos enquanto outro estiver em andamento ou houver troca de mapa.
2. `WorldManager` trava o jogador, cobre a tela e guarda o estado do mapa atual.
3. Com a tela coberta, `_turn_day` aplica `FarmField.pass_day` a cada mapa, recupera a energia, avança o calendário e grava o save.
4. A casa é montada a partir do estado já atualizado e a tela é revelada.

Como o crescimento opera sobre dados, mapas que não estão abertos crescem igual, e carregar um mapa ou um save nunca faz crescer.

### Formato do save
Duas linhas de JSON: cabeçalho (`format`, `version`, `checksum`) e dados (`clock`, `player`, `maps`). A ordem de leitura é save, temporário completo e cópia `.bak`. Ao mudar a estrutura, aumente `SaveFile.VERSION` e converta as versões antigas em `_parse`; sem isso elas são tratadas como ilegíveis.
