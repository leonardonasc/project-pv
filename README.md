# pokevalley (nome provisório)

RPG 2D de fazenda, exploração e coleção de criaturas. Projeto para Windows em Godot 4 e GDScript.

## Executar

Abra `project.godot` no Godot 4 e pressione F5. A cena principal inicia o mapa de demonstração da clareira. A saída leste leva ao segundo mapa de testes; a passagem oeste retorna.

Use WASD ou as setas para mover em quatro direções. A última tecla direcional pressionada tem prioridade. Segure Shift para correr e use a roda do mouse para ajustar o zoom.

O personagem e os cenários usam assets provisórios locais do Tiny Farm RPG. Os PNGs de terceiros permanecem fora do Git. MetroCity está preservado localmente para uso futuro. Consulte [ASSETS.md](docs/ASSETS.md) para autoria, créditos, licenças e organização.

## Verificações headless

```powershell
$godot = 'D:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe'
& $godot --headless --editor --path . --import --quit
& $godot --headless --path . --scene res://scenes/main.tscn --quit-after 2
& $godot --headless --path . --script tests/test_movement.gd
& $godot --headless --path . --script tests/test_world.gd
```

Os testes aprovados verificam 57 critérios de movimentação e 51 de mapas. A validação visual integral com F5 também foi aprovada.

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
Abra `scenes/levels/farm.tscn` para visualizar e editar o cenário no editor 2D. Pinte `Terrain`, `Paths` e `Water` pelas ferramentas de TileMap; mova as instâncias de `scenes/objects/` para reposicionar árvores, arbustos, pedras e casa; ajuste `CollisionShape2D` e os marcadores em `EntryPoints` no painel de cena. As edições ficam salvas na própria cena e não são reconstruídas pelo script ao iniciar o jogo. Ajuste `map_size_tiles` no nó Farm quando alterar a área do mapa para manter os limites da câmera correspondentes.
