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
| Média | Tela de opções com volume | O bus SFX está pronto para receber o controle. |
| Baixa | Porta da casa animada | A folha `doors_wooden.png` tem os quadros, mas em outro estilo. |
| Baixa | Segundo andar, cômodos e oclusão por paredes | Substituídos nesta fase por ambiente único; retomar com a expansão da casa. |

## Sistemas futuros registrados pelo usuário
Dependências sugeridas, a confirmar antes de cada fase.

| Sistema | Depende de |
|---|---|
| Expansão da casa | Economia ou materiais, e persistência |
| Árvores frutíferas | Arte de árvores com frutos e colisão da planta; `CropData` já aceita culturas sem terra arada e sem rega |
| Cápsulas de captura | Árvores frutíferas e fabricação |
| Vegetação alta e encontros | Sistema de criaturas |
| Combate por turnos | Sistema de criaturas |

## Pendências das Fases 06 e 07 (2026-12-23)

| Prioridade | Item | Justificativa |
|---|---|---|
| Alta | Balanceamento | Golpes, quantidades coletadas e custos de energia são provisórios. |
| Média | Animação do personagem usando ferramentas | O pacote do personagem só tem parado e andando. A ferramenta se move, mas o corpo não acompanha. |
| Média | Sons próprios de ferramentas | Hoje são sons de passos: terra, madeira e pedra (queda), grama (arrasto) e poça para o regador. |
| Média | Item da foice | Cortar vegetação não dá nada: não há ícone nem item aprovado, como fibra. |
| Média | Reabastecer o regador | O regador não tem limite de água. |
| Média | Renovação de árvores, pedras e arbustos | O que é coletado não volta. Depende do calendário. |
| Média | Inventário por teclado e controle | Abrir e escolher slots funciona por teclado; mover itens exige mouse. |
| Baixa | Fonte em pixel art | Números usam dígitos próprios; os textos usam a fonte padrão do Godot. |
| Baixa | Cantos internos da terra preparada | A folha não tem peças para cantos côncavos; canteiros em L mostram cantos retos. |
| Baixa | Descartar itens no chão | Soltar fora da janela devolve o item ao slot. |

## Pendências da Fase 08 (2026-12-23)

| Prioridade | Item | Justificativa |
|---|---|---|
| Alta | Aprovação visual, sonora e funcional | Interface, luz do dia e sons foram conferidos em capturas e testes, não pelo usuário. |
| Alta | Balanceamento | Dias de crescimento, sementes iniciais, energia e duração do dia são provisórios. |
| Alta | Fonte de sementes | Só existem as iniciais. Sem comércio, batata e cebola acabam; o morango se mantém. |
| Média | Menu inicial | Não há como criar um jogo novo ou escolher save sem mexer nos arquivos. |
| Média | Salvar no meio do dia | Fechar o jogo perde o que foi feito desde o último sono. |
| Média | Regras e visual das estações | As estações passam, mas nenhuma cultura as usa e o cenário não muda. Só há arte de culturas de primavera. |
| Baixa | Desfazer terra preparada ou remover planta | Terra arada fica para sempre e uma semente plantada errada só sai na colheita. |
| Baixa | Sons próprios de baú, plantio e colheita | Usam amostras do pacote de passos. |
| Baixa | Nome estável para coletáveis | O save identifica árvores e pedras pelo caminho na cena; renomeá-las faz voltarem. |
