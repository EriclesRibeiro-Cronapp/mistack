---
name: mistack-teach-me
description: 'Explain how a flow, module, or design works in a simplified, layered way for a developer who knows the language but is new to this codebase. Use when the user asks to be taught, wants a simple explanation, or asks for a mental model. Not for precise tracing (mistack-how), rationale (mistack-why), or planning (mistack-investigate).'
---

# Teach Me

Explain a flow, module, or design in layers. The default audience is a developer who knows the language but is new to this codebase. Be accurate, declare simplifications, and connect the explanation back to the code.

## Inputs

- `subject`: a flow, module, function, feature, or concept.
- `context` (optional): a Packet, a `mistack-how` map, or a `mistack-why` dossier.
- `audience` (optional): level or role. Default: knows the language, new to this codebase.
- `mode` (optional): `quick`, `standard` (default), or `deep`.
- `output` (optional): `lesson` (default) or `summary` (used by `mistack-investigate`).

## Procedure

1. Identify the subject and the central question. Use Packet/how/why material first.
2. Calibrate the audience from the request. Ask for the level only if it would materially change the explanation.
3. Treat comments as unverified leads, never as documentation or facts. This applies even when no Packet is provided. If a comment matters, corroborate it with code, tests, history, or runtime; otherwise present it as a lead and mark `[H]`/`[I]`.
4. Build the explanation in layers, from simplest to most detailed.
5. Use one analogy or mental model and state where it breaks.
6. Walk through the flow with enough anchors for the learner to connect it to the code.
7. Declare what was omitted and where to find the precise detail (`mistack-how`/`mistack-why`).
8. End with 2-3 check questions and an offer to go deeper.
9. If the existing material is insufficient, open code only for the named gap. If the gap is large, suggest running `mistack-how` instead of re-exploring.

In `summary` mode (used by `mistack-investigate`), return only the Packet's executive-summary fields: **Problema**, **Achado principal**, **Risco dominante**, **Decisões pendentes**, and **Prontidão**. Preserve confidence tags and anchors from the Packet; do not add claims or re-investigate. Include at most one short mental-model sentence inside “Achado principal”. Skip analogies, the full lesson, and check questions.

## Tool output discipline

- Cap code reads at ~200 lines or ~8k characters; open only the named gap.
- Prefer the Packet and targeted anchors over full files or dumps.

## Output template

Write the output in Brazilian Portuguese. Keep code identifiers and anchors as they are.
If confidence tags are used, include this compact legend once: `[F]` fato verificado com âncora; `[I]` inferência com base explícita; `[H]` hipótese ainda não validada; `[?]` desconhecido/não verificado.

```markdown
### Teach: <assunto>

**Em uma frase:** ...

**Modelo mental:** ...
Analogia: ...
Onde ela quebra: ...

**Como funciona, passo a passo**
1. ...
2. ...

**O que foi omitido**
- ...

**Glossário** (se necessário)
- ...

**Checagem**
1. ...
2. ...
3. ...
```

## Budget

| Mode | New files | Searches | Output |
|---|---:|---:|---:|
| `quick` | 0 | 2 | ~60 lines |
| `standard` | 3 | 4 | ~120 lines |
| `deep` | 8 | 8 | ~200 lines |

## Stop

Stop when the explanation covers the central question at the chosen level, omissions and analogy limits are declared, and the check questions are present. If the Packet is insufficient and the gap exceeds the budget, stop and suggest `mistack-how`.

## Failure modes

- No Packet and no `how`: do a light trace; if the subject is complex, suggest `mistack-how` first.
- Audience unclear: assume a developer new to the codebase; ask only if the explanation would change materially.
- The analogy breaks early: replace it or state the limit and continue with the precise model.
- Contradictory sources: do not teach the contradiction as fact; mark the uncertainty.
- A comment is not documentation: whether or not a Packet exists, never present a comment as fact by itself. Corroborate it or mark it `[H]`/`[I]` as a lead.
- Too much material: focus on the user's question, not the whole system.

## Boundaries

- Do not produce a precise call map; use `mistack-how`.
- Do not reconstruct design rationale; use `mistack-why`.
- Do not plan or audit changes; use `mistack-investigate`.
