# Ruby Exceptions And Resource Cleanup — Rule Guide

## Scope
Exception taxonomy, propagation, recovery and deterministic cleanup.

## Activation
When handling exceptions, retries, ensure, file/resource cleanup or preserving original failures.

## Boundary
Do not use as permission to rescue Exception broadly or hide failures.

## Canonical ownership
`RUBY-CORE-011`, `RUBY-CORE-012`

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
