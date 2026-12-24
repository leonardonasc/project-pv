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
- A porta exige andar na direção dela, para não abrir quando o jogador passa na frente. (Substituída no segundo playtest: a área fica dentro do vão.)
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
- As ferramentas miram pela direção do personagem, nunca pelo mouse. (Substituída após o playtest das Fases 08 e 09.)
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

## Fase 09 — renovação de recursos (2026-12-23)
- Provisório, a confirmar: árvores voltam em 7 dias, pedras em 5 e arbustos em 3. `Regrow Days` 0 torna a coleta permanente, útil para limpar terreno de vez.
- O save guarda há quantos dias cada objeto foi coletado, e não o prazo; mudar o prazo vale para saves existentes. Saves anteriores continuam válidos.

## Ajustes do playtest das Fases 08 e 09 (2026-12-23)
Decisões do usuário:
- O mouse escolhe o alvo de ferramentas, plantio, colheita e interações. Substitui a mira pela direção do personagem (Fases 06 e 07). O personagem vira para o alvo só ao agir e nunca anda até ele.
- Botão esquerdo usa a ferramenta ou o item; botão direito interage; E só abre e fecha o inventário; Esc fecha interfaces.
- Pedras pequenas quebram com a picareta básica; grandes exigem uma de nível superior.
- Árvores coletáveis, tocos, troncos caídos e galhos quebram com o machado, e as árvores rendem mais. Uma orientação anterior, que protegia os tocos, foi corrigida pelo usuário antes de ser implementada.
- Menu de configurações com Áudio. Barras de crescimento para debug, fora das builds de produção.

Escolhas provisórias, a confirmar:
- Resistências, rendimentos e prazos da tabela do README. Tocos, troncos e galhos voltam em 7 dias, como as árvores.
- O toco deixado por uma árvore pode ser cortado, não volta sozinho e some quando a árvore renasce.
- Picareta de ferro: nível 2, poder 2. Entregue só como item de teste em builds de debug.
- Volumes padrão: geral 80%, efeitos 50%, passos 40%, cerca de 8 a 10 dB abaixo do volume anterior.
- Continuam coletáveis só as três árvores que já eram; as demais são o limite da mata.

Decisões técnicas reversíveis:
- Alcance de 1 tile nas oito direções. Para objetos, conta a distância até a base, não até a copa.
- Fora do alcance ou atrás de um obstáculo não há golpe. Alvo ao alcance em que a ferramenta não serve mantém o golpe sem efeito; nenhum dos dois gasta energia.
- I, Tab e Espaço seguem como atalhos alternativos. Portas ainda abrem ao andar contra elas.
- Passos ganharam um bus próprio, independente dos efeitos. Não há bus de música porque não há música; o controle aparece quando o bus "Music" existir.
- A hotbar passa para o topo quando taparia o que está em volta do jogador, na borda de baixo do mapa.

## Segundo playtest (2026-12-23)
Decisões do usuário:
- Árvores acessíveis em área aberta são cortáveis; as da borda da mata podem ser indestrutíveis. Objetos iguais se comportam igual.
- A seleção segue o tamanho visual do objeto, separada da colisão física e do alcance.
- Entrar e sair da casa é automático, sem clique. Substitui o botão direito nas portas.
- Relógio com sol, lua e períodos do dia, sobre o calendário existente.
- Móveis reposicionáveis: botão esquerdo move, botão direito usa, Esc cancela.
- Tamanho da interface de 75% a 150%, sem mudar câmera ou mundo.
- Fonte pixelada em toda a interface, escolhida pelo usuário antes de ser adicionada. **Pendente.**

Escolhas provisórias, a confirmar:
- A regra das árvores é por espécie: bordos, mudas e a árvore florida são coletáveis; as redondas (`TreeDark`, `TreeLight`) são a borda. Muda: 1 golpe, 1 madeira. Árvore florida: valores da árvore grande.
- Períodos: amanhecer 5h, dia 8h, entardecer 16h, noite 20h, junto com as cores do cenário.
- Mover móveis não exige proximidade, não gasta energia e para o relógio. Lareira, janelas e quadros são fixos.
- Emotes do jogador: gota sem energia, exclamação em ação recusada, coração ao colher.

Decisões técnicas reversíveis:
- Entre objetos sobrepostos sob o mouse, vence o que está ao alcance; depois, o que está na frente.
- O vão da porta da casa é um recuo na colisão, então passar em frente não a ativa.
- Um lugar é recusado se fechar a passagem até as portas ou se cama ou baú ficarem sem um lado livre. A cama leva junto o ponto de acordar.
- As dicas do Godot foram trocadas por uma própria, porque ignoram a escala da interface.

## Móveis e decorações (2026-12-23)
Decisões do usuário:
- Decorações vão para a mochila com o botão esquerdo e voltam pela hotbar; também cabem no baú. Com a mochila cheia, ficam no lugar.
- Móveis funcionais continuam no reposicionamento direto e não vão para a mochila.
- O comportamento vem de propriedades do objeto, não do nome.
- A ocupação do chão é a base do móvel, não o desenho. Com o mouse além da parede, o objeto fica encostado nela. Outro móvel no caminho só invalida o lugar.

Escolhas provisórias, a confirmar:
- São decorações: tapete, abajur, vasos, barril, caixote, tronco, quadros e relógio de parede. São móveis: cama, baú, mesinha, cômoda, estante, mesa e cadeiras. Troca-se pelo campo `Item`.
- Quadros e relógio só ficam na face da parede, sem cobrir janelas nem a chaminé.
- Os nomes dos itens descrevem os objetos que já existiam; pilhas de até 99.
- Recolher e colocar não gastam energia nem exigem proximidade. Decorações só são colocadas na casa.

Decisões técnicas reversíveis:
- O grid conta a partir do canto da ocupação. Também valem os lugares encostados nas paredes e o lugar original de cada objeto, mesmo fora do grid.
- Com uma decoração na mão, onde ela não cabe o clique vale para o objeto apontado.

## Terceiro playtest (2026-12-23)
Decisões do usuário:
- Todo objeto pego vai para cima da cabeça do jogador, que pode andar, girar (R), colocar, cancelar ou trocar de slot para guardar. Substitui o recolhimento com um clique.
- Camas e móveis podem ser guardados. Um móvel é guardado com o que está em cima; se não couber tudo, nada muda e aparece "Sem espaço no inventário".
- A escala da interface é um controle deslizante de 75% a 150%.
- Cercas são objetos, com reparo em madeira e sem deterioração por tempo.
- Barris externos fechados são de loot; a recompensa só sai ao quebrar. Novos aparecem a cada dia.

Escolhas provisórias, a confirmar:
- O baú muda de lugar com o conteúdo, mas não vai para a mochila.
- Sair do mapa ou dormir carregando um objeto o devolve ao lugar de origem. O relógio não para durante o transporte.
- Só giram os objetos com desenho para isso: cadeira (4 lados), cama (2) e cerca (ligações).
- Na fazenda, pega-se e coloca-se a até 3 tiles; decorações da casa continuam só na casa.
- Reparo: 2 madeiras. Barril: 2 golpes de machado, 1 a 3 itens diferentes. Por dia: 2 a 4 barris, no máximo 8 no mapa.
- "Fibra vegetal" foi criada como item porque o usuário a listou no loot; ainda não tem outro uso.
- O grupo de três barris da fazenda virou três barris de loot; o barril aberto e o caixote quebrado seguem decorativos.
- Sem cama colocada, o dia começa no ponto de entrada da casa.
- O usuário aprovou baixar a fonte monogram e usá-la em toda a interface.

## Economia, vilarejo e regiões (2026-12-23)
Decisões do usuário:
- Objetos têm identidade única e definitiva; plantas morrem após 7 dias seguidos sem água e saem com a foice.
- Pegar um objeto o põe direto na mão, como no Stardew Valley. Substitui o transporte do terceiro playtest; o baú agora vai para a mochila com o conteúdo.
- Caminho rural liga fazenda, vilarejo e campos silvestres. Uma moeda, uma carteira e um sistema de comércio para todas as lojas.
- O jogo é pessoal, por diversão e não comercial. Packs só para uso não comercial são aceitos; redistribuir os arquivos continua proibido. Rever as licenças se isso mudar.

Escolhas provisórias, a confirmar:
- "Moeda(s)", 50 iniciais; nomes "Loja de sementes", "Armazém", "Comerciante de sementes" e "Comerciante do armazém"; as falas.
- A saída sudeste da fazenda vai direto aos campos; vilarejo e campos não se ligam.
- As três culturas crescem o ano todo: só com culturas de primavera, restringi-las deixaria três estações sem renda. A loja já respeita `CropData.seasons`.
- Objetos podem ser colocados no caminho e nos campos, não no vilarejo. Barris por dia: 0 a 1 no caminho (máximo 2) e 1 a 2 nos campos (máximo 4).
- Lojas não fecham, não compram sementes, ferramentas nem móveis. Os campos ficaram planos: não há cachoeiras na arte.

### Preços provisórios
O preço fica no item, igual em todas as lojas, e o de compra é sempre maior que o de venda.

| Item | Compra | Venda | Justificativa |
|---|---|---|---|
| Semente de batata / Batata | 10 | 24 | 5 dias, lucro de 14 por planta (2,8 por dia). Entrada barata: 50 moedas dão 5 sementes. |
| Semente de cebola / Cebola | 14 | 35 | 6 dias, lucro de 21 (3,5 por dia). Espera mais, rende mais. |
| Semente de morango / Morango | 36 | 15 | 7 dias e depois a cada 3. Três colheitas em 14 dias pagam 45 (lucro de 9); depois, 5 por dia. Investimento longo. |
| Madeira | 6 | 2 | Árvore pequena: 3 madeiras por 4 de energia (1,5 moeda por energia), volta em 7 dias. Complementa, não substitui a roça. |
| Pedra | 6 | 2 | Como a madeira; volta em 5 dias. |
| Fibra vegetal | 8 | 3 | Só sai de barris, então vale um pouco mais. |

Regar custa 1 de energia por planta ao dia: uma batata usa 5 e rende 2,8 moedas por energia, quase o dobro da madeira. Estoque diário do armazém: 20 madeiras, 20 pedras, 5 fibras.

## Personagem, saves, clima e interface (2026-12-23)
Decisões do usuário:
- Dois tamanhos de interface, um para o jogo e outro para os menus, que acompanham o controle sem saltos. Substitui o arredondamento para pixels inteiros: fora de 100% os pixels da arte podem ficar desiguais.
- Esc abre o menu. Barras de vida e de fôlego (correr gasta fôlego), além da energia. Substituído em 2026-12-23: há uma só stamina, e correr é livre.
- Aba Cheats com velocidade de 0 a 100 e escolha da estação. Item Mapa no baú inicial.
- Menu principal com três saves; dois modelos de personagem, com roupas à escolha.
- Chuva, neve e aparência própria para cada estação. Sons de fundo de dia, noite, chuva, trovão e neve.
- As casas do vilarejo têm interior e não podem ser atravessadas.
- O chão de grama é sempre o original, sem recoloração nem enfeites por estação; só árvores, arbustos e mato alto mudam de cor.

Escolhas provisórias, a confirmar:
- Nada tira vida ainda e chegar a zero não tem efeito.
- Fôlego: 100, gasta 12 por segundo correndo e volta 18 por segundo após 0,8 s; esgotado, só volta a correr com 25.
- Um período de 3 a 9 horas por dia, no máximo. Chance de chuva / tempestade / neve: primavera 35/10/0%, verão 20/15/0%, outono 40/10/0%, inverno 0/0/50%. O primeiro dia é limpo.
- O clima só muda aparência e som: **a chuva não rega** e a neve não afeta plantas.
- As casas estão vazias, sem moradores, e os móveis delas não podem ser movidos.
- Cheats também mudam hora, vida e clima. A aba só existe em builds de debug.
- Interface do jogo em 80% por padrão; menus em 100%.
- O jogo continua salvando só ao dormir. Uma partida nova é gravada ao ser criada; voltar ao menu avisa que o dia será perdido.

## Só a fazenda, por enquanto (2026-12-23)
Decisões do usuário, que substituem as anteriores:
- No inverno o chão fica branco de neve. Nas outras estações continua o original.
- Barris de loot não podem ser pegos, só quebrados.
- Móveis e decorações de chão da casa também podem ir para fora. Os de parede só cabem em parede.
- A personalização do personagem saiu do jogo; vale o protagonista Tiny Farm.
- Com o Mapa na mochila, M o abre. Só a fazenda (e a casa) está no jogo; os outros mapas ficam para depois.
- Ao dormir, o novo dia aparece grande na tela.
- Esc pausa o jogo inteiro.
- Direção futura: criaturas capturáveis, com uma fruta que dá um item usado para fabricar a cápsula de captura em uma mesa de criação. Itens, receitas e mesa ainda **não definidos nem implementados**.

Escolhas técnicas, reversíveis:
- "Descartar os outros mapas" foi entendido como fechar as passagens e tirá-los do mapa; as cenas ficam no projeto. As lojas ficam no vilarejo, então não há onde comprar nem vender: sementes só saem de barris.
- Uma partida nova só pede o nome.
- O som de fundo continua na pausa, para ajustar o volume ouvindo.

## Mesa de criação e mudança de direção (2026-12-23)
Decisões do usuário:
- Mesa de criação aprovada como proposta: fabricada na mochila com 10 madeiras e 5 pedras, colocada como móvel dentro ou fora de casa, aberta com o botão direito, com receitas de um lado e ingredientes do outro. Ainda não implementada.
- Haverá vários tipos de pokébola. Tipos, frutas e receitas a definir.
- Enquanto não houver vilarejo, tudo fica na fazenda. O mapa principal será refeito, só com a casa e uma loja.
- `night-forest.mp3` substituirá o som da noite em um futuro mapa de floresta.

Pendente, e vem antes do novo mapa: a direção visual (casas japonesas) e o uso de imagens oficiais de Pokémon, que hoje contraria a regra de não copiar assets de jogos comerciais.

## Arte por área (2026-12-23)
Decisões do usuário:
- Fazenda: mantém o desenho atual, o que substitui o pedido anterior de refazer o mapa.
- Interface de seleção, fôlego, vida e "melhorias": SunnySide.
- Móveis: Penzilla. Chão: Exterior Pack (Super Retro World).

Pendente: as casas (tarefa sem descrição), onde fica a loja, o que são as "melhorias" e o uso de imagens oficiais de Pokémon.

Escolhas técnicas, reversíveis:
- Janelas e botões da interface continuam os mesmos. Cama, baú e janelas da casa também, porque o Penzilla não tem os dois primeiros.
- Os itens guardam o id antigo, então os saves continuam valendo; mudaram os nomes Tapete, Quadro pequeno e Quadro largo.
- Os tampos mudaram de altura. O estado dos móveis passou ao formato 4: em saves anteriores, o que estava em cima de um móvel sobe para o tampo novo.

## Bancada, vegetação, construções e fonte (2026-12-23)
Decisões do usuário:
- Bancada do Clover Valley na casa inicial, no sistema de móveis. A interface e a fabricação ficam para uma etapa posterior.
- Vegetação e construções do outro pacote novo, Pocket Creature Tamer, sem mudar o tamanho dos mapas.
- A fonte Super Mario Bros. NES é a padrão da interface.

Escolhas técnicas, reversíveis:
- "Novo pacote", nas construções, foi entendido como o Pocket Creature Tamer. O Clover Valley também tem casas, não usadas.
- Casa do jogador, loja de sementes e casas A e E: telhado verde. Armazém e casas B e D: telhado gasto. Casa C: telhado vermelho. As portas não mudaram de lugar.
- Usar a bancada só avisa que a fabricação ainda não está disponível.
- A fonte só tem maiúsculas. Os textos continuam escritos com maiúsculas e minúsculas no projeto.
- Na fazenda, a árvore rosa e dois arbustos foram afastados até 12 px da casa, que ficou mais larga à direita.

## Casa, bancada e indicador (2026-12-23)
Decisões do usuário:
- A casa do jogador deixa de usar o Pocket Creature Tamer. O indicador de seleção do terreno volta a ser o antigo, sem uma terceira versão.

Escolhas técnicas, reversíveis:
- Casa: a pequena, de madeira e telhado vermelho, do Clover Valley, em tamanho original. A porta continua no mesmo ponto. As casas e lojas da vila não mudaram.
- Bancada: só a base (14x6 px) é sólida, e ela fica em (134, 148), com passagem pelos quatro lados.
- Indicador: a versão anterior aos cantos do SunnySide, com os mesmos cantos e cores da Fase 07 e o X de alvo fora de alcance, que veio depois. A seleção da hotbar não mudou.

## Sprout Lands, fazenda nova e dungeon (2026-12-23)
Decisões do usuário:
- Cenário com o Sprout Lands Sorry Pack, combinado ao que já existe. HUD e menus com o Sprout Lands UI Pack.
- Fazenda com layout novo: a área de plantação fica e entram outras casas, com NPCs que vendem como nas lojas da vila.
- Barris podem dar moedas. Há uma dungeon de testes.

Escolhas técnicas, reversíveis:
- A fazenda cresceu só para leste, de 40x30 para 60x30 tiles. Nada do lado oeste mudou de coordenada, então plantações, cercas e barris dos saves continuam no lugar.
- As duas lojas passaram do vilarejo para a fazenda, com os mesmos interiores e NPCs. No vilarejo, que está fechado, as fachadas delas ficaram sem porta.
- Moedas: 40% dos barris têm de 5 a 20, creditadas direto no saldo. O sorteio é separado do dos itens, então os barris já existentes mantêm os itens que tinham. Valores provisórios.
- O chão e as árvores trocaram de paleta em todos os mapas ao ar livre, e as cores de verão e outono foram suavizadas para combinar.
- Regra do usuário: só existe casa se houver alguém nela. As casas A, B e C, vazias, saíram da fazenda e continuam só no vilarejo fechado.
- Dungeon: potes e pedras quebram, uma alavanca abre a sala final, e o baú dourado traz 10 pedras, 10 madeiras e 5 sementes de morango, só para teste. Slimes e morcegos não atacam.

## HUD, itens recebidos e arbustos (2026-12-23)
Decisões do usuário:
- Relógio no canto de cima, à direita, sem o período escrito. Barras verticais no canto de baixo, à direita: coração para vida, raio para stamina, gota para água, cada uma só quando importa.
- A stamina é gasta só ao trabalhar, nunca ao correr. A antiga energia passa a ser a stamina, e o fôlego de corrida deixa de existir.
- Arbustos são sólidos na base; flores, gramas e plantas rasteiras, não.

Escolhas técnicas, reversíveis:
- A stamina aparece com uma ferramenta na mão, por 3 segundos depois de mudar ou abaixo de 25%. A vida aparece abaixo do máximo.
- A água não tem regra definida, então a barra dela existe, mas não aparece.
- Itens recebidos, moedas inclusive, viram cartões com símbolo, quantidade e nome.
