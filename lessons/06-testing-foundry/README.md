# Lesson 5 — Testing with Foundry

**Duration:** ~60 min · **Mode:** live-along, local Foundry
**Practice:** write a test suite for the `Escrow` running example.

## Objective

Establish test-driven habits using Solidity-native `forge test`. In an
immutable, adversarial environment, tests aren't a nicety — they're how you find
the bug *before* it's on-chain forever. Cover assertions, `setUp`, the core
`vm` cheatcodes, expected reverts, gas reports, and a taste of fuzzing.

## Learning outcomes

Attendees can:

- Write and run tests with `forge test` and read `-vvv` traces.
- Use `setUp`, `assertEq`, and the `vm` cheatcodes `prank`, `deal`, `expectRevert`,
  `expectEmit`.
- Test both happy paths and, crucially, revert paths (including custom errors).
- Produce a gas report and understand what drives cost.

## Concept-before-tool

The tool is `forge test`. Frame it first: *"Tests are contracts too. Each
`test_*` function runs against a fresh deployment, so tests are isolated. The
`vm` object is a cheat panel that lets you impersonate accounts, hand out ETH,
and assert on reverts — things impossible on a real chain."*

## Timing

| Time    | Segment | Notes |
| ------- | ------- | ----- |
| 0:00–0:06 | Why test here matters | Immutable + adversarial + real money. |
| 0:06–0:14 | Anatomy of a test | `import Test`, `setUp`, `test_*`, `assertEq`. |
| 0:14–0:26 | Cheatcodes | `prank` (impersonate), `deal` (fund), `makeAddr`. |
| 0:26–0:38 | Testing reverts | `expectRevert` with custom-error selectors + data. |
| 0:38–0:46 | `expectEmit` | Assert the `Pledged` event fires as expected. |
| 0:46–0:53 | Gas report + fuzzing | `--gas-report`; a single `testFuzz_` example. |
| 0:53–1:00 | Recap + take-home | |

## Talking points

- **Isolation.** `setUp()` re-runs before every test, so a fresh `Escrow` each
  time. No shared state, no order-dependence.
- **`vm.prank(addr)`** sets `msg.sender` for the *next* call — this is how you
  test `onlyOwner` and per-backer logic. `vm.deal(addr, amount)` sets a balance.
- **Reverts are half the spec.** A contract's guarantees are as much about what
  it *rejects*. Match custom errors precisely — with data, use
  `abi.encodeWithSelector(Err.selector, args...)`.
- **`expectEmit`.** The boolean flags choose which topics/data to check; then you
  "emit" the expected event right before the call.
- **Gas report.** `forge test --gas-report` shows per-function gas. Tie back to
  Lesson 1: storage writes dominate. This is the "gas challenge" spirit from the
  online course.
- **Fuzzing.** Give a parameter to a `testFuzz_*` function and Foundry throws
  hundreds of random inputs at it. `vm.assume` filters invalid ones.

## The tests

See [`code/test/Escrow.t.sol`](./code/test/Escrow.t.sol). It assumes the
`Escrow.sol` solution from Lesson 4 sits in `src/`. Run:

```bash
forge test -vvv
forge test --gas-report
```

## Test map (also in slides)

```mermaid
flowchart TD
  S[setUp: deploy fresh Escrow as owner] --> H[Happy: pledge records + emits]
  S --> W[Happy: withdraw at goal pays owner]
  S --> R1[Revert: zero pledge]
  S --> R2[Revert: withdraw not owner]
  S --> R3[Revert: withdraw before goal]
  S --> F[Fuzz: totals accumulate for any amount]
```

## Hands-on

Copy the test file into `test/`, run `forge test -vvv`, then deliberately break
the contract (e.g. remove the `onlyOwner` guard) and watch a test go red.

## Take-home

Reach full coverage of your `Escrow`, including the `setGoalReachedMessage`
function you added in Lesson 4. Add at least one test that would fail if the
`goal` check were removed.

## Common pitfalls

- Forgetting `vm.prank` only affects the very next call.
- Matching a custom error by name only when it carries data — use the encoded form.
- Testing only happy paths (the most common real-world gap).

## Success check

A green suite for `Escrow` plus a gas report the attendee can read and explain.
