# Summary — Pass 7E4 Full 12-Run Execution & Evidence Review

- **G3 Decision:** `CONDITIONALLY_CERTIFIED_WITH_EXPLICIT_RESTRICTIONS`
- **Platform:** Linux x86_64 (WSL2 Ubuntu 22.04.5 LTS, kernel `6.18.33.2-microsoft-standard-WSL2`)
- **Runtimes Verified:** MRI Ruby `4.0.10` and `4.1.0` (both tarball SHA-256 digests verified against `ruby-lang.org`)
- **Repository Commit:** `9fc7455d75cf2afe28edfd6ae7955d1d4103ac60` (`main`); original `pass7e4_local_execution_bundle/` untouched

## Matrix Comparison (All 12 Combinations Executed on Both Runs)

| Suite | Historical (R / A) | Unmodified `4.0.10` (clean) | Unmodified `4.1.0` (clean) | Patched Candidate `4.0.10` | Patched Candidate `4.1.0` |
|---|---:|---:|---:|---:|---:|
| `pass7c3_p0_security_runtime_smoke.rb` | 30 / 49 | `PASS` (30/49/0F/0E/0S) | `PASS` (30/49/0F/0E/0S) | `PASS` (30/49/0F/0E/0S) | `PASS` (30/49/0F/0E/0S) |
| `pass7c4_p1_core_object_smoke.rb` | 38 / 80 | `PASS` (38/81/0F/0E/0S) | `PASS` (38/81/0F/0E/0S) | `PASS` (38/81/0F/0E/0S) | `PASS` (38/81/0F/0E/0S) |
| `pass7c5_p1_call_data_io_runtime_smoke.rb` | 41 / 104 | `PASS` (41/105/0F/0E/0S) | `PASS` (41/105/0F/0E/0S) | `PASS` (41/105/0F/0E/0S) | `PASS` (41/105/0F/0E/0S) |
| `pass7c6_quality_tooling_smoke.rb` | 14 / 57 | `FAIL` (14/39/1F/2E/0S) | `FAIL` (14/39/1F/2E/0S) | `PASS` (14/57/0F/0E/1S) | `PASS` (14/57/0F/0E/1S) |
| `pass7e2_g3_contract_suite.rb` | 32 / 75 | `PASS` (32/79/0F/0E/0S) | `PASS` (32/79/0F/0E/0S) | `PASS` (32/79/0F/0E/0S) | `PASS` (32/79/0F/0E/0S) |
| `pass7e3_security_production_smoke.rb` | 30 / 45 | `PASS` (30/45/0F/0E/0S) | `FAIL` (30/42/1F/2E/0S) | `PASS` (30/45/0F/0E/0S) | `PASS` (30/45/0F/0E/0S) |
| **Total per runtime** | **185 / 410** | **185 / 398 (5P / 1F)** | **185 / 395 (4P / 2F)** | **185 / 416 (6P, 1S)** | **185 / 416 (6P, 1S)** |

## Reconciliation vs Historical Baseline (185 / 410)

- Patched candidate runs match **185 runs** and yield **416 assertions** on **both** runtimes (`+1` `pass7c4`, `+1` `pass7c5`, `+4` `pass7e2` = `+6` vs historical 410; `0` failures, `0` errors, `1` explicit skip for absent `ri` core docs).
- Initial `rvm ruby-4.0.10` gemset run (preserved verbatim in `raw_pass7e4_results/` and `logs/primary__*.log`) had 3 `PASS` / 3 `FAIL` (185 / 393 / 4F / 4E / 0S) due to user-gemset `json 3.2.0`, installed `rubocop`, `bundle3.3`/absent `ri`, and the 1/256 MRI `ar_table` hash-tag collision.

## Key Outcomes

1. **All 5 Ruby 4.1.0-specific contracts in `pass7e2_g3_contract_suite.rb` PASSED** on real MRI Ruby `4.1.0` (`Regexp#frozen?`, `Symbol#to_s.frozen?`, `ObjectSpace._id2ref` removed, `to_set(Set)` raises `ArgumentError`, `net/http` does not load `resolv.rb`).
2. **Genuine Ruby 4.1.0 stdlib breaking change confirmed (`SEC-12`):** Ruby `4.1.0` ships with **`json 3.3.2`** by default, which removed the `create_additions` keyword used by `pass7e3`'s `JsonBoundary`.
3. **All suite fixes verified separately** in `patched_suite_candidates/` (`PATCHES.diff`) with original artifacts preserved unchanged: **12/12 PASS (0F, 0E, 1 explicit `ri` skip per runtime)**.
4. **Both official `ruby-lang.org` tarball SHA-256 digests verified** (`SEC-13` closed).
