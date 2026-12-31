# Pass 7E4 Certification Report Package

Work package: `PASS7E4-G3-LOCAL-CERTIFICATION`  
Decision: **`CONDITIONALLY_CERTIFIED_WITH_EXPLICIT_RESTRICTIONS`**  
Updated: 2026-12-31T19:30Z (local WSL2 Ubuntu 22.04.5 LTS, x86_64)

## How this evidence package was produced

1. Reconciled all required inputs named in `ARTIFACT_MANIFEST.md`: all 10 required files recovered from `pass7e4_local_execution_bundle/` (17/17 match `pass7e4_package_manifest.csv` SHA-256). Two hash-differing duplicates in `PASS7E4_Local_Execution_and_Certification_Kit/` were flagged and excluded from execution.
2. Verified both official `ruby-lang.org` tarball SHA-256 checksums (`ruby-4.0.10.tar.gz` and `ruby-4.1.0.tar.gz`) and built MRI Ruby `4.1.0` cleanly from source into `/home/nemesis/.rvm/rubies/ruby-4.1.0` (`--disable-install-doc --enable-shared`, matching `ruby-4.0.10`).
3. Preserved the initial `rvm ruby-4.0.10` gemset run (`raw_pass7e4_results/`, `logs/primary__*.log`).
4. Executed the **unmodified** 12-run matrix across isolated clean environments (no user gemset shadowing) for both MRI `4.0.10` and `4.1.0` (`unmodified_clean_4_0_10/`, `unmodified_clean_4_1_0/`, `logs/unmod_clean__*.log`).
5. Kept `pass7e4_local_execution_bundle/` 100% frozen and created minimal, owner-approved fixes in `patched_suite_candidates/` (`PATCHES.diff`), then executed the full 12-run matrix across clean isolated environments for both MRI `4.0.10` and `4.1.0` (`patched_clean_4_0_10/`, `patched_clean_4_1_0/`, `logs/patched_clean__*.log`).

## Redaction notice

Windows username segments (`/mnt/c/Users/<user>/`) in `environment/ruby_4_0_10_env.txt` `PATH` output were redacted to `/mnt/c/Users/[REDACTED]/` (see `environment/REDACTION_NOTE.txt`). No test logs were modified.

## Reproduction commands

Unmodified clean isolated runs:

```bash
env -u GEM_HOME -u GEM_PATH -u MY_RUBY_HOME -u RUBY_VERSION -u IRBRC \
  PATH="/home/nemesis/.rvm/rubies/ruby-4.0.10/bin:/usr/local/bin:/usr/bin:/bin" \
  PASS7E4_OUTPUT_DIR="$(pwd)/pass7e4_certification_report/unmodified_clean_4_0_10" \
  RUBY_4010_BIN="/home/nemesis/.rvm/rubies/ruby-4.0.10/bin/ruby" \
  RUBY_410_BIN="/nonexistent-skip-for-isolated-pass" \
  bash pass7e4_local_execution_bundle/run_pass7e4_matrix.sh

env -u GEM_HOME -u GEM_PATH -u MY_RUBY_HOME -u RUBY_VERSION -u IRBRC \
  PATH="/home/nemesis/.rvm/rubies/ruby-4.1.0/bin:/usr/local/bin:/usr/bin:/bin" \
  PASS7E4_OUTPUT_DIR="$(pwd)/pass7e4_certification_report/unmodified_clean_4_1_0" \
  RUBY_4010_BIN="/nonexistent-skip-for-isolated-pass" \
  RUBY_410_BIN="/home/nemesis/.rvm/rubies/ruby-4.1.0/bin/ruby" \
  bash pass7e4_local_execution_bundle/run_pass7e4_matrix.sh
```

Patched candidate clean isolated runs: swap `pass7e4_local_execution_bundle` for `pass7e4_certification_report/patched_suite_candidates`.

Verify report integrity:

```bash
cd pass7e4_certification_report && sha256sum -c SHA256SUMS
```
