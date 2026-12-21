# Lesson 8 — Token standards (ERC-20 / ERC-721)

**Duration:** ~60 min · **Mode:** live-along, local Foundry

**Practice:** move the Lesson 5 `Escrow` from ETH to an ERC-20 in three steps, updating the Lesson 6 tests each time. Then reward backers with an ERC-721.

## Objective

Understand what an ERC is, what ERC-20 and ERC-721 standardise, and why a contract is not notified when it receives ERC-20 tokens. Build the Escrow on a stable token, then award one NFT per backer.

## Learning outcomes

Attendees can:

- Explain EIP vs ERC, and why a standard is an interface plus expected behaviour.
- Explain the six ERC-20 functions, decimals, and `approve` / `transferFrom`.
- Explain why "transfer then notify" is unsafe, and what a callback (ERC-1363, `safeTransferFrom`) fixes and costs.
- Use `SafeERC20` and the allowance pattern.
- Explain ERC-721 and compare ways to award a badge once per backer.
- Share one badge contract across many escrows: allowlist the minters and derive the id from escrow and backer.
- Use ERC-165 to check an interface, and explain why a self-declared answer cannot be trusted.

## Why tokens
Ether is volatile: a goal of `10 ether` is worth a different amount every week, so a campaign can close 30% down and leave the beneficiary short. We want a goal in something stable (USDC, DAI). But a token is not ETH: it is *another contract* tracking balances, with no `msg.value`. The Escrow has to talk to the token contract, which is what standards are for.
## Plan
1. What is an ERC (EIP vs ERC, standards you will meet, ERC-20, two ways to move tokens, decimals, don't roll your own).
2. Escrow step 1 (naive), with its failure mode: stolen credit.
3. Escrow step 2 (callback), and why not stop there.
4. Escrow step 3 (allowance), its tests, and the allowance pitfalls.
5. ERC-721: `BackerBadge`, `claimBadge`, two awards, options, many escrows, ERC-165.
Each step changes `Escrow.sol` **and** its tests.
## Escrow, step by step

| Step | Tokens come in via | Flaw |
| --- | --- | --- |
| 1. Naive | `transfer`, then `pledge()` using the balance difference | Credit can be front-run |
| 2. Callback | ERC-1363 `transferAndCall` → `onTransferReceived` | Needs a non-standard token, callback surface |
| 3. Allowance | `approve` + `transferFrom` via `SafeERC20` | Approval hygiene |

Steps 1 and 2 are shown on the slides only. Step 3 is the code in `code/src/`, with its tests in `code/test/`.

## Badge uniqueness options

Flag mapping, `balanceOf` check (broken by transfers), deterministic id `uint160(backer)`, soulbound, flag inside the NFT, reset the pledge before minting.

Id `uint160(backer)` works for one campaign only. The final code shares one `BackerBadge` across many escrows, so the id is `keccak256(abi.encode(escrow, backer))` and `campaignOf[id]` records the campaign.

## One badge, many escrows

1. Only owner-registered escrows may mint (`isEscrow`, set with `addEscrow`), replacing `Ownable` minting by a single escrow.
2. Having the badge ask the caller via ERC-165 at each `mint` is unsafe: a fake escrow answers `true` to everything.
3. Instead, `addEscrow` checks ERC-165 once at registration with `ERC165Checker`. It catches mistakes (an EOA, a wrong contract), not attackers.

## The code

Foundry project in [`code/`](./code/):

- [`src/Escrow.sol`](./code/src/Escrow.sol) and [`test/Escrow.t.sol`](./code/test/Escrow.t.sol) — final ERC-20 Escrow and tests.
- [`src/CampaignToken.sol`](./code/src/CampaignToken.sol) — capped ERC-20 standing in for a stablecoin.
- [`src/BackerBadge.sol`](./code/src/BackerBadge.sol) — ERC-721, id = hash of escrow and backer, escrow allowlist.
- [`src/BadgeEscrow.sol`](./code/src/BadgeEscrow.sol) and [`test/BadgeEscrow.t.sol`](./code/test/BadgeEscrow.t.sol) — Escrow with `claimBadge()`.
- [`src/IBadgeEscrow.sol`](./code/src/IBadgeEscrow.sol) — the interface the badge expects. `BackerBadge.addEscrow` checks it with ERC-165 (catches mistakes, not attackers: the allowlist still decides who can mint).

```bash
cd code
forge install OpenZeppelin/openzeppelin-contracts foundry-rs/forge-std
forge test -vvv     # 26 tests: 13 in Escrow.t.sol, 13 in BadgeEscrow.t.sol
```

`refund()` now also requires the goal not to be reached, so a funded campaign cannot be refunded after a badge was claimed.

## Hands-on
1. Find a stablecoin token to use on Sepolia.
2. Find a stablecoin faucet on Sepolia.
3. Deploy the Escrow on Sepolia.
4. Back your neighbour's escrow.
## Take-home
1. Run `forge test` in `code/`.
2. For each test, name the step that introduced it.
3. Add a **minimum pledge** to `claimBadge`. Write the test first.

Stretch: implement option D (soulbound) and see which tests change; add `removeEscrow` to `BackerBadge` and consider what happens to badges already minted. Next lesson: deploy scripts, verification, and key safety.
## Common pitfalls

- Forgetting `decimals` scaling.
- Assuming a contract is notified of an ERC-20 transfer.
- Skipping the `msg.sender == token` check in a callback.
- Infinite approvals.
- Using `balanceOf` to enforce one badge per backer.
- Trusting ERC-165 as proof: a contract grades its own homework.
- Approve race (set to 0 first, or use `permit`) and fee-on-transfer tokens.
- Sybil wallets: one address is not one person. A minimum pledge raises the cost.
- `_safeMint` adds a callback to the backer (we use `_mint`).
