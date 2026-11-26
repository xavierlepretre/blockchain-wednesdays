# Lesson 7 — Security (the dedicated lesson)

**Duration:** ~90 min · **Mode:** server-vs-EVM mindset, Solidity gotchas, live exploit + fix, local Foundry
**Practice:** attendees break `Escrow` (loop, rounding), peek at its "private" storage, then exploit a vulnerable contract, patch it and re-run.

## Objective

The priority lesson. First unlearn the server instincts that fail on the EVM
(immutable code, gas, public state, hostile callers). Then cover the Solidity
gotchas, using the Lesson 5 `Escrow` as the running example. Make the danger
visceral: run a **working re-entrancy exploit** that drains a contract, then fix
it two independent ways and prove the attack now fails. Survey the other
vulnerability classes and instil the habits that prevent most incidents.

## Learning outcomes

Attendees can:

- Name the server assumptions that break on the EVM: immutability, gas, public
  state, no scheduler, no trusted network, deterministic execution.
- Spot Solidity gotchas: integer rounding, default values, `tx.origin`, forced
  ETH, low-level `call`/`delegatecall`, storage layout.
- Read "private" storage with `cast storage` and `cast index`.
- Explain re-entrancy and recognise the vulnerable pattern (interaction before
  effect).
- Exploit it with an attacker contract and prove the drain with a test.
- Fix it via Checks-Effects-Interactions and a `nonReentrant` guard.
- Name the other big classes (access control, unchecked calls, push-vs-pull,
  oracle/front-running) and the habits that mitigate them.
- Design for failure: events instead of arrays, pause switch, limits, audited
  code.

## Concept-before-tool

The "tool" additions are OpenZeppelin's `ReentrancyGuard` and (mentioned) static
analysers like `slither`. Introduce OpenZeppelin as the field's standard,
audited building blocks — *"don't roll your own guards or crypto."* Introduce the
guard only after the class has seen the raw bug and the manual fix, so they
understand what it's doing.

## Timing

Approximate; the slide deck is the source of truth.

| Time    | Segment | Notes |
| ------- | ------- | ----- |
| 0:00–0:03 | Stakes | Immutable + public + valuable = adversarial. |
| 0:03–0:30 | 1. Not your server | Server vs EVM, immutable, gas, unbounded-loop DoS, storage cost, determinism, nobody calls you, reverts, everything public (`cast storage`), no trusted network, hard ceilings. |
| 0:30–0:50 | 2. Solidity gotchas | Integer maths, default values, `msg.sender` vs `tx.origin`, forced ETH, low-level calls, storage layout (`forge inspect`). |
| 0:50–1:00 | Hands-on: break `Escrow` | Unbounded loop with 10,000 pledgers, rounding 2.5% on 40 wei. Predict first. |
| 1:00–1:05 | Peek in `Escrow` storage | Deploy, `cast storage`, `cast index address` to read the `private` mapping. |
| 1:05–1:12 | Re-entrancy explained and spot the bug | The DAO story; `VulnerableEscrow.refund` calls before the state update. |
| 1:12–1:20 | Run the exploit | `Attacker` drains it; the test goes green (= exploit works). |
| 1:20–1:27 | Fix it | Checks-Effects-Interactions; then `nonReentrant` and its storage slot. |
| 1:27–1:30 | Other classes, events, design for failure, habits | Access control, unchecked calls, pull-over-push, events as logs, pause/limits, OpenZeppelin, audits, `slither`. |

The honeypot take-home slide is currently hidden in the deck (`hide: true`).

## Talking points

- **Unlearn the server.** Patch on Friday, free CPU, cheap database, free
  rollback, secrets on the server, trusted callers: each one fails on the EVM.
  Ask "which one bites first?" and return to it at the take-home.
- **Immutable.** No patch, no rollback, a new version is a new address.
  Upgradeable means someone holds the keys (proxies: Lesson 11).
- **Gas and DoS.** Cost is per opcode, paid by the caller, capped per block.
  An array anyone can grow plus a loop that pays everyone (`refundAll`) lets an
  attacker pad it or add one reverting receiver. Fix: pull over push, as
  `Escrow.refund()` already does.
- **Storage is the database.** 32-byte slots, about 20k gas for the first write
  to a slot. Keep big or growing data off-chain; put a hash or an event
  on-chain.
- **Determinism.** No threads, no wall clock, no safe randomness. A deadline
  tolerates seconds of drift; a lottery does not. Name Chainlink VRF.
- **Nobody calls you.** No cron, no outbound HTTP. Every "someone should call
  this" needs an incentive; oracles push data in (Lesson 11).
- **Reverts.** State is undone, gas spent is not. Put cheap checks first.
- **Everything is public.** `private` only blocks other contracts. Demo
  `cast storage` on a `Vault`. Use `msg.sender` as authority; commit a hash to
  hide then reveal.
- **No trusted network.** Any address, including contracts, can call any
  external function. Pending transactions are visible (front-running teaser).
- **Hard ceilings.** 24 KB contract size (EIP-170) and the block gas limit.
  Check no newer EIP changed the code size limit before teaching.
- **Solidity gotchas.** Multiply before divide (40 wei: 1 vs 0); unknown
  mapping keys return zero; authorise with `msg.sender`, not `tx.origin`;
  `address(this).balance` can be inflated by forced ETH, so track
  `totalPledged`; `call` needs a checked return value; `delegatecall` runs
  their code on your storage; reordering variables shifts slots (fatal on
  upgrades).
- **Why it happens.** `addr.call{value: x}("")` executes the *recipient's* code.
  If that recipient is a contract, it can call back into you before your state
  settled. The vulnerable `refund` sends first and zeroes the balance last, so
  the re-entrant call still sees a non-zero balance.
- **Prove, don't assert.** The exploit is a passing test that leaves the escrow
  at zero balance and the attacker richer than its deposit. Seeing green sell it.
- **Checks-Effects-Interactions.** Order every state-changing function:
  validate → update your state → *then* touch the outside world. This alone kills
  the bug.
- **Defense in depth.** `nonReentrant` is a cheap lock; use it *and* CEI. Prefer
  OpenZeppelin's audited version over a hand-rolled boolean.
- **Pull over push.** The online course's "one at a time" / withdrawal pattern:
  let each user withdraw their own funds rather than looping to pay everyone —
  avoids both re-entrancy and gas-griefing. Tie back to the Lesson 5 `Escrow`
  and note how you'd re-model refunds there.
- **Guard storage slot.** OpenZeppelin's `ReentrancyGuard` uses a namespaced
  storage location (`StorageSlot`) to avoid overwriting other variables.
- **Events.** Emit an event instead of pushing to an array; index off-chain
  (Lesson 10). Contracts cannot read logs.
- **Design for failure.** Pause switch (who holds it?), limits, pull over push,
  audited code, budget for tests and audits.
- **Other classes, briefly.** Missing access control (anyone calls admin fns),
  ignoring a `call`'s returned bool, oracle/price manipulation, and
  front-running. Name them so the vocabulary exists; depth is for later study.
- **Tooling.** `forge` invariant tests and `slither` static analysis; and the
  cultural norm of getting audited before shipping real value.

## The code

In [`code/`](./code/), set up as a Foundry project (`src/` + `test/`) with
OpenZeppelin installed (`forge install OpenZeppelin/openzeppelin-contracts`):

- [`src/VulnerableEscrow.sol`](./code/src/VulnerableEscrow.sol) — the bug.
- [`src/Attacker.sol`](./code/src/Attacker.sol) — the exploit contract.
- [`src/SafeEscrow.sol`](./code/src/SafeEscrow.sol) — CEI + `nonReentrant`.
- [`test/Reentrancy.t.sol`](./code/test/Reentrancy.t.sol) — proves the attack
  drains the vulnerable one and fails against the safe one.

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge test -vvv
```

## The attack (also in slides)

```mermaid
sequenceDiagram
  participant A as Attacker
  participant E as VulnerableEscrow
  A->>E: refund()
  E->>A: send ETH (call triggers receive)
  A->>E: refund() again (balance not yet zeroed)
  E->>A: send ETH again
  Note over A,E: loop until escrow is empty
```

## Hands-on

Break `Escrow`: add `backers` and `refundAll()`, run `forge test --gas-report -vvv`
with 10,000 pledgers, and compute the 2.5% fee on 40 wei both ways. Predict
before each run. Then deploy `Escrow` on anvil and read its `private` data:
`cast storage $instanceAddr 0` for `beneficiary`, and
`cast index address $senderAddr 1` plus `cast storage` for a `pledges` entry.
Inspect the layout with `forge inspect Escrow storage-layout`.

Re-entrancy: run the exploit test and watch it pass (the drain). Then switch the target to
`SafeEscrow` and watch the attack revert. Optionally, have attendees *introduce*
the fix themselves into a copy of `VulnerableEscrow` and re-run.

## Take-home: honeypot challenge

(Slide currently hidden in the deck.)

Give attendees a contract that appears to offer free ETH but traps anyone who
tries to take it (adapted from the online course's honeypot). They must find the
trap by reading the external calls, and write a test that proves it, *without*
losing (test) funds. Also answer: which of your server-side assumptions failed
first, and why? Bring both to Lesson 8 (Token standards).

## Common pitfalls

- Believing `transfer`/`send` (2300 gas) makes you safe — it doesn't, in general.
- Fixing with CEI but leaving another interaction-before-effect elsewhere.
- Treating the guard as a substitute for correct ordering rather than a backup.
- Assuming `private` hides data, or that `address(this).balance` equals the sum
  of pledges.
- Looping over a user-growable array to pay everyone.

## Success check

A re-entrancy exploit that **succeeds** against the naive contract and **fails**
against the fixed one, both demonstrated by passing tests.
