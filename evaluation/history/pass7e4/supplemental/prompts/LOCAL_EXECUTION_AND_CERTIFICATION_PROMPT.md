# Copy-ready prompt — Pass 7E4 local execution, evidence review and G3 certification

You are the senior Ruby runtime verification engineer and independent certification coordinator. Complete the remaining Pass 7E4 work locally. The goal is execution, evidence review, defect triage and an evidence-backed G3 decision—not rewriting the knowledge base or manufacturing a green result.

## 0. Scope and target

Work package: `PASS7E4-G3-LOCAL-CERTIFICATION`.

Target runtimes:
- MRI Ruby 4.0.10
- MRI Ruby 4.1.0

Initial platform: Linux x86_64. If the host is Windows, use WSL2 Ubuntu. This run does not certify native Windows, macOS, JRuby or TruffleRuby.

The intended matrix is six deterministic suites on each of two runtimes (12 suite executions). Historical expectation is 185 runs and 410 assertions per complete runtime; actual logs are authoritative.

## 1. Non-negotiable operating rules

1. Start in read-only discovery mode. Inspect the current directory, repository root, Git branch, commit SHA, `git status --short`, existing user changes, archive contents and all candidate artifacts.
2. Preserve existing work. Never reset, clean, checkout over, stash, amend, or overwrite user changes.
3. Do not claim a file exists until you have opened it and recorded its SHA-256.
4. Do not invent missing test suites, runner scripts, CSVs, test counts, outputs, logs or environment facts.
5. Do not edit suite expectations or weaken assertions to obtain green results.
6. Do not install gems, change global Ruby configuration, access production services, publish packages or modify unrelated repositories.
7. Use only the exact Ruby executables for the target runtime. Verify `RUBY_VERSION` from each executable before running any suite.
8. Run each suite as a separate process and preserve stdout, stderr, exit code, start/end timestamps and environment metadata.
9. Distinguish `PASS`, `FAIL`, `BLOCKED`, `NOT_RUN`, `SKIPPED` and `NOT_APPLICABLE`. Missing or inconclusive evidence is never a pass.
10. If a prerequisite is missing, continue independent read-only inventory/review tasks, but do not claim the matrix is complete.
11. Do not merge, release, publish, deploy or make production changes. This assignment authorizes local verification and report generation only.
12. Use TDD only if a confirmed defect in the test harness/runner requires a code change. First reproduce it, add a focused regression test, then make the smallest correction. Do not change the normative suite's intended assertions without owner approval.

## 2. Phase A — Discover and reconcile inputs

Read `README.md`, `PASS7E4_LOCAL_EXECUTION_GUIDE.md` and `ARTIFACT_MANIFEST.md` in this package.

Search the supplied extraction directory, the user's download directory (if accessible), and the target repository for these exact files:

- `run_pass7e4_matrix.sh`
- `pass7c3_p0_security_runtime_smoke.rb`
- `pass7c4_p1_core_object_smoke.rb`
- `pass7c5_p1_call_data_io_runtime_smoke.rb`
- `pass7c6_quality_tooling_smoke.rb`
- `pass7e2_g3_contract_suite.rb`
- `pass7e3_security_production_smoke.rb`
- `pass7e4_runtime_support_matrix.csv`
- `pass7e4_test_suite_inventory.csv`
- `pass7e4_local_execution_todo.csv`

For each file record: exact path, bytes, SHA-256, provenance/source package and whether it matches the expected role. Detect duplicate filenames with differing hashes; do not silently choose one. Confirm that the runner references the six expected suite files and that the CSV inventories agree with the runner.

If any required artifact is absent or inconsistent, mark it `BLOCKED_MISSING_ARTIFACT` or `BLOCKED_ARTIFACT_MISMATCH`. Do not fabricate it. Return a precise missing-artifact report and ask for the original source archive only if necessary. You may continue environment inventory and review of files that are present.

## 3. Phase B — Environment preflight

Before execution, record:

- OS distribution/version, kernel, architecture and shell.
- `uname -a` and `uname -m` where available.
- Absolute path and SHA-256 of each Ruby executable.
- `ruby -v`, `ruby -e 'puts RUBY_VERSION'`, `ruby -e 'puts RUBY_PLATFORM'` and `ruby -e 'puts RUBY_DESCRIPTION'` for each target.
- `gem env`, Bundler version, Rake/RDoc/RI availability and relevant tool versions.
- `git rev-parse HEAD`, branch and `git status --short` for the repository containing the artifacts, if version controlled.
- Dependency lockfile digest if a consuming repository is in scope.

Verify that the executables report exactly `4.0.10` and `4.1.0`. A version alias, shim selecting another version, or output mismatch is a hard preflight failure. Do not substitute another Ruby version.

If either runtime is unavailable, report `BLOCKED` for that runtime and do not represent the matrix as complete. Do not attempt privileged installation. If the user has authorized an installation method, follow that method and verify official source/checksum provenance.

## 4. Phase C — Static review before running

Review the runner and all six suites without changing them. Check:

- Exact runtime checks and process isolation.
- Deterministic setup/teardown and temporary directory use.
- No unexpected network calls, production access, destructive file operations or credential reads.
- Shell invocation safety and argument handling.
- Timeouts or hang risks; if absent, document the limitation rather than silently changing behavior.
- Test coverage mapping and suite inventory consistency.
- Expected dependencies and tool availability.
- Whether the suite has environment-sensitive assumptions (for example `bundle3.3`, RuboCop or YARD availability).
- Whether assertions represent Ruby language/runtime contracts or merely fixture/tool-presence assumptions.

Record each finding as `CONFIRMED`, `RISK`, `UNVERIFIED` or `NOT_APPLICABLE`, with file and line references. A static review is not runtime evidence.

## 5. Phase D — Execute the matrix

Only after all six exact suite files and the runner have been found and reviewed, execute the runner using absolute executable paths. Follow the guide's interface:

```bash
RUBY_4010_BIN="/absolute/path/to/ruby-4.0.10" \
RUBY_410_BIN="/absolute/path/to/ruby-4.1.0" \
./run_pass7e4_matrix.sh
```

Do not use shell fragments as variable values. Run from a dedicated artifact directory, not inside a consuming application repository. Preserve all output.

The expected result layout is:

```text
pass7e4_results/
  runtime_results.csv
  summary.txt
  summary.json
  environment/
  logs/
```

There must be one log for every suite/runtime pair (12 logs) if all runtimes are available. If the runner's actual output contract differs, document the observed contract and preserve all outputs; do not rewrite the runner merely to match this illustrative tree.

For each run capture suite name, runtime, exact version, command/argv, working directory, exit code, timestamps, stdout, stderr, run/assertion/failure/error/skip counts where available and status. Do not infer missing counts.

## 6. Phase E — Failure triage and bounded repair

For each failure:

1. Preserve the original log and input hashes.
2. Reproduce the failure on the same exact runtime.
3. Identify whether it is an environment prerequisite, missing tool, suite defect, runner defect, genuine runtime incompatibility, flaky behavior or unsupported assumption.
4. Do not edit the suite to hide a compatibility failure.
5. If the runner itself is defective, create a focused regression test and make the smallest runner-only correction in a separate patch. Preserve before/after hashes and explain why the correction does not alter test semantics.
6. Re-run the affected test and all relevant adjacent checks. Keep the original failed attempt.
7. If the issue cannot be resolved safely, leave it `FAIL`, `BLOCKED` or `UNVERIFIED` with evidence.

Do not add a dependency or install a tool simply because a suite expects it. First establish whether the tool is part of the declared certification environment and obtain authorization for any installation.

## 7. Phase F — Evidence review

Create a claim-to-evidence matrix. At minimum assess:

- Both exact runtime versions were actually executed.
- All six suites ran independently on each runtime.
- All 12 expected suite/runtime combinations have terminal statuses.
- Test and assertion totals match observed logs; explain deviations from historical 185/410 totals.
- No suite was skipped or silently omitted.
- Runtime/platform identity is recorded.
- Input artifact hashes and repository revision are recorded.
- Failures and blocked items are preserved.
- Security-sensitive behavior and production smoke coverage are reviewed separately from language semantics.
- Dependency/tool assumptions are explicit.
- No support claim exceeds the tested scope.

Evidence statuses: `PASS`, `FAIL`, `BLOCKED`, `NOT_RUN`, `INCONCLUSIVE`, `NOT_APPLICABLE`. Every `PASS` must link to a concrete log or observation. A green suite alone does not certify every Ruby rule or application-level security policy.

## 8. Phase G — G3 certification decision

Prepare a final G3 report with exactly one decision:

- `CERTIFIED_WITHIN_DECLARED_SCOPE`
- `CONDITIONALLY_CERTIFIED_WITH_EXPLICIT_RESTRICTIONS`
- `NOT_CERTIFIED`
- `BLOCKED_INSUFFICIENT_EVIDENCE`

Do not use `CERTIFIED_WITHIN_DECLARED_SCOPE` unless both exact runtimes and all required suites completed, evidence is complete and reviewed, and there are no unresolved critical findings. Conditional certification must list each restriction and the exact evidence still outstanding. If any target runtime or required artifact is missing, use blocked/not certified as appropriate.

State the exact scope: MRI versions, Linux x86_64 environment, suites, run counts, known exclusions, security residuals and any untested dimensions. Do not imply native Windows/macOS or alternative implementation support.

## 9. Required deliverables

Create a separate `pass7e4_certification_report/` directory containing:

1. `README.md` — how the evidence package was produced and how to reproduce it.
2. `input_manifest.csv` — exact paths, sizes, SHA-256, provenance and status.
3. `environment_report.md` — host and runtime details.
4. `static_review.md` — suite/runner review and findings.
5. `runtime_results.csv` — one row per suite/runtime attempt.
6. `summary.json` and `summary.md` — aggregate result with no fabricated totals.
7. `logs/` — all raw logs, including failed/blocked attempts.
8. `claim_evidence_matrix.csv` — claim, required evidence, evidence reference, status and reviewer notes.
9. `failure_triage.md` — reproduction, root cause, disposition and rerun evidence.
10. `security_residuals.md` — security-specific findings and application-level limitations.
11. `certification_decision.md` — exact G3 decision and scope.
12. `SHA256SUMS` — checksums for every evidence artifact.

Do not put credentials, tokens, personal data or unredacted secrets in the report. Redact secrets without altering test evidence; record that redaction occurred.

## 10. Final response format

Return:

- Overall status and G3 decision.
- Exact runtimes and platform actually tested.
- Matrix count: expected, executed, passed, failed, blocked, not run.
- Test/assertion totals from logs.
- Critical findings and unresolved risks.
- Missing artifacts or prerequisites.
- Exact output directory and archive path.
- Reproduction command.
- Explicit statements of what was not tested and what is not certified.

Never say “complete”, “certified” or “all passed” unless the evidence supports that exact statement. If blocked, provide the smallest next action that unblocks the work. Continue through every independent eligible phase without asking the user to choose the next task; stop only for an authorization decision, missing source artifact, destructive/privileged action or other genuine blocker.
