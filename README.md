# Ruby Agent Skills — Local Execution, Evaluation & Certification Pack

Repository name: `ruby-agent-skills-local-pack` (restructured from `Ruby_Agent_Skills_Local_Execution_and_Certification_Pack`).

## Start here

- `docs/MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md` — ordered local execution, evidence review and certification prompt.
- `docs/PASS9D_LOCAL_AGENT_EVALUATION_GUIDE.md` — agent-evaluation handoff and result validation workflow.
- `docs/PASS9B_TASK_EVALUATION_PROTOCOL.md` — task-evaluation design and scoring rules.
- `skills/ruby-agent-skills-pass8b/` — 28 draft Ruby skills plus `SKILL_MANIFEST.csv`.
- `evaluation/pass7e4/bundle/` — authoritative, manifest-verified Pass 7E4 runtime bundle and six suites.
- `evaluation/pass7e4/report/` — Pass 7E4 local execution evidence, conditional G3 decision and report checksums.
- `evaluation/pass9/` — Pass 9A/9B/9C/9D corpora, templates, run plan, validator and validator tests.
- `samples/agent-kit/` — Rails/Ruby agent kit sample, including its bundled copies of the five guides.
- `samples/ruby-rails-architecture-sample/` — worked Rails architecture sample (`app/` and `app-after-split/`).
- `docs/guides/` — the five Ruby/Rails guides. They are byte-identical to `samples/agent-kit/docs/guides/`; the sample copy is kept intact so `samples/agent-kit/install.sh` remains self-contained.
- `docs/inventory/Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md` — cumulative knowledge inventory.
- `docs/results/RESULTS.md` — agent-kit benchmark results summary.

### Historical Pass 7E4 materials

- `evaluation/pass7e4/bundle/` — canonical runtime bundle; run this copy.
- `evaluation/pass7e4/report/` — certification evidence package. Raw logs and evidence CSV/JSON files are preserved byte-identical and contain the pre-restructure paths (including absolute paths) from the original local run. Narrative Markdown documents were updated to the new layout and `evaluation/pass7e4/report/SHA256SUMS` was regenerated.
- `evaluation/pass7e4/supplemental/` — original handoff supplement. It is not hash-identical to the canonical bundle and must not be executed without reconciliation.

## Layout

```text
.
├── README.md
├── SHA256SUMS
├── docs/
│   ├── MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md
│   ├── PASS9B_TASK_EVALUATION_PROTOCOL.md
│   ├── PASS9D_LOCAL_AGENT_EVALUATION_GUIDE.md
│   ├── guides/
│   ├── inventory/
│   └── results/
├── evaluation/
│   ├── pass9/
│   │   ├── pass9*.csv|json
│   │   ├── validate_pass9d_results.py
│   │   └── tests/
│   └── pass7e4/
│       ├── bundle/
│       ├── report/
│       └── supplemental/
├── samples/
│   ├── agent-kit/
│   └── ruby-rails-architecture-sample/
└── skills/
    └── ruby-agent-skills-pass8b/
```

## Verification

Run from the repository root:

```bash
sha256sum -c SHA256SUMS
(cd evaluation/pass7e4/report && sha256sum -c SHA256SUMS)
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s evaluation/pass9/tests
```

The root `SHA256SUMS` covers every regular repository file except itself and local tool state directories (`.git`, `.ai-kit`, `.ruby-lsp`). The report-local `SHA256SUMS` covers every file in `evaluation/pass7e4/report/` except itself.

Validate Pass 9D result JSONL from the repository root:

```bash
python3 evaluation/pass9/validate_pass9d_results.py pass9d-results/*/results.jsonl
```

## Status and scope

- Pass 9A/9B/9C/9D agent evaluation is planned: all 244 run-plan rows start as `NOT_RUN`, and this package does not claim those agent-harness runs have passed. G4 remains open.
- Pass 7E4 contains completed local MRI Ruby `4.0.10` and `4.1.0` execution evidence with a **conditional** G3 decision and explicit restrictions; independent human/external review is still pending. See `evaluation/pass7e4/report/README.md` and `certification_decision.md`.
- The 28 skills remain draft until the documented local certification gates are adjudicated.
- Use synthetic fixtures and non-sensitive data only. No remote push, PR, merge, release or deployment is authorized.

## Path map (old → new)

| Old path | New path |
|---|---|
| `README_LOCAL_EXECUTION.md` | `README.md` |
| `LOCAL_EXECUTION_PACK_SHA256SUMS.txt` | `SHA256SUMS` |
| `MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md` | `docs/MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md` |
| `PASS9B_TASK_EVALUATION_PROTOCOL.md` | `docs/PASS9B_TASK_EVALUATION_PROTOCOL.md` |
| `PASS9D_LOCAL_AGENT_EVALUATION_GUIDE.md` | `docs/PASS9D_LOCAL_AGENT_EVALUATION_GUIDE.md` |
| `Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md` | `docs/inventory/Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md` |
| `RESULTS.md` | `docs/results/RESULTS.md` |
| `ruby-rails-*.md` | `docs/guides/ruby-rails-*.md` |
| `pass9a_*.csv`, `pass9b_*`, `pass9c_*`, `pass9d_*` | `evaluation/pass9/` (same filenames) |
| `validate_pass9d_results.py` | `evaluation/pass9/validate_pass9d_results.py` |
| `tests/test_validate_pass9d_results.py` | `evaluation/pass9/tests/test_validate_pass9d_results.py` |
| `pass7e4_local_execution_bundle/` | `evaluation/pass7e4/bundle/` |
| `pass7e4_certification_report/` | `evaluation/pass7e4/report/` |
| `PASS7E4_Local_Execution_and_Certification_Kit/pass7e4-local-certification-kit/` | `evaluation/pass7e4/supplemental/` |
| `ruby-agent-skills-pass8b/ruby-agent-skills-pass8b/` | `skills/ruby-agent-skills-pass8b/` |
| `agent-kit/` | `samples/agent-kit/` |
| `ruby-rails-architecture-sample/ruby-rails-architecture-sample/` | `samples/ruby-rails-architecture-sample/` |
