# Backlog — não implementar agora

## Conceitos aprovados, implementação futura
Criaturas e captura híbrida; combate por turnos; evoluções; fazenda funcional; dias e estações; amizades e romances; narrativa de mistério e jornada; computador e scanner; outros cenários aprovados (floresta, lago, minas, ruínas, vulcão); cooperativo futuro.

## Decisões pendentes
Nome final do jogo e das criaturas; trio inicial (design, atributos, obtenção); lista completa de tipos e balanceamento; regras de captura e combate; agricultura, economia, inventário; NPCs, estabelecimentos e história detalhada; outros itens (nenhum aprovado); comportamento detalhado do scanner; medidas e conexões finais dos mapas; arte e interface definitivas.

Não confundir ideias sugeridas anteriormente (máquinas, oficinas, equipamentos extras, funcionalidades específicas de criaturas etc.) com requisitos. Somente incluir após discussão e aprovação explícita.

## Estratégia de produção e assets
- Fase 02: integrar personagem pronto e animações existentes; não iniciar antes de autorização própria.
- Confirmar origem, licença e atribuições dos spritesheets e tilesets antes da integração ou redistribuição.
- Personalização do protagonista e produção de arte própria adiadas.
- Preservar a estrutura atual da pasta `assets/`.
- Pacote Kenney descartado por preferência visual.

## Later production work
- Replace temporary third-party prototype sprites with commissioned original art after the art direction and production scope are approved.
- Keep MetroCity 2.0 reserved; do not integrate it into the Phase 03 scenes.
- Before publishing a build, ensure third-party PNG packs are not redistributed in violation of their terms and include the required Maeve Devs credit for Tiny Farm RPG assets.

## Pendências técnicas das fases 00 a 04 (revisão de 2026-12-22)

| Prioridade | Item | Justificativa |
|---|---|---|
| Média | Casa japonesa de dois andares | GDD e WORLD_DESIGN pedem; nenhum asset disponível representa isso. A casa atual é provisória. |
| Média | Suavidade em monitores acima de 60 Hz | A física roda a 60 Hz sem interpolação. Ativar `physics_interpolation` muda a sensação aprovada e exige reset nos teleportes; testar antes. |
| Média | Suporte a controle | O jogador já lê o Input Map para teclas, mas eixos e botões de gamepad não estão mapeados nem tratados. |
| Baixa | Personagem invisível no editor | As animações são montadas ao iniciar, a partir de PlayerVisualProfile. O marcador `EntryPoints/Start` indica a posição. |
| Baixa | Peças de borda para faixas de 1 tile | Os atlas Bloomseed só cobrem aberturas de 2 tiles ou mais. |
| Baixa | Animação de caminhada contra obstáculos | O personagem continua andando no lugar quando bloqueado. Comportamento anterior preservado. |

Personalização do protagonista não existe no projeto: segue adiada por decisão registrada em DECISIONS.md.

## Pendências da Fase 05 (2026-12-23)

| Prioridade | Item | Justificativa |
|---|---|---|
| Alta | Tecla de interação e aviso na tela | `InteractionPoint` já existe na cama e no baú; nada o aciona. Pré-requisito de sono, baú e agricultura. |
| Média | Tela de opções com volume | O bus SFX está pronto para receber o controle. |
| Baixa | Porta da casa animada | A folha `doors_wooden.png` tem os quadros, mas em outro estilo. |
| Baixa | Segundo andar, cômodos e oclusão por paredes | Substituídos nesta fase por ambiente único; retomar com a expansão da casa. |

## Sistemas futuros registrados pelo usuário
Dependências sugeridas, a confirmar antes de cada fase.

| Sistema | Depende de |
|---|---|
| Inventário | Interação |
| Armazenamento (baú) | Inventário e persistência |
| Energia e ferramentas | Inventário |
| Agricultura | Ferramentas, calendário e persistência |
| Sono (cama) | Calendário, energia e persistência |
| Quatro estações | Calendário e agricultura |
| Expansão da casa | Economia ou materiais, e persistência |
| Árvores frutíferas e cápsulas de captura | Agricultura, inventário e fabricação |
| Vegetação alta e encontros | Sistema de criaturas |
| Combate por turnos | Sistema de criaturas |
