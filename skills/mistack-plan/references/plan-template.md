---
subject: <subject>
packet: .mistack/investigations/<slug>.md
target_branch: <branch name or null>
date: <YYYY-MM-DD>
commit: <hash or snapshot>
mode: <quick|standard|deep>
status: <draft|ready|approved|superseded>
change_risk: <low|medium|high>
finding_severity: <critical|high|medium|low|unknown|not-applicable>
---

# Plan: <subject>

> Packet: `<packet>`. Status: `<status>`. Approval is explicit; no implementation.
> **Legenda:** `[F]` fato verificado com âncora; `[I]` inferência com base explícita; `[H]` hipótese ainda não validada; `[?]` desconhecido/não verificado. `finding_severity` é a severidade do achado; `change_risk` é o risco de implementar o plano.

## 1. Objetivo e critério de sucesso

...

## 2. Contexto ancorado no Packet

Fatos e restrições que mudam a decisão. Citar a seção/âncora do Packet; não duplicar o Packet.

...

## 3. Mudanças propostas

| Mudança | Seção/âncora do Packet | Risco da mudança | Teste |
|---|---|---|---|
| ... | ... | ... | ... |

## 4. Estratégia de dependência/versão

...

## 5. Riscos e mitigação

| Risco | Impacto | Mitigação |
|---|---|---|
| ... | ... | ... |

## 6. Testes e verificação

| Mudança | Estratégia | Abordagem | Teste | Evidência/justificativa |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |

Valores: Estratégia `create`/`extend`/`existing-only`/`no-automated-test`; Abordagem `test-first`/`after-fix`/`n/a` (aplica-se a `create`/`extend`); Teste `required`/`optional`/`n/a`.

Em `no-automated-test`, use `n/a` em abordagem e teste, justifique e registre a evidência alternativa de aceite (comando, passos manuais ou inspeção de artefato). Em `existing-only`, use `n/a` na abordagem.

## 7. Evidência de aceite e gate independente

...

## 8. Rollback

...

## 9. Sequência de execução

...

## 10. Decisões, pré-condições e não-objetivos

...

## Aprovação

- Status: `<ready|approved>`
- Aprovado por: ...
- Data: ...
