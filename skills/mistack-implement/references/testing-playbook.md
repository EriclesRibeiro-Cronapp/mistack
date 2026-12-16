# Testing playbook

Use when executing the approved plan's test strategy in `mistack-implement`: creating or extending tests, running a `test-first` loop, or applying an approved fallback. The plan is the authority for strategy, approach (`test-first` or `after-fix`), and required/optional status. Do not change the plan, invent tests outside its scope, or skip planned tests.

## Inputs

- `plan`: approved plan, especially section 6 (Testes e verificação) and the approved change scope.
- `packet`: associated Investigation Packet for context and acceptance evidence.
- `mode`: inherited from the plan.

## Preconditions

1. Confirm the plan is `approved` and every change has an explicit strategy: `create`, `extend`, `existing-only`, or `no-automated-test` with justification and alternative acceptance evidence.
2. Confirm required/optional status for each planned test and, for `create`/`extend`, the approach: `test-first` or `after-fix`.
3. If the strategy is missing or ambiguous, stop and request a plan update; do not choose, skip, or reclassify a strategy silently.
4. Use the project's existing test framework and conventions. Do not add dependencies or harnesses outside the approved plan.
5. Reading planned test files and running planned tests is implementation work, not re-investigation; stay within the plan's scope and mode.

## Procedure

1. Execute only the strategy approved for each change in plan section 6.
2. For `test-first`: write the smallest deterministic test that protects the intended behavior or regression, run it, and observe it fail for the expected reason before implementing. If it passes before the change or fails for the wrong reason, fix the test/setup before continuing; do not record `test-first` as satisfied until a red run was observed. After implementing the planned change, rerun until green and run related regression tests.
3. For `after-fix`: implement the approved change, then create/extend the test and confirm it passes. Ensure assertions target the changed behavior or regression surface; do not revert or rewrite approved changes just to force a red run.
4. For `existing-only`: run the planned existing tests and record exact commands and results; do not create new tests unless the plan is updated.
5. For `no-automated-test`: execute only the approved alternative evidence (command, manual steps, or artifact inspection), record the justification and result, and state the residual risk in the report; do not claim automated coverage.
6. Record commands, exit codes, test results, created/extended test paths, and required/optional status in the implementation report. Keep tool output within the cap; prefer targeted test commands and summaries over full logs.
7. If a required planned test fails unexpectedly after implementation (outside the intentional `test-first` red step), or a planned test cannot be created/run, stop that step, preserve partial changes, and report the failure to the user; do not silently skip it, substitute another strategy, or revert automatically.
8. A failed optional test may be accepted only when the approved plan explicitly labels it optional; record the failure and residual risk. A required failing test blocks `completed`.

## Tool output discipline

- Cap each tool output at ~200 lines or ~8k characters.
- Prefer targeted test commands and result summaries over full suite logs.
- If a result depends on omitted output, read only the decisive range and record why in the report.

## Budget

Inherit the plan's mode; this playbook adds no separate mode or budget. Reading planned test files, creating/extending planned tests, and running planned tests are implementation work, not re-investigation.

## Failure modes

- Missing or ambiguous test strategy: stop and request a plan update; do not decide to skip or invent tests.
- `test-first` test does not fail before the change or fails for the wrong reason: fix the test/setup or stop and ask; do not pretend the red step happened.
- Test framework/harness unavailable or planned test cannot be created/run: treat as a plan premise failure; stop and report; do not add a dependency or switch strategy without plan approval.
- Required test fails: preserve partial changes, mark the report `partial`/`failed` as appropriate, record evidence, and ask; no auto-rollback.
- Optional test fails: accept only if the approved plan explicitly labels it optional; record the failure and residual risk.
- No automated test approved: do not fabricate a test or present manual evidence as automated coverage; record justification and residual risk.
- Output too large: truncate at capture; keep the command, exit code, and decisive result summary.
- Out-of-scope test change needed: stop and request plan update/approval.

## Boundaries

- Do not change the plan, its test strategy, approach, required/optional status, or approval.
- Do not create, modify, or run tests outside the approved plan scope.
- Do not fix the implementation outside the approved plan or auto-revert changes on test failure.
- Do not re-investigate; use the Packet and plan as the authority.
