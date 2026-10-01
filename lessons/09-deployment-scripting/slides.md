---
theme: default
title: "Lesson 9 — Deployment and scripting"
info: |
  In-person Ethereum & Solidity course.
  Lesson 9: forge script, key safety, verification, and live cast interaction.
class: text-center
transition: slide-left
mdc: true
---

# Deployment & scripting

### From your machine to a public chain

Lesson 9 · Ethereum & Solidity for developers

---

## Local vs public

| | anvil (local) | Sepolia (public) |
| - | ------------- | ---------------- |
| Speed | instant | ~12s blocks |
| Cost | free | test ETH + gas |
| Persistence | resets | permanent |
| Audience | you | everyone |

Same commands, higher stakes. Mistakes on a public chain are permanent.

---

## Deploy scripts > one-off commands

`forge create` is fine for a toy. Real deploys are **scripts**:

- repeatable and reviewable (it's just Solidity)
- take constructor args from the environment
- can deploy several contracts + wire them together

---

## A deploy script

```solidity
contract DeployEscrow is Script {
    function run() external returns (Escrow escrow) {
        uint256 goal = vm.envOr("ESCROW_GOAL", uint256(10 ether));
        vm.startBroadcast();
        escrow = new Escrow(goal);
        vm.stopBroadcast();
        console2.log("Escrow at:", address(escrow));
    }
}
```

Everything between `startBroadcast`/`stopBroadcast` becomes real transactions.

---

## Key safety — the important slide

<div class="text-red-400 text-xl mt-4">

Never commit a private key. Never paste a real key into a terminal history.

</div>

Prefer an **encrypted keystore**:

```bash
cast wallet import deployer --interactive   # once
forge script ... --account deployer         # no plaintext key
```

Put `.env` in `.gitignore`. Use a **test-only** wallet for the course.

---

## Deploy + verify on Sepolia

```bash
forge script script/DeployEscrow.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --account deployer \
  --broadcast \
  --verify --etherscan-api-key $ETHERSCAN_API_KEY
```

`--verify` uploads your source so the explorer shows **readable code**, not just
bytecode. Trust for your users.

---

## The flow

```mermaid
flowchart LR
  W[Write script] --> D[Dry run on anvil]
  D --> B[--broadcast to Sepolia]
  B --> V[--verify on Etherscan]
  V --> C[cast: read & write live contract]
```

---

## Talk to the live contract

```bash
cast call <ESCROW> "goal()(uint256)" --rpc-url $SEPOLIA_RPC_URL
cast send <ESCROW> "pledge()" --value 0.01ether \
  --account deployer --rpc-url $SEPOLIA_RPC_URL
```

Same `call`/`send` split from Lesson 4 — now against a public address.

---
layout: center
---

## Hands-on / take-home

Deploy your `Escrow` (or `CampaignToken`) to **Sepolia** with a script,
**verify** it, and read its state with `cast`.

Bring the **deployed address** to Lesson 10 —
we build a UI on top of it.
