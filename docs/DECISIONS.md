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
