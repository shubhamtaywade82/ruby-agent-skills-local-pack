# Historical Evidence Preservation Plan (Proposal)

- **Status:** DESIGN ONLY — no historical file changed
- **Baseline:** `c50e9e421f8cfab348642a90df7a9104b13a8e17`
- **Scope:** Pass 7E4 historical evidence, pre-execution snapshots, supplemental handoff, historical inventory content and Pass 11 provenance boundaries.

## 1. Immutable evidence families

| Family | File count | Current location | Target location | Preservation rule |
|---|---:|---|---|---|
| Pass 7E4 report package | 220 | `evaluation/pass7e4/report/` | `evaluation/history/pass7e4/report/` | Every file byte-identical; original relative path and filename unchanged; report `SHA256SUMS` moves with package and remains byte-identical |
| Pass 7E4 supplemental handoff | 8 | `evaluation/pass7e4/supplemental/` | `evaluation/history/pass7e4/supplemental/` | Every file byte-identical; original names unchanged; never execute as canonical bundle |
| Pass 7E4 pre-execution snapshots | 9 | `evaluation/pass7e4/bundle/` | `evaluation/history/pass7e4/pre-execution-bundle/` | Every file byte-identical; original names unchanged; separate from current G3 report evidence |
| Operational Pass 7E4 files | 10 | `evaluation/pass7e4/bundle/` | `evaluation/ruby-runtime-compatibility/` | Move and rename; update runner suite list and active rule-to-suite names; original hashes remain recorded in preserved 18-entry bundle manifest |
| Historical inventory sections | n/a (sections within file) | `docs/inventory/Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md` | `docs/inventory/ruby-engineering-knowledge-inventory.md` | Historical sections and prior addenda preserved verbatim; only 14 current preamble/addendum path references updated |
| Raw evidence references inside living docs | see `PATH_REFERENCE_INVENTORY.csv` | multiple | n/a | Old paths retained where historical; mapped by `docs/history/work-package-index.md` |

## 2. Exact immutable snapshots and recorded hashes

The 9 pre-execution snapshot files to move byte-for-byte to `evaluation/history/pass7e4/pre-execution-bundle/` are:

| Original filename | Bytes | Recorded SHA-256 / note |
|---|---:|---|
| `PASS7E4_LOCAL_EXECUTION_GUIDE.md` | 3,572 | See preserved bundle manifest entry; guide reflects pre-execution handoff wording |
| `Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass7E4.md` | 2,700,553 | `05b72218a706f383dee7da457c4bbbe66b6e914c9b1cf25f62ce44d3a830eb7a` |
| `pass7e4_section168.md` | 5,530 | See preserved bundle manifest entry |
| `pass7e4_summary.json` | 647 | `fe8a21cd60aa0047896dd668c4862224e007d7795f24a2f6bf3dc6b9a9df319a`; records pre-execution `OPEN`/`BLOCKED` state |
| `pass7e4_static_validation.out` | 454 | See preserved bundle manifest entry |
| `pass7e4_test_suite_inventory.csv` | 908 | Pre-execution suite inventory; keep old suite filenames and original counts |
| `pass7e4_runtime_support_matrix.csv` | 981 | Pre-execution matrix; retains `BLOCKED` rows |
| `pass7e4_local_execution_todo.csv` | 2,170 | Pre-execution TODO register; all rows `NOT_RUN` |
| `pass7e4_package_manifest.csv` | 1,880 | `05c062113eb2a2faa5674eb6945f3c49502fecf5a465a8b804796da922324e2e`; 18 entries with old bundle names/hashes |

The preserved report package has 220 files and 219 manifest entries:

- `evaluation/pass7e4/report/SHA256SUMS` — 27,333 bytes; SHA-256 `5d28572f74d25f224a4502663707c741854455450f0b533d595a63780b9374bb`.
- Every entry in that manifest is relative (`./...`), so moving the directory does not alter manifest bytes or invalidate `sha256sum -c SHA256SUMS` from the new directory.
- Report narrative Markdown (`README.md`, `certification_decision.md`, `environment_report.md`, `failure_triage.md`, `security_residuals.md`, `static_review.md`, `summary.md`) is preserved byte-identical. Its old paths and historical `17/17` wording are historical record, not live instructions; `docs/history/work-package-index.md` and active root documentation provide current paths.
- Raw logs, CSVs, JSONs, environment files, `patched_suite_candidates/` copies and old runner copies under the report remain byte-identical; they still contain pre-restructure and absolute paths by design.

The supplemental package has 8 files. `ARTIFACT_MANIFEST.md` has SHA-256 `4366fd09244df601245035621bcdbd4d955f891ff355a7c426a287466b02046b`; all files keep original names, including `artifacts/pass7c6_quality_tooling_smoke.rb` and `PASS7E4_LOCAL_EXECUTION_GUIDE.md`. It remains explicitly non-canonical and must not be executed.

## 3. Pre-execution snapshots versus current G3 evidence

The discovery confirmed the two evidence states must remain separated without changing either content:

- **Pre-execution snapshots** (bundle files listed in Section 2) record:
  - `pass7e4_summary.json`: `runtime_tests_executed_in_this_pass: false`, `target_runtimes` `BLOCKED`, G3 `OPEN`, G4 `NOT_STARTED`.
  - `pass7e4_runtime_support_matrix.csv`: target runtime rows `BLOCKED`.
  - `pass7e4_local_execution_todo.csv`: all 8 rows `NOT_RUN`.
  - `PASS7E4_LOCAL_EXECUTION_GUIDE.md`, `pass7e4_section168.md`, `pass7e4_static_validation.out`: handoff/pre-execution static state.
- **Current G3 evidence** (report package) records the executed local matrix and conditional decision:
  - Report narrative summary: 12/12 × 2 consecutive runs; 185 runs / 416 assertions / 0 failures / 0 errors / 1 explicit `ri` skip per runtime.
  - Decision: `CONDITIONALLY_CERTIFIED_WITH_EXPLICIT_RESTRICTIONS`; independent human/external review pending; `SEC-02`–`SEC-09` residual handling open.
  - Raw per-run logs/CSVs/JSONs are the authoritative execution record.

Preservation action: move snapshots into `evaluation/history/pass7e4/pre-execution-bundle/` and report evidence into `evaluation/history/pass7e4/report/`; do not merge, reconcile, annotate or rewrite their bytes. `docs/history/work-package-index.md` records that the snapshot status is historical and not the current G3 status.

## 4. Historical inventory and historical prose handling

- The cumulative inventory is renamed to `docs/inventory/ruby-engineering-knowledge-inventory.md`.
- Only current preamble/addendum path references (14 occurrences in `PATH_REFERENCE_INVENTORY.csv` marked `UPDATE_REFERENCE`) are updated to target paths.
- Historical sections containing old script names and old work-package names (17 occurrences marked `PRESERVE_HISTORICAL_TEXT`) remain unchanged and are resolved by the work-package index.
- `PASS10B_FINAL_REVIEW.md` and `PASS11_SOURCE_COMPLETENESS_CLOSURE.md` are historical review records moved to `docs/reviews/`; commit hashes, Pass labels, gate history, owner-approval wording and prior results remain in place. Only broken relative links and active path targets are reconciled.

## 5. Pass 11 non-recovery boundary

Pass 11 artifacts are new reconstructed registers, not recovered history. Preservation must keep:

- 8 G1/G2 CSVs, builder and validator under `evaluation/source-completeness/` (pending `ND-01`–`ND-02`).
- All `register_provenance` values and `PASS11_NEW_*` markers unchanged in meaning and value; path-only references inside registers are regenerated from the updated builder.
- The recorded counts and semantics unchanged: 8 G1 rows (7 limitations + D-06 routing-only), 7 limitations, 6 inline coverage rows, 8 source identity rows, 47 canonical IDs, provenance counts 9/16/18/4, G2 dispositions 45 `APPROVED_WITH_BOUNDARY` + 1 `APPROVED_AFTER_SCOPE_CORRECTION` (`RUBY-CORE-010`) + 1 `APPROVED_WITH_SOURCE_LIMIT` (`RUBY-QUALITY-003`), exact-page status `PARTIAL_NOT_CERTIFIED_COMPLETE` for 47/47, crosswalk 121 memberships / 76 unique URLs.
- The Pass 11 no-recovery statement for absent Pass 7D8/7D9 exports, Pass 7C7/7C8/7C9 registers, source PDFs and training archive.

## 6. Retention decisions

| Material | Retention decision | Location after migration |
|---|---|---|
| Pass 7E4 report (including 220 files and all raw evidence) | Retain permanently; no deletion or content rewrite | `evaluation/history/pass7e4/report/` |
| Pass 7E4 supplemental handoff and duplicate suite copy | Retain as historical artifact; not canonical; do not execute | `evaluation/history/pass7e4/supplemental/` |
| Pass 7E4 pre-execution snapshots and original bundle manifest | Retain permanently as pre-execution history | `evaluation/history/pass7e4/pre-execution-bundle/` |
| Operational runtime files | Keep one active canonical copy; rename to subject names; behavior unchanged except path list updates | `evaluation/ruby-runtime-compatibility/` |
| Old Pass 7E4 inventory snapshot | Retain as historical snapshot; not the active inventory | `evaluation/history/pass7e4/pre-execution-bundle/Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass7E4.md` |
| Active inventory | Rename/move; historical sections preserved | `docs/inventory/ruby-engineering-knowledge-inventory.md` |
| Pass 11 registers | Retain active in source-completeness area after commit/approval decision | `evaluation/source-completeness/` |
| Old paths in path map and historical prose | Retain as historical references; resolve via index | `docs/history/work-package-index.md` |
| Proposal package itself | Keep as proposal record until owner decides retention (`ND-09`) | `docs/proposals/repository-naming-normalization/` for now |

## 7. Preservation verification (to be executed in migration)

1. Before any move, record a SHA-256 inventory of every file under the three Pass 7E4 trees and legacy `skills/` package plus baseline root manifest hash.
2. Perform moves with `git mv`; do not use copy-then-delete for historical trees.
3. After moves, compare each moved historical file's SHA-256 against its pre-move digest:
   - 220/220 report files identical and 219/219 `SHA256SUMS` entries verify from the new directory.
   - 8/8 supplemental files identical.
   - 9/9 pre-execution snapshot files identical, including original 18-entry bundle manifest.
4. Confirm `git diff --find-renames --summary` reports historical moves as pure renames (R100) or verify with explicit hash comparison for every mapped file.
5. Confirm report/local manifest file hash remains `5d28572f74d25f224a4502663707c741854455450f0b533d595a63780b9374bb`; do not regenerate it unless a separate content-change decision (`ND-07`) is approved.
6. Confirm no historical file is listed as `PATH_REFERENCE_UPDATE` in `PATH_REFERENCE_INVENTORY.csv`; all rows marked `PRESERVE_IMMUTABLE_BYTES` must remain unchanged.
7. Confirm never rewriting canonical IDs, commit hashes, gate results, Pass labels in historical files or original checksum records.
