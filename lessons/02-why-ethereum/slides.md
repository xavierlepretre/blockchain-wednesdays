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

# You already know most of these terms

A blockchain is a **replicated state machine**, a giant graph linked by hashes.

<v-clicks>

- **State** — balances and contract storage
- **Transition** — a signed transaction
- **Replication** — every node re-executes and must agree
- **Consensus** - strangers agree without a central authority

</v-clicks>

---

# Accounts

<v-clicks>

Two kinds:

- **EOA** (externally owned account) — controlled by a private key. That's you.
- **Contract account** — controlled by its code. That's a program living on-chain.

Both have an address and a balance.

Deploying a smart contract does **not** give you implicit rights to its balance.

</v-clicks>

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
layout: section
---

# Back to some details

Ethereum transactions

---

## What an Ethereum transaction carries

The fields the sender signs over — tamper with any one and the signature breaks:

| Field | What it says |
| ----- | ------------ |
| `to` | recipient address, or empty to **deploy** a contract |
| `value` | amount of ETH (in wei) to transfer if any |
| `data` | calldata — what is processed by the EVM, i.e. which function to call and its arguments |
| gas fields | `gasLimit` and the price the sender is ready to pay per unit |
| `nonce` | the sender's sequence number — stops replay and double-ordering |
| `v, r, s` | the ECDSA signature itself |

<div class="mt-4 opacity-70">

Foreshadow section 6: these fields are **RLP-encoded**, then `keccak256`-hashed, and *that* hash is signed. The tx hash on Etherscan is `keccak256(RLP(tx))`.

</div>

---

## The nonce: ordering and replay protection

Every EOA has a counter — its **nonce** — that increments by one with each transaction it sends.

- Transactions from one account execute **strictly in nonce order**: 0, then 1, then 2.
- The same signed transaction cannot be replayed — once nonce 5 is mined, another "nonce 5" is rejected.
- A gap (you broadcast nonce 7 before 6) leaves the later one pending, or **stuck**, until the gap is filled.
- Clients typically collect the nonce from the state, so batch transactions need an explicit counter.

This is how an open network keeps a single, well-defined order of events *per account* without a central clock.

<!--
- Beginners think there can be only one transaction per block.
-->

---

## Gas: paying for the work

A transaction's execution consumes resources on all nodes. How do you pay for it?

A tx consumes **gas** — a measure of the computational work it triggers.

- **Gas amount** is fixed by the work done: the opcodes executed are invariant, so the gas burned is not subjective.
- **Max gas price** is what the sender offers to pay per unit — pure finance, set by the market.
  - Details: gas to be burned, or gas to incentivise validator.
- **Cost = gas × price**, capped by the sender's `gasLimit`.

If execution runs past the `gasLimit`, the transaction **runs out of gas and conks out** — it reverts, but the gas already spent is *not* refunded (why?). The limit protects the sender from runaway loops.

<!--
- Gas spent not refunded: DoS protection.
-->

---

## Transaction vs message

Not everything that moves value or data on Ethereum is a transaction.

- **Transaction** — originates from an **externally owned account** (an EOA, a human-held key pair). It is the *only* thing that starts execution, and the only thing that gets signed and gossiped.
- **Message (internal transaction)** — one contract calling another *during* execution. It is triggered by the outer transaction, never signed on its own, and never sits in the mempool. This is an intra-EVM concern.

```mermaid
flowchart LR
  EOA[EOA<br/>signs] -->|transaction| C1[Contract A]
  C1 -->|message / internal| C2[Contract B]
  C2 -->|message / internal| C3[Contract C]
```

One signature at the top authorises the whole cascade. That is why `tx.origin` (the EOA that signed) can differ from `msg.sender` (whoever called *this* step).

---

## Atomicity: all or nothing

Because a transaction is atomic, a failure *anywhere* unwinds *everything*.

```mermaid
flowchart LR
  S[Start] --> A[Transfer value]
  A --> B[Call contract A]
  B --> C[Contract A calls B]
  C -->|revert| R[Revert ALL state]
  C -->|success| OK[Commit ALL state]
```

- A `revert` rolls the state back to exactly how it was **before** the transaction — as if it never ran (except gas).
- This holds across the whole message cascade: if an inner contract call reverts, the outer transaction's changes are undone too.
- Only one outcome is ever recorded: fully applied, or not at all.

This is what lets you reason about a transaction as a single, indivisible step — the property consensus (section 7) then locks into the agreed chain.

> It is still possible for a smart contract to prevent an internal call from reverting the whole transaction. Do it, rarely, when you know what you are doing.

---

## Life of a transaction

```mermaid
flowchart LR
  SIGN[EOA signs<br/>keccak256of RLP tx] -->|gossip| POOL[(Mempool)]
  POOL --> PICK[Proposer picks it]
  PICK --> EXEC[EVM executes<br/>atomically]
  EXEC --> BLK[Included in block<br/>under Merkle root]
  BLK --> FIN[Confirmations<br/>then finality]
```

1. **Sign** — the sender signs the RLP-encoded fields with their private key.
2. **Broadcast** — the signed tx floods the P2P network into the mempool (section 5).
3. **Execute & include** — a proposer runs it in the EVM and packs it into a block, committed under the block's Merkle root (section 4).
4. **Confirm** — each block on top makes it harder to reverse, until consensus treats it as final (section 7).

Every primitive we built shows up in this one journey. A transaction is where they all meet.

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
