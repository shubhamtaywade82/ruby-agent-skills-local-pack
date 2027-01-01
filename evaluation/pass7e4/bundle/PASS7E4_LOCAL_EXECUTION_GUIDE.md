# Pass 7E4 — Local G3 Execution Handoff

This package separates work that needs a Ruby runtime from work completed in the knowledge project. **No Ruby 4.0.10 or 4.1.0 tests were executed while producing this package.**

## Purpose

Run the existing six deterministic suites on the two approved MRI targets:

- MRI Ruby 4.0.10
- MRI Ruby 4.1.0

The runner checks exact `RUBY_VERSION`, invokes each suite as a separate process, captures one log per runtime/suite, and emits CSV and JSON results. Missing runtimes are reported as `BLOCKED`, not `PASS`.

## Platform boundary

The first certification environment is Linux x86_64. Windows users should use WSL2 Ubuntu for this first pass. Native Windows and macOS support require separate platform validation and are not implied by this Ruby-version matrix.

## Files

- `run_pass7e4_matrix.sh` — unified exact-version runner.
- `pass7c3_p0_security_runtime_smoke.rb`
- `pass7c4_p1_core_object_smoke.rb`
- `pass7c5_p1_call_data_io_runtime_smoke.rb`
- `pass7c6_quality_tooling_smoke.rb`
- `pass7e2_g3_contract_suite.rb`
- `pass7e3_security_production_smoke.rb`
- `pass7e4_runtime_support_matrix.csv`
- `pass7e4_test_suite_inventory.csv`
- `pass7e4_local_execution_todo.csv`

## Provision the target runtimes

Use your approved local Ruby installation method. For rbenv with a current ruby-build plugin:

```bash
rbenv install 4.0.10
rbenv install 4.1.0
```

Verify each runtime independently:

```bash
RBENV_VERSION=4.0.10 rbenv exec ruby -v
RBENV_VERSION=4.1.0 rbenv exec ruby -v
```

Use official Ruby release sources and verify published checksums. Do not use untrusted precompiled binaries. The project does not require JRuby or TruffleRuby for this certification cycle.

## Run

`PASS7E4_OUTPUT_DIR` is required. Point it at a new (or empty) directory outside existing evidence; the runner exits with status `64` when it is unset or empty and status `73` when the destination is unsafe or non-empty.

```bash
PASS7E4_OUTPUT_DIR="${TMPDIR:-/tmp}/pass7e4-results-$(date -u +%Y%m%dT%H%M%SZ)" \
RUBY_4010_BIN="$(RBENV_VERSION=4.0.10 rbenv which ruby)" \
RUBY_410_BIN="$(RBENV_VERSION=4.1.0 rbenv which ruby)" \
./run_pass7e4_matrix.sh
```

Alternatively, set those variables to absolute executable paths. Do not pass shell fragments or wrapper expressions as values.

The runner executes six suites for each runtime (12 executions total). Expected historical totals per complete runtime, based on the recorded suite summaries, are 185 runs and 410 assertions. Treat the actual log totals as authoritative if a suite changes.

## Result semantics

- `PASS`: the exact runtime was detected and that suite exited successfully.
- `FAIL`: the exact runtime executed and the suite failed or runtime version mismatched.
- `BLOCKED`: the required exact runtime executable was unavailable.
- `NOT_RUN`: no execution was attempted.

A complete green matrix is necessary but not sufficient for G3. Review security residuals, dependency builds and application-specific integration controls before claiming technical certification.

## Return evidence

Provide:

1. `$PASS7E4_OUTPUT_DIR/runtime_results.csv`
2. `$PASS7E4_OUTPUT_DIR/summary.txt` and `summary.json`
3. All per-suite logs
4. `ruby -v`, `ruby -e 'puts RUBY_PLATFORM'`, OS and architecture
5. Dependency lockfile digest and consuming repository commit SHA, if applicable
6. Any failures, skips, blocks or `NOT_APPLICABLE` decisions with rationale

Do not edit test expectations merely to obtain a green result. A failing assertion is a compatibility finding to investigate.
