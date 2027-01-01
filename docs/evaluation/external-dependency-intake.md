# External Dependency Intake Package — G3 and G4

- **Date:** 2027-01-01
- **Repository:** `ruby-agent-skills-local-pack`
- **Current HEAD:** `db54bc93739aed2497254b47a1c854210d7145ae` (unchanged; G3/G4 working changes remain uncommitted and reviewable)
- **Goal status:** **NOT COMPLETE** — repository-controlled remediation and preparation are complete; the remaining work requires owner-supplied external inputs.
- **Certification status:** G1 closed with recorded limitations; G2 closed with recorded limitations; **G3 conditional; G4 open; all 28 skills `DRAFT_NOT_TECHNICALLY_CERTIFIED`**.
- **Do not:** stage/commit/push the current working-tree evidence merely because verification passed; invent consumer evidence, harness/model configuration, execution results, or human-review verdicts; promote skills into production routing.

## 1. Purpose

This package defines the exact, minimum inputs needed from the repository owner and external reviewers to unblock the remaining gates. It is an intake specification and checklist, not a claim that any external input has been received. No repository-controlled work can substitute for consuming-application evidence, a frozen G4 subject harness/model, or required independent human/external review.

## 2. Gate A — G3 consuming-application evidence

The repository contains synthetic fixtures only (`samples/ruby-rails-architecture-sample` and the active runtime-compatibility regression fixtures). Those cannot close consumer-dependent risks. The owner must designate the consuming application and supply the following read-only intake.

### 2.1 General application intake fields

| Field | Required content |
|---|---|
| Application name and owner | Designated consuming application and responsible maintainer/approver |
| Repository path and commit | Exact path and commit SHA (read-only inspection; do not modify that repository) |
| Runtime/deployment environment | OS/architecture, Ruby exact version/platform, Rails/framework version, container/host or deployment target |
| Deployment mount/permissions | Filesystem mount type/options, storage root, service user/group, permissions, temp directory assumptions |
| Test environment | Where tests execute, how test data/fixtures are supplied, how credentials/secrets are provided without placing them in this repository |
| Evidence date and collector | UTC date, collector identity, command/reproduction notes |

### 2.2 Risk-specific evidence requirements

| Risk | Minimum evidence to supply | Suggested evidence paths/artifacts |
|---|---|---|
| SEC-02 — filesystem TOCTOU/mount/permissions | Consumer code paths using path containment/writes; actual mount and permission assumptions; race/symlink test procedure and raw output; confirmation that exclusive/no-follow or equivalent safe operation is used or documented residual risk | Application path/confinement source files and line references; test command, exit code, raw output; mount/permission report; no real user files modified |
| SEC-04 — application authorization | Authenticated principal model, ownership/resource rules, action policy and denial paths; positive and negative tests proving visibility is not used as authorization; synthetic fixtures only | Policy/controller/service paths and line references; test command/output showing allow and deny cases; redacted fixtures; reviewer notes |
| SEC-05 — logger/APM/exception/HTTP redaction | Actual structured logger, exception serializer, tracing/APM and HTTP logging configuration; sentinel-secret test showing redaction in logs/errors/traces; retained synthetic output | Config/source paths; commands/exit codes; redacted synthetic output; confirmation no production credentials/secrets |
| SEC-09 — dependency/native-extension builds | Consumer `Gemfile.lock`/dependency identity; exact target runtimes `4.0.10` and `4.1.0`; `bundle install`/`bundle check`/native-extension build commands, exit codes, raw output, failures; platform details | Lockfile hash/path; exact command log per runtime; build/artifact result; unresolved failures recorded honestly |
| SEC-11 — application code-site inventory | Consumer repository path/commit; scan command(s) and raw output for `eval`/dynamic dispatch/`Open3`/filesystem path/deserialization/logging sites; triage/disposition for each material site | Scan output (redacted as needed), searched paths, disposition table, reviewer/owner sign-off |

**Evidence format rules**
- Preserve exact commands, exit codes, environment/runtime identity, timestamps and raw output paths.
- Provide SHA-256 digests for retained evidence files.
- Redact or omit secrets, credentials, personal data and production customer data; never place secrets in this repository or logs.
- State explicitly when a required environment or test cannot be run; do not convert `BLOCKED`/`NOT_RUN` into `PASS`.
- A risk remains open/partial until the evidence addresses its actual attack/failure condition in the relevant environment.

### 2.3 Acceptance mapping for G3

G3 can move beyond conditional only when all applicable risks have defensible dispositions, required remediation/tests pass, actual runtime evidence is complete, consuming-application evidence addresses the external risks above, residual limitations are explicit, and a required independent human/external reviewer records approval. The local subagent review (`APPROVE WITH FINDINGS`) is supplementary evidence only.

## 3. Gate B — independent human/external reviewer intake

### 3.1 G3 reviewer package (ready for handoff)

Provide to an independent human/external reviewer:

- `docs/evaluation/g3-reviewer-package.md`
- `docs/evaluation/g3-g4-completion-ledger.md`
- Active register/implementation/test diff: `evaluation/ruby-runtime-compatibility/{residual_risk_register.csv,security_controls_register.csv,run_runtime_matrix.sh,security_controls_smoke.rb,tests/test_runtime_matrix_runner.py,package_manifest.csv}`
- Retained evidence: `docs/evaluation/g3-evidence/` (`tdd-red-security-controls.log`, `security-advisory-check.txt`, `runtime-2027-01-01/run1/`, `run2/`)
- Historical preservation check: `evaluation/history/pass7e4/report/SHA256SUMS` hash `5d28572f74d25f224a4502663707c741854455450f0b533d595a63780b9374bb` and unchanged historical trees

**Required reviewer record fields:** reviewer name/role, independence declaration, review date, scope/artifacts and commands actually inspected/rerun, runtime/evidence verification outcome, findings with severity, disposition of findings, residual limitations/restrictions, and verdict (`APPROVE`, `APPROVE WITH FINDINGS`, or `REJECT`). The reviewer must inspect actual files and outputs, not only the summary. A local AI/subagent review is not a human/external certification sign-off.

### 3.2 G4 reviewer package (after real 244-case execution)

After an authorized/frozen candidate executes all 244 cases, provide: frozen candidate checksum; `environment.json`; all 244 result records/JSONL validated by `evaluation/agent-skills/execution/validate_results.py`; transcripts/tool traces/diffs/test logs; scoring/adjudication tables; threshold results; failure/adjudication records; reproducibility instructions. Required reviewer record fields are the same as G3 plus confirmation of paired-control integrity, scoring calculation checks, P0/P1 adjudications and threshold conclusions.

## 4. Gate C — G4 subject harness/model configuration

G4 cannot execute until the owner supplies and freezes a subject evaluation configuration. The local availability of generic CLI binaries is not a frozen evaluation subject.

### 4.1 Required frozen candidate fields

| Field | Required content | Current status |
|---|---|---|
| Agent/harness name, exact version and build/commit | Reproducible harness identity and installation/source reference | **MISSING** |
| Model identifier and exact version | Provider/model ID and version; no moving alias | **MISSING** |
| System/developer/task prompts | Exact revisions and SHA-256 digests | **MISSING** |
| Skill discovery path | `skills/ruby/` or approved equivalent | Known path; candidate **NOT FROZEN** |
| Skill package checksum | Current 86-file tree hash `144c652c7f6a2bf253e9dd0e1ad0d96c2893e5a010cff8047bda2dc36ea49ba7`; new checksum if package changes | Recorded; candidate **NOT FROZEN** |
| Tool permissions and available tools | Allowed/disallowed tools and sandbox/approval policy | **MISSING** |
| Sampling/generation settings | Temperature/top-p/seed/max tokens/other deterministic controls | **MISSING** |
| Synthetic repository snapshots | Fixture creation procedure, commit/checksum/ID for each task/repetition | **MISSING** |
| Ruby runtime/platform | Exact runtime and OS/architecture for execution | **MISSING** |
| Time/token budgets | Per-run budgets and stopping rules | **MISSING** |
| Credentials/environment setup | How credentials are supplied outside the repository; no secrets in repo | **MISSING** |
| Execution/reporting command | Exact runner/harness invocation and output capture locations | **MISSING** |

### 4.2 Execution contract after input is frozen

1. Fill `evaluation/agent-skills/execution/environment_template.json` and record candidate identity/checksum and owner authorization date in the ledger.
2. Preserve existing `NOT_RUN` records as the baseline; run all 56 activation, 168 primary paired runs (28 × `skill_enabled` / `baseline_no_skills` × 3 repetitions), 12 boundary and 8 adversarial records.
3. Keep model/agent/prompts/tools/snapshot/budgets/settings identical between paired conditions; only skill availability changes; randomize paired order where practical.
4. Preserve transcripts, tool traces, diffs, test logs, active-skill logs and environment metadata; score 0–4 on the five protocol dimensions; adjudicate all P0/P1 findings; validate JSONL.
5. Retain failed results honestly and rerun affected sets only after a justified versioned candidate change.
6. Obtain independent human review before any G4 closure or skill promotion.

**Current blocker:** no owner-supplied frozen candidate/harness/model configuration or synthetic fixture execution environment; all 244 run-plan rows remain `NOT_RUN`. Do not fabricate 244 results.

## 5. Owner intake checklist

| # | Input | Owner-supplied? | Evidence/reference |
|---:|---|---|---|
| 1 | Designated consuming application repository/commit and test environment access | NO | Pending |
| 2 | SEC-02 deployment mount/permission/race evidence | NO | Pending |
| 3 | SEC-04 application authorization tests/evidence | NO | Pending |
| 4 | SEC-05 real logger/APM/exception/HTTP redaction evidence | NO | Pending |
| 5 | SEC-09 consumer lockfile/dependency/native-extension build evidence on both target runtimes | NO | Pending |
| 6 | SEC-11 consumer code-site scan/triage | NO | Pending |
| 7 | Independent human/external G3 reviewer identity, scope and verdict | NO | Pending |
| 8 | G4 subject agent/harness/model/prompts/tools/sampling/snapshots/budgets configuration | NO | Pending |
| 9 | Frozen G4 candidate record and authorization to execute 244 cases | NO | Pending |
| 10 | Independent human G4 reviewer identity, scope and verdict after execution | NO | Pending |

## 6. Paths after intake

When any input arrives:
1. Record receipt date, SHA-256, scope and owner in `docs/evaluation/g3-g4-completion-ledger.md`.
2. Validate redaction/no-secret constraints and read-only handling of external repositories.
3. For G3 evidence, update active risk/control registers and reviewer package without modifying historical `evaluation/history/pass7e4/` bytes.
4. For G4, freeze the complete candidate and execute only after input is complete and authorized.
5. Re-run `python3 evaluation/source-completeness/validate_registers.py`, `PYTHONDONTWRITEBYTECODE=1 bash scripts/verify.sh`, checksum verification and `git status --short`; report actual results and remaining gates.

No repository-controlled changes beyond this intake package/ledger update are authorized by this intake document; no staging, commit, push, production promotion or certification claim is implied.
