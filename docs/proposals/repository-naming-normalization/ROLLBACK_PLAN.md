# Rollback Plan (Proposal)

- **Status:** DESIGN ONLY — migration has not been executed
- **Pre-migration anchor:** `c50e9e421f8cfab348642a90df7a9104b13a8e17` plus the separately authorized Pass 11 commit once `ND-01` is closed
- **Rollback principle:** restore the pre-migration tree and manifests without touching historical evidence bytes or rewriting history.

## 1. Rollback triggers

Roll back the migration (or stop before commit) on any of these:

- any byte difference in the 220 report files, 8 supplemental files or 9 pre-execution snapshot files;
- report `SHA256SUMS` no longer verifies 219/219 or its hash differs from `5d28572f74d25f224a4502663707c741854455450f0b533d595a63780b9374bb`;
- active runtime manifest does not verify 10/10 or original 18-entry manifest changed;
- canonical IDs not 47, skills not 28, skill dirs missing, canonical IDs changed, or guide pairs not byte-identical;
- any of the 15 Pass 9 validator tests, 9 runner tests or 23 helper tests fails or is weakened;
- `bash scripts/verify.sh` fails, CI Verify fails, or a relative Markdown link breaks;
- `evaluation/pass11` content/registration counts differ from 8 G1 rows, 7 limitations, 6 inline rows, 8 source rows, 47 IDs, 9/16/18/4 provenance, 45/1/1 G2 dispositions;
- an old path is missing its new destination, a destination collision appears, or files outside `REPOSITORY_RENAME_MAP.csv` changed;
- Pass 11 or other unreviewed content changes are mixed into the migration;
- owner rejects a decision (`ND-01`–`ND-10`) after partial work.

## 2. Before migration (required rollback preparation)

1. Resolve `ND-01`: commit/push Pass 11 under explicit authorization and confirm green CI; record the frozen base commit SHA as `PRE_MIGRATION_SHA`.
2. Record baseline evidence in a durable migration note:
   - `git status --short` clean;
   - output of `bash scripts/verify.sh`;
   - root `SHA256SUMS` hash `b2227aabd4911cef8bc4c8f2c8dd4fe2f473af1d8aeed5825652762f7fd5a404` at discovery time (recompute after any approved pre-migration commit and record it);
   - report `SHA256SUMS` hash `5d28572f74d25f224a4502663707c741854455450f0b533d595a63780b9374bb`;
   - original bundle manifest hash `05c062113eb2a2faa5674eb6945f3c49502fecf5a465a8b804796da922324e2e`;
   - per-file SHA-256 list for report/supplemental/snapshot/skills trees and 631-file inventory counts.
3. Perform migration with `git mv` on an approved local branch/worktree or on a clean worktree with explicit authorization. Do not operate on a dirty user workspace. Do not use `git clean -fd`, `git reset --hard`, or history rewriting as routine operations.
4. Preserve local ignored state (`.ai-kit/`, `.remember/`, `.ruby-lsp/`, local results directories) untouched; never roll back by deleting those directories.

## 3. Rollback procedure

### A. Failure detected before commit

1. Stop all further file moves/edits.
2. Inspect status and identify migration-touched paths using `git status --short` and `REPOSITORY_RENAME_MAP.csv`.
3. Undo only migration changes without touching unrelated developer changes:
   - Preferred: restore tracked paths from the frozen index/commit (`git restore --staged --worktree -- <migration paths>`), remove only untracked migration-created files after confirming they are listed as `new` in the map;
   - If migration was run on a disposable worktree/branch, discard the worktree only with explicit user approval; never discard unrelated changes in the primary workspace.
4. Restore pre-migration `SHA256SUMS` and report manifest bytes from `PRE_MIGRATION_SHA` (do not hand-edit checksums); confirm report manifest hash equals recorded value.
5. Confirm old paths exist and new migration-only paths are absent.
6. Run pre-migration verification (Section 4).

### B. Failure detected after local commit but before push

1. Do not amend/force-push a shared branch. Prefer creating a reverting commit with `git revert --no-edit <migration_commit_sha>` (or, if the commit is unpushed on a private temporary branch and owner explicitly approves, reset that branch to `PRE_MIGRATION_SHA`; this is never performed on the user's primary dirty workspace without approval).
2. For revert commit: preserve migration commit in history; verify tree matches pre-migration except no unintended changes.
3. Restore manifests from pre-migration commit via the revert; run Section 4 checks.
4. If a new migration commit was pushed to a remote branch/PR, use an authorized revert commit/PR; never force-push `main`.

### C. Failure detected after push/CI

1. Open an authorized revert change referencing the migration commit SHA and failing CI run; apply revert with normal review.
2. Do not delete historical evidence or force-push; retain audit trail of both migration and revert.
3. After revert CI is green, rerun pre-migration verification on the reverted tree and document incident in a follow-up note (no edits to historical evidence files).

### D. Partial-phase rollback (only if owner approves phased commits)

Reverse phases in reverse order:

1. Phase 6: restore pre-migration root `SHA256SUMS` from `PRE_MIGRATION_SHA`; verify report manifest unchanged.
2. Phase 5: revert doc moves/reference edits (restore docs/review/inventory/skills/scripts paths) using map reverse; ensure no mixed content edits from unrelated work.
3. Phase 4: move active runtime files back to `evaluation/pass7e4/bundle/`, restore runner/register/test old names and content, move history trees back to original report/supplemental/bundle paths; verify bytes.
4. Phase 3: move Pass 9 files back to `evaluation/pass9/` with old names; restore `.gitignore`, skip-list and excluded-dir entries; restore test/import names.
5. Phase 2: move 28 skill dirs back under `skills/ruby-agent-skills-pass8b/skills/`, manifest back to `SKILL_MANIFEST.csv`, README link back; preserve `SKILL.md`/`RULE_GUIDE.md` bytes.
6. Phase 1: remove `docs/history/work-package-index.md` only if it was created by the migration and owner approves its removal; otherwise keep as history.
7. Verify old `scripts/verify.sh` passes and all hashes match pre-migration.

## 4. Post-rollback verification

Run from repository root on the restored pre-migration tree:

```bash
git rev-parse HEAD
git status --short
sha256sum -c SHA256SUMS
(cd evaluation/pass7e4/report && sha256sum -c SHA256SUMS)
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s evaluation/pass9/tests
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s evaluation/pass7e4/tests
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s scripts/tests
bash scripts/verify.sh
```

Expected:

- old paths (`evaluation/pass7e4/...`, `evaluation/pass9/...`, `evaluation/pass11/...`, `skills/ruby-agent-skills-pass8b/...`, original root docs) restored;
- root `SHA256SUMS` matches pre-migration hash; report `SHA256SUMS` matches `5d28572f...`;
- report files 220, supplemental 8, pre-execution snapshots 9, skills 86 files/28 dirs, canonical IDs 47, Pass 9 tests 15, runner tests 9, helper tests 23 all restored;
- historical evidence hashes identical to pre-migration record; no historical file changed;
- `bash scripts/verify.sh` exits 0 and CI-equivalent checks pass.

## 5. Rollback constraints

- Never use destructive deletion of `.ai-kit/`, `.remember/`, `.ruby-lsp/`, local result directories or untracked developer files.
- Never rewrite raw historical evidence, report `SHA256SUMS`, original bundle manifest or historical inventory sections as part of rollback.
- Never force-push `main`; rollback after push uses normal revert with authorization.
- Any rollback of migration does not revert approved Pass 11 content unless separately authorized; `PRE_MIGRATION_SHA` includes Pass 11 once `ND-01` is closed.
- Document actual rollback outcome and verification evidence in a new review record; do not alter this proposal package's historical discovery facts.
