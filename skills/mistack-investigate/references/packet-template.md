---
subject: <subject>
target_branch: <branch name or null>
date: <YYYY-MM-DD>
commit: <hash or snapshot>
mode: <quick|standard|deep>
status: <draft|ready|stale>
readiness: <ready|ready-with-decisions|not-ready>
finding_severity: <critical|high|medium|low|unknown|not-applicable>
scope: <paths or areas>
---

# Investigation: <subject>

> `status` indica completude do artefato; `readiness` indica se a `plan` pode começar.
> Comentários são hipóteses, não documentação; nunca use um comentário como `[F]` sozinho.

**Legenda de evidências:** `[F]` fato verificado com âncora; `[I]` inferência com base explícita; `[H]` hipótese ainda não validada; `[?]` desconhecido/não verificado.
`finding_severity` registra a severidade do problema/achado; não é o risco de implementar a correção.

## Resumo executivo

**Problema:** ...
**Achado principal:** ...
**Risco dominante:** ...
**Decisões pendentes:** ...
**Prontidão:** <ready|ready-with-decisions|not-ready>

## 1. Problema e critério de sucesso

...

## 2. Escopo e limites

...

## 3. Fluxo atual (how)

...

## 4. Intenção e restrições (why)

...

## 5. Pontos de contato e dependências

...

## 6. Riscos, premissas, conflitos e desconhecidos

**Riscos**
- [F/I/H/?] ...

**Conflitos**
- [F] `fonte A` vs. [I] `fonte B` — impacto na decisão.

**Desconhecidos**
- [?] ...

## 7. Evidências

- `path:line` — ...
- `<commit>` — ...
- `<comando>` — ...
- Comentários aparecem apenas como `[H]`/`[I]`, com a âncora de corroboração quando promovidos.

**Repro** (somente para subject bug/symptom em `standard`/`deep`; remova se não se aplica)
- Veredito: `<reproduced|not-reproduced|environment-blocked>`
- Comando: `<comando>` — exit code `<n>`; tentativas `<n>/<n>` (se intermitente)
- Saída mínima: `<trecho>`
- Ambiente: `<git archive|worktree|snapshot>` em `<commit>`
- Motivo (se bloqueado): `<toolchain ausente|acesso externo necessário|timeout|orçamento esgotado|...>`

## 8. Implicações para a mudança (não é o plano)

- ...

## 9. Decisões pendentes

- [ ] ... — recomendação; impacto se não resolvida.

## 10. Não-objetivos (opcional, deep)

...

## 11. Sinais de verificação (opcional, deep)

...
