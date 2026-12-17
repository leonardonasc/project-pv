# Roadmap proposto — fundação jogável

Cada fase exige autorização independente e aprovação antes de avançar.

| Fase | Escopo | Critério de aceitação |
|---|---|---|
| 00 | Fundação | Inspecionar projeto existente; documentação e Git organizados; cena 2D mínima provisória abre com F5; verificação de inicialização sem erros. Sem gameplay. |
| 01 | Movimentação | WASD/setas, Shift, diagonais normalizadas, colisões, câmera centralizada e zoom ajustável em mapa de teste. |
| 02 | Personagem | Personalização inicial de pele, cabelo, olhos e roupa; animações fluidas em quatro direções, sprites ~32×32. |
| 03 | Base dos cenários | Tiles 16×16, camadas, colisões, ordenação visual e transições instantâneas demonstradas. |
| 04 | Fazenda | Clareira compacta e plana, água, casa japonesa e acessos conforme direção aprovada; revisão visual. |
| 05 | Casa | Dois andares, cômodos aprovados, oclusão por paredes, transição instantânea; computador não funcional. |
| 06 | Caminho rural | Trilha conforme WORLD_DESIGN.md, conecta fazenda e vila. |
| 07 | Vilarejo | Praça, rio, pavimentação e arquitetura aprovadas; sem serviços inventados. |
| 08 | Campos silvestres | Região grande conforme WORLD_DESIGN.md, múltiplos acessos previamente validados. |
| 09 | Integração | Percurso pelos seis mapas (contando andares separadamente), teste de colisões e transições, exportação Windows. |

## Fase 00 — autorização inicial sugerida
Apenas organização e cena vazia de teste. Não criar gameplay, arte definitiva ou funcionalidades futuras. Se Godot não estiver acessível via terminal, informar e pedir teste manual F5; não alegar execução. Não instalar ferramentas ou realizar operações remotas sem aprovação. Relatar git status e arquivos alterados.
