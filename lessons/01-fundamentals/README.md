# Lesson 1 — Blockchain fundamentals: the building blocks

**Duration:** ~75 min
**Mode:** theory-forward, no toolchain
**Practice:** a hashing exercise anyone can run in a terminal.

## Objective

Give developers the cryptographic, networking, and consensus foundation *before* Ethereum. By the end they can explain the primitives a blockchain is assembled from — hashes, public-key cryptography, digital signatures, Merkle trees, the P2P protocol, RLP encoding, and consensus — and how they combine into an append-only, replicated, tamper-evident log that strangers agree on without a central authority.

## Learning outcomes

Attendees can:

- Explain what a cryptographic hash guarantees (one-way, avalanche, collision-resistant) and why blocks link via the previous hash.
- Describe a public/private key pair and how an address is derived from a public key, with no central registrar.
- Explain how a digital signature authenticates a message and proves integrity without revealing the private key.
- Describe a Merkle tree and why a Merkle proof lets a light client verify membership with `log(n)` hashes.
- Contrast centralised, decentralised, and distributed topologies and explain what the P2P gossip layer does.
- Explain why structured data must be serialised deterministically before hashing/signing, and what RLP encodes (byte strings and lists).
- Explain why open networks need consensus, how Sybil resistance ties influence to a scarce resource, and the difference between Proof of Work and Proof of Stake (incl. finality).

## Concept-before-tool

There is no toolchain in this lesson — it is pure conceptual groundwork. The only hands-on moment is running a hash from the command line, which needs nothing beyond a terminal. Everything here is the *why* that Lesson 2 (Why Ethereum) and Lesson 4 (Foundry) build on.

## Timing

| Time      | Segment | Notes |
| --------- | ------- | ----- |
| 0:00–0:05 | Framing | "A blockchain isn't one invention. It's well-understood pieces combined." Show the definition + question/primitive table. |
| 0:05–0:14 | Hashes | Fingerprints. Run the avalanche demo live. Link blocks via prev-hash. |
| 0:14–0:24 | Public-key crypto | Key pair intuition (house address vs door key). Derive address from public key. No password reset. |
| 0:24–0:33 | Signatures | The sign/verify handshake. Prove-without-revealing. Every tx is a signed message. |
| 0:33–0:44 | Merkle trees | The membership problem → the tree → the proof. Emphasise `log(n)` and light clients. |
| 0:44–0:51 | P2P | Centralised vs distributed. Gossip. Merge of storage and communication. |
| 0:51–0:58 | RLP encoding | Why deterministic serialisation matters. Byte strings + lists. The `"dog"` / `["cat","dog"]` example. Where it shows up (tx, headers, trie). |
| 0:58–1:12 | Consensus | Competing blocks → double-spend. Sybil resistance. PoW vs PoS (The Merge). Finality & eventual consistency. |
| 1:12–1:15 | Recap + take-home | The primitive table; bridge to Ethereum. |

## Talking points

- **Nothing here is new.** Hashes, asymmetric crypto, and P2P all predate blockchain by decades. The novelty is the *combination* plus economic consensus (next lesson).
- **Tamper-evidence is the throughline.** Hashes make change detectable; block linking, signatures, and Merkle roots all reuse this one property. Say the word "tamper-evident" often.
- **Avalanche demo lands hard.** Actually run `sha256sum` twice with a one-character change. Seeing two totally different digests is more convincing than any slide.
- **No password reset.** Whoever holds the private key *is* the account. This reframes security for people used to "forgot password" flows — it motivates Lesson 2's fresh-wallet insistence and Lesson 7's security focus.
- **Prove without revealing.** A signature authorises without disclosing the secret — this is why a blockchain needs no logins. A valid signature *is* the authorization.
- **Merkle = cheap proofs.** The payoff is `log(n)` instead of `n`. Tie it to a phone verifying a payment without downloading the chain.
- **Points of failure.** Fewer points of failure = harder to censor or switch off. That is the entire motivation for P2P.
- **RLP is the byte layer underneath.** Signatures and hashes operate on *bytes*, not objects. RLP is how a structured tx/block becomes those bytes, deterministically. Stress: the tx hash on Etherscan is `keccak256(RLP(tx))`. Keep it light — the goal is *why it exists*, not memorising prefix ranges.
- **Consensus is the "eventually agree" part.** Detection (everything before) isn't agreement. Two valid competing blocks fork the chain and revive double-spend; consensus picks one. This is the bridge the whole lesson has been building toward.
- **Sybil resistance is the key insight.** You can't count nodes because identities are free. PoW ties influence to energy, PoS to capital at risk — both make attacking cost more than it's worth. Note The Merge (Sept 2022) moved Ethereum PoW → PoS.

## Diagram (also in slides)

```mermaid
flowchart LR
  TX[Signed tx<br/>+ signature] -->|gossip| N1[Node]
  N1 -->|gossip| N2[Node]
  N1 -->|gossip| N3[Node]
  N2 --> BLK[Block<br/>Merkle root + prev hash]
  N3 --> BLK
  BLK -->|gossip| ALL[(All nodes<br/>replicate)]
```

## Hands-on

1. Pick any file (or use `echo "some text"`).
2. Hash it: `sha256sum file` on Linux, or `shasum -a 256 file` on macOS.
3. Change one character and hash again — observe the avalanche effect.
4. Optional: `keccak256` via `cast keccak "hello"` for anyone who already has Foundry (foreshadows Lesson 4).

## Take-home

Hash a file, change one byte, hash again, and confirm the digests share nothing. Then answer: *if a block header commits to a Merkle root, why can't anyone quietly edit an old transaction?* Bring the answer to Lesson 2.

## Common pitfalls

- Confusing **encryption** with **signing** — encryption hides content; signing proves origin. Blockchains mostly sign, rarely encrypt.
- Assuming the private key *is* the address — the address is *derived* from the public key, which is derived from the private key.
- Thinking a Merkle proof needs the whole tree — it needs only the sibling hashes along one path.
- Conflating **distributed** and **decentralised** — decentralisation is about control; distribution is about topology. A system can be one without the other.
- Treating RLP as a *type* system — it only encodes byte strings and lists; higher layers assign meaning. Don't rathole on prefix arithmetic.
- Assuming consensus = voting — on an open network, free identities make a node-count majority meaningless (Sybil). Influence must cost a scarce resource.
- Calling Proof of Stake "just voting with tokens" — the slashing penalty (losing your stake) is what makes it costly to attack, mirroring PoW's energy cost.

## Success check

Every attendee can state, in one sentence each, what a hash, a signature, and a Merkle proof give you; why a P2P network has no single point of failure; and why an open blockchain needs consensus rather than a vote.

## Source material

Adapted and compressed from the team's `full-online-course` section `1-B9basics` (blockchain definitions, public-key cryptosystems, cryptographic hash functions, Merkle trees, distributed consensus, proof of work, distributed vs. decentralised networks). RLP and the Proof-of-Stake / Merge material are added to match Ethereum's current design.
