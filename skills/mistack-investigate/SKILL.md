---
name: mistack-investigate
description: 'Investigate (modes: quick, standard (default), deep) a problem, flow, feature, or dependency vulnerability and produce a decision-ready Packet for planning. Not for a trace (mistack-how), rationale only (mistack-why), teaching (mistack-teach-me), or the plan itself.'
---

# Investigate

Produce a decision-ready Investigation Packet for a future planning step. Orchestrate `mistack-how` and `mistack-why`; load `mistack-teach-me` only in `standard`/`deep` for the executive summary. Use the harness skill loader when available; otherwise read the relative `SKILL.md`. Do not reimplement them. Follow the applicable `references/` playbook without duplicating it.

## Inputs

- `subject`: problem, bug, flow, feature, module, dependency vulnerability, or symptom.
- `scope` (optional): directories, services, or a commit range.
- `mode` (optional): `quick`, `standard` (default), or `deep`.
- `packet` (optional): path to an existing Packet to reuse or refresh.

## Mode behavior

- `quick`: run `how` and `why`; skip `teach-me` and the repro playbook (record in section 6 that dynamic verification was skipped as out of budget, tagged `[?]`); write the executive summary using the same fields as the Packet template (problem, main finding, dominant risk, pending decisions, readiness); target ~120 lines. Compress the 9 sections; do not omit them.
- `standard` (default): run `how`, `why`, and `teach-me` in `summary` mode; for bug/symptom subjects, also run the repro playbook; target ~300 lines.
- `deep`: same as standard with deeper sub-skill budgets; target ~500 lines.
- If `quick` reveals a high-risk change or a high-impact conflict, recommend `standard` or `deep`; do not silently upgrade.

## Procedure

1. Normalize the subject and scope. Classify it as a flow, feature, bug, module, or dependency vulnerability.
2. Check for an existing Packet. If fresh, reuse it and go to step 13. If `stale`, refresh. If none, create one.
3. Record `target_branch`, its commit, and the working-tree state. If the working tree is on another branch or has uncommitted changes, do not modify it; use `git show` or `git archive` for the target branch and record the difference. Store the target branch in Packet frontmatter.
4. If the subject is a dependency vulnerability, obtain the scanner report (OWASP/Snyk) and treat it as the authoritative list of CRITICAL/HIGH. Use NVD/OSV/CVE databases only for pre-analysis and fixed-version mapping; record false positives.
5. Choose the mode and compute the global budget.
6. Load `mistack-how` with the harness skill loader when available. If the loader is unavailable, cannot resolve that ID, or returns a pointer, read `../mistack-how/SKILL.md` relative to this skill and follow it. After loading, restate the subject, scope, mode, budget, and prior context in the conversation. Follow its procedure. Do not reimplement it.
7. Load `mistack-why` the same way with the `how` fragment as context. Restate the inputs before applying it. Follow its procedure. Do not reimplement it.
8. If the subject is a bug or symptom and the mode is `standard`/`deep`, read `references/bug-reproduction.md` relative to this skill and follow it. In `quick`, skip it and record the skipped dynamic verification as `[?]` in section 6. Restate the bug, expected vs. actual behavior, mode, and commit before applying it. Do not reimplement it.
9. Synthesize the Packet: fill sections 1-9, including the evidence section 7 and the Repro block when the playbook ran; cross-check claims; record conflicts and gaps. Compress the sub-skill fragments to the Packet cap; do not concatenate them. Do not add plan steps.
10. Build the executive summary using the exact Packet fields: **Problema**, **Achado principal**, **Risco dominante**, **Decisões pendentes**, and **Prontidão**. In `standard`/`deep`, load `mistack-teach-me` in `summary` mode (same loader fallback: read `../mistack-teach-me/SKILL.md`) and map its content into those fields; in `quick`, write them directly. Preserve confidence tags and anchors; do not add unverified claims.
11. Compute the readiness verdict. If a blocker exists, ask one consolidated question.
12. If the Packet is new or refreshed, write `.mistack/investigations/<slug>.md` using `references/packet-template.md`. Set `subject`, `target_branch`, `commit`, `date`, `mode`, `status`, `readiness`, `finding_severity` when applicable, and `scope`. `snapshot` belongs in `commit`, never in `status`.
13. Return a short chat summary, the file path, and the verdict.

If a sub-skill cannot be loaded by the harness, read its relative `SKILL.md`; if that file is missing, record the missing dependency and stop before inventing its output.

## Dependency vulnerability playbook

If the subject is a dependency vulnerability, read `references/dependency-vulnerability.md` and follow it. Do not load it for other subjects.

## Bug reproduction playbook

If the subject is a bug or symptom in `standard`/`deep`, read `references/bug-reproduction.md` and follow it. In `quick`, do not run it; record in section 6 that dynamic verification was skipped as out of budget, tagged `[?]`. Do not load it for other subjects.

## Tool output discipline

- Cap each tool output at ~200 lines or ~8k characters.
- Prefer `grep`, `sed -n`, `--stat`, `--name-only`, and targeted ranges over full files or diffs.
- If a conclusion depends on omitted content, read only the needed range and record why in the Packet.
- Output overruns count against the budget; record them in the final summary.

## Budget

| Mode | how (files/searches) | why (files/searches) | teach-me (files/searches) | Repro (commands/time) | External sources | Packet |
|---|---|---:|---:|---:|---:|---:|
| `quick` | 8/6 | 3/6 | 0/0 | 0 | 2 | ~120 lines |
| `standard` | 20/15 | 8/15 | 3/4 | 5/10 min | 5 | ~300 lines |
| `deep` | 40/30 | 20/30 | 8/8 | 12/30 min | 8 | ~500 lines |

**Mode cost:** `quick` loads only `how` + `why`; `standard`/`deep` load all three. Bug/symptom subjects in `standard`/`deep` also load the repro playbook; `quick` skips it. Tool output cap: ~200 lines or ~8k characters per call.

**External sources:** counted once at the `investigate` level; the `why` external budget is a subset and does not add. Formula: `why` external sources + scanner report + CVE source(s) + Maven metadata.

**Repro:** commands and elapsed time are a separate budget and do not count as files, searches, or external sources. Repro runs are local and hermetic; output still obeys the tool output cap.

**Sub-skill output:** the sub-skill line limits are raw fragment limits; synthesis compresses to the Packet cap. Do not concatenate the fragments.

**Budget units:** a "file" is a file opened and read; a "search" is a grep/glob query; a "commit" (in `why`) is a git history inspection. External sources are counted separately and include the scanner report, CVE databases, Maven metadata, vendor advisories, and PR/issue pages. Shell commands that only read metadata do not double-count; git history commands count under `why` commits.

**Severity vs. risk:** `finding_severity` is the severity assigned by the scanner/advisory. The plan's `change_risk` is the risk of implementing the change. Do not equate them; a HIGH finding can have a medium-risk, reversible dependency update.

A synthesis reserve of up to 2 files and 2 searches may be used only from unused budget. If there is no unused budget, do not open new code except to resolve a conflict that blocks the verdict.

## Quality gate

Before returning, verify:

- all 9 mandatory sections are present; `quick` compresses, it does not omit;
- every claim has one tag: `[F]`, `[I]`, `[H]`, or `[?]`;
- comments are never `[F]` alone: they are leads, not documentation, and need corroboration from code, tests, or history;
- a legend for `[F]`, `[I]`, `[H]`, and `[?]` is present in the Packet;
- documentation is not absolute: corroborate decision-critical constraints;
- when the subject is a bug/symptom: `standard`/`deep` have a Repro block in section 7 with verdict, command/exit code or blocked reason, and isolation/commit; `quick` records the skipped verification in section 6;
- `reproduced` evidence is `[F]` with command and exit code; `not-reproduced` is tagged `[?]`/`[H]` and `environment-blocked` is tagged `[?]`; neither is `[F]` or claims the bug does not exist;
- conflicts and unknowns are in section 6;
- the readiness verdict matches the sections;
- evidence uses anchors, not file dumps.

## Readiness verdict

- `ready`: all sections filled or explicitly unknown with low impact; no decision blocks planning.
- `ready-with-decisions`: planning can start after the listed decisions are resolved; include a recommendation for each.
- `not-ready`: critical context is missing or a high-impact conflict remains; do not plan yet.

`status` in the frontmatter is artifact completeness (`draft`/`ready`/`stale`). `readiness` is the planning verdict above. `not-reproduced` and `environment-blocked` from the repro playbook are gaps, not proof of absence; apply the normal gap rule and record pending decisions in section 9.

## Refresh

1. Compare the recorded commit with the recorded `target_branch` ref and list changed files; do not compare against an unrelated checked-out branch.
2. Map changed files to the Packet anchors.
3. Re-run only the affected sections (`how`, `why`, and the `teach-me` summary if needed).
4. If the subject is a bug or symptom in `standard`/`deep`, re-check the Repro evidence: re-run the playbook when changed files touch the bug path or its anchors; otherwise carry the verdict forward and keep the commit where it was observed in the Repro block.
5. If the subject is a dependency vulnerability, re-check the scanner report.
6. If the original mode was `standard`/`deep`, re-run the `teach-me` summary; `quick` has none.
7. Update `target_branch`, `commit`, `date`, `status`, and `readiness`.
8. If the diff touches the main flow or more than 30% of the anchors, recommend a full reinvestigation.

## Escalation

Ask one consolidated question only when:

- more than one subject or scope is plausible and the choice changes the result;
- a decisive gap blocks the verdict;
- access to a PR/issue or human context is needed;
- the budget cannot cover the scope and it must be narrowed or `deep` authorized;
- a conflict changes the direction of the plan.

Non-blocking gaps go to "Pending decisions"; do not interrupt for them.

## Failure modes

- Missing sub-skill: try the relative `SKILL.md`; if it is absent, record the dependency and stop.
- Fresh Packet exists: reuse it and return it; do not re-run the sub-skills or rewrite the file.
- Scanner report unavailable: set `ready-with-decisions`, list the missing report, and do not infer CRITICAL/HIGH from CVE databases alone.
- Working tree on another branch or dirty: use `git show`/archive; do not switch or modify.
- Quick requested for a high-risk change: recommend `standard` or `deep`; do not silently upgrade.
- Quick mode missing a required section: fill it or mark it `[?]` and adjust readiness; do not omit it.
- Comment treated as fact: demote it to `[H]`/`[I]` and corroborate; comments are not documentation.
- Tool output cap threatens a claim: read the specific range and record why.
- Scope too broad: propose a narrower scope or `deep` in the consolidated question.
- No git: use `commit: snapshot`, keep `status` as artifact completeness (`draft`/`ready`), and require manual freshness confirmation; never use `status: snapshot`.
- Target branch ref unavailable: do not infer staleness from the current `HEAD`; ask for the target ref or manual freshness confirmation.
- Existing Packet without frontmatter: treat it as `draft` and confirm before overwriting.
- High-impact conflict: keep both versions and set `not-ready` until decided.
- External sources exceed budget: stop and record the remaining questions.
- Budget exhausted: stop and record what was left out.
- Repro cannot run (missing toolchain/dependencies/external access, timeout) or exhausts its budget: record `environment-blocked` and the pending decision; do not treat the bug as absent.
- Repro runs but the bug is not observed: record `not-reproduced` with `[?]`/`[H]` and the gap; never state the bug does not exist.

## Boundaries

- Do not implement or plan changes.
- Do not duplicate `how`, `why`, or `teach-me`; load or read and follow them.
- Do not fix, implement, or plan the bug during reproduction; the playbook is local, hermetic, and never modifies the source working tree.
- Do not hide uncertainty; the Packet must make risks and open decisions explicit.
