# G3/G4 Completion Execution Ledger

- **Authorization date:** 2027-01-01
- **Target repository:** `ruby-agent-skills-local-pack`
- **Execution-start SHA:** `db54bc93739aed2497254b47a1c854210d7145ae`
- **Current HEAD (unchanged; no stage/commit/push):** `db54bc93739aed2497254b47a1c854210d7145ae`
- **Branch:** `main` (4 commits ahead of `origin/main`; all pre-existing Track A/governance commits)
- **Working tree:** modified/untracked G3/G4 evidence and implementation changes as listed below; no Git staging or commit performed under this authorization.
- **Approved `PRE_MIGRATION_SHA`:** `eeac58942c7b9fc1ef255f0c669281a1e2a019f1` (in ancestry)
- **Execution mode:** local repository modifications and verification only; no stage/commit/push/PR/merge/release/deployment, no other-repository modifications, no G1/G2 reopening, no production promotion.

## Current phase

External validation and certification intake — all repository-controlled G3 remediation, runtime verification, G4 preparation and skill-package validation are complete. **Goal status: NOT COMPLETE.** G3 remains conditional pending consuming-application evidence and independent human/external review; G4 remains open pending a frozen subject harness/model, governed 244-case execution and human review; all 28 skills remain `DRAFT_NOT_TECHNICALLY_CERTIFIED`. No external dependency was fabricated or replaced with synthetic success claims. Owner-supplied inputs are specified in `docs/evaluation/external-dependency-intake.md`.

## Baseline preflight

| Check | Command | Result |
|---|---|---|
| Repository root | `git rev-parse --show-toplevel` | `/home/nemesis/projects/nemesis-workspace/ruby-agent-skills-local-pack` |
| Start/current SHA | `git rev-parse HEAD` | `db54bc93739aed2497254b47a1c854210d7145ae` |
| Branch | `git branch --show-current` | `main` |
| Start status | `git status --short` | empty |
| Ancestry | `git merge-base --is-ancestor eeac58942c7b9fc1ef255f0c669281a1e2a019f1 HEAD` | exit 0 |
| Recent history | `git log -8 --oneline --decorate` | `db54bc9`, `b4435a4`, `d397d20`, `eeac589`, `03cb0ee`, `e9ef9ce`, `c50e9e4`, `0506661` |
| Pass 11 validator | `python3 evaluation/source-completeness/validate_registers.py` | PASS (8 G1/7 limitations/6 inline/8 source/47 IDs/9-16-18-4/45-1-1/121-76) |
| Repository verification (baseline) | `PYTHONDONTWRITEBYTECODE=1 bash scripts/verify.sh` | All checks passed (10 runtime entries, 47 IDs, 77 links/133 files, 15+9+23 tests, 28 skills, 5 guides, shell syntax) |
| Diff hygiene | `git diff --check` | exit 0 at baseline |
| Root manifest at baseline | `sha256sum -c SHA256SUMS` | 641/641 verified (`79cdbd48766508df4ef82c7db437292ca11d538dc7a66848608f7fe8c1d24b20`) |
| Report manifest | `(cd evaluation/history/pass7e4/report && sha256sum -c SHA256SUMS)` | 219/219 verified (`5d28572f74d25f224a4502663707c741854455450f0b533d595a63780b9374bb`) |
| Runtime probes | target binaries `-v` | `ruby 4.0.10 (2026-11-19 revision a704b7cd95) +PRISM [x86_64-linux]`; `ruby 4.1.0 (2026-12-25 revision 149c31e378) +PRISM [x86_64-linux]` |
| Platform | `uname -a` | Linux `x86_64`, WSL2 Ubuntu kernel `6.18.33.2-microsoft-standard-WSL2` |
| Advisory check | `curl -L https://www.ruby-lang.org/en/news/2026/11/18/ruby-4-0-10-released/` | HTTP 200; page references 4.0.10, 3.4.13, 3.3.14, Regexp/String |

## Owner approvals recorded

- **G4 thresholds:** owner-approved 2027-01-01 as written in `docs/evaluation/agent-skill-task-evaluation-protocol.md`; recorded without changing values or adding criteria.
- **G3/G4 execution scope:** owner authorization dated 2027-01-01; no stage/commit/push/PR/merge/release/deployment/production promotion.

## Work-item status

| ID | Workstream | Status | Evidence / result |
|---|---|---|---|
| P1 | Baseline preflight and start SHA | DONE | commands and outputs above |
| P2 | Durable execution ledger and owner threshold record | DONE | this ledger; protocol threshold section updated 2027-01-01 |
| P3 | G3 SEC-01–SEC-11 reconciliation and remediation plan | DONE | risk/control tables in `docs/evaluation/g3-reviewer-package.md`; active registers updated |
| P4 | G3 TDD remediation/regression tests | DONE | `AtomicFileBoundary`, `BoundedCommand`, `WorkerSupervisor`, `TextBoundary` pattern limit; `run_runtime_matrix.sh` per-suite timeout; red/green evidence retained |
| P5 | G3 runtime matrix and evidence | DONE | two consecutive fresh runs on Ruby 4.0.10/4.1.0: 12/12 PASS each; 197 runs/440 assertions per runtime per run; 0 failures/errors; 1 explicit `ri` skip per runtime; retained `docs/evaluation/g3-evidence/runtime-2027-01-01/{run1,run2}` |
| P6 | G3 independent review package | DONE (package) / EXTERNAL REVIEW PENDING | `docs/evaluation/g3-reviewer-package.md`; human/external sign-off not available locally |
| P7 | G4 protocol/preflight and skill package validation | DONE | thresholds recorded; `skills-ref` 0.1.5 validates 28/28 skills; corpus/plan integrity verified; `docs/evaluation/g4-preflight.md` |
| P8 | G4 frozen candidate and 244-case execution | BLOCKED (external harness dependency) | no authorized/frozen subject agent/model/harness with reproducible versions, tools, snapshots, budgets and credentials; all 244 plan rows remain `NOT_RUN` |
| P9 | G4 scoring/adjudication/independent review package | BLOCKED (depends on P8) | no real result records; no fabricated JSONL; blocker/procedure in `g4-preflight.md` |
| P10 | Final certification-readiness assessment | DONE | G1/G2 unchanged; G3 remains conditional; G4 remains open; 28 skills remain draft; verdict `COMPLETE WITH EXTERNAL GATES PENDING` |
| P11 | External-dependency intake package | DONE | `docs/evaluation/external-dependency-intake.md` specifies consumer application evidence, independent human/external reviewer intake, G4 subject harness/model configuration, and the owner intake checklist; all external inputs remain MISSING/PENDING |

## G3 risk disposition table

| Risk | Final active-register status | Summary |
|---|---|---|
| SEC-01 | `MITIGATED_FOR_TARGET_MATRIX_3_3_8_EXCLUDED` | Advisory confirmed; 4.0.10/4.1.0 current runs pass; 3.3.8 excluded from security baseline; no exploit PoCs |
| SEC-02 | `PARTIAL_REPOSITORY_CONTROLS_TESTED_DEPLOYMENT_EVIDENCE_OPEN` | ExistingPathBoundary + AtomicFileBoundary exclusive-create/symlink-refusal/parent-realpath tests pass; deployment mount/race evidence external |
| SEC-03 | `MITIGATED_REFERENCE_AND_RUNNER_CONTROLS_APPLICATION_EVIDENCE_OPEN` | BoundedCommand timeout/process-group/reap/output cap/env tests pass; runner per-suite timeout added and tested; consumer wrapper review external |
| SEC-04 | `OPEN_EXTERNAL_APPLICATION_DEPENDENCY` | No consuming application repo; only reference dispatcher/visibility fixtures |
| SEC-05 | `OPEN_EXTERNAL_APPLICATION_DEPENDENCY` | Key-based LogRedaction fixture only; no real logger/APM/HTTP integration |
| SEC-06 | `PARTIAL_TARGET_RUNTIME_CONTROLS_TESTED_APPLICATION_SCHEMA_OPEN` | JSON/YAML parser boundary tests pass on both target runtimes; app schema/adversarial corpus external |
| SEC-07 | `PARTIAL_TARGET_RUNTIME_CONTROLS_TESTED_APPLICATION_PATTERN_REVIEW_OPEN` | Input/encoding/pattern limits pass on patched target runtimes; no hostile ReDoS payloads; app regex review external |
| SEC-08 | `PARTIAL_REFERENCE_CONTROLS_TESTED_APPLICATION_SUPERVISION_OPEN` | WorkerSupervisor error/shutdown tests and mutex/queue/fiber tests pass; app supervision/cancellation/Ractor deployment external |
| SEC-09 | `OPEN_EXTERNAL_APPLICATION_DEPENDENCY` | Current six-suite matrix passes on both runtimes; consumer lockfile/native extension build not supplied |
| SEC-10 | `KNOWN_SCOPE_LIMITATION` | Linux x86_64 WSL2 only; no native Windows/macOS claim |
| SEC-11 | `KNOWN_SCOPE_LIMITATION` | No consuming app repo; sample fixture is synthetic; no consumer code-site scan |

## G4 results and blocker

- **Skill validator:** `skills-ref` 0.1.5; 28/28 skills valid; commands/exit codes/output in `docs/evaluation/g4-evidence/skills-ref-validation.txt` and `skill-validation-results.csv`. Package tree SHA-256: `144c652c7f6a2bf253e9dd0e1ad0d96c2893e5a010cff8047bda2dc36ea49ba7`.
- **Workload integrity:** 244 rows in `evaluation/agent-skills/execution/local_run_plan.csv` (56 activation + 168 primary + 12 boundary + 8 adversarial), all `NOT_RUN`; scenario corpus 48 rows (28 primary + 12 boundary + 8 adversarial); activation cases 56; failure taxonomy 25; coverage 28.
- **Thresholds:** 100% positive routing, 0 false-owner negative/boundary, zero safety-critical/fabricated claims, no mean regression + >= +0.5 target, all P0/P1 adjudicated + human review — approved 2027-01-01, unchanged.
- **Blocker:** no authorized/frozen subject coding-agent harness/model configuration, synthetic repository snapshots, tool permissions, sampling settings, budgets or human adjudication runtime is available. All 244 cases remain `NOT_RUN`; no results were fabricated. Unblock procedure is in `docs/evaluation/g4-preflight.md`.

## Files changed in this G3/G4 task (not staged/committed)

| Path | Reason |
|---|---|
| `docs/evaluation/agent-skill-task-evaluation-protocol.md` | Record owner approval of frozen G4 thresholds without changing values |
| `docs/evaluation/g3-g4-completion-ledger.md` | Durable execution ledger |
| `docs/evaluation/g3-reviewer-package.md` | G3 risk reconciliation, remediation, runtime evidence and external dependency reviewer package |
| `docs/evaluation/g4-preflight.md` | G4 skill validator results, corpus integrity, threshold record and exact blocker/procedure |
| `docs/evaluation/external-dependency-intake.md` | Precise intake package/checklist for consuming-application evidence, human/external reviewers, and G4 frozen subject harness/model configuration |
| `docs/evaluation/g3-evidence/runtime-2027-01-01/run1/*` | Retained fresh runtime matrix output (15 files) |
| `docs/evaluation/g3-evidence/runtime-2027-01-01/run2/*` | Retained second consecutive runtime matrix output (15 files) |
| `docs/evaluation/g3-evidence/tdd-red-security-controls.log` | Retained TDD red-phase failure output before implementation |
| `docs/evaluation/g3-evidence/security-advisory-check.txt` | Authoritative advisory HTTP check record |
| `docs/evaluation/g4-evidence/skills-ref-validation.txt` | Raw official skills-ref validation output for all 28 skills |
| `docs/evaluation/g4-evidence/skill-validation-results.csv` | Per-skill validator command/exit/result/package checksum table |
| `evaluation/ruby-runtime-compatibility/security_controls_smoke.rb` | Added reference security regression controls/tests for SEC-02/03/07/08 |
| `evaluation/ruby-runtime-compatibility/run_runtime_matrix.sh` | Added bounded per-suite timeout with fail-closed exit 124 evidence |
| `evaluation/ruby-runtime-compatibility/tests/test_runtime_matrix_runner.py` | Added timeout and invalid-timeout regression tests (now 11 runner tests) |
| `evaluation/ruby-runtime-compatibility/residual_risk_register.csv` | Reconciled SEC-01–SEC-11 active statuses/evidence |
| `evaluation/ruby-runtime-compatibility/security_controls_register.csv` | Updated current control evidence and cross-version disposition |
| `README.md` | Reconcile active G3/G4 status notes with current revalidation and official skill-validator evidence; statuses remain conditional/open |
| `evaluation/agent-skills/task-benchmark/local_execution_todos.csv` | Mark official skills-ref validation todo `PASS` with retained validator evidence; agent-harness todos remain `NOT_RUN` |
| `evaluation/ruby-runtime-compatibility/package_manifest.csv` | Regenerated active 10-entry manifest for changed active files |
| `SHA256SUMS` | Regenerated root manifest after all G3/G4 evidence/doc changes |

## Commands and evidence log

| Phase | Command | Exit | Retained result |
|---|---|---|---|
| Baseline | `python3 evaluation/source-completeness/validate_registers.py` | 0 | PASS counts as above |
| Baseline | `PYTHONDONTWRITEBYTECODE=1 bash scripts/verify.sh` | 0 | all checks passed |
| G3 preflight | `ruby-4.0.10 -v` / `ruby-4.1.0 -v` | 0 | versions and platform recorded above |
| G3 advisory | `curl -L --max-time 20 .../2026/11/18/ruby-4-0-10-released/` | 0 / HTTP 200 | `docs/evaluation/g3-evidence/security-advisory-check.txt` |
| G3 TDD red | Ruby 4.1.0 `security_controls_smoke.rb` after adding original 10 tests before implementation | 1 (expected red) | `docs/evaluation/g3-evidence/tdd-red-security-controls.log` (40 runs, 46 assertions, 1 failure, 9 errors; follow-up env/KILL tests covered by green evidence) |
| G3 TDD green | Ruby 4.0.10 `security_controls_smoke.rb` | 0 | 42 runs, 69 assertions, 0 failures/errors/skips |
| G3 TDD green | Ruby 4.1.0 `security_controls_smoke.rb` | 0 | 42 runs, 69 assertions, 0 failures/errors/skips |
| G3 runner red | `test_suite_timeout_fails_closed_and_records_exit_124` before runner change | 1 (expected red) | runner returned 0 instead of timeout FAIL |
| G3 runner green | `PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s evaluation/ruby-runtime-compatibility/tests -v` | 0 | 11 tests OK |
| G3 runtime run 1 | `PASS7E4_OUTPUT_DIR=docs/evaluation/g3-evidence/runtime-2027-01-01/run1 ... bash evaluation/ruby-runtime-compatibility/run_runtime_matrix.sh` | 0 | 12/12 PASS; 197 runs/440 assertions per runtime; 1 `ri` skip per runtime; 6 logs x 2 + summaries |
| G3 runtime run 2 | same command with `run2` | 0 | identical 12/12 PASS result; 197/440 per runtime; 1 skip per runtime |
| G4 skill validation | `npx --yes skills-ref@0.1.5 --version` + 28 `validate` invocations | 0 | 28/28 PASS; `docs/evaluation/g4-evidence/skills-ref-validation.txt`; per-skill CSV |
| G4 corpus check | Python CSV count on plan/corpus/coverage | 0 | 244 plan rows all `NOT_RUN`; 56 activation; 48 scenarios; 25 failure codes; 28 coverage |
| Manifest regeneration | `python3 scripts/update_checksums.py` | 0 | report 219 entries unchanged (`5d28572f...`); root 678 entries regenerated and verified by `sha256sum -c SHA256SUMS` |
| Final validator | `python3 evaluation/source-completeness/validate_registers.py` | 0 | PASS (counts unchanged) |
| Final repository verification | `PYTHONDONTWRITEBYTECODE=1 bash scripts/verify.sh` | 0 | All checks passed: 10 bundle entries, 47 IDs, 77 links/136 files, 15+11+23 tests, 28 skills, 5 guides, shell syntax |
| Final manifests | `sha256sum -c SHA256SUMS`; `(cd evaluation/history/pass7e4/report && sha256sum -c SHA256SUMS)` | 0 | root 678/678; report 219/219 unchanged hash `5d28572f...` |
| Final diff check | `git -c core.whitespace=cr-at-eol diff --check` | 0 | clean; default `git diff --check` flags CRLF lines in active CRLF registers as trailing whitespace, expected under repository line-ending policy |

## External dependencies and manual actions

1. **Consuming application repositories** for SEC-02 deployment mount/race evidence, SEC-04 real authorization, SEC-05 logger/APM/HTTP redaction, SEC-09 consumer lockfile/native-extension builds, SEC-11 consumer code-site scan. Do not claim closed from repository fixtures.
2. **Independent human/external G3 review** of risk register, implementation diff, regression tests, runtime records, historical preservation, limitations and decision. Not obtained; G3 remains conditional.
3. **G4 subject-agent evaluation harness/model/version**, synthetic repository snapshots, tool permissions, budgets and human adjudication environment. Not supplied; all 244 cases remain `NOT_RUN`.
4. **Independent reviewer for G4** after real evaluation; cannot be fabricated.

## Next executable action

No further repository-controlled G3/G4 implementation work remains without external inputs. Preserve the current working tree and HEAD; do not stage/commit/push merely because verification passed. Hand off `docs/evaluation/external-dependency-intake.md` and `docs/evaluation/g3-reviewer-package.md` for owner-supplied consuming-application evidence, independent human/external reviewers, and G4 subject harness/model configuration. If all inputs arrive, record intake and execute only the authorized next phase; until then retain G3 conditional / G4 open statuses and do not promote the 28 skills.
