# Ruby Agent Skills — Local Execution, Evaluation & Certification Pack

Repository name: `ruby-agent-skills-local-pack` (restructured from `Ruby_Agent_Skills_Local_Execution_and_Certification_Pack`).

## Start here

- `docs/MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md` — ordered local execution, evidence review and certification prompt.
- `docs/evaluation/local-agent-evaluation-guide.md` — agent-evaluation handoff and result validation workflow.
- `docs/evaluation/agent-skill-task-evaluation-protocol.md` — task-evaluation design and scoring rules.
- `skills/ruby/` — 28 draft Ruby skills plus `skill_manifest.csv`.
- `docs/reviews/source-completeness-closure-2027-01.md` — Pass 11 G1/G2 source and provenance closure report, including non-recovery boundaries and remaining gates.
- `evaluation/ruby-runtime-compatibility/` — authoritative, manifest-verified Pass 7E4 runtime bundle and six suites.
- `evaluation/history/pass7e4/report/` — Pass 7E4 local execution evidence, conditional G3 decision and report checksums.
- `evaluation/agent-skills/` — Pass 9A/9B/9C/9D corpora, templates, run plan, validator and validator tests.
- `evaluation/source-completeness/` — new Pass 11 G1/G2 registers (G1 dispositions, known limitations, inline coverage, source identities, 47-rule registry/provenance/crosswalk/acceptance), generator and validator. These are reconstructed Pass 11 artifacts, not recovered historical Pass 7D8/7D9 CSV exports.
- `samples/agent-kit/` — Rails/Ruby agent kit sample, including its bundled copies of the five guides.
- `samples/ruby-rails-architecture-sample/` — worked Rails architecture sample (`app/` and `app-after-split/`).
- `docs/guides/` — the five Ruby/Rails guides. They are byte-identical to `samples/agent-kit/docs/guides/`; the sample copy is kept intact so `samples/agent-kit/install.sh` remains self-contained.
- `docs/inventory/ruby-engineering-knowledge-inventory.md` — cumulative knowledge inventory through Pass 9D, with a post-Pass-9D Pass 7E4 addendum.
- `docs/results/RESULTS.md` — agent-kit benchmark results summary.
- `scripts/verify.sh` — automated verification for checksums, manifests, tests, canonical IDs, Markdown links, LICENSE, runner output safety, tracked local report state, skills, guides and shell syntax.
- `scripts/verify_repo.py` — repository invariant checks invoked by `scripts/verify.sh`.
- `scripts/update_checksums.py` — regenerates the report-local and repository-root SHA-256 manifests.
- `LICENSE` — MIT license.

### Historical Pass 7E4 materials

- `evaluation/ruby-runtime-compatibility/` — canonical runtime bundle; run this copy.
- `evaluation/history/pass7e4/report/` — certification evidence package. Raw logs and evidence CSV/JSON files are preserved byte-identical and contain the pre-restructure paths (including absolute paths) from the original local run. Narrative Markdown documents were updated to the new layout, contradictions were reconciled, and `evaluation/history/pass7e4/report/SHA256SUMS` was regenerated. Reproduction instructions write to a fresh output directory and warn against overwriting certified evidence.
- `evaluation/history/pass7e4/supplemental/` — original historical handoff supplement. It is not hash-identical to the canonical bundle and must not be executed without reconciliation; its README points to the canonical bundle and report.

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
│   ├── evaluation/
│   │   ├── agent-skill-task-evaluation-protocol.md
│   │   └── local-agent-evaluation-guide.md
│   ├── guides/
│   ├── history/work-package-index.md
│   ├── inventory/ruby-engineering-knowledge-inventory.md
│   ├── results/RESULTS.md
│   └── reviews/
│       ├── repository-hardening-2027-01.md
│       └── source-completeness-closure-2027-01.md
├── evaluation/
│   ├── source-completeness/
│   │   ├── *.csv
│   │   ├── build_registers.py
│   │   └── validate_registers.py
│   ├── agent-skills/
│   │   ├── activation/
│   │   ├── task-benchmark/
│   │   ├── adjudication/
│   │   └── execution/
│   │       └── tests/
│   ├── ruby-runtime-compatibility/
│   │   ├── run_runtime_matrix.sh
│   │   ├── suites, registers and package_manifest.csv
│   │   └── tests/
│   └── history/pass7e4/
│       ├── pre-execution-bundle/
│       ├── report/
│       └── supplemental/
├── samples/
│   ├── agent-kit/
│   └── ruby-rails-architecture-sample/
├── scripts/
│   ├── tests/
│   ├── update_checksums.py
│   ├── verify.sh
│   └── verify_repo.py
└── skills/
    └── ruby/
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
(cd evaluation/history/pass7e4/report && sha256sum -c SHA256SUMS)
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s evaluation/agent-skills/execution/tests
```

After an intentional edit to tracked files, regenerate both manifests from the repository root:

```bash
python3 scripts/update_checksums.py
```

The script rewrites `evaluation/history/pass7e4/report/SHA256SUMS` first, then the root `SHA256SUMS`. The root manifest covers every regular repository file except itself and local tool/generated state directories (`.git`, `.ai-kit`, `.remember`, `.ruby-lsp`, `agent-evaluation-results`, `__pycache__`, `.pytest_cache`). The report-local manifest covers every file in `evaluation/history/pass7e4/report/` except itself.

Local tool state is ignored by `.gitignore`. If a local log under `.ai-kit/reports/` was previously committed in a clone, untrack it without deleting it with `git rm --cached <path>`.

Validate Pass 9D result JSONL from the repository root:

```bash
python3 evaluation/agent-skills/execution/validate_results.py agent-evaluation-results/*/results.jsonl
```

Validate the Pass 11 G1/G2 registers (static checks, or add `--check-urls` to re-request all 76 documentation targets):

```bash
python3 evaluation/source-completeness/validate_registers.py
python3 evaluation/source-completeness/validate_registers.py --check-urls
```

To regenerate the Pass 11 registers from the canonical inventory before validation:

```bash
python3 evaluation/source-completeness/build_registers.py
```

The Pass 7E4 runner requires an explicit, fresh or empty `PASS7E4_OUTPUT_DIR`; it exits `64` when unset/empty and `73` when the destination is unsafe or non-empty, preserving existing evidence. See `evaluation/history/pass7e4/report/README.md`.

## Gate status and scope

| Gate | Status | Evidence / notes |
|---|---|---|
| G1 — Source completeness | **Closed — owner-approved bounded corpus** | Owner approval dated 2026-12-30 (§162.1) applied to D-01–D-08; Pass 11 new registers record 7 source/scope limitations plus D-06 routing-only. Missing pages, note 24, Clean Code chapter text and historical 2020 style-guide wording are not recovered. See `docs/reviews/source-completeness-closure-2027-01.md`. |
| G2 — Knowledge/skill completeness | **Closed with recorded owner-approved limitations** | Pass 11 new registers adjudicate 47/47 canonical IDs: 45 `APPROVED_WITH_BOUNDARY`, 1 `APPROVED_AFTER_SCOPE_CORRECTION` (`RUBY-CORE-010`), 1 `APPROVED_WITH_SOURCE_LIMIT` (`RUBY-QUALITY-003`); provenance remains at recorded precision and exact claim-page locators are partial 47/47. Historical Pass 7D8/7D9 CSV exports were not recovered. See `docs/reviews/source-completeness-closure-2027-01.md`. |
| G3 — Technical validation | Conditional | Historical Pass 7E4 local MRI Ruby `4.0.10`/`4.1.0` evidence (12/12 × 2, 185/416) remains in `evaluation/history/pass7e4/report/`; current post-migration revalidation on Ruby 4.0.10/4.1.0 produced 12/12 × 2 with 197 runs / 440 assertions / 0 failures / 0 errors / 1 explicit `ri` skip per runtime. Status remains **`CONDITIONALLY_CERTIFIED_WITH_EXPLICIT_RESTRICTIONS`**; consuming-application evidence and independent human/external review pending. See `docs/evaluation/g3-reviewer-package.md`. |
| G4 — Agent readiness | Open | Pass 9A/9B/9C/9D run plan has 244 rows, all `NOT_RUN`; `skills-ref` 0.1.5 validated 28/28 skill packages (see `docs/evaluation/g4-preflight.md`), but agent-harness evaluation and human review are not yet completed. |
| Overall certification | Not achieved | G3 is conditional pending independent human/external review and G4 remains open; G1/G2 closure applies only within the recorded owner-approved source/evidence limitations. |

- Pass 9A/9B/9C/9D agent evaluation is planned; this package does not claim those agent-harness runs have passed.
- The 28 skills remain draft (`DRAFT_NOT_TECHNICALLY_CERTIFIED`) until the documented local certification gates are adjudicated.
- Use synthetic fixtures and non-sensitive data only. No remote push, PR, merge, release or deployment is authorized.

## Path map (old → new)

| Old path | New path |
|---|---|
| `README_LOCAL_EXECUTION.md` | `README.md` |
| `LOCAL_EXECUTION_PACK_SHA256SUMS.txt` | `SHA256SUMS` |
| `MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md` | `docs/MASTER_PROMPT_LOCAL_EXECUTION_AND_CERTIFICATION.md` |
| `PASS9B_TASK_EVALUATION_PROTOCOL.md` | `docs/evaluation/agent-skill-task-evaluation-protocol.md` |
| `PASS9D_LOCAL_AGENT_EVALUATION_GUIDE.md` | `docs/evaluation/local-agent-evaluation-guide.md` |
| `Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md` | `docs/inventory/ruby-engineering-knowledge-inventory.md` |
| `RESULTS.md` | `docs/results/RESULTS.md` |
| `ruby-rails-*.md` | `docs/guides/ruby-rails-*.md` |
| `pass9a_*.csv`, `pass9b_*`, `pass9c_*`, `pass9d_*` | `evaluation/agent-skills/{activation,task-benchmark,adjudication,execution}/` |
| `validate_pass9d_results.py` | `evaluation/agent-skills/execution/validate_results.py` |
| `tests/test_validate_pass9d_results.py` | `evaluation/agent-skills/execution/tests/test_validate_results.py` |
| `pass7e4_local_execution_bundle/` | `evaluation/ruby-runtime-compatibility/` and `evaluation/history/pass7e4/pre-execution-bundle/` |
| `pass7e4_certification_report/` | `evaluation/history/pass7e4/report/` |
| `PASS7E4_Local_Execution_and_Certification_Kit/pass7e4-local-certification-kit/` | `evaluation/history/pass7e4/supplemental/` |
| `ruby-agent-skills-pass8b/ruby-agent-skills-pass8b/` | `skills/ruby/` |
| `PASS10B_FINAL_REVIEW.md` | `docs/reviews/repository-hardening-2027-01.md` |
| `PASS11_SOURCE_COMPLETENESS_CLOSURE.md` | `docs/reviews/source-completeness-closure-2027-01.md` |
| `agent-kit/` | `samples/agent-kit/` |
| `ruby-rails-architecture-sample/ruby-rails-architecture-sample/` | `samples/ruby-rails-architecture-sample/` |

## License

MIT — see `LICENSE`.
