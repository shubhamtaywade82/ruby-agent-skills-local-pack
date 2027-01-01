# Repository Naming Standard (Proposal)

- **Status:** DESIGN ONLY — migration not implemented
- **Date:** 2027-01-01
- **Baseline:** `c50e9e421f8cfab348642a90df7a9104b13a8e17` (Pass 10B final review refresh)
- **Working tree observed at discovery (before adding this proposal package):** 631 regular files outside local tool state (620 tracked at baseline plus 11 uncommitted Pass 11 files; 4 tracked files also modified in the working tree)
- **Scope:** Remove process-order (`Pass<n>`) names from active repository structure while preserving historical work-package evidence, canonical identifiers, raw evidence bytes and original checksum records.

## 1. Purpose

The repository accumulated paths such as `evaluation/pass7e4/`, `evaluation/pass9/`, `evaluation/pass11/` and `skills/ruby-agent-skills-pass8b/`. Those names describe when an artifact was produced, not what it is. This standard gives active artifacts subject-based, durable names and confines chronological Pass identifiers to controlled historical locations and the work-package index.

## 2. Naming rules

| Object | Rule | Examples |
|---|---|---|
| Active directory | lowercase kebab-case; subject or capability name; no `Pass<n>` / `PASS<n>` / `pass<n>` token | `skills/ruby/`, `evaluation/agent-skills/`, `evaluation/ruby-runtime-compatibility/`, `evaluation/source-completeness/` |
| Active Markdown document | lowercase kebab-case `.md` | `docs/evaluation/agent-skill-task-evaluation-protocol.md`, `docs/reviews/repository-hardening-2027-01.md` |
| Ruby, Python, shell file | lowercase snake_case with conventional extension | `security_runtime_smoke.rb`, `validate_results.py`, `run_runtime_matrix.sh` |
| CSV, JSON, manifest file | lowercase snake_case with conventional extension | `skill_manifest.csv`, `scenario_corpus.json`, `rule_provenance_register.csv`, `package_manifest.csv` |
| Skill package directory | descriptive lowercase kebab-case | the 28 existing `ruby-*` skill directories, unchanged |
| Fixed skill contract names | preserve exact filenames | `SKILL.md`, `README.md`, `references/RULE_GUIDE.md`, `references/EVIDENCE_AND_SOURCES.md` |
| Fixed repository names | preserve exact filenames | `README.md`, `LICENSE`, `SHA256SUMS` |
| Historical work-package path | Pass identifier allowed only under `evaluation/history/<work-package>/` and recorded in `docs/history/work-package-index.md` | `evaluation/history/pass7e4/report/`, `evaluation/history/pass7e4/pre-execution-bundle/` |
| Historical evidence filename | preserve original filename and bytes; do not normalize historical names | `pass7c3_p0_security_runtime_smoke.rb`, `final_pass7e4_results/`, `PASS7E4_LOCAL_EXECUTION_GUIDE.md` inside history |

Existing active names that do not carry a Pass identifier (`docs/MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md`, `docs/results/RESULTS.md`, `references/RULE_GUIDE.md`, `references/EVIDENCE_AND_SOURCES.md`) are grandfathered in this migration and listed as an unresolved decision rather than silently renamed.

## 3. Target structure

```text
skills/
└── ruby/
    ├── README.md
    ├── skill_manifest.csv
    ├── ruby-blocks-procs-and-methods/
    │   ├── SKILL.md
    │   └── references/{RULE_GUIDE.md,EVIDENCE_AND_SOURCES.md}
    ├── ... (28 skill directories total; names unchanged)
    └── ruby-visibility-and-public-api/
evaluation/
├── agent-skills/
│   ├── activation/skill_evaluation_cases.csv
│   ├── task-benchmark/
│   │   ├── scenario_corpus.csv
│   │   ├── scenario_corpus.json
│   │   ├── result_schema.json
│   │   └── local_execution_todos.csv
│   ├── adjudication/
│   │   ├── failure_taxonomy.csv
│   │   ├── result_adjudication_template.csv
│   │   └── skill_task_coverage.csv
│   └── execution/
│       ├── environment_template.json
│       ├── local_run_plan.csv
│       ├── result_template.json
│       ├── validate_results.py
│       └── tests/test_validate_results.py
├── ruby-runtime-compatibility/
│   ├── run_runtime_matrix.sh
│   ├── security_runtime_smoke.rb
│   ├── core_object_semantics_smoke.rb
│   ├── callables_data_io_smoke.rb
│   ├── quality_tooling_smoke.rb
│   ├── cross_version_contracts.rb
│   ├── security_controls_smoke.rb
│   ├── security_controls_register.csv
│   ├── residual_risk_register.csv
│   ├── rule_test_coverage.csv
│   ├── package_manifest.csv
│   └── tests/test_runtime_matrix_runner.py
├── source-completeness/
│   ├── canonical_rule_registry.csv
│   ├── rule_provenance_register.csv
│   ├── g1_source_disposition_register.csv
│   ├── g2_acceptance_register.csv
│   ├── inline_example_coverage.csv
│   ├── known_limitations_register.csv
│   ├── official_documentation_crosswalk.csv
│   ├── source_identity_register.csv
│   ├── build_registers.py
│   └── validate_registers.py
└── history/
    └── pass7e4/
        ├── pre-execution-bundle/   # 9 byte-identical original snapshot files
        ├── report/                 # 220 byte-identical original report files
        └── supplemental/           # 8 byte-identical original supplementary files
docs/
├── inventory/ruby-engineering-knowledge-inventory.md
├── evaluation/agent-skill-task-evaluation-protocol.md
├── evaluation/local-agent-evaluation-guide.md
├── reviews/repository-hardening-2027-01.md
├── reviews/source-completeness-closure-2027-01.md
├── history/work-package-index.md
├── MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md   # unchanged path
├── results/RESULTS.md                                  # unchanged path
└── guides/ruby-rails-*.md                              # unchanged
samples/                                                 # unchanged
scripts/                                                 # paths unchanged; contents updated
```

The destination `evaluation/source-completeness/` is the recommended home for the new Pass 11 G1/G2 registers and scripts. Because Pass 11 is uncommitted in the working tree and this destination extends the pre-approved active structure list, it is recorded as unresolved decision `ND-02`.

## 4. Active versus historical separation

- `evaluation/pass7e4/report/` is current G3 evidence produced after execution; it moves to `evaluation/history/pass7e4/report/` with all 220 files byte-identical.
- `evaluation/pass7e4/supplemental/` is the original historical handoff supplement; it moves to `evaluation/history/pass7e4/supplemental/` with all 8 files byte-identical and remains non-executable.
- `evaluation/pass7e4/bundle/` contains two different things and is split:
  - 10 operational files move to `evaluation/ruby-runtime-compatibility/` and are renamed (runner, six suites, three registers). The runner suite list and the 47 suite references in `rule_test_coverage.csv` are updated to the new suite names.
  - 9 pre-execution snapshot files move to `evaluation/history/pass7e4/pre-execution-bundle/` byte-identically. Their status fields (`OPEN`, `BLOCKED`, `NOT_RUN`) are historical snapshots and must not be used as the current G3 status; the report package remains the current G3 evidence record.
- The old 18-entry bundle manifest is preserved as one of those 9 historical files. A new 10-entry active manifest is generated at `evaluation/ruby-runtime-compatibility/package_manifest.csv`.
- `docs/inventory/ruby-engineering-knowledge-inventory.md` is active, but its historical sections are retained verbatim. Only 14 current preamble/addendum path references are updated; older script and path names remain historical text resolved through `docs/history/work-package-index.md`.
- `evaluation/pass7e4/report/`, `evaluation/pass7e4/supplemental/` and pre-execution snapshot files are never edited during migration, including their narrative Markdown. Any later narrative cleanup is a separate change with its own checksum regeneration.

## 5. Preserved identifiers and exceptions

| Identifier or category | Treatment | Reason |
|---|---|---|
| `PASS7E4_OUTPUT_DIR`, `PASS7E2_EXPECTED_VERSION` | Keep exact environment-variable names | Preserves documented reproduction commands, runner safety contract and regression tests |
| Ruby class/module/test identifiers (`Pass7C3...`, `Pass7E3`, `Pass7E2G3ContractSuite`, temp directory prefixes, Fiber/global keys) | Keep unchanged | Avoids behavior changes in certified runtime suites and preserves test-log identity |
| Runner output `"runner": "Pass 7E4"` | Recommend keep unchanged in this migration; optional follow-up decision `ND-06` | Avoids changing output schema semantics while paths are normalized |
| Pass 11 provenance values (`PASS11_NEW_*`, `PASS7D*`, `PASS7C7*`, etc.) | Keep unchanged | Evidence/provenance labels are historical semantics, not paths |
| Pass 9 data values (`PASS9A_ACTIVATION`, `Pass 9A catalog`, etc.) and Pass 11 inventory section references | Keep unchanged | Preserve benchmark corpus bytes and historical provenance |
| Historical work-package IDs in prose and `docs/history/work-package-index.md` | Keep as historical references | Chronology belongs in history index, not active paths |
| Legacy paths inside raw report evidence, supplemental files, pre-execution snapshots, historical inventory sections and path-map left columns | Keep unchanged | Byte-for-byte evidence and historical traceability |
| Existing non-Pass filenames (`docs/MASTER_PROMPT...`, `docs/results/RESULTS.md`, `references/RULE_GUIDE.md`, `references/EVIDENCE_AND_SOURCES.md`) | Grandfather in this migration | Out of Pass-removal scope; changing them would enlarge the diff and skill-contract surface |

## 6. Canonical preservation invariants

1. All 28 skill directories, `SKILL_MANIFEST` mappings, frontmatter names/descriptions and 47 canonical Ruby IDs remain intact.
2. `SKILL.md` and `references/RULE_GUIDE.md` remain byte-identical; 28 `references/EVIDENCE_AND_SOURCES.md` files change only the single evidence path string (pending decision `ND-05`).
3. Raw Pass 7E4 report files, supplemental files and pre-execution snapshots remain byte-identical; their original filenames and original manifests are retained.
4. Historical results, certification decisions, gate statuses and commit hashes are not rewritten or recomputed.
5. The MIT `LICENSE` and its location remain unchanged.
6. Existing verification tests are updated only for new paths/names; no safety check, edge-case assertion or coverage requirement is weakened.
7. `SHA256SUMS` is regenerated only after all moves and edits; report-local `SHA256SUMS` remains byte-identical and verifies from its moved directory before root regeneration.

## 7. Decision references

This standard depends on the unresolved decisions recorded in `REPOSITORY_MIGRATION_PLAN.md` and `MIGRATION_ACCEPTANCE_CRITERIA.md` (notably `ND-01`, `ND-02`, `ND-04`, `ND-05`, `ND-06`, `ND-07`, `ND-08`). Final design recommendation: **`APPROVE WITH FINDINGS`** — the mapping is complete and collision-free, but migration should not be executed until the Pass 11 working-tree prerequisite and destination/exception decisions are approved.
