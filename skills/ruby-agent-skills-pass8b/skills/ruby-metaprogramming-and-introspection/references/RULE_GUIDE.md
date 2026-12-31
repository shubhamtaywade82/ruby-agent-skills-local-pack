# Ruby Metaprogramming And Introspection — Rule Guide

## Scope
Dynamic dispatch, hooks, reflection, evaluation and dynamic definition.

## Activation
When using method_missing, respond_to_missing?, lifecycle hooks, reflection or eval-family APIs.

## Boundary
Do not evaluate untrusted input; use explicit allow-lists for externally selected operations.

## Canonical ownership
`RUBY-RUNTIME-001`, `RUBY-RUNTIME-002`, `RUBY-RUNTIME-003`, `RUBY-RUNTIME-004`

## Engineering workflow
- Identify the exact Ruby operation and the receiver/object involved.
- Check official documentation for the target Ruby version.
- Preserve explicit input, output, error, mutation and side-effect contracts.
- Prefer narrow APIs and explicit dependencies.
- Test edge cases and failure behavior using repository conventions.
- Record runtime evidence separately from source and static review.

## Review questions
1. Does this task genuinely match the trigger?
2. Is a neighboring skill the correct owner for part of the work?
3. Are all assumptions, version boundaries and side effects explicit?
4. Could untrusted input, reflection, shared state or external IO change the risk?
5. Are tests proving observable behavior rather than incidental implementation?
6. Are claims supported by a source locator, official documentation or named runtime result?
