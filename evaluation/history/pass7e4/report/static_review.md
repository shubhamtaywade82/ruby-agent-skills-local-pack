# Static Review — Pass 7E4 Runner and Six Suites

Reviewed read-only prior to execution against the pre-fix baseline. Source directory: `evaluation/pass7e4/bundle/` (manifest-listed files verified against `pass7e4_package_manifest.csv` at review time). This document records the pre-fix findings; the approved fixes listed in `certification_decision.md` were applied to the canonical bundle afterward and verified by the final matrix. See the remediation-status section below.

> A static review is not runtime evidence. Findings below are classified as `CONFIRMED`, `RISK`, `UNVERIFIED`, or `NOT_APPLICABLE`.

## Summary of Findings

| ID | File & Line | Classification | Finding |
|---|---|---|---|
| SR-01 | `run_pass7e4_matrix.sh:6-10` | `CONFIRMED` | Uses `PASS7E4_OUTPUT_DIR` override cleanly; writes CSV, TXT, JSON, and 12 per-suite logs without mutating source files. |
| SR-02 | `run_pass7e4_matrix.sh:50-65` | `CONFIRMED` | Verifies exact `RUBY_VERSION` via `"$binary" -e 'print RUBY_VERSION'`; missing executable emits `BLOCKED` (exit 2), mismatch or suite failure emits `FAIL` (exit 1). |
| SR-03 | `run_pass7e4_matrix.sh:68-73` | `RISK` | Invokes `"$binary" "$HERE/$suite"` inheriting caller `PATH`, `GEM_HOME`, and `GEM_PATH`. On multi-Ruby hosts (e.g., RVM), calling `/path/to/ruby-4.0.10/bin/ruby` without isolating gem env lets another Ruby's gemset shadow stdlib/default gems (observed live with `json 3.2.0` vs default `2.18.3`, and `rubocop` presence). |
| SR-04 | `run_pass7e4_matrix.sh:70` | `RISK` | No per-suite execution timeout / hang guard (`timeout` not used). Acceptable for bounded local smoke tests, but a hung subprocess would block the matrix indefinitely. |
| SR-05 | `run_pass7e4_matrix.sh:104-120` | `RISK` | `summary.json` omits per-suite run/assertion/failure/error/skip counts, timestamps, command argv, and working directory; only `counts_by_status` is emitted. Supplemented by `evaluation/pass7e4/report/runtime_results.csv`. |
| SR-06 | `pass7c6_quality_tooling_smoke.rb:154,161,164,177` | `CONFIRMED` | Hardcodes Debian 3.3-specific executable name `'bundle3.3'` instead of `'bundle'` or `File.join(RbConfig::CONFIG['bindir'], 'bundle')`. Also invokes bare `'ruby'`, `'rake'`, `'rdoc'`, `'irb'`, `'gem'`, `'ri'` via `PATH` rather than `RbConfig.ruby` / target `bindir`. |
| SR-07 | `pass7c6_quality_tooling_smoke.rb:124-126` | `RISK` | `test_bundler_lockfile_and_rake_task_are_reproducible_locally` pins exact `rake = 13.2.1` and `minitest = 5.20.0` with `bundle lock --local`; fails if those exact historical versions are not cached locally. |
| SR-08 | `pass7c6_quality_tooling_smoke.rb:187-192` | `RISK` | `test_ri_can_display_a_core_api_reference` assumes core `ri` documentation (`String#strip`) is installed; RVM source builds without `ri` docs lack `share/ri/`. |
| SR-09 | `pass7c6_quality_tooling_smoke.rb:195-200` | `CONFIRMED` | `TargetRubyVersion: 3.3` is a static YAML parse fixture (does not execute `rubocop`). Not a runtime blocker, though it reflects the historical 3.3 baseline. |
| SR-10 | `pass7c6_quality_tooling_smoke.rb:208-214` | `CONFIRMED` | `test_unavailable_optional_tools_are_reported_without_installing_them` hardcodes `assert_equal false, rubocop_installed` and `assert_equal false, yard_installed`, conflating the authoring sandbox's missing tools with a runtime contract. |
| SR-11 | `pass7e3_security_production_smoke.rb:71` | `CONFIRMED` | Passes `create_additions: false` to `JSON.parse`. Works on bundled `json 2.18.3`, raises `ArgumentError: unknown keyword: create_additions` on `json 3.2.0` (which removed `create_additions`). |
| SR-12 | `pass7e2_g3_contract_suite.rb:129-135`, `pass7c3_p0_security_runtime_smoke.rb:312-318`, `pass7c4_p1_core_object_smoke.rb:427-440` | `CONFIRMED` | Mutated-hash-key lookup tests store a single key in a Hash (`ar_table`) whose `eql?` returns `true` for self-identity (`value == value`) and assume `hash[key]` returns `nil`. In MRI 4.0.10, `ar_table` compares only the low 8 bits of `key.hash`; with per-process randomized SipHash seeds, this flakes with probability ~1/256 per process. |
| SR-13 | `pass7e2_g3_contract_suite.rb:214-221` | `CONFIRMED` | On Ruby `< 4.1.0`, `[1, 2].to_set(Set)` is intentionally tested and emits the expected deprecation warning on Ruby 4.0.10 (`warning: passing arguments to Enumerable#to_set is deprecated`). |
| SR-14 | `pass7e2_g3_contract_suite.rb:298-307` | `UNVERIFIED` | `test_net_http_does_not_implicitly_load_resolv_in_ruby_41` asserts `resolv.rb` IS loaded on `< 4.1.0` and NOT loaded on `>= 4.1.0`; 4.1.0 branch was not executed at review time because Ruby 4.1.0 was unavailable (subsequently verified by the final matrix; see remediation status). |
| SR-15 | All 6 suites | `CONFIRMED` | No network calls, no production access, no credential reads, no destructive filesystem operations outside `Dir.mktmpdir` / `Tempfile.create` blocks. |
| SR-16 | `pass7c3`, `pass7c4`, `pass7c5`, `pass7e2`, `pass7e3` | `CONFIRMED` | Deterministic fixture cleanup via `Dir.mktmpdir`, `Tempfile.create`, and `ensure` blocks restoring `Thread.current`, `Fiber[]`, `$LOAD_PATH`, `$LOADED_FEATURES`, and globals. |
| SR-17 | `pass7e4_test_suite_inventory.csv` vs `run_pass7e4_matrix.sh` | `CONFIRMED` | All six suite filenames in the CSV exactly match the `SUITES` array in `run_pass7e4_matrix.sh`. |
| SR-18 | `evaluation/pass7e4/supplemental/artifacts/pass7c6_quality_tooling_smoke.rb` vs `evaluation/pass7e4/bundle/pass7c6_quality_tooling_smoke.rb` | `CONFIRMED` | Duplicate filename with differing SHA-256 (`80d540a1...` vs manifest-verified `d01575a0...`; formatting/whitespace/heredoc edits). Same for `PASS7E4_LOCAL_EXECUTION_GUIDE.md` (`04fc34d4...` vs `0c8f7311...`). Canonical `evaluation/pass7e4/bundle/` copies were used exclusively. |
| SR-19 | `pass7c4_p1_core_object_smoke.rb:2` | `NOT_APPLICABLE` | Header comment still says `Runtime target for this run: MRI Ruby 3.3.8`; cosmetic only, test code itself is version-agnostic. |

## Remediation Status (Post-Execution)

The canonical `evaluation/pass7e4/bundle/` was updated after this review; final execution evidence is in `final_pass7e4_results/` and `final_pass7e4_repro_check/`.

- **Resolved and verified in final matrix:** SR-03 (runner clears caller Ruby/gem environment and isolates target `PATH`), SR-06 (tools resolved via target `RbConfig::CONFIG['bindir']`), SR-07 (active `rake`/`minitest` versions used), SR-08 (explicit skip when core `ri` docs are absent), SR-10 (boolean presence checks for optional tools), SR-11 (`json` major-version guard for `create_additions`), SR-12 (hash padding forces full-hash table lookup), SR-14 (Ruby 4.1.0 branch executed and passed in final matrix).
- **Remaining known limitations or accepted risks:** SR-04 (no per-suite timeout), SR-05 (runner `summary.json` omits detailed per-suite counts; `runtime_results.csv` supplies them), SR-09 and SR-19 (cosmetic historical comments), SR-13 (expected deprecation warning on Ruby 4.0.10), SR-18 (historical supplemental copy differs; canonical bundle used exclusively).
- **No-action confirmed findings:** SR-01, SR-02, SR-15, SR-16, SR-17 remain as documented.

## Classification of Assertions

- **Language/runtime contracts:** `pass7c3`, `pass7c4`, `pass7c5`, `pass7e2` (except SR-12's flaky small-hash assumption).
- **Security reference-policy fixtures:** `pass7e3` (tests reference wrappers in-process, not a consuming application's auth/logger/APM/network stack; sensitive to `json` gem major version).
- **Environment/toolchain-presence assumptions:** `pass7c6` (`bundle3.3`, `ri`, `rubocop`/`yard` absence, pinned offline gem versions).
