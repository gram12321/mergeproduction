---
name: tdd-gram
description: Use for approved MergeProduction behavior changes, bug fixes, or refactors when the user requests TDD or a fail-first test cycle is practical.
---

# TDD Gram

## Rule

Test first. Watch it fail for the expected reason. Implement only enough code to pass. Refactor only while green.

Use for game-rule, simulation, persistence, state, and behavior changes when a focused test seam exists and TDD was requested or is otherwise appropriate. Do not force a fail-first loop on throwaway prototypes, generated code, config-only changes, or setup with no meaningful test seam; use proportionate checks and continue without an extra confirmation. Exploration is allowed, but discard it only where it conflicts with the chosen test-first slice.

Iron law: no production behavior without a failing test first. Code written first is not trusted; delete it and reimplement from tests.

## Plan

Before coding:

- Establish the public interface and priority behaviors from the request, approved design, existing callers, and tests. Continue with established behavior; ask only when an unresolved choice materially changes the public contract.
- Use the project's domain language and current authoritative docs when they exist.
- List observable behaviors, not implementation steps.
- Design small, deep interfaces: few methods, simple params, complexity hidden inside.
- Do not write all tests first. Work in vertical slices: one test, one implementation, repeat.

## Cycle

1. RED: write one minimal test for one behavior through a public interface.
2. Verify RED: run it; it must fail because the behavior is missing, not because of typos or setup.
3. GREEN: write the simplest code that passes; add no speculative features and do no refactor.
4. Verify GREEN: run the focused test and relevant suite; output should be clean.
5. REFACTOR: while green, remove duplication, improve names, extract helpers, deepen modules, move logic to the right owner, and replace primitive obsession where useful.
6. Repeat with the next behavior.

If the new test passes immediately, it tests existing behavior or the wrong thing. Fix the test. If it errors, fix setup until it fails correctly.

## Test Design

Good tests read like specifications:

- Behavior callers care about.
- Public API only; private helpers are tested through public behavior.
- Clear name, one logical assertion, stable under internal refactor.
- Bug fixes start with a regression test.

Hypothetical example (only if the approved rules define such a case): given an input specified as rejected, assert that the command returns the contract's rejection result. The contract, not this skill, defines which inputs are rejected.

Bad tests reveal implementation:

- Mock internal collaborators.
- Test private methods.
- Assert call counts, call order, or mock existence.
- Query storage directly when a public read interface exists.
- Break when behavior is unchanged but internals move.

## Mocking

Mock only system boundaries: external APIs, time, randomness, filesystem, and sometimes databases when a test DB is not practical.

Do not mock code you own. Before mocking, know the real dependency's side effects, preserve side effects the test needs, and mock the slow or external layer instead of the high-level behavior under test. Mock data must match the real schema completely.

Never add test-only methods to production classes; put cleanup and fixtures in test utilities. If mock setup is larger than the test, prefer an integration test or simplify the design.

## Interface Pressure

Hard-to-test code is design feedback:

- Accept dependencies; do not construct external clients inside business logic.
- Return values instead of hiding outcomes in side effects.
- Keep surfaces small.
- Prefer specific boundary functions over one generic fetcher with conditional mocks.
- If you must mock everything, decouple the code.

## Completion

Before claiming done:

- Each new public function, changed behavior, edge case, and error path has a test that failed first.
- The focused tests and the relevant existing suite pass with clean output.
- Tests exercise real behavior, not mocks.
- Refactors stayed green after each step.
- No test-only production API or over-complex mock remains.

## Red Flags

"I'll test after", "manual testing is enough", "too simple to test", "keep code as reference", "spirit not ritual", "just this once", "mock it to be safe", or "testing is a follow-up" are signals to check the affected behavior against the TDD scope. Restart that behavior slice from a failing test when its approved contract and a useful test seam exist; keep unrelated work and proportionate setup/configuration validation.

## Stuck

Write the wished-for API from the established contract, then the assertion. If setup is huge, add helpers or simplify the interface. First inspect the current design, callers, and tests; test settled outcomes and keep independent work moving. Ask only when the remaining public outcome cannot be inferred and blocks the requested behavior.
