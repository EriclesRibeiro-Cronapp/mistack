---
name: mistack-implement
description: 'Execute an approved implementation plan (modes: inherit quick, standard, or deep) from .mistack/plans/, preserving scope and local changes; no commit or push by default. Requires status: approved; do not investigate or plan.'
---

# Implement

Execute only a persisted implementation plan with `status: approved`. Keep the plan and Packet as the authority, change only approved scope, validate in checkpoints, and record the result. The skill does not plan or commit by default.

## Inputs

- `plan` (required): path to an approved plan.
- `scope` (optional): approved plan steps to execute; cannot expand plan scope.
- `mode`: inherits the plan mode; no independent mode.

## Preflight

Before editing:

1. Read the plan and verify `status: approved`, `target_branch`, base commit, `change_risk`, and `finding_severity`.
2. Read its Packet and confirm freshness against the recorded `target_branch` ref, not an unrelated current `HEAD`.
3. If the Packet is `snapshot`, lacks `target_branch`, or the ref is unavailable, ask for manual freshness confirmation/refresh; do not infer it is current.
4. Check the current branch and `git status`/diff. Record pre-existing changes.
5. If the checkout is dirty or on another branch, explain the current branch, target branch/commit, tracked and untracked change counts, and that execution will leave the same checkout on the target branch. Ask for explicit per-run confirmation before stashing or switching.
6. If authorized and the workspace is a submodule, run Git operations from that submodule's own repository root, not the parent workspace. Record parent-workspace status separately; do not stash the parent repository. Capture the original branch/commit and exact `refs/stash` before stashing.
7. If dirty, stash tracked, staged, and untracked changes with a unique plan-specific message (`git stash push --include-untracked`). Do not stash ignored files. Record the resulting stash object/ref; verify the checkout is clean before switching.
8. If ignored files conflict with the target branch, stash fails, or the checkout is not clean after stashing, stop before switching and report the saved state. Do not clean/reset or fall back to a worktree silently.
9. Switch the same canonical checkout to the approved `target_branch` only after confirming that its ref still equals the plan's approved base commit. If it advanced, stop and require refresh/reapproval.
10. If the user does not authorize stash/switch, set execution status to `blocked` and stop without editing.

## Side-effect policy

- The approved plan authorizes only listed changes within its scope.
- Stash/switch is a distinct, per-run authorization. Keep the original stash; do not `pop`/drop it automatically.
- After implementation, leave the same checkout on the target branch with implementation changes visible and uncommitted. Report the exact stash ref so the user can restore the original changes later, after preserving the implementation.
- No staging, commit, or push by default. Each requires separate explicit authorization.
- Deploys, external services, production databases, destructive commands, financial cost, or data changes require explicit authorization, even if mentioned in the plan.
- Local, non-destructive tests listed in the plan may run without asking again.
- If implementation requires an out-of-plan file or change, stop and request approval/update to the plan.
- On failure, preserve partial changes. Do not automatically revert or delete; rollback requires explicit authorization.
- Do not restore or drop the saved stash automatically; cleanup requires a separate request and loss check.

## Procedure

1. Complete preflight; do not edit if any gate fails.
2. Read the approved sequence, decisions, risks, tests, and rollback.
3. Execute one reversible plan step at a time. Stay within scope; Packet pending decisions are not permission to change the plan.
4. At each risk checkpoint, inspect the diff and verify pre-existing work and out-of-scope files are untouched.
5. Follow the approved test strategy using `references/testing-playbook.md` (relative to this skill); run planned local tests/builds and record exact commands/results. Ask before external, destructive, or costly tests.
6. On failure, conflict, false premise, or scope expansion—including an unexpected red test or a planned test that still fails after the change—stop, do only targeted diagnosis, record the partial diff, and ask what to do. Do not improvise a fix or rollback.
7. A failed test may be accepted only if the approved plan explicitly labels it optional; record the failure and residual risk. A required failing test blocks `completed`.
8. Run final approved checks and review the complete diff.
9. Write `.mistack/implementations/<slug>.md` using `references/implementation-report-template.md`. Keep the approved plan unchanged. Do not create commits/push.
10. Return status, changed files, tests, blockers/open decisions, report path, target branch, and stash ref if one was created.

## Testing playbook

When the approved plan defines a test strategy in section 6, read `references/testing-playbook.md` relative to this skill and follow it. The plan is the authority for strategy, approach, and required/optional status; do not create, skip, or reclassify tests without a plan update. If the plan has no explicit strategy, stop and request a plan update.

## Budget

Inherit the plan's mode. Do not re-investigate or repeat `how`/`why`/CVE research.

| Plan mode | Additional context files | Verification searches | Report |
|---|---:|---:|---:|
| `quick` | up to 2 | 0 | ~100 lines |
| `standard` | up to 3 | up to 2 | ~200 lines |
| `deep` | up to 5 | up to 3 | ~300 lines |

Reading files that the plan explicitly changes, creating/extending planned tests, and running its tests are implementation work, not re-investigation. Other exploration counts against the budget and may require a pause.

## Quality gate

Mark `completed` only if:

1. Plan and Packet passed preflight and the target branch was respected.
2. All approved steps were completed without scope expansion.
3. The final diff contains only planned changes and preserves pre-existing work.
4. The approved test strategy was executed: planned tests were created/extended/reused as approved, required planned tests passed, commands and results are recorded, and any `no-automated-test` decision records its justification, alternative evidence, and residual risk; no planned test was skipped or reclassified without a plan update.
5. No external/destructive action occurred without authorization.
6. No commit/push occurred without separate authorization.
7. Packet confidence tags and decision status were preserved; comments were not promoted to facts.
8. The execution report exists and the approved plan is unchanged.
9. Final workspace/branch/stash state and remaining items are explicit.

## Execution status

- `completed`: approved steps and required checks completed.
- `partial`: some steps completed, then paused or failed.
- `blocked`: preflight prevented a safe start; no edits made.
- `failed`: execution did not reach a valid result; record whether changes exist.
- `cancelled`: the user cancelled execution.

For an interrupted/unknown command result, mark `partial`, record command/output, verify whether the process ended and inspect effects before resuming. Never blindly rerun it.

## Failure modes

- Missing/unapproved/superseded plan: stop and refer to `mistack-plan`.
- Stale Packet or unverifiable target ref: stop and request refresh/currentness confirmation.
- Dirty/wrong-branch checkout: ask separately for stash/switch authorization; do not alter the workspace before confirmation.
- Stash/switch not authorized: mark `blocked`.
- Stash fails or leaves residual changes: stop before switching; preserve/report the exact stash and workspace state.
- Target branch ref changed since approval: stop; do not switch to a newer tip or rebase silently.
- Required test fails or plan premise is false: preserve changes, mark `partial`/`failed`, report evidence, and ask; no auto-rollback.
- Optional test failure: continue only if the approved plan explicitly marks it optional; record residual risk.
- Out-of-scope change needed: stop and request plan update/approval.
- Commit/stage/push requested: require distinct explicit authorization; do not infer it from plan approval.
- Comment treated as fact: keep `[H]`/`[I]` unless independent corroboration is cited.
- Test strategy missing or ambiguous in the plan, or planned test cannot be created/run: request a plan update or treat as a plan premise failure; stop and ask; do not invent, skip, or reclassify tests.
- No automated test approved (`no-automated-test`): execute only the approved alternative evidence and record justification/residual risk; do not fabricate automated coverage.

## Boundaries

- Do not investigate, trace, teach, or create a plan.
- Do not implement outside the approved plan.
- Do not alter the plan or mark it approved; it must already be approved.
- Do not change the plan's test strategy, approach, or required/optional status; do not create, modify, or skip tests outside the approved plan.
- Do not commit, stage, push, deploy, pop/drop the saved stash, or clean up without separate authorization.
