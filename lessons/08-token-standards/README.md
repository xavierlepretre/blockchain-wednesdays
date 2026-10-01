# Lesson 8 — Token standards (ERC-20 / ERC-721)

**Duration:** ~60 min · **Mode:** live-along, local Foundry
**Practice:** deploy an ERC-20 to anvil, mint, transfer, inspect via `cast`.

## Objective

Understand what a token *standard* is and why standards are what make Ethereum
composable. Implement a real, standard-compliant ERC-20 by inheriting
OpenZeppelin's audited base, and preview ERC-721 (NFTs) with the same approach.

## Learning outcomes

Attendees can:

- Explain the ERC-20 interface and why compliance = instant ecosystem support.
- Build a token by inheriting OpenZeppelin, adding only their own policy.
- Explain the `approve` / `transferFrom` allowance pattern.
- Recognise ERC-721 as the "unique instead of fungible" variant.

## Concept-before-tool

OpenZeppelin was introduced in Lesson 7 as "audited building blocks." Here it
becomes central. Frame the concept first: *"A standard is a shared interface. If
your contract implements the ERC-20 functions correctly, every wallet, exchange,
and dApp already knows how to use it — you inherit an ecosystem."* Only then open
the OpenZeppelin `ERC20` source and inherit it.

## Timing

| Time    | Segment | Notes |
| ------- | ------- | ----- |
| 0:00–0:08 | Why standards | Interfaces as social contracts; composability = Lego. |
| 0:08–0:16 | The ERC-20 interface | The six functions + two events; what each guarantees. |
| 0:16–0:22 | Don't roll your own | Historical bugs; inherit OpenZeppelin (ties to Lesson 7). |
| 0:22–0:34 | Build `CampaignToken` | Inherit `ERC20` + `Ownable`; add cap + `mint`. Deploy to anvil. |
| 0:34–0:42 | Interact via `cast` | `mint`, `balanceOf`, `transfer`; import into MetaMask. |
| 0:42–0:50 | approve / transferFrom | The allowance pattern behind DEXes and staking. |
| 0:50–0:57 | ERC-721 preview | `BackerBadge`: unique ids, `_safeMint`. |
| 0:57–1:00 | Take-home | |

## Talking points

- **Standard = interface + expected behaviour.** ERC-20 is `totalSupply`,
  `balanceOf`, `transfer`, `approve`, `transferFrom`, `allowance`, plus the
  `Transfer`/`Approval` events. Implement them faithfully and everything
  "just works."
- **Inheritance over reimplementation.** `contract CampaignToken is ERC20,
  Ownable` gives you the whole spec; you add only policy (a supply cap,
  owner-only minting). This is the online course's "standardised contracts"
  idea, modernised.
- **Decimals.** ERC-20 amounts are integers scaled by `decimals()` (18 by
  default). `1000e18` is a thousand whole tokens. A classic beginner trip-up.
- **approve / transferFrom.** A user `approve`s a spender for an allowance; the
  spender later `transferFrom`s within it. This two-step is how a DEX or staking
  contract pulls your tokens. Mention the approve-race footgun and `Permit`
  (EIP-2612) as further reading.
- **ERC-721.** Same standards philosophy, but each token is a unique id with a
  single owner. `_safeMint` checks the recipient can receive NFTs.
- **Wallets already understand it.** Importing the token address into MetaMask
  shows a balance with no extra work — the payoff of standards, made tangible.

## The code

Foundry project in [`code/`](./code/) with OpenZeppelin installed:

- [`src/CampaignToken.sol`](./code/src/CampaignToken.sol) — capped, mintable ERC-20.
- [`src/BackerBadge.sol`](./code/src/BackerBadge.sol) — ERC-721 preview.

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge build
```

## Allowance flow (also in slides)

```mermaid
sequenceDiagram
  participant U as User
  participant T as Token
  participant D as DApp / spender
  U->>T: approve(D, 100)
  U->>D: request an action
  D->>T: transferFrom(U, D, 100)
  T-->>D: ok if allowance sufficient
```

## Hands-on

Deploy `CampaignToken` to anvil, `mint` to two accounts, `transfer` between them,
and read balances with `cast`. Import the token into MetaMask to see it appear.

## Take-home

Deploy `CampaignToken` to Sepolia, mint yourself some, and import it into
MetaMask. Stretch: deploy `BackerBadge`, mint one to yourself, and view the NFT
in a wallet or explorer.

## Common pitfalls

- Forgetting `decimals` scaling (sending `100` instead of `100e18`).
- Assuming `transfer` moves someone else's tokens — that needs `transferFrom` +
  allowance.
- Reimplementing ERC-20 by hand and introducing a subtle bug.

## Success check

A working, standard-compliant token that a wallet recognises and can transfer.
