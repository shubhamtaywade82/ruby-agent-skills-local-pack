# Work Package Index

- **Status:** Active historical path-resolution index, created by the approved naming-normalization migration (Track A, 2027-01-01)
- **Discovery baseline:** `c50e9e421f8cfab348642a90df7a9104b13a8e17`
- **Approved `PRE_MIGRATION_SHA`:** `eeac58942c7b9fc1ef255f0c669281a1e2a019f1`
- **Purpose:** Preserve chronological Pass work-package identity without keeping process-order names in active paths. This index is the controlled bridge from historical Pass identifiers and old paths to the active repository layout.

## 1. Rules

1. Historical work-package IDs are not renamed or removed from historical records.
2. Active paths use subject names only; historical paths remain only under `evaluation/history/pass7e4/` and in this index.
3. Old path references inside preserved raw evidence remain unchanged and are resolved through the tables below.
4. Old checksums and manifests are preserved as historical records; active manifests cover only active files.
5. An absent historical artifact is not recreated by this index. In particular, Pass 7D8/7D9 CSV exports and Pass 7C7/7C8/7C9 registers remain absent as recorded by the Pass 11 non-recovery boundary.

## 2. Artifact-bearing work packages

| Work package | Historical artifact(s) | Historical path(s) | Target location | Preservation / status |
|---|---|---|---|---|
| Pass 7C3 (P0 security/runtime smoke) | `pass7c3_p0_security_runtime_smoke.rb` | `evaluation/pass7e4/bundle/`, patched copies in report and supplemental | Active suite: `evaluation/ruby-runtime-compatibility/security_runtime_smoke.rb`; historical copies remain under `evaluation/history/pass7e4/{report,supplemental}/` | Active content behavior unchanged; historical report copies byte-identical |
| Pass 7C4 (P1 Core/Object smoke) | `pass7c4_p1_core_object_smoke.rb` | same layout | Active suite: `evaluation/ruby-runtime-compatibility/core_object_semantics_smoke.rb` | Same |
| Pass 7C5 (P1 Callable/Data/IO/Runtime smoke) | `pass7c5_p1_call_data_io_runtime_smoke.rb` | same layout | Active suite: `evaluation/ruby-runtime-compatibility/callables_data_io_smoke.rb` | Same |
| Pass 7C6 (P2 Quality/Tooling smoke) | `pass7c6_quality_tooling_smoke.rb` | same layout | Active suite: `evaluation/ruby-runtime-compatibility/quality_tooling_smoke.rb` | Same; historical supplemental duplicate retained unchanged |
| Pass 7E2 (G3 cross-version contracts) | `pass7e2_g3_contract_suite.rb`, `pass7e2_rule_test_coverage.csv` | `evaluation/pass7e4/bundle/` | Active: `evaluation/ruby-runtime-compatibility/cross_version_contracts.rb`, `rule_test_coverage.csv` | Rule-to-suite references in active `rule_test_coverage.csv` updated to renamed suite; 47 canonical IDs unchanged |
| Pass 7E3 (Security/production controls) | `pass7e3_security_production_smoke.rb`, `pass7e3_security_controls_register.csv`, `pass7e3_residual_risk_register.csv` | `evaluation/pass7e4/bundle/` | Active: `evaluation/ruby-runtime-compatibility/security_controls_smoke.rb`, `security_controls_register.csv`, `residual_risk_register.csv` | One active occurrence; historical evidence in report byte-identical |
| Pass 7E4 (G3 execution handoff and evidence) | Runner, six suites, three registers, 9 pre-execution snapshots, 18-entry bundle manifest, 220-file report, 8-file supplemental | `evaluation/pass7e4/{bundle,report,supplemental,tests}/` | Active runtime under `evaluation/ruby-runtime-compatibility/`; tests under `evaluation/ruby-runtime-compatibility/tests/`; historical under `evaluation/history/pass7e4/{pre-execution-bundle,report,supplemental}/` | 220 report files, 8 supplemental files and 9 snapshot files remain byte-identical; report `SHA256SUMS` remains byte-identical (`5d28572f74d25f224a4502663707c741854455450f0b533d595a63780b9374bb`); original bundle manifest preserved (`05c062113eb2a2faa5674eb6945f3c49502fecf5a465a8b804796da922324e2e`) |
| Pass 8A/8B/8C (atomic Ruby skill package) | 28 skills, package README, `SKILL_MANIFEST.csv` | `skills/ruby-agent-skills-pass8b/` | `skills/ruby/` with 28 skill dirs at package root, `README.md`, `skill_manifest.csv` | 28 skill dirs and 47 canonical IDs preserved; `SKILL.md` and `RULE_GUIDE.md` byte-identical; one path string updated in each evidence doc (approved ND-05) |
| Pass 9A (activation corpus) | `pass9a_skill_evaluation_cases.csv` | `evaluation/pass9/` | `evaluation/agent-skills/activation/skill_evaluation_cases.csv` | Data bytes unchanged |
| Pass 9B (task benchmark) | `pass9b_scenario_corpus.{csv,json}`, `pass9b_result_schema.json`, `pass9b_local_execution_todos.csv` | `evaluation/pass9/` | `evaluation/agent-skills/task-benchmark/{scenario_corpus.csv,scenario_corpus.json,result_schema.json,local_execution_todos.csv}` | Data bytes unchanged; Pass 9 work-package labels inside data preserved |
| Pass 9C (adjudication) | `pass9c_failure_taxonomy.csv`, `pass9c_result_adjudication_template.csv`, `pass9c_skill_task_coverage.csv` | `evaluation/pass9/` | `evaluation/agent-skills/adjudication/{failure_taxonomy.csv,result_adjudication_template.csv,skill_task_coverage.csv}` | Data bytes unchanged |
| Pass 9D (local agent evaluation handoff) | `pass9d_environment_template.json`, `pass9d_local_run_plan.csv`, `pass9d_result_template.json`, `validate_pass9d_results.py`, validator tests, guide | `evaluation/pass9/`, `docs/PASS9D_LOCAL_AGENT_EVALUATION_GUIDE.md` | `evaluation/agent-skills/execution/{environment_template.json,local_run_plan.csv,result_template.json,validate_results.py}`, `evaluation/agent-skills/execution/tests/test_validate_results.py`, `docs/evaluation/local-agent-evaluation-guide.md` | Run-plan 244 rows remain `NOT_RUN`; validator tests keep all 15 checks; output-directory convention changes from `pass9d-results/` to `agent-evaluation-results/` |
| Pass 9B protocol document | `PASS9B_TASK_EVALUATION_PROTOCOL.md` | `docs/` | `docs/evaluation/agent-skill-task-evaluation-protocol.md` | Content-preserving move/rename; no path references inside |
| Pass 10B (repository hardening review) | `PASS10B_FINAL_REVIEW.md` | root | `docs/reviews/repository-hardening-2027-01.md` | Historical review record; commit hashes/results retained; link/path references reconciled |
| Pass 11 (G1/G2 source completeness closure) | 8 G1/G2 registers, builder, validator, closure report | `evaluation/pass11/`, `PASS11_SOURCE_COMPLETENESS_CLOSURE.md` | `evaluation/source-completeness/`, `docs/reviews/source-completeness-closure-2027-01.md` | Committed in historical mixed-scope commit `e9ef9ce`; ND-01 baseline exception approved; 45/1/1 G2 dispositions and 7 limitations preserved |

## 3. Work packages recorded only in inventory history (no standalone files to move)

The cumulative inventory `docs/inventory/ruby-engineering-knowledge-inventory.md` records earlier work packages whose names are preserved there as historical narrative. They have no standalone active path in this repository and are not renamed by this migration:

- Pass 3A–3O (cross-source technical audit and Clean Code chapter audits)
- Pass 4A–4E (RSpec/Minitest testing workstream)
- Pass 5A–5T (Rails architecture, production and operations workstreams)
- Pass 6A–6Z (operational standards, Ruby sources, exercise/figure audits)
- Pass 7A–7B (inline-example and figure/example audits)
- Pass 7C1–7C2, 7C7–7C9 (canonical baseline/editorial/provenance; 7C7–7C9 registers are absent and not recovered)
- Pass 7D, 7D1–7D9 (support matrix, source-scope closure, final adjudication; 7D8–7D9 CSV exports are absent and not recovered)
- Pass 7E1–7E3 (runtime policy, provisioning, security review)
- Pass 7E4 pre-execution preparation and local execution (standalone artifacts mapped in Section 2)
- Pass 8A–8C, Pass 9A–9D, Pass 10B and Pass 11 (artifact-bearing items mapped in Section 2)

## 4. Old path resolution table

| Historical path or name | Current target resolution |
|---|---|
| `pass7e4_local_execution_bundle/` | Active runtime: `evaluation/ruby-runtime-compatibility/`; pre-execution snapshots: `evaluation/history/pass7e4/pre-execution-bundle/` |
| `pass7e4_certification_report/` | `evaluation/history/pass7e4/report/` |
| `PASS7E4_Local_Execution_and_Certification_Kit/pass7e4-local-certification-kit/` | `evaluation/history/pass7e4/supplemental/` |
| `evaluation/pass7e4/bundle/` | Split: operational files in `evaluation/ruby-runtime-compatibility/`; 9 snapshots in `evaluation/history/pass7e4/pre-execution-bundle/` |
| `evaluation/pass7e4/report/` | `evaluation/history/pass7e4/report/` |
| `evaluation/pass7e4/supplemental/` | `evaluation/history/pass7e4/supplemental/` |
| `evaluation/pass7e4/tests/` | `evaluation/ruby-runtime-compatibility/tests/` |
| `evaluation/pass9/` | `evaluation/agent-skills/{activation,task-benchmark,adjudication,execution}/` |
| `evaluation/pass11/` | `evaluation/source-completeness/` |
| `evaluation/pass7e4/bundle/run_pass7e4_matrix.sh` | `evaluation/ruby-runtime-compatibility/run_runtime_matrix.sh` |
| `evaluation/pass7e4/bundle/pass7c3_p0_security_runtime_smoke.rb` | `evaluation/ruby-runtime-compatibility/security_runtime_smoke.rb` |
| `evaluation/pass7e4/bundle/pass7c4_p1_core_object_smoke.rb` | `evaluation/ruby-runtime-compatibility/core_object_semantics_smoke.rb` |
| `evaluation/pass7e4/bundle/pass7c5_p1_call_data_io_runtime_smoke.rb` | `evaluation/ruby-runtime-compatibility/callables_data_io_smoke.rb` |
| `evaluation/pass7e4/bundle/pass7c6_quality_tooling_smoke.rb` | `evaluation/ruby-runtime-compatibility/quality_tooling_smoke.rb` |
| `evaluation/pass7e4/bundle/pass7e2_g3_contract_suite.rb` | `evaluation/ruby-runtime-compatibility/cross_version_contracts.rb` |
| `evaluation/pass7e4/bundle/pass7e3_security_production_smoke.rb` | `evaluation/ruby-runtime-compatibility/security_controls_smoke.rb` |
| `evaluation/pass7e4/bundle/pass7e2_rule_test_coverage.csv` | `evaluation/ruby-runtime-compatibility/rule_test_coverage.csv` |
| `evaluation/pass7e4/bundle/pass7e3_security_controls_register.csv` | `evaluation/ruby-runtime-compatibility/security_controls_register.csv` |
| `evaluation/pass7e4/bundle/pass7e3_residual_risk_register.csv` | `evaluation/ruby-runtime-compatibility/residual_risk_register.csv` |
| `evaluation/pass7e4/bundle/pass7e4_package_manifest.csv` | Preserved history: `evaluation/history/pass7e4/pre-execution-bundle/pass7e4_package_manifest.csv`; new active manifest: `evaluation/ruby-runtime-compatibility/package_manifest.csv` |
| `evaluation/pass7e4/tests/test_run_pass7e4_matrix.py` | `evaluation/ruby-runtime-compatibility/tests/test_runtime_matrix_runner.py` |
| `ruby-agent-skills-pass8b/ruby-agent-skills-pass8b/` and `skills/ruby-agent-skills-pass8b/` | `skills/ruby/` |
| `skills/ruby-agent-skills-pass8b/SKILL_MANIFEST.csv` | `skills/ruby/skill_manifest.csv` |
| `docs/inventory/Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md` | `docs/inventory/ruby-engineering-knowledge-inventory.md` |
| `docs/PASS9B_TASK_EVALUATION_PROTOCOL.md` | `docs/evaluation/agent-skill-task-evaluation-protocol.md` |
| `docs/PASS9D_LOCAL_AGENT_EVALUATION_GUIDE.md` | `docs/evaluation/local-agent-evaluation-guide.md` |
| `PASS10B_FINAL_REVIEW.md` | `docs/reviews/repository-hardening-2027-01.md` |
| `PASS11_SOURCE_COMPLETENESS_CLOSURE.md` | `docs/reviews/source-completeness-closure-2027-01.md` |
| `pass9d-results/` | `agent-evaluation-results/` |
| `pass7e4_results/` (removed implicit default candidate) | `runtime_results/` candidate name only; runner still requires explicit `PASS7E4_OUTPUT_DIR` and has no implicit default |

## 5. Preserved checksum records

| Historical record | Preserved location | Recorded value / count |
|---|---|---|
| Original bundle manifest | `evaluation/history/pass7e4/pre-execution-bundle/pass7e4_package_manifest.csv` | 18 entries; size 1,880 bytes; SHA-256 `05c062113eb2a2faa5674eb6945f3c49502fecf5a465a8b804796da922324e2e` |
| Report-local checksum manifest | `evaluation/history/pass7e4/report/SHA256SUMS` | 219 entries; size 27,333 bytes; SHA-256 `5d28572f74d25f224a4502663707c741854455450f0b533d595a63780b9374bb` |
| Supplemental artifact manifest | `evaluation/history/pass7e4/supplemental/ARTIFACT_MANIFEST.md` | SHA-256 `4366fd09244df601245035621bcdbd4d955f891ff355a7c426a287466b02046b` |
| Baseline root checksum manifest | Superseded by regenerated root `SHA256SUMS` after migration; baseline value recorded in migration plan | SHA-256 `b2227aabd4911cef8bc4c8f2c8dd4fe2f473af1d8aeed5825652762f7fd5a404` at discovery time; 630 entries |
| Original Pass 7E4 pre-execution summary snapshot | `evaluation/history/pass7e4/pre-execution-bundle/pass7e4_summary.json` | SHA-256 `fe8a21cd60aa0047896dd668c4862224e007d7795f24a2f6bf3dc6b9a9df319a` (records pre-execution OPEN/BLOCKED state) |
| Original Pass 7E4 pre-execution inventory snapshot | `evaluation/history/pass7e4/pre-execution-bundle/Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass7E4.md` | Size 2,700,553 bytes; SHA-256 `05b72218a706f383dee7da457c4bbbe66b6e914c9b1cf25f62ce44d3a830eb7a` |

## 6. Decision and migration status

All ND-01–ND-10 decisions are recorded as approved in `docs/proposals/repository-naming-normalization/DECISION_RECORD.md`, including the ND-01 baseline exception for historical mixed-scope commit `e9ef9ce`. This index was created as the Phase 1 artifact of the approved Track A migration. No further decision is required for path resolution recorded here.
