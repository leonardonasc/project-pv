# Registro de decisões

- Conceito: fazenda + criaturas, atmosfera aconchegante e mágica; exploração igualmente importante.
- Universo E: interior nostálgico dos anos 90/2000.
- Arte A+C, posteriormente refinada: estrutura clássica, visual moderno estilo Stardew, sem cópia de Pokémon.
- Tiles 16×16 confirmados; personagens ~32×32; movimento atual em quatro direções, animações em 4; controles WASD/setas, Shift; câmera centralizada e zoom ajustável.
- Mundo B: mapas conectados e transição instantânea.
- Criaturas A+C: animais e monstros fantásticos, elementos tradicionais; nomes genéricos provisórios.
- Fazenda: herança familiar, abandonada, limites fixos, casa japonesa de dois andares, personalização interna/externa.
- Revisão da fazenda: proposta anterior de colinas e cachoeiras cancelada; agora clareira plana com rios e lagoas. Colinas e cachoeiras permanecem nos campos silvestres.
- Casa: sala/cozinha/hall; quarto/corredor; computador no quarto; oclusão inspirada em Among Us; ampliação de cômodos permitida.
- Caminho rural, vilarejo e campos: ver WORLD_DESIGN.md.
- Computador e scanner são únicos equipamentos explicitamente aprovados; adiados.
- Godot 4 + GDScript escolhidos; projeto local criado como pokevalley. Nome comercial não definido.
- Regra de escopo: sugestões não são decisões; usuário aprova mudanças criativas.
- Priorizar desenvolvimento funcional com assets gratuitos já organizados pelo usuário e preservar sua estrutura atual.
- Personalização do protagonista e produção de arte própria adiadas. A Fase 02 passa a integrar personagem pronto e animações existentes, após confirmar mapa e licença.
- Pacote Kenney descartado por preferência visual; não baixar nem integrar.
- Licenças dos assets presentes não confirmadas. Não presumir autorização de uso, publicação ou redistribuição antes de verificar os termos de cada pacote.
- Revisão de controle aprovada após a Fase 02: protagonista move-se em quatro direções, sem diagonal; entre direções simultâneas prevalece a última tecla pressionada e, ao soltá-la, retoma-se outra tecla direcional ainda mantida. Movimento continua livre, sem grade.

## Prototype asset strategy (2026-12)
- Use free, origin-confirmed third-party art as temporary functional placeholders and replace it with original commissioned art later.
- Current Phase 03 demonstration uses Tiny Farm RPG by Maeve for the protagonist and selected environment sprites. Preserve attribution and no-redistribution terms; package files remain local and excluded from version control.
- MetroCity 2.0 is reserved for possible future testing and is not used or mixed into the current prototype.
- Use resource-based visual profiles so art replacements do not require changing movement/map logic.
- These technical choices do not approve new game design, final art direction, or future mechanics.

## Revisão da Fase 04 (2026-12-22)
Decisões técnicas reversíveis. As escolhas visuais aguardam aprovação do usuário.
- Mantida a área compacta de 40x30 tiles e a clareira plana, sem colinas ou cachoeiras.
- Chão, água, mata e objetos naturais usam Bloomseed; casa, cercas, bordos e personagem seguem do Tiny Farm RPG. Motivo: só o Bloomseed tem bordas de grama com dois tons, barranco e água animada que combinam entre si. Uma árvore rosa marca a casa como ponto de referência.
- Caminhos são aberturas na grama sobre uma camada de terra, em vez de tiles de terra por cima da grama.
- `WorldMap` passou a ser a base de mapas compostos no editor; a montagem por código ficou em `DemoMap`, só para os mapas técnicos.
- O zoom mínimo efetivo respeita o tamanho do mapa em `farm.tscn`; a faixa 1.0–4.0 continua valendo onde o mapa cobre a tela.
- Camadas de física: 1 = cenário, 2 = jogador.

## Fase 05 (2026-12-23)
Decisões do usuário:
- Fase 04 aprovada visual e funcionalmente.
- A casa é, por ora, um ambiente único. Substitui os dois andares e a oclusão por paredes, que ficam para expansões futuras.
- A transição entre mapas é animada por um quadrado preto que gira. Substitui a transição instantânea.
- Prioridade ao ciclo de vida rural; criaturas e combate não devem ser iniciados.

Decisões técnicas reversíveis:
- A porta exige andar na direção dela, para não abrir quando o jogador passa na frente.
- O zoom escolhido é guardado à parte do zoom exigido pelo mapa e volta ao sair da casa.
- WAV é o formato usado nos passos (curtos e sem custo de decodificação); os OGG equivalentes ficam guardados sem importação.
- Terra é a superfície de fallback.
- A arte lateral do personagem olha para a direita; só a esquerda é espelhada. Uma inversão feita durante esta fase foi desfeita após o teste do usuário.
- Passos: o pacote WASD Sound substitui o Walrus em grama, terra, madeira, pedra e chão de mata, com seis amostras por superfície para andar e seis para correr. O tapete segue com o Walrus, porque o WASD não tem equivalente.
- Fazenda antiga (`farm_reference.tscn` e recursos exclusivos) removida com autorização do usuário.

## Fases 06 e 07 (2026-12-23)
Decisões do usuário:
- A Fase 06 passa a ser inventário e hotbar; a Fase 07, ferramentas. Os mapas antes numerados assim aguardam nova ordem.
- Enxada, regador, machado, picareta e foice são as ferramentas iniciais.
- Sem calendário, crescimento de plantas, criaturas, combate ou balanceamento definitivo.

Decisões técnicas reversíveis:
- A roda do mouse troca o slot da hotbar; o zoom passa a exigir Ctrl.
- A hotbar é uma vista dos primeiros slots da mochila, sem dados próprios.
- As ferramentas miram pela direção do personagem, nunca pelo mouse.
- Um objeto só é coletável se tiver o nó `Harvestable`; o resto é decoração.
- Com o inventário cheio, árvore ou pedra não é destruída.
- Golpe sem alvo mostra a animação, mas não gasta energia nem faz som.
- Mapas visitados guardam as mudanças durante a sessão; sem isso, entrar na casa desfaria o trabalho na fazenda.
- "Madeira" e "Pedra" foram criadas como materiais mínimos para machado e picareta terem resultado. Aprovadas pelo usuário; o balanceamento segue provisório.

## Fase 08 — primeiro ciclo jogável (2026-12-23)
Decisões do usuário:
- Dia das 06:00 à 00:00 em cerca de 15 minutos reais, quatro estações de 14 dias, início na primavera, energia máxima de 100. Valores provisórios.
- Salvamento automático ao fim de cada dia. Personalização do protagonista segue adiada.
- Sementes iniciais, sem lojas: parte com o personagem, parte no baú.

Escolhas provisórias, a confirmar:
- Culturas: batata (5 dias), cebola (6 dias) e morango (7 dias, depois a cada 3). Todas crescem em qualquer estação.
- Sem rega a planta não cresce, mas não morre. Cada colheita rende uma unidade.
- Cada uso com efeito de ferramenta gasta 1 de energia; plantar e colher não gastam.
- À meia-noite o personagem volta para a cama, sem penalidade.

Decisões técnicas reversíveis:
- O dia só muda em `GameSession.end_day`, com a tela coberta e todos os mapas reduzidos a dados. As plantas crescem nesse ponto e em nenhum outro.
- O save tem versão e verificação de conteúdo, é gravado em arquivo temporário e guarda a cópia anterior. Arquivos ilegíveis são renomeados, nunca apagados.
- A cena principal passou a iniciar a partida em casa, em vez de abrir a fazenda.
- Ao meio-dia a cor do cenário é exatamente a aprovada; a luz só muda no começo da manhã e a partir do fim da tarde.
