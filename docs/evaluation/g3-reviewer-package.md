# G3 Technical Risk Reconciliation and Reviewer Package

- **Date:** 2027-01-01
- **Repository baseline:** `db54bc93739aed2497254b47a1c854210d7145ae` (pre-G3/G4 working changes begin here; no commit/stage/push performed)
- **Current implementation evidence:** `docs/evaluation/g3-evidence/runtime-2027-01-01/run1/`, `run2/`
- **Certification status:** **G3 remains `CONDITIONALLY_CERTIFIED_WITH_EXPLICIT_RESTRICTIONS`**; independent human/external review is still required. This package prepares that review; it does not self-approve G3.

## 1. Risk register reconciliation (SEC-01 through SEC-11)

Active registers updated: `evaluation/ruby-runtime-compatibility/residual_risk_register.csv` and `security_controls_register.csv`. Historical `evaluation/history/pass7e4/report/{certification_decision.md,security_residuals.md}` remain byte-identical historical evidence; the reconciliation below records the current active disposition without rewriting history.

| Risk | Historical discrepancy / state | Current disposition | Evidence / remaining boundary |
|---|---|---|---|
| SEC-01 | Register had `OPEN_G3`; historical certification decision used `MITIGATED_FOR_TEST_MATRIX` | `MITIGATED_FOR_TARGET_MATRIX_3_3_8_EXCLUDED` | Re-verified official 2026-11-18 advisory URL (HTTP 200; patched releases include 4.0.10/3.4.13/3.3.14) and inventory record; current matrix ran on MRI 4.0.10/4.1.0 only; 3.3.8 excluded from security baseline; no exploit PoCs |
| SEC-02 | `OPEN` | `PARTIAL_REPOSITORY_CONTROLS_TESTED_DEPLOYMENT_EVIDENCE_OPEN` | Added `AtomicFileBoundary` regression tests using exclusive create (`O_EXCL`/`O_NOFOLLOW` where available), symlink refusal and resolved-parent containment, passing on both target runtimes; actual deployment mount/permission race testing remains external |
| SEC-03 | `OPEN` | `MITIGATED_REFERENCE_AND_RUNNER_CONTROLS_APPLICATION_EVIDENCE_OPEN` | Added `BoundedCommand` tests for timeout, TERM/KILL process-group escalation/reap, output limit and environment control; updated runtime runner to enforce `PASS7E4_SUITE_TIMEOUT_SECONDS` per suite before output handling and record timeout as FAIL exit 124; regression tests pass; consuming-application wrapper review remains external |
| SEC-04 | `OPEN` | `OPEN_EXTERNAL_APPLICATION_DEPENDENCY` | No consuming application repository supplied; only reference dispatcher/visibility fixtures tested. Required: principal/ownership/action-policy denial evidence in a consumer app |
| SEC-05 | `OPEN` | `OPEN_EXTERNAL_APPLICATION_DEPENDENCY` | Key-based `LogRedaction` fixture only; no real structured logger, exception serializer, APM or HTTP logging integration supplied |
| SEC-06 | `OPEN_G3` | `PARTIAL_TARGET_RUNTIME_CONTROLS_TESTED_APPLICATION_SCHEMA_OPEN` | `JsonBoundary` size/nesting/create_additions and YAML safe-load alias/object-tag tests pass on both target runtimes; consuming-application schema/adversarial corpora remain open |
| SEC-07 | `OPEN_G3` | `PARTIAL_TARGET_RUNTIME_CONTROLS_TESTED_APPLICATION_PATTERN_REVIEW_OPEN` | `TextBoundary` input/encoding and new pattern-byte limit tests pass on patched target runtimes; no hostile ReDoS/exploit payloads were executed; application regex review remains external |
| SEC-08 | `OPEN` | `PARTIAL_REFERENCE_CONTROLS_TESTED_APPLICATION_SUPERVISION_OPEN` | Added `WorkerSupervisor` regression tests for error propagation and shutdown join; existing mutex/queue/fiber/exception tests pass on both target runtimes; application supervision/cancellation and Ractor deployment not supplied |
| SEC-09 | `OPEN_G3` | `OPEN_EXTERNAL_APPLICATION_DEPENDENCY` | Current six-suite matrix passes on both target runtimes; no consuming application lockfile or native-extension project supplied for locked install/build |
| SEC-10 | `KNOWN_SCOPE_LIMITATION` | `KNOWN_SCOPE_LIMITATION` | Linux x86_64 WSL2 only; no native Windows/macOS environment; no native platform claim |
| SEC-11 | `KNOWN_SCOPE_LIMITATION` | `KNOWN_SCOPE_LIMITATION` | No consuming application repository; repository contains a synthetic Rails architecture sample only; no consumer code-site scan performed |

`SEC-12` and `SEC-13` historical entries remain closed as recorded; no regression observed.

## 2. Remediation and TDD evidence

1. **Red phase recorded:** the original batch of 10 new regression tests was added to `evaluation/ruby-runtime-compatibility/security_controls_smoke.rb` before implementation and failed (missing `AtomicFileBoundary`/`BoundedCommand`/`WorkerSupervisor`, and oversized-pattern test expected `RejectedInput` but nothing raised). Output retained at `docs/evaluation/g3-evidence/tdd-red-security-controls.log` (40 runs / 46 assertions / 1 failure / 9 errors). Two additional follow-up tests (environment control and TERM-ignoring KILL escalation) were added after the first review and are covered by the retained green runtime logs; the suite is now 42 runs / 69 assertions.
2. **Green implementation:**
   - Added `AtomicFileBoundary` (exclusive create/no-follow, resolved-parent containment) for race-resistant file creation reference coverage.
   - Added `BoundedCommand` (timeout, process-group termination and reaping, output cap, controlled environment) and `CommandTimeout`/`OutputLimitExceeded`.
   - Added `WorkerSupervisor` (bounded shutdown join and worker exception surfacing).
   - Added `TextBoundary::MAX_PATTERN_BYTES` limit.
   - Updated `run_runtime_matrix.sh` with validated `PASS7E4_SUITE_TIMEOUT_SECONDS` (default 120) and `timeout --signal=TERM --kill-after=5` wrapping each suite; timeout records `FAIL` exit 124 and preserves log evidence.
3. **Additional regression tests:** `test_runtime_matrix_runner.py::test_suite_timeout_fails_closed_and_records_exit_124` was added first (failed before runner change), then passed after runner update; `test_invalid_timeout_exits_64_without_creating_output` verifies invalid timeout exits 64 before output creation. Runner test suite now has 11 tests.
4. **Target runtime green evidence:** `security_controls_smoke.rb` passes on both MRI 4.0.10 and 4.1.0 with 42 runs / 69 assertions / 0 failures / 0 errors / 0 skips; complete six-suite matrix results are in Section 3.

## 3. Current runtime/platform matrix

| Runtime | Platform | Runs (per complete six-suite runtime) | Assertions | Failures | Errors | Skips |
|---|---|---:|---:|---:|---:|---:|
| MRI Ruby 4.0.10 (`ruby 4.0.10 (2026-11-19 revision a704b7cd95) +PRISM [x86_64-linux]`) | Linux x86_64, WSL2 Ubuntu 22.04.5 LTS | 197 | 440 | 0 | 0 | 1 (`ri` docs absent under `--disable-install-doc`) |
| MRI Ruby 4.1.0 (`ruby 4.1.0 (2026-12-25 revision 149c31e378) +PRISM [x86_64-linux]`) | Linux x86_64, WSL2 Ubuntu 22.04.5 LTS | 197 | 440 | 0 | 0 | 1 (`ri` docs absent under `--disable-install-doc`) |

- **Two consecutive current runs:** `run1` and `run2` both report 12/12 PASS (6 suites × 2 runtimes) with `G3_MATRIX=RUNTIME_SUITE_PASS_REQUIRES_REVIEW`; runner exit 0 both times.
- **Per-suite counts (each runtime):** `security_runtime_smoke.rb` 30 runs/49 assertions; `core_object_semantics_smoke.rb` 38/81; `callables_data_io_smoke.rb` 41/105; `quality_tooling_smoke.rb` 14/57 + 1 skip; `cross_version_contracts.rb` 32/79; `security_controls_smoke.rb` 42/69.
- **Evidence:** `docs/evaluation/g3-evidence/runtime-2027-01-01/run1/{runtime_results.csv,summary.txt,summary.json,*.log}` and matching `run2/` files; logs retain actual Minitest output. The runner summary includes per-runtime/suite PASS rows and no runtime was inferred from declarations.
- **Not claimed:** native Windows, macOS, JRuby, TruffleRuby; no exploit payload execution; no consuming-application runtime tests.

## 4. Consuming-application evidence search and external dependencies

Read-only workspace inspection found local projects with Gemfiles (`agent-harnesses/agentic-tui/rails_app`, `agentic-rails-pack`, `agent-skills/ruby-stack-governance`, `shared-libraries/contractful`, trading/other repos) but none is designated or configured as the consuming application for this certification scope; no deployment mount, APM/logging integration, or consumer lockfile evidence was supplied for this task. The repository's `samples/ruby-rails-architecture-sample` is a synthetic sample fixture, not a production consumer. No other repository was modified.

Required external evidence before G3 can be unconditional:
1. Consumer application authorization tests (principal/ownership/action policy/denial) for SEC-04.
2. Real logger/exception/APM/HTTP redaction tests for SEC-05.
3. Consumer lockfile install and native-extension builds on both target runtimes for SEC-09.
4. Deployment mount/permission race tests for SEC-02.
5. Consumer code-site scan for SEC-11.
6. Independent human/external review of this package, implementation diff, retained evidence, and residual limitations. A local AI/subagent review can document findings but cannot substitute for the required human/external sign-off.

## 5. Reviewer checklist

- Inspect the active-register diff: `evaluation/ruby-runtime-compatibility/{residual_risk_register.csv,security_controls_register.csv,run_runtime_matrix.sh,security_controls_smoke.rb}` and test diff `evaluation/ruby-runtime-compatibility/tests/test_runtime_matrix_runner.py`.
- Inspect retained evidence under `docs/evaluation/g3-evidence/` and verify hashes against root/manifest records.
- Confirm historical `evaluation/history/pass7e4/report/` and `evaluation/history/pass7e4/supplemental/` bytes were not modified.
- Re-run `PYTHONDONTWRITEBYTECODE=1 bash scripts/verify.sh` and, on the target runtimes, the six-suite matrix to a fresh output directory.
- Verify no claim of G3 full certification is made without the external items in Section 4.
