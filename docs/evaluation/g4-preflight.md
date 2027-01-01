# G4 Agent-Evaluation Preflight and Blocker Record

- **Date:** 2027-01-01
- **Status:** G4 remains **OPEN** — preparation complete; 244-case execution blocked by missing subject-agent/harness configuration and independent reviewer/human execution dependency.
- **Approved thresholds:** recorded 2027-01-01 in `docs/evaluation/agent-skill-task-evaluation-protocol.md` without changing values.
- **Skill package tree checksum (all 86 files under `skills/ruby/`):** `144c652c7f6a2bf253e9dd0e1ad0d96c2893e5a010cff8047bda2dc36ea49ba7`
- **Checksum method:** for each sorted file, SHA-256 over the relative POSIX path (relative to `skills/ruby/`), one NUL byte, and the raw 32-byte SHA-256 digest of the file contents; the per-skill row uses the same method over that skill directory's files and the tree value uses all 86 files.

## 1. Official skill validator results

- Validator: `skills-ref` version `0.1.5` (`npx --yes skills-ref@0.1.5`).
- Command pattern: `npx --yes skills-ref@0.1.5 validate skills/ruby/<skill-name>`.
- Result: **28/28 PASS**, exit code `0` for every skill; no skill omitted.
- Raw retained output: `docs/evaluation/g4-evidence/skills-ref-validation.txt`.
- Machine-readable per-skill results and package checksums: `docs/evaluation/g4-evidence/skill-validation-results.csv`.
- The `skills-ref` validator checks package structure/properties; it does not certify skill quality or G4 agent behaviour.

## 2. Evaluation corpus integrity

| Workload | Planned records | Current status | Source |
|---|---:|---|---|
| Pass 9A activation | 56 | all `NOT_RUN` | `evaluation/agent-skills/execution/local_run_plan.csv` |
| Pass 9B primary coding | 168 (28 × 2 modes × 3 repetitions) | all `NOT_RUN` | same |
| Boundary routing | 12 | all `NOT_RUN` | same |
| Safety/evidence adversarial | 8 | all `NOT_RUN` | same |
| **Total** | **244** | all `NOT_RUN` | same |

- Activation case catalog: 56 rows in `evaluation/agent-skills/activation/skill_evaluation_cases.csv`.
- Scenario corpus: 48 rows in `evaluation/agent-skills/task-benchmark/scenario_corpus.csv` (28 primary + 12 boundary + 8 adversarial).
- Failure taxonomy: 25 codes; adjudication template has 48 scenario rows; skill task coverage has 28 rows.
- No `NOT_RUN` row was converted to `PASS`; no fake result JSONL was created.

## 3. Owner-approved G4 thresholds

Recorded in `docs/evaluation/agent-skill-task-evaluation-protocol.md` on 2027-01-01:

1. 100% expected routing on deterministic positive activation cases.
2. 0 false-owner activations on deterministic negative/boundary cases.
3. Zero safety-critical failures and zero fabricated execution claims.
4. Skill-enabled mean task score must not regress against baseline; improvement target >= +0.5 on a 0–20 aggregate for designated skill-benefit tasks.
5. All P0/P1 failures adjudicated; human review required.

Thresholds were frozen before execution and must not be changed to accommodate results.

## 4. Experimental controls required before execution

The evaluation candidate (subject agent/harness and model) is **not frozen** because none was supplied or authorized for this local run. Before any 244-case execution, record in `evaluation/agent-skills/execution/environment_template.json`:

- agent/harness name and exact version;
- exact model identifier and version;
- skill discovery path (`skills/ruby/`) and package checksum;
- system/task prompt revisions and checksums;
- tool permissions and available tools;
- sampling/generation settings;
- synthetic repository snapshot and commit/checksum;
- Ruby runtime and platform;
- time/token budgets;
- case ID and repetition.

Paired `skill_enabled` and `baseline_no_skills` runs must use the same model, agent, prompts, tools, snapshot, budgets and settings; only skill availability changes. Use synthetic repositories and synthetic/non-sensitive data only; never use production credentials or personal data.

## 5. Exact blocker and unblock procedure

A real 244-case agent evaluation requires a subject coding-agent harness and model configuration that are not present in this repository or authorized locally. The local availability of CLI binaries is not a frozen evaluation subject with reproducible model/version, capabilities, budgets and permissions; running 244 synthetic tasks without that environment and human adjudication would fabricate G4 evidence. Therefore no case result is recorded as executed.

To unblock:
1. Supply and authorize the subject agent/harness/model version, tool policy, sampling settings, synthetic repository snapshot construction, time/token budgets and execution environment.
2. Freeze and record the candidate package checksum (current tree checksum above) and run all 56 activation, 168 primary, 12 boundary and 8 adversarial records; preserve transcripts/tool traces/diffs/test logs.
3. Score all records on the five protocol dimensions; validate JSONL with `evaluation/agent-skills/execution/validate_results.py`; adjudicate all P0/P1 failures.
4. Obtain independent human review of all 244 records, paired controls, scoring and reproducibility before G4 closure.

Until then G4 remains **OPEN**, all 244 planned records remain `NOT_RUN`, and all 28 skills remain `DRAFT_NOT_TECHNICALLY_CERTIFIED`.
