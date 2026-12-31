# Summary — Pass 7E4 Final Execution & Reproducibility Review

- **G3 Decision:** `CONDITIONALLY_CERTIFIED_WITH_EXPLICIT_RESTRICTIONS`
- **Platform:** Linux x86_64 (WSL2 Ubuntu 22.04.5 LTS, kernel `6.18.33.2-microsoft-standard-WSL2`)
- **Runtimes Verified:** MRI Ruby `4.0.10` and `4.1.0` (both tarball SHA-256 digests verified against `ruby-lang.org`)
- **Normative Bundle:** Fixes applied cleanly in `evaluation/pass7e4/bundle/`; `pass7e4_package_manifest.csv` refreshed and verified 17/17. All pre-fix logs preserved verbatim.

## Final Normative Matrix Results (Run 1 & Reproducibility Run 2)

Launched directly from the default `ruby-4.0.6` shell; `run_pass7e4_matrix.sh` self-isolated each interpreter.

| Suite | Historical (R / A) | Run 1 `4.0.10` | Run 1 `4.1.0` | Repro Run 2 `4.0.10` | Repro Run 2 `4.1.0` |
|---|---:|---:|---:|---:|---:|
| `pass7c3_p0_security_runtime_smoke.rb` | 30 / 49 | `PASS` (30/49/0F/0E/0S) | `PASS` (30/49/0F/0E/0S) | `PASS` (30/49/0F/0E/0S) | `PASS` (30/49/0F/0E/0S) |
| `pass7c4_p1_core_object_smoke.rb` | 38 / 80 | `PASS` (38/81/0F/0E/0S) | `PASS` (38/81/0F/0E/0S) | `PASS` (38/81/0F/0E/0S) | `PASS` (38/81/0F/0E/0S) |
| `pass7c5_p1_call_data_io_runtime_smoke.rb` | 41 / 104 | `PASS` (41/105/0F/0E/0S) | `PASS` (41/105/0F/0E/0S) | `PASS` (41/105/0F/0E/0S) | `PASS` (41/105/0F/0E/0S) |
| `pass7c6_quality_tooling_smoke.rb` | 14 / 57 | `PASS` (14/57/0F/0E/1S) | `PASS` (14/57/0F/0E/1S) | `PASS` (14/57/0F/0E/1S) | `PASS` (14/57/0F/0E/1S) |
| `pass7e2_g3_contract_suite.rb` | 32 / 75 | `PASS` (32/79/0F/0E/0S) | `PASS` (32/79/0F/0E/0S) | `PASS` (32/79/0F/0E/0S) | `PASS` (32/79/0F/0E/0S) |
| `pass7e3_security_production_smoke.rb` | 30 / 45 | `PASS` (30/45/0F/0E/0S) | `PASS` (30/45/0F/0E/0S) | `PASS` (30/45/0F/0E/0S) | `PASS` (30/45/0F/0E/0S) |
| **Total per runtime** | **185 / 410** | **185 / 416 (6P, 1S)** | **185 / 416 (6P, 1S)** | **185 / 416 (6P, 1S)** | **185 / 416 (6P, 1S)** |

- **Totals delta vs historical 410:** `+1` (`pass7c4`), `+1` (`pass7c5`), `+4` (`pass7e2`) = **+6** (`416`), 0 failures, 0 errors, 1 explicit skip per runtime (`ri` docs absent under `--disable-install-doc`).
- **Audit trail preserved:** Initial `rvm ruby-4.0.10` gemset run (`logs/primary__*.log`), pre-fix isolated clean runs (`logs/unmod_clean__*.log`), candidate patch runs (`logs/patched_clean__*.log`), final normative Run 1 (`logs/final__*.log`), and reproducibility Run 2 (`logs/final_repro__*.log`).
