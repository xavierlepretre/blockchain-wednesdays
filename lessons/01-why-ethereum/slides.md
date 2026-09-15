---
theme: default
title: "Lesson 1 — Why Ethereum, and the mental model"
info: |
  In-person Ethereum & Solidity course.
  Lesson 1: the conceptual foundation + your first wallet.
class: text-center
transition: slide-left
mdc: true
---

# Why Ethereum?

### And the mental model you already half-know

Lesson 1 · Ethereum & Solidity for developers

---

## You already know most of this

A blockchain is a **replicated state machine**.

- **State** — balances and contract storage
- **Transition** — a signed transaction
- **Replication** — every node re-executes and must agree

The new part is *why strangers agree without a central authority.*

---

## Accounts

Two kinds:

- **EOA** (externally owned account) — controlled by a private key. That's you.
- **Contract account** — controlled by its code. That's a program living on-chain.

Both have an address and a balance.

---

## A transaction is a state-transition request

```mermaid
flowchart LR
  U[User / EOA] -- signs tx --> TX[Transaction]
  TX --> M[Mempool]
  M --> V[Validator]
  V -- executes on EVM --> S[(World State)]
  S --> B[Block] --> C[(Chain, replicated)]
```

Signed by your key → executed by everyone → agreed result becomes the new state.

---

## The EVM is a shared computer

- **Deterministic** — same input, same result on every node.
- So: no randomness, no wall-clock, no network calls inside a contract.
- Every operation has a **price** (gas), paid in ETH.

Gas prevents infinite loops *and* prices a shared, scarce resource.

---

## Why gas matters (a preview)

- Reading state: cheap.
- Writing state: expensive.
- We will obsess over storage writes later. (→ Lesson 5)

<div class="mt-8 opacity-70">

Rule of thumb: *do computation off-chain, store the minimum on-chain.*

</div>

---

## Immutability & finality

- Deployed code doesn't change.
- Past transactions don't change.

This is the **superpower** and the **danger**.
An unfixable bug is still unfixable. (→ Lesson 6: Security)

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

Bring your answer to Lesson 2.
