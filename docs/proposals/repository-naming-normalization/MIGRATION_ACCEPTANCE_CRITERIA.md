# Migration Acceptance Criteria (Proposal)

- **Status:** DESIGN ONLY — criteria to be satisfied before the naming migration is accepted
- **Baseline:** `c50e9e421f8cfab348642a90df7a9104b13a8e17` plus approved Pass 11 commit
- **Design recommendation:** **`APPROVE WITH FINDINGS`**; implementation requires closure of `ND-01`–`ND-10` as applicable.

## 1. Preconditions and scope

- **AC-01 (authorized frozen baseline):** `ND-01` is resolved; Pass 11 work is committed/pushed with explicit authorization (or owner explicitly approves an alternative baseline); pre-migration `git status --short` is clean and recorded; migration begins from the recorded `PRE_MIGRATION_SHA`.
- **AC-02 (no mixed content):** Migration changes are limited to path/name moves and the reference updates in `REPOSITORY_RENAME_MAP.csv` / `PATH_REFERENCE_INVENTORY.csv`; no unrelated extraction, behavior, wording, skill-contract or certification-result changes occur.
- **AC-03 (mapping completeness and uniqueness):** Every row in `REPOSITORY_RENAME_MAP.csv` is applied; no destination collision; every moved old path is absent and every new path present; only the 2 listed migration-created files are new; the 9 in-place edited files contain only mapped reference changes plus root manifest regeneration. Applied file count: 362 moves/renames; directory count 80; in-place 9; new 2.

## 2. Target structure and naming

- **AC-04 (target structure):** The following exist exactly:
  - `skills/ruby/` with `README.md`, `skill_manifest.csv`, and 28 skill directories directly under it (`skills/ruby/<skill>/SKILL.md`, `references/RULE_GUIDE.md`, `references/EVIDENCE_AND_SOURCES.md`), with no remaining `skills/ruby-agent-skills-pass8b/` and no nested `skills/ruby/skills/`;
  - `evaluation/agent-skills/{activation,task-benchmark,adjudication,execution,execution/tests}/` with the 13 mapped files;
  - `evaluation/ruby-runtime-compatibility/` with 10 operational files + `package_manifest.csv` + `tests/test_runtime_matrix_runner.py`;
  - `evaluation/source-completeness/` with 8 renamed CSVs + `build_registers.py` + `validate_registers.py` (pending `ND-02`);
  - `evaluation/history/pass7e4/{pre-execution-bundle,report,supplemental}/` with 9/220/8 files;
  - `docs/inventory/ruby-engineering-knowledge-inventory.md`, `docs/evaluation/agent-skill-task-evaluation-protocol.md`, `docs/evaluation/local-agent-evaluation-guide.md`, `docs/reviews/repository-hardening-2027-01.md`, `docs/reviews/source-completeness-closure-2027-01.md` (pending `ND-03`), `docs/history/work-package-index.md`.
- **AC-05 (no active Pass paths):** No active target path contains `Pass<n>`, `PASS<n>` or `pass<n>` except:
  - historical paths under `evaluation/history/pass7e4/` required by this design;
  - historical names inside historical content;
  - explicitly approved stable exceptions (`ND-06`) and grandfathered non-Pass names (`ND-08`);
  - this approved proposal package if retained (`ND-09`).
- **AC-06 (official discovery intact):** 28 skill directories remain discoverable under `skills/ruby/` with valid `SKILL.md` frontmatter (`name:` and `description:`), manifest matches directory names, no `Use when when` wording, and guide parity remains 5 byte-identical pairs.

## 3. Preservation invariants

- **AC-07 (skills/canonical IDs):** All 28 skills and all 47 canonical Ruby IDs remain unchanged and uniquely mapped; `SKILL.md` and `references/RULE_GUIDE.md` are byte-identical; skill names/descriptions/canonical IDs unchanged; if `ND-05` approved, only the report path string changes in the 28 `references/EVIDENCE_AND_SOURCES.md` files, and no canonical content changes.
- **AC-08 (raw Pass 7E4 evidence byte-for-byte):** All 220 report files are byte-identical in `evaluation/history/pass7e4/report/`; all 8 supplemental files are byte-identical in `evaluation/history/pass7e4/supplemental/`; all 9 pre-execution snapshot files are byte-identical in `evaluation/history/pass7e4/pre-execution-bundle/`. Explicit per-file pre/post SHA-256 comparison passes; `git diff --find-renames` shows no content modification for these trees.
- **AC-09 (original checksum records):** Report-local `SHA256SUMS` is byte-identical (SHA-256 `5d28572f74d25f224a4502663707c741854455450f0b533d595a63780b9374bb`) and verifies 219/219 from its new directory; original bundle manifest is byte-identical (SHA-256 `05c062113eb2a2faa5674eb6945f3c49502fecf5a465a8b804796da922324e2e`) with 18 original entries; supplemental manifest hash unchanged (`4366fd09...`). Historical snapshots retain pre-execution statuses (`OPEN`/`BLOCKED`/`NOT_RUN`) without editing; final G3 report evidence remains byte-identical and distinct.
- **AC-10 (historical results and provenance unchanged):** Final report status/counts remain 12/12 × 2, 185 runs / 416 assertions / 0 failures / 0 errors / 1 `ri` skip per runtime; conditional G3 decision unchanged; Pass 11 counts remain 8 G1 rows/7 limitations/6 inline/8 source/47 IDs/45-1-1 G2/9-16-18-4 provenance/121-76 crosswalk; historical commit hashes, owner approval wording and non-recovery boundary unchanged.
- **AC-11 (historical inventory preservation):** `docs/inventory/ruby-engineering-knowledge-inventory.md` historical sections and older addenda remain verbatim; only the 14 active pointer references are updated; 17 historical references remain preserved; no old work-package label is rewritten.
- **AC-12 (license and unrelated files):** `LICENSE` remains unchanged with MIT text; `samples/` and `docs/guides/` are unchanged; all unrelated developer/local state (`.ai-kit/`, `.remember/`, `.ruby-lsp/`, local results) is preserved and no unexpected files are modified/deleted.

## 4. References and consumers

- **AC-13 (reference inventory applied):** For `PATH_REFERENCE_INVENTORY.csv`:
  - all 438 `UPDATE_REFERENCE` rows in 52 active files are resolved to matching target paths/names in `REPOSITORY_RENAME_MAP.csv`;
  - all 54 `PRESERVE_STABLE_INTERFACE` rows (env vars/internal names/labels) remain intact; `PASS7E4_OUTPUT_DIR` and `PASS7E2_EXPECTED_VERSION` contracts still work;
  - all 897 `PRESERVE_IMMUTABLE_BYTES` occurrences remain inside byte-identical historical files;
  - all 21 `PRESERVE_HISTORICAL_TEXT` occurrences remain as historical/legacy references (except approved README path-map updates if any);
  - 362 root-manifest path references are regenerated by `scripts/update_checksums.py`, not hand-edited.
- **AC-14 (hard-coded consumer updates):** `scripts/verify.sh` (report/bundle/test/skill/guide/runner paths and flattened skill loop), `scripts/verify_repo.py` (four constants, skip list, runner default candidate), `scripts/update_checksums.py` (report path, excluded results dir), `scripts/tests/test_verify_repo.py`, `evaluation/ruby-runtime-compatibility/tests/test_runtime_matrix_runner.py`, `evaluation/agent-skills/execution/tests/test_validate_results.py`, `evaluation/source-completeness/{build_registers.py,validate_registers.py}` and `.gitignore` are updated; no old active path remains in executable code/config.
- **AC-15 (documentation links):** `python3 scripts/verify_repo.py markdown-links` passes with zero broken relative links; updated README/master/evaluation guide/review docs resolve; historical report/supplemental docs remain byte-identical and no broken relative Markdown links are introduced.
- **AC-16 (Pass 11 regeneration):** Running the renamed builder regenerates all 8 registers deterministically at the approved paths; renamed validator passes static checks; all `register_provenance` values remain `PASS11_NEW_*`/non-historical declarations; no historical Pass 7D8/7D9 recovery is claimed.

## 5. Verification commands and expected evidence

| Check | Command (from repository root after migration) | Expected result |
|---|---|---|
| Root manifest | `sha256sum -c SHA256SUMS` | exit 0; all recorded target paths verify |
| Report manifest | `(cd evaluation/history/pass7e4/report && sha256sum -c SHA256SUMS)` | exit 0; 219/219 entries; manifest hash `5d28572f...` |
| Active runtime manifest | `python3 scripts/verify.sh` or manifest check in `verify_repo.py` path | 10/10 active files verify; original historical manifest unchanged 18 entries |
| Full repository gate | `bash scripts/verify.sh` | exit 0; 47 canonical IDs; 28 skills + valid frontmatter; 5 guide pairs; runner safety pass; no tracked `.ai-kit/reports`; shell syntax pass |
| Pass 9 tests | `PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s evaluation/agent-skills/execution/tests` | 15 tests `OK` |
| Pass 7E4 runner tests | `PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s evaluation/ruby-runtime-compatibility/tests` | 9 tests `OK` |
| Helper tests | `PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s scripts/tests` | 23 tests `OK` |
| Pass 11 validator | `python3 evaluation/source-completeness/validate_registers.py` | PASS; G1 8/8, limitations 7/7, rule registers 47/47, 9/16/18/4 provenance, 45/1/1 dispositions, crosswalk 121/76 |
| Pass 11 URL check | `python3 evaluation/source-completeness/validate_registers.py --check-urls` (network approved) | 76/76 HTTP 200 or recorded environmental block; not required for static path migration |
| Link check | `python3 scripts/verify_repo.py markdown-links` | 0 broken links |
| License check | `python3 scripts/verify_repo.py license` | MIT text present |
| Runner safety | `python3 scripts/verify_repo.py runner-safety` | exits 64/73 contract; no default dir created; existing evidence preserved |
| Tracked local state | `python3 scripts/verify_repo.py tracked-kit-reports` | no tracked files under `.ai-kit/reports/` |
| Diff hygiene | `git diff --check`; `git status --short`; `git diff --stat`; `git diff --find-renames --summary` | no whitespace errors; only mapped changes; historical trees pure renames; no unexpected files |
| CI | authorized push/PR → GitHub Actions `Verify` runs `bash scripts/verify.sh` | green workflow; no push without explicit authorization |

## 6. Rollback acceptance

- **AC-17 (rollback readiness):** `ROLLBACK_PLAN.md` is approved; pre-migration hashes and `PRE_MIGRATION_SHA` are recorded before migration; rollback verification commands in that plan are known and expected to restore baseline counts (362 old mapped paths, report 220 / supplemental 8 / snapshots 9 / skills 86 / IDs 47 / tests 15+9+23 / report manifest hash / root manifest baseline hash).

## 7. Approval and final recommendation

- **AC-18 (decisions recorded):** All applicable `ND-01`–`ND-10` decisions are answered by the owner and recorded; unanswered blocking decisions prevent implementation.
- **AC-19 (independent sign-off):** A fresh independent reviewer verifies the mapping, reference inventory, preservation hashes, test results and CI evidence; no self-reported completion.
- **AC-20 (no premature claims):** Approval of this design does not claim migration performed, gates changed, skills certified or historical artifacts recovered. Current overall certification remains `CONDITIONAL PASS` with G3 conditional and G4 open.
- **Final design recommendation:** **`APPROVE WITH FINDINGS`** — approve the design and prescribed migration sequence subject to closing `ND-01` (freeze Pass 11) and resolving the listed destination/exception decisions; reject implementation until those findings are recorded.
