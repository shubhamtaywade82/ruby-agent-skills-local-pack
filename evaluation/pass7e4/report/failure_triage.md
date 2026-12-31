# Failure Triage and Root-Cause Analysis (Updated for Ruby 4.0.10 + 4.1.0)

All raw logs are preserved unaltered across `logs/`:
- `logs/primary__*.log` — initial `rvm ruby-4.0.10` gemset run (before `4.1.0` install)
- `logs/unmod_clean__*.log` — unmodified canonical suites on clean isolated `4.0.10` and `4.1.0`
- `logs/patched_clean__*.log` — owner-approved patched candidates (`patched_suite_candidates/PATCHES.diff`) on clean isolated `4.0.10` and `4.1.0`

Baseline runs used unmodified copies of the original suites. The approved fixes identified below were subsequently applied to the canonical `evaluation/pass7e4/bundle/` and verified in the final matrix; pre-fix logs are preserved verbatim.

## Triage Summary

### 1. `pass7e3_security_production_smoke.rb` — `json >= 3.0` removed `create_additions` (CONFIRMED STDLIB BREAK ON RUBY 4.1.0)

- **Observed:**
  - `FAIL` (1F, 2E) on initial `rvm ruby-4.0.10` gemset (`json 3.2.0`) — `logs/primary__4.0.10_pass7e3_security_production_smoke.log`
  - `PASS` (30/45/0F/0E/0S) on clean `4.0.10` (default `json 2.18.3`) — `logs/unmod_clean__4.0.10_pass7e3_security_production_smoke.log`
  - **`FAIL` (1F, 2E) on clean `4.1.0` (bundled default `json 3.3.2`)** — `logs/unmod_clean__4.1.0_pass7e3_security_production_smoke.log`
- **Root cause:** `json >= 3.0` (now bundled by default in MRI Ruby `4.1.0` as `json 3.3.2`) removed `create_additions` from `JSON.parse` and disables object additions by default.
- **Patched verification:** Guarding `options[:create_additions] = false if JSON::VERSION.split('.').first.to_i < 3` passes `30/45/0F/0E/0S` on **both** `4.0.10` (`json 2.18.3`) and `4.1.0` (`json 3.3.2`) (`logs/patched_clean__*.log`).

### 2. `pass7e2` / `pass7c3` / `pass7c4` — 1/256 MRI `ar_table` 8-bit hash-tag collision flake (CONFIRMED SUITE DEFECT)

- **Observed:** Failed once on `pass7e2` line 133 (`logs/primary__4.0.10_pass7e2_g3_contract_suite.log`, seed `31316`: `Expected :value to be nil`).
- **Root cause (empirically proven):** 1-entry MRI `ar_table` compares only bits `0..7` of `key.hash`. Flipping any bit `8..15` still returned `:hit`, while a 20-entry `st_table` returned `nil` for all bits `0..15`. Per-process SipHash randomization causes `('before'.hash & 0xFF) == ('after'.hash & 0xFF)` with probability 1/256 (~0.39%), reproduced 1/100 across fresh processes (`xor=0x3670ff169eb8c500`).
- **Patched verification:** Inserting 8 padding keys (`8.times { |i| hash[:"pad_#{i}"] = i }`) forces `st_table` full-hash lookup without changing key classes or semantics. Passes `0F/0E/0S` on both `4.0.10` and `4.1.0`.

### 3. `pass7c6_quality_tooling_smoke.rb` — Environment/Portability Assumptions (CONFIRMED SUITE DEFECTS)

- **Observed (unmodified):** `FAIL` on both clean `4.0.10` and clean `4.1.0` (`14/39/1F/2E/0S`); also extra 1F on initial `rvm ruby-4.0.10` gemset where `rubocop` was installed.
- **Causes:**
  1. Hardcoded `'bundle3.3'` (2E) and bare `PATH` tool names (`ruby`, `rake`, `rdoc`, `irb`, `gem`, `ri`).
  2. Pinned historical `rake = 13.2.1` and `minitest = 5.20.0` under `bundle lock --local`.
  3. Assumed core `ri String#strip` docs installed (both runtimes built with `--disable-install-doc`).
  4. Hardcoded `assert_equal false, rubocop_installed` / `yard_installed`.
- **Patched verification:** Resolves tools via `RbConfig::CONFIG['bindir']`, pins active `rake`/`minitest` versions, checks boolean presence for optional tools, and emits an explicit `SKIP` when core `ri` docs are absent. Result: **`14 runs, 57 assertions, 0 failures, 0 errors, 1 skips`** on **both** `4.0.10` and `4.1.0`.

### 4. Former Block: MRI Ruby `4.1.0` — RESOLVED

- Downloaded from `https://cache.ruby-lang.org/pub/ruby/4.1/ruby-4.1.0.tar.gz`, verified SHA-256 `26d71377347b7d8c608b562684ebdcd052737586da1b0891c4766ec65a6be2d3` against `ruby-lang.org`, built cleanly into `$HOME/.rvm/rubies/ruby-4.1.0`, and executed across all 6 suites (unmodified and patched).
