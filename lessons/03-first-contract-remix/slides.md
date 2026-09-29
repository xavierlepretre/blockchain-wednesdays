---
theme: default
title: "Lesson 2 — Your first smart contract in Remix"
info: |
  In-person Ethereum & Solidity course.
  Lesson 2: write, compile, deploy, and interact — all in the browser.
class: text-center
transition: slide-left
mdc: true
---

# Your first smart contract

### In the browser, with Remix

Lesson 2 · Ethereum & Solidity for developers

---

## Recap: what did you pay for?

Sending ETH changed balances, i.e. shared state → that's a **transaction** → it costs **gas**.

Today: we write the code that *defines* those state changes.

---

## Remix: three tools in one tab

The loop we'll repeat all course: **compile → deploy → interact**.

---

## Open Remix

1. Go to **[app.remix.live](https://app.remix.live)** — nothing to install.
2. In the **File explorer** (left icon), open `contracts/` and add `Counter.sol`.
3. Paste the starter code (next slide) into the editor.

Everything runs in the browser tab. Your files live in the browser's local storage — no account needed.

The blockchain emulator runs in memory, no faucet required.

---

## The whole contract all course: **compile → deploy → interact**.

You deploy it only once. No update possible.

---

## The whole contract

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract Counter {
    uint256 public number;          // state, lives on-chain

    function increment() external { // write → transaction → gas
        number += 1;
    }

    function current() external view returns (uint256) {
        return number;              // read → free
    }
}
```

---

## Three things to notice

- `public` on `number` **auto-generates a getter**. No boilerplate.
- `view` promises **no state change** → callable for free.
- Changing `number` costs gas because storage is **replicated across the network**.

---

## Read vs write

```mermaid
flowchart LR
  R[current / number getter] -->|view call, free| N[no transaction]
  W[increment] -->|state change| T[transaction + gas]
  T --> L[shows in tx log & explorer]
```

* Blue buttons in Remix = read. Orange = write.
* If local node, call remains private.

---

## Deploy = a transaction carrying bytecode

And without a recipient.

```mermaid
flowchart LR
  SRC[Source] -->|compiles into| BC[Bytecode]
  BC -->|is included in tx| A
  subgraph DEPLOYTX["Deploy transaction"]
    B[Constructor]
    A[Bytecode]
  end

  TX2[Deploy<br/>Transaction] -->|is signed and<br/>sent to| CH[Blockchain]
  TX2 -.- DEPLOYTX
  linkStyle 3 stroke-dasharray: 20 20
  CH -->|includes it<br/>and returns| ADDR[New contract<br/>address]
  ADDR -->|that has| CODE[Bytecode]
  ADDR -->|that has| STATE[(On-chain<br/>state)]

  A -.-> CODE
```

The returned **address** is where your contract now _lives_. It is deterministic.

---
layout: center
---

## Hands-on

1. Complete the starter `Counter.sol`
2. Compile → deploy to the **Remix VM**
3. `increment()`, then read `number`
4. Switch to **Injected Provider — MetaMask** (Sepolia)
5. Deploy for real, find the tx on Etherscan

Same workflow, throwaway VM vs real testnet.

---
layout: center
---

## Hands-on: Constructor

1. Add a constructor that sets the initial `number` value.
2. Deploy again.
3. Observe how this is another smart contract.

Understand:

* The constructor code is executed immediately in the deploy transaction, and then discarded. It has access to the eventual smart contract's storage.
* The rest of the code is extracted and then stored, not executed.
* You can have 2 different deployed instances with an identical bytecode.

---
layout: center
---

## Hands-on: What is _invoking a function_?

1. Find your `increment` transaction.
2. Decompile it.
3. Find the selector.
4. Find the packed arguments.
5. Look at the debugger. Replay, rewind.

Understand:

* The selector, and the observed packing of arguments is a **standard** adopted by Solidity, Vyper, Yul, LLL and others for compatibility.
* It is **not** an EVM requirement.
* A read call does that too.
* It is possible to simulate a write call as a read.

---

## Invoke, by a transaction carrying byte data

And with the smart contract as recipient.

```mermaid {scale: 0.7}
flowchart LR
  SEL[Selector<br/>+<br/>Arguments]
  SEL -->|is included in tx| SEL2
  subgraph INVTX["Invoke transaction"]
    REC[Recipient's address]
    SEL2[Selector<br/>+<br/>Arguments]
  end

  SEL2 -->|is signed and<br/>sent to| EVM[EVM]
  BC[Recipient's<br/>Bytecode] -->|is loaded into|EVM
  STATE1[(Current on-chain<br/>recipient state)] -->|is loaded into|EVM
  REC -.- STATE1
  linkStyle 4 stroke-dasharray: 20 20
  REC -.- BC
  linkStyle 5 stroke-dasharray: 20 20
  EVM -->|returns| RECEIPT[Tx receipt]
  EVM -->|saves| STATE2[(New on-chain<br/>recipient state)]
```

* The receipt and new on-chain state are deterministic.
* Sender is who signed the tx.
* There are ways to do a pretend transaction on a live fork.

---

## Invoke, by a read call carrying byte data

And with the smart contract as recipient.

```mermaid
flowchart LR
  SEL[Selector<br/>+<br/>Arguments]
  SEL --->|is provided to| EVM
  REC[Recipient's address] -->|is provided to| EVM
  BC[Recipient's<br/>Bytecode] --->|is loaded into|EVM
  STATE1[(Current on-chain<br/>recipient state)] -->|is loaded into|EVM
  EVM -->|returns| RESULT[Function's output]
```

---
layout: center
---

## Hands-on: What is _sending eth to the smart contract_?

1. Try to attach eth to your transaction.
2. Add `payable`; retry.
3. Try to get back the eth sent.

Understand:

* The instance has now its own balance. It is not yours.
* Moreover, it's lost forever (*).
* That you deployed the instance does not give you any right. Unless you coded it.
* That would be true of other tokens, with a different mechanism.

---
layout: center
---

## Take-home

Add `decrement()` that **reverts if `number` is 0**.

```solidity
require(0 < number, "Counter: already zero");
```

Redeploy to Sepolia, share your address. We'll unpack `require` next lesson.

---

## Understanding versions

"Ethereum" isn't one fixed thing. A few pieces move **independently**:

- **The EVM** — the engine that runs your code. It gets **upgraded** over time (hard forks), and different chains can sit at different versions. `Prague`, `Paris`
- **Solidity** — the language, versioned on its own (that `pragma` line). Newer compilers change syntax and defaults. You compile with a target EVM version. Sometimes new versions drop support to old EVMs.
- **Networks** — mainnet, Sepolia, and many more. Same tools, but **different state, rules, and money**. At different EVM versions, different consensus types and parameters.
- **Transaction types** — not every tx is the same shape; there are **several types** with different fields and behavior. Not all signatures are of the same versions.
- **Networking protocols** — nodes find and talk to each other over their own versioned wire protocols (e.g. `devp2p`, `eth/68`). Client software (Geth, Nethermind, …) upgrades these independently too.

You don't need the details today. Just hold **the map**: when something behaves differently than expected, it's usually one of these axes that moved.
