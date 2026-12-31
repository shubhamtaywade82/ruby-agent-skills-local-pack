# G3 Certification Decision

- **Decision:** `CONDITIONALLY_CERTIFIED_WITH_EXPLICIT_RESTRICTIONS`
- **Scope tested:** Six deterministic Pass 7E4 suites executed cleanly on both MRI Ruby `4.0.10` and `4.1.0` (both unmodified canonical bundle and separate `patched_suite_candidates/` copy) on Linux `x86_64` (WSL2 Ubuntu `22.04.5 LTS`). No consuming application repository was tested.
- **Runtime identities:**
  - MRI Ruby `4.0.10` — `/home/nemesis/.rvm/rubies/ruby-4.0.10/bin/ruby` (binary SHA-256 `a02e59e7...`, tarball SHA-256 `b53eef33...` verified vs `ruby-lang.org`, default `json 2.18.3`, `minitest 6.0.0`)
  - MRI Ruby `4.1.0` — `/home/nemesis/.rvm/rubies/ruby-4.1.0/bin/ruby` (binary SHA-256 `d17aff4e...`, tarball SHA-256 `26d71377...` verified vs `ruby-lang.org`, default `json 3.3.2`, `minitest 6.1.0`)
- **Platform:** Linux `x86_64` (WSL2 Ubuntu `22.04.5 LTS`, kernel `6.18.33.2-microsoft-standard-WSL2`)
- **Suites executed:** 12/12 unmodified (4.0.10: 5P/1F; 4.1.0: 4P/2F) + 12/12 patched candidate (12/12 `PASS`, 0F, 0E, 1 explicit `ri` skip per runtime; 185 runs / 416 assertions per runtime)
- **Evidence package revision/hash:** Repository commit `9fc7455d75cf2afe28edfd6ae7955d1d4103ac60` (`main`); 17/17 bundle files intact and unchanged; report checksums in `SHA256SUMS`.

## Evidence reviewed

- `input_manifest.csv` — all 10 required artifacts verified against `pass7e4_package_manifest.csv`; 2 hash-differing supplement duplicates excluded.
- `environment_report.md` and `environment/` — verified official `ruby-lang.org` tarball checksums, binary hashes, tool versions.
- `static_review.md` and `failure_triage.md` — full root-cause analysis and reproduction evidence.
- `runtime_results.csv`, `summary.json`, `summary.md`, `logs/` — 36 rows spanning initial gemset run, clean unmodified 12-run matrix, and clean patched-candidate 12-run matrix.
- `patched_suite_candidates/PATCHES.diff` — minimal diffs keeping `pass7e4_local_execution_bundle/` frozen.
- `security_residuals.md` — SEC-01 through SEC-13 reconciled.

## Restrictions and conditions for full `CERTIFIED_WITHIN_DECLARED_SCOPE`

1. **Adopt or approve `patched_suite_candidates/PATCHES.diff`** into the normative test suites (specifically: `json >= 3.0` `create_additions` guard in `pass7e3`, `st_table` padding against 1/256 MRI `ar_table` hash-tag flake in `pass7c3`/`pass7c4`/`pass7e2`, and `RbConfig::CONFIG['bindir']` / active gem versions / optional tool assertions in `pass7c6`).
2. **Update normative guidance referencing `JSON.parse(..., create_additions: false)`** (`SEC-12`), since MRI Ruby `4.1.0` bundles `json 3.3.2` by default.
3. **Explicit skip retained:** `pass7c6#test_ri_can_display_a_core_api_reference` was skipped on both runtimes because both RVM/source builds used `--disable-install-doc` (no `share/ri/`).
4. **Application/security residuals remain open:** `SEC-02`–`SEC-09` (TOCTOU, subprocess timeout/reaping, real app authz, logger/APM redaction, hostile regex, Ractor/worker supervision, consuming app lockfile/native-extension builds).
5. **Independent human/external G3 review** sign-off pending.

## Exclusions

- Native Windows, macOS, JRuby, and TruffleRuby were **not** tested and are **not** certified.
- No consuming application repository or production security scan was executed.
- G1, G2, and G4 remain separate gates.

## Decision rationale

Both exact target MRI runtimes (`4.0.10` and `4.1.0`) are now installed from verified official `ruby-lang.org` tarballs and executed cleanly across all 12 suite/runtime combinations, including all 5 Ruby 4.1-specific contracts in `pass7e2_g3_contract_suite.rb`. With minimal, behavior-preserving suite fixes verified separately in `patched_suite_candidates/`, the entire matrix passes **12/12 (0 failures, 0 errors, 1 explicit `ri` skip per runtime)**. Conditional certification accurately captures that runtime compatibility is demonstrated while explicitly flagging the unmodified `json 3.3.2`/`pass7c6` failures, the `ri` doc skip, open app-security residuals, and pending independent sign-off.

## Reviewer and date

- Prepared by: Antigravity (local runtime verification agent)
- Date: 2026-12-31 (UTC) / 2027-01-01 (IST)
- Independent G3 human/external review: **PENDING**
