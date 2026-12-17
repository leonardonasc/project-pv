# Mundo e cenários

Mapas independentes conectados, transições instantâneas. Dimensões em tiles e posições precisas ainda pendentes. O tamanho relativo é aprovado, não a medida numérica.

## Fazenda
Clareira isolada na floresta, pertencente ao vilarejo; terreno compacto, plano, limites fixos, rios e lagoas, árvores e vegetação. Sem colinas, desníveis ou cachoeiras na fazenda (decisão substituída). Casa japonesa rural de dois andares, pequena/discreta, na parte superior, deteriorada; terreno descuidado. Herança familiar. Personalização interna e externa. Saídas para vilarejo e natureza na lateral direita.

## Casa
Térreo: sala, cozinha e hall. Segundo andar: quarto e corredor. Computador no quarto. Cômodos separados por paredes; visibilidade/oclusão inspirada em Among Us. Intensidade das sombras e algoritmo não definidos. Ampliação futura dos cômodos permitida. Tamanho interno pendente. Transição instantânea entre andares.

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

### Fase 04 farm implementation
The playable farm is 40x30 tiles at 16 px per cell (640x480 px), about 30 percent less area than the first version. The Tiny Farm RPG front house sits near the upper center; the player starts at its accessible front approach. A winding Bloomseed water channel runs down the left and feeds a small organic pond in the lower right. The path uses dirt cells rather than stone sprites and branches from the yard to both east gates. Maple trees enclose the property while leaving a continuous central and lower-left plot area open. The house, village and wilderness Area2D markers are prepared without destination scenes. The complete current composition is saved in `scenes/levels/farm_reference.tscn`; the editable farm now stores its TileMapLayer cells, reusable props, collisions, camera footprint and entry markers directly in `scenes/levels/farm.tscn`. This remains provisional art. The editable scene must be visually reviewed in the Godot 2D editor after manual changes.
