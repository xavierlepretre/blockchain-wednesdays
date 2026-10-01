# Lesson 11 — Capstone, ecosystem & what's next

**Duration:** ~60 min · **Mode:** guided capstone + tour
**Practice:** finalize and demo an end-to-end dApp.

## Objective

Consolidate everything into a small **capstone** each attendee can demo, then
give the full-stack-literacy overview that the strongest attendees are ready
for: the wider ecosystem (L2s/rollups, oracles, upgradeability), the
responsibility that comes with deploying immutable code, and a concrete roadmap
for continued learning.

## Learning outcomes

Attendees can:

- Assemble contract + tests + verified deployment + front-end into one working
  dApp.
- Explain, at a high level, what rollups/L2s, oracles, and upgradeable proxies
  are and when to reach for them.
- Articulate the ethical weight of shipping immutable, money-handling code.
- Name concrete next steps to keep growing.

## Concept-before-tool

No new tool. This lesson is synthesis and horizon-expansion. Each ecosystem
concept is introduced by the limitation it addresses (L2 ← L1 cost; oracles ←
the EVM's isolation; proxies ← immutability), tying directly back to earlier
lessons.

## Timing

| Time    | Segment | Notes |
| ------- | ------- | ----- |
| 0:00–0:03 | How far you've come | From "what is a blockchain" to a shipped dApp. |
| 0:03–0:28 | Capstone build | Guided work time; instructors circulate. |
| 0:28–0:38 | The stack, end to end | The full diagram; every box maps to a lesson. |
| 0:38–0:46 | Ecosystem tour | L2s/rollups, oracles, upgradeability — high level. |
| 0:46–0:51 | Responsibility | Immutable, money-handling code; who gets hurt. |
| 0:51–0:56 | Roadmap | Where to go next; read real code. |
| 0:56–1:00 | Demos & wrap | A few quick attendee demos. |

## Capstone brief

Combine the course's pieces into one coherent app. A good baseline:

- **Contract:** the `Escrow` (or `CampaignToken` + a guarded action), applying
  the security habits from Lesson 7 (checks-effects-interactions, pull-over-push).
- **Tests:** happy paths **and** revert paths (Lesson 6).
- **Deployment:** verified on Sepolia via a `forge script` (Lesson 9).
- **Front-end:** the minimal viem SPA reading, writing, and reacting to events
  (Lesson 10).

Strong attendees can extend: add the NFT badge, a withdrawal flow, or a live
event feed.

## Talking points

- **The stack maps to the course.** Walk the diagram: SPA (L9) → wallet/RPC (L9)
  → contract (L2–L8) → EVM (L1) → Ethereum, with L2 and oracles as the two new
  boxes. This is the "full-stack literacy" payoff.
- **L2s / rollups.** L1 is secure but slow and costly. Rollups (Optimism,
  Arbitrum, Base, zkSync) execute off-chain and settle to L1, giving much lower
  fees. Crucially: *same Solidity, same Foundry/viem tooling* — their skills
  transfer directly. Most new apps launch on an L2.
- **Oracles.** The EVM is deterministic and isolated (Lesson 2), so it can't see
  prices, randomness, or off-chain events. Oracles (e.g. Chainlink) bridge that.
  Stress: oracle data is untrusted input and price manipulation is a real attack
  class (Lesson 7).
- **Upgradeability.** Immutability is a feature, but proxies let you swap logic.
  Powerful and dangerous — storage-layout rules and admin-key risk. Prefer
  immutable when possible; if upgrading, use audited proxy patterns
  (OpenZeppelin), never home-grown. This adapts the online course's "upgradeable
  contract" module to a high-level treatment.
- **Ethics / responsibility.** Adapt the online course's ethics module: you can
  now deploy code that moves other people's money, permanently. Test, audit, be
  honest about risk, and design for the people who'd be hurt if it fails.
- **Roadmap.** Deeper Solidity and gas work; security tooling (`slither`,
  vulnerable-DeFi-style challenges, audits); more standards (ERC-4626, ERC-1155,
  account abstraction / ERC-4337); scaling to an L2; and reading real, audited
  code (OpenZeppelin, Uniswap, Aave).

## The stack (also in slides)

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

## Hands-on

Attendees finalize their capstone and, if time allows, present a 60–90 second
demo: connect wallet, trigger the on-chain action, show the UI update.

## Wrap-up

Everyone leaves with a working end-to-end dApp and a map of where to go next. The
strongest attendees leave with literacy across the whole stack.

## Success check

Each attendee (or team) demonstrates a working end-to-end dApp; the closing
recap maps every lesson onto the full stack.
