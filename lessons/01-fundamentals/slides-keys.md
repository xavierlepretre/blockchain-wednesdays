---
layout: section
---

# 2. Public-key cryptography

Identity without a registrar

---

# Asymmetric keys, what you get

Every user holds a **pair** of keys:

<v-clicks depth="2">

- **Public key** — share as needed.
  - ≈ 📍 Your house address.
- **Private key** — keep close to your chest. 
  - ≈ 🗝️ Your key to the house's front door.
- Easy: $Derive(PriKey) \rightarrow PubKey$, a.k.a. _key derivation_.
- "Impossible": $PubKey \cancel{\rightarrow} PriKey$.

</v-clicks>

<!--
- Asymmetric because there is an information asymmetry.
- [click] It is your address people can send to.
- [click] A malicious person can still try to get in.
- [click] It allows you to prove you are you, that you agreed to this or that.
- [click] A malicious person can impersonate you.
- [click]
- [click] Think hash.
-->

---

# Elliptic curves, the ELI15 maths

$x^3$ & primes & $mod$ & $\oplus$

<v-clicks depth="2">

- A **one-way** math problem: elliptic curves. Concepts:
  - Prime $p$ with the $\equiv x \pmod{p}$ natural numbers: $\mathbb{F}_p = \{0, 1, \ldots p-1\}$
    <span v-if="$clicks==2"><br/>Refresher: $p \equiv p-1 + 1 \equiv 0 \pmod{p}$</span>
  - Points on $y^2 = x^3 + a \times x + b$. [Curve examples](https://curves.xargs.org/#adding-points-on-a-curve)
  - Scalar addition $\oplus$: draw line → intersection → negate $y$.
    <span v-if="$clicks==4"><br/>🤯: $(G_1 \oplus G_2) \oplus G_3 = G_1 \oplus (G_2 \oplus G_3) = G_2 \oplus (G_1 \oplus G_3)$.</span>
  - Scalar multiplication $\otimes$: scalar addition many times.
    <span v-if="$clicks==5"><br/>i.e. $d \times G_1 = G_1 \oplus G_1 \oplus \ldots$: scalar addition $d$ times. 🥲</span>
  - Scalar multiplication is efficient.
    <span v-if="$clicks==6"><br/>Example $22\,712_{10} = 0101\,1000\,1011\,1000_2$
    <br/>Calculate $G_2 = 2 \otimes G_1$, $G_4 = 2 \otimes G_2 = 4 \otimes G_1$, $G_8 = 2 \otimes G_4 = 8 \otimes G_1$...
    <br/>Do $\ldots G_{128} \oplus G_{32} \oplus G_{16} \oplus G_8$
    </span>
  - $\oplus$ & $\otimes$ also work $\pmod{p}$, but with loops.
- A defined curve for cryptography: [Ethereum](https://emn178.github.io/online-tools/ecdsa/key-generator/)'s pick: [`secp256k1`](https://std.neuromancer.sk/secg/secp256k1).
  - Pick a large $p$.
  <span v-if="$clicks==9"><br/>For `secp256k1`: $2^{256} - 2^{32} - 977$
  <br/>`0xfffffffffffffffffffffffffffffffffffffffffffffffffffffffefffffc2f`
  </span>
  - Pick the curve's $G$ base point. Pick well, avoid loops, i.e. with $n$ high.
  <span v-if="$clicks==10"><br/>For `secp256k1`:
  <br/>`0xfffffffffffffffffffffffffffffffffffffffffffffffffffffffefffffc2f` ← $p$
  <br/>`0xfffffffffffffffffffffffffffffffebaaedce6af48a03bbfd25e8cd0364141` ← $n$ 👍</span>
- PriKey generation:
  - A large number $d$ in the $\mathbb{F}_p$ field.
  - $1 \leq d \leq n-1 \pmod{p}$ for safety.

</v-clicks>

<!--
- [click] Let's review general attributes of curves
- [click] Large prime for safety.
- Natural numbers, but modulo, funny writing, but we know how to do it.
- Computers are good at it.
- [click] Formula
- [click] Curve property.
- Point _addition_ is this strange (tangent or line) + intersection + flip operation.
- I use this new symbol to avoid conflating with the regular +
- Addition is apt because it is associative. It follows that we have multiplication.
- [click] I use this new symbol to avoid conflating with the regular *.
- Crypto deals in very large numbers, for safety.
- Question: how to multiply efficiently without adding billions of times?
- [click] Do log(n) additions.
- [click] All this work is preserved with modulo p.
- We saw generic curve's properties. Move onto one curve for crypto.
- [click] When you see a curve with fancy name, that's a selection of values.
-->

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
