# Design técnico

## Requisitos aprovados
Godot 4, GDScript, Windows. WASD e setas, caminhada padrão, corrida enquanto Shift estiver pressionado, movimento livre em 8 direções, animação em 4, câmera centralizada, zoom ajustável, transições instantâneas, personagem personalizável, tiles 16×16 e sprite aproximadamente 32×32. Colisões e oclusão de interiores precisam ser implementadas na fase correspondente.

## Fundação implementada — Fase 00
- Godot instalado pela Steam: `D:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe`, versão `4.8.stable.steam.6b1d9928d`.
- O projeto declara Godot 4.8, renderer Compatibility (GL) e física Jolt; esses parâmetros foram preservados.
- A cena principal é `res://scenes/main.tscn`, com somente um nó raiz `Node2D`. É uma cena vazia provisória, sem gameplay ou arte.
- `scenes/` é a única pasta de estrutura criada nesta fase. `assets/`, `scripts/`, `resources/` e `tests/` ficam para quando forem necessários.
- `git init` criou o repositório local vazio. Não foi criado commit. `.gitignore` ignora `.godot/` e `/android/`; `git check-ignore` confirmou os dois padrões.
- Importação headless concluída com código de saída `0`: `godot.windows.opt.tools.64.exe --headless --editor --path <projeto> --import`.
- Inicialização explícita de `res://scenes/main.tscn` e encerramento após 2 iterações concluídos com código de saída `0`: `godot.windows.opt.tools.64.exe --headless --path <projeto> --scene res://scenes/main.tscn --quit-after 2 --log-file <projeto>/.godot/headless-validation.log`.
- O processo Godot imprimiu `ERROR: Failed to read the root certificate store.` em ambos os comandos. A importação e a cena mesmo assim terminaram com código `0`; o aviso está relacionado ao acesso ao armazenamento de certificados do ambiente e não indicou falha ao carregar o projeto/cena. O primeiro teste de execução também mostrou falha ao gravar em `user://logs`; repetir com `--log-file` dentro de `.godot/` removeu os erros de gravação do log.
- Git 2.46.0 está instalado. `git status` confirmou repositório novo na branch `master`, sem commits e com os arquivos do projeto ainda não rastreados.
- Comandos reproduzíveis, usando o caminho absoluto do executável e do projeto, estão no README.md. Não é necessário alterar PATH nem configuração global.

## Propostas técnicas (não decisões de gameplay)
- Renderer Compatibility foi recomendado; verificar configuração existente antes de mudar.
- CharacterBody2D para jogador; InputMap para ações; normalizar diagonais e usar física para deslocamento.
- Camera2D para câmera centralizada; definir limites e passos de zoom após testes.
- TileMapLayer para mapas em camadas; colisão e ordenação por Y conforme necessário. Conferir versão instalada.
- Cenas .tscn reutilizáveis; recursos .tres quando úteis. Sprites em camadas para personalização, sincronizadas entre frames.
- Transições com identificadores de destino e pontos de entrada; evitar reativação imediata da transição.
- Oclusão dinâmica por paredes a prototipar; não confundir com simples escurecimento do cômodo inteiro.
- Estrutura sugerida: assets/, scenes/, scripts/, resources/, tests/, docs/. Criar apenas o necessário à fase.
- Ignorar cache .godot/ no Git, não confundir com project.godot. Preservar arquivos .uid quando gerados pela engine.

## Pendente
Versão exata instalada e caminho do executável, resolução, velocidades, limites de zoom, dimensões de mapas, volumes de colisão, configuração de renderização definitiva, estratégia de testes e exportação. Não inventar valores finais; constantes provisórias de protótipo devem ser identificadas.
