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
- `docs/inventory/Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md` — cumulative knowledge inventory through Pass 9D, with a post-Pass-9D Pass 7E4 addendum.
- `docs/results/RESULTS.md` — agent-kit benchmark results summary.
- `scripts/verify.sh` — automated verification for checksums, manifests, tests, canonical IDs, Markdown links, LICENSE, runner output safety, tracked local report state, skills, guides and shell syntax.
- `scripts/verify_repo.py` — repository invariant checks invoked by `scripts/verify.sh`.
- `scripts/update_checksums.py` — regenerates the report-local and repository-root SHA-256 manifests.
- `LICENSE` — MIT license.

### Historical Pass 7E4 materials

- `evaluation/pass7e4/bundle/` — canonical runtime bundle; run this copy.
- `evaluation/pass7e4/report/` — certification evidence package. Raw logs and evidence CSV/JSON files are preserved byte-identical and contain the pre-restructure paths (including absolute paths) from the original local run. Narrative Markdown documents were updated to the new layout, contradictions were reconciled, and `evaluation/pass7e4/report/SHA256SUMS` was regenerated. Reproduction instructions write to a fresh output directory and warn against overwriting certified evidence.
- `evaluation/pass7e4/supplemental/` — original historical handoff supplement. It is not hash-identical to the canonical bundle and must not be executed without reconciliation; its README points to the canonical bundle and report.

## Layout

```text
.
├── README.md
├── LICENSE
├── SHA256SUMS
├── .gitignore
├── .gitattributes
├── .github/
│   └── workflows/verify.yml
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
│       ├── supplemental/
│       └── tests/
├── samples/
│   ├── agent-kit/
│   └── ruby-rails-architecture-sample/
├── scripts/
│   ├── tests/
│   ├── update_checksums.py
│   ├── verify.sh
│   └── verify_repo.py
└── skills/
    └── ruby-agent-skills-pass8b/
```

## Verification

Run the complete verification suite from the repository root:

```bash
bash scripts/verify.sh
```

It verifies the root and report SHA-256 manifests, the Pass 7E4 bundle manifest, the 47 canonical Ruby IDs against the inventory registry, relative Markdown link targets, `LICENSE`, Pass 7E4 runner output-directory safety, tracked `.ai-kit/reports/` exclusion, Pass 9 and Pass 7E4 regression tests plus verification-helper tests, skill manifest/frontmatter consistency, guide duplicate parity, and shell syntax. `.github/workflows/verify.yml` runs the same script in CI.

Manual counterparts:

```bash
sha256sum -c SHA256SUMS
(cd evaluation/pass7e4/report && sha256sum -c SHA256SUMS)
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s evaluation/pass9/tests
```

After an intentional edit to tracked files, regenerate both manifests from the repository root:

```bash
python3 scripts/update_checksums.py
```

The script rewrites `evaluation/pass7e4/report/SHA256SUMS` first, then the root `SHA256SUMS`. The root manifest covers every regular repository file except itself and local tool/generated state directories (`.git`, `.ai-kit`, `.remember`, `.ruby-lsp`, `pass9d-results`, `__pycache__`, `.pytest_cache`). The report-local manifest covers every file in `evaluation/pass7e4/report/` except itself.

Local tool state is ignored by `.gitignore`. If a local log under `.ai-kit/reports/` was previously committed in a clone, untrack it without deleting it with `git rm --cached <path>`.

Validate Pass 9D result JSONL from the repository root:

```bash
python3 evaluation/pass9/validate_pass9d_results.py pass9d-results/*/results.jsonl
```

The Pass 7E4 runner requires an explicit, fresh or empty `PASS7E4_OUTPUT_DIR`; it exits `64` when unset/empty and `73` when the destination is unsafe or non-empty, preserving existing evidence. See `evaluation/pass7e4/report/README.md`.

## Gate status and scope

| Gate | Status | Evidence / notes |
|---|---|---|
| G1 — Source completeness | Open | The inventory records remaining source gaps and limits; no G1 completion claim. |
| G2 — Knowledge/skill completeness | In progress | All 47 canonical rules have first normalized drafts and 28 draft skills exist; final adjudication/sign-off remains open. |
| G3 — Technical validation | Conditional | Pass 7E4 local MRI Ruby `4.0.10`/`4.1.0` evidence: 12/12 × 2 consecutive runs (185 runs / 416 assertions / 0 failures / 0 errors / 1 explicit `ri` skip per runtime), **`CONDITIONALLY_CERTIFIED_WITH_EXPLICIT_RESTRICTIONS`**; independent human/external review pending. See `evaluation/pass7e4/report/README.md` and `certification_decision.md`. |
| G4 — Agent readiness | Open | The Pass 9A/9B/9C/9D run plan has 244 rows, all `NOT_RUN`; official `skills-ref` validation and agent-harness runs are not yet completed. |
| Overall certification | Not achieved | G1, G2 and G4 remain open; G3 is conditional pending review of explicit restrictions. |

- Pass 9A/9B/9C/9D agent evaluation is planned; this package does not claim those agent-harness runs have passed.
- The 28 skills remain draft (`DRAFT_NOT_TECHNICALLY_CERTIFIED`) until the documented local certification gates are adjudicated.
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

## License

MIT — see `LICENSE`.
