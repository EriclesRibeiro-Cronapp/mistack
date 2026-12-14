# Spec — `mistack-implement`

Status: aprovada e implementada; política atualizada para stash + switch same-path em 2026-12-11; descrição e frontmatter `name` sincronizados em 2026-12-14.

## Identidade

- ID: `mistack-implement`
- Frontmatter `name`: `mistack-implement`
- Nome de exibição: `Implement`
- Idioma: instruções em inglês; saídas em PT-BR.
- Gatilho: executar plano aprovado; não investiga, planeja, explica ou ensina.
- Descrição (frontmatter):

> Execute an explicitly approved implementation plan from .mistack/plans/. Verify the plan, Packet, target branch, and workspace; preserve local changes with an explicitly authorized stash when needed; implement only approved scope; run authorized local checks; and write an execution report. Never expand scope, stage, commit, push, deploy, or modify external systems without separate explicit authorization. Not for investigating, planning, explaining, or teaching.

## Propósito

Executar apenas um plano persistido com `status: approved`, respeitando seu escopo, branch-alvo, testes e rollback. Registrar a execução separadamente. A skill não cria commits, faz push ou executa deploy por padrão.

## Entradas

- `plan` obrigatório: caminho do plano aprovado.
- `scope` opcional: etapas do plano a executar; nunca amplia o escopo.
- `mode`: herda o modo do plano; não há modo independente.

## Pré-condições

1. Plano existe, tem frontmatter e `status: approved`.
2. Packet citado está atual em relação à ref `target_branch`; `snapshot`, branch ausente ou ref indisponível exigem confirmação/refresh manual.
3. Confirmar branch atual e `git status` antes de editar; registrar mudanças preexistentes.
4. Nunca alterar o checkout antes de confirmação por execução. Se estiver sujo ou em outro branch, explicar branch/commit e quantidade de mudanças tracked/untracked; pedir autorização para stash + switch ao branch-alvo no mesmo diretório.
5. Se o workspace for submódulo, executar operações Git na raiz do submódulo, não no repositório pai; registrar o estado do pai separadamente.
6. Stash tracked, staged e untracked; não incluir ignorados. Guardar o identificador exato, verificar checkout limpo antes de trocar e não fazer `pop`/drop automaticamente.
7. Se stash/switch falhar ou arquivos ignorados impedirem a troca, parar e preservar o estado; sem `clean`, `reset` ou fallback silencioso para worktree.

## Política de efeitos

- Executar somente alterações previstas no plano aprovado.
- Sem staging/commit/push por padrão; cada um exige autorização explícita separada.
- Stash/switch exige confirmação por execução. Stash tracked, staged e untracked com mensagem derivada do plano; não incluir ignorados. Guardar o identificador exato do stash e nunca fazer `pop`/drop automaticamente.
- Deploy, rede/serviços externos, banco real, comandos destrutivos, custo financeiro e alteração de dados exigem autorização explícita.
- Testes locais listados no plano podem rodar sem nova pergunta se não forem destrutivos nem dependerem de sistemas reais.
- Não alterar arquivos fora do plano. Expansão exige pausa e autorização/atualização do plano.
- Em falha, preservar alterações parciais. Não reverter nem apagar automaticamente; rollback exige autorização explícita.
- Ao terminar, deixar o checkout no branch-alvo, implementação visível e sem commit; o stash original permanece guardado para restauração posterior depois de preservar a implementação.

## Execução

1. Revalidar plano, Packet e preflight imediatamente antes de editar.
2. Executar uma etapa reversível por vez, na sequência aprovada; revisar o diff em cada checkpoint.
3. Executar testes/builds locais previstos e registrar comandos/resultados exatos.
4. Se houver falha, conflito, premissa falsa, teste vermelho ou necessidade de expandir escopo: parar, fazer diagnóstico direcionado, registrar o diff parcial e pedir decisão. Não improvisar correção.
5. Teste falho só pode ser aceito se estiver marcado como opcional no plano aprovado; registrar falha e risco residual. Teste obrigatório falho impede `completed`.
6. Ao concluir, rodar verificações finais, revisar diff e gerar `.mistack/implementations/<slug>.md`. Não alterar o plano aprovado.

## Orçamento

Herdar do plano: `quick` até 2 arquivos/0 buscas/~100 linhas de relatório; `standard` 3/2/~200; `deep` 5/3/~300. Leitura de implementação/testes previstos não é reinvestigação; exploração fora do plano conta no limite e pode exigir pausa.

## Status de execução

- `completed`: etapas e verificações obrigatórias concluídas.
- `partial`: parte das etapas foi concluída e houve pausa/falha posterior.
- `blocked`: preflight impediu início seguro; nenhuma edição.
- `failed`: execução não atingiu resultado válido; registrar se houve alterações.
- `cancelled`: usuário cancelou.

Em falha parcial, preservar o diff. Nunca usar `completed` se houver teste obrigatório falhando ou passo aprovado não executado.

## Quality gate

Só marcar `completed` quando:

1. Plano/Packet válidos e branch-alvo respeitado.
2. Todas as etapas aprovadas executadas sem expansão de escopo.
3. Diff contém apenas mudanças do plano e preserva alterações preexistentes.
4. Testes obrigatórios passaram e comandos/resultados foram registrados.
5. Nenhuma ação externa/destrutiva sem autorização.
6. Nenhum commit/push sem autorização separada.
7. Tags/confiança do Packet preservadas; comentário não promovido a fato.
8. Relatório registrado e plano aprovado imutável.
9. Estado final do workspace, branch-alvo, stash preservado e pendências explícitos.

## Relatório

Gravar `.mistack/implementations/<slug>.md`, sem alterar o plano, com frontmatter:

- `subject`, `plan`, `packet`, `target_branch`, `base_commit`, `original_branch`, `original_commit`, `stash_ref` (se criado), `date`, `mode`, `change_risk`, `finding_severity`, `status` (`completed|partial|blocked|failed|cancelled`), `commit_created` (normalmente `false`).

Seções do relatório:

1. Resumo e status.
2. Preflight: plano/Packet, branch original/alvo, checkout, autorização e stash.
3. Etapas do plano e resultados.
4. Arquivos/diff alterados.
5. Testes, comandos e resultados.
6. Desvios e decisões pedidas.
7. Riscos e pendências.
8. Estado Git (branch original/alvo, stash preservado, commit/push feitos ou não).
9. Próximo passo e handoff.

## Casos de teste

Devem ativar:

1. "Implemente o plano aprovado em `.mistack/plans/auth.md`."
2. "Execute o plano aprovado do batik-bridge; sem commit ou push."
3. "Aplique as etapas 1-3 do plano approved e rode os testes locais listados."
4. "Implemente o plano aprovado neste branch; pare se algum teste falhar."
5. "Continue a execução do plano approved a partir do último checkpoint."

Não devem ativar:

1. "Crie um plano para corrigir o login." (`mistack-plan`)
2. "Investigue por que o login falha." (`mistack-investigate`)
3. "Como funciona o fluxo de login?" (`mistack-how`)
4. "Por que o login usa esse token?" (`mistack-why`)
5. "Me explique o fluxo de login." (`mistack-teach-me`)

Sem plano aprovado: "Implemente essa correção." → não editar; orientar a criar/aprovar o plano.

## Comando interrompido

Se o harness interromper um comando e o resultado for incerto, marcar `partial`, registrar comando/saída disponível, verificar se o processo terminou e avaliar o efeito antes de retomar. Não relançar cegamente.
