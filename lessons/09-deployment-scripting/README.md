# Lesson 9 — Deployment and scripting

**Duration:** ~60 min · **Mode:** live-along, local Foundry → Sepolia
**Practice:** deploy + verify the running contract on Sepolia; interact via `cast`.

## Objective

Go from a local chain to a public one, the right way. Cover repeatable
deployment scripts (`forge script`), safe key management, constructor args,
source verification on the explorer, and interacting with a live contract via
`cast`. This produces the deployed address the Lesson 10 front-end will target.

## Learning outcomes

Attendees can:

- Place a testnet in the anvil → Sepolia → mainnet ladder (dev, staging, prod) and say what changes between steps: RPC URL, keys, env vars.
- Write a `forge script` deploy that reads config from the environment, per chain (`NAME_<chainid>` → `NAME` → default).
- Pick the token per network: a fresh `CampaignToken` on anvil, an existing token address everywhere else.
- Dry-run a script without `--broadcast`, and explain what it simulates.
- Manage keys safely (encrypted keystore, `.env` in `.gitignore`, test wallet, hardware wallet for real funds).
- Say what to commit and what not to (`.env`, keystores, `broadcast/*/31337/`, `cache/`, `out/`).
- Deploy to Sepolia with `--broadcast` and verify source with `--verify`.
- Read and write a live contract with `cast`, including `approve` on the token before `pledge` on the escrow.

## Concept-before-tool

The new tool is `forge script` (plus `cast wallet` for keystores). Frame it
first: *"A deployment is just a transaction that carries bytecode. A deploy
script is Solidity that sends those transactions — repeatable, reviewable, and
able to wire multiple contracts together. `vm.startBroadcast()` marks the calls
that become real transactions."* Then show the script.

## Timing
| Time    | Segment | Notes |
| ------- | ------- | ----- |
| 0:00–0:04 | Where we left the Escrow | Lesson 8's ERC-20 version: `approve` then `pledge(amount)`; constructor takes token, goal, deadline. Tests pass on a chain that lives for one run. Who else can use it? |
| 0:04–0:10 | Local vs public, staging vs prod | anvil vs Sepolia: speed, cost, persistence, audience. Dev, staging, prod ladder; same script at each step, only RPC URL, keys and env vars change. |
| 0:10–0:14 | Why scripts | Over one-off `forge create`: repeatable, reviewable, wires several contracts. |
| 0:14–0:24 | The deploy script | `run()`, `vm.envOr`, `startBroadcast`/`stopBroadcast`, token first then escrow, `console2.log` the addresses. |
| 0:24–0:32 | Per-network config and token | `block.chainid`, `_config` helper, `ESCROW_GOAL_<chainid>`. Token: deploy on 31337, `vm.envAddress("TOKEN_<chainid>")` elsewhere. |
| 0:32–0:37 | Dry run | Run without `--broadcast` (simulation), then with it on anvil. |
| 0:37–0:44 | Key safety | Keystore via `cast wallet import`; `.env`/`.gitignore`; test wallet; `--ledger` / `--trezor`. |
| 0:44–0:50 | Deploy + verify, flow, what goes in Git | `--broadcast --verify` to Sepolia, `run-latest.json`; commit the recipe, not the secrets. |
| 0:50–0:57 | Interact live | `cast call` / `cast send` against the Sepolia addresses: `approve` on the token, then `pledge`. |
| 0:57–1:00 | Recap + take-home | |
## Talking points

- **A deploy is a transaction.** Same model as Lesson 3's Remix deploy, now
  scripted. `forge create` is fine for a toy; scripts are how real projects ship.
- **`vm.startBroadcast()` / `stopBroadcast()`.** Only calls between them are
  broadcast (when `--broadcast` is passed). Outside, the script just simulates.
- **Staging vs prod.** Dev (anvil), staging (a public testnet with worthless coins; Sepolia is ours), prod (mainnet, real users, no undo). Each step catches a different class of mistake. Never reuse a testnet key on mainnet, and keep separate keys per environment. Testnets get deprecated (Goerli is gone), so check Sepolia before the course.
- **Constructor args from env.** `ESCROW_GOAL` and `ESCROW_DAYS` (deadline = now + days) keep
  config out of code. A `_config` helper looks up `ESCROW_GOAL_<chainid>` first (anvil 31337, Sepolia 11155111),
  then `ESCROW_GOAL`, then the default, so the same script works on every network.
- **Token per network.** On anvil nothing exists, so the script deploys a `CampaignToken`. Elsewhere the token already lives on chain (open-minting testnet tokens on Sepolia, the real one on mainnet), so its address is a parameter (`TOKEN_<chainid>`). `vm.envAddress` has no default on purpose: a loud failure beats a silent wrong token. Check the address on the explorer before broadcasting.
- **Dry run first.** Without `--broadcast` Forge only simulates and prints the return values. A classic mistake is a script that "worked" and deployed nothing.
- **Key safety (dwell here).** Never commit keys; never hard-code them. Prefer
  an **encrypted keystore** (`cast wallet import deployer --interactive`) and
  deploy with `--account deployer`, so no plaintext key touches disk or shell
  history. `.env` goes in `.gitignore`. Use a **test-only** wallet for the course.
  This reinforces the security mindset from Lesson 7.
- **What goes in Git.** Commit `src/`, `test/`, `script/`, `foundry.toml`, `remappings.txt`, `.env.example` (empty or demo values), `.gitignore`, and final testnet/mainnet addresses. Don't commit `.env`, keystores or keys, `broadcast/*/31337/` (anvil runs), `cache/` or `out/`. A leaked key stays in history: rotate it. `lib/` is a submodule reference.
- **Verification.** `--verify` uploads source to the explorer so users see
  readable code and an interactable "Read/Write Contract" UI, not raw bytecode.
- **Testnet vs mainnet.** Same tooling; mainnet costs real money and mistakes are
  permanent. Gas, nonce, and confirmation times are real considerations now.

## The code
Foundry project in [`code/`](./code/), a copy of the Lesson 8 project plus a deploy script:
- [`script/DeployEscrow.s.sol`](./code/script/DeployEscrow.s.sol) — the deploy script.
- [`.env.example`](./code/.env.example) — the config template (copy to `.env`,
  never commit the real one).
- `src/` — `Escrow.sol` and `CampaignToken.sol` (ERC-20 pledges) from Lesson 8.

Environment variables (see `.env.example`): `SEPOLIA_RPC_URL`, `ETHERSCAN_API_KEY`,
`ESCROW_GOAL[_<chainid>]`, `ESCROW_DAYS[_<chainid>]`, and `TOKEN_<chainid>` (for
example `TOKEN_11155111`). On anvil (31337) the script deploys a fresh
`CampaignToken` and ignores `TOKEN_31337`. On every other chain `TOKEN_<chainid>`
is required: the script reverts if it is missing.
## The flow (also in slides)

```mermaid
flowchart LR
  W[Write deploy script] --> D[Dry run on anvil]
  D --> B[--broadcast to Sepolia]
  B --> V[--verify on Etherscan]
  V --> C[cast: read & write the live contract]
```

## Commands

```bash
# dry run against a local chain
anvil
forge script script/DeployEscrow.s.sol --rpc-url http://127.0.0.1:8545

# create a keystore account once
cast wallet import deployer --interactive

# deploy + verify on Sepolia
forge script script/DeployEscrow.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --account deployer --broadcast \
  --verify --etherscan-api-key $ETHERSCAN_API_KEY

# hardware wallet instead of a keystore: --ledger or --trezor
# interact with the live contract
cast call <ESCROW> "goal()(uint256)" --rpc-url $SEPOLIA_RPC_URL
cast send <TOKEN> "approve(address,uint256)" <ESCROW> 10ether --account deployer --rpc-url $SEPOLIA_RPC_URL
cast send <ESCROW> "pledge(uint256)" 10ether --account deployer --rpc-url $SEPOLIA_RPC_URL
```

## Hands-on / take-home
1. Write `script/DeployEscrow.s.sol` in the Lesson 8 project.
2. Dry run on anvil.
3. Deploy to **Sepolia** and **verify** both contracts (token and escrow) where you deploy them.
4. `approve` the escrow on the token, `pledge` with `cast`, then read `totalPledged()`.

**Bring the deployed Escrow address to Lesson 10** — the front-end builds directly on it.
## Common pitfalls

- Committing `.env` or a private key (add to `.gitignore` first).
- Missing `--broadcast` (script simulates but deploys nothing).
- Verification failing due to a compiler-version/optimizer mismatch — match
  `foundry.toml` to what you deployed.
- Using a real-funds wallet instead of a throwaway.
- Calling `pledge` before `approve`: the pledge reverts. Also, `approve` targets the token, not the escrow.
- Pledging without tokens: mint yourself some first (open-minting testnet token, or `mint` on your own `CampaignToken`).
- Relying on a default token address on mainnet; fail loudly instead.

## Success check

A **verified** contract on Sepolia's explorer with readable source, interacted
with from the CLI.
