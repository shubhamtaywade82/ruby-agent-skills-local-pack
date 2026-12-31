# G3 Certification Decision

- **Decision:** `CONDITIONALLY_CERTIFIED_WITH_EXPLICIT_RESTRICTIONS`
- **Scope tested:** Six deterministic Pass 7E4 suites executed via the updated, self-isolating `evaluation/pass7e4/bundle/run_pass7e4_matrix.sh` on both MRI Ruby `4.0.10` and `4.1.0` on Linux `x86_64` (WSL2 Ubuntu `22.04.5 LTS`). No consuming application repository was tested.
- **Runtime identities:**
  - MRI Ruby `4.0.10` — `/home/nemesis/.rvm/rubies/ruby-4.0.10/bin/ruby` (binary SHA-256 `a02e59e7...`, tarball SHA-256 `b53eef33...` verified vs `ruby-lang.org`, default `json 2.18.3`, `minitest 6.0.0`)
  - MRI Ruby `4.1.0` — `/home/nemesis/.rvm/rubies/ruby-4.1.0/bin/ruby` (binary SHA-256 `d17aff4e...`, tarball SHA-256 `26d71377...` verified vs `ruby-lang.org`, default `json 3.3.2`, `minitest 6.1.0`)
- **Platform:** Linux `x86_64` (WSL2 Ubuntu `22.04.5 LTS`, kernel `6.18.33.2-microsoft-standard-WSL2`)
- **Final normative matrix:** **12/12 `PASS` × 2 consecutive reproducible runs** (`final_pass7e4_results/` and `final_pass7e4_repro_check/`), **185 runs / 416 assertions / 0 failures / 0 errors / 1 explicit `ri` skip per runtime**, launched directly from the default `ruby-4.0.6` shell.
- **Evidence package revision:** Base commit `9fc7455d75cf2afe28edfd6ae7955d1d4103ac60` (`main`) plus approved minimal fixes in `evaluation/pass7e4/bundle/` (manifest refreshed and verified 17/17; original pre-fix hashes preserved in `input_manifest.csv` and `patched_suite_candidates/PATCHES.diff`).

## Fixes Applied and Verified

1. **`run_pass7e4_matrix.sh` (`SR-03`):** Clears caller `GEM_HOME`, `GEM_PATH`, `MY_RUBY_HOME`, `RUBY_VERSION`, and `IRBRC`, and prepends target `bindir` to `PATH` per invocation so multi-Ruby shells cannot leak gems or binaries.
2. **`pass7e3_security_production_smoke.rb` (`SEC-12`):** Guards `create_additions: false` for `JSON::VERSION.split('.').first.to_i < 3` (only `create_additions` occurrence in the repo; Ruby `4.1.0` bundles `json 3.3.2`).
3. **`pass7c3`, `pass7c4`, `pass7e2`:** Pads mutated-hash-key lookup hashes with 8 entries to force `st_table` lookup, eliminating the proven 1/256 MRI `ar_table` 8-bit hash-tag flake.
4. **`pass7c6_quality_tooling_smoke.rb`:** Resolves tools via `RbConfig::CONFIG['bindir']`, pins active `rake`/`minitest` versions, checks boolean presence for optional tools (`rubocop`/`yard`), and emits an explicit `skip` when core `ri` docs are absent (`--disable-install-doc`).
5. **`pass7e4_package_manifest.csv`:** Updated and verified 17/17 against the patched bundle files.

## Remaining Restrictions (Why Conditional, Not Unconditional)

1. `pass7c6#test_ri_can_display_a_core_api_reference` is explicitly **skipped** on both runtimes (`--disable-install-doc` builds lack `share/ri/`).
2. Consuming application/security residuals (`SEC-02`–`SEC-09`: TOCTOU write safety, subprocess timeout/reaping, real app authz, real logger/APM redaction, hostile regex, Ractor/worker supervision, consuming app lockfile/native-extension builds) remain open.
3. Native Windows, macOS, JRuby, and TruffleRuby are excluded and untested.
4. Independent human/external G3 review sign-off is pending.
5. G1, G2, and G4 remain separate gates.

## Reviewer and date

- Prepared by: Antigravity (local runtime verification agent)
- Date: 2026-12-31 (UTC) / 2027-01-01 (IST)
- Independent G3 human/external review: **PENDING**
