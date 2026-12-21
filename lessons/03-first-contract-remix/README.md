# Lesson 3 — Your first smart contract in Remix

**Duration:** ~60 min · **Mode:** live-along in the browser

**Practice:** everyone deploys a contract to the Remix VM and to Sepolia.

## Objective

Write, compile, deploy, and interact with a minimal Solidity contract entirely in the browser — no local setup. Introduce Solidity's essentials with the concept-first framing, and make the read-vs-write / gas distinction concrete.

## Learning outcomes

Attendees can:

- Read and write a minimal contract (state variable, functions, `public`, `view`).
- Explain compile → bytecode → deploy → interact.
- Tell a **read** (view call, free) from a **write** (transaction, costs gas).
- Deploy to an in-browser VM and to a public testnet, and read state back.
- Explain what a constructor is (run once in the deploy transaction, then discarded) and that two instances can share identical runtime bytecode.
- Explain what invoking a function means on the wire: a 4-byte selector plus packed arguments, sent in a transaction or in a read call.
- Explain why a contract has its own balance, that `payable` is required to receive ETH, and that the deployer gets no implicit right to it.
- Name the independently-moving axes behind "Ethereum": EVM version, Solidity version, network, transaction type, networking protocol.

## Concept-before-tool

**Remix** is the tool. Introduce it as "an IDE, compiler, and deployer in one browser tab" and show the three panels (editor, compiler, deploy) before typing code. The concept it makes visible: the *compile → deploy → interact* loop.

## Timing
| Time    | Segment | Notes |
| ------- | ------- | ----- |
| 0:00–0:05 | Recap take-home | "What did you pay for?" → gas = paying for a write. |
| 0:05–0:12 | Remix tour | Editor, Solidity compiler, Deploy & Run panels. |
| 0:12–0:25 | Write `Counter` | Live-along. `uint256`, `public`, functions. Four things to notice: `pragma`, `public` getter, `view`, replicated storage. |
| 0:25–0:35 | Compile & deploy (VM) | Deploy to the in-browser VM; call `increment` / read `number`. Deploy = a transaction carrying bytecode. |
| 0:35–0:45 | Read vs write | Blue (read, free) vs orange (write, tx + gas). Watch the tx in the log. |
| 0:45–0:50 | Deploy to Sepolia | Switch env to "Injected Provider — MetaMask"; confirm the tx; find it on Etherscan. Option: stay on code only if the MetaMask task is skipped. |
| 0:50–0:57 | Going deeper: hands-on probes | Constructor (a second contract in the deploy tx). Invoking a function: selector + packed arguments, by transaction vs by read call. Sending ETH: `payable`, the contract's own balance. |
| 0:57–1:00 | Exercise, versions + take-home | `decrement` exercise (underflow, `unchecked`, who may call). "Understanding versions" map. Take-home. |
## Talking points

- **Pragma & license.** `// SPDX-License-Identifier` and `pragma solidity` — why   the compiler nags. Pin the version.
- **State lives on-chain.** `number` is not a variable in RAM; it's a storage slot replicated across the network. That's why changing it costs gas.
- **`public` generates a getter.** No boilerplate accessor needed.
- **`view` promises no state change** → can be called for free (no transaction).
- **Deploy = send the bytecode as a transaction.** The returned address is where the contract now lives.
- **Replicated means readable.** Even a `private` variable's value is replicated on every node; validators need it to compute transactions. You can't reach a neighbour's Remix VM, which is a throwaway sandbox.
- **Constructor.** Its code runs once, inside the deploy transaction, with access to the new contract's storage, then is discarded. The remaining code is extracted and stored, never executed at deploy. Two instances can have identical bytecode yet different state.
- **Invoking a function.** The first 4 bytes of calldata are the function selector, followed by the packed arguments (the ABI, later). This is a standard adopted by Solidity, Vyper, Yul and others, **not** an EVM requirement. Find it by decompiling your `increment` tx; look it up with a selector tool or the 4byte directory; replay it in the debugger.
- **Transaction vs read call.** A transaction carries selector + arguments to the recipient, is signed, and the EVM loads the recipient's bytecode and current state, then returns a receipt and saves new state. A read call provides the same inputs to the EVM but only returns the function's output (`eth_call`, which can also simulate a write, even with state overrides). The sender of a transaction is whoever signed it: `tx.origin`, whose risks we touch on.
- **Sending ETH.** Attaching ETH to a non-`payable` function fails; add `payable` and the instance has its own balance. It is not yours: the deployer has no right to it unless coded in, and it is effectively lost forever (barring a fork, culling of inactive contracts, or a quantum key hack).
- **Understanding versions.** "Ethereum" is not one fixed thing: the EVM (hard forks, e.g. Paris, Prague), Solidity (the `pragma`, with a target EVM version), networks (mainnet, Sepolia: different state, rules, money), transaction types, and networking protocols (`devp2p`, `eth/68`, client software like Geth and Nethermind) all move independently. Hold the map.
- **Same code, two environments.** The Remix VM is a throwaway local sandbox; Sepolia is a real, shared, persistent testnet. The workflow is identical — that's the point.

## The contract

See [`code/starter/Counter.sol`](./code/starter/Counter.sol) (fill-in) and [`code/solution/Counter.sol`](./code/solution/Counter.sol).

## Hands-on

1. Paste the starter into Remix, complete the TODOs.
2. Compile (watch for the green check).
3. Deploy to the **Remix VM**, call `increment()`, read `number`.
4. Switch environment to **Injected Provider — MetaMask** (Sepolia).
5. Deploy to Sepolia, confirm in MetaMask, open the tx on Etherscan.

## Take-home

Add a `decrement()` function that reverts if `number` is already 0 (use `require`). Redeploy to Sepolia and share the contract address. We'll discuss `require` and reverts next lesson.

## Common pitfalls

- Wrong compiler version vs the pragma.
- Forgetting to switch MetaMask to Sepolia before the "injected" deploy.
- Expecting a `view` call to show up as a transaction — it won't.
- Assuming the deployer can withdraw ETH sent to the contract — nothing in the code lets them.
- Assuming the selector/argument packing is an EVM rule — it's an ABI standard that compilers adopt.

## Success check

A contract deployed on Sepolia whose `number` each attendee can read and change from Remix.
