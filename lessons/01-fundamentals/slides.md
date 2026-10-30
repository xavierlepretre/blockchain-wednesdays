---
theme: default
title: "Lesson 1 — Blockchain fundamentals: the building blocks"
info: |
  In-person Ethereum & Solidity course.
  Lesson 1: the cryptographic and networking primitives a blockchain is built from
  — hashes, keys, signatures, Merkle trees, and the P2P protocol.
class: text-center
transition: slide-left
mdc: true
---

# Blockchain fundamentals

### The building blocks, before the buzzwords

Lesson 1 · Ethereum & Solidity for developers

---

# Why this lesson exists

<v-click>

Before we touch Ethereum, we assemble the primitives a blockchain is made of.

</v-click>
<v-click>

- **Hash functions** — tamper-evident fingerprints

</v-click>
<v-click>

- **Public-key cryptography** — identity without a central registrar

</v-click>
<v-click>

- **Digital signatures** — approve documents, authenticate without revealing the secret key

</v-click>
<v-click>

- **Merkle trees** — prove one item belongs to a huge set, cheaply

</v-click>
<v-click>

- **RLP** - deterministic encoding for Ethereum

</v-click>
<v-click>

- **P2P networking** — no server, no single point of failure

</v-click>
<v-click>

A blockchain is not one invention. It is these old, well-understood pieces combined in a new way.

</v-click>

<!--
- The invention of blockchain did not happen out of thin air.
- It is the result of a multitude of inventions that were combined together into a new form.
- Knowing them will help you intuit instead of second-guess.
- [click] These inventions happened over the years, decades even, and here is the important subset.
- You know functions.
- You have seen them for a long time.
- [click] Hash functions are a particular set of functions.
- They allow you prove, for instance, that 2 copies are identical.
- All without disclosing the potentially-large or confidential content.
- [click] Then, we have cryptography.
- You already have some concepts about it, for instance when you use HTTPS.
- Here we will be looking into some detail as to how it is used for signatures.
- And in effect act as a proto identity.
- [click] With this cryptography, we can then use it to sign documents.
- This means that we put our stamp of approval on them.
- And in particular, if this document is a transaction, i.e. a call to action, then this action is understood to be approved, endorsed.
- [click] We will also look at a specific use of hash functions.
- Where we create a tree all linked by hash.
- Which will be useful to prove belonging.
- [click] Then we will look at something a little bit close to the metal.
- That is: how do we encode something in a deterministic way so that different machines can reproduce the same things now and forever.
- [click] We will have a quick look at peer-to-peer networking which relies on no central authority.
- [click] So there you have it a blockchain is a combination of previous inventions.
-->

---
clicks: 7
---

# The one-sentence definition

A blockchain is an **append-only, replicated log**, shaped as a giant hash-graph, that strangers agree on **without a central authority**.

<v-clicks>

Each of today's primitives answers one question that definition raises:

</v-clicks>
<v-clicks>

| Question | Primitive |
| -------- | --------- |
| How do we detect tampering? | <span v-if="$clicks >= 3">**Hashes**</span> |
| How do we know who did what? | <span v-if="$clicks >= 4">**Keys + signatures**</span> |
| How do encode identical content? | <span v-if="$clicks >= 5">**RLP**</span> |
| How do we prove membership cheaply? | <span v-if="$clicks >= 6">**Merkle trees**</span> |
| How does the log spread with no server? | <span v-if="$clicks >= 7">**P2P protocol**</span> |

</v-clicks>

<!--
- Append-only log means that we only add to it. Never modify or delete.
- A hash graph means that all data is pointed at by its hash. No auto-incrementing `account_id`.
- The network reaches its state by consensus.
- There is no central authority that you trust and that tells you what the state is.
- [click] We can review what we will learn.
- Shout the answer.
-->

---
src: ./slides-hash.md
---

---
src: ./slides-keys.md
---

---
src: ./slides-tx.md
---

---
src: ./slides-merkle.md
---

---
src: ./slides-rlp.md
---

---
src: ./slides-p2p.md
---

---
src: ./slides-cons.md
---

---
src: ./slides-utxo.md
---

---
layout: section
---

# 9. Transaction fees

Free as speech, not as beer

---

## Running computers, writing to disk, using the network

Constraints:

- Hundreds of computers running identical operations.
- To increase participation, *regular* computers should be able to run.

Outcome:

- Enforce limit on capacity, loosely called **blockspace**.
  - Bitcoin: block size
  - Ethereum: [gas limit](https://ycharts.com/indicators/ethereum_average_gas_limit)
- What is constrained can be priced. Auctioned even: ⚖️
  - How much does a user want their tx to be in the next block, really?
  - How much does a validator want to collect the fee on a given tx?
- Bitcoin let's a tx add a crumb that the miner can collect.

<!--
- What counts as regular is subjective.
-->

---

## Gas

Ethereum separates:

- Computation effort: `gas` / `totalGas`
- Price per unit of effort: `gasPrice` / gas per wei/ETH

Computation [effort](https://ethereum.org/developers/docs/evm/opcodes/):

- `ADD`: `3`, `MUL`: `5`, `PUSH`: `2` or `3`
- `MSTORE`: `(new_mem_size_words ^ 2 // 512) + (3 * new_mem_size_words) - Cmem(old_state)`
- `KECCAK256`: `30 + 6 * data_size_words + mem_expansion_cost`
- `SSTORE`: more than `2_300`, up to `20_000`. But also has gas refund. 🙃

---

## Gas reflections

- You pay for what you use.
- Caller decides max gas ready to consume.
- Stops runaway loops when caller's max gas is expended.
- A single price for a combo of disk, cpu, memory → it is as much an art as a science.

---

## Gas price reflections

- Caller decides max gas price to pay.
- Protocol defines floor price. If congestion, price ↗️, if free space, price ↘️.
  - Floor price is burned: macro incentive to slow usage when congestion.
- Gas priority fee is collected by validator: incentive to get ahead of others.

Attack vector:

- On some tx, you may lose if another tx executes before yours. Think automated exchange.
  - Your tx on mempool, attacker sends interstitial tx with higher priority fee.

---
layout: center
---

## Take-home

Pick any file on your machine.

1. Hash it with `sha256sum` (or `shasum -a 256`).
2. Change one character and hash it again. Watch the avalanche.
3. Ask yourself: *if a block header commits to a Merkle root, why can't anyone quietly edit an old transaction?*
4. Search for the zoo of consensuses.

Bring your answer to **Lesson 2 — Why Ethereum**.
