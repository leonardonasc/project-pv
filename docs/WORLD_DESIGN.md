# Mundo e cenários

Mapas independentes conectados, transições instantâneas. Dimensões em tiles e posições precisas ainda pendentes. O tamanho relativo é aprovado, não a medida numérica.

## Fazenda
Clareira isolada na floresta, pertencente ao vilarejo; terreno compacto, plano, limites fixos, rios e lagoas, árvores e vegetação. Sem colinas, desníveis ou cachoeiras na fazenda (decisão substituída). Casa japonesa rural de dois andares, pequena/discreta, na parte superior, deteriorada; terreno descuidado. Herança familiar. Personalização interna e externa. Saídas para vilarejo e natureza na lateral direita.

## Casa
**Fase 05 (atual):** ambiente único de 10x6 tiles, com cama, baú, lareira, mesa, cômodas e tapete. A porta fica ao sul e a expansão está prevista para leste.

**Visão futura, para expansões:** Térreo: sala, cozinha e hall. Segundo andar: quarto e corredor. Computador no quarto. Cômodos separados por paredes; visibilidade/oclusão inspirada em Among Us. Intensidade das sombras e algoritmo não definidos. Ampliação futura dos cômodos permitida. Tamanho interno pendente. Transição instantânea entre andares.

## Caminho rural
Trilha na floresta, extensão média com espaço para exploração, curvas naturais. Floresta se abre gradualmente perto do vilarejo.

## Vilarejo
Cozy fantasioso, praça central, tamanho médio, mistura de terra e asfalto, rio atravessando o mapa, vegetação moderada e organizada, desníveis suaves; construções próximas e afastadas. Estabelecimentos, NPCs, serviços e quantidade de casas não definidos.

## Campos silvestres
Primeira área de exploração, grande, vários caminhos interligados, alternância entre floresta e clareiras, colinas e cachoeiras, rios e lagoas, múltiplos acessos. Localizações exatas pendentes.

## Conexões
Casa (térreo e segundo andar) ↔ fazenda ↔ caminho rural ↔ vilarejo. A fazenda também tem saída para natureza; ligação direta aos campos é proposta coerente, a validar no layout. Conexão adicional vilarejo–campos não aprovada.

## Outros cenários futuros
Floresta, lago, minas, ruínas e vulcão. Não produzir nesta fase. Outros biomas anteriormente sugeridos não são requisitos aprovados.

## Phase 03 technical demonstration only
The current maps are small infrastructure demonstrations: Map 01 is a clearing with a winding stone trail; Map 02 is a denser grove with a short return trail. They validate independent map scenes, passage triggers, Y-sort, collision and camera limits. These are not the final farm, house, village, rural road or wilderness layouts and do not settle their creative design.

### Fase 04 — fazenda implementada
**Desde 2026-12-23: 60x30 tiles (960x480 px).** O lado oeste é o descrito abaixo. A leste, duas ruas ligadas por uma travessa: ao norte a loja de sementes, o armazém e a entrada da mina; ao sul, um campo com piquenique e colmeias. As saídas para o vilarejo e os campos ficam no fim das ruas, fechadas.

Composição original: 40x30 tiles (640x480 px), plana, cercada por mata. O rio entra pelo norte, desce pelo lado oeste, abre em uma lagoa e sai pelo sul. A casa fica no alto, ao centro, com uma árvore rosa ao lado. Do terreiro saem três caminhos: a oeste, até a beira do rio; a leste, até a saída do vilarejo; a sudeste, até a saída para a natureza. A herança abandonada aparece na cerca quebrada, nos canteiros velhos, nos tocos e na vegetação solta.

Áreas livres: antiga roça cercada ao centro-sul (plantio), gramado a nordeste (construções) e clareira tomada por mato a leste (expansão). Arte provisória; composição pendente de aprovação visual.

### Regiões implementadas (2026-12-23), composição provisória
| Mapa | Tiles | Conteúdo |
|---|---|---|
| `rural_path` | 58x34 | Trilha em curva da fazenda (oeste) ao vilarejo (leste), ramal para os campos (sul), lagoa, clareira reservada. |
| `village` | 60x42 | Praça de pedra, rio com ponte, cinco casas com interior, duas fachadas de loja sem porta, três áreas reservadas. |
| `dungeon_test` | 44x36 | Mina de testes, com entrada pela fazenda: hall de pedra, depósito, estação com trilhos, três cavernas e uma sala final atrás de um portão, aberto por uma alavanca. |
| `wild_fields` | 68x48 | Trilhas interligadas, dois lagos, rio, seis zonas de mato alto, dois pomares e uma expansão reservados. |

Pendentes por falta de arte: colinas e cachoeiras dos campos, desníveis e asfalto do vilarejo.
