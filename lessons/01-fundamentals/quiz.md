# Lesson 1 — Blockchain fundamentals: quiz

21 multiple choice questions covering the building blocks from Lesson 1: hash functions, public-key cryptography, digital signatures, transactions, Merkle trees, RLP encoding, P2P networking, consensus, the UTXO and account models, and gas.

Pick the single best answer for each question. Answers and explanations are at the bottom.

---

## Questions

**1. Which property of a cryptographic hash means the tiniest change to the input completely scrambles the output?**

- A. Collision resistance
- B. The avalanche effect
- C. Fixed-size digest
- D. Even distribution

**2. A hash function produces a digest that is:**

- A. Variable in size, proportional to the input length
- B. Fixed in size, regardless of the input length
- C. Always 20 bytes for Ethereum
- D. Reversible with enough compute

**3. Which hash function does Ethereum primarily use (for mapping keys, function selectors, event topics, and commit-reveal schemes)?**

- A. SHA-256
- B. MD5
- C. Keccak-256
- D. SHA-1

**4. In a commit-reveal scheme, why is a random salt added before hashing a value such as a sealed bid price?**

- A. To make the hash compute faster
- B. To shrink the digest size
- C. To defeat precomputed hash lookup tables by expanding the input space
- D. To make the hash reversible for the auctioneer

**5. In Proof-of-Work, what is a "nonce" that miners repeatedly change?**

- A. The miner's private key used to sign the block
- B. An arbitrary value tweaked until the block hash meets the difficulty target
- C. The total number of transactions in the block
- D. A counter of how many blocks the miner has found

**6. In public-key cryptography, which direction is considered practically "impossible"?**

- A. Deriving the public key from the private key
- B. Deriving the private key from the public key
- C. Signing a message with the private key
- D. Verifying a signature with the public key

**7. What makes elliptic-curve cryptography a good basis for keys?**

- A. Scalar multiplication is easy to compute but hard to reverse (the ECDLP trap door)
- B. Public keys can be easily factored into private keys
- C. It avoids using large prime numbers
- D. The private key can be recovered from a single signature

**8. How is an Ethereum address derived from a public key?**

- A. It is the full 512-bit public key
- B. It is the first 20 bytes of the private key
- C. It is the last 20 bytes of `keccak256(publicKey)`
- D. It is `SHA-256` of the private key

**9. A digital signature provides authentication, integrity, and non-repudiation. What does it reveal about the signer's private key?**

- A. The full private key
- B. Half of the private key bits
- C. The random nonce `k` used
- D. Nothing

**10. In the signature handshake, what is signed with the private key?**

- A. The raw message in full
- B. The hash of the message
- C. The public key
- D. The recipient's address

**11. The one-sentence definition says a transaction is an atomic, authorised, state-changing event. "Atomic" means:**

- A. It can be partially applied if it runs out of gas
- B. It either happens completely or not at all
- C. It updates only one node's local database
- D. It requires no signature

**12. Why is RLP preferred over a format like JSON for encoding Ethereum data?**

- A. It supports rich data types like booleans and structs
- B. It is human-readable
- C. It produces a single deterministic byte string so different nodes agree exactly
- D. It compresses data more than any other format

**13. What two things does RLP actually encode?**

- A. Integers and floats
- B. Byte strings and lists (which may be nested)
- C. Booleans and structs
- D. Keys and signatures

**14. A single byte in the range `0x00`–`0x7f` is RLP-encoded as:**

- A. Itself, with no length prefix
- B. Prefixed with `0x80`
- C. Prefixed with `0xc0`
- D. Wrapped in an empty list

**15. What problem do Merkle trees solve for a blockchain?**

- A. Encrypting transactions so only the recipient can read them
- B. Proving a transaction is included in a block without disclosing or downloading all the others
- C. Choosing which fork to keep
- D. Generating private keys offline

**16. Roughly how many hashes does a Merkle proof require for a tree of `n` leaves?**

- A. `O(n)`
- B. `O(1)` — always exactly one
- C. `O(log n)`
- D. `O(n^2)`

**17. What is the double-spend problem that consensus must prevent?**

- A. Paying the same fee twice
- B. Spending the same coin in two conflicting transactions that different parties each accept
- C. Signing a transaction with two different keys
- D. Mining two blocks in the same pool

**18. A naive "one node, one vote" consensus fails on an open network because of the Sybil attack. How do public blockchains defeat it?**

- A. By requiring a government-issued ID per node
- B. By limiting the network to trusted bootnodes
- C. By tying influence to a scarce, costly resource (energy or staked capital) instead of to identities
- D. By letting the fastest node always win

**19. In Proof-of-Work, what makes rewriting history economically hopeless?**

- A. Finding a valid nonce is instant but checking it is slow
- B. An attacker would need to redo all the work faster than the honest majority
- C. Blocks are encrypted and cannot be read
- D. The protocol forbids reading old blocks

**20. In Ethereum's Proof-of-Stake (since The Merge), what happens to a validator that equivocates or attacks?**

- A. Nothing, as long as they keep 32 ETH staked
- B. Their stake is slashed (partly burned)
- C. They are given a larger block reward
- D. They are forced to switch to Proof-of-Work

**21. What is the key difference between the UTXO model and the account model?**

- A. UTXO tracks balances per account; the account model tracks individual unspent outputs
- B. UTXO is used by Ethereum; the account model is used by Bitcoin
- C. UTXO is like a bank note that gets consumed and recreated; the account model is like a bank account balance that is updated
- D. The account model cannot support smart contracts

**Bonus — gas: Who decides the maximum gas and maximum gas price a transaction is willing to pay?**

- A. The validator who includes the transaction
- B. The protocol, with no user input
- C. The transaction signer
- D. The mining pool operator

---

## Answer key

1. **B** — The avalanche effect: a one-byte change produces a completely different digest, which is what makes a hash tamper-evident.
2. **B** — A hash maps any-size input to a fixed-size digest.
3. **C** — Ethereum uses Keccak-256 (loosely called SHA-3); Bitcoin uses SHA-256. MD5 and SHA-1 are broken.
4. **C** — Salting adds `2^256` possibilities so a precomputed lookup table of candidate digests becomes useless. The salt is revealed later in the reveal phase.
5. **B** — The nonce is an arbitrary field miners increment and re-hash until the block hash falls below the difficulty target. Finding it is costly (trial and error), while verifying it is instant.
6. **B** — Deriving the public key from the private key is easy; the reverse is practically impossible.
7. **A** — Scalar multiplication on the curve is efficient, but reversing it (the Elliptic Curve Discrete Logarithm Problem) is the one-way trap door.
8. **C** — `address = keccak256(pubKey) & (2^160 - 1)`, i.e. the bottom/last 20 bytes.
9. **D** — Verifying a signature reveals nothing about the private key; that is the whole point. The nonce `k` must also be kept secret and never reused.
10. **B** — You hash the message first, then sign the hash (ECDSA signs `hash(message)`).
11. **B** — Atomic means all-or-nothing; there is no half-applied transaction.
12. **C** — RLP serialises to a single deterministic byte string so machines with different specs produce identical bytes to hash and sign. JSON is non-deterministic.
13. **B** — RLP encodes only byte strings and lists; lists can nest recursively. It has no notion of data types.
14. **A** — A single byte in `[0x00, 0x7f]` is its own encoding, with no prefix.
15. **B** — Merkle trees let a light client prove membership of one transaction with `O(log n)` sibling hashes, without disclosing or downloading the others.
16. **C** — `O(log n)`; e.g. ~20 hashes for a million transactions.
17. **B** — Alice tries to spend the same coin in two conflicting transactions (to Bob and to Carol) that each party accepts; consensus prevents both from being final.
18. **C** — Identities are free, so you tie influence to a scarce costly resource: energy (PoW) or capital at risk (PoS).
19. **B** — Finding a nonce is expensive and checking it is instant; rewriting history means out-hashing the honest majority, which is economically hopeless.
20. **B** — Misbehaviour (equivocation, attacks, or even failing to sign) gets the stake slashed, so honesty is the profitable strategy.
21. **C** — UTXO is the bank-note analogy (outputs are consumed and new ones created, with `sumSpent == sumCreated`); the account model is the bank-account analogy (balances are updated in place).
- **Bonus: C** — The transaction signer sets both the max gas and the max gas price; the protocol sets a price floor and the market sets the observed price.
