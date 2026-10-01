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

- So it's good practice to salt your hashes.
- There are legitimate uses, like function selector.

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
````

<div v-click="3">

One character changed. The two digests have *nothing* in common.

That is what makes a hash **tamper-evident**: change one byte anywhere, and the fingerprint no longer matches.

</div>

---

## Which hash does what

- **Bitcoin** uses `SHA-256`.
- **Ethereum** uses `Keccak-256` (often loosely called SHA-3).
- **MD5** and **SHA-1** are broken — collisions have been found (Google's SHATTERED attack on SHA-1, 2017). Do not use them for security.

<div class="mt-8 opacity-70">

You will meet `keccak256(...)` constantly in Ethereum & Solidity — for mapping keys, event topics, and commit-reveal schemes.

</div>

---

## Why hashes matter for a blockchain

3 uses you will see everywhere:

- **Linking blocks** — each block stores the hash of the previous block. Change an old block and every later hash breaks. That is the "chain."
- **Content addressing** — refer to data by its hash instead of its location. IPFS, Git, and BitTorrent magnet links all do this.
- **Storage mapping** - pick a storage location that makes collisions unlikely.

```mermaid
flowchart LR
  B1[Block N<br/>prev: a1b2<br/>hash: c3d4] --> B0[Block N-1<br/>hash: a1b2]
  B2[Block N+1<br/>prev: c3d4<br/>hash: e5f6] --> B1
```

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

Blockchains lean almost entirely on the **second** one. You rarely encrypt on-chain (everything is public), but you sign *every* transaction.

---

## From key to address

An Ethereum address is derived from the public key:

```text
private key  --((secp256k1))-->  public key  --((keccak256, last 20 bytes))-->  address
     ^ secret                        ^ shareable                                   ^ 0x1234...abcd
```

- No central authority hands out addresses.
- You can generate a brand-new account offline, for free, in milliseconds. (cf. [vanity addresses](https://vanity-eth.tk))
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
  M[Message] --> H[hash]
  H --> S{sign with<br/>PRIVATE key}
  S --> SIG[Signature]
  M --> V{verify with<br/>PUBLIC key}
  SIG --> V
  V --> OK[valid / invalid]
```

- Sign the **hash** of the message with the **private** key.
- Anyone verifies the signature against the **public** key.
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

---

## Where signatures live in a transaction

Every Ethereum transaction is a signed message:

- "Send 1 ETH from me to `0xabc…`" — signed by your private key.
- Validators verify the signature before executing. No valid signature, no transaction.
- The signature also proves *you* authorized *these exact* fields (amount, recipient, nonce). Tamper with any field and the signature breaks.

Man-in-the-middle worry: swapping a public key mid-exchange is why off-chain systems add a **PKI** and why, on-chain, why the address *is* the derived public key.

---
layout: section
---

# 4. Merkle trees

Prove membership without downloading everything

---

## The problem

A block can hold thousands of transactions. How do you prove *"transaction X is in this block"* without shipping the whole block?

Hashing every transaction into a single list doesn't help — you'd still need all of them to check.

**Merkle trees** solve this: they let you prove membership with only `log(n)` hashes.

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

- Hash each transaction (leaves).
- Hash each pair together, going up.
- The single top hash is the **Merkle root**.

---

## The magic: the Merkle proof

To prove **Tx C** is in the tree, you only need the *sibling* hashes along the path to the root:

- `H_D` (sibling of C)
- `H_AB` (sibling of the C–D pair)

Recompute: `H_C` → `H_CD = hash(H_C, H_D)` → `hash(H_AB, H_CD)`. If it matches the known root, **C is proven** — without ever seeing A, B, or D.

For 1,000,000 transactions, that's ~20 hashes instead of a million.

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

---

## Why blockchains care

- **Light clients** — a phone can verify a payment landed without downloading the whole chain. It trusts the root, then checks a short proof for presence of the transaction and receipt.
- **Block headers stay tiny** — the header stores just the Merkle root, committing to every transaction in the block.
- **Ethereum** uses a Merkle-Patricia trie for accounts, storage, and receipts — the same idea, extended to key-value state.
- **Smart contracts** can compute a result with only the Merkle proofs of the storage they use.

Tamper with any transaction and its leaf hash changes, so the root changes, so the block header no longer matches. Tamper-evidence again, at scale.

Ethereum mixes Patricia trie (sic) with a Merkle tree. See [here](https://ethereum.org/developers/docs/data-structures-and-encoding/patricia-merkle-trie/#state-trie).

---
layout: section
---

# 5. The P2P protocol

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

- **Signatures** authorise each transaction.
- **Hashes** link blocks and make tampering evident.
- **Merkle roots** commit to every transaction compactly.
- **P2P** spreads it all with no central server.

That combination *is* a blockchain.

---
layout: section
---

# 6. RLP encoding

Turning structured data into bytes to hash

---

## Why we need an encoding

The primitives above assume we can hash and sign *data* — but a transaction or a block is a **structured object** (nested fields, lists, numbers, byte strings).

Before you can hash or sign it, you must **serialise** it to a single, unambiguous byte string.

- Two nodes must produce the **exact same bytes** for the same object, or their hashes will differ.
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
"cat"           -> [ 0x83, 'c', 'a', 't' ]
    bytes count ->     ↑    1    2    3 ↴
                     0x83 = 0x80 +   <- 3  (a 3-byte string)
"dog"           -> [ 0x83, 'd', 'o', 'g' ]
    bytes count ->     ↑    1    2    3 ↴
                     0x83 = 0x80 +   <- 3  (a 3-byte string)

[ "cat", "dog" ] -> [ 0xc8, 0x83,'c','a','t', 0x83,'d','o','g' ]
    bytes count  ->     ↑     1   2   3   4     5   6   7   8 ↴
                      0xc8 = 0xc0 +                        <- 8  (a list whose payload is 8 bytes)

""  (empty string) -> [ 0x80 ]
[]  (empty list)   -> [ 0xc0 ]
```

- Notice `"cat"` and `"dog"` are each encoded first, then wrapped as a list.
- That nesting is the *recursive* in RLP.

---

## Where RLP shows up

- **Transactions** — legacy Ethereum transactions are RLP-encoded, then hashed and signed. The tx hash you see on Etherscan is `keccak256(RLP(tx))`.
- **Blocks & headers** — the block header fields are RLP-encoded before hashing.
- **State trie nodes** — the Merkle-Patricia trie from the last section stores RLP-encoded nodes.

So RLP sits *underneath* the signatures, hashes, and Merkle roots we just covered: it's the byte layer they all operate on.

<div class="mt-4 opacity-70">

Newer typed transactions (EIP-2718) prepend a type byte, but the payload is still RLP.

</div>

---
layout: section
---

# 7. Consensus

How strangers agree which block is next

---

## The problem consensus solves

Everything so far makes tampering *detectable* — but detection isn't enough. Two honest nodes can each produce a **valid** next block at the same time.

```mermaid
flowchart LR
  B[Block N] --> C1[Block N+1<br/>by Alice]
  B --> C2[Block N+1<br/>by Bob]
```

Which one is *the* next block? Without an answer, the ledger forks and the **double-spend problem** returns: spend the same coins on each branch.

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

Honesty is the profitable strategy; attacking means destroying your own money. Same goal as PoW, a fraction of the energy.

---

## Finality & eventual consistency

- When a fork happens, the fork-choice rule picks a winner and the network **converges** — this is *eventual* consistency.
- A transaction gets safer the more blocks are built on top of it (confirmations).
- PoS adds **finality**: once a supermajority attests, reverting would cost attackers a large share of all staked ETH — so it's treated as irreversible.

This is why we say a blockchain is a log *"strangers eventually agree on, without a central authority."* Consensus is the "eventually agree" part.

---
layout: center
---

## Recap

The five primitives and what each buys you:

| Primitive | Guarantee |
| --------- | --------- |
| Hash function | tamper-evidence + linking |
| Public/private keys | identity without a registrar |
| Digital signature | authorization + integrity |
| Merkle tree | cheap membership proofs |
| P2P protocol | no single point of failure |
| RLP encoding | deterministic bytes to hash & sign |
| Consensus (PoW/PoS) | one agreed chain, no central authority |

Consensus ties them together into one agreed chain. Next lesson we build *on* this foundation — that's where Ethereum comes in.

---
layout: center
---

## Take-home

Pick any file on your machine.

1. Hash it with `sha256sum` (or `shasum -a 256`).
2. Change one character and hash it again. Watch the avalanche.
3. Ask yourself: *if a block header commits to a Merkle root, why can't anyone quietly edit an old transaction?*

Bring your answer to **Lesson 2 — Why Ethereum**.
