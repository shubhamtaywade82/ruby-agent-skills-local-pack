# Pass 7E4 Certification Report Package

Work package: `PASS7E4-G3-LOCAL-CERTIFICATION`  
Decision: **`CONDITIONALLY_CERTIFIED_WITH_EXPLICIT_RESTRICTIONS`**  
Updated: 2026-12-31T19:37Z (local WSL2 Ubuntu 22.04.5 LTS, x86_64)

## Summary

- Official `ruby-lang.org` tarball SHA-256 digests verified for both MRI Ruby `4.0.10` (`b53eef33...`) and `4.1.0` (`26d71377...`).
- MRI Ruby `4.1.0` built cleanly from source into `/home/nemesis/.rvm/rubies/ruby-4.1.0`.
- Minimal fixes applied to `evaluation/pass7e4/bundle/` (`run_pass7e4_matrix.sh` self-isolation, `pass7e3` `json < 3` guard, `pass7c3`/`pass7c4`/`pass7e2` `st_table` padding against 1/256 MRI `ar_table` hash-tag flake, `pass7c6` `bindir` resolution + active gem versions + explicit `ri` skip + boolean optional-tool check). `pass7e4_package_manifest.csv` refreshed and verified 17/17.
- Final normative matrix passed **12/12 × 2 consecutive runs** (**185 runs / 416 assertions / 0 failures / 0 errors / 1 explicit `ri` skip per runtime**) directly from the default `ruby-4.0.6` shell.
- All pre-fix raw logs and `patched_suite_candidates/PATCHES.diff` are preserved verbatim for auditability.

## Reproduction command

Run directly from any shell at the repository root (no manual `rvm use` needed — `run_pass7e4_matrix.sh` isolates each target interpreter):

```bash
PASS7E4_OUTPUT_DIR="$(pwd)/evaluation/pass7e4/report/final_pass7e4_results" \
RUBY_4010_BIN="/home/nemesis/.rvm/rubies/ruby-4.0.10/bin/ruby" \
RUBY_410_BIN="/home/nemesis/.rvm/rubies/ruby-4.1.0/bin/ruby" \
bash evaluation/pass7e4/bundle/run_pass7e4_matrix.sh
```

Verify report integrity from the repository root:

```bash
(cd evaluation/pass7e4/report && sha256sum -c SHA256SUMS)
```

## Relocation note (repository restructure, 2027-01-01)

The repository was restructured and renamed to `ruby-agent-skills-local-pack`. The canonical bundle now lives at `evaluation/pass7e4/bundle/`, this report at `evaluation/pass7e4/report/`, and the supplemental handoff at `evaluation/pass7e4/supplemental/`. Raw logs and evidence CSV/JSON files were preserved byte-identical and therefore still contain pre-restructure and absolute paths; narrative Markdown files use the new paths. `SHA256SUMS` was regenerated for the current report contents.

## Redaction notice

Windows username segments (`/mnt/c/Users/<user>/`) in `environment/ruby_4_0_10_env.txt` `PATH` output were redacted to `/mnt/c/Users/[REDACTED]/` (see `environment/REDACTION_NOTE.txt`). No test logs were modified.
