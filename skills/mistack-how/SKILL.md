---
name: mistack-how
description: 'Trace how a code path, feature, or flow works: entry points, call sequence, data and state changes, branches, side effects, and gaps with file:line evidence. Use for "how does X work?" or "trace this flow". Not for rationale (mistack-why), teaching (mistack-teach-me), or planning (mistack-investigate).'
---

# How

Trace the current behavior of a code path, feature, or flow. Produce a precise, evidence-backed map for an agent or a human who needs to understand what happens. Do not explain intent, judge quality, or propose changes.

## Inputs

- `subject`: a flow, feature, file, function, line, or symptom.
- `scope` (optional): directories, services, or a commit range.
- `mode` (optional): `quick`, `standard` (default), or `deep`.

If the subject is vague, infer from the conversation and state the assumption. Ask only when two or more plausible targets would change the result.

## Procedure

1. Normalize the subject into entry points: routes, handlers, commands, event consumers, public functions. List them, record preconditions/triggers, and choose the primary one.
2. Fix the scope: repo root, relevant packages, commit. Record boundaries: framework, libraries, generated code, external services.
3. Plan targeted searches: symbols, routes, config, tests. Use search and surgical reads; do not read whole files or directories.
4. Trace the main path in order. For each step record the action, `path:line`, input -> output, and state change.
5. Map branches and error paths: conditionals, retries, fallbacks, early returns, exceptions.
6. Map side effects: database, network, events, filesystem, cache, logs.
7. Read relevant tests as behavioral evidence. Do not run the suite by default; run only in `deep` or when asked.
8. Record unresolved points as `[?]` with a hypothesis and a targeted next check. Ask the user only if the gap blocks the conclusion.
9. Respect the budget. If the ceiling is reached, stop and list what was left out.
10. Emit the output using the template below.

## Tool output discipline

- Cap each tool output at ~200 lines or ~8k characters.
- Prefer `grep`, `sed -n`, `--stat`, and targeted ranges over full files, diffs, or directory dumps.
- If a conclusion depends on omitted content, read only the needed range and record why in the gaps section.

## Output template

Write the output in Brazilian Portuguese. Keep code identifiers and anchors as they are. Tag each step or claim with one of `[F]`, `[I]`, `[H]`, or `[?]`; the placeholders below indicate the choice.
Put this legend immediately before the report body: `[F]` fato verificado com âncora; `[I]` inferência com base explícita; `[H]` hipótese ainda não validada; `[?]` desconhecido/não verificado.

```markdown
### How: <assunto>

**Escopo:** ...
**Pontos de entrada:** ...
**Pré-condições:** ...

**Fluxo principal**
1. [F/I/H] `path:line` — ação; entrada → saída; mudança de estado.
2. ...

**Ramificações e erros**
- [F/I/H] `path:line` — condição; comportamento.

**Efeitos colaterais**
- [F/I/H] `path:line` — efeito.

**Fronteiras e dependências**
- [F/I/H] `path:line` — fronteira; por que não foi rastreada.

**Lacunas**
- [?] O que falta; hipótese; próximo passo de verificação.
```

Add a compact call tree before the main flow only when branching is non-trivial. Do not use Mermaid as the primary format; an optional diagram is allowed in `deep`.

## Budget

| Mode | Files | Searches | Output |
|---|---:|---:|---:|
| `quick` | 8 | 6 | ~70 lines |
| `standard` | 20 | 15 | ~180 lines |
| `deep` | 40 | 30 | ~300 lines |

## Stop

Stop when the main path is closed, branches and errors are enumerated, side effects are identified, and gaps are explicit. If the budget is reached first, stop and report the gaps.

## Failure modes

- Dynamic dispatch, reflection, or DI: list candidate implementations, mark the ambiguity, and suggest a runtime check in `deep`.
- Generated or minified code: treat it as a boundary; find the source if available, otherwise mark `[?]`.
- No tests or history: use code and config; lower confidence and record the gap.
- Multiple entry points: list all, choose the primary from the request, and ask only if the choice changes the result.
- Contradictory evidence: record both anchors in the gaps section.
- Comments are not documentation or behavioral proof: do not use them as `[F]`; record them as leads for `mistack-why`.
- No git: use paths and dates as anchors; do not invent a commit.

## Boundaries

- Do not explain why the design exists; that belongs to `mistack-why`.
- Do not simplify for teaching; that belongs to `mistack-teach-me`.
- Do not propose fixes or a plan; that belongs to `mistack-investigate` and `plan`.
