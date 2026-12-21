# Lesson 5 — Solidity deep dive

**Duration:** ~60 min · **Mode:** live-along, local Foundry
**Practice:** build the running example — a crowdfunding `Escrow`.

## Objective
Move beyond toy contracts. Introduce the Solidity you actually need — state and
`immutable`, constructors, the ether-handling model (`payable`, `msg.sender`,
`msg.value`, `call`), custom errors, modifiers, mappings, events, deadlines, and
refunds — each as the answer to a concrete design question. The slides *grow* the
**running example** (a crowdfunding `Escrow`) by asking "what could go wrong?" at
every step, then thread it through the rest of the course.
## Learning outcomes
Attendees can:
- Scaffold an `escrow` project and write the basic elements of a contract: state, `constructor`, `public` fields, `immutable` vs mutable, `_`-prefixed parameters.
- Explain that a contract instance has its own address and ETH balance, and that only the code decides what happens to it.
- Send ETH with `.call{value: ...}("")`, check the returned `bool`, and reason about atomicity.
- Define and use custom errors (with data), `require(cond, CustomError(...))`, and `revert`.
- Restrict access with `msg.sender` and a `modifier` (the owner pattern), and explain why not `tx.origin`.
- Explain the `receive` / `fallback` default functions and why a payable `pledge()` is preferred.
- Track per-address state with a `mapping`, use `+=` for repeated pledges, and keep a running `totalPledged` instead of looping.
- Emit events, and explain why `indexed` matters for apps (Bloom-filter topics).
- Add a deadline, and reason about `<=` vs `<` so `pledge`, `sendToBeneficiary` and `refund` never conflict.
- Write a `refund()` using Checks / Effects / Interactions, and say why the order prevents reentrancy.
## Concept-before-tool
No new tool today — the "tool" is the Solidity language itself, plus the
adversarial question "what if someone calls this wrongly?". Introduce each
construct by the problem it solves rather than by syntax:
- *"What is fixed at deploy time?"* → **constructor**, **`immutable`**
- *"How does the contract get ETH out?"* → **`call`** and its return value
- *"How do I report a failure with detail?"* → **custom error**
- *"How do I restrict who can call this?"* → **`msg.sender` + modifier**
- *"How do I track a balance per user?"* → **mapping**
- *"How does my app know something happened?"* → **event**
- *"What if the beneficiary never collects?"* → **deadline + refund**
## Timing
The deck is a long, question-driven design session. Pace it by the segments
below and park the optional discussions if time runs short.
| Slides | Segment | Notes |
| ------ | ------- | ----- |
| Today's problem | The problem | An owner creates a crowdfunding goal; backers pledge ETH; the owner withdraws **only** once the goal is reached. More constraints? What is on-chain vs off-chain? Future: any token. |
| New empty project | Scaffolding | `forge` → empty project; work in `escrow/src/Escrow.sol`. |
| Basic elements of contract | Contract, goal, constructor | `contract`, goal as `uint256`, `public` getter, set in the `constructor`. `pragma ^` is fine early, pin before audit. `_goal` naming. Guard `goal == 0`? |
| Design choice: goal does not change | `immutable` | Options for expressing it, our pick, pros and cons. |
| Instance account and balance | Who controls what | One address, one ETH balance. The code is the only arbiter. The deployer controls nothing by default. |
| Retrieving the ETH pledged | A first, naive `withdraw` | `address(this).balance`, `.call{value}("")`, ignoring the return value is a silent failure. Anyone can call it. Adversarial thinking. |
| Define an idiomatic error | Custom errors | `SendFailed(address)`, ABI-encoded, decoded by ethers. Inside or outside the contract. |
| Design choice: once the goal is reached | `GoalNotReached` | Withdraw `goal` or the whole `amount`? `require` as `if not → revert`. |
| Design choice: only beneficiary can withdraw | `beneficiary = msg.sender` | Passing it in the constructor vs `msg.sender`. `immutable` or not. The owner pattern. Why not `tx.origin`. |
| Enforce: beneficiary-only withdrawal | `modifier` | `onlyBeneficiary`, `_`, error with data. `revert` vs `assert`. |
| Paradigm change: good samaritan | Alarm-clock pattern | Anyone may trigger; funds always go to the beneficiary. Trade-offs and the gas-hijack risk. Then we do the idiomatic way. |
| Feature: possible to deposit funds | `receive` / `fallback` | Sending ETH to the address directly. Failure modes: goal not reached, nobody withdraws, deposit after withdrawal. State machine idea. |
| Genius idea, or bad idea? | Last donor executes the send | Mixing roles; avoid doing too much; `selfdestruct` can still force ETH in. Becomes `sendToBeneficiary`. |
| Track balance per user | `mapping` | `pledges` mapping, public getter, storage location by hash. |
| Receive ETH | `payable` | `msg.value`, `msg.sender`, `+=` for repeated pledges, overflow checks. |
| Inform app | Events | `Pledged`, `indexed`, logs live in the receipt, Bloom filters, off-chain indexing. |
| Design choice: emit a `0` pledge? | Log pollution | Reject zero pledges with `ZeroPledge`. |
| Feature: total pledged? | `totalPledged` | Balance can be inflated (self-destruct, pre-deploy). `mapping` has no keys; looping is `O(n)` and breaks the gas limit. Keep a running number, `O(1)`. Mention `enum` state machine. |
| Design decision: go above goal? | `GoalReached` | Pros and cons of letting the last donor overshoot; where does the change go? |
| Failure mode: beneficiary never collects | Deadline | `block.timestamp` vs block number, `<=` vs `<`, `require`s first to save gas. Two deadlines? |
| Feature: refund mechanism | `refund()` | Exercise. Reject `0`, check the deadline, zero the pledge **before** sending (Checks / Effects / Interactions), reentrancy, notify with `Refunded`. |
| The state model | Recap | Diagram below. Take-home. |
## Talking points
- **Think adversarially.** We are moving ETH. For every function ask: who can call it, in what order, with what value, and what is left behind?
- **Constructor and `immutable`.** The goal and deadline are set once at deploy and never change; they are cheap to read. The beneficiary is `msg.sender` at deploy (owner pattern, as in OpenZeppelin `Ownable`) because it avoids typos that would only surface at withdrawal.
- **Deployer is not the owner.** The instance has its own balance; only code decides. A deployer who wants rights must code them in.
- **`call` and its result.** `beneficiary.call{value: amount}("")` forwards all remaining gas and returns `(bool ok, bytes)`. A failed call does not revert by itself: check `ok`.
- **`msg.sender` vs `tx.origin`.** `msg.sender` is the immediate caller; in nested calls it differs from the signer. Authorise on `msg.sender`.
- **Custom errors** (`revert GoalNotReached(amount, goal)`) carry structured, ABI-encoded data, are cheaper than long strings, and document failure modes. `require(cond, CustomError(...))` is `if (!cond) revert`; regular `revert` refunds the remaining gas, unlike `assert`, which is for invariants.
- **Modifiers** capture a prerequisite that recurs; `_` marks where the function body runs, so order is respected.
- **Mappings are the workhorse.** `mapping(address => uint256)` has no length and no key list, so no iteration. Its slot is derived by hashing, so collisions are unlikely. Keep aggregates (`totalPledged`) as running numbers.
- **`payable` is opt-in.** `msg.value` is the wei sent. Calling `pledge()` twice must add (`+=`), not overwrite, or you lose other people's money.
- **Events are the app seam.** Contracts can't push to a UI; apps read **logs** from receipts. `indexed` parameters become filterable topics (Bloom filter). Emit the single value, not the total, as the usual pattern. This is the hook for Lesson 10.
- **State machine.** The escrow lives in phases: receiving → reached or failed → withdrawn or wind-down. Each phase has failure modes that need an exit (deadline, refund).
- **Checks / Effects / Interactions.** In `refund()`, check the amount and the deadline, zero the storage, *then* send. This ordering stops reentrancy; Lesson 7 attacks and hardens the rest.
## The contract
See [`code/starter/Escrow.sol`](./code/starter/Escrow.sol) (fill-in) and
[`code/solution/Escrow.sol`](./code/solution/Escrow.sol). The slides build the
solution version (`beneficiary`, `goal`, `deadline`, `pledges`, `totalPledged`,
`pledge()`, `sendToBeneficiary()`, `refund()`). A worked project is in
[`work/escrow`](./work/escrow).
## State model (also in slides)
```mermaid
flowchart LR
  B1[Backer A] -->|pledge| P[pledges<br/>mapping]
  B2[Backer B] -->|pledge| P
  P --> TP[totalPledged]
  TP -->|>= goal?| W{sendToBenef}
  W -->|goal met| O[benef gets<br/>balance]
  TP -->|> deadline?| R{refund}
  R -->|pledge<br/>refunded| B[each backer]
```
## Hands-on
Build the `Escrow` from an empty `forge` project, following the slides. Deploy
to `anvil`, then `pledge` from two different anvil accounts and watch
`totalPledged` and the `Pledged` events. Finally write `refund()` as an exercise
and confirm it works only after the deadline.
## Take-home
1. Add a *withdrawn* event, so that the history of events alone can inform on the current state.
2. After a withdrawal, the `pledges` values are still up and misleading. What can be done? Reflect on keeping the contract's state understandable from a snapshot.
3. Add an `onlyOwner`-guarded `setGoalReachedMessage(string)` plus a public message string. Small, but it drills modifiers and storage. Keep it in your project — we test it next lesson.
## Common pitfalls
- Forgetting `payable`, so `pledge()` can't receive ETH.
- Overwriting (`=`) instead of adding (`+=`) a backer's pledge.
- Ignoring the bool returned by `call` (silent failed transfers).
- Sending ETH before updating storage in `refund()` (reentrancy).
- Looping over backers to compute a total — use a running number.
- Using `<` where `<=` is meant at the deadline, so two functions are both open (or both closed) in the same block.
- Treating `address(this).balance` as the total pledged; it can be inflated.
## Success check
An `Escrow` on anvil that tracks per-address pledges, emits events on every
pledge, lets the beneficiary collect once the goal is reached, and lets backers
refund after the deadline.
