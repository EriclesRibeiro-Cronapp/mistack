---
name: mistack-plan
description: 'Plan an implementation from an Investigation Packet (modes: inherit quick, standard, or deep) with changes, risks, tests, acceptance, rollback, and sequence. Use only when a Packet exists; do not re-investigate or implement.'
---

# Plan

Turn an Investigation Packet into an implementation plan. The plan is the bridge between context and execution; it does not implement.

## Inputs

- `packet` (required): path to the Investigation Packet.
- `subject` (optional): defaults to the Packet's subject.
- `mode` (optional): inherits the Packet's mode; explicit override only.

## Preconditions

- The Packet exists and has frontmatter. If not, stop and recommend `mistack-investigate`.
- If the Packet is `stale`, recommend a refresh; do not plan on stale context.
- Compare the Packet commit with its recorded `target_branch` ref, not automatically with the currently checked-out `HEAD`. If that ref is unavailable or has advanced, ask for refresh/confirmation; do not assume an unrelated checkout makes the Packet stale.
- If `target_branch` is missing (legacy Packet), treat freshness as unverified and ask for confirmation/manual refresh; do not compare against the current `HEAD` by default.
- If `commit: snapshot` or there is no Git branch, automated freshness cannot be established; ask the user to confirm the snapshot is still current or refresh manually.
- `readiness`:
  - `ready`: proceed.
  - `ready-with-decisions`: carry the decisions as prerequisites; ask one consolidated question if a decision changes the plan direction.
  - `not-ready`: stop and recommend `mistack-investigate`.
- Keep `change_risk` (risk of implementing the change) separate from `finding_severity` (severity of the issue/vulnerability). A HIGH finding does not automatically mean high implementation risk, and medium implementation risk does not reduce finding severity.

## Mode and verification budget

| Inherited mode | Anchors | Searches | Plan |
|---|---:|---:|---:|
| `quick` | 2 | 0 | ~100 lines |
| `standard` | 3 | 2 | ~200 lines |
| `deep` | 5 | 3 | ~300 lines |

The 10 sections are mandatory; `quick` compresses, it does not omit. Do not run dependency trees, broad git history, or CVE research; those belong to `investigate`.

## Procedure

1. Read the Packet; if absent, stop and recommend `mistack-investigate`.
2. Validate frontmatter, `status`, `readiness`, `commit`, and `target_branch`. Compare the recorded commit with the target branch ref, not an unrelated current `HEAD`. If the target ref advanced, is unavailable, or the Packet is a `snapshot`, ask for refresh/currentness confirmation as appropriate.
3. Choose the mode: inherit from the Packet or accept an explicit override.
4. Extract the proposed changes from Packet sections 3, 4, 8, and 9. Each change must cite its Packet section/anchor.
5. Verify at most the mode's anchor/search budget. If a critical fact is missing, record a pending decision or recommend refresh; do not re-investigate.
6. Inherit Packet findings without changing their confidence tags or `finding_severity`; separately classify implementation `change_risk`, add implementation-specific risks, and define mitigations. If the Packet mode is `quick` and the classified `change_risk` is `high`, stop before approval and recommend a `standard`/`deep` refresh.
7. Define the verification strategy for each change in section 6: `create`, `extend`, `existing-only`, or `no-automated-test`; record the approach (`test-first`/`after-fix`) for creating/extending, required/optional status, and justification/alternative evidence when no automated test. Map the regression surface and use the Packet's verification signals when present.
8. Define acceptance evidence and the independent gate (OWASP/PR/acceptance when applicable), including the approved alternative evidence for `no-automated-test` changes.
9. Define rollback and the execution sequence with dependencies.
10. Fill the 10 sections, run the quality gate, and write `.mistack/plans/<slug>.md` using `references/plan-template.md`. Use the Packet's slug when possible.
11. Set `status: ready`, present a short chat summary, and ask for explicit approval. If approved, update `status: approved` and stop. If the Packet changes, mark `superseded` and request a refresh/re-plan.
12. Do not implement. Execution is a separate step with the approved plan.

## Quality gate

Before marking `ready`, verify:

1. All 10 sections are present; `quick` compresses, it does not omit.
2. Every change is tied to a Packet section/anchor.
3. Every risk has a mitigation.
4. The verification strategy covers each change and the regression surface: new/extended/existing tests, or `no-automated-test` with justification and alternative acceptance evidence; approach and required/optional status are explicit.
5. Acceptance evidence and the independent gate are explicit.
6. Rollback is defined.
7. The Packet's decisions/prerequisites are addressed.
8. No re-investigation beyond the budget; no implementation.
9. Keep `finding_severity` separate from `change_risk`; never promote a comment in the Packet to fact without independent corroboration.

## Change-risk classification

- `change_risk: low`: isolated change, no schema/API/security/compliance impact, easy rollback.
- `change_risk: medium`: multi-file/module change, dependency change, meaningful regression surface, or acceptance gate, provided the change itself does not have high security/compliance impact.
- `change_risk: high`: the change itself has high security/compliance impact, data migration, cross-service impact, destructive/irreversible change, or a high-impact unresolved conflict.
- Record scanner/CVSS `finding_severity` separately; do not infer `change_risk` from vulnerability severity alone.

## Testing strategy

Decide the verification strategy; do not create, modify, or run tests (execution belongs to `mistack-implement`).

- Per change, record in section 6: `create`, `extend`, `existing-only`, or `no-automated-test`; for `create`/`extend`, specify the approach (`test-first` or `after-fix`); mark planned tests `required` or `optional` (use `n/a` only when no test applies).
- Prefer `create`/`extend` when the project has a test harness and the change is testable at reasonable cost. Recommend `test-first` when a failing test can be written cheaply for the behavior change; it is optional, not a separate mode.
- `no-automated-test` requires a justification and alternative acceptance evidence (command, manual steps, or artifact inspection); never leave it silent.
- Mark a test `optional` only when a failure is acceptable and the residual risk will be recorded; otherwise mark it `required`—a required failing test blocks `completed`.
- The plan does not execute tests; it defines the strategy from the Packet and the regression surface.

## Lifecycle

- `draft`: plan in progress.
- `ready`: quality gate passed; awaiting approval.
- `approved`: explicitly approved; the skill stops.
- `superseded`: the Packet changed or its commit diverged; request refresh/re-plan.
- Approval is recorded in the plan; there is no automatic implementation.

## Failure modes

- No Packet: stop; recommend `investigate` quick/standard.
- Packet `not-ready`: stop; recommend `investigate`.
- Packet `stale` or commit mismatch: recommend refresh; do not plan on stale context.
- Legacy Packet without `target_branch`: freshness is unverified; ask for confirmation/manual refresh, not an unrelated HEAD comparison.
- Target branch ref unavailable or `commit: snapshot`: freshness is unverified; ask for user confirmation or a manual refresh, not a comparison with an unrelated `HEAD`.
- `ready-with-decisions`: carry the decisions as prerequisites; one consolidated question if they change the direction.
- Critical fact missing: pending decision or refresh; do not re-investigate.
- Verification exceeds budget: stop and record the gap.
- `change_risk: high` with `quick` Packet: after classifying risk, stop before approval and recommend a `standard`/`deep` refresh.
- User asks to implement: refuse; the plan ends at the approved plan.
- Packet without frontmatter: stop and ask for a valid Packet.
- Packet comments presented as facts: do not promote them; carry them as `[H]`/`[I]` unless the Packet includes independent corroboration.
- Change has no test harness or cannot be tested at reasonable cost: choose `no-automated-test` with justification and alternative acceptance evidence; do not leave the strategy blank.
- Test strategy missing or ambiguous: fill it per change in section 6 before marking `ready`; do not assume tests are required or optional.
- Plan author asked to create, modify, or run tests: refuse; that belongs to `mistack-implement`.

## Boundaries

- Do not investigate, trace, explain, or teach.
- Do not duplicate the Packet; cite it.
- Do not implement; do not create, modify, or run tests; define the verification strategy only.
- Do not approve the plan on the user's behalf; approval must be explicit.
