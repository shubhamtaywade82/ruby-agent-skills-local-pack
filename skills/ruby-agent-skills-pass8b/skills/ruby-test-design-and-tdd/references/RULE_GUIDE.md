# Ruby Test Design And Tdd — Rule Guide

## Scope
Framework-neutral test design, TDD, behavioral contracts and regression strategy.

## Activation
When designing test boundaries, reproducing bugs or choosing test evidence independent of a specific framework.

## Boundary
RSpec and Minitest syntax/conventions remain in their separate workstreams.

## Canonical ownership
`RUBY-QUALITY-001`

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
