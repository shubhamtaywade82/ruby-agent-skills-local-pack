# Repository Migration Plan (Proposal)

- **Status:** DESIGN ONLY — no rename, move, branch, commit or push has been performed
- **Baseline:** `c50e9e421f8cfab348642a90df7a9104b13a8e17`
- **Working tree at discovery:** modified `PASS10B_FINAL_REVIEW.md`, `README.md`, `SHA256SUMS`, `docs/inventory/Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md`; untracked `PASS11_SOURCE_COMPLETENESS_CLOSURE.md` and 11 files under `evaluation/pass11/` (8 CSVs, 2 scripts, local `__pycache__` is ignored state)
- **Recommendation:** **`APPROVE WITH FINDINGS`**

## 1. Discovery result and findings

### 1.1 Inventory counts

- Current tree at discovery (before adding this proposal package): **631 regular files** (620 tracked at baseline + 11 untracked Pass 11 files) outside `__pycache__` and local tool state; 238 directories including samples and all tracked tree directories.
- Affected artifacts: **362 files** requiring move/rename, **80 directories** mapped, **9 existing files** requiring in-place reference updates, and **2 migration-created files** (`docs/history/work-package-index.md` and `evaluation/ruby-runtime-compatibility/package_manifest.csv`). `REPOSITORY_RENAME_MAP.csv` has 453 rows: 373 file rows (362 moved/renamed + 9 in-place + 2 new) and 80 directory rows. No destination collision exists.
- Path reference inventory: **1,772 occurrences across 131 files**; 438 active references in 52 files require `UPDATE_REFERENCE`; 897 occurrences in 77 files are immutable historical bytes; 362 root-manifest lines require regeneration; 54 stable-interface occurrences (8 files) are preserved; 21 occurrences are preserved historical text/data labels.
- Historical file check: 86 files in `skills/ruby-agent-skills-pass8b/` (28 skills × 3 files + README + manifest); 19 files in `evaluation/pass7e4/bundle/` (10 operational + 9 pre-execution snapshots, with old manifest excluded from its own 18 entries); 220 files in `evaluation/pass7e4/report/`; 8 files in `evaluation/pass7e4/supplemental/`.
- Checksum facts at discovery: root `SHA256SUMS` 630 entries, SHA-256 `b2227aabd4911cef8bc4c8f2c8dd4fe2f473af1d8aeed5825652762f7fd5a404`; report `SHA256SUMS` 219 entries, SHA-256 `5d28572f74d25f224a4502663707c741854455450f0b533d595a63780b9374bb`; original bundle manifest 18 entries, SHA-256 `05c062113eb2a2faa5674eb6945f3c49502fecf5a465a8b804796da922324e2e`.

### 1.2 Findings

1. **Baseline drift is a blocking precondition.** Pass 11 work is uncommitted relative to baseline `c50e9e4`; the working tree also has Pass 11 edits to README, the Pass 10B review, inventory and `SHA256SUMS`. Migration must not mix with this content change. Recommend committing/pushing Pass 11 with explicit authorization and a green CI run first (`ND-01`).
2. **Hard-coded consumers are concentrated and must move atomically.** The active consumers are:
   - `scripts/verify.sh` (report path, bundle path/manifest, Pass 9 and Pass 7E4 test paths, skill package/manifest, shell syntax runner path; skill loop must read skill directories from the flattened `skills/ruby/` root).
   - `scripts/verify_repo.py` (constants `INVENTORY`, `SKILL_MANIFEST`, `RULE_COVERAGE`, `RUNNER`; `MARKDOWN_SKIP_PARTS`; runner default-output check; `PASS7E4_OUTPUT_DIR` contract preserved).
   - `scripts/update_checksums.py` (report path and excluded `pass9d-results` directory).
   - `scripts/tests/test_verify_repo.py` (default-candidate fixture; keep all 23 test cases and env-var assertion).
   - `evaluation/pass7e4/tests/test_run_pass7e4_matrix.py`, `evaluation/pass7e4/bundle/run_pass7e4_matrix.sh`, `evaluation/pass7e4/bundle/pass7e2_rule_test_coverage.csv` (runner path, six suite names, 47 suite references, default-dir fixture).
   - `evaluation/pass9/tests/test_validate_pass9d_results.py` and `validate_pass9d_results.py` rename (import and CLI path; all 15 tests preserved).
   - `evaluation/pass11/build_pass11_registers.py` and `validate_pass11.py` (inventory path, manifest path, 8 CSV names, self-reference strings inside generated CSVs).
   - `skills/ruby-agent-skills-pass8b/README.md` and 28 `references/EVIDENCE_AND_SOURCES.md` files (`evaluation/pass7e4/report/certification_decision.md` path; 29 references).
   - `README.md`, `docs/MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md`, `docs/results/RESULTS.md`, `docs/PASS9D_LOCAL_AGENT_EVALUATION_GUIDE.md`, `.gitignore`, and current inventory addenda.
3. **Snapshot contradiction is real and must be preserved by separation, not correction.** `pass7e4_summary.json`, `pass7e4_runtime_support_matrix.csv` and `pass7e4_local_execution_todo.csv` say pre-execution `OPEN`/`BLOCKED`/`NOT_RUN`; the final report says 12/12 × 2 runs and conditional G3. Moving the 9 pre-execution files to `evaluation/history/pass7e4/pre-execution-bundle/` and leaving bytes untouched resolves the coexistence without rewriting history.
4. **Historical report narrative contains stale instruction paths.** If report narrative Markdown is preserved byte-identically, its reproduction commands still mention `evaluation/pass7e4/bundle/run_pass7e4_matrix.sh` and `evaluation/pass7e4/report/`. This is acceptable for an archived report if active docs and work-package index point to the new locations; rewriting it is a separate content change (`ND-07`). Recommend preserving all report bytes and report checksum manifest.
5. **Environment/identifier exceptions are needed.** Keeping `PASS7E4_OUTPUT_DIR`, `PASS7E2_EXPECTED_VERSION`, suite class/module names, test temp prefixes, provenance labels, benchmark data labels and historical Pass prose avoids behavior changes and preserves historical reproduction commands (`ND-06`). This is an explicit naming exception, not an omission.
6. **Non-Pass legacy names and unapproved destinations remain open.** Target `evaluation/source-completeness/` is recommended for Pass 11 but not part of the pre-listed target structure (`ND-02`); report destination `docs/reviews/source-completeness-closure-2027-01.md` (`ND-03`), skill manifest rename/flattening (`ND-04`), 28 evidence-doc path updates (`ND-05`), legacy doc/reference names (`ND-08`), proposal package retention (`ND-09`), active manifest scope (`ND-10`) are recorded decisions.

### 1.3 Final recommendation

**`APPROVE WITH FINDINGS`** — the proposed target structure, complete old→new map, line-numbered reference inventory and preservation plan are complete and internally consistent, but do not implement migration until `ND-01` is closed (freeze committed baseline including Pass 11) and `ND-02`/`ND-03`/`ND-04`/`ND-05`/`ND-06` are explicitly accepted or adjusted.

## 2. Preconditions

1. Obtain explicit approval for this design and the unresolved decisions; record owner responses in the plan/state outside this proposal package.
2. Freeze a clean base commit after Pass 11 is committed/pushed (or explicitly choose the Pass 11 working-tree inclusion path in `ND-01`); ensure `git status --short` is clean before moving files.
3. Run baseline checks and record output: `bash scripts/verify.sh`; `python3 evaluation/pass11/validate_pass11.py`; `git rev-parse HEAD`; root manifest hash; report manifest hash; file counts (362 moved, 80 dirs, 220 report, 8 supplemental, 9 snapshots, 86 skill files, 28 skills, 47 canonical IDs).
4. Confirm no branch/commit/push in this discovery phase; migration commit will require separate explicit authorization per repository convention.

## 3. Migration phases

All moves use `git mv` so repository history follows the file. No `rm -rf`, no force, no push without authorization. Within each phase, do not mix content changes unrelated to naming.

### Phase 1 — Naming policy and work-package index

1. Create `docs/history/work-package-index.md` from `WORK_PACKAGE_INDEX.md` (or move this proposal content once approved; resolve `ND-09`).
2. Add/confirm naming rules and exception register in repository documentation (`README.md` naming section or `docs/history/work-package-index.md` as approved).
3. Record pre-migration immutable hashes for every file under `evaluation/pass7e4/{report,supplemental}` and the 9 snapshot files, plus baseline `SHA256SUMS` values.
4. Do not rename active paths yet in this phase; it is the freeze/reference anchor.

Verification gate: index exists and contains old→new resolution for every row in `REPOSITORY_RENAME_MAP.csv`; no existing evidence bytes changed.

### Phase 2 — Skill directory restructuring

1. Move the package root to flattened target:
   - `git mv skills/ruby-agent-skills-pass8b skills/ruby`
   - Move each skill directory from `skills/ruby/skills/<skill>` to `skills/ruby/<skill>` (28 directories; then remove the empty `skills/ruby/skills` container directory).
   - `git mv skills/ruby/SKILL_MANIFEST.csv skills/ruby/skill_manifest.csv`
2. Preserve `SKILL.md` and `references/RULE_GUIDE.md` byte-identically for all 28 skills; preserve frontmatter names/descriptions and all 47 canonical IDs.
3. Update `skills/ruby/README.md` evidence link to `../../evaluation/history/pass7e4/report/certification_decision.md`.
4. If `ND-05` approved, update only the path string in each `references/EVIDENCE_AND_SOURCES.md` from `evaluation/pass7e4/report/certification_decision.md` to `evaluation/history/pass7e4/report/certification_decision.md` (28 files); otherwise leave those 28 files byte-identical and record the stale path exception.
5. Update `scripts/verify.sh` skill loop to enumerate `skills/ruby/*` directories containing `SKILL.md` instead of `package / "skills"`; manifest path becomes `skills/ruby/skill_manifest.csv`. Keep 28-dir, frontmatter, duplicate-wording and 5-guide-parity assertions unchanged.

Verification gate: 28 skill dirs at `skills/ruby/<name>/SKILL.md`; 47 manifest IDs match inventory registry and rule coverage; 5 guide pairs byte-identical; official `skills-ref` discovery path is `skills/ruby/` (no nested `skills/ruby/skills`).

### Phase 3 — Agent evaluation restructuring

1. Create `evaluation/agent-skills/{activation,task-benchmark,adjudication,execution,tests}` targets and move/rename exactly per `REPOSITORY_RENAME_MAP.csv`:
   - `pass9a_skill_evaluation_cases.csv` → `activation/skill_evaluation_cases.csv`
   - `pass9b_scenario_corpus.{csv,json}`, `pass9b_result_schema.json`, `pass9b_local_execution_todos.csv` → `task-benchmark/{scenario_corpus.csv,scenario_corpus.json,result_schema.json,local_execution_todos.csv}`
   - `pass9c_failure_taxonomy.csv`, `pass9c_result_adjudication_template.csv`, `pass9c_skill_task_coverage.csv` → `adjudication/{failure_taxonomy.csv,result_adjudication_template.csv,skill_task_coverage.csv}`
   - `pass9d_environment_template.json`, `pass9d_local_run_plan.csv`, `pass9d_result_template.json` → `execution/{environment_template.json,local_run_plan.csv,result_template.json}`
   - `validate_pass9d_results.py` → `execution/validate_results.py`
   - `tests/test_validate_pass9d_results.py` → `execution/tests/test_validate_results.py`
2. Keep all Pass 9 data file bytes unchanged (244 run-plan rows and all `NOT_RUN` statuses, corpus/scenario content and work-package data labels preserved).
3. Update `validate_results.py` import/CLI references in its test (`validate_results` / `validate_results.py`), update `scripts/verify.sh` Pass 9 test discovery path, and update `.gitignore`, `scripts/verify_repo.py` skip list and `scripts/update_checksums.py` excluded dir from `pass9d-results` to `agent-evaluation-results`.
4. Move/rename docs in Phase 5, but update path references in `docs/MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md`, `docs/results/RESULTS.md`, README and renamed evaluation guide.

Verification gate: `PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s evaluation/agent-skills/execution/tests` passes all 15 tests; `validate_results.py` CLI validates fixture; 244 run-plan rows unchanged; scenario corpus and coverage files unchanged hash.

### Phase 4 — Runtime compatibility separation and historical archival

1. Create `evaluation/ruby-runtime-compatibility/` and `evaluation/ruby-runtime-compatibility/tests/`.
2. Move/rename the 10 operational files from `evaluation/pass7e4/bundle/`:
   - `run_pass7e4_matrix.sh` → `run_runtime_matrix.sh` (update `SUITES` array to new six suite filenames; keep `PASS7E4_OUTPUT_DIR`/`PASS7E2_EXPECTED_VERSION` contract and all safety behavior).
   - six suites → `security_runtime_smoke.rb`, `core_object_semantics_smoke.rb`, `callables_data_io_smoke.rb`, `quality_tooling_smoke.rb`, `cross_version_contracts.rb`, `security_controls_smoke.rb` (no behavior edits; internal Ruby class/module names unchanged).
   - `pass7e3_security_controls_register.csv` → `security_controls_register.csv`; `pass7e3_residual_risk_register.csv` → `residual_risk_register.csv`; `pass7e2_rule_test_coverage.csv` → `rule_test_coverage.csv` (update 47 `historical_baseline_suite` values to renamed suite filenames; canonical IDs/topics/results untouched).
   - `pass7e4_package_manifest.csv` → preserved byte-identically in history (below); do not treat it as active manifest.
3. Move the 9 pre-execution snapshot files byte-identically to `evaluation/history/pass7e4/pre-execution-bundle/`, including `PASS7E4_LOCAL_EXECUTION_GUIDE.md`, `Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass7E4.md`, `pass7e4_section168.md`, `pass7e4_summary.json`, `pass7e4_static_validation.out`, `pass7e4_test_suite_inventory.csv`, `pass7e4_runtime_support_matrix.csv`, `pass7e4_local_execution_todo.csv`, `pass7e4_package_manifest.csv`.
4. Move all 220 files from `evaluation/pass7e4/report/` to `evaluation/history/pass7e4/report/` with `git mv`, preserving relative paths and bytes. Move all 8 files from `evaluation/pass7e4/supplemental/` to `evaluation/history/pass7e4/supplemental/` byte-identically.
5. Move `evaluation/pass7e4/tests/test_run_pass7e4_matrix.py` to `evaluation/ruby-runtime-compatibility/tests/test_runtime_matrix_runner.py`; update `BUNDLE`, `RUNNER`, `SUITES`, fixture log name and default-output candidate to new names; keep all 9 tests and assertions.
6. Generate new active manifest `evaluation/ruby-runtime-compatibility/package_manifest.csv` covering the 10 operational files (runner, 6 suites, 3 registers) with path/bytes/SHA-256; it must verify 10/10. The original 18-entry manifest remains historical and unchanged.
7. Keep report-local `SHA256SUMS` unchanged and verify 219/219 from new directory; do not edit report Markdown or raw evidence.

Verification gate: 220/220 report bytes, 8/8 supplemental bytes, 9/9 snapshot bytes identical by hash comparison; report checksum manifest passes; runner tests pass 9/9 after test path update; runner still exits 64 without `PASS7E4_OUTPUT_DIR` and 73 for unsafe/non-empty dirs; no default output directory created; active manifest verifies 10/10.

### Phase 5 — Docs renaming and reference reconciliation

1. Rename/move docs per map:
   - `PASS10B_FINAL_REVIEW.md` → `docs/reviews/repository-hardening-2027-01.md`
   - `PASS11_SOURCE_COMPLETENESS_CLOSURE.md` → `docs/reviews/source-completeness-closure-2027-01.md` (pending `ND-03`)
   - `docs/PASS9B_TASK_EVALUATION_PROTOCOL.md` → `docs/evaluation/agent-skill-task-evaluation-protocol.md`
   - `docs/PASS9D_LOCAL_AGENT_EVALUATION_GUIDE.md` → `docs/evaluation/local-agent-evaluation-guide.md`
   - `docs/inventory/Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md` → `docs/inventory/ruby-engineering-knowledge-inventory.md`
2. Apply the per-line updates represented in `PATH_REFERENCE_INVENTORY.csv`:
   - 438 `UPDATE_REFERENCE` occurrences across 52 active files (README, active docs, scripts, tests, active registers, Pass 11 builder/validator and generated CSVs); target paths must match `REPOSITORY_RENAME_MAP.csv`.
   - Update `README.md` active references, layout tree, commands and old→new path map section to target paths; keep historical left-hand legacy names only where labelled historical.
   - Update `docs/MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md` input list, phase commands, validation path and skill/runtime paths.
   - Update `docs/results/RESULTS.md` report link target to `evaluation/history/pass7e4/report/README.md`.
   - Update `docs/PASS9D_LOCAL_AGENT_EVALUATION_GUIDE.md` folder layout and validator command to `agent-evaluation-results/` and `evaluation/agent-skills/execution/validate_results.py`.
   - Update 14 current inventory preamble/addendum path references only; do not edit historical sections (17 preserved historical references) or old work-package labels.
   - Update `scripts/verify.sh`, `scripts/verify_repo.py`, `scripts/update_checksums.py`, `scripts/tests/test_verify_repo.py`, `evaluation/pass9/tests/test_validate_pass9d_results.py`, `evaluation/pass7e4/tests/test_run_pass7e4_matrix.py` as detailed above; update `verify_repo.py` runner default candidate `pass7e4_results` → `runtime_results` while preserving `PASS7E4_OUTPUT_DIR` contract/tests.
   - Update `evaluation/pass11` builder and validator: inventory path, manifest path `skills/ruby/skill_manifest.csv`, all 8 CSV names, script name in comments/strings and self-references; regenerate 8 CSVs with `python3 evaluation/source-completeness/build_registers.py` (path update only; verify row counts and provenance values unchanged).
   - Update `PASS10B`/`PASS11` review docs relative links and active path references; preserve historical commit hashes, narrative results and approval records. All markdown relative links must resolve after move.
3. Do not edit any of the 897 `PRESERVE_IMMUTABLE_BYTES` occurrences; do not edit `PRESERVE_HISTORICAL_TEXT` occurrences except path-map rows in README as described; do not change 54 `PRESERVE_STABLE_INTERFACE` tokens.
4. Run static checks before manifest regeneration: `python3 scripts/verify_repo.py canonical-ids`, `license`, `markdown-links`, `runner-safety`, `tracked-kit-reports`; run pass11 validator (static) and all unit tests. Do not regenerate root `SHA256SUMS` until all content edits are complete.

Verification gate: no remaining active path contains a Pass identifier except approved historical/exceptions; all tests pass; markdown links resolve; Pass 11 validator prints identical counts (47 IDs, 45/1/1, 9/16/18/4, 121/76, 7 limitations); no unexpected diff in immutable evidence.

### Phase 6 — Manifest regeneration, independent verification and CI

1. Run `python3 scripts/update_checksums.py` from repository root. Expected documented order: it rewrites `evaluation/history/pass7e4/report/SHA256SUMS` first, then root `SHA256SUMS`. Assert the report manifest remains byte-identical to pre-migration (`5d28572f...`); if not, stop and investigate (unless `ND-07` explicitly approved a narrative change). The root manifest is the final regenerated artifact.
2. Verify active manifest `evaluation/ruby-runtime-compatibility/package_manifest.csv` is 10/10 with recorded sizes/hashes; verify historical old manifest remains untouched 18-entry record in history.
3. Verify root checksum: `sha256sum -c SHA256SUMS`; verify historical report checksum from new directory; verify all mapped historical file hashes; ensure old paths are absent and new paths present; compare file counts and no unexpected extra/missing files.
4. Run complete gate:
   - `bash scripts/verify.sh` (must exit 0; reports 47 canonical IDs, 28 skills + 5 guide pairs, runner safety, no tracked kit reports, Pass 9 tests 15, Pass 7E4 runner tests 9, helper tests 23, shell syntax on new runner path).
   - `python3 evaluation/source-completeness/validate_registers.py` (or approved path; state counts match); optional `--check-urls` separately if network is approved.
   - `git diff --check`; inspect `git status --short`; confirm no unintended changes outside map.
5. Independent review: fresh reviewer checks `REPOSITORY_RENAME_MAP.csv` against tree, `PATH_REFERENCE_INVENTORY.csv` active rows, raw evidence hash equality, report/manifest integrity, and canonical-ID/skill counts.
6. Only after explicit maintainer authorization: commit migration as one atomic revision (or approved phase commits), push/PR and observe GitHub Actions `Verify` run `bash scripts/verify.sh`. Do not force-push or rewrite history.

## 4. Change-set summary

- 362 moved/renamed files: 86 skill files, 248 Pass 7E4 files, 13 Pass 9 files, 10 Pass 11 files, 3 docs, 2 root review/closure docs.
- 80 mapped directories.
- 9 existing files edited in place: `.gitignore`, `README.md`, `docs/MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md`, `docs/results/RESULTS.md`, `scripts/verify.sh`, `scripts/verify_repo.py`, `scripts/update_checksums.py`, `scripts/tests/test_verify_repo.py`, `SHA256SUMS`.
- 2 new artifacts: `docs/history/work-package-index.md`, `evaluation/ruby-runtime-compatibility/package_manifest.csv`.
- 897 path-reference occurrences in historical-byte files preserved across 77 files; these span the 220-file report, 8 supplemental files, 9 snapshots and preserved historical narrative/data rows (the count is occurrences, not files).

## 5. Unresolved decisions

| ID | Decision | Recommendation / impact |
|---|---|---|
| ND-01 | Pass 11 work is uncommitted relative to baseline `c50e9e4`; commit/push Pass 11 first or include working-tree changes in naming migration? | **Blocking.** Commit/push Pass 11 with explicit authorization and green CI first; do not mix content and naming. |
| ND-02 | Approve `evaluation/source-completeness/` as target for 8 Pass 11 CSVs, `build_registers.py` and `validate_registers.py` (not in pre-listed target structure). | Recommend approve; alternatively name under `evaluation/agent-skills/` only if owner wants strict pre-listed tree. |
| ND-03 | Approve `PASS11_SOURCE_COMPLETENESS_CLOSURE.md` → `docs/reviews/source-completeness-closure-2027-01.md`. | Recommend approve; alternatives: `docs/evaluation/source-completeness-closure-2027-01.md`. |
| ND-04 | Approve flattening 28 skill directories to `skills/ruby/<skill>/` and renaming `SKILL_MANIFEST.csv` → `skill_manifest.csv`. | Recommend approve; preserves official discovery at `skills/ruby/` and 28 skill names/IDs. |
| ND-05 | Update one path string in 28 `references/EVIDENCE_AND_SOURCES.md` files vs preserve 28 skill evidence bytes exactly. | Recommend path-only update; alternatively preserve bytes and accept stale historical report path via index. All other skill content remains unchanged. |
| ND-06 | Retain env vars (`PASS7E4_OUTPUT_DIR`, `PASS7E2_EXPECTED_VERSION`), Ruby internal identifiers, provenance/data labels and runner `"Pass 7E4"` label as stable exceptions. | Recommend retain now; any future rename must be a separate behavior-change task with compatibility tests. |
| ND-07 | Preserve all report narrative Markdown and `SHA256SUMS` byte-identically (stale old paths inside archive) vs rewrite narrative paths and regenerate report manifest. | Recommend preserve byte-identically; point active docs/index to new paths. If rewrite approved, do separate change and regenerate report then root manifests. |
| ND-08 | Grandfather existing non-Pass legacy filenames (`docs/MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md`, `docs/results/RESULTS.md`, `references/RULE_GUIDE.md`, `references/EVIDENCE_AND_SOURCES.md`). | Recommend grandfather in this migration; optional later documentation naming pass. |
| ND-09 | Retain or archive/remove this proposal package after approval; include in root manifest if retained. | Recommend retain as `docs/proposals/repository-naming-normalization/` and add to root manifest via update_checksums; no deletion without explicit approval. |
| ND-10 | Active runtime manifest scope: 10 operational files, with old 18-entry manifest preserved as historical snapshot. | Recommend approve; report/artifact manifests remain separate preserved records. |
