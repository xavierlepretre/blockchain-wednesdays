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

Sending ETH changed shared state → that's a **transaction** → it costs **gas**.

Today: we write the code that *defines* those state changes.

---

## Remix: three tools in one tab

- **Editor** — write Solidity
- **Solidity compiler** — source → bytecode
- **Deploy & run** — put bytecode on a chain, call it

The loop we'll repeat all course: **compile → deploy → interact**.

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

Blue buttons in Remix = read. Orange = write.

---

## Deploy = a transaction carrying bytecode

```mermaid
flowchart LR
  SRC[Source] -->|compile| BC[Bytecode]
  BC -->|deploy tx| ADDR[Contract address]
  ADDR -->|calls| STATE[(On-chain state)]
```

The returned **address** is where your contract now lives.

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

## Take-home

Add `decrement()` that **reverts if `number` is 0**.

```solidity
require(number > 0, "Counter: already zero");
```

Redeploy to Sepolia, share your address.
We'll unpack `require` next lesson.
