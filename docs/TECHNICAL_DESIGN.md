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
|- Fences (Y-sort, um objeto Fence por tile)
|- Placed (o que o jogador coloca e o que o novo dia traz)
|- Player
|- Passages (MapTransition sem destino)
|- EntryPoints (Marker2D)
|- Boundaries (um corpo, várias formas)
`- ReservedAreas (ReferenceRect, só no editor)
```
- `farm_soil.tres`, `farm_grass.tres`, `farm_waterways.tres` definem terrains. Os tiles de borda têm alternativas para as 47 combinações de vizinhança.
- A água tem colisão no próprio tile; substitui um corpo por célula de água.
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
- `aim()` valida o ponto indicado a cada passo de física, para o indicador, e de novo no impacto, sempre no ponto clicado. `apply()` só roda com alvo válido. Ver a seção de mira, no fim.
- Melhorias futuras: outro `ToolData` com `tier`, `power`, `reach` e folhas de ferro ou ouro, que já existem nos assets.
- As folhas laterais das ferramentas apontam para a esquerda, ao contrário das do personagem.

### Terreno e coletáveis
- `FarmField` (nó `Field`) guarda terra preparada e regada em duas camadas de tiles. Para arar, exige zona, dado `tillable` no tile e célula sem objetos.
- `Harvestable` torna coletável o objeto pai e define ferramenta, resistência, item e sobra.
- `WorldManager` guarda `capture_state()` de cada mapa ao sair e o devolve ao voltar.

### Stamina
`PlayerEnergy` é a stamina: guarda o valor e emite `changed`. `ToolUser` só gasta quando a ação tem efeito; ações recusadas emitem `use_refused` com o motivo.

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
| `Interactor`, `InteractionPoint` | Botão de interação e objetos que respondem a ele |
| `StorageChest` | Um `Inventory` próprio, salvo com o mapa pelo `storage_id` |
| `SaveFile` | Leitura e gravação seguras; não conhece o conteúdo |

### Passagem do dia
1. `end_day` recusa pedidos enquanto outro estiver em andamento ou houver troca de mapa.
2. `WorldManager` trava o jogador, cobre a tela e guarda o estado do mapa atual.
3. Com a tela coberta, `_turn_day` aplica `WorldMap.pass_day` a cada mapa (plantações e renovação de coletáveis), recupera a energia, avança o calendário e grava o save.
4. A casa é montada a partir do estado já atualizado e a tela é revelada.

Como o crescimento opera sobre dados, mapas que não estão abertos crescem igual, e carregar um mapa ou um save nunca faz crescer.

### Formato do save
Duas linhas de JSON: cabeçalho (`format`, `version`, `checksum`) e dados (`clock`, `player`, `maps`). A ordem de leitura é save, temporário completo e cópia `.bak`. Ao mudar a estrutura, aumente `SaveFile.VERSION` e converta as versões antigas em `_parse`; sem isso elas são tratadas como ilegíveis.

## Ajustes do playtest das Fases 08 e 09
### Mira
`PlayerTargeting` (nó `Targeting` do jogador) é o único lugar que lê o mouse e decide alvo, alcance e obstáculos. Devolve um `TargetAim`, com `access` (`OK`, `TOO_FAR`, `BLOCKED`), motivo e área a destacar.
- `aim_at_cell` serve a enxada, regador, plantio e colheita; `aim_at_harvestable`, a machado, picareta e foice; `aim_at_interaction`, a cama e baú.
- Cada `ToolAction` só acrescenta a própria regra a um alvo alcançável. Uma ação nova não precisa tratar distância.
- Obstáculo é qualquer colisão de cenário entre os pés e o alvo, sem contar o próprio alvo.
- `Harvestable` e `InteractionPoint` se registram em grupos e respondem `is_pointed_at`, pelo desenho.
- Com o mouse sobre um `Control` que recebe cliques não há alvo. Painéis só informativos precisam de `mouse_filter` em Ignore.

### Coletáveis
O que sobra de um objeto coletado recebe o nome `<objeto>Rest`, para que o save o identifique se também for coletado. A coleta é registrada depois da do objeto original, e `restore_state` respeita essa ordem.

### Configurações
`GameSettings` (autoload) lê e grava `settings.cfg`; `AudioSettings` guarda os volumes e os aplica aos buses. A gravação ocorre ao fechar o menu ou o jogo, e só se algo mudou. Valores inválidos voltam ao padrão.

Buses: `SFX` e `Footsteps`, ambos ligados ao `Master`.

### Debug
`DebugSettings` centraliza as ajudas de validação e as desliga fora de builds de debug. `CropProgressBar` desenha `CropPlant.progress()`, que vem de `CropData.progress()`; não guarda estado.

### Vazamento relatado nos testes
Os 5 recursos em uso ao encerrar `test_farming` eram o som de colheita (4 amostras e o randomizador) ainda tocando no `quit()`. Reproduzido isoladamente: com som tocando acusa sempre, com o som parado nunca. `tests/support.gd` agora para os sons antes de sair.

## Segundo playtest
### Seleção
`Selection` responde o que está sob o mouse pelos pixels do `Sprite2D`. `TargetAim.rect` é o desenho (indicador) e `TargetAim.base` é a área no chão (alcance, obstáculos e direção). `Harvestable`, `InteractionPoint` e `Movable` oferecem `is_pointed_at()` e `base()`; `PlayerTargeting` escolhe entre eles.

### Passagens
`MapTransition` ignora quem entra na área durante uma troca de mapa. Como o sinal só volta a ocorrer quando o corpo sai e entra de novo, chegar dentro de uma passagem não a ativa.

### Móveis
- `Movable` marca o objeto e guarda onde ele está; `FurnitureMover` (no jogador) trata mouse, prévia e cancelamento; `FurnitureLayout` decide se um lugar serve; `FurnitureState` lê e grava.
- Ao pegar um móvel, `FurnitureLayout` mede uma vez os pontos livres da sala sem ele (cerca de 10 ms). Cada lugar testado percorre só essa grade (menos de 2 ms).
- Só é exigido o acesso que já existia antes de mover, para que uma sala já bloqueada não impeça a correção.
- Objetos sobre um tampo ficam 1 px à frente do móvel na ordenação por Y, com o desenho erguido.
- O estado do mapa ganhou a chave opcional `furniture`; saves anteriores continuam válidos, sem mudar a versão. Posições inválidas voltam à de fábrica.

### Interface
- `UiRoot` aplica a escala e mantém janela ÷ escala como área útil, então as âncoras continuam valendo. Janelas em `fitted` encolhem se não couberem.
- `SkyClock` e o período vêm de `GameClock` e `CalendarSettings`; não há outro contador.
- `InputIcons` traduz eventos do Input Map em ícones; `InputHint` os mostra. Sem desenho para a tecla, aparece o nome dela.
- O Theme é o tema do projeto (`gui/theme/custom`). Nenhuma cena define fonte; `test_interface` verifica isso e os caracteres do português.

## Móveis e decorações
Substitui a parte de regras de lugar da seção anterior.

- `PlacementArea` conhece só paredes e piso (ou a face da parede) e lista as posições possíveis de uma ocupação. `FurnitureLayout` escolhe a mais próxima do mouse, de preferência na mesma coluna ou fileira, e depois verifica os outros objetos.
- Causas do antigo bloqueio junto às paredes: a ocupação era a colisão, que entra de 1 a 3 px na parede; o grid não passava pelas posições da cena; e a consulta física contava encostar como colidir. As paredes agora são comparadas por geometria.
- O objeto movido e os demais `Movable` são excluídos da consulta física: cada ocupação é calculada pelo lugar atual, sem estado residual.
- `FurniturePreview` desenha a prévia; `FurnitureMover` reposiciona e recolhe; `DecorationPlacer` coloca o item da mão. A prévia de uma decoração é o próprio objeto, fora do mapa até ser colocado.
- `FurnitureState.collect()` e `put()` alteram mapa e mochila na mesma chamada, sem espera entre as duas partes.
- O estado `furniture` ganhou `taken` (caminhos recolhidos) e `added` (item e posição). Saves anteriores continuam válidos. Só decorações podem constar em `taken`; uma posição inválida leva o objeto ao piso mais próximo.
- `DecorationData` guarda a cena como caminho porque a cena aponta para o item.

## Terceiro playtest — transporte, cercas e barris
Substitui, das seções anteriores, o que trata de recolher com um clique e da trava durante o reposicionamento.

### Um objeto, um lugar
- `FurnitureState` é o único ponto de passagem entre mapa e mochila. `collect()` reserva lugar para o objeto e tudo o que está em cima com `Inventory.add_all()`, que guarda tudo ou nada; `put()` só tira o item do slot no instante em que o objeto entra no mapa.
- Carregado, o objeto continua sendo do mapa, na posição de origem, só invisível e sem colisão (`Movable.lifted`). `CarriedView` desenha a cópia acima da cabeça. Por isso cancelar, trocar de mapa, dormir ou salvar no meio não pode perder nem duplicar nada.
- Trocar de slot primeiro devolve tudo ao lugar e depois tenta guardar: a recusa não precisa desfazer nada.
- Cancelar em cima do jogador cria uma exceção de colisão até ele sair.

### Causa do tapete duplicado
O estado anotava como recolhido o objeto cujo caminho não existisse mais no mapa. O tapete recolocado recebia o mesmo nome de nó do original, o caminho voltava a existir e o recolhimento era esquecido: ao remontar o mapa apareciam os dois. A identidade agora é `Movable.factory_id`, dado só aos objetos da cena. O estado `furniture` tem `format: 2`; ao abrir um save sem ele, `prepare_old_save()` e `restore()` contam o que está colocado e guardado e retiram os originais que sobraram.

### Estado próprio
Um objeto com `save_state()` e `load_state()` (cerca, barril) guarda o próprio estado no mapa. `ItemStack.data` o leva pela mochila e pelo baú quando o item não empilha.

### Ao ar livre
- Sem paredes para encostar, o lugar é só o do grid; terreno, água e objetos fixos vêm da física. Terra preparada e coletáveis recusam o lugar.
- `FurnitureLayout` testa primeiro se dá para contornar o objeto ali perto; só percorre o mapa quando não dá. Na fazenda, cerca de 40 ms ao pegar e 1 ms por lugar.
- `Fence` escolhe o desenho e as colisões pelos vizinhos inteiros. R alterna entre ligar para todos os lados, só na horizontal e só na vertical.

### Loot e novo dia
- `LootTable.roll(semente)` é determinístico: a semente do barril decide o conteúdo quando ele aparece. `roll_coins(semente)` faz o mesmo para as moedas, com sorteio próprio; `Harvestable` as credita em `Wallet` ao quebrar.
- `WorldMap.pass_day()` só anota dias e semente; `DailySpawner` gera quando o mapa é montado, e `capture_state()` zera o contador. Assim cada dia é gerado uma vez, mesmo sem visitar o mapa.
- `DailySpawner` usa retângulos, não a física, porque roda no quadro em que o mapa é montado (cerca de 25 ms). Um lugar só serve com a volta toda livre e alcançável, fora da área de cultivo e longe de passagens.

### Fonte
- A Super Mario Bros. NES foi desenhada em 8x8 px e só fica nítida em múltiplos inteiros. `UiRoot` monta um Theme por tamanho de pixel, com os tamanhos do projeto arredondados e a fonte desenhada nessa escala.
- Janelas que encolhem para caber recebem o próprio Theme. `test_interface` confere todos os textos visíveis em cada janela e escala.

## Economia e regiões
- `Wallet` e `ShopLedger` são nós de `GameSession` e entram no save (`money`, `shops`); um save sem eles recebe o saldo inicial.
- `Trade` é o único caminho de compra e venda: confere tudo e só então muda dinheiro, mochila e estoque. `ShopWindow` só mostra e pede.
- `ShopData` é o catálogo; preços em `ItemData`. `NpcData` tem falas e `NpcService`; `ShopService` abre uma loja.
- `ModalWindow` trava jogador e relógio para `DialogueBox` e `ShopWindow`.
- `TallGrass` avisa `player_entered` e `player_left`; as touceiras são refeitas a partir dos dados e nada além dos parâmetros é gravado.
- Mapas não visitados não têm estado; os visitados passam o dia como dados. Um mapa só guarda objetos colocados e barris com `furniture_editable`.
- `ObjectIds` dá identidade a cada objeto e desfaz repetições ao trocar de mapa. Antes de converter um save antigo, `GameSession` o copia para `save_1.antes_das_identidades.json`.

## Personagem, saves, clima e mapa

### Reservas do jogador
`PlayerVital` é a base de `PlayerEnergy` (a stamina, nó `Energy`) e do nó `Health`. Dormir recupera as duas, e as duas vão para o save. `VitalsPanel` guarda as `EnergyBar` no canto de baixo, à direita, em lugares fixos; cada barra decide se aparece por `needed`, `shows_below` e o tempo desde a última mudança. A barra de água espera por um nó `Water` no jogador, que ainda não existe.

### Itens recebidos
`NoticeFeed` mostra um cartão por item. Moedas achadas entram por `Wallet.collect()`, que emite `collected`; compras e vendas usam `credit()` e só mudam o saldo no painel.

### Pausa e anúncio do dia
`SettingsMenu` pausa a árvore de cenas; só ele e `Ambience` seguem processando. `ScreenTransition.announce` guarda um texto grande, mostrado com a tela coberta antes da próxima revelação; `GameSession` o usa ao virar o dia.

### Mapas fechados
`WorldManager.closed_maps` é o único interruptor: `MapTransition` recusa a passagem e `MapWindow` usa `WorldAtlas.without()`. O estado desses mapas continua no save.

### Objetos
`DecorationData.fixed` impede que um objeto colocado seja pego (`Movable.can_be_taken`). `is_collectible` segue dizendo só que ele tem um item. Mapas ao ar livre têm `Rugs`, abaixo dos outros objetos, e não se ara sob um tapete.

### Menu principal e saves
`scenes/main.tscn` é o `TitleMenu`. `GameSession.begin_slot` abre `save_1` a `save_3.json`; `SaveFile.peek` lê o resumo sem mexer nos arquivos. O save anterior é o espaço 1. Os testes trocam `slot_pattern` e `save_path`.

### Clima e estações
- `Weather` sorteia o período do dia a partir de um número da partida e do dia, então reabrir o jogo não muda a previsão. As chances ficam em `SeasonData`.
- `WeatherView` desenha as gotas presas ao mundo, só em mapas com `Daylight Strength` 1. `Daylight` soma a cor do tempo à da hora.
- `SeasonLook` troca os verdes de `Trees`, `Bushes` e `TallGrass` por um shader. Não vai para o save. `SeasonData.grass` faz o mesmo no chão e só o inverno o usa; `ground_details` está vazio.
- `Ambience` toca `assets/audio/ambience/<id>`, com transição e mais baixo em interiores. Um arquivo que não existe fica em silêncio.

### Mapa
`WorldAtlas` diz onde cada região fica e quais lugares têm nome; um interior aparece na porta dele. Depois de mudar um mapa ao ar livre, refaça os desenhos com `scripts/dev/render_map_pictures.gd`.

### Interface
Arte do Sprout Lands UI Pack, aplicada pelo tema: `HotbarPanel`, `CardPanel`, `TipPanel`, `SpeechPanel`, `PortraitFrame`, `PickerButton`, `TitleLabel` e `GameTitleLabel` são variações dele. `SkyClock` mostra sol, lua e nuvens conforme a hora e o `Weather`. O cursor do mouse fica em `project.godot`.

Há duas `UiRoot`: `Root` (jogo) e `Menus`, cada uma com seu tamanho. `SteadySlider` mede o mouse na tela, porque o trilho muda de tamanho durante o arraste. As fontes de cada tamanho são guardadas: descartar uma em uso faz o motor acusar erro. Isto substitui o arredondamento para pixels inteiros descrito em "Fonte".

## Dungeon de testes
- `DungeonMap` estende `WorldMap` e guarda em `levers` as alavancas acionadas; `DungeonLever` abre o `DungeonGate`, e isso fica no save.
- `DungeonPot` estende `LootBarrel`. Potes e barris usam `farm_barrel.tres`, com a mesma chance de moedas.
- `CaveCreature` é só enfeite: anda pelo chão, sem colisão nem combate.
- Luz fixa (`daylight_strength` 0). Paredes e chão têm terrains para pintar no editor.
