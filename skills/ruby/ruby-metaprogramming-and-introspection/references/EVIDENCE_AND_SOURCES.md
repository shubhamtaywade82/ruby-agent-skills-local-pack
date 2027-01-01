# Evidence and Sources

## Canonical IDs
`RUBY-RUNTIME-001`, `RUBY-RUNTIME-002`, `RUBY-RUNTIME-003`, `RUBY-RUNTIME-004`

## Evidence classes
- `SOURCE_CONFIRMED`: statement located in the identified source.
- `OFFICIAL_DOC_CONFIRMED`: supported by official documentation for the stated version.
- `CROSS_SOURCE_SYNTHESIS`: combined interpretation of multiple sources.
- `ENGINEERING_RECOMMENDATION`: recommendation, not a direct source quotation.
- `RUNTIME_CONFIRMED`: only after reproducible execution naming implementation and version.
- `NOT_RUN` / `BLOCKED`: execution not performed or unavailable.

## Source boundary
Use the canonical evidence register and cumulative Ruby engineering master for detailed provenance. Historical examples are not automatically current. Missing source artifacts accepted as known limitations remain unavailable; do not reconstruct their content.

## Runtime boundary
Approved target policy: MRI Ruby `>= 4.0.10, < 4.2`. Pass 7E4 local execution provides conditional G3 evidence on MRI Ruby 4.0.10/4.1.0 with explicit restrictions (see `evaluation/history/pass7e4/report/certification_decision.md`); G3 sign-off remains pending. Ruby 3.3.8 observations do not establish compatibility with Ruby 4.x.

## Official documentation
- https://docs.ruby-lang.org/en/4.0/
- https://www.ruby-lang.org/en/downloads/branches/
- https://agentskills.io/specification
