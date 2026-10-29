---
layout: section
---

# 4. Merkle trees

Prove membership and precedence without downloading everything

---

# The problem

High-level view

<v-clicks depth="2">

- 1 block contains 0, 1, 10, 100, 1,000s of tx.
- Prove **tx1 is in block1** without shipping the whole block?
- Idea 1: disastrous
  - $proof = hash(tx_1 \parallel tx_2 \parallel \ldots \parallel tx_{1\,000})$
  - Verify: order 👍, disclose all 👎, large memory 👎, high compute 👎: $\mathcal{O}(n)$
- Idea 2: naïve
  - $h_1 = hash(tx_1)$, $h_2 = hash(tx_2)$, ... $h_{1\,000} = hash(tx_{1\,000})$
  - $proof = hash(h_1 \parallel h_2 \parallel \ldots \parallel h_{1\,000})$
  - Verify: order 👍, no disclosure 👍, medium memory 🤔, medium compute 🤔: $\mathcal{O}(n)$
- **Merkle trees** solve this:
  - Tree with hashes.
  - Verify: order 👍, no disclosure 👍, low memory 👍, low compute 👍: $\mathcal{O}(log(n))$

</v-clicks>

---

# Build a Merkle tree

```mermaid
flowchart LR
  R["$$Merkle Root: h_{ABCD}$$"] --> h_AB["$$h_{AB}$$"]
  R --> h_CD["$$h_{CD}$$"]
  h_AB --> HA["$$h_A$$"]
  h_AB --> HB["$$h_B$$"]
  h_CD --> HC["$$h_C$$"]
  h_CD --> HD["$$h_D$$"]
  style TA fill:#dfe3af
  HA --> TA["$$data_A$$"]
  style TB fill:#dfe3af
  HB --> TB["$$data_B$$"]
  style TC fill:#dfe3af
  HC --> TC["$$data_C$$"]
  style TD fill:#dfe3af
  HD --> TD["$$data_D$$"]
```

<v-clicks>

- Hash $data$, hash pairs (or fixed number), upwards. Parallelisable 👍.
- Top hash: **Merkle root**. Root ➤ block header.
- Ethereum _block header_: has multiple Merkle roots. _Block_: has all.

</v-clicks>

<!--
- The arrow points to the content.
- That's content addressing.
- Works for any content.
- Header goes into the block header.
- The block designates all there is to know.
- Merkle roots: tx, receipts, state.
-->

---

# The Merkle proof magic

Prove **$tx_C$** in the tree? Take *sibling* hashes along path to root, $\mathcal{O}(log(n))$:

```mermaid
flowchart LR
  style h_AB fill:#b5e3af 
  R["$$h_{ABCD}$$"] --> h_AB["$$h_{AB}$$"]
  R --> h_CD["$$h_{CD}$$"]
  h_CD --> HC[$$h_C$$]
  style HD fill:#b5e3af 
  h_CD --> HD[$$h_D$$]
  style TC fill:#dfe3af
  HC --> TC[$$tx_C$$]
```

<v-clicks depth="2">

- Well-known: $root$.
- Proof components: $h_D$ (sibling of $h_C$), $h_{AB}$ (sibling of $h_{CD}$).
- Verifier recomputes: $hash\bigg(h_{AB} \parallel hash\Big(hash(tx_C) \parallel h_D\Big)\bigg) \overset{?}{=} root$. ⚠️ order.
  - Match? → **$tx_C$ included** is verified.
  - 3 hash calculations. (if $1\,000\,000$ txs → ~20 hashes)
  - Never disclosed $tx_A$, $tx_B$, or $tx_D$.

</v-clicks>

<!--
- Now, let's say we care about txs in Ethereum.
- [click] This proof only makes sense if we have a root that we trust.
- [click] Verifier: assembles components.
- What calculation shall we do to verify?
- [click] Order important otherwise hashes change.
- [click]
- [click]
- [click]
- [click]
-->

---

# Why blockchains care

<v-clicks>

- **Light clients** — phone verifies payment landed, no downloading the whole chain. Trusts $root$ only, network sends receipt proof, does small compute.
- **Block headers stay tiny** — the header stores just the Merkle root, committing to every transaction in the block.
- **Ethereum** uses a Merkle-Patricia trie for accounts, storage, and receipts — the same idea, extended to key-value state.
- **Smart contracts** can compute a result with only the Merkle proofs of the storage they use.

</v-clicks>
<v-clicks at="5">

Tamper with any transaction and its leaf hash changes, so the root changes, so the block header no longer matches. Tamper-evidence again, at scale.

Ethereum mixes Patricia trie (sic) with a Merkle tree. See [here](https://ethereum.org/developers/docs/data-structures-and-encoding/patricia-merkle-trie/#state-trie).

A blockchain is a giant graph with everything linked by hash.

</v-clicks>
