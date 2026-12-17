# pokevalley (nome provisório)

RPG 2D de fazenda, exploração e coleção de criaturas, ambientado em um interior nostálgico. Projeto para Windows, desenvolvido com Godot 4, GDScript e apoio do Codex.

## Executar
Abra `project.godot` pelo gerenciador do Godot 4 e pressione F5 para executar a cena principal configurada em `scenes/main.tscn`.

Após a Fase 01, a cena principal abre o cenário técnico em `scenes/levels/test_level.tscn`. Use WASD ou as setas para mover em quatro direções; ao pressionar direções diferentes, prevalece a última tecla pressionada. Ao soltá-la, uma direção anterior ainda mantida volta a controlar o personagem. Segure Shift para correr e use a roda do mouse para ajustar o zoom da câmera.

A cena do protagonista depende do spritesheet local `assets/characters/player/kettoman/character1.png`. O arquivo original não é versionado; obtenha-o da distribuição oficial Kettoman antes de executar em outra cópia do projeto. A licença permite uso comercial no jogo, mas proíbe redistribuição do arquivo isolado.

Nesta máquina, o executável instalado pela Steam é `D:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe` (Godot `4.8.stable.steam.6b1d9928d`). Para validar pelo PowerShell, na pasta do projeto:

```powershell
$godot = 'D:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe'
& $godot --version
& $godot --headless --editor --path 'C:\Users\Leonardo\Documents\pokevalley' --import
& $godot --headless --path 'C:\Users\Leonardo\Documents\pokevalley' --scene 'res://scenes/main.tscn' --quit-after 2 --log-file 'C:\Users\Leonardo\Documents\pokevalley\.godot\headless-validation.log'
```

Os comandos de importação e execução devem terminar com código de saída `0`. A execução headless grava o log dentro de `.godot/`, pasta ignorada pelo Git.

Para executar os testes automatizados de movimentação:

```powershell
& $godot --headless --path 'C:\Users\Leonardo\Documents\pokevalley' --script 'res://tests/test_movement.gd' --log-file 'C:\Users\Leonardo\Documents\pokevalley\.godot\movement-tests.log'
```

O teste deve imprimir `PASS: movement tests (55 checks)` e terminar com código `0`. A validação interativa de controles e apresentação visual ainda deve ser feita pelo editor/jogo.

O projeto organiza as cenas em `scenes/`. Outros diretórios só serão criados quando uma fase autorizada precisar deles. O cache local `.godot/` e os arquivos Android gerados permanecem ignorados pelo Git.

## Documentação
- [GDD](docs/GDD.md): visão e decisões de gameplay.
- [Direção artística](docs/ART_DIRECTION.md): visual e personagem.
- [Mundo](docs/WORLD_DESIGN.md): cenários e conexões.
- [Design técnico](docs/TECHNICAL_DESIGN.md): requisitos e propostas técnicas.
- [Roadmap](docs/ROADMAP.md): fases e critérios.
- [Decisões](docs/DECISIONS.md): decisões e mudanças.
- [Backlog](docs/BACKLOG.md): funcionalidades futuras e pendências.

Leia AGENTS.md antes de implementar. Nenhuma fase posterior está autorizada automaticamente.
