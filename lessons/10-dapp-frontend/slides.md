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

### One page. Wallet in, transaction out.

Lesson 10 · Ethereum & Solidity for developers

<!--
- Until now, users needed Foundry to talk to our contract. Not a great product.
- Today we give it a face: a single-page app with Vite, TypeScript and viem.
- Keep it minimal. No framework fights.
- Ask the room: who has used a dApp before? What did the wallet pop-up look like?
-->

---

# Why a front-end?

Nobody wants to type `cast send`.

<v-clicks>

- **Users** — they have a browser and a wallet, not Foundry
- **Contract** — already live on Sepolia (→ Lesson 9)
- **Gap** — a page that talks to it
- **Scope** — minimal. Polish is a different course 🙃

</v-clicks>

<!--
- Our Escrow works. Nobody outside this room can use it.
- [click] Users have a browser, MetaMask, and limited patience. That's it.
- [click] The contract is already deployed from Lesson 9.
- [click] What's missing is the page in between.
- [click] Keep it minimal. No framework fights today.
- Ask the room: who has used a dApp already? What did the wallet pop-up ask?
-->

---

# Four jobs

One page. Four things.

<v-clicks>

1. **Connect** — a wallet
2. **Read** — the campaign's goal and total
3. **Write** — a pledge, i.e. a transaction
4. **React** — to `Pledged` events, live

</v-clicks>
<v-click>

That's a dApp. ~~Everything else~~ is polish.

</v-click>

<!--
- [click] Connect: ask MetaMask for an account.
- [click] Read: goal and total. Free, no signature.
- [click] Write: the pledge. Costs gas, needs a signature.
- [click] React: the page updates when someone else pledges.
- Everything else (styling, routing, state libraries) is polish. We skip it.
- Question for the room: which of these four needs a wallet? Shout the answer.
-->

---

# Read vs write

Two clients.

```mermaid
flowchart LR
  UI[Your page] -->|read: view calls| PUB[Public client → RPC]
  UI -->|write: sign + send| WAL[Wallet client → MetaMask]
  WAL --> CH[(Contract on Sepolia)]
  PUB --> CH
  CH -->|events / logs| UI
```

<v-click>

Same split as Lesson 3. *Reading is free, writing costs.*

</v-click>

<!--
- Same read vs write split we've had since Lesson 3. Views are free, transactions cost gas.
- Public client talks to an RPC node. No keys involved.
- [click] Wallet client wraps MetaMask. The key never leaves the wallet.
- Events flow back from the contract to the page.
- Ask: why can't the public client send a transaction?
-->

---

# Two clients

In code.

````md magic-move [client.ts]
```ts
// read-only, talks to an RPC node
export const publicClient = createPublicClient({
  chain: sepolia, transport: http(),
});
```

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
````

- **`http()`** — plain RPC calls. *No wallet.*

<v-clicks at="1" depth="2">

- **`custom(window.ethereum)`** — hands signing to MetaMask
  - private key stays in MetaMask
  - `custom` is imported from `viem` for convenience

</v-clicks>

<!--
- Start with the read side. A chain and a transport. That's all.
- [click] Add the wallet client. Same chain, different transport.
- `window.ethereum` is what MetaMask injects into the page.
- http: anyone can read, no account.
- [click] custom: we never see the private key. Good.
- Ask: what happens if the user has no wallet installed? We'll see it later.
-->

---

# The ABI is the interface

`forge build` already wrote it.

```ts [out/Escrow.sol/Escrow.json]
export const escrowAbi = [
  { type: "function", name: "goal", stateMutability: "view",
    inputs: [], outputs: [{ type: "uint256" }] },
  { type: "function", name: "pledge", stateMutability: "nonpayable",
    inputs: [{"name":"amount","type":"uint256","internalType":"uint256"}], outputs: [] },
  // ... ABI + bytecode
] as const;   // `as const` → viem infers exact types
```

<v-clicks at="1">

- The ABI tells the page what functions exist, their inputs and outputs.
- Typical CI/CD: smart contract project → dApp project

</v-clicks>

<!--
- Without it, the bytes at the address are just bytes.
- Copy from the Foundry build output. Don't type it by hand.
- Point at `stateMutability`: `view` → read, `nonpayable` → write without value.
- `as const` matters: viem derives TypeScript types from it. Show a hover in the editor.
-->

---

# Read

Free

````md magic-move
```ts
const goal = await publicClient.readContract({
  address: ESCROW_ADDRESS, abi: escrowAbi, functionName: "goal",
});
```
```ts
const goal = await publicClient.readContract({
  address: ESCROW_ADDRESS, abi: escrowAbi, functionName: "goal",
});
const tokenAddress = await publicClient.readContract({
  address: ESCROW_ADDRESS, abi: escrowAbi, functionName: "token",
});
```
```ts
const goal = await publicClient.readContract({
  address: ESCROW_ADDRESS, abi: escrowAbi, functionName: "goal",
});
const tokenAddress = await publicClient.readContract({
  address: ESCROW_ADDRESS, abi: escrowAbi, functionName: "token",
});
const [decimals, symbol] = await Promise.all([
  publicClient.readContract({ address: tokenAddress, abi: erc20Abi, functionName: "decimals" }),
  publicClient.readContract({ address: tokenAddress, abi: erc20Abi, functionName: "symbol" }),
]);
```
```ts
const goal = await publicClient.readContract({
  address: ESCROW_ADDRESS, abi: escrowAbi, functionName: "goal",
});
const tokenAddress = await publicClient.readContract({
  address: ESCROW_ADDRESS, abi: escrowAbi, functionName: "token",
});
const [decimals, symbol] = await Promise.all([
  publicClient.readContract({ address: tokenAddress, abi: erc20Abi, functionName: "decimals" }),
  publicClient.readContract({ address: tokenAddress, abi: erc20Abi, functionName: "symbol" }),
]);
goalEl.textContent = `${formatUnits(goal, decimals)} ${symbol}`;
```
````

- **No wallet** — no signature, no gas
  - **Typed** — return type inferred from the ABI

<v-clicks at="1">

- **token** address - collected from escrow → robust
- token **information** - collected from token
- **`formatUnits`** — raw token units → human amount, using the token's `decimals`

</v-clicks>

<!--
- Three arguments: address, ABI, function name.
- No wallet needed. Open the page in a browser without MetaMask: it still reads.
- `goal` comes back as a `bigint`. Hover to show.
- [click] Better take address of token from escrow.
- [click] The goal is in the smallest unit of the ERC20 token, not in wei.
- Read `decimals` from the token: USDC-like tokens use 6, many others use 18.
- Never hardcode it.
- Question: what if `goal == 0`? Would the page notice?
-->

---

# Write

Now it costs. Two transactions: **approve**, then **pledge**.

````md magic-move
```ts
const amount = parseUnits(amountInput.value, decimals);
```
```ts
const amount = parseUnits(amountInput.value, decimals);

const approveHash = await wallet.writeContract({
  account, address: tokenAddress, abi: erc20Abi,
  functionName: "approve", args: [ESCROW_ADDRESS, amount],
});
```
```ts
const amount = parseUnits(amountInput.value, decimals);

const approveHash = await wallet.writeContract({
  account, address: tokenAddress, abi: erc20Abi,
  functionName: "approve", args: [ESCROW_ADDRESS, amount],
});
await publicClient.waitForTransactionReceipt({ hash: approveHash });
```
```ts
const amount = parseUnits(amountInput.value, decimals);

const allowance = await publicClient.readContract({
  address: tokenAddress, abi: erc20Abi,
  functionName: "allowance", args: [account, ESCROW_ADDRESS],
});

const approveHash = await wallet.writeContract({
  account, address: tokenAddress, abi: erc20Abi,
  functionName: "approve", args: [ESCROW_ADDRESS, amount],
});
await publicClient.waitForTransactionReceipt({ hash: approveHash });
```
```ts
const amount = parseUnits(amountInput.value, decimals);

const allowance = await publicClient.readContract({
  address: tokenAddress, abi: erc20Abi,
  functionName: "allowance", args: [account, ESCROW_ADDRESS],
});

if (allowance < amount) {
  const approveHash = await wallet.writeContract({
    account, address: tokenAddress, abi: erc20Abi,
    functionName: "approve", args: [ESCROW_ADDRESS, amount],
  });
  await publicClient.waitForTransactionReceipt({ hash: approveHash });
}
```
```ts
const amount = parseUnits(amountInput.value, decimals);

const allowance = await publicClient.readContract({
  address: tokenAddress, abi: erc20Abi,
  functionName: "allowance", args: [account, ESCROW_ADDRESS],
});

if (allowance < amount) {
  const approveHash = await wallet.writeContract({
    account, address: tokenAddress, abi: erc20Abi,
    functionName: "approve", args: [ESCROW_ADDRESS, amount],
  });
  await publicClient.waitForTransactionReceipt({ hash: approveHash });
}

const pledgeHash = await wallet.writeContract({
  account, address: ESCROW_ADDRESS, abi: escrowAbi,
  functionName: "pledge", args: [amount],
});
```
```ts
const amount = parseUnits(amountInput.value, decimals);

const allowance = ...

if (allowance < amount) {
  const approveHash = await wallet.writeContract({
    account, address: tokenAddress, abi: erc20Abi,
    functionName: "approve", args: [ESCROW_ADDRESS, amount],
  });
  await publicClient.waitForTransactionReceipt({ hash: approveHash });
}

const pledgeHash = await wallet.writeContract({
  account, address: ESCROW_ADDRESS, abi: escrowAbi,
  functionName: "pledge", args: [amount],
});
await publicClient.waitForTransactionReceipt({ hash: pledgeHash });
```
````

<div v-if="$clicks <= 4">

- proper number of `0`

</div>
<v-clicks at="1">

- `approve` escrow on the **token**

</v-clicks>
<v-clicks at="2" v-if="$clicks <= 4">

- wait for it to be mined. Optional, but nonce ⚠️
- did I need to do this?
- only if `allowance < amount`

</v-clicks>
<v-clicks at="5">

- `pledge` on the **escrow**, which pulls the tokens with `transferFrom` ⛽
- wait for it to be mined

</v-clicks>

<!--
- `parseUnits` turns "10" into token units using the token's `decimals`.
- Read `allowance` first. It is a free read, no wallet popup.
- [click] First transaction goes to the token: the user lets the escrow spend `amount`.
- Metamask pops on user.
- [click] Wait for it to be done.
- If not, then collect approveTx nonce.
- [click] Maybe allowance is enough already.
- [click] Skipped if the existing allowance already covers it, so a returning pledger signs once.
- [click] Second transaction goes to the escrow. `transferFrom` takes the tokens.
- MetaMask pops up twice on a first pledge, once if the allowance is already enough. The user decides each time.
- [click] `writeContract` returns a hash, not a result. The transaction is only pending.
- Ask: what if the user rejects the second popup? The allowance stays set. Handle or show the error.
-->

---

# React to events

Why we made `backer` **indexed**.

```ts
publicClient.watchContractEvent({
  address: ESCROW_ADDRESS, abi: escrowAbi, eventName: "Pledged",
  onLogs: (logs) => { /* update the UI live */ },
});
```

<v-clicks>

- **Event** — logged on-chain at each pledge (→ Lesson 5)
- **`onLogs`** — page hears it, no refresh
- **Polling** — viem asks the node every few seconds *under the hood*

</v-clicks>

<!--
- Remember Lesson 5: we emitted `Pledged` and indexed `backer`. This is the payoff.
- [click] Events are logs in the receipt. Cheaper than storage.
- [click] The callback gets the new logs. Update the total, add a line.
- [click] Not magic. viem polls the node. Don't promise real-time to anyone.
- Demo cue: open two browser windows, pledge in one, watch the other update.
-->

---
layout: center
---

## Hands-on

```bash
nvm use && npm install
npm run dev
```

<v-clicks>

1. Paste your Lesson 9 address into `escrowAbi.ts`
2. Connect MetaMask
3. Pledge
4. Watch the total update

</v-clicks>

**You just shipped a dApp.** 🎉

<!--
- Walk the room. Most problems will be a wrong address or the wrong network in MetaMask.
- Check MetaMask is on Sepolia before anything else.
- [click:1] Address from your Lesson 9 deploy. Not mine.
- [click:2] Connect.
- [click:3] Small amount. Testnet ETH, but still.
- [click:4] The total should move without a refresh.
- Anyone stuck for more than five minutes: pair up.
-->

---
layout: center
---

## Take-home

1. Add a "your pledge" line using `pledges(address)`
2. Stretch: live feed of recent `Pledged` events

Next lesson: capstone + the wider ecosystem.

<!--
- The first one is a read. You've seen every piece already.
- The stretch needs `getLogs` or the watcher you just wrote. Keep the last N.
- Bring a screenshot or a link next time.
-->
