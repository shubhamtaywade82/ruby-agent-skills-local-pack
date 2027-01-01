# Naming Normalization Decision Record

- **Artifact status:** Owner decisions recorded — ND-02–ND-10 `APPROVED`; ND-01 `DEFERRED / BLOCKED` (freeze authorization granted, baseline exception decision pending)
- **Repository:** `ruby-agent-skills-local-pack` (`origin` = `https://github.com/shubhamtaywade82/ruby-agent-skills-local-pack.git`)
- **Observed discovery baseline:** `c50e9e421f8cfab348642a90df7a9104b13a8e17`
- **Current HEAD inspected:** `03cb0eefcfba75bff21f1757aacbf05275fe5da2` (`main`)
- **Owner authorization date:** `2027-01-01`
- **Design phase:** **COMPLETE**
- **Implementation phase:** **BLOCKED**
- **Migration executed:** NO — no naming rename, move or delete has been performed
- **Final design recommendation:** **`APPROVE WITH FINDINGS`**
- **Decision rule:** Each `ND` item is marked `APPROVED`, `REJECTED` or `DEFERRED` by the project owner. `ND-01` remains a hard implementation gate and is **not** fully `APPROVED` until all six gate conditions below are satisfied and independently verified.

> **Owner freeze authorization:** The owner has authorized the dedicated Pass 11 freeze and commit process. ND-01 remains a hard implementation gate and will be marked APPROVED only after all six gate conditions have been independently verified and `PRE_MIGRATION_SHA` has been recorded.

## 1. Decision summary

| ID | Decision | Owner decision (2027-01-01) | Status | Approved scope | Hard implementation gate |
|---|---|---|---|---|---|
| ND-01 | Freeze Pass 11 working-tree changes as a dedicated Pass 11 commit before migration; record commit SHA and clean working tree | Freeze authorization granted; baseline exception decision pending (Options A/B) | `DEFERRED / BLOCKED` — **not APPROVED** | Owner authorized freeze process only; dedicated-commit requirement unresolved | **YES — blocks all filesystem migration** |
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

## 2. ND-01 gate details and current evaluation

`ND-01` is a hard gate. It may move to fully `APPROVED` only when all six conditions are recorded and independently verified:

| # | Required condition | Current status | Evidence / reason |
|---|---|---|---|
| 1 | Explicit owner authorization to commit the Pass 11 changes | **PARTIAL** | Owner freeze authorization dated 2027-01-01 is recorded above. However, the previously observed working tree (4 modified tracked files + 11 untracked Pass 11 files) is no longer present as uncommitted work: `git status --short` is clean at `03cb0ee`. |
| 2 | A dedicated Pass 11 commit whose message/scope contains only Pass 11 source-completeness deliverables and pre-existing Pass 11 documentation/manifest updates | **NOT SATISFIED** | Historical commit `e9ef9ce44d4a7217ed77baeb20a2ecbe26954c73` (empty message, child of `c50e9e4`) contains **15 Pass 11 files and 8 naming-proposal files in the same commit**. `03cb0eefcfba75bff21f1757aacbf05275fe5da2` adds `DECISION_RECORD.md`. There are no uncommitted Pass 11 changes left to stage into a dedicated new commit. |
| 3 | Resulting Pass 11 commit SHA recorded as `PRE_MIGRATION_SHA` | **NOT SATISFIED** | No valid dedicated Pass 11 commit exists. `03cb0ee` is the governance commit on top of mixed `e9ef9ce`; `c50e9e4` remains the historical discovery baseline. No invalid `PRE_MIGRATION_SHA` is recorded. |
| 4 | Clean working-tree state at the dedicated Pass 11 commit | **NOT SATISFIED / NOT VERIFIABLE** | Current working tree was clean at `03cb0ee` (`git status --short` empty), but `03cb0ee` is not a dedicated Pass 11 commit and `e9ef9ce`/`03cb0ee` include proposal-package files. |
| 5 | Baseline verification recorded: `bash scripts/verify.sh`, `python3 evaluation/pass11/validate_pass11.py`, root/report checksums, file counts | **SATISFIED for current HEAD `03cb0ee`** | Pass 11 validator: `PASS: Pass 11 validation succeeded` (8/8 G1 items, 7/7 limitations, 6 inline boundary rows, 8 source rows, 47/47 unique canonical IDs, provenance 9/16/18/4, G2 dispositions 45/1/1, 121 memberships/76 URLs). Full verification: `All checks passed` (18/18 bundle entries, 47 canonical IDs, 77 Markdown links across 132 files, runner safety, no tracked kit reports, 15 Pass 9 tests + 9 Pass 7E4 tests + 23 helper tests, 28 skills, 5 guide pairs, shell syntax). Root `SHA256SUMS` hash `b2227aabd4911cef8bc4c8f2c8dd4fe2f473af1d8aeed5825652762f7fd5a404` (630 entries) and report `SHA256SUMS` hash `5d28572f74d25f224a4502663707c741854455450f0b533d595a63780b9374bb` (219 entries) verified. `git diff --check` clean. Tracked files: 640; tracked directories: 240. |
| 6 | No naming-proposal references accidentally included in Pass 11 commit unless owner explicitly approves; proposal package remains separate from Pass 11 commit | **NOT SATISFIED** | `e9ef9ce` includes 8 proposal files (`NAMING_STANDARD.md`, `WORK_PACKAGE_INDEX.md`, `REPOSITORY_RENAME_MAP.csv`, `PATH_REFERENCE_INVENTORY.csv`, `HISTORICAL_EVIDENCE_PRESERVATION_PLAN.md`, `REPOSITORY_MIGRATION_PLAN.md`, `ROLLBACK_PLAN.md`, `MIGRATION_ACCEPTANCE_CRITERIA.md`) in the same commit as Pass 11 files. ND-09 approves retaining the proposal package, but it does not retroactively make the mixed historical commit a dedicated Pass 11 commit. |

**Current Blocking Deviation:** The repository history already contains `e9ef9ce`, which mixes Pass 11 deliverables with 8 naming-proposal files, and current `HEAD 03cb0ee` adds the decision record. The working tree is clean, so there is no Pass 11 working-tree change to commit. Authorized task constraints prohibit amending/rewriting `e9ef9ce`, deleting or moving the proposal package, or creating a misleading empty "dedicated" commit. Therefore ND-01 cannot be closed in this run and **no `PRE_MIGRATION_SHA` is assigned**. The naming migration remains blocked.

### 2.1 Required owner decision — ND-01 baseline exception

**Should the existing clean HEAD `03cb0ee` be accepted as `PRE_MIGRATION_SHA`, with an explicit waiver of the original requirement for a dedicated Pass 11-only commit, given that the Pass 11 work already exists in the mixed-scope `e9ef9ce` commit?**

- **A. `APPROVE BASELINE EXCEPTION`** — accept the current clean HEAD as the pre-migration baseline, document the mixed-scope commit history and waive only the dedicated-commit requirement.
- **B. `KEEP ND-01 DEFERRED`** — do not waive the dedicated-commit requirement. Preserve the current repository state and wait for a separately approved baseline treatment.

**Decision status: PENDING — no option A or B has been selected on the owner's behalf.** ND-01 remains `DEFERRED / BLOCKED` until the owner records one of the options above.

Until ND-01 is fully approved with all six conditions satisfied (or the baseline exception is explicitly approved and recorded as `PRE_MIGRATION_SHA`), `Implementation phase` remains **BLOCKED** and no filesystem migration may begin.

## 3. Controls to preserve

- **Historical evidence immutability:** Byte-identical moves for the 220-file Pass 7E4 report, 8-file supplemental handoff and 9-file pre-execution snapshot bundle must be verified by pre-move and post-move checksums. New navigation/index documents explain historical paths; they do not rewrite original evidence.
- **Independent reversibility:** Keep `REPOSITORY_RENAME_MAP.csv`, `PATH_REFERENCE_INVENTORY.csv` and `ROLLBACK_PLAN.md` as migration inputs. Do not delete old-path compatibility information until new paths, references, manifests, runner, tests and CI have all passed verification.
- **No self-reported completion:** The migration review must independently verify moves, references, historical hashes, manifests, runtime runner, validators, skill checks, sample-kit checks and repository verification before approval.
- **Approval scope limit:** ND-02–ND-10 approve design choices only. No naming migration, push, PR, merge, release, deployment or certification change is authorized.

## 4. Phase completion criteria

Discovery and design are complete. The naming-normalization phase is complete only when:

1. All `ND` decisions required for implementation are recorded and approved, with `ND-01` fully approved and `PRE_MIGRATION_SHA` recorded.
2. All approved moves and renames in `REPOSITORY_RENAME_MAP.csv` are applied.
3. Every active reference resolves and all mapped historical bytes remain byte-identical.
4. Manifests and checksums are regenerated and verified in the required order.
5. Runtime runner, validators, skill checks, sample-kit checks and repository verification pass.
6. The final migration review approves the resulting repository state.
7. Any required commit/push has separate explicit authorization; no push occurs from this design/decision phase.

## 5. Owner decision log

| Date (UTC) | Decision ID | Owner decision | Owner / authority | Rationale / scope / conditions |
|---|---|---|---|---|
| 2027-01-01 | ND-01 | Freeze authorization granted; baseline exception decision PENDING (`DEFERRED / BLOCKED`) | Repository owner — explicit execution authorization prompt | Authorizes inspecting/validating Pass 11 changes and creating a dedicated Pass 11 freeze commit; mark fully APPROVED only after all six gate conditions and `PRE_MIGRATION_SHA`. Blocked by mixed existing commit `e9ef9ce`; no dedicated commit or `PRE_MIGRATION_SHA` produced. Exact Owner Decision A (`APPROVE BASELINE EXCEPTION`) vs B (`KEEP ND-01 DEFERRED`) recorded in Section 2.1 awaits owner answer. |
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
- **Owner decisions:** ND-02–ND-10 `APPROVED`; ND-01 owner freeze authorization granted, but ND-01 remains `DEFERRED / BLOCKED` pending owner baseline-exception decision (Section 2.1, Options A/B).
- **Pass 11 source files:** already committed in mixed-scope commit `e9ef9ce44d4a7217ed77baeb20a2ecbe26954c73` subject to local audit; no uncommitted Pass 11 working-tree changes remain.
- **Current observed HEAD:** `03cb0eefcfba75bff21f1757aacbf05275fe5da2` (`main`), clean working tree before this governance-record update.
- **Dedicated Pass 11 freeze commit:** not demonstrated / not created in this run; `PRE_MIGRATION_SHA` not assigned until owner baseline treatment is established.
- **Owner decision required:** `APPROVE BASELINE EXCEPTION` (accept `03cb0ee` as `PRE_MIGRATION_SHA`, waive only dedicated-commit requirement) or `KEEP ND-01 DEFERRED` — not selected by agent.
- **Implementation:** **BLOCKED** — ND-01 hard gate unresolved due pre-existing mixed commit `e9ef9ce` and no remaining uncommitted Pass 11 files.
- **Governance-record persistence:** This decision-record amendment and its required root checksum update are persisted in a separate local governance-only commit after verification (commit SHA reported in final execution report; this file cannot contain its own commit SHA without another commit).
- **Filesystem migration:** not started; no files renamed/moved/deleted for naming normalization.
- **Existing repository files:** no Pass 11 or proposal content changed in this governance update except this `DECISION_RECORD.md` and regenerated root `SHA256SUMS`; report `SHA256SUMS` remains byte-identical.
- **Certification gates:** unchanged — G1/G2 closed within recorded owner-approved limitations, G3 conditional, G4 open; overall certification remains `CONDITIONAL PASS`; 28 skills remain `DRAFT_NOT_TECHNICALLY_CERTIFIED`.
- **Proposal document note:** The other eight proposal documents were authored during the design phase and retain design-phase wording such as "unresolved decisions" or "pending"; this decision record is the authoritative owner-decision record for ND-01–ND-10 and no material scope contradiction was found.
- **Remote operations:** none performed; no push, PR, merge, release or deployment.
