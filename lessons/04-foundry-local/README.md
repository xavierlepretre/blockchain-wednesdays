# Lesson 4 — Going local with Foundry

**Duration:** ~60 min · **Mode:** live-along on local machines (setup gate)
**Practice:** port the `Counter` into a Foundry project and deploy to `anvil`.

## Objective

Leave the browser. Introduce the local toolchain conceptually — a compiler, a
local node, and a CLI — then set up Foundry and reproduce Lesson 3 locally.

## Learning outcomes

Attendees can:

- Explain what `forge`, `cast`, and `anvil` each do.
- Scaffold a project with `forge init` and understand its layout.
- Compile with `forge build` and run a local chain with `anvil`.
- Deploy to `anvil` and call the contract with `cast`.
- Inspect what happened with `cast code`, `cast block`, `cast tx`, `cast receipt`, and `cast balance`, and compute the real cost of a transaction.
- Explain the function selector and calldata (`cast keccak256`, `cast calldata`, `cast 4byte`, `cast decode-abi`) and read raw storage with `cast storage`.
- Explain why a transaction does not return the new counter value, why re-reading after the tx is racy, and how an event (`emit`) fixes it.
- Read a log (topics vs data, `indexed`) in a receipt and with `cast logs`.

## Concept-before-tool

Introduce the three Foundry tools as concepts first:

- **`anvil`** — a local Ethereum node. "Your own private chain that resets when
  you stop it. Fast, free, and disposable."
- **`forge`** — build & test. "Compiler + test runner + deployer."
- **`cast`** — the CLI to talk to any chain. "curl for Ethereum."

Only then run them.

## Setup gate

> This lesson requires the [`PREREQS.md`](../PREREQS.md) setup. Open the room 15
> minutes early for troubleshooting. Anyone whose local install fails uses the
> **Codespaces fallback** so the room isn't blocked.

## Timing
| Time    | Segment | Notes |
| ------- | ------- | ----- |
| 0:00–0:05 | Why leave Remix? | Version control, automated tests, repeatable deploys, speed. |
| 0:05–0:10 | The three tools (concept) | anvil / forge / cast, before touching them. |
| 0:10–0:18 | Project layout, build | `src/`, `lib/`, `test/`, `script/`, `out/`, `foundry.toml`. `forge init`, drop in `Counter.sol`, `forge build` (ABI + bytecode in `out/`). |
| 0:18–0:23 | A local chain | Start `anvil`: 10 funded accounts and keys, the test mnemonic, chain id `31337`, `127.0.0.1:8545`. Save `senderAddr` / `senderPriK`. |
| 0:23–0:28 | Compile & deploy | `forge create src/Counter.sol:Counter ... --broadcast`. Save `counterInstance` and `deployTxHash`. |
| 0:28–0:38 | Poke around the deployment | `cast code`, `cast block`, `cast tx` (empty `to` = deployment), `cast receipt` (contract address, effective gas price, cost in wei), `cast balance`. |
| 0:38–0:46 | Interact | `cast call` (read) vs `cast send` (write). Selector and calldata at a lower level: `cast keccak256`, `cast calldata`, `cast decode-abi`, `cast 4byte`, `cast storage`. |
| 0:46–0:51 | Getting the right counter value | The receipt does not carry the new value; re-reading races with other txs; `cast call --block N`; block `0` has no code. |
| 0:51–0:58 | Events | Add `Incremented(address indexed from, uint256 number)`, redeploy, `increment` again, read `logs` in the receipt, `cast keccak256` of the event signature, `cast logs`, ordering by `blockNumber / transactionIndex / logIndex`. |
| 0:58–1:00 | Recap + take-home | |
## Talking points

- **Why a local chain.** `anvil` is instant and free, so the dev loop is
  seconds, not testnet minutes. It resets on restart — good for experiments.
- **`anvil` prints funded dev accounts.** Those private keys are public and
  well-known; **never** use them outside a local chain. (Key-safety habit early.)
- **Project layout.** `src/` contracts, `test/` tests, `script/` deploy scripts,
  `lib/` dependencies (git submodules), `foundry.toml` config.
- **`cast call` vs `cast send`.** `call` reads (free, no tx); `send` writes
  (transaction). Same read/write split from Lesson 3, now on the CLI.
- **Chain facts from `anvil`.** Chain id `31337` (`1` is mainnet, Sepolia is `11155111`). It listens on `127.0.0.1:8545`, the well-known node port. Mnemonic: `test test ... junk`. Note the mixed-case checksum in addresses.
- **Deploying is a transaction with an empty `to`.** The contract address is not in the transaction; the **receipt** is the authority for `contractAddress`.
- **Real cost of a transaction.** effective gas price = burned base fee + priority fee; cost = `gasUsed` × effective gas price, in wei (1 ETH = 10^18 wei). Check it against `cast balance` before and after.
- **Selector and calldata.** The selector is the first 4 bytes of `keccak256` of the canonical signature (`number()` → `0x8381f58a`). The return type is not part of it. `cast 4byte` does reverse lookups. Decoding a result needs only the ABI type, not the contract.
- **No private storage.** `cast storage <addr> 0` reads slot 0 of any contract; everything stored is visible to all.
- **A tx does not return the new value.** `cast send` prints the receipt, not `number`. A later `cast call` returns the value at the end of the block, not right after your tx, and there is no atomicity with it (race condition). The authoritative answer is an **event**. History exists via `--block N` (needs archive nodes on real chains); block `0` errors because the contract was not deployed yet.
- **Events and logs.** `indexed` parameters go into `topics`, the rest into `data`. Topic 0 is `keccak256` of the canonical event signature. A receipt from before the event existed has `logs []`. Logs are ordered absolutely by `blockNumber / transactionIndex / logIndex`, and `cast logs` extracts them per signature across any contract address.
- **Artifacts.** `forge build` writes ABI + bytecode to `out/`. The ABI is the
  interface the front-end will later use (→ Lesson 10).

## Command walkthrough

```bash
# scaffold
forge init counter-project
cd counter-project

# drop Counter.sol into src/, then build
forge build

# in a second terminal: start a local chain
anvil
# note the first account address + private key it prints

# deploy (use one of anvil's dev keys — local only!)
forge create src/Counter.sol:Counter \
  --rpc-url http://127.0.0.1:8545 \
  --private-key <ANVIL_DEV_KEY> \
  --broadcast

# interact
cast call <CONTRACT_ADDR> "number()(uint256)" --rpc-url http://127.0.0.1:8545
cast send <CONTRACT_ADDR> "increment()" \
  --rpc-url http://127.0.0.1:8545 --private-key <ANVIL_DEV_KEY>
cast call <CONTRACT_ADDR> "number()(uint256)" --rpc-url http://127.0.0.1:8545
```

## Hands-on
Reproduce the walkthrough: init, build, run anvil, deploy, and increment via
`cast`, confirming `number` went up. Then:
1. Inspect the deployment: `cast code`, `cast block`, `cast tx`, `cast receipt`, `cast balance`; check the cost against the balance difference.
2. Compute the selector of `number()` by hand and call the contract with raw calldata; decode the result.
3. Add `event Incremented(address indexed from, uint256 number);` and `emit Incremented(msg.sender, number);` in `increment()`. Redeploy (optionally restart `anvil`), increment again, and find the log in the receipt and with `cast logs`.
## Take-home

From an **empty folder**, reproduce the entire local deploy from memory (`forge init` →
`forge build` → `anvil` → deploy → `increment`). If you get stuck, write down exactly which
step failed — we want to know what breaks.

## Common pitfalls

- Running `cast`/`forge create` against anvil while anvil isn't running.
- Using an anvil dev key on a real network (never do this).
- Forgetting `--broadcast` on `forge create` in newer Foundry versions.
- Assuming your values match the slides: block hashes, timestamps, and gas prices differ per run; addresses match only because `anvil`'s first account and nonce are deterministic.
- Trusting a `cast call` after a `cast send` as "the value after my tx": it is the value at the end of the block.
- Forgetting to re-export `counterInstance` and `deployTxHash` after a redeploy.

## Success check

The `Counter` compiled and deployed on a local `anvil` chain, with `increment()`
confirmed via `cast`.
