# Bug reproduction playbook

Use when the subject is a bug or symptom in `standard` or `deep` mode. Verify dynamically whether the reported bug exists at the target commit. Do not fix it, modify the source workspace, or plan changes. In `quick`, skip this playbook and record in section 6 that dynamic verification was skipped as out of budget, tagged `[?]`.

## Inputs

- `bug`: reported symptom, expected vs. actual behavior, and trigger/steps when given.
- `how_context`: `mistack-how` flow map and anchors.
- `why_context`: `mistack-why` constraints that define the intended behavior.
- `target_branch` / `commit` / `mode`: from the Packet frontmatter (`standard` or `deep`).

## Preconditions

1. Establish expected vs. actual from code, tests, docs, or `why`. If the expected behavior is ambiguous or contested, do not reproduce a guess: record `[?]` and a pending decision in section 9.
2. Pick the minimal entry point and the nearest existing test, script, or runnable command from `how`.
3. Check the local toolchain and cached dependencies (runtime, build tool, test runner). Do not install tools or fetch external artifacts.
4. Work only in an isolated copy of the target commit; never modify the source working tree.

## Isolation

- With Git: create a temporary copy at the Packet `commit` using `git archive` or a detached worktree under the OS temp directory. Do not checkout, switch, or reset the source repository.
- Without Git (`commit: snapshot`): copy the working tree to a temporary directory, excluding VCS and cache directories; record `snapshot` and treat the result as evidence of the current state only.
- Create any minimal repro test or script only inside the temporary copy; never persist it in the repository.
- Discard the temporary copy and stop any process started for the repro when finished, including on failure or block.

## Access and side effects

- Local and hermetic only: local builds, unit/integration tests, and scripts inside the isolated copy.
- Do not access real databases, external network services, credentials, secrets, shared environments, or production data. If the repro requires any of these, stop with `environment-blocked`.
- Do not install global tools or change machine configuration. Keep all temporary files inside the isolated copy.

## Procedure

1. Build the minimal reproduction from the `how` anchors: the smallest command, test, or script that exercises the reported path with the reported input or state.
2. Run it in the isolated copy. Capture output truncated to the tool output cap; record the exact command, exit code, and the minimal excerpt showing actual vs. expected.
3. If the bug is not observed on the first attempt, verify the setup once before concluding: target commit, fixture/input, configuration, and assertion. If the scenario is suspected intermittent, retry up to 3 attempts total within the budget and record the observed rate (e.g., `2/3`); otherwise one valid pass is enough. A single observation counts as `reproduced` and the rate is recorded.
4. Classify the outcome using the verdicts below and tag the evidence.
5. Produce the Repro block for Packet section 7, with gaps in section 6 and pending decisions in section 9. Stop; do not propose a fix or plan.

## Tool output discipline

- Cap each tool output at ~200 lines or ~8k characters.
- Truncate the capture; prefer targeted assertions and minimal excerpts over raw build or test logs.
- If a conclusion depends on omitted output, capture only the decisive range and record why in the Packet.

## Budget

| Mode | Commands | Time |
|---|---:|---:|
| `standard` | 5 | 10 min |
| `deep` | 12 | 30 min |

- Up to 3 attempts total per scenario (including retries), within the command/time budget.
- Commands and time are a separate budget; they do not count as files, searches, or external sources for `how`/`why`.
- If the budget is exhausted before a valid verdict, stop and use `environment-blocked` with reason `budget-exhausted`, listing what was left out.

## Verdicts and evidence

- `reproduced`: the reported failure was observed. Record as `[F]` with command, exit code, attempt rate when intermittent, and the isolation/commit. This proves the observed behavior at the target commit, not the root cause; keep root-cause claims as `[I]`/`[H]` unless corroborated statically.
- `not-reproduced`: the scenario ran in a valid setup and the failure did not appear. Tag `[?]`/`[H]`; never state that the bug does not exist. Record what was tried, the environment, and why it may differ (data, timing, configuration, environment) in section 6.
- `environment-blocked`: no valid run was possible (missing toolchain/dependencies, required external access, timeout, or budget exhausted). Tag `[?]`; record the prerequisite or gap and a pending decision in section 9.

## Packet block

Write this block in section 7 (Evidências) using Brazilian Portuguese labels:

```markdown
**Repro**
- Veredito: `reproduced|not-reproduced|environment-blocked`
- Comando: `<comando>` — exit code `<n>`; tentativas `<n>/<n>` (se intermitente)
- Saída mínima: `<trecho>`
- Ambiente: `<git archive|worktree|snapshot>` em `<commit>`
- Motivo (se bloqueado): `<toolchain ausente|acesso externo necessário|timeout|orçamento esgotado|...>`
```

## Failure modes

- Expected behavior unclear: do not invent a bug; tag `[?]`, record a pending decision, and stop.
- Flaky/intermittent bug: use up to 3 attempts within the budget; record the observed rate; a pass does not prove absence.
- Missing toolchain, cached dependency, fixture, or required external access: `environment-blocked`; list the prerequisite in section 9.
- Setup mismatch (wrong commit, missing fixture, stale state): fix the isolated copy once; do not switch or modify the source repository.
- Output too large: truncate at capture to the tool cap; keep the exit code and the decisive excerpt.
- Hanging or long-running command: enforce the time budget; stop it and record `environment-blocked` with reason `timeout`.
- Budget exhausted: stop; record `environment-blocked` with reason `budget-exhausted` and what was left out.
- Repro writes files: allow only inside the temporary copy; clean it up afterward.

## Boundaries

- Do not fix the bug, propose a patch, or plan changes.
- Do not modify the source working tree, switch branches, or commit.
- Do not access external services, real databases, credentials, or production data.
- Do not treat `not-reproduced` or `environment-blocked` as proof that the bug does not exist.
- Do not duplicate `mistack-how` or `mistack-why`; use their anchors and constraints.
