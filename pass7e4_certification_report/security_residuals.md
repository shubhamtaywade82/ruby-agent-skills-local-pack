# Security Residuals and Application-Level Limitations

Grounded in `pass7e4_local_execution_bundle/pass7e3_residual_risk_register.csv`, `pass7e4_local_execution_bundle/pass7e3_security_controls_register.csv`, and runtime observations on MRI Ruby `4.0.10` and `4.1.0`.

| Risk ID | Priority | Risk | Status | Notes / Evidence |
|---|---|---|---|---|
| SEC-01 | P0 | MRI Ruby 3.3.8 local interpreter affected by 2026-11-18 Regexp/String advisory | `MITIGATED_FOR_TEST_MATRIX` | Both target patched/current runtimes executed (`4.0.10` + `4.1.0`); 3.3.8 not used as baseline. |
| SEC-02 | P1 | Filesystem preflight checks can be TOCTOU-prone | `OPEN` | Existing-target / symlink-escape checks passed on `4.0.10` and `4.1.0`; race-resistant write safety untested. |
| SEC-03 | P1 | Subprocess wrapper lacks timeout/process-group cancellation evidence | `OPEN` | `Open3` argv/env/exit-status passed on both runtimes; bounded runtime/output and process-group reaping untested. |
| SEC-04 | P1 | Application-level authorization is not in the language suite | `OPEN` | Fixture allow-list only; no consuming app principal/resource authz tested. |
| SEC-05 | P1 | Production logs/APM may leak secrets | `OPEN` | Key-based fixture redaction only; no real logger/exception serializer/APM pipeline tested. |
| SEC-06 | P1 | Untrusted serialization and parser resource use | `OPEN_ACTION_REQUIRED` | YAML `safe_load` passed on both runtimes. `pass7e3` `JsonBoundary` fails on default `json 3.3.2` in Ruby `4.1.0` (`create_additions` removed); patched guard passed on both runtimes. |
| SEC-07 | P1 | Attacker-controlled regular expressions can trigger engine risk | `OPEN` | Input bound and encoding checks passed on `4.0.10` and `4.1.0`; no hostile regex/ReDoS payloads run. |
| SEC-08 | P1 | Concurrency shutdown/cancellation and worker failures not certified | `OPEN` | `Mutex`, `Queue`, `Fiber[]`/thread-variable checks passed on both runtimes; Ractor/supervision/cancellation untested. |
| SEC-09 | P1 | Dependency/native extension compatibility untested on target runtimes | `OPEN` | No consuming repository `Gemfile.lock` build/audit performed on `4.0.10` or `4.1.0`. |
| SEC-10 | P2 | Windows path and tempfile behavior not tested | `KNOWN_SCOPE_LIMITATION` | Linux x86_64 (WSL2 Ubuntu) only; native Windows and macOS excluded. |
| SEC-11 | P2 | No application repository supplied for code-site inventory | `KNOWN_SCOPE_LIMITATION` | No targeted scan of `eval`/`send`/`open3`/path/deserialize/logging sites performed on a consuming app. |
| SEC-12 | P1 | `json >= 3.0` (`json 3.3.2` default in Ruby `4.1.0`) removed `create_additions` | `PATCHED_IN_CANDIDATE_OPEN_IN_NORMATIVE` | Confirmed on unmodified Ruby `4.1.0` default stdlib; verified fix in `patched_suite_candidates/PATCHES.diff`. Knowledge docs/guidance referencing `create_additions: false` should be updated for `json 3.x`. |
| SEC-13 | P2 | Ruby `4.0.10` and `4.1.0` tarball provenance verification | `CLOSED` | Both tarballs match published `ruby-lang.org` SHA-256 digests (`4.0.10`: `b53eef33...`, `4.1.0`: `26d71377...`). |

## Explicit Non-Claims

- No hostile exploit payloads or PoCs were executed.
- No application-specific auth/authz, CSRF, SSRF, SQLi, XSS, secret scanning, `bundler-audit`, or `brakeman` checks were run.
- No native Windows, macOS, JRuby, or TruffleRuby runtimes were tested.
- Conditional G3 runtime compatibility does not certify any consuming production application.
