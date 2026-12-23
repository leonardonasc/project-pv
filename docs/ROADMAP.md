# Roadmap proposto — fundação jogável

Cada fase exige autorização independente e aprovação antes de avançar.

| Fase | Escopo | Critério de aceitação |
|---|---|---|
| 00 | Fundação | Inspecionar projeto existente; documentação e Git organizados; cena 2D mínima provisória abre com F5; verificação de inicialização sem erros. Sem gameplay. |
| 01 | Movimentação — concluída | WASD/setas em quatro direções com prioridade da última tecla pressionada, Shift, colisões, câmera centralizada e zoom ajustável em mapa de teste. Velocidades provisórias aprovadas: caminhada 48 px/s e corrida 72 px/s. |
| 02 | Integração de personagem — concluída | Movimentação, animações, prioridade de entrada e colisões aprovadas; o personagem provisório atual é selecionado por perfil visual. Arte original permanece como trabalho futuro. |
| 03 | Tilesets e sistema de mapas — concluída | Infraestrutura reutilizável de mapas, camadas e atlas 16×16, colisões e Y-sort, câmera por mapa, passagens e transições instantâneas; dois mapas demonstrativos. Validação manual integral aprovada. |
| 04 | Fazenda — concluída e aprovada | Propriedade compacta de 40x30 tiles (640x480 px), com casa, rio, lagoa, trilhas, mata e acessos preparados; editável no Godot sem scripts; F5 inicia na fazenda. |
| 05 | Casa, transições e áudio — concluída; visual e jogabilidade aprovados, com correções de orientação e áudio aplicadas | Interior de ambiente único editável, com cama e baú preparados para interação; transição animada reutilizável entre fazenda e casa; passos por superfície em bus próprio. |
| 06 | Inventário e hotbar — concluída e aprovada | Itens como recursos, mochila de 24 slots, hotbar de 8 slots sobre a mesma mochila, arrastar, dividir e empilhar. |
| 07 | Ferramentas — concluída e aprovada | Enxada, regador, machado, picareta e foice; terra preparada e regada; coletáveis configuráveis; integração de energia desligada. |
| 08 | Primeiro ciclo jogável — implementado, aguardando aprovação | Acordar, trabalhar, plantar, regar, colher, guardar no baú, dormir e reabrir com o progresso salvo. Reúne agricultura, relógio e estações, energia, cama, baú e save. |
| A definir | Caminho rural | Trilha conforme WORLD_DESIGN.md, conecta fazenda e vila. |
| A definir | Vilarejo | Praça, rio, pavimentação e arquitetura aprovadas; sem serviços inventados. |
| A definir | Campos silvestres | Região grande conforme WORLD_DESIGN.md, múltiplos acessos previamente validados. |
| A definir | Integração | Percurso pelos seis mapas (contando andares separadamente), teste de colisões e transições, exportação Windows. |

## Fase 00 — autorização inicial sugerida
Apenas organização e cena vazia de teste. Não criar gameplay, arte definitiva ou funcionalidades futuras. Se Godot não estiver acessível via terminal, informar e pedir teste manual F5; não alegar execução. Não instalar ferramentas ou realizar operações remotas sem aprovação. Relatar git status e arquivos alterados.

## Estratégia de assets
Priorizar desenvolvimento funcional com assets gratuitos já organizados pelo usuário e preservar a estrutura de `assets/`. Personalização do protagonista e produção de arte própria adiadas. Integração condicionada à confirmação das licenças. A disponibilidade de recursos não autoriza mecânicas. Pacote Kenney descartado por preferência visual.

## Encerramento da Fase 03
A implementação e a validação manual foram aprovadas. Os dois mapas permanecem cenários demonstrativos da infraestrutura, sem substituir os cenários definitivos. Os testes automatizados mantidos somam 57 verificações de movimentação e 51 de mapas. A próxima fase exige autorização independente.

## Prioridade atual (2026-12-23)
Desenvolver um ciclo de vida rural jogável na fazenda. Sistemas de criaturas e combate não devem ser iniciados. As fases 06 e 07 passaram a ser inventário e ferramentas; os mapas antes numerados de 06 a 09 aguardam nova ordem. A Fase 08 reuniu, a pedido do usuário, o que estava planejado como agricultura, calendário, sono, armazenamento e salvamento. Renovação de recursos naturais e árvores frutíferas ficaram para fases próprias.

## Direção futura registrada, sem fase definida
Ideias do usuário; nenhuma está implementada nem autorizada.
- Quatro estações, com regras próprias de cultivo, disponibilidade de recursos e mudanças ambientais.
- Expansão progressiva da casa.
- Árvores frutíferas que fornecem materiais para fabricar cápsulas de captura.
- Vegetação alta para encontros com criaturas selvagens.
- Combate por turnos com sistema de criaturas original.
