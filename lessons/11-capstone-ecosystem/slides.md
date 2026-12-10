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

<!--
- Last lesson. Two halves: we build, then we look around.
- First half is hands-on. Second half is a tour, no code.
-->

---

# Recap

Ten lessons later

<v-clicks>

- **Then** — "What even is a blockchain?" 🤔
- **The bricks** — hashes, keys, signatures, Merkle trees and the P2P network
- **Hands-on** — set up a wallet and sent your first transaction
- **Smart contract** — wrote, tested, secured, deployed, and verified a contract
- **Front-end** — reads, writes, reacts to events
- **Result** — you shipped a dApp 🚀

</v-clicks>

<!--
- Ask the room: what did you think a blockchain was in Lesson 1?
- [click] Let people shout their old answers. Keep it light.
- [click] Lesson 1: the building blocks. Hashes, keys, signatures, Merkle trees, P2P.
- [click] Lesson 2: wallet creation and sending a transaction.
- [click] Contract side: Solidity, Foundry tests, security, Sepolia, Etherscan verification.
- [click] Front-end side: viem, wallet, events.
- [click] Not a toy. It is on a public chain, anyone can call it.
-->

---

# Capstone

Bring the pieces together

<v-clicks>

- **Contract** — your `Escrow`, or `CampaignToken` + a guarded action
- **Tests** — happy paths **and** reverts
- **Deployment** — verified on Sepolia
- **Front-end** — minimal viem app
- **Demo** — short, at the end

</v-clicks>

<!--
- We circulate and help. Shout if stuck.
- [click] Pick one contract. Do not start a new one today.
- [click] Reverts matter as much as happy paths. What if `goal == 0`?
- [click] Verified means readable on Etherscan. Check it before demoing.
- [click] Minimal. Connect, read, write, show an event.
- [click] Two to three minutes each. Adjust to the number of people.
-->

---

# The stack, end to end

Every box is a lesson

```mermaid  {scale: 0.7}
flowchart LR
  UI[viem app] --> W[Wallet]
  UI --> RPC[RPC node]
  W --> C[Your contract]
  RPC --> C
  C --> EVM[EVM]
  EVM --> L1[(Ethereum L1)]
  L1 <-. cheaper execution .-> L2[(Rollups / L2)]
  OR[Oracles] -. real-world data .-> C
```

<v-click>

Two boxes you haven't done: **L2** and **oracles**.

</v-click>

<!--
- Trace a click in the UI down to L1. Ask the room to name the lesson for each box.
- Wallet signs, RPC node reads and relays.
- [click] Dotted lines are today's tour.
-->

---
layout: section
---

# Ecosystem

Beyond your contract

---

# What makes a system good?

Properties to judge any chain, L2 or app

<v-clicks>

- **Data availability** — can anyone fetch the data needed to verify state? 📦
- **Liveness** — does the system keep accepting and processing transactions?
- **Consistency** — do all nodes agree on one history? (finality)
- **Scalability** — how many transactions per second, at what cost?

</v-clicks>

<!--
- These are the questions to ask about any design, including your own.
- [click] Data availability: if the data is hidden, nobody can check the state or exit. Rollups post data to L1 for this reason.
- [click] Liveness: the chain keeps moving. A halted chain or a down sequencer means no transactions.
- [click] Consistency: everyone sees the same ledger. Reorgs and finality are the weak spot. L2 soft confirmation vs L1 finality.
- [click] Scalability: throughput and fees. More throughput usually costs something below.
-->

---

# Who is in control?

Properties about power, not performance

<v-clicks>

- **Censorship resistance** — can anyone block your transaction? 🚫
- **Decentralisation** — how many independent parties run and validate it? Who holds the keys?
- **Incentive alignment** — does honest behaviour pay more than cheating? 💰

</v-clicks>
<div class="mt-6 text-red-500">

Which of these would you give up for cheaper fees?

</div>

<!--
- [click] Censorship resistance: a single sequencer or builder can refuse your transaction. Ask: is there a forced-inclusion path through L1?
- [click] Decentralisation: count validators, sequencers, multisig signers, upgrade keys. Link to the Upgradeability slide.
- [click] Incentive alignment: staking and slashing, fees, MEV. Recall the Escrow: who gains by cheating?
- Let the room argue. Most designs trade one property for another.
-->

---

# Trade-offs in practice

Every design gives something up
| Property | L1 | Typical rollup |
| --- | --- | --- |
| Data availability | On-chain | Posted to L1 |
| Liveness | Thousands of validators | Often one sequencer |
| Consistency | Finality in minutes | Fast soft confirmation, slower L1 finality |
| Scalability | Limited | Much higher |
| Censorship resistance | Strong | Relies on forced inclusion via L1 |
| Decentralisation | High | Varies, often centralised operators |
| Incentives | Staking and fees | Fees, plus fraud or validity proofs |

<!--
- Generalisation, details vary per rollup and change over time. Check the L2BEAT-style risk pages before trusting one.
- Scalability is bought with weaker liveness and decentralisation, secured back by L1.
- Use this table as a checklist for the capstone: where does your app sit on each row?
-->

---

# Layer 2 & rollups

L1 is secure. Slow and expensive too.

<v-clicks>

- **Rollups** — Optimism, Arbitrum, Base, zkSync… execute off-chain, post data or proofs back to L1
- **Same Solidity** — same tools, same `forge`, same viem
- **Fees** — much lower ⛽
- **Where new apps go** — many deploy to an L2

</v-clicks>

<!--
- Remember gas from the early lessons. Congestion? → price ↗.
- [click] Rollup = run elsewhere, settle on L1. Security comes from L1.
- [click] Your skills carry over. Change the RPC URL and chain ID.
- [click] I won't quote fee numbers, they move. Check a block explorer today.
- [click] Trade-offs exist: bridges, withdrawal delays, different finality. Roadmap slide has it.
-->

---

# Oracles

The EVM can't see the outside world

<v-clicks>

- **Why** — determinism (→ Lesson 2). Every node must get the same result
- **Oracle** — brings off-chain data on-chain: prices, randomness, events. E.g. [Chainlink](https://chain.link)
- **Catch** — oracle data is **untrusted input**
- **Attack** — price manipulation (→ Lesson 7)

</v-clicks>

<div class="mt-6 text-red-500">

Who feeds the oracle? **Who checks them?**

</div>

<!--
- Ask: why can't a contract just call a weather API?
- [click] Nodes re-execute. A web call could return a different answer each time.
- [click] Oracle = someone posts the data in a transaction.
- [click] Treat it like user input. Validate, bound, don't trust a single spot price.
- [click] Recall the Lesson 7 attack class. Same mindset.
-->

---

# Upgradeability

Briefly

<v-clicks>

- **Code is immutable** — but logic can sit behind a **proxy** and be swapped
- **Powerful** — fix bugs after deploy
- **Dangerous** — storage layout rules, admin-key risk 🙅
- **Default** — immutable + well tested
- **If you must** — audited patterns (OpenZeppelin proxies). ~~Invent your own~~

</v-clicks>

<!--
- Genius idea, or bad idea? Let the room argue.
- [click] Proxy holds the storage, points at an implementation. Swap the pointer.
- [click] Good: bugs are fixable.
- [click] Bad: whoever holds the key can change the rules. Users must trust them. Storage slots must line up between versions.
- [click] Less moving parts, less to break.
- [click] Do not write this yourself. Not in a capstone.
-->

---

# Responsibility

You now deploy code that moves other people's money

<v-clicks>

- **Immutable bugs are permanent** — test and audit before real value 💍
- **Be honest** — tell users the risk
- **Think of the loser** — who gets hurt if it fails? Design so they don't

</v-clicks>

<!--
- Slow down here. No joke slide.
- [click] On-chain bugs are forever. Lesson 7 examples.
- [click] No guarantees you can't keep. Say "unaudited" when it is.
- [click] Ask the room: who is the loser in your capstone? What happens to their funds?
-->

---

# MEV

Maximal Extractable Value. Who orders the block?

<v-clicks>

- **Public mempool** — pending transactions are visible before they land
- **Ordering is power** — builders pick which transactions go in, and in what order
- **Front-running** — copy your trade, pay more gas, land first (→ Lesson 7)
- **Sandwich** — buy before your swap, sell after. Your price ↘ 🥪
- **Defences** — tight slippage, private relays ([Flashbots](https://docs.flashbots.net)), commit-reveal, dark pools

</v-clicks>

<!--
- Ask: if everyone can see your transaction before it lands, what could go wrong?
- [click] The mempool is public. Bots watch it all day, every transaction.
- [click] Whoever orders the block can profit from the order. That profit is MEV.
- [click] Same idea as the front-running we saw in Lesson 7. Here it's an industry.
- [click] Bot buys first, price goes up. Your swap fills at the worse price. Bot sells right after. You pay the difference.
- [click] Set tight slippage. Send sensitive transactions privately. Design contracts so ordering does not matter. Commit-reveal is the pattern for that.
- Link back to the capstone: does ordering matter in yours?
-->

---

# What's next

A roadmap

<v-clicks>

- **Deepen Solidity** — patterns, gas optimisation, invariant and fuzz testing
- **Security** — `slither`, [Damn Vulnerable DeFi](https://www.damnvulnerabledefi.xyz), [Ethernaut](https://ethernaut.openzeppelin.com), audit write-ups
- **Standards** — ERC-4626 vaults, ERC-1155, account abstraction (ERC-4337)
- **Scaling** — deploy to an L2, learn its bridge model
- **Read real code** — OpenZeppelin, Uniswap, Aave. Public and audited

</v-clicks>

<!--
- Pick one. Do not try all five.
- [click] Foundry already has fuzzing. Invariants are the next step.
- [click] Security challenges are the fastest way to learn how things break.
- [click] ERC-4626 is a good one: you know ERC-20 and vault logic already.
- [click] Redeploy your capstone on an L2. Cheap and instructive.
- [click] Reading is the best free course.
-->

---
layout: center
---

## Take-home

Demo time. Show us what you built.

<v-clicks>

1. Pick **one** item from the roadmap
2. Apply it to your capstone
3. Share the repo or Sepolia address with the group

</v-clicks>

Then go build the next one 🚀

<!--
- Demos first. Short, live, on Sepolia.
- Ask each person: what broke? What would you change first?
- Close the course. Thank everyone.
- Take-home is optional, but keep in touch: share what you build.
-->
