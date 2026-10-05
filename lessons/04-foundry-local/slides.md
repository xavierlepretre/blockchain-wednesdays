---
theme: default
title: "Lesson 4 — Going local with Foundry"
info: |
  In-person Ethereum & Solidity course.
  Lesson 4: leave the browser, set up Foundry, deploy to a local chain.
class: text-center
transition: slide-left
lineNumbers: true
mdc: true
---

# Going local

### Foundry: forge · cast · anvil

Lesson 4 · Ethereum & Solidity for developers

---

## Why leave Remix?

Remix was great for the first taste. Real projects need:

- **Version control** (it's just files)
- **Automated tests** (→ Lesson 6)
- **Repeatable deploys** (→ Lesson 9)
- **Speed** — a local dev loop in seconds

---

## Three tools, as concepts first

What is Forge:

- **`anvil`** — a local Ethereum node. *Your own disposable chain. Fast, free, resets on stop.*
- **`forge`** — build & test. *Compiler + test runner + deployer.*
- **`cast`** — the CLI to talk to any chain. *curl for Ethereum.*

---

## Project layout

Typically:

```text
counter-project/
├── src/            # contracts
├── lib/            # dependencies
├── test/           # tests
├── script/         # deploy scripts
├── out/            # build artifacts: ABI + bytecode
└── foundry.toml    # config
```

Forge commands know how to look into `out` when you do queries.

---

## Build

```bash
forge init counter-project
cd counter-project
# put Counter.sol in src/
forge build
```

`forge build` writes the **ABI** and **bytecode** to `out/`.
The ABI is the interface our front-end will use later. (→ Lesson 10)

---

## A local chain

```bash
anvil
```

Prints 10 funded dev accounts **and their private keys**.

````md magic-move
```
Available Accounts
==================

(0) 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 (10000.000000000000000000 ETH)
...
(9) 0xa0Ee7A142d267C1f36714E4a8F75612F20a79720 (10000.000000000000000000 ETH)

Private Keys
==================

(0) 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
...
```
```
Private Keys
==================

(0) 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
...

export senderPubK=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
export senderPriK=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
```
````

<div class="mt-6 text-red-500">

These keys are public and well-known. **Local chain only. Never use them on a real network.**

</div>

- Chain id: `31337`
- Listening on `127.0.0.1:8545` (well-known ethereum node port)
- Note the cHeCkSuM.

<!-- 
- Make students guess the chain id meaning.
-->

---

## Deploy

```` md magic-move
```bash
forge create src/Counter.sol:Counter \
  --rpc-url http://127.0.0.1:8545 \
  --private-key $senderPriK --broadcast
```
```bash
forge create src/Counter.sol:Counter \
  --rpc-url http://127.0.0.1:8545 \
  --private-key $senderPriK --broadcast

Deployer: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
Deployed to: 0x5FbDB2315678afecb367f032d93F642f64180aa3
Transaction hash: 0x7d991e415f0ba3edf539553f09bc39398fc0401d9f0ec1655641f9c683798e8d
```
```bash
forge create src/Counter.sol:Counter \
  --rpc-url http://127.0.0.1:8545 \
  --private-key $senderPriK --broadcast
export counterInstance=0x5FbDB2315678afecb367f032d93F642f64180aa3      # for reuse
export deployTxHash=0x7d991e415f0ba3edf539553f09bc39398fc0401d9f0ec1655641f9c683798e8d
```
````

- Command:
  - `Counter.sol:Counter` because 1 file may contain more than 1 smart contract definition.
  - A private key in the CLI 🙅‍♂️. That will do for now.

<div v-click="1">

- Result:
  - Compiled code, created tx, signed tx, sent tx.
  - You have the same values, do you know why?
  - `forge` has a report, `anvil` has a similar report, plus:

</div>

<div v-click="2">

- Let's poke around.

</div>

<!--
- Poke around to get an idea of what happened.
-->

---

## About the deployed code

````md magic-move
```bash
cast code $counterInstance --rpc-url http://127.0.0.1:8545
```
```bash
cast code $counterInstance --rpc-url http://127.0.0.1:8545

x608060405234801561000f575f5ffd5b5060043610610...
```
````

- It's an expensive read operation.

---

## Observe the new block

```` md magic-move
```bash
cast block --rpc-url http://127.0.0.1:8545
```
```bash
cast block --rpc-url http://127.0.0.1:8545

baseFeePerGas        1000000000
gasUsed              156813
hash                 0x3a9360ef0d6e30db692f50842dd6d6d9389fb1da0bb71df890679780762d3966
number               1
transactions:        [
        0x7d991e415f0ba3edf539553f09bc39398fc0401d9f0ec1655641f9c683798e8d
]
```
````

<div v-click="1">

- Applies to all transactions in the block.
- You don't have the same value. Do you know why?

</div>

<!--
- Parameterising can be useful to test what happens when 2 transactions are in the same block.
- We can see that putting the private key in the CLI is not good, so there are improvements to be made here.
- GasUsed is for all transactions.
-->

---

## Recall the validated transaction

````md magic-move
```bash
cast tx $deployTxHash --rpc-url http://127.0.0.1:8545
```
```bash
cast tx $deployTxHash --rpc-url http://127.0.0.1:8545

blockNumber          1
effectiveGasPrice    1000000001
from                 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
gasLimit             156813
maxFeePerGas         2000000001
maxPriorityFeePerGas 1
to                   
input                0x6080604052348015600e575f5ffd5b5....
```
````

<div v-click="1">

You can see:

- How much gas was **allowed** to be consumed, at what max price -> max Eth used.
- No info about smart contract address.

</div>

<!--
- Exact gas calculation not possible.
-->

--- 

## Use the transaction receipt

````md magic-move
```bash
cast receipt $deployTxHash --rpc-url http://127.0.0.1:8545
```
```bash
cast receipt $deployTxHash --rpc-url http://127.0.0.1:8545

blockNumber          1
contractAddress      0x5FbDB2315678afecb367f032d93F642f64180aa3
cumulativeGasUsed    156813
effectiveGasPrice    1000000001
gasUsed              156813
status               1 (success)
transactionIndex     0
type                 2
```
````

<div v-click="1">

You can see:

- Deployed address: the receipt is the authority here.
- Effective gas price: $price_{effective} = price_{burned}+price_{priority}$.
- Real $cost_{tx} = gas_{used} * price_{effective}$.
- $gas_{xx}$ is its own unit. $price_{xx}$ is in $\text{wei/gas}$. So $cost_{xx}$ is in $\text{wei}$.
- $1\,\text{Eth} = 10^{18}\,\text{wei}$
- $1,000,000,001 * 156,813 = 156,813,000,156,813\,\text{wei}$ i.e. $0.000,156,8 \ldots \text{Eth}$.

</div>

<!--
- Notice the repeated number pattern because priority fee is very low.
-->

---

## Confirm the remaining balance

````md magic-move
```bash
cast balance $senderPubK --rpc-url http://127.0.0.1:8545
```
```bash
cast balance $senderPubK --rpc-url http://127.0.0.1:8545

9999999843186999843187
```
````

<div v-click="1">

That's:
- $9,999,999,843,186,999,843,187\,\text{wei}$ <-- Left over
- $0,000,000,156,813,000,156,813\,\text{wei}$ <-- Spent

</div>

---

## Interact with the smart contract

````md magic-move
```bash
cast call $counterInstance "number()(uint256)" --rpc-url http://127.0.0.1:8545    # read, free
```
```bash
cast call $counterInstance "number()(uint256)" --rpc-url http://127.0.0.1:8545    # read, free

0
```
```bash
cast call $counterInstance "number()(uint256)" --rpc-url http://127.0.0.1:8545    # read, free
cast send $counterInstance "increment()" --private-key $senderPriK --rpc-url ...  # write, tx
```
```bash
cast call $counterInstance "number()(uint256)" --rpc-url http://127.0.0.1:8545    # read, free
cast send $counterInstance "increment()" --private-key $senderPriK --rpc-url ...  # write, tx

blockHash            0x7870987db9f95ca9bb08be05c6d4fbf46b2c93fea8b700f01c3e803992eb53f1
blockNumber          2
contractAddress      
cumulativeGasUsed    43482
effectiveGasPrice    876306776
gasUsed              43482
transactionHash      0x3fbfbe28a96a0d896e88256592af6f2c34292fdf9086a5d09da8ec6890d27ef9
```
```bash
cast call $counterInstance "number()(uint256)" --rpc-url http://127.0.0.1:8545    # read, free
cast send $counterInstance "increment()" --private-key $senderPriK --rpc-url ...  # write, tx
export incrementTx=0x3fbfbe28a96a0d896e88256592af6f2c34292fdf9086a5d09da8ec6890d27ef9
```
```bash
cast call $counterInstance "number()(uint256)" --rpc-url http://127.0.0.1:8545    # read, free
cast send $counterInstance "increment()" --private-key $senderPriK --rpc-url ...  # write, tx
export incrementTx=0x3fbfbe28a96a0d896e88256592af6f2c34292fdf9086a5d09da8ec6890d27ef9
cast call $counterInstance "number()(uint256)" --rpc-url http://127.0.0.1:8545
```
```bash
cast call $counterInstance "number()(uint256)" --rpc-url http://127.0.0.1:8545    # read, free
cast send $counterInstance "increment()" --private-key $senderPriK --rpc-url ...  # write, tx
export incrementTx=0x3fbfbe28a96a0d896e88256592af6f2c34292fdf9086a5d09da8ec6890d27ef9
cast call $counterInstance "number()(uint256)" --rpc-url http://127.0.0.1:8545

1
```
````

<div v-click="1">

- `cast call` = read

</div>

<div v-click="3">

- `cast send` = write.
  - Same split as Remix's blue/orange.

</div>

<div v-click="5">

- Note how it does **not** tell us the eventual counter value.
  - A problem when there are multiple increment function calls in 1 block.

</div>

<div v-click="6">

- Foreshadow: a library like etherjs lets you create objects to call a smart contract elegantly such as `counterInstance.number()`.

</div>

<!--
-->

---

## Interact at a lower level

````md magic-move
```bash
cast calldata "number()(uint256)"
```
```bash
cast calldata "number()(uint256)"

0x8381f58a
```
```bash
cast calldata "number()(uint256)"
cast call $counterInstance 0x8381f58a --rpc-url http://127.0.0.1:8545
```
```bash
cast calldata "number()(uint256)"
cast call $counterInstance 0x8381f58a --rpc-url http://127.0.0.1:8545

0x0000000000000000000000000000000000000000000000000000000000000001
```
```bash
cast calldata "number()(uint256)"
cast call $counterInstance 0x8381f58a --rpc-url http://127.0.0.1:8545
cast decode-abi "number()(uint256)" 0x0000000000000000000000000000000000000000000000000000000000000001
```
```bash
cast calldata "number()(uint256)"
cast call $counterInstance 0x8381f58a --rpc-url http://127.0.0.1:8545
cast decode-abi "number()(uint256)" 0x0000000000000000000000000000000000000000000000000000000000000001

1
```
```bash
cast calldata "number()(uint256)"
cast call $counterInstance 0x8381f58a --rpc-url http://127.0.0.1:8545
cast decode-abi "number()(uint256)" 0x0000000000000000000000000000000000000000000000000000000000000001
cast 4byte 0x8381f58a
```
```bash
cast calldata "number()(uint256)"
cast call $counterInstance 0x8381f58a --rpc-url http://127.0.0.1:8545
cast decode-abi "number()(uint256)" 0x0000000000000000000000000000000000000000000000000000000000000001
cast 4byte 0x8381f58a

number()
```
```bash
cast calldata "number()(uint256)"
cast call $counterInstance 0x8381f58a --rpc-url http://127.0.0.1:8545
cast decode-abi "number()(uint256)" 0x0000000000000000000000000000000000000000000000000000000000000001
cast 4byte 0x8381f58a
cast storage $counterInstance 0
```
```bash
cast calldata "number()(uint256)"
cast call $counterInstance 0x8381f58a --rpc-url http://127.0.0.1:8545
cast decode-abi "number()(uint256)" 0x0000000000000000000000000000000000000000000000000000000000000001
cast 4byte 0x8381f58a
cast storage $counterInstance 0

0x0000000000000000000000000000000000000000000000000000000000000001
```
````

<div v-click="1">

- What is being passed: call data. Here it's only the [selector](https://toolio.run/tool/function-selector).

</div>

<div v-click="2">

  - Sometimes they are [well-known](https://www.4byte.directory/signatures/?bytes4_signature=0x8381f58a). Return type `(uint 256)` is not part of the selector.

</div>

<div v-click="3">

- A `uint256` with all its leading zeroes.

</div>

<div v-click="4">

- Decode with its ABI.

</div>

<div v-click="6">

- `cast` can access an API with well-known selectors, to do a reverse lookup.

</div>

<div v-click="8">

- If it is in storage, it is visible by all. There is no *private* storage.

</div>

---

## How to get the proper counter value

````md magic-move
```bash
cast receipt $incrementTx
```
```bash
cast receipt $incrementTx

blockNumber          2
contractAddress      
cumulativeGasUsed    43482
effectiveGasPrice    876306776
gasUsed              43482
logs                 []
```
```bash
cast receipt $incrementTx
cast call $counterInstance "number()(uint256)"
```
```bash
cast receipt $incrementTx
cast call $counterInstance "number()(uint256)"

1
```
```bash
cast receipt $incrementTx
cast call $counterInstance "number()(uint256)".           # latest block == 2
cast call --block 1 $counterInstance "number()(uint256)"  # block 1
```
```bash
cast receipt $incrementTx
cast call $counterInstance "number()(uint256)"            # latest block == 2
cast call --block 1 $counterInstance "number()(uint256)"  # block 1

0
```
````

- What we want is make sure we collect the value after the transaction.

<div v-click="1">

- No information about the new counter value.
  - Eventually, we fix this with an event.

</div>

<div v-click="2">

- We have to call the contract again. No atomicity with the transaction. Race condition!

</div>

<div v-click="3">

- Reminder:
  - The transaction is authoritative, and has to be coded so that it is -> event.
  - The value of counter at a block is the value after all transactions have been executed.

</div>

<div v-click="4">

- How about history, at previous block?

</div>

<!--
- 
-->

---
layout: center
---

## Take-home

From an **empty folder**, reproduce it all from memory:

`forge init` → `forge build` → `anvil` → deploy → `increment`

If a step breaks, **write down which one**. We want to know.
