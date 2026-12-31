# 168. Pass 7E4 — Deterministic G3 acceptance suite and user-local execution handoff

**Status:** The G3 verification work has been reorganized so that runtime-dependent checks are explicitly deferred to the user's local machine. This pass prepares the reproducible execution bundle, test inventory, exact-runtime runner, result semantics and local TODO register. It does not attempt to provision or execute MRI Ruby 4.0.10 or 4.1.0 in this workspace.

## 168.1 User-approved execution boundary

The user approved keeping anything requiring runtime installation, code execution, integration testing or environment-dependent verification as a local TODO. This is now the project-wide operating rule:

- Do not repeatedly attempt unavailable target runtimes in this workspace.
- Do not mark an unexecuted check as passed.
- Prepare runnable scripts, commands, expected outcomes and result schemas here.
- Continue all static work that can be completed independently.
- The user runs local TODOs and returns result artifacts for review.
- G3 remains open until the exact required evidence is received and adjudicated.

Statuses are: `PASS`, `FAIL`, `BLOCKED`, `NOT_RUN`, `NOT_APPLICABLE`, and `KNOWN_LIMITATION`. A `KNOWN_LIMITATION` is an accepted scope/evidence boundary, not a successful verification.

## 168.2 Unified deterministic test suite inventory

The existing suites are combined into one exact-runtime execution package:

| Suite | Source file | Historical runs | Historical assertions |
|---|---|---:|---:|
| P0 security/runtime | `pass7c3_p0_security_runtime_smoke.rb` | 30 | 49 |
| P1 Core/Object | `pass7c4_p1_core_object_smoke.rb` | 38 | 80 |
| P1 Callable/Data/IO/Runtime | `pass7c5_p1_call_data_io_runtime_smoke.rb` | 41 | 104 |
| P2 Quality/Tooling | `pass7c6_quality_tooling_smoke.rb` | 14 | 57 |
| G3 cross-version contract | `pass7e2_g3_contract_suite.rb` | 32 | 75 |
| Security/production controls | `pass7e3_security_production_smoke.rb` | 30 | 45 |
| **Total per runtime** | **6 suites** | **185** | **410** |

The total is a planning baseline from recorded suite summaries. The local execution output is authoritative if tests change. The suite set is deterministic smoke/contract coverage, not exhaustive proof of all prose claims or all 47 rules.

## 168.3 Exact-runtime runner and result semantics

`run_pass7e4_matrix.sh` invokes all six suites independently on MRI 4.0.10 and MRI 4.1.0. It validates exact `RUBY_VERSION`, captures one log per runtime/suite, and emits:
- `runtime_results.csv`
- `summary.txt`
- `summary.json`
- one `.log` file per suite and runtime

Missing binaries produce `BLOCKED`. A version mismatch or failed test produces `FAIL`. The runner does not convert missing runtimes into skips or passes.

The initial platform scope is Linux x86_64; Windows users should use WSL2 Ubuntu for this first certification cycle. Native Windows, macOS, JRuby and TruffleRuby remain outside this first matrix unless later approved.

## 168.4 Local execution TODO register

The detailed CSV contains eight local tasks:
1. Provision MRI 4.0.10 from an official source and verify its checksum.
2. Provision MRI 4.1.0 from an official source and verify its checksum.
3. Verify Minitest availability on both runtimes and record its version.
4. Execute the 12 runtime/suite combinations.
5. Review compatibility deltas and every failure/skip.
6. Run dependency lockfile and native-extension build checks where relevant.
7. Run application-specific integration/security checks in the consuming repository.
8. Return result CSV, logs, runtime/platform data and repository/lockfile identity for adjudication.

No runtime installation or Ruby test execution was performed during this pass.

## 168.5 Static completion versus execution completion

This project now has two distinct work queues:

**Can be completed here without Ruby execution**
- Security threat-model and control mapping.
- Rule-to-test traceability and acceptance criteria.
- Skill package architecture and skill templates.
- Skill trigger/boundary taxonomy.
- Static metadata, documentation and link checks.
- Local runner, TODO register and result schema.
- G4 evaluation rubric, benchmark scenarios and scoring policy.

**Must be executed by the user or a suitable CI environment**
- MRI 4.0.10 and 4.1.0 test matrix.
- Bundler installs and native-extension builds on those runtimes.
- Filesystem race/platform tests and process timeout/cancellation tests.
- Application-specific authorization, logging/APM and integration security tests.
- Skill invocation and coding-agent acceptance evaluations in the actual target harness.

## 168.6 G3 exit criteria

G3 remains `OPEN`. It can pass only when both required MRI versions execute the suite successfully, all P0/P1 security residuals have accepted evidence or explicit approved limitations, dependencies build in the declared platform, and all failures/skips are adjudicated. The local result bundle must be reproducible by a second run.

## 168.7 Pass result and next work

**Completed:** A unified exact-runtime runner, six-suite inventory, platform boundary, result schema and eight-item local execution TODO register have been prepared. Runtime-dependent tasks are now intentionally deferred to the user's machine.

**Next non-runtime work:** Pass 8A — atomic Ruby skill package architecture and authoring specification. This can proceed without waiting for G3 execution, provided every skill is labelled `DRAFT / NOT TECHNICALLY CERTIFIED` until G3 evidence is returned.
