# Artifact Manifest and Reconciliation Rules

## Files retrieved and included

| File | Status | Notes |
|---|---|---|
| `PASS7E4_LOCAL_EXECUTION_GUIDE.md` | Included | Source-derived guide, retained in this package. |
| `pass7c6_quality_tooling_smoke.rb` | Included | Retrieved Pass 7C6 Minitest suite. |
| Local execution/certification prompt | Included | New orchestration prompt; not a test artifact. |
| Evidence templates | Included | Blank templates only; not execution evidence. |

## Files named by the source guide but not retrieved here

| Required file | Status |
|---|---|
| `run_pass7e4_matrix.sh` | `BLOCKED_MISSING_ARTIFACT` |
| `pass7c3_p0_security_runtime_smoke.rb` | `BLOCKED_MISSING_ARTIFACT` |
| `pass7c4_p1_core_object_smoke.rb` | `BLOCKED_MISSING_ARTIFACT` |
| `pass7c5_p1_call_data_io_runtime_smoke.rb` | `BLOCKED_MISSING_ARTIFACT` |
| `pass7e2_g3_contract_suite.rb` | `BLOCKED_MISSING_ARTIFACT` |
| `pass7e3_security_production_smoke.rb` | `BLOCKED_MISSING_ARTIFACT` |
| `pass7e4_runtime_support_matrix.csv` | `BLOCKED_MISSING_ARTIFACT` |
| `pass7e4_test_suite_inventory.csv` | `BLOCKED_MISSING_ARTIFACT` |
| `pass7e4_local_execution_todo.csv` | `BLOCKED_MISSING_ARTIFACT` |

The local agent must search the user's download folder, extracted archives and target repository for exact filenames. If found, record the path, size and SHA-256. If not found, stop the matrix run and report the missing dependency. Do not infer contents from filenames or generate substitute suites.

## Integrity rules

- Preserve original source artifacts unchanged.
- Record SHA-256 for every input suite and runner before execution.
- Record target repository commit SHA and dirty working-tree status.
- Do not run from or write into the consuming repository unless the user explicitly authorizes it; use a separate work directory for the conformance suite.
- Do not install gems or modify global Ruby configuration without explicit approval.
- Do not change assertions, expected values or suite contents to force a pass.
- Keep every execution log, including failed and blocked attempts.
