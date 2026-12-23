# Instruções para o Codex — pokevalley

Leia README.md e todos os arquivos em docs/ antes de alterar o projeto. O nome pokevalley é provisório. O usuário é a autoridade sobre game design.

- Implemente apenas a fase expressamente autorizada. Não transforme propostas ou pendências em requisitos.
- Não invente criaturas, nomes, itens, mecânicas, NPCs, estabelecimentos ou história. Não implemente funcionalidades futuras antecipadamente.
- Use Godot 4 e GDScript. Preserve o projeto Godot existente e suas configurações, salvo alteração justificada dentro da fase.
- Utilize assets provisórios identificados quando autorizados; não copie assets de jogos comerciais. Registre origem e licença de assets externos.
- Prefira cenas reutilizáveis, código simples e tipado quando adequado. Evite dependências e abstrações desnecessárias.
- Antes de editar, inspecione a árvore de arquivos, git status e versão da engine. Não sobrescreva alterações do usuário.
- Ao concluir, execute verificações disponíveis, informe comandos, resultados, arquivos alterados, limitações e testes manuais pendentes. Não declare aprovação visual sem teste do usuário.
- Não faça commit, push, merge, criação de PR ou instalação de ferramentas sem autorização explícita.
- Se houver decisão criativa pendente, mantenha-a pendente. Decisões técnicas reversíveis necessárias à fase podem ser propostas, explicadas e registradas; não mude decisões aprovadas.

## Entrada de novos assets — obrigatório no início de cada tarefa
A pasta `assets/pre-assets/` é a caixa de entrada do usuário. Antes de começar qualquer tarefa de desenvolvimento:

1. Liste o conteúdo. Se só houver o `.gdignore`, siga com a tarefa.
2. Leia licença, créditos e README de cada pacote. Sem origem ou termos claros, deixe o pacote onde está e avise o usuário.
3. Identifique finalidade, formato, estilo e usos possíveis.
4. Procure duplicatas em `assets/` por conteúdo, não só por nome. Entre formatos iguais, importe um e guarde o outro em `assets/audio/unused_formats/` (com `.gdignore`) ou equivalente.
5. Mova para a categoria certa de `assets/`, em snake_case minúsculo e com uma subpasta por autor ou pacote. Confira que nenhum arquivo se perdeu.
6. Copie licença e créditos completos para `assets/licenses/<pacote>/` e resuma em `assets/licenses/readme.md` e `docs/ASSETS.md`.
7. Não sobrescreva um recurso existente sem antes procurar quem o usa em `.tscn`, `.tres` e `.gd`. Não descarte nada sem justificar ao usuário.
8. Não baixe nem use assets externos sem autorização. A chegada de um asset não autoriza a mecânica correspondente.

Mantenha a pasta e o `.gdignore`, que impede o Godot de importar arquivos ainda não triados. `/assets/` fica fora do Git porque as licenças proíbem redistribuir os arquivos.

## Prototype asset handling
For authorized prototypes, prefer the user's locally available third-party packs with confirmed origin and terms. Keep originals unmodified and excluded from redistribution/version control when terms prohibit it. Record origin, license, dimensions, mappings, and mandatory credits in docs/ASSETS.md. Keep all art replaceable through visual profile resources. Tiny Farm RPG by Maeve is the current temporary protagonist, house and furniture source. Bloomseed supplies the approved farm ground, water and vegetation; do not use its character as the protagonist. MetroCity is reserved for possible future testing and is not integrated. Original commissioned art remains future work, not a current requirement.