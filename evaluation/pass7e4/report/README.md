# Pass 7E4 Certification Report Package

Work package: `PASS7E4-G3-LOCAL-CERTIFICATION`  
Decision: **`CONDITIONALLY_CERTIFIED_WITH_EXPLICIT_RESTRICTIONS`**  
Updated: 2026-12-31T19:37Z (local WSL2 Ubuntu 22.04.5 LTS, x86_64); relocation and output-directory hardening notes added 2027-01-01

## Summary

- Official `ruby-lang.org` tarball SHA-256 digests verified for both MRI Ruby `4.0.10` (`b53eef33...`) and `4.1.0` (`26d71377...`).
- MRI Ruby `4.1.0` built cleanly from source into `$HOME/.rvm/rubies/ruby-4.1.0` (narrative paths are written relative to `$HOME`; see `environment_report.md` and the redaction/portability note below).
- Minimal fixes applied to `evaluation/pass7e4/bundle/` (`run_pass7e4_matrix.sh` self-isolation, `pass7e3` `json < 3` guard, `pass7c3`/`pass7c4`/`pass7e2` `st_table` padding against 1/256 MRI `ar_table` hash-tag flake, `pass7c6` `bindir` resolution + active gem versions + explicit `ri` skip + boolean optional-tool check). `pass7e4_package_manifest.csv` refreshed and verified 18/18.
- Final normative matrix passed **12/12 × 2 consecutive runs** (**185 runs / 416 assertions / 0 failures / 0 errors / 1 explicit `ri` skip per runtime**) directly from the default `ruby-4.0.6` shell.
- All pre-fix raw logs and `patched_suite_candidates/PATCHES.diff` are preserved verbatim for auditability.

## Reproduction command

Run directly from any shell at the repository root (no manual `rvm use` needed — `run_pass7e4_matrix.sh` isolates each target interpreter). The exact interpreter paths used for the recorded run are documented in `environment_report.md`.

**Important:** write each reproduction run to a fresh or empty output directory. `PASS7E4_OUTPUT_DIR` is required: the runner exits with status `64` when it is unset or empty (there is no implicit default inside the bundle), and exits with status `73` if the target is a symlink, not a directory, or non-empty. Do not point `PASS7E4_OUTPUT_DIR` at `evaluation/pass7e4/report/final_pass7e4_results` or any other existing evidence directory; those files are checksummed and must be preserved.

```bash
PASS7E4_OUTPUT_DIR="${TMPDIR:-/tmp}/pass7e4-repro-$(date -u +%Y%m%dT%H%M%SZ)" \
RUBY_4010_BIN="${RUBY_4010_BIN:-$HOME/.rvm/rubies/ruby-4.0.10/bin/ruby}" \
RUBY_410_BIN="${RUBY_410_BIN:-$HOME/.rvm/rubies/ruby-4.1.0/bin/ruby}" \
bash evaluation/pass7e4/bundle/run_pass7e4_matrix.sh
```

Verify report integrity from the repository root:

```bash
(cd evaluation/pass7e4/report && sha256sum -c SHA256SUMS)
```

## Relocation note (repository restructure, 2027-01-01)

The repository was restructured and renamed to `ruby-agent-skills-local-pack` in commit `6ff7eeb`. The canonical bundle now lives at `evaluation/pass7e4/bundle/`, this report at `evaluation/pass7e4/report/`, and the supplemental handoff at `evaluation/pass7e4/supplemental/`. Raw logs and evidence CSV/JSON files were preserved byte-identical and therefore still contain pre-restructure and absolute paths. Narrative Markdown files use the new paths except where they explicitly preserve historical run-time details; `environment_report.md` records the run-time path alongside the post-restructure path. `SHA256SUMS` was regenerated for the current report contents.

## Maintaining checksums

After an intentional edit to a narrative Markdown file in this report, regenerate both manifests from the repository root:

```bash
python3 scripts/update_checksums.py
```

The script rewrites `evaluation/pass7e4/report/SHA256SUMS` (entries prefixed with `./`) first, then the root `SHA256SUMS`.

## Redaction notice

Windows username segments (`/mnt/c/Users/<user>/`) in `environment/ruby_4_0_10_env.txt` `PATH` output were redacted to `/mnt/c/Users/[REDACTED]/` (see `environment/REDACTION_NOTE.txt`). Narrative report Markdown uses `$HOME` for the local home directory and `<host>` for the hostname; raw logs and evidence CSV/JSON files retain the original run paths and host output byte-for-byte for auditability. No test logs were modified.
