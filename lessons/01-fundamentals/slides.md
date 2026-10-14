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

## Why this lesson exists

Before we touch Ethereum, we assemble the primitives a blockchain is made of.

- **Hash functions** — tamper-evident fingerprints
- **Public-key cryptography** — identity without a central registrar
- **Digital signatures** — authenticate without revealing the secret
- **Merkle trees** — prove one item belongs to a huge set, cheaply
- **RLP** - deterministic encoding for Ethereum
- **P2P networking** — no server, no single point of failure

A blockchain is not one invention. It is these old, well-understood pieces combined in a new way.

---

## The one-sentence definition

A blockchain is an **append-only, replicated log** that strangers agree on **without a central authority**.

Each of today's primitives answers one question that definition raises:

| Question | Primitive |
| -------- | --------- |
| How do we detect tampering? | **Hashes** |
| How do we know who did what? | **Keys + signatures** |
| How do identify identical content? | **RLP encoding** |
| How do we prove membership cheaply? | **Merkle trees** |
| How does the log spread with no server? | **P2P protocol** |

---
layout: section
---

# 1. Hash functions

The tamper-evident fingerprint

---

## What a cryptographic hash does

A hash function maps any input (the *message*) to a fixed-size output (the *digest*).

- **Fast** to compute in one direction.
- **One-way** — practically impossible to recover the message from the digest.
- **Avalanche** — the tiniest change to the input scrambles the output completely. [sha256](https://emn178.github.io/online-tools/sha256.html)
- **Collision-resistant** — practically impossible to find two messages with the same digest.

Think of it as a fingerprint: short, unique, and impossible to work backwards from.

Funny artisanal hashing [video](https://www.youtube.com/watch?v=y3dqhixzGVo).

It is still possible to create a reverse-lookup databases of hashes:

- So it's good practice to salt your messages.
- There are legitimate uses, like [function selector](https://ethereum.org/developers/tools/4byte) lookup.

---

## See the avalanche effect

````md magic-move
```bash
$ echo "The quick brown fox jumps over the lazy dog" | sha256sum
```
```bash
$ echo "The quick brown fox jumps over the lazy dog" | sha256sum
c03905fcdab297513a620ec81ed46ca44ddb62d41cbbd83eb4a5a3592be26a69 # (64 hex chars)
```
```bash
$ echo "The quick brown fox jumps over the lazy dog" | sha256sum
c03905fcdab297513a620ec81ed46ca44ddb62d41cbbd83eb4a5a3592be26a69 # (64 hex chars)

# introduce a single typo: "jump" instead of "jumps"
$ echo "The quick brown fox jump over the lazy dog" | sha256sum
```
```bash
$ echo "The quick brown fox jumps over the lazy dog" | sha256sum
c03905fcdab297513a620ec81ed46ca44ddb62d41cbbd83eb4a5a3592be26a69 # (64 hex chars)

# introduce a single typo: "jump" instead of "jumps"
$ echo "The quick brown fox jump over the lazy dog" | sha256sum
2d9b43c2c667037f0096d5c3c4713f85024a2552521d75bb2fff4016052bd23b # (completely different)
```
```bash
$ echo "The quick brown fox jumps over the lazy dog" | sha256sum

# introduce a single typo: "jump" instead of "jumps"
$ echo "The quick brown fox jump over the lazy dog" | sha256sum
2d9b43c2c667037f0096d5c3c4713f85024a2552521d75bb2fff4016052bd23b # (completely different)
c03905fcdab297513a620ec81ed46ca44ddb62d41cbbd83eb4a5a3592be26a69 # (64 hex chars)
```
````

<div v-click="3">

One character changed. The two digests have *nothing* in common.

That is what makes a hash **tamper-evident**: change one byte anywhere, and the fingerprint no longer matches. You cannot try approximations to get to a desired message.

</div>

---

## Which hash does what

- **Bitcoin** uses `SHA-256`.
- **Ethereum** uses `Keccak-256` (often loosely called SHA-3).
- **MD5** and **SHA-1** are broken — collisions have been found (Google's SHATTERED attack on SHA-1, 2017). Do not use them for security.

<div class="mt-8 opacity-70">

You will meet `keccak256(...)` constantly in Ethereum & Solidity — for mapping keys, function selectors, event topics, and commit-reveal schemes.

</div>

---

## Why hashes matter for a blockchain

3 uses you will see everywhere:

- **Linking blocks** — each block stores the hash of the previous block. Change an old block and every later hash breaks. That is the "chain."

<!-- Single morphing SVG: chain (click 0) -> fork (click 1) -> settled (click 2). -->
<!-- N-1 and N are always present; only the right-hand successor(s) morph. -->
<!-- Each state group cross-fades via an inline opacity transition tied to $clicks (per-slide counter). -->

<svg viewBox="-1 -1 602 214" width="602" height="218" xmlns="http://www.w3.org/2000/svg" font-family="ui-sans-serif, system-ui, sans-serif" style="width: 100%; max-width: 602px; height: auto; display: block; margin: 0 auto">
  <defs>
    <marker id="arrow-morph" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
      <path d="M0,0 L10,5 L0,10 z" fill="#64748b" />
    </marker>
  </defs>

  <!-- shared arrow: N-1 <- N (always visible) -->
  <path d="M210,102 L160,102" stroke="#64748b" stroke-width="2" fill="none" marker-end="url(#arrow-morph)" />

  <!-- Block N-1 (always) -->
  <g>
    <rect x="0" y="62" width="160" height="80" rx="10" fill="#eef2ff" stroke="#6366f1" stroke-width="2" />
    <text x="80" y="86" text-anchor="middle" style="font-size: 15px; font-weight: 700" fill="#312e81">Block N-1</text>
    <text x="80" y="108" text-anchor="middle" style="font-size: 13px" fill="#4338ca">prev: ...</text>
    <text x="80" y="128" text-anchor="middle" style="font-size: 13px" fill="#4338ca">hash: a1b2</text>
  </g>

  <!-- Block N (always) -->
  <g>
    <rect x="210" y="62" width="160" height="80" rx="10" fill="#eef2ff" stroke="#6366f1" stroke-width="2" />
    <text x="290" y="86" text-anchor="middle" style="font-size: 15px; font-weight: 700" fill="#312e81">Block N</text>
    <text x="290" y="108" text-anchor="middle" style="font-size: 13px" fill="#4338ca">prev: a1b2</text>
    <text x="290" y="128" text-anchor="middle" style="font-size: 13px" fill="#4338ca">hash: c3d4</text>
  </g>

  <!-- STATE: chain (single successor), shown on click 0 only -->
  <!--g :style="{ opacity: $clicks === 0 ? 1 : 0, transition: 'opacity 400ms ease', pointerEvents: 'none' }">
    <path d="M420,102 L370,102" stroke="#64748b" stroke-width="2" fill="none" marker-end="url(#arrow-morph)" />
    <rect x="420" y="62" width="160" height="80" rx="10" fill="#eef2ff" stroke="#6366f1" stroke-width="2" />
    <text x="500" y="86" text-anchor="middle" style="font-size: 15px; font-weight: 700" fill="#312e81">Block N+1</text>
    <text x="500" y="108" text-anchor="middle" style="font-size: 13px" fill="#4338ca">prev: c3d4</text>
    <text x="500" y="128" text-anchor="middle" style="font-size: 13px" fill="#4338ca">hash: e5f6</text>
  </g-->

  <!-- STATE: fork + settle, shown from click 1 onward.
       - branch B (amber) and the fork arrows appear only at the fork step, then fade.
       - branch A (green) is PERSISTENT: on settle it slides down-left into the winning
         slot and its colours fade green -> blue. Its arrow travels with it. -->
  <g v-if="$clicks !== 0">
    <!-- fork-only pieces: branch B (amber) + the two fork arrows. Fade out on settle. -->
    <g :style="{ opacity: $clicks === 1 ? 1 : 0, transition: 'opacity 400ms ease', pointerEvents: 'none' }">
      <!-- arrow N -> branch A (fork angle) -->
      <path d="M440,42 L390,92" stroke="#64748b" stroke-width="2" fill="none" marker-end="url(#arrow-morph)" />
      <!-- arrow N -> branch B (fork angle) -->
      <path d="M440,182 L390,112" stroke="#64748b" stroke-width="2" fill="none" marker-end="url(#arrow-morph)" />
      <!-- branch B (amber, loses) -->
      <rect x="440" y="134" width="160" height="80" rx="10" fill="#fff7ed" stroke="#f59e0b" stroke-width="2" />
      <text x="520" y="158" text-anchor="middle" style="font-size: 15px; font-weight: 700" fill="#9a3412">Block N+1</text>
      <text x="520" y="180" text-anchor="middle" style="font-size: 13px" fill="#b45309">prev: c3d4</text>
      <text x="520" y="200" text-anchor="middle" style="font-size: 13px" fill="#b45309">hash: f1a6</text>
    </g>
    <!-- settled arrow: horizontal N -> winner. Fades IN as the fork arrow to A fades out. -->
    <path d="M420,102 L370,102" stroke="#64748b" stroke-width="2" fill="none" marker-end="url(#arrow-morph)"
          :style="{ opacity: ($clicks !== 0 && $clicks !== 1) ? 1 : 0, transition: 'opacity 400ms ease' }" />
    <!-- PERSISTENT branch A: translates down-left (fork slot -> winner slot) and recolours.
         Fork slot rect is at (440,2); winner slot rect is at (420,62): delta = (-20, +60). -->
    <g :style="{ transform: ($clicks !== 0 && $clicks !== 1) ? 'translate(-20px, 60px)' : 'translate(0px, 0px)', transition: 'transform 500ms ease' }">
      <rect x="440" y="2" width="160" height="80" rx="10"
            :style="{ fill: ($clicks !== 0 && $clicks !== 1) ? '#eef2ff' : '#ecfdf5', stroke: ($clicks !== 0 && $clicks !== 1) ? '#6366f1' : '#10b981', transition: 'fill 500ms ease, stroke 500ms ease' }"
            stroke-width="2" />
      <text x="520" y="26" text-anchor="middle"
            :style="{ fill: ($clicks !== 0 && $clicks !== 1) ? '#312e81' : '#065f46', transition: 'fill 500ms ease', fontSize: '15px', fontWeight: 700 }">Block N+1</text>
      <text x="520" y="48" text-anchor="middle"
            :style="{ fill: ($clicks !== 0 && $clicks !== 1) ? '#4338ca' : '#047857', transition: 'fill 500ms ease', fontSize: '13px' }">prev: c3d4</text>
      <text x="520" y="68" text-anchor="middle"
            :style="{ fill: ($clicks !== 0 && $clicks !== 1) ? '#4338ca' : '#047857', transition: 'fill 500ms ease', fontSize: '13px' }">hash: e5f6</text>
    </g>
  </g>
</svg>

<div v-if="$clicks == 1" class="mt-2">

- Vocabulary: that is a **fork**. It can happen, honestly or maliciously.

</div>

<div v-click="3">

- **Content addressing** — refer to data by its hash instead of its location. IPFS, Git, and BitTorrent magnet links all do this.
- **Storage mapping** - pick a storage location that makes collisions unlikely.

</div>

---

## Why hashes matter for a blockchain: proof of work

My block is heavier than your block. Consensus.

- You *"cannot"* find a message that hashes to `0`, but close to `0`, you can.

<div v-click="1">

- The more tries, the closer to `0`. In the bottom 1%→ ~ 100 tries. And in the bottom 0.001%?

</div>
<div v-click="2">

> Imagine a game where he who finds the message with the smallest hash wins. Let's call this game *mining*.

</div>
<div v-click="3">

- Let's reset the game on every block.

</div>
<div v-click="4">

- He who wins, wins the block's rewards. How close to `0` is close enough to win?

</div>
<div v-click="5">

- How close to `0`?→ below the game protocol's [*target*](https://learnmeabitcoin.com/technical/mining/target/), or number of B? of tries > the [*difficulty*](https://www.blockchain.com/explorer/charts/difficulty).

</div>
<div v-click="6">

- How do you prove you won?→ Publish the magic number, aka the *nonce*, such that:
  - $hash(block+nonce)<difficulty$.

</div>
<div v-click="7">

- Verify someone won?→ Rehash new block + nonce $<threshold$ ?→ ✅.

</div>
<div v-click="8">

- More than 1 valid block?→ pick the one with the smallest hash. Why? How long do we take smaller ones?

</div>
<div v-click="9">

- Winner appears before 10 min on average?→ Lower the threshold, aka increase difficulty. And vice-versa.

</div>
<div v-click="10">

- Result: $2^{78} \approx 3.10^{23}$ hash attempts per block. <span v-click="11">The world has proven a lot of **work** was performed.</span>

</div>

---
layout: section
---

# 2. Public-key cryptography

Identity without a registrar

---

## Asymmetric keys, in plain terms

Every user holds a **pair** of keys:

- **Public key** — share it freely. It is your address people can send to.
- **Private key** — guard it with your life. It allows you to prove you are you, that you agreed to this or that.

The pair is generated together from a **one-way math problem** ([elliptic](https://curves.xargs.org) curves for [Ethereum](https://emn178.github.io/online-tools/ecdsa/key-generator/): [`secp256k1`](https://std.neuromancer.sk/secg/secp256k1)).

- Defined: the curve's $G$ base point.
- Private key: a large number $d$ in the $\mathbb{F}_p$ field.
- Public key: scalar multiplcation $d * G$.

Deriving the public key from the private key is easy; going backwards is infeasible.

> Public key ≈ your house address.
> 
> Private key ≈ the key to the front door.

---

## Two things the key pair lets you do

- **Encrypt** — anyone can encrypt with your public key; only your private key decrypts. *Confidentiality.*
- **Sign** — you [sign](https://rareskills.io/post/ecdsa-tutorial) with your private key; anyone verifies with your public key. *Authenticity.*

Blockchains lean almost entirely on the **second** one. You rarely encrypt on-chain (everything is public and stored forever), but you sign *every* transaction.

It is possible to sign and encrypt.

---

## From key to address: derivation

An Ethereum address is derived from the public key:

```text
private key  --((secp256k1))-->  public key  --((keccak256, last 20 bytes))-->  address
     ^ secret                        ^ shareable                                   ^ 0x1234...abcd
```

- No central authority hands out addresses.
- You can generate a brand-new account offline, for free, in milliseconds. (cf. [vanity addresses](https://vanity-eth.tk))
  - Certain attacks use weak key generators.
- Whoever holds the private key controls the account. There is no password reset.

---
layout: section
---

# 3. Digital signatures

Prove it was you, without revealing the secret

---

## The signature handshake

Alice wants everyone to trust that a message is really from her:

```mermaid
flowchart LR
  style M fill:#b5e3af
  M -..-> OK
  style H fill:#b5e3af 
  M[Encoded message] --> H[hash]
  style S fill:#f5434f
  H --> S{sign}
  style PRI fill:#f5434f
  PRI[Private key] --> S
  style SIG fill:#b5e3af
  S --> SIG[Signature]
  H --> V{verify}
  SIG --> V
  style PUB fill:#b5e3af
  PUB[Publickey] --> V
  style GEN fill:#f5434f
  PRI --> GEN{gen}
  GEN --> PUB
  V --> OK[valid / invalid]
```

- Sign the **hash** of the message with the **private** key.
- Anyone verifies the hash with the signature against the **public** key.
- Change one byte of the message and verification fails.

---

## What a signature guarantees

- **Authentication** — it came from the holder of the private key.
- **Integrity** — the message was not altered in transit.
- **Non-repudiation** — the signer cannot later deny signing it.

And crucially: verifying the signature **reveals nothing** about the private key. You prove you hold the secret without disclosing it.

<div class="mt-6 opacity-70">

This is why a blockchain needs no logins. A valid signature *is* the authorization.

</div>

And if the hash is public, while the message remains private, this can prove the existence of the message ahead of disclosure, cf. sealed envelopes bid.

---

## Where signatures live in a transaction

Every Ethereum transaction is a signed message:

Man-in-the-middle worry: swapping a public key mid-exchange is why off-chain systems add a **PKI** and why, on-chain, why the address *is* the derived public key.

---
layout: section
---

# Interlude — what *is* a transaction?

The unit of change on the ledger

---

## The one-sentence definition

A transaction is an **atomic event, authorised by a signature, that the protocol allows to change the shared state**.

<div v-click="1">

- **Atomic** — it either happens completely or not at all. There is no half-applied transaction.

</div>
<div v-click="2">

- **Authorised** — it carries a signature, typically from the sender's private key (section 3). No valid signature, no transaction.

</div>
<div v-click="3">

- **State-changing** — it updates the global state that *every* node replicates, not one row on one machine.

</div>
<div v-click="4">

> In a normal database a transaction updates one table on one server.
>
> On a blockchain it updates the same state across the whole network.
>
> Or rather, all nodes that accept the transaction as valid apply it deterministically. Many nodes end up with the same output state, on which they can reach consensus.

</div>
<div v-click="5">

- For a cryptographic signature mechanism, a tx is a byte array.

</div>
<div v-click="6">

- How do we assemble many signatures together? And order them?

</div>

---
layout: section
---

# 4. Merkle trees

Prove membership and order without downloading everything

---

## The problem

A block can hold thousands of transactions. How do you prove *"transaction X is in this block"* without shipping the whole block?

<div v-click="1">

Hashing every transaction into a single list doesn't help — you'd still need all of them to check.

</div>
<div v-click="2">

**Merkle trees** solve this: they let you prove membership with only `log(n)` hashes.

</div>

---

## How a Merkle tree is built

```mermaid
flowchart LR
  R[Merkle Root<br/>H_ABCD] --> H_AB[H_AB]
  R --> H_CD[H_CD]
  H_AB --> HA[H_A]
  H_AB --> HB[H_B]
  H_CD --> HC[H_C]
  H_CD --> HD[H_D]
  style TA fill:#dfe3af
  HA --> TA[Tx A]
  style TB fill:#dfe3af
  HB --> TB[Tx B]
  style TC fill:#dfe3af
  HC --> TC[Tx C]
  style TD fill:#dfe3af
  HD --> TD[Tx D]
```

- Hash each transaction (leaves), hash each pair together, going up.
- The single top hash is the **Merkle root**. It's the root that goes into the block header.

---

## The magic: the Merkle proof

To prove **Tx C** is in the tree, you only need the *sibling* hashes along the path to the root, $O(log(n))$:

```mermaid
flowchart LR
  style H_AB fill:#b5e3af 
  R[Merkle Root<br/>H_ABCD] --> H_AB[H_AB]
  R --> H_CD[H_CD]
  H_CD --> HC[H_C]
  style HD fill:#b5e3af 
  H_CD --> HD[H_D]
  style TC fill:#dfe3af
  HC --> TC[Tx C]
```

<div v-click="1">

- `H_D` (sibling of C)

</div>
<div v-click="2">

- `H_AB` (sibling of the C–D pair)

</div>
<div v-click="3">

Recompute: `H_C` → `H_CD = hash(H_C, H_D)` → `hash(H_AB, H_CD)`. If it matches the known root, **C is proven** — without ever disclosing A, B, or D.

</div>
<div v-click="4">

For 1,000,000 transactions, that's ~20 hashes instead of a million.

</div>

---

## Why blockchains care

- **Light clients** — a phone can verify a payment landed without downloading the whole chain. It trusts the root, then checks a short proof for presence of the transaction and receipt.
- **Block headers stay tiny** — the header stores just the Merkle root, committing to every transaction in the block.
- **Ethereum** uses a Merkle-Patricia trie for accounts, storage, and receipts — the same idea, extended to key-value state.
- **Smart contracts** can compute a result with only the Merkle proofs of the storage they use.

Tamper with any transaction and its leaf hash changes, so the root changes, so the block header no longer matches. Tamper-evidence again, at scale.

Ethereum mixes Patricia trie (sic) with a Merkle tree. See [here](https://ethereum.org/developers/docs/data-structures-and-encoding/patricia-merkle-trie/#state-trie).

A blockchain is a giant graph with everything linked by hash.

---
layout: section
---

# 5. RLP encoding

Turning structured data into deterministic byte arrays

---

## Why we need an encoding

The primitives above assume we can hash and sign *data* — but a transaction or a block is a **structured object** (nested fields, lists, numbers, byte strings).

Before you can hash or sign it, you must **serialise** it to a single, deterministic (unambiguous) byte string.

- Two nodes must produce the **exact same bytes** for the same object, now and in the future, or their hashes will differ.
- The encoding must be **deterministic** — no whitespace, no field ordering ambiguity, no optional formatting.

Ethereum's answer is **RLP** — *Recursive Length Prefix* encoding.

---

## What RLP is (and isn't)

RLP encodes just **two** things:

- **byte strings** (a sequence of bytes), and
- **lists** (of items that are themselves byte strings or lists — hence *recursive*).

That's it. RLP does **not** care about data *types* — no integers, no booleans, no structs. Higher layers decide that `0x05` means the number 5. RLP only answers *"where does each item start and end?"*

<div class="mt-6 opacity-70">

Minimalism is the point: fewer rules means fewer ways for two implementations to disagree.

</div>

---

## The encoding rules, briefly

Each encoded item carries a **length prefix** that says how to read what follows:

- A **single byte** in `[0x00, 0x7f]` is its own encoding — no prefix.
  - `0x7f == 0b_0111_1111` and `0x80 == 0b_1000_0000`.

<div v-click="1">

- A **short byte array** (0–55 bytes): prefix `0x80 + length-of-bytes`, then the bytes.
  - `0x80 + 55 == 128 + 55 == 183 == 0xb7` 

</div>
<div v-click="2">

- A **long byte array** (> 55 bytes): prefix `0xb7 + length-of-(length-of-bytes)`, then the `length-of-bytes`, then the bytes.
  - `0xb7 + 9 == 0c0` so length-of-length can only be 8-byte long.
  - And 8 bytes go up to `256^8 == 2^64 == 18,446,744,073,709,551,616`
  - i.e. max array length is ~18 exabytes.

</div>
<div v-click="3">

- **Lists** mirror this with the `0xc0` / `0xf7` prefix ranges, over the concatenated encodings of their items.
  - `0xc0 + 55 == 192 + 55 == 247 == 0xf7`
  - `0xf7 + 8 == 0xff`

</div>

The prefix ranges never overlap, so a decoder always knows whether it's reading a byte, a string, or a list.

---

## A worked example

```text
"cat"           → [ 0x83, 'c', 'a', 't' ]
    bytes count →     ↑    1    2    3 ↴
                     0x83 = 0x80 +   <- 3  (a 3-byte string)
"dog"           → [ 0x83, 'd', 'o', 'g' ]
    bytes count →     ↑    1    2    3 ↴
                     0x83 = 0x80 +   <- 3  (a 3-byte string)

[ "cat", "dog" ] → [ 0xc8, 0x83,'c','a','t', 0x83,'d','o','g' ]
    bytes count  →     ↑     1   2   3   4     5   6   7   8 ↴
                      0xc8 = 0xc0 +                        <- 8  (a list whose payload is 8 bytes)

""  (empty string) → [ 0x80 ]
[]  (empty list)   → [ 0xc0 ]
```

- Notice `"cat"` and `"dog"` are each encoded first, then wrapped as a list.
- That nesting is the *recursive* in RLP.

---

## Where RLP shows up

- **Transactions** — legacy Ethereum transactions are RLP-encoded, then hashed and signed. The tx hash you see on Etherscan is `keccak256(RLP(tx))`.

<div v-if="$nav.clicks == 1">

- Type 0 (legacy) tx: $RLP([nonce, gasPrice, gasLimit, to, value, data, v, r, s])$
  - Where $v$ is signature recovery ID / chain ID, $r$ is signature value, and $s$ is signature value
- Type 1 (EIP-2930) tx: $01_{16} \parallel RLP([chainId, nonce, gasPrice, gasLimit, to, value, data, accessList, yParity, r, s])$
- Type 2 (EIP-2930) tx: $02_{16} \parallel RLP([chainId, nonce, maxPriorityFeePerGas, maxFeePerGas, gasLimit,\\ to, value, data, accessList, Yparity, r, s])$

</div>
<div v-click="2">

- **Blocks & headers** — the block header fields are RLP-encoded before hashing.

</div>
<div v-click="3">

- **State trie nodes** — the Merkle-Patricia trie from the last section stores RLP-encoded nodes.

</div>

<div v-click="4">

So RLP sits *underneath* the signatures, hashes, and Merkle roots we just covered: it's the byte layer they all operate on.

</div>

---
layout: section
---

# 6. The P2P protocol

No server, no single point of failure

---

## Centralised vs decentralised vs distributed

```mermaid
flowchart TB
  subgraph Centralised
    C((hub)) --- c1(( )) & c2(( )) & c3(( ))
  end
  subgraph Distributed
    d1(( )) --- d2(( )) --- d3(( )) --- d4(( )) --- d1
    d2 --- d4
  end
```

- **Centralised** — one hub. Kill it and the network dies. One point of failure.
- **Distributed / P2P** — every node connects to peers. No hub to attack, censor, or switch off.

Fewer points of failure = harder to stop. That is the whole point.

---

## What the P2P layer actually does

- **Gossip** — a node tells its peers about new transactions and blocks; they tell *their* peers. Data floods the network in seconds.
- **Peer discovery** — nodes find each other without a central directory.
  - **Node id** ensures that a node does not talk to itself and asks the same things to the same other nodes.
- **No trust in any single peer** — you verify everything you receive (signatures, hashes, Merkle proofs) rather than trusting the sender.

The network merges **storage and communication**: the data lives wherever there is connectivity, not on one server you connect *to*.

---

## Putting it together

```mermaid
flowchart LR
  TX[Signed tx<br/>+ signature] -->|gossip| N1[Node]
  N1 -->|gossip| N2[Node]
  N1 -->|gossip| N3[Node]
  N2 --> BLK[Block<br/>Merkle root + prev hash]
  N3 --> BLK
  BLK -->|gossip| ALL[(All nodes<br/>replicate)]
```

- **RLP** encodes all data.
- **Signatures** authorise each transaction.
- **Hashes** link blocks and make tampering evident.
- **Merkle roots** commit to every transaction compactly.
- **P2P** spreads it all with no central server.

That combination *is* a blockchain.

<div v-click="1">

Oops. Consensus?

</div>

---
layout: section
---

# 7. Consensus

How strangers agree which block is next

---

## Double-spend problem

- Digital artefacts can be copied, think photos. Send:
  - txA: Alice sends coin to Bob, give to Bob. Bob accepts payment.
  - txB: Alice sends coin to Carol, give to Carol. Carol accepts payment.
- Sending a bitcoin and seeing it in a block → cannot be spent again. Fixed if B and C see the same.
- Problem: send two $N+1$ blocks with different tx:
  - blockA: with txA, Bob sees blockA first.
  - blockB: with txB, Carol sees blockB first.
- How to do?

---

## Attack example

- Bob sees blockA, accepts payment from Alice, sends goods.

<div v-click="1">

- Network decides blockB is the block to keep:
  - Carol accepts payment from Alice, sends goods.
  - Bob's payment has disappeared from the accepted world state. 💸
  - Bob has delivered goods.

</div>
<div v-click="2">

Mitigation: wait for further blocks → reorganisation less likely.

</div>

---

## What blocks solve

- A block tells what is in it.
  - The protocol, therefore an honest node, can prevent txA and txB from being in the same block.
  - But 2 incompatible blocks can be manufactured; unless?

<div v-click="1">

- Unless it is expensive to create a block.
  - How do we make a block expensive to create? Or expensive to renege on.

</div>
<div v-click="2">

- Main consensuses:
  - Proof of work: you and your malicious cartel cannot overwhelm the hashing capacity of the honest nodes.
  - Proof of stake: you lose part of your stake when you behave poorly.

</div>

<!--
A malicious cartel would have to be able to create 2 incompatible blocks and distribute them to different parties without the honest nodes to even create one.
-->

---

## The problem consensus solves

Everything so far makes tampering *detectable* — but detection isn't enough. Two honest nodes can each produce a **valid** next block at the same time.

```mermaid
flowchart LR
  B[Block N] --> C1[Block N+1<br/>by Alice]
  B --> C2[Block N+1<br/>by Bob]
```

Which one is *the* next block? Without an answer, the ledger forks and the **double-spend problem** returns: spend the same coins on each fork.

Consensus is the rule that makes the whole network converge on **one** chain.

---

## Why you can't just vote

The naive fix — "let nodes vote, majority wins" — fails on an open network.

- Identities are **free**. Anyone can spin up a million nodes for near-nothing.
- So a majority *of nodes* means nothing: an attacker fakes the majority.

This is the **Sybil attack**. Public blockchains defeat it by tying influence to a **scarce, costly resource** instead of to identities.

- Proof of Work → influence costs **energy**.
- Proof of Stake → influence costs **capital at risk**.

---

## Proof of Work

- To propose a block, find a nonce so that `hash(block) < target` — a puzzle solvable only by brute force.
- Finding it is **expensive** (energy); checking it is **instant** (one hash).
- Rewriting history means redoing all that work faster than the honest majority — economically hopeless.

<div class="mt-6 opacity-70">

The "longest / heaviest chain" is the one with the most work behind it. That's the fork-choice rule. Bitcoin still runs on PoW.

</div>

---

## Proof of Stake (Ethereum today)

Since **The Merge** (Sept 2022), Ethereum secures itself with capital, not energy.

- Validators lock up **32 ETH** as a stake.
- The protocol picks a validator to propose each block; a committee **attests** that it's valid.
- Misbehave — equivocate or attack — and your stake is **slashed** (burned).
  - No signing 2 blocks at height $N$.
  - No forgetting to sign.

Honesty is the profitable strategy; attacking means destroying your own money. Same goal as PoW, a fraction of the energy.

---

## Finality & eventual consistency

- When a fork happens in PoW, the fork-choice rule picks a winner and the network **converges** — this is *eventual* consistency.
- A transaction gets safer the more blocks are built on top of it (aka confirmations).
- PoS adds **finality**: once a supermajority attests, reverting would cost attackers a large share of all staked ETH — so it's treated as irreversible.

This is why we say a blockchain is a log *"strangers eventually agree on, without a central authority."* Consensus is the "eventually agree" part.

---
layout: center
---

## Recap

The five primitives and what each buys you:

<div style="font-size:0.6em;">

| Primitive | Guarantee |
| --------- | --------- |
| Hash function | tamper-evidence + linking |
| Public/private keys | identity without a registrar |
| Digital signature | authorization + integrity |
| Merkle tree | cheap membership proofs |
| P2P protocol | no single point of failure |
| RLP encoding | deterministic bytes to hash & sign |
| Consensus (PoW/PoS) | one agreed chain, no central authority |

</div>

A **transaction** is where these meet: a signed, RLP-encoded, atomic event that P2P spreads, Merkle roots commit to, and consensus makes final.

Consensus ties them together into one agreed chain. Next lesson we build *on* this foundation — that's where Ethereum comes in.

---
layout: section
---

# 8. UTXO / Account model

How state is stored

---

## The statement: *Alice has 1 Coin*

A blockchain is a replicated state machine.<br/>
How is the state stored? Blockchains split along [2 models](https://www.alchemy.com/docs/utxo-vs-account-models):

- Unspent transaction output model, aka UTXO. Closest analogy: the bank note.
  - Bitcoin, Litecoin, Dogecoin, Corda, Cardano.
  - Let's expand your horizon.
- Account model. Closest analogy: the bank account.
  - Ethereum, Solana, Ripple
  - You will deal with it a lot.

---

## UTXO - Anatomy

```mermaid
graph LR
  subgraph UTXO
    S[Statement]
    UM[Unlock mechanism]
  end
```

<div v-click="1">

- If a bank note: *This is 1 dollar* // *Unlocked by bearer*.
  - Here bank note is not destroyed.

</div>
<div v-click="2">

- If Bitcoin: *This is 1* // *Unlocked by Alice signing this hash*.
  - Here unspent output becomes spent, aka is destroyed.

</div>
<div v-click="3">

- If Corda: *Alice accepts selling to Bob her share 0x1234 of 0x5678 for at least 4321 of token 0x90ab* // *Unlocked by Alice signing this hash and the transaction satisfies the smart contract governing the transitions of sale-acceptance-states*.
  - Here unspent output becomes spent, aka is destroyed.

</div>

---

## UTXO - Transaction

Alice sends 0.6 BTC to Bob

```mermaid
---
config:
  flowchart:
    nodeSpacing: 10
---
graph LR
  UTXO1["UTXO 1: 0.5 BTC<br/>Signed by Alice"] 
  UTXO2["UTXO 2: 0.3 BTC<br/>Signed by Alice"]
  TX["Bitcoin Tx"]
        
  %% Inputs
  UTXO1 -->|Spent as Input 0| TX
  UTXO2 -->|Spent as Input 1| TX
  %% Outputs
  TX -->|Output 0| UTXO3["UTXO 3: 0.6 BTC<br/>Signable by Bob"]
  TX -->|Output 1| UTXO4["UTXO 4: 0.19 BTC<br/>Signable by Alice"]
  TX -.->|Missing difference| Fee["What happens here?<br>0.01 BTC"]
   
  style UTXO1 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO2 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO3 fill:#bbf,stroke:#333,stroke-width:2px
  style UTXO4 fill:#bbf,stroke:#333,stroke-width:2px
  style Fee fill:#ddd,stroke:#333,stroke-dasharray: 5 5
  style TX fill:#f96,stroke:#333,stroke-width:2px
```

The protocol ensures that $sumSpent = sumCreated$<br/>
<span v-click="1">
Note the absence of blocks.<br/>
</span>
<span v-click="2">
The fee is the crumb that was purposely omitted by the transaction creator.
</span>

---

## UTXO - Transaction when put into blocks

```mermaid
---
config:
  flowchart:
    nodeSpacing: 20
---
graph LR
    subgraph "Block X < N"
        UTXO1["UTXO 1: 0.5 BTC<br/>Signable by Alice"] 
    end

    subgraph "Block Y < N"
        UTXO2["UTXO 2: 0.3 BTC<br/>Signable by Alice"]
    end

    subgraph Block N 
        TX["Bitcoin Transaction<br>(Total: 0.8 BTC)"]
        
        %% Inputs
        S01["UTXO 1's<br/>Alice Signature"] -->|Input 1| TX
        UTXO1 -->|Spent by<br/>Signature| S01
        S02["UTXO 2's<br/>Alice Signature"] -->|Input 2| TX
        UTXO2 -->|Spent by<br/>Signature| S02
        
        %% Outputs
        TX -->|Output 0| UTXO3["UTXO 3: 0.6 BTC<br/>Signable by Bob"]
        TX -->|Output 1| UTXO4["UTXO 4: 0.19 BTC<br/>Signable by Alice"]
        Th[Thin air] -->|Fee| Fee["UTXO 5: 0.01 BTC<br/>Signable by Miner"]
    end

    style UTXO1 fill:#f9f,stroke:#333,stroke-width:2px
    style UTXO2 fill:#f9f,stroke:#333,stroke-width:2px
    style UTXO3 fill:#bbf,stroke:#333,stroke-width:2px
    style UTXO4 fill:#bbf,stroke:#333,stroke-width:2px
    style Fee fill:#ddd,stroke:#333,stroke-dasharray: 5 5
    style TX fill:#f96,stroke:#333,stroke-width:2px
```

The unspent output may even come from the same block.<br/>
Notice only Alice signed both inputs.

---

## UTXO - Mixer

```mermaid
---
config:
  flowchart:
    nodeSpacing: 20
    rankSpacing: 20
---
graph LR
  UTXO1["0.5 BTC Signed by Alice1"] 
  UTXO2["0.5 BTC Signed by Bob1"]
  UTXO3["0.5 BTC Signed by Carol1"]
  TX["Bitcoin Tx"]
        
  %% Inputs
  UTXO1 --> TX
  UTXO2 --> TX
  UTXO3 --> TX
  %% Outputs
  TX --> UTXO4["0.495 BTC Signable by Alice2"]
  TX --> UTXO5["0.495 BTC Signable by Bob2"]
  TX --> UTXO6["0.495 BTC Signable by Carol2"]
   
  style UTXO1 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO2 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO3 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO4 fill:#bbf,stroke:#333,stroke-width:2px
  style UTXO5 fill:#bbf,stroke:#333,stroke-width:2px
  style UTXO6 fill:#bbf,stroke:#333,stroke-width:2px
  style TX fill:#f96,stroke:#333,stroke-width:2px
```

Who's who? 😷<br/>
It needs coordination to collect signatures from separate parties.

---

## UTXO - Corda example, Alice & Bob trade

```mermaid
---
config:
  flowchart:
    nodeSpacing: 10
    rankSpacing: 40
---
graph LR
  UTXO1["Ali accepts to sell<br/>share 0x01 of 0x02<br/>for 400 tokens of 0x03"] 
  UTXO2["Ali owns share 0x01 of 0x02"]
  UTXO3["Bob owns 500 tokens 0x03"]
  UTXO4["Bob accepts to buy<br/>share 0x01 of 0x02<br/>for 400 tokens of 0x03"] 
  TX["Corda Tx"]
        
  %% Inputs
  UTXO1 --> TX
  UTXO2 --> TX
  UTXO3 --> TX
  UTXO4 --> TX
  %% Outputs
  TX --> UTXO5["Ali owns<br/>400 tokens 0x03"]
  TX --> UTXO6["Bob owns<br/>share 0x01 of 0x02"]
  TX --> UTXO7["Bob owns<br/>100 tokens 0x03"]
   
  style UTXO1 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO2 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO3 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO4 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO5 fill:#bbf,stroke:#333,stroke-width:2px
  style UTXO6 fill:#bbf,stroke:#333,stroke-width:2px
  style UTXO7 fill:#bbf,stroke:#333,stroke-width:2px
  style TX fill:#f96,stroke:#333,stroke-width:2px
```

Coordination is operated by *flows*. The *accept* state is created by hand, and consumed in automation.<br/>
Allows requesting signature from recipient, to avoid dumping onto unsuspecting victims.

<!--
- Sometimes receiving something toxic can be bad, or be a tax event.
-->

---

## Account model - Anatomy

- ETH balance
  | Owner | ETH balance |
  | -------- | --------- |
  | Alice | 1 |
  | Bob | 2 |

<div v-if="$nav.clicks == 1">

- 0x01 Token
  | Owner | 0x01 balance |
  | -------- | --------- |
  | Alice | 1.2 |
  | Bob | 1 |

</div>
<div v-click="2">

- Accepts to let *spender* spend 0x01 Token
  | Owner | Spender | 0x01 allowance |
  | -------- | --------- | --------- |
  | Alice | Carol | 10 |
  | Bob | Dave | 100 |

</div>

---

## Account model - Transaction

Contains:

- From: Alice
- To: Token 0x01 smart contract
- CallData: 'please send 1 token to Bob'
- Signature: by Alice

<div v-click="1">

Notice:

- No mention of Alice's balance.
- An *ask*, no assured outcome.

</div>

---

## Account model - Transaction when put into 1 block

```mermaid
---
config:
  flowchart:
    nodeSpacing: 20
---
graph LR
  STATEIN["State before Tx:
  - Alice has 2 tokens
  - Bob has 1 token"] 
  STATEOUT["State after Tx:
  - Alice has 1 token
  - Bob has 2 tokens"] 
  BALIN["ETH balances before Tx:
  - Alice has 0.5 ETH"]

  subgraph TX[Ethereum Tx]
    DATAIN["Alice: please send 1 token to Bob"]
  end

  subgraph EVM
    SC["Token 0x01<br/>smart contract
    - Check balance
    - do + & -"]
  end

  %% Inputs
  STATEIN -->|Input state| EVM
  DATAIN -->|Input data| SC
  EVM -->|Output state| STATEOUT
  EVM -->|Emission| RECEIPT["Receipt, log"]
  EVM -.->|Compute<br/>metered| GAS["Gas calculation"]
  BALIN --->|Input state| GAS
  GAS -->|Output state| BALOUT

  BALOUT["ETH balances after Tx:
  - Alice has 0.4 ETH
  - Miner has 0.1 ETH"]
   
  style DATAIN fill:#f9f,stroke:#333,stroke-width:2px
  style TX fill:#f96,stroke:#333,stroke-width:2px
```

- Notice how state is changed during the transaction.
- The smart contract code decides what changes.
- The EVM itself has inputs and outputs.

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
