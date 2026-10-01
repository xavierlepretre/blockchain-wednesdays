---
theme: default
title: "Lesson 11 — Capstone, ecosystem & what's next"
info: |
  In-person Ethereum & Solidity course.
  Lesson 11: finish the capstone, tour the wider ecosystem, and map the road ahead.
class: text-center
transition: slide-left
mdc: true
---

# Capstone & the wider world

### Finish your dApp, then zoom out

Lesson 11 · Ethereum & Solidity for developers

---

## Where you started, 10 lessons ago

- "What even is a blockchain?"

## Where you are now

- Wrote, tested, secured, deployed, and **verified** a contract
- Built a front-end that reads, writes, and reacts to events
- **You shipped a dApp.**

---

## First half: capstone

Bring your pieces together into one coherent app:

- A contract (your `Escrow`, or `CampaignToken` + a guarded action)
- A test suite (happy paths **and** reverts)
- A verified Sepolia deployment
- A minimal viem front-end

We circulate and help. Then: short demos.

---

## The stack, end to end

```mermaid
flowchart TD
  UI[viem SPA] --> W[Wallet]
  UI --> RPC[RPC node]
  W --> C[Your contract]
  RPC --> C
  C --> EVM[EVM]
  EVM --> L1[(Ethereum L1)]
  L1 -. cheaper execution .-> L2[(Rollups / L2)]
  C -. real-world data .-> OR[Oracles]
```

Every box maps to a lesson you've done — plus two you haven't.

---

## Ecosystem: Layer 2 & rollups

L1 is secure but slow and expensive.

- **Rollups** (Optimism, Arbitrum, Base, zkSync…) execute off-chain, post proofs
  or data back to L1.
- Same Solidity, same tools, **much lower fees**.
- Most new apps deploy to an L2. Your Foundry/viem skills carry over unchanged.

---

## Ecosystem: oracles

The EVM can't see the outside world (determinism, Lesson 2).

- **Oracles** (e.g. Chainlink) bring off-chain data on-chain: prices, randomness,
  events.
- Treat oracle data as **untrusted input** — manipulation is a real attack class
  (recall Lesson 7).

---

## Ecosystem: upgradeability (briefly)

Code is immutable — but you can put logic behind a **proxy** and swap it.

- Powerful, and **dangerous**: storage layout rules, admin-key risk.
- Prefer immutable + well-tested when you can.
- If you must upgrade: use audited patterns (OpenZeppelin proxies), never invent
  your own.

---

## Responsibility

You can now deploy code that moves other people's money.

- **Immutable bugs are permanent.** Test and audit before real value.
- Be honest about risk with users.
- Think about who gets hurt if it fails — and design so they don't.

---

## What's next — a roadmap

- **Deepen Solidity:** patterns, gas optimization, invariant/fuzz testing.
- **Security:** `slither`, Ekubo/Damn-Vulnerable-DeFi style challenges, audits.
- **Standards:** ERC-4626 vaults, ERC-1155, account abstraction (ERC-4337).
- **Scaling:** deploy to an L2; learn its bridge model.
- **Read real code:** OpenZeppelin, Uniswap, Aave — well-audited and public.

---
layout: center
---

## Demo time

Show us what you built.

Then go build the next one. 🚀
