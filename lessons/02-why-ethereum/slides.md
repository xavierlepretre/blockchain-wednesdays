---
theme: default
title: "Lesson 2 — What is Ethereum, and the mental model"
info: |
  In-person Ethereum & Solidity course.
  Lesson 2: the conceptual foundation + your first wallet.
class: text-center
transition: slide-left
mdc: true
---

# What is Ethereum?

### And the mental model you already half-know

Lesson 2 · Ethereum & Solidity for developers

---

## You already know most of these terms

A blockchain is a **replicated state machine**, a giant graph linked by hashes.

- **State** — balances and contract storage
- **Transition** — a signed transaction
- **Replication** — every node re-executes and must agree

The new part is *why strangers agree without a central authority*.

---

## Accounts

Two kinds:

- **EOA** (externally owned account) — controlled by a private key. That's you.
- **Contract account** — controlled by its code. That's a program living on-chain.

Both have an address and a balance.

Deploying a smart contract does **not** give you implicit rights to its balance.

---

## A transaction is a state-transition request

```mermaid
---
config:
  layout: elk
---
flowchart LR
  U[User / EOA] <-- signs tx --> TX[Transaction]
  U --> STX[Signed Transaction]
  STX -- sends into --> M[(Mempool)]
  M -- broadcast to --> V[Validators]

  V2[Selected Validator] <-- executes on EVM --> VM[EVM]
  V2[Selected Validator] -- saves outcome in --> S[(World State)]
  S -- included in --> B[Block]
  B -- broadcast to --> C[(Chain, replicated)]
```

Signed by your key → executed by everyone → agreed result becomes the new state.

Mempool is the waiting room for signed transactions not yet in a block. It is public, everyone sees your tx before it goes in a block. Unless, you use a dark pool.

---

## The EVM, a state transition machine

- **Deterministic** — same input, same result on every node.
- So: no randomness, no wall-clock, no network calls inside a contract.
- Every operation is metered, i.e. it has a **price** (gas), paid in fractions of ETH.

Gas prevents infinite loops *and* prices a shared, scarce resource.

Implementation details:

- Loads up code.
- Uses a stack. Each slot is 32-bytes long.
- Accesses memory by byte offset. Each slot is 1-byte long.
- Accesses logical storage by address. Each slot is 32-bytes long.

---

### A shared computer

- **One machine, many operators** — every node runs the *same* EVM over the *same* transactions and lands on the *same* state. Thousands of computers, one logical machine. EVMs have versions.
- **Shared state is the hard disk** — contract storage is a global, persistent memory that any transaction can read or write to. Your program's data outlives your session and is visible to everyone.
- **Anyone can submit a job** — a signed transaction is a program invocation. No login, no server to provision; you just pay gas.
- **No owner, no off switch** — no single operator can pause it, censor you, or change your data. Agreement replaces administration.

The catch: because *everyone* re-runs *your* code, compute is scarce and metered. That's why gas exists. And why everyone can find a bug.

---

## Why gas matters (a preview)

- Reading state: cheap.
- Writing state: expensive.
- We will obsess over storage writes later. (→ Lesson 6)

<div class="mt-8 opacity-70">

Rule of thumb: *do computation off-chain, store the minimum on-chain.*

</div>

---

## Immutability & finality

- Deployed code doesn't change.
- Past transactions don't change.

This is the **superpower** and the **danger**.
An unfixable bug is still unfixable. (→ Lesson 7: Security)

---

## Where Ethereum fits

| | Bitcoin | Ethereum | Normal backend |
| - | ------- | -------- | -------------- |
| Programmable state | limited | **yes** | yes |
| Trust-minimized | yes | yes | no |
| Cost | — | high | low |
| Public by default | yes | yes | no |

Use it when you need trust-minimization, not when a database will do.

---
layout: center
---

## Hands-on: your first wallet

1. Install **MetaMask** (fresh wallet!)
2. Write the seed phrase **on paper**
3. Add the **Sepolia** test network
4. Get test ETH from a faucet
5. Find yourself on **sepolia.etherscan.io**

---
layout: center
---

## Take-home

Send test ETH to a neighbor.
Find the transaction on the explorer.

**What did you actually pay for?**

Bring your answer to Lesson 3.
