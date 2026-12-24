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
| Média | Item da foice | Cortar vegetação não dá nada. A fibra vegetal agora existe como item dos barris; falta decidir se a foice também a dá. |
| Alta | O que é a água da HUD | A barra com a gota está pronta e oculta: falta definir se é a sede do jogador ou a carga do regador, que hoje não tem limite. |
| Média | Minérios e outros recursos | A picareta só dá pedra. Faltam itens aprovados. |
| Baixa | Estágios da árvore que volta | A folha do bordo tem muda e árvore jovem; hoje ela reaparece inteira. |
| Média | Inventário por teclado e controle | Abrir e escolher slots funciona por teclado; mover itens exige mouse. |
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

## Pendências dos ajustes do playtest (2026-12-23)

| Prioridade | Item | Justificativa |
|---|---|---|
| Alta | Aprovação da mira pelo mouse, dos volumes e do menu | Conferidos em testes e capturas, não jogando nem ouvindo. |
| Alta | Sistema de melhoria de ferramentas | A picareta de ferro só existe como item de teste. Falta decidir como obtê-la; depois, esvaziar `Test Items`. |
| Alta | Antes de publicar: conferir uma exportação sem debug | Barras e itens de teste dependem de `OS.is_debug_build()`; nenhuma exportação foi feita ainda. |
| Média | Mira por controle | O alvo depende do mouse; um gamepad precisará de cursor ou mira própria. |
| Média | Níveis das outras ferramentas | A estrutura serve a todas, mas só a picareta tem um segundo nível. |
| Média | Música | O menu já a prevê; faltam as faixas e o bus "Music". |
| Baixa | Outras categorias de configurações | Vídeo e remapeamento de controles. |
| Baixa | Aviso do motor ao fechar durante um som | O Godot acusa recursos em uso se o jogo encerrar no meio de um som. Sem efeito para o jogador; nos testes foi resolvido parando os sons. |

## Pendências do segundo playtest (2026-12-23)

| Prioridade | Item | Justificativa |
|---|---|---|
| Alta | Tela de créditos | Os emotes (CC BY-SA) exigem crédito a Kicked-in-Teeth, também no jogo publicado. |
| Média | Aprovação de móveis, relógio, escala e emotes | Conferidos em testes e capturas, não jogando. |
| Baixa | Ícones próprios das decorações | Usam o desenho do objeto; os grandes aparecem reduzidos no slot. |
| Média | Ícones de controle (gamepad) | A folha já está em `assets/ui/input/vryell/`; não há mapeamento de gamepad. |
| Baixa | Emotes de criaturas | `EmoteBubble` está pronto; não há criaturas. |

## Pendências do terceiro playtest (2026-12-23)

| Prioridade | Item | Justificativa |
|---|---|---|
| Alta | Aprovação de transporte, rotação, cercas e barris | Conferidos em testes e capturas, não jogando. |
| Alta | Equilíbrio do loot e da renovação diária | Pesos, quantidades, 2 a 4 barris por dia e máximo de 8 são provisórios. |
| Média | Desenhos para girar | Faltam lados de mesa, criado-mudo, cômoda, estante, baú, lareira, tapete, tronco e caixote; na cama faltam a vista de trás e a cabeceira à direita. |
| Média | Animação de carregar | O personagem não tem quadros com os braços erguidos; o objeto só aparece acima da cabeça. |
| Média | Desenhos de barril | Falta um barril quebrado (hoje são lascas simples) e um que diferencie o de loot do decorativo da casa. |
| Média | Ícone da fibra vegetal | Usa uma moita do tileset de grama. |
| Média | Teclas Esc e F1 a F12 no estilo novo | O pacote Simple Keys não as tem; seguem com o desenho anterior. |
| Média | Portão de cerca | Uma cerca fechada só se atravessa tirando um segmento. |
| Baixa | Guardar o baú com o conteúdo | O baú muda de lugar com os itens, mas não vai para a mochila. |
| Baixa | Decorações da casa ao ar livre | `Places` permite; falta decidir quais. |
| Baixa | Deterioração das cercas | Adiada pelo usuário; o estado já existe. |
| Baixa | Arquivos sem uso | `farm_fences.tres` e `barrel_group.tscn` não são mais usados pela fazenda. |

## Pendências da economia e das regiões (2026-12-23)

| Prioridade | Item | Justificativa |
|---|---|---|
| Alta | Aprovação de mapas, preços, nomes e falas | Conferidos em testes e capturas, não jogando. |
| Alta | Arte de NPCs e construções | Provisória: recolorida do jogador e da casa. |
| Média | Estações das culturas | Precisa de culturas de verão, outono e inverno. |
| Média | Sons de moeda e interface, música | Usa um passo com tom alterado; não há música. |
| Média | Frutas | Os lugares estão reservados; faltam arte e itens. |
| Média | Planta morta | Só recolorida; falta desenho. |
| Baixa | Interiores das casas | As portas não abrem. |

Resolvidos: "Fonte de sementes", "Guardar o baú com o conteúdo" e "Animação de carregar" (provisória).

## Pendências do personagem, dos saves e do clima (2026-12-23)

| Prioridade | Item | Justificativa |
|---|---|---|
| Alta | Aprovação de tudo o que entrou nesta etapa | Conferido em testes e capturas, não jogando. |
| Alta | Mesa de criação, fruta e cápsula de captura | Ideia do usuário; itens, receitas e nomes a definir. |
| Média | Sons de fundo | Presentes; volumes ajustados por medição, não de ouvido. Origem e termos sem confirmação. Falta decidir o uso de `night-forest.mp3`. |
| Alta | Licença dos modelos Craftpix | A página dos termos recusou a visita automática. |
| Média | O que tira vida e o que acontece em zero | Decisão de design. |
| Média | Chuva regar as plantas | Decisão de design. |
| Média | Moradores das casas | Decisão de design. |
| Baixa | Água congelada, telhados com neve e plantações por estação | As cores mudam só na folhagem. |
| Baixa | Mapa por estação | O desenho mostra sempre a primavera. |

Resolvidos: "Interiores das casas". "Música" tem canal e volume, mas aguarda os arquivos.

## Pendências da fazenda nova e da dungeon (2026-12-23)

| Prioridade | Item | Justificativa |
|---|---|---|
| Alta | Aprovação visual da fazenda, da dungeon e da interface | Conferidas em testes e capturas, não jogando. |
| Média | Valor e chance das moedas nos barris | 40%, de 5 a 20: provisório. |
| Média | Função da dungeon | Combate, inimigos e recompensas são decisão de design. |
| Baixa | Aviso longo com a interface em 150% | Em 1152x648, junto das dicas de tecla, encosta no painel de status. |
| Baixa | Lojas no vilarejo | Ficaram sem porta ao passarem para a fazenda; decidir quando ele reabrir. |
| Baixa | Rochas, barris, cercas e ferramentas | Ainda na arte anterior, de contorno preto. |

Resolvido: "Lojas fora de alcance".
