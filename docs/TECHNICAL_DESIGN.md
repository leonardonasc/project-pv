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
- O atlas `assets/provisional/player_directions.svg` é um placeholder original, sem asset externo, com quatro quadros estáticos de 32×32 na ordem baixo, esquerda, direita e cima. A direção dominante escolhe o quadro; a última orientação é mantida parado. Não há animação de caminhada nesta fase.
- `Camera2D` acompanha o protagonista sem suavização. Zoom inicial 2.0, limites 1.0–4.0 e passo 0.25; roda para cima aproxima e roda para baixo afasta. Todas são propriedades configuráveis no Inspector. O Sprite2D usa filtro nearest.
- A cena reutilizável `scenes/levels/test_level.tscn` usa grade desenhada em unidades de 16 px, cenário de 640×384 px, limites sólidos e três obstáculos retangulares sólidos. A arte do terreno e dos obstáculos é geométrica e provisória.
- `scenes/main.tscn` instancia o nível de teste e continua configurada como cena principal para F5. Na entrega da Fase 01 ainda não havia animação; a integração da Fase 02 está descrita na seção seguinte.
- Testes automatizados em `tests/test_movement.gd` verificam Input Map, quatro direções, prioridade/retomada das teclas, velocidades, corrida, quatro orientações e retenção da direção parada, configuração/seguimento da câmera, tamanho e filtro do sprite, zoom e limites, obstáculo e borda do cenário. Comando e resultados estão registrados no README.md.
- A movimentação e câmera da Fase 01 foram verificadas manualmente e seus comportamentos foram preservados na Fase 02.
- A verificação Godot continua imprimindo `ERROR: Failed to read the root certificate store.` neste ambiente, apesar de importação, testes e inicialização da cena terminarem com código `0`.

## Fase 02 — personagem e animações
- Implementado na branch `feat/fase-02-player-animation` usando `assets/characters/player/kettoman/character1.png`, folha Kettoman de 192×192 com 36 quadros de 32×32. O usuário confirmou a origem; a página oficial permite uso pessoal/comercial e proíbe revenda/redistribuição isolada. Ver termos e links em `docs/ASSETS.md`.
- `AnimatedSprite2D` utiliza `SpriteFrames` construído pelo controlador a partir de `AtlasTexture`, sem copiar/alterar o PNG. Foram configurados 12 estados: idle, walk e run em baixo/esquerda/direita/cima.
- Mapeamento visual adotado: idle nas linhas 0, 2 e 4 (dois quadros); caminhada nas linhas 1, 3 e 5 (seis quadros). A ordem inferida é baixo, lateral e costas. O movimento lateral é espelhado. Esse mapa não veio de documentação oficial; a animação resultante foi aprovada manualmente.
- O pacote não fornece run separado; a animação walk é reutilizada como run com `speed_scale = 1.5`. Velocidades da Fase 01 permanecem 48/72 px/s; câmera, zoom, Input Map e colisão foram preservados.
- Corrigido bug de caminhada: `set_facing_from_direction()` chamava `_update_animation()` e inferia corrida pelo estado anterior; durante caminhada, isso alternava `run_*` e `walk_*` em cada frame, reiniciando ambas. A escolha de orientação agora não troca estado/animação; `_physics_process()` atualiza uma vez por tick e `play()` só é chamado quando muda o nome.
- O jogador agora se move somente nas quatro direções cardinais; as animações direcionais existentes são preservadas e não há rotação/inclinação do sprite.
- O filtro nearest permanece aplicado ao AnimatedSprite2D durante mudanças de zoom. Foram mantidos sprite e colisão concentrada nos pés.
- Validação manual da Fase 02 aprovada pelo usuário, incluindo animações cardinais, velocidades, transições e colisões. A decisão posterior de movimentação cardinal foi implementada e também passou pelos testes automatizados.
- Testes headless automatizados cobrem 55 verificações de movimentação cardinal, prioridade de teclas, animação, avanço real de frames, transições, câmera, zoom, nitidez configurada e colisões.
- Dependência local: `assets/characters/player/kettoman/character1.png` é necessária para executar o projeto e permanece fora do Git porque os termos proíbem redistribuir o asset isoladamente. Ver `docs/ASSETS.md`.

## Propostas técnicas (não decisões de gameplay)
- Para fases futuras: TileMapLayer para mapas em camadas; colisão e ordenação por Y conforme necessário.
- Sprites em camadas para personalização, sincronizadas entre frames, seguem pendentes para a fase de personagem.
- Transições com identificadores de destino e pontos de entrada; evitar reativação imediata da transição.
- Oclusão dinâmica por paredes a prototipar; não confundir com simples escurecimento do cômodo inteiro.
- Recursos `.tres` e outras pastas só devem ser criados se uma fase autorizada precisar deles.
- Ignorar cache .godot/ no Git, não confundir com project.godot. Preservar arquivos .uid quando gerados pela engine.

## Pendente
Resolução definitiva, valores finais de movimento e zoom após playtest, dimensões de mapas além do cenário de teste, volumes finais de colisão, configuração visual definitiva, estratégia de testes mais ampla e exportação. As animações integradas e as velocidades atuais foram aprovadas para o protótipo; não inventar valores finais.
