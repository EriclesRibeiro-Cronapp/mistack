---
subject: <subject>
plan: .mistack/plans/<slug>.md
packet: .mistack/investigations/<slug>.md
target_branch: <branch>
base_commit: <hash or snapshot>
original_branch: <branch>
original_commit: <hash>
stash_ref: <stash object or none>
date: <YYYY-MM-DD>
mode: <quick|standard|deep>
change_risk: <low|medium|high>
finding_severity: <critical|high|medium|low|unknown|not-applicable>
status: <completed|partial|blocked|failed|cancelled>
commit_created: false
---

# Implementation report: <subject>

> Plano aprovado: `<plan>`. O plano original permanece imutável. Nenhum commit/push salvo autorização separada.
> Legenda: `[F]` fato verificado com âncora; `[I]` inferência com base explícita; `[H]` hipótese não validada; `[?]` desconhecido.

## 1. Resumo e status

**Status:** `<completed|partial|blocked|failed|cancelled>`
**Resultado:** ...

## 2. Preflight

- Plano `approved`: ...
- Packet/freshness: ...
- Branch-alvo e commit-base: ...
- Estado inicial do workspace e alterações preexistentes: ...
- Autorização stash/switch: ...
- Stash exato e mudanças guardadas: ...

## 3. Etapas do plano

| Etapa | Resultado | Evidência/âncora | Observação |
|---|---|---|---|
| ... | ... | ... | ... |

## 4. Arquivos e diff

- ...

## 5. Testes e comandos

**Estratégia executada:** `<create|extend|existing-only|no-automated-test>`; abordagem `<test-first|after-fix|n/a>` (por mudança; referencie a seção 6 do plano se necessário)
**Testes criados/estendidos:** ...
**Justificativa/evidência alternativa (se `no-automated-test`):** ...

| Comando | Resultado | Obrigatório/opcional | Observação |
|---|---|---|---|
| ... | ... | ... | ... |

## 6. Desvios e decisões

- ...

## 7. Riscos e pendências

- ...

## 8. Estado Git e stash

- Branch original → branch-alvo: ...
- Stash original preservado: ...
- Commit inicial/final: ...
- Staging/commit/push: ... (default: none)
- Alterações preexistentes preservadas: ...

## 9. Próximo passo e handoff

- ...
