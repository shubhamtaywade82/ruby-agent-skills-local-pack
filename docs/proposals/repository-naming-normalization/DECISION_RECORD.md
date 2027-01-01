# Naming Normalization Decision Record

- **Artifact status:** Proposed decision record — not yet approved
- **Repository:** `ruby-agent-skills-local-pack`
- **Observed baseline:** `c50e9e421f8cfab348642a90df7a9104b13a8e17`
- **Design phase:** **COMPLETE**
- **Implementation phase:** **BLOCKED**
- **Migration executed:** NO — no rename, move, delete, branch, commit or push has been performed
- **Final design recommendation:** **`APPROVE WITH FINDINGS`**
- **Decision rule:** Each `ND` item must be marked `APPROVED`, `REJECTED` or `DEFERRED` by the project owner. Until then, every item below is recorded as `DEFERRED`. `ND-01` is a **hard implementation gate**; migration must not start while it is not `APPROVED`.

## 1. Decision summary

| ID | Decision | Reviewer recommendation | Owner decision | Status | Hard implementation gate |
|---|---|---|---|---|---|
| ND-01 | Freeze Pass 11 working-tree changes as a dedicated Pass 11 commit before migration; record commit SHA and clean working tree | Commit Pass 11 first; do not mix Pass 11 content with naming migration | Pending | `DEFERRED` | **YES — blocks all filesystem migration** |
| ND-02 | Approve `evaluation/source-completeness/` as target for 8 Pass 11 registers, `build_registers.py` and `validate_registers.py` | Approve | Pending | `DEFERRED` | No (implementation scope) |
| ND-03 | Approve `PASS11_SOURCE_COMPLETENESS_CLOSURE.md` → `docs/reviews/source-completeness-closure-2027-01.md` | Approve | Pending | `DEFERRED` | No (implementation scope) |
| ND-04 | Flatten 28 skill directories to `skills/ruby/<skill>/` and rename `SKILL_MANIFEST.csv` → `skill_manifest.csv` | Approve | Pending | `DEFERRED` | No (implementation scope) |
| ND-05 | Update one report-path string in 28 `references/EVIDENCE_AND_SOURCES.md` files; preserve all other skill content | Approve path-only update | Pending | `DEFERRED` | No (implementation scope) |
| ND-06 | Retain `PASS7E4_OUTPUT_DIR`, `PASS7E2_EXPECTED_VERSION`, Ruby internal identifiers, provenance/data labels and runner `"Pass 7E4"` label as stable exceptions | Approve for this migration | Pending | `DEFERRED` | No (implementation scope) |
| ND-07 | Preserve historical report narrative and report `SHA256SUMS` byte-identically (stale old paths inside archive resolved by index) | Approve byte-identical preservation | Pending | `DEFERRED` | No (implementation scope) |
| ND-08 | Grandfather non-Pass legacy filenames (`docs/MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md`, `docs/results/RESULTS.md`, `references/RULE_GUIDE.md`, `references/EVIDENCE_AND_SOURCES.md`) | Approve grandfathering for this migration | Pending | `DEFERRED` | No (implementation scope) |
| ND-09 | Retain proposal package under `docs/proposals/repository-naming-normalization/` after approval and include it in future root manifest regeneration | Approve retention | Pending | `DEFERRED` | No (implementation scope) |
| ND-10 | Approve active runtime manifest scope: 10 operational files in `evaluation/ruby-runtime-compatibility/package_manifest.csv`; original 18-entry manifest preserved in history | Approve | Pending | `DEFERRED` | No (implementation scope) |

## 2. ND-01 gate details

`ND-01` is a hard gate. It may move to `APPROVED` only when all of the following are recorded:

1. Explicit owner authorization to commit the current Pass 11 changes (four modified tracked files and eleven untracked Pass 11 files, including the two Pass 11 scripts and eight registers).
2. A dedicated Pass 11 commit whose message/scope contains only Pass 11 source-completeness closure deliverables and the pre-existing Pass 11 documentation/manifest updates.
3. Resulting commit SHA recorded as `PRE_MIGRATION_SHA`.
4. Clean working-tree state (`git status --short` empty) at that commit.
5. Baseline verification recorded: `bash scripts/verify.sh`, `python3 evaluation/pass11/validate_pass11.py`, root and report SHAs, file counts.
6. No naming migration paths or proposal references accidentally included in the Pass 11 commit unless owner explicitly approves; this proposal package remains untracked until `ND-09` disposition.

Until all six are complete, `Implementation phase` remains **BLOCKED** and no filesystem migration may begin.

## 3. Controls to preserve

- **Historical evidence immutability:** Byte-identical moves for the 220-file Pass 7E4 report, 8-file supplemental handoff and 9-file pre-execution snapshot bundle must be verified by pre-move and post-move checksums. New navigation/index documents explain historical paths; they do not rewrite original evidence.
- **Independent reversibility:** Keep `REPOSITORY_RENAME_MAP.csv`, `PATH_REFERENCE_INVENTORY.csv` and `ROLLBACK_PLAN.md` as migration inputs. Do not delete old-path compatibility information until new paths, references, manifests, runner, tests and CI have all passed verification.
- **No self-reported completion:** The migration review must independently verify moves, references, historical hashes, manifests, runtime runner, validators, skill checks, sample-kit checks and repository verification before approval.

## 4. Phase completion criteria

Discovery and design are complete. The naming-normalization phase is complete only when:

1. All `ND` decisions required for implementation are recorded and approved, with `ND-01` approved and `PRE_MIGRATION_SHA` recorded.
2. All approved moves and renames in `REPOSITORY_RENAME_MAP.csv` are applied.
3. Every active reference resolves and all mapped historical bytes remain byte-identical.
4. Manifests and checksums are regenerated and verified in the required order.
5. Runtime runner, validators, skill checks, sample-kit checks and repository verification pass.
6. The final migration review approves the resulting repository state.
7. Any required commit/push has separate explicit authorization; no push occurs from this design/decision phase.

## 5. Owner decision log

| Date (UTC) | Decision ID | Value (`APPROVED` / `REJECTED` / `DEFERRED`) | Owner / authority | Rationale / conditions |
|---|---|---|---|---|
| — | ND-01 through ND-10 | `DEFERRED` | Pending | Initial state recorded on 2027-01-01; no owner approvals given in this proposal phase |

## 6. Current status statement

- **Design:** complete (`APPROVE WITH FINDINGS`).
- **Implementation:** blocked by `ND-01` and pending approvals for `ND-02`–`ND-10`.
- **Filesystem migration:** not started.
- **Existing repository files:** not modified; only the proposal package files were added under `docs/proposals/repository-naming-normalization/`.
- **Overall certification:** unchanged — `CONDITIONAL PASS`; G3 conditional and G4 open; no gate status altered by this proposal.
