---
theme: default
title: "Lesson 10 — Minimal dApp front-end"
info: |
  In-person Ethereum & Solidity course.
  Lesson 10: a Vite + TypeScript + viem SPA that reads and writes your contract.
class: text-center
transition: slide-left
mdc: true
---

# Ship a dApp

### A minimal SPA with Vite + TypeScript + viem

Lesson 10 · Ethereum & Solidity for developers

---

## The goal, minimally

A single page that:

1. **Connects** a wallet
2. **Reads** the campaign's goal & total
3. **Writes** a pledge (a transaction)
4. **Reacts** to `Pledged` events live

That's a dApp. Everything else is polish.

---

## The mental model

```mermaid
flowchart LR
  UI[Your SPA] -->|read: view calls| PUB[Public client → RPC]
  UI -->|write: sign + send| WAL[Wallet client → MetaMask]
  WAL --> CH[(Contract on Sepolia)]
  PUB --> CH
  CH -->|events / logs| UI
```

Two clients: one to **read**, one to **sign & write**.

---

## Two clients

```ts
// read-only, talks to an RPC node
export const publicClient = createPublicClient({
  chain: sepolia, transport: http(),
});

// signs & sends, wraps MetaMask
export function getWalletClient() {
  return createWalletClient({
    chain: sepolia, transport: custom(window.ethereum),
  });
}
```

Same **read vs write** split we've had since Lesson 3.

---

## The ABI is the interface

`forge build` wrote it to `out/Escrow.sol/Escrow.json`.

```ts
export const escrowAbi = [
  { type: "function", name: "goal", stateMutability: "view",
    inputs: [], outputs: [{ type: "uint256" }] },
  { type: "function", name: "pledge", stateMutability: "payable",
    inputs: [], outputs: [] },
  // ...
] as const;   // `as const` → viem infers exact types
```

---

## Read

```ts
const goal = await publicClient.readContract({
  address: ESCROW_ADDRESS, abi: escrowAbi, functionName: "goal",
});
goalEl.textContent = `${formatEther(goal)} ETH`;
```

Free. No wallet needed. Types inferred from the ABI.

---

## Write

```ts
const hash = await wallet.writeContract({
  account, address: ESCROW_ADDRESS, abi: escrowAbi,
  functionName: "pledge",
  value: parseEther(amountInput.value),
});
await publicClient.waitForTransactionReceipt({ hash });
```

MetaMask pops up → user signs → we wait for the receipt.

---

## React to events

```ts
publicClient.watchContractEvent({
  address: ESCROW_ADDRESS, abi: escrowAbi, eventName: "Pledged",
  onLogs: (logs) => { /* update the UI live */ },
});
```

This is why we made `backer` **indexed** back in Lesson 5.

---
layout: center
---

## Hands-on

```bash
npm install
npm run dev
```

Paste your Lesson 9 address into `escrowAbi.ts`,
connect MetaMask, pledge, watch the total update.

**You just shipped a dApp.** 🎉

---
layout: center
---

## Take-home

Add a "your pledge" line using `pledges(address)`.

Stretch: show a live feed of recent `Pledged` events.

Next: capstone + the wider ecosystem.
