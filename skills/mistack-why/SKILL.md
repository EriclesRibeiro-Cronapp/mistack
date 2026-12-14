---
name: mistack-why
description: 'Explain why code, architecture, or a design decision exists: context, constraints, trade-offs, alternatives, and history, with commit, test, and doc evidence. Use for "why was this designed this way?" or "what constraints must a change preserve?". Not for how it works (mistack-how), teaching (mistack-teach-me), or debugging (mistack-investigate).'
---

# Why

Reconstruct the rationale behind a design decision. Explain why the current solution exists, which constraints it serves, and what a change must preserve. Do not debug failures, judge the decision, or propose a new design.

## Inputs

- `subject`: a decision, architecture, pattern, dependency, configuration, or code area.
- `how_context` (optional): a `mistack-how` map or a Packet fragment.
- `scope` (optional): directories, services, or a commit range.
- `mode` (optional): `quick`, `standard` (default), or `deep`.

## Procedure

1. If a `how` map exists, use it to locate decisions and anchors. Otherwise, do a light trace only to find the target, its tests, and its configuration; do not produce a full flow map.
2. Identify candidate decisions: architecture, patterns, libraries, data model, error handling, configuration, conventions.
3. Gather evidence in this order: git log/blame/show, commit messages, PR/issue references, ADRs/docs, tests, configuration, and comments (leads only).
4. Comments are not documentation: treat them as leads. Start them as `[H]` or `[I]`; promote to `[F]` only when code, tests, or history corroborate them.
5. Reconstruct context, constraints, alternatives, and consequences. Tag every claim with its confidence.
6. Detect conflicts and weigh them by claim type: behavior -> code/tests; intent -> commit/PR/ADR; constraint -> docs/config.
7. Stop when each identified decision is explained or the gap is explicit. Respect the budget; if reached, record what was left out.
8. Emit the decision dossier using the template below.

## Tool output discipline

- Cap each tool output at ~200 lines or ~8k characters.
- Prefer `git log --oneline`, `git show --stat`, `git blame -L`, and targeted ranges over full diffs or histories.
- If a conclusion depends on omitted content, read only the needed range and record why in the gaps section.

## Evidence rules

- Comments are leads, not documentation or proof. Tag `[H]`/`[I]`; `[F]` requires corroboration from code, tests, or history.
- Documentation can be stale; use it as intent evidence, not absolute truth, when the decision is critical.
- Behavior → code/tests; intent → commit/PR/ADR; constraint → docs/config, corroborated.

## Output template

Write the output in Brazilian Portuguese. Keep code identifiers and anchors as they are.
Put this legend immediately before the report body: `[F]` fato verificado com âncora; `[I]` inferência com base explícita; `[H]` hipótese ainda não validada; `[?]` desconhecido/não verificado.

```markdown
### Why: <assunto>

**Decisões**
1. **<decisão>** — [F/I/H]
   - Contexto: ...
   - Restrições: ...
   - Alternativas: ...
   - Consequências: ...
   - Evidências: `commit`, `path:line`, PR/doc.

**Restrições transversais**
- [F] ... — o que uma mudança precisa preservar.

**Conflitos**
- [F] `fonte A` vs. [I] `fonte B` — divergência; impacto na decisão.

**Lacunas**
- [?] O que falta; hipótese; próximo passo de verificação.
```

> Comments appear only as `[H]`/`[I]`; never `[F]` alone.

## Budget

| Mode | Commits | Files | Searches | External sources | Output |
|---|---:|---:|---:|---:|---:|
| `quick` | 5 | 3 | 6 | 0 | ~60 lines |
| `standard` | 15 | 8 | 15 | 2 | ~150 lines |
| `deep` | 40 | 20 | 30 | 5 | ~300 lines |

## Stop

Stop when every identified decision has context, constraints, evidence, and confidence, or an explicit gap. Stop earlier if no new evidence changes the explanation. If the budget is reached, report the gaps.

## Failure modes

- No git: use docs, tests, and configuration; mark `[?]`; suggest asking the author.
- Squashed history: treat the squash commit as a boundary; look for the PR/issue.
- Vendored or generated code: treat it as a boundary; explain only integration constraints.
- A comment contradicts the code: record the conflict; do not promote the comment.
- Multiple plausible narratives: present both with confidence; do not choose arbitrarily.
- PR/issue inaccessible: record the gap; ask for the link only if it is decisive.

## Boundaries

- Do not trace the full flow; use `mistack-how`.
- Do not teach; use `mistack-teach-me`.
- Do not debug why something broke; use `mistack-investigate`.
- Do not judge or redesign; the goal is to explain what exists and what it protects.
