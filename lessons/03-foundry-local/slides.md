---
theme: default
title: "Lesson 3 — Going local with Foundry"
info: |
  In-person Ethereum & Solidity course.
  Lesson 3: leave the browser, set up Foundry, deploy to a local chain.
class: text-center
transition: slide-left
mdc: true
---

# Going local

### Foundry: forge · cast · anvil

Lesson 3 · Ethereum & Solidity for developers

---

## Why leave Remix?

Remix was great for the first taste. Real projects need:

- **Version control** (it's just files)
- **Automated tests** (→ Lesson 5)
- **Repeatable deploys** (→ Lesson 8)
- **Speed** — a local dev loop in seconds

---

## Three tools, as concepts first

- **`anvil`** — a local Ethereum node.
  *Your own disposable chain. Fast, free, resets on stop.*
- **`forge`** — build & test.
  *Compiler + test runner + deployer.*
- **`cast`** — the CLI to talk to any chain.
  *curl for Ethereum.*

---

## Project layout

```mermaid
flowchart TD
  root[counter-project] --> src[src/ — contracts]
  root --> test[test/ — tests]
  root --> script[script/ — deploy scripts]
  root --> lib[lib/ — dependencies]
  root --> cfg[foundry.toml — config]
  root --> out[out/ — build artifacts: ABI + bytecode]
```

---

## Build

```bash
forge init counter-project
cd counter-project
# put Counter.sol in src/
forge build
```

`forge build` writes the **ABI** and **bytecode** to `out/`.
The ABI is the interface our front-end will use later. (→ Lesson 9)

---

## A local chain

```bash
anvil
```

Prints 10 funded dev accounts **and their private keys**.

<div class="mt-6 text-red-400">

These keys are public and well-known. **Local chain only. Never on a real network.**

</div>

---

## Deploy & interact

```bash
forge create src/Counter.sol:Counter \
  --rpc-url http://127.0.0.1:8545 \
  --private-key <ANVIL_DEV_KEY> --broadcast

cast call <ADDR> "number()(uint256)" --rpc-url http://127.0.0.1:8545   # read, free
cast send <ADDR> "increment()" --private-key <KEY> --rpc-url ...        # write, tx
```

`cast call` = read · `cast send` = write. Same split as Remix's blue/orange.

---
layout: center
---

## Take-home

From an **empty folder**, reproduce it all from memory:

`forge init` → `forge build` → `anvil` → deploy → `increment`

If a step breaks, **write down which one**. We want to know.
