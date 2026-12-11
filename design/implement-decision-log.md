# Decision Log — Skill `mistack-implement`

## Contexto

- Próxima etapa do fluxo: `mistack-investigate` → `mistack-plan` → `mistack-implement`.
- Objetivo: executar apenas um plano aprovado, com risco controlado e validação incremental.
- Regra já estabelecida pelo usuário: não fazer commits durante as simulações; a skill não deve inferir autorização para commit.
- Processo: entrevista, uma pergunta por vez; spec antes do `SKILL.md`.

## Decisões

| # | Data | Decisão | Motivo | Status |
|---|---|---|---|---|
| 1 | 2026-12-11 | Exigir plano persistido com `status: approved` | Mantém o handoff auditável e impede implementação sem aprovação explícita | Aceita |
| 2 | 2026-12-11 | Política inicial de worktree, sem troca de branch | Preservava alterações locais; posteriormente substituída pela escolha stash/switch same-path | Superada por #20 |
| 3 | 2026-12-11 | Sem commit/push por padrão; pedir autorização separada | Execução local não implica autorização para efeito Git remoto/local | Aceita |
| 4 | 2026-12-11 | Execução por etapas com checkpoints de risco | Evita interrupções por arquivo e para antes de ação de alto risco/desvio | Aceita |
| 5 | 2026-12-11 | Rodar testes locais do plano; pedir autorização para ações externas/destrutivas | Mantém validação útil sem afetar sistemas/dados fora do workspace | Aceita |
| 6 | 2026-12-11 | Falha/desvio: parar, diagnóstico mínimo e pedir decisão | Evita expansão silenciosa de escopo e correções improvisadas | Aceita |
| 7 | 2026-12-11 | Alterar somente o escopo do plano | Expansão exige aprovação explícita ou revisão do plano | Aceita |
| 8 | 2026-12-11 | Relatório em `.mistack/implementations/<slug>.md`; plano imutável | Preserva contrato aprovado e mantém histórico da execução separado | Aceita |
| 9 | 2026-12-11 | Status de execução: `completed`, `partial`, `blocked`, `failed`, `cancelled` | Representa resultado e interrupções sem ambiguidade | Aceita |
| 10 | 2026-12-11 | Herdar modo e orçamento do plano | Evita terceiro esquema de profundidade e mantém custo previsível | Aceita |
| 11 | 2026-12-11 | Em falha parcial, preservar alterações e parar | Rollback exige autorização; evita apagar trabalho automaticamente | Aceita |
| 12 | 2026-12-11 | Preflight obrigatório antes de editar | Verifica plano approved, Packet atual, branch e estado do workspace | Aceita |
| 13 | 2026-12-11 | Worktree pelo harness, só após autorização separada | Isola a execução; posteriormente deixa de ser a estratégia padrão | Superada por #20 |
| 14 | 2026-12-11 | Falha de teste só pode ser aceita se o plano o classificar como opcional | Testes obrigatórios falhando impedem `completed`; exceções ficam aprovadas e registradas | Aceita |
| 15 | 2026-12-11 | Comando interrompido: marcar `partial`, verificar processo/efeito e pausar | Evita reexecução cega e estados de execução presumidos | Aceita |
| 16 | 2026-12-11 | Spec aprovada e `SKILL.md`/template gerados | Contrato de execução documentado antes de implementação | Aceita |
| 17 | 2026-12-11 | Trigger desk-check 11/11 | 5 positivos, 5 negativos e caso sem plano aprovado classificados conforme as fronteiras | Aceita |
| 18 | 2026-12-11 | Preflight dry-run sem plano aprovado bloqueou a execução | Plano de teste ausente; nenhuma edição foi feita e alteração preexistente foi preservada | Aceita |
| 19 | 2026-12-11 | Fallback inicial para worktree detached | Evitava tocar o checkout; substituído por preferência por stash/switch no mesmo diretório | Superada por #20 |
| 20 | 2026-12-11 | Stash + switch para o branch-alvo é a estratégia padrão | Mantém o caminho canônico para scripts do workspace; exige confirmação explícita por execução | Aceita |
| 21 | 2026-12-11 | Stash de tracked/staged/untracked, não ignorados; preservar ref sem pop/drop | Permite recuperação sem apagar segredos/configs ignorados nem restaurar automaticamente | Aceita |
| 22 | 2026-12-11 | Após executar, permanecer no branch-alvo; stash original fica guardado | Evita misturar implementação não commitada com alterações antigas | Aceita |
| 23 | 2026-12-11 | Git operations devem ocorrer na raiz do submódulo | Evita stash/switch acidental no repositório pai `edu-lyc-dev` | Aceita |

## Validação

- `skills/mistack-implement/SKILL.md` anunciado pelo OpenCode.
- Trigger desk-check: 11/11.
- Preflight real: `.mistack/plans/batik-bridge-10.0.x.md` ausente; status esperado `blocked`; nenhuma edição realizada.
- Branch observada `bugfix/120402-cancelar-servico-mensagem-i18n`; Packet target ref `hotfix/10.0.x` estava em commit `31ddc5c...`; diferença de branch não provocou switch.
- A alteração preexistente em `application.properties` permaneceu intacta.
- Nenhuma implementação, commit, staging ou push executado.

## Pendências

- Dry-run com plano aprovado em um worktree de teste, após autorização separada de criação do worktree.
- Verificar os status `blocked`, `partial` e pausa por teste falho sem alterar código real.
