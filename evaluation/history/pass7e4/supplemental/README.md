# Pass 7E4 — Local G3 Execution & Certification Handoff

> **Historical handoff note (2027-01-01 restructure):** This supplement describes the original handoff state, before the missing artifacts were supplied. The canonical runnable bundle is now `../bundle/` and the execution evidence/report is `../report/`; do not use this supplement as the current execution package.

## Package status

This is a **handoff supplement**, not a falsely complete runnable matrix. The source inventory currently available to this session contains the local execution guide and the Pass 7C6 quality/tooling suite. The remaining five suite files, matrix runner, and three Pass 7E4 CSV control files named by the guide were not available as retrievable raw artifacts in this session.

Do not fabricate or replace those missing files. Before execution, the local agent must search the user's downloaded artifacts and target repository for the exact filenames in `ARTIFACT_MANIFEST.md`. If still absent, report them as `BLOCKED_MISSING_ARTIFACT`; do not create placeholder suites or claim the 12-run matrix is complete.

## Contents

- `PASS7E4_LOCAL_EXECUTION_GUIDE.md` — source-derived local execution instructions.
- `ARTIFACT_MANIFEST.md` — required files, available files, missing files and integrity rules.
- `prompts/LOCAL_EXECUTION_AND_CERTIFICATION_PROMPT.md` — complete copy-ready agent assignment.
- `artifacts/pass7c6_quality_tooling_smoke.rb` — retrieved Pass 7C6 suite.
- `evidence-template/` — required evidence and certification report templates.

## First steps

1. Extract this archive into a dedicated directory.
2. Copy the previously downloaded Pass 7E4 source package into `source-artifacts/` if you have it. Do not overwrite the files in this archive.
3. Open the target project/repository in Claude Code, OpenCode, Cursor, Agy, or another coding agent.
4. Give the agent the complete prompt in `prompts/LOCAL_EXECUTION_AND_CERTIFICATION_PROMPT.md`.
5. Require a read-only inventory and preflight before any runtime execution.

## Safety

No production certification, cross-platform support, application-level security assurance, or Ruby 4.0.10/4.1.0 runtime pass is claimed by this package. Do not edit expectations to obtain green results. Keep all logs, failures and environment metadata.
