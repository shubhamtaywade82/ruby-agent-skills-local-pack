# Environment Report — Pass 7E4 Preflight (Both Runtimes Verified)

## Host Platform

| Field | Value |
|---|---|
| OS | Ubuntu 22.04.5 LTS (Jammy Jellyfish), running under WSL2 |
| Kernel | `Linux <host> 6.18.33.2-microsoft-standard-WSL2 #1 SMP PREEMPT_DYNAMIC Thu Jun 18 21:54:43 UTC 2026 x86_64 x86_64 x86_64 GNU/Linux` |
| Architecture | `x86_64` |
| Default shell | `/usr/bin/zsh` (runner executed via `bash`) |
| Python | `/usr/bin/python3` |

## Repository Identity

| Field | Value |
|---|---|
| Repository path (at run time) | `$HOME/projects/nemesis-workspace/Ruby_Agent_Skills_Local_Execution_and_Certification_Pack` |
| Repository path (after 2027-01-01 restructure) | `$HOME/projects/nemesis-workspace/ruby-agent-skills-local-pack` |
| Branch | `main` |
| Commit SHA (evidence baseline) | `9fc7455d75cf2afe28edfd6ae7955d1d4103ac60` |
| Bundle normalization | Baseline runs used unmodified copies of the original suites; approved fixes were later applied to `evaluation/pass7e4/bundle/` and `pass7e4_package_manifest.csv` was refreshed and verified. See `certification_decision.md`. |
| Consuming application lockfile | None in scope (standalone conformance pack) |

## Target Runtime 1 — MRI Ruby 4.0.10 (`VERIFIED & EXECUTED`)

| Field | Value |
|---|---|
| Executable path | `$HOME/.rvm/rubies/ruby-4.0.10/bin/ruby` |
| Executable SHA-256 | `a02e59e7d22cddd57ffb47ee2f7ed11a0dd1bfedbb04deb72b127d890bbe16f3` |
| Source tarball SHA-256 | `b53eef3371fa5d3e3b74340edcd015f06d5d8853968d4e539a5264fce41ed9f1` — **MATCHES `ruby-lang.org`** |
| `ruby -v` | `ruby 4.0.10 (2026-11-19 revision a704b7cd95) +PRISM [x86_64-linux]` |
| Configure flags | `--prefix=$HOME/.rvm/rubies/ruby-4.0.10 --disable-install-doc --enable-shared` |
| `RUBY_PLATFORM` | `x86_64-linux` |
| RubyGems / Bundler | `4.0.20` / `4.0.20` |
| Rake / RDoc / RI / IRB | `13.4.2` / `8.1.0` / `ri 8.1.0` (`share/ri/` absent due to `--disable-install-doc`) / `1.19.0` |
| Default Minitest / JSON | `6.0.0` / `2.18.3` (clean env); user gemset has `6.1.0` / `3.2.0` + `rubocop` |

## Target Runtime 2 — MRI Ruby 4.1.0 (`VERIFIED & EXECUTED`)

| Field | Value |
|---|---|
| Executable path | `$HOME/.rvm/rubies/ruby-4.1.0/bin/ruby` |
| Executable SHA-256 | `d17aff4ed2e08508db1832342b92f1e05fc3b5450c955b81a97789b98ae135ac` |
| Source tarball SHA-256 | `26d71377347b7d8c608b562684ebdcd052737586da1b0891c4766ec65a6be2d3` — **MATCHES `ruby-lang.org`** (`https://cache.ruby-lang.org/pub/ruby/4.1/ruby-4.1.0.tar.gz`) |
| `ruby -v` | `ruby 4.1.0 (2026-12-25 revision 149c31e378) +PRISM [x86_64-linux]` |
| Configure flags | `--prefix=$HOME/.rvm/rubies/ruby-4.1.0 --disable-install-doc --enable-shared` |
| `RUBY_PLATFORM` | `x86_64-linux` |
| RubyGems / Bundler | `4.1.4` / `4.1.4` |
| Rake / RDoc / RI / IRB | `13.4.2` / `8.2.0` / `ri 8.2.0` (`share/ri/` absent due to `--disable-install-doc`) / `1.19.0` |
| Default Minitest / JSON | `6.1.0` / `3.3.2` (bundled defaults — `json 3.3.2` ships with Ruby 4.1.0!) |
| `rubocop` / `yard` / `bundle3.3` | `NOT_FOUND` / `NOT_FOUND` / `NOT_FOUND` |
| Install note | RVM `1.29.12` catalog did not yet list `4.1.0`; built directly from the verified official tarball into `$HOME/.rvm/rubies/ruby-4.1.0`. |

## Isolation Note

- Each runtime was executed with `env -u GEM_HOME -u GEM_PATH -u MY_RUBY_HOME -u RUBY_VERSION -u IRBRC` and its own `bin/` directory first on `PATH`, preventing cross-Ruby leakage from the default shell `ruby-4.0.6` or user gemsets.
- Windows username segments in `environment/ruby_4_0_10_env.txt` `PATH` were redacted to `/mnt/c/Users/[REDACTED]/` (see `environment/REDACTION_NOTE.txt`).
- Narrative report Markdown uses `$HOME` for the local home directory and `<host>` for the hostname; raw logs and evidence CSV/JSON files retain the original run paths and host output byte-for-byte for auditability.
