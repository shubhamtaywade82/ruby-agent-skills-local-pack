---
name: ruby-metaprogramming-and-introspection
description: Dynamic dispatch, hooks, reflection, evaluation and dynamic definition. Use when using method_missing, respond_to_missing?, lifecycle hooks, reflection or eval-family apis.
metadata:
  project: ruby-agent-skills
  status: draft-not-technically-certified
  canonical-ids: "RUBY-RUNTIME-001;RUBY-RUNTIME-002;RUBY-RUNTIME-003;RUBY-RUNTIME-004"
---

# Ruby Metaprogramming And Introspection

> **Status:** `DRAFT_NOT_TECHNICALLY_CERTIFIED`. Do not claim runtime compatibility until G3 evidence is reviewed.

## When to use
When using method_missing, respond_to_missing?, lifecycle hooks, reflection or eval-family APIs.

## When not to use
Do not evaluate untrusted input; use explicit allow-lists for externally selected operations.

## Canonical contract
Apply the canonical rules listed below only when the task falls within this skill's trigger. Preserve Ruby's documented semantics, make behavior explicit, and prefer the smallest change that maintains the consuming repository's established contracts.

- **Canonical IDs:** `RUBY-RUNTIME-001`, `RUBY-RUNTIME-002`, `RUBY-RUNTIME-003`, `RUBY-RUNTIME-004`
- **Version policy:** MRI Ruby `>= 4.0.10, < 4.2` is the approved target range; Pass 7E4 provides conditional local runtime evidence on MRI Ruby 4.0.10/4.1.0 with explicit restrictions, and G3 sign-off remains pending.
- **Evidence:** source-backed claims, cross-source synthesis, official documentation and engineering recommendations must remain distinguishable. Runtime claims require named runtime evidence.

## Required workflow
1. Inspect the consuming repository's `.ruby-version`, Gemfile, gemspec, lockfile, CI matrix and neighboring implementation/tests. Do not infer the project's runtime from the local shell alone.
2. Read the canonical rules and evidence relevant to this task; retain version qualifications and source limitations.
3. Identify the public contract, object ownership, failure modes and security boundary affected by the change.
4. Implement the smallest coherent change; avoid unrelated refactors and speculative abstractions.
5. Add or update tests using the repository's existing framework. Do not impose RSpec or Minitest configuration.
6. Run focused tests and then the documented regression suite. Record exact commands, runtime, results, failures, errors and skips.
7. If execution is unavailable, mark it `NOT_RUN` or `BLOCKED`; never report a pass based on static inspection.

## Required behavior
- Follow the task-specific trigger and hand off neighboring concerns to their owning skills rather than duplicating their rules.
- State assumptions and preconditions; validate externally supplied values at trust boundaries.
- Preserve backwards compatibility unless a breaking change is explicitly authorized.
- Prefer explicit, deterministic behavior over hidden global state, implicit coercion or surprising side effects.
- Cover positive, negative and boundary behavior with tests appropriate to the contract.
- Keep source facts, synthesis, recommendations and runtime-confirmed claims clearly labelled.

## Prohibited behavior
- Do not invent Ruby, Rails, gem or runtime behavior.
- Do not use visibility as authorization or trust boundary.
- Do not execute untrusted Ruby source or interpolate untrusted input into shell command strings.
- Do not silently swallow unexpected errors, change test expectations to force green, or claim unexecuted checks passed.
- Do not change runtime/dependency versions without compatibility and deployment review.

## Examples and counterexamples
Use a minimal example that demonstrates the relevant Ruby API and contract. Before adopting it, verify the exact API behavior against the repository's supported runtime. Avoid examples that depend on unqualified historical behavior or hidden global state.

## Verification checklist
- [ ] Positive behavior and the primary contract are covered.
- [ ] Negative and boundary behavior are covered.
- [ ] Version-sensitive behavior is explicitly qualified.
- [ ] Tests use the repository's existing framework and commands.
- [ ] Exact runtime and command results are recorded; otherwise `NOT_RUN`/`BLOCKED`.
- [ ] Security implications and neighboring skill ownership are reviewed.

## Evidence and related rules
- Canonical IDs: `RUBY-RUNTIME-001`, `RUBY-RUNTIME-002`, `RUBY-RUNTIME-003`, `RUBY-RUNTIME-004`
- Detailed guidance: [Rule guide](references/RULE_GUIDE.md)
- Provenance boundaries: [Evidence and sources](references/EVIDENCE_AND_SOURCES.md)
- Rails-specific and RSpec/Minitest-specific material remains in separate workstreams.
