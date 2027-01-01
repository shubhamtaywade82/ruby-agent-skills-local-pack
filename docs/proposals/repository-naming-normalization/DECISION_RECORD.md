# Naming Normalization Decision Record

- **Artifact status:** Owner decisions recorded — ND-01–ND-10 `APPROVED` (ND-01 approved with documented baseline exception)
- **Repository:** `ruby-agent-skills-local-pack` (`origin` = `https://github.com/shubhamtaywade82/ruby-agent-skills-local-pack.git`)
- **Observed discovery baseline:** `c50e9e421f8cfab348642a90df7a9104b13a8e17`
- **Approved `PRE_MIGRATION_SHA`:** `eeac58942c7b9fc1ef255f0c669281a1e2a019f1`
- **Current local HEAD inspected:** `eeac58942c7b9fc1ef255f0c669281a1e2a019f1` (`main`; parent `03cb0eefcfba75bff21f1757aacbf05275fe5da2` = current `origin/main`; ahead 1)
- **Owner authorization / approval date:** `2027-01-01`
- **Design phase:** **COMPLETE**
- **Naming migration implementation:** **AWAITING SEPARATE AUTHORIZATION — governance gate closed, migration NOT authorized**
- **Migration executed:** NO — no naming rename, move, delete, flatten or historical relocation has been performed
- **Final design recommendation:** **`APPROVE WITH FINDINGS`**
- **Decision rule:** Each `ND` item is marked `APPROVED`, `REJECTED` or `DEFERRED` by the project owner. `ND-01` is `APPROVED` only under the explicit documented baseline exception below; `PRE_MIGRATION_SHA` is recorded. Closing ND-01 does not authorize execution of the filesystem migration.

> **Owner freeze authorization:** The owner authorized the Pass 11 freeze and commit process on 2027-01-01. ND-01 remains a hard implementation gate until all six gate conditions are satisfied or explicitly waived and `PRE_MIGRATION_SHA` is recorded. Following local audit, the owner granted **Option A: `APPROVE BASELINE EXCEPTION`** and corrected the baseline SHA from `03cb0ee` to `eeac58942c7b9fc1ef255f0c669281a1e2a019f1`.

## 1. Decision summary

| ID | Decision | Owner decision (2027-01-01) | Status | Approved scope | Hard implementation gate |
|---|---|---|---|---|---|
| ND-01 | Freeze Pass 11 working-tree changes as a dedicated Pass 11 commit before migration; record commit SHA and clean working tree | `APPROVED — APPROVE BASELINE EXCEPTION (Option A)` | `APPROVED` (documented exception) | Accept `PRE_MIGRATION_SHA=eeac58942c7b9fc1ef255f0c669281a1e2a019f1` as pre-migration baseline; waive only the dedicated Pass 11-only commit requirement; document mixed-scope commit `e9ef9ce`; no migration execution authorization | Gate closed; migration still requires separate authorization |
| ND-02 | Approve `evaluation/source-completeness/` as target for 8 Pass 11 registers, `build_registers.py` and `validate_registers.py` | `APPROVED` | `APPROVED` | Use `evaluation/source-completeness/` for the Pass 11 source-completeness registers and scripts during the future naming migration | No (implementation scope) |
| ND-03 | Approve `PASS11_SOURCE_COMPLETENESS_CLOSURE.md` → `docs/reviews/source-completeness-closure-2027-01.md` | `APPROVED` | `APPROVED` | Use `docs/reviews/source-completeness-closure-2027-01.md` for the Pass 11 closure report | No (implementation scope) |
| ND-04 | Flatten 28 skill directories to `skills/ruby/<skill>/` and rename `SKILL_MANIFEST.csv` → `skill_manifest.csv` | `APPROVED` | `APPROVED` | Flatten the 28 skill directories into `skills/ruby/<skill>/` and rename the skill manifest to `skill_manifest.csv` | No (implementation scope) |
| ND-05 | Update one report-path string in 28 `references/EVIDENCE_AND_SOURCES.md` files; preserve all other skill content | `APPROVED` | `APPROVED` | Update the relevant report-path reference in the 28 skill evidence documents; preserve all unrelated skill content | No (implementation scope) |
| ND-06 | Retain `PASS7E4_OUTPUT_DIR`, `PASS7E2_EXPECTED_VERSION`, Ruby internal identifiers, provenance/data labels and runner `"Pass 7E4"` label as stable exceptions | `APPROVED` | `APPROVED` | Preserve the approved environment-variable names, Ruby internal identifiers, provenance/data labels and runner label as stable compatibility exceptions | No (implementation scope) |
| ND-07 | Preserve historical report narrative and report `SHA256SUMS` byte-identically (stale old paths inside archive resolved by index) | `APPROVED` | `APPROVED` | Preserve historical report narratives, raw evidence and report `SHA256SUMS` byte-identically according to the approved preservation plan | No (implementation scope) |
| ND-08 | Grandfather non-Pass legacy filenames (`docs/MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md`, `docs/results/RESULTS.md`, `references/RULE_GUIDE.md`, `references/EVIDENCE_AND_SOURCES.md`) | `APPROVED` | `APPROVED` | Grandfather the legacy filenames identified in the proposal; do not rename them as part of this normalization | No (implementation scope) |
| ND-09 | Retain proposal package under `docs/proposals/repository-naming-normalization/` after approval and include it in future root manifest regeneration | `APPROVED` | `APPROVED` | Retain the complete proposal package under `docs/proposals/repository-naming-normalization/` and include it in future root-manifest regeneration | No (implementation scope) |
| ND-10 | Approve active runtime manifest scope: 10 operational files in `evaluation/ruby-runtime-compatibility/package_manifest.csv`; original 18-entry manifest preserved in history | `APPROVED` | `APPROVED` | Use the proposed 10-entry active runtime manifest while preserving the original 18-entry manifest in historical records | No (implementation scope) |

The owner approvals above are approvals of the proposed design choices only. They do not authorize implementing the naming migration, pushing commits, or changing repository certification.

## 2. ND-01 gate closure record

`ND-01` is closed as `APPROVED` under the explicit baseline exception granted below. The original dedicated Pass 11-only commit requirement is waived **only** for that requirement; no other gate condition or authorization is waived.

| # | Required condition | Final status | Evidence / reason |
|---|---|---|---|
| 1 | Explicit owner authorization to commit the Pass 11 changes | **SATISFIED / OWNER AUTHORIZATION RECORDED** | Owner freeze authorization dated 2027-01-01; owner subsequently granted Option A baseline exception. No uncommitted Pass 11 changes exist; Pass 11 changes are already committed. |
| 2 | A dedicated Pass 11 commit whose message/scope contains only Pass 11 source-completeness deliverables and pre-existing Pass 11 documentation/manifest updates | **WAIVED BY EXPLICIT OWNER DECISION (Option A)** | Historical commit `e9ef9ce44d4a7217ed77baeb20a2ecbe26954c73` contains **15 Pass 11-scope files and 8 naming-proposal files** in the same commit. The owner explicitly waived the dedicated Pass 11-only commit requirement and directed that history not be rewritten. `e9ef9ce` is **not** represented as a dedicated Pass 11 commit. |
| 3 | Resulting Pass 11 commit SHA recorded as `PRE_MIGRATION_SHA` | **SATISFIED — CORRECTED BASELINE RECORDED** | `PRE_MIGRATION_SHA=eeac58942c7b9fc1ef255f0c669281a1e2a019f1`. This is the current local HEAD identified by the repository audit, not `03cb0ee`; `03cb0ee` is the parent commit and current `origin/main` and omits the latest governance decision record. |
| 4 | Clean working-tree state at the approved baseline | **SATISFIED** | `git status --short` is empty at `eeac58942c7b9fc1ef255f0c669281a1e2a019f1`; branch `main`; `main...origin/main [ahead 1]`; working tree clean. |
| 5 | Baseline verification recorded: `bash scripts/verify.sh`, `python3 evaluation/pass11/validate_pass11.py`, root/report checksums, file counts | **SATISFIED** | Pass 11 validator: `PASS: Pass 11 validation succeeded` (8/8 G1 items, 7/7 limitations, 6 inline boundary rows, 8 source rows, 47/47 unique canonical IDs, provenance 9/16/18/4, G2 dispositions 45/1/1, 121 memberships/76 URLs). Full verification: `All checks passed` (18/18 bundle entries, 47 canonical IDs, 77 Markdown links across 132 files, runner safety, no tracked kit reports, 15 Pass 9 tests + 9 Pass 7E4 tests + 23 helper tests, 28 skills, 5 guide pairs, shell syntax). Root `SHA256SUMS` hash `db8a199a9505d995e160ccf399c19dadca1a44403c96c3700c9fd55caf20b523` (639 entries) and report `SHA256SUMS` hash `5d28572f74d25f224a4502663707c741854455450f0b533d595a63780b9374bb` (219 entries) verified. `git diff --check` clean. Tracked files: 640; tracked directories: 240. |
| 6 | No naming-proposal references accidentally included in Pass 11 commit unless owner explicitly approves; proposal package remains separate from Pass 11 commit | **DOCUMENTED / WAIVED BY EXPLICIT OWNER DECISION (Option A)** | `e9ef9ce` includes 8 proposal files in the same commit as Pass 11 files. The mixed-scope history is documented transparently; the owner explicitly approved the baseline exception and directed no history rewrite. ND-09 approves retaining the proposal package. |

### 2.1 Owner baseline exception decision — resolved

**Question:** Should the existing clean HEAD `03cb0eefcfba75bff21f1757aacbf05275fe5da2` be accepted as `PRE_MIGRATION_SHA`, with an explicit waiver of the original requirement for a dedicated Pass 11-only commit, given that the Pass 11 work already exists in the mixed-scope `e9ef9ce` commit?

**Owner decision:** **Option A — `APPROVE BASELINE EXCEPTION`**, with corrected approved baseline:

`PRE_MIGRATION_SHA=eeac58942c7b9fc1ef255f0c669281a1e2a019f1`

The owner corrected the proposed baseline from `03cb0ee` to `eeac589` because `03cb0ee` is the parent commit and current `origin/main` and would omit the latest governance decision record. The owner explicitly waived the requirement for a separate Pass 11-only commit because:

- Pass 11 changes already exist in historical commit `e9ef9ce`.
- `e9ef9ce` contains 15 Pass 11-scope files and 8 naming-proposal files.
- Existing commit history must not be rewritten to manufacture a clean separation.
- Subsequent governance commits record the naming-normalization decisions.
- The latest local working tree is clean.
- Pass 11 validation and full repository verification have passed.

The original mixed-scope commit `e9ef9ce` and this explicit exception are documented transparently. `e9ef9ce` is **not** a dedicated Pass 11 commit. Closing ND-01 makes the migration governance-ready; it does **not** authorize migration execution. A separate explicit implementation authorization is required before any rename, move, flatten, delete or modification for the naming migration.

## 3. Controls to preserve

- **Historical evidence immutability:** Byte-identical moves for the 220-file Pass 7E4 report, 8-file supplemental handoff and 9-file pre-execution snapshot bundle must be verified by pre-move and post-move checksums. New navigation/index documents explain historical paths; they do not rewrite original evidence.
- **Independent reversibility:** Keep `REPOSITORY_RENAME_MAP.csv`, `PATH_REFERENCE_INVENTORY.csv` and `ROLLBACK_PLAN.md` as migration inputs. Do not delete old-path compatibility information until new paths, references, manifests, runner, tests and CI have all passed verification.
- **No self-reported completion:** The migration review must independently verify moves, references, historical hashes, manifests, runtime runner, validators, skill checks, sample-kit checks and repository verification before approval.
- **Implementation authorization boundary:** ND-01–ND-10 approve design choices and close the governance gate only. No naming migration, push, PR, merge, release, deployment or certification change is authorized.

## 4. Phase completion criteria

Discovery and design are complete. The naming-normalization implementation phase is complete only when separately authorized and:

1. All `ND` decisions are recorded and approved, with `ND-01` approved under its documented baseline exception and `PRE_MIGRATION_SHA` recorded.
2. All approved moves and renames in `REPOSITORY_RENAME_MAP.csv` are applied.
3. Every active reference resolves and all mapped historical bytes remain byte-identical.
4. Manifests and checksums are regenerated and verified in the required order.
5. Runtime runner, validators, skill checks, sample-kit checks and repository verification pass.
6. The final migration review approves the resulting repository state.
7. Any required commit/push has separate explicit authorization; no push occurs from this governance phase.

## 5. Owner decision log

| Date (UTC) | Decision ID | Owner decision | Owner / authority | Rationale / scope / conditions |
|---|---|---|---|---|
| 2027-01-01 | ND-01 | Freeze authorization granted (conditional, initial) | Repository owner — execution authorization prompt | Authorized inspecting/validating Pass 11 changes and creating a dedicated Pass 11 freeze commit; full approval awaited six gate conditions and `PRE_MIGRATION_SHA`. Blocked by mixed existing commit `e9ef9ce`; no dedicated commit was created. |
| 2027-01-01 | ND-01 | `APPROVED — APPROVE BASELINE EXCEPTION (Option A)` | Repository owner — follow-up decision correcting baseline | Approved `PRE_MIGRATION_SHA=eeac58942c7b9fc1ef255f0c669281a1e2a019f1` (not `03cb0ee`); waives only the dedicated Pass 11-only commit requirement; records mixed-scope `e9ef9ce`; requires no history rewrite; naming migration execution remains unauthorized pending separate authorization. |
| 2027-01-01 | ND-02 | `APPROVED` | Repository owner — explicit execution authorization prompt | Use `evaluation/source-completeness/` for Pass 11 registers/scripts in future migration. |
| 2027-01-01 | ND-03 | `APPROVED` | Repository owner — explicit execution authorization prompt | Use `docs/reviews/source-completeness-closure-2027-01.md` for the Pass 11 closure report in future migration. |
| 2027-01-01 | ND-04 | `APPROVED` | Repository owner — explicit execution authorization prompt | Flatten 28 skill dirs to `skills/ruby/<skill>/` and rename manifest to `skill_manifest.csv` in future migration. |
| 2027-01-01 | ND-05 | `APPROVED` | Repository owner — explicit execution authorization prompt | Update report-path reference in 28 evidence documents; preserve unrelated skill content. |
| 2027-01-01 | ND-06 | `APPROVED` | Repository owner — explicit execution authorization prompt | Preserve approved environment-variable names, Ruby internal identifiers, provenance/data labels and runner `Pass 7E4` label as stable exceptions. |
| 2027-01-01 | ND-07 | `APPROVED` | Repository owner — explicit execution authorization prompt | Preserve historical report narratives, raw evidence and report `SHA256SUMS` byte-identically per approved plan. |
| 2027-01-01 | ND-08 | `APPROVED` | Repository owner — explicit execution authorization prompt | Grandfather legacy filenames identified in proposal; do not rename in this normalization. |
| 2027-01-01 | ND-09 | `APPROVED` | Repository owner — explicit execution authorization prompt | Retain proposal package under `docs/proposals/repository-naming-normalization/` and include in future root-manifest regeneration. |
| 2027-01-01 | ND-10 | `APPROVED` | Repository owner — explicit execution authorization prompt | Use 10-entry active runtime manifest; preserve original 18-entry manifest in historical records. |

## 6. Current status statement

- **Design:** complete (`APPROVE WITH FINDINGS`).
- **Owner decisions:** ND-01–ND-10 `APPROVED`; ND-01 approved with documented baseline exception (Option A).
- **Approved baseline:** `PRE_MIGRATION_SHA=eeac58942c7b9fc1ef255f0c669281a1e2a019f1` (`main` local HEAD at audit; parent `03cb0eefcfba75bff21f1757aacbf05275fe5da2` = `origin/main`; branch ahead 1; not pushed).
- **Pass 11 source files:** already committed in mixed-scope commit `e9ef9ce44d4a7217ed77baeb20a2ecbe26954c73`; original mixed scope documented; dedicated Pass 11-only commit requirement explicitly waived.
- **Dedicated Pass 11 freeze commit:** not created; waiver recorded. `e9ef9ce` is not represented as dedicated.
- **Implementation:** **AWAITING SEPARATE AUTHORIZATION** — governance gate closed; no naming migration started; no files renamed, moved, flattened, deleted or modified for naming normalization.
- **Governance-record persistence:** this decision-record amendment and its required root checksum update are persisted in a separate local governance-only commit after verification (commit SHA reported in final execution report; this file cannot contain its own commit SHA without another commit; not pushed).
- **Existing repository files:** no Pass 11 or proposal content changed in this governance update except this `DECISION_RECORD.md` and regenerated root `SHA256SUMS`; report `SHA256SUMS` remains byte-identical.
- **Certification gates:** unchanged — G1/G2 closed within recorded owner-approved limitations, G3 conditional, G4 open; overall certification remains `CONDITIONAL PASS`; 28 skills remain `DRAFT_NOT_TECHNICALLY_CERTIFIED`.
- **Proposal document note:** The other eight proposal documents were authored during the design phase and retain design-phase wording such as "unresolved decisions" or "pending"; this decision record is the authoritative owner-decision record for ND-01–ND-10 and no material scope contradiction was found.
- **Remote operations:** none performed; no push, PR, merge, release or deployment.
