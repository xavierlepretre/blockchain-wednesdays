# Lesson 10 — Minimal dApp front-end

**Duration:** ~60 min · **Mode:** live-along, TypeScript
**Practice:** wire a Vite + viem SPA to the Sepolia contract and pledge from the UI.

## Objective

Deliver the headline outcome: **everyone ships a dApp.** Build a minimal
single-page app (Vite + TypeScript + [viem](https://viem.sh/)) that connects a
wallet, reads the campaign contract's state (goal and total in the ERC-20's
units), sends an `approve` then a `pledge` transaction, and reacts to events live. Deliberately minimal — no framework, no wallet-connect
library — so it fits one hour and a large room.

## Learning outcomes

Attendees can:

- Explain the roles of an RPC provider, `window.ethereum` (EIP-1193), the ABI, and a wallet in a dApp.
- Read contract state with a viem public client (free `view` calls), including the token address, `decimals` and `symbol`, and format units with `formatUnits`.
- Send the two transactions of an ERC-20 pledge with a viem wallet client: check `allowance`, `approve` on the token if needed, then `pledge` on the escrow, waiting for each receipt.
- Subscribe to contract events and update the UI.
- Replace repeated `address` + `abi` arguments with a typed `getContract` object.

## Concept-before-tool

The new tools are **viem** and **Vite**. Lean on the audience's TypeScript
fluency. Frame the concepts first:

- **RPC provider** — how your app reads the chain (a node's HTTP endpoint).
- **ABI** — the contract's typed interface; the same JSON `forge build` emitted.
- **Wallet** — holds keys and signs; the app never sees the private key.
- **Read vs write** — a `view` call is free; a state change is a signed
  transaction. (The same split from Lesson 3, now in TypeScript.)

Then introduce viem's two clients (public = read, wallet = sign/write).

## Timing
| Time    | Segment | Notes |
| ------- | ------- | ----- |
| 0:00–0:06 | Why a front-end, four jobs | Nobody wants to type `cast send`. Connect, read, write, react. Which needs a wallet? |
| 0:06–0:14 | Read vs write, RPC and `window.ethereum` | The two-clients diagram. JSON-RPC (`eth_call`, `eth_getLogs`, `eth_sendRawTransaction`), `http()` vs the injected wallet, EIP-1193, signing pop-up. |
| 0:14–0:20 | Two clients in code, the ABI | `createPublicClient` with `http()`, `createWalletClient` with `custom(window.ethereum)`. The ABI from `out/`, `as const`. |
| 0:20–0:28 | Read | `readContract` for `goal`, `token`; `decimals` and `symbol` from the token; `formatUnits`. |
| 0:28–0:38 | Write | `parseUnits`, `allowance` check, `approve` on the **token**, `waitForTransactionReceipt`, then `pledge` on the **escrow**. |
| 0:38–0:44 | React to events | `watchContractEvent` on `Pledged`; ties back to `indexed`. |
| 0:44–0:50 | Tidy up | The long `pledge()` function, then `getContract` (`.read`, `.write`, `.watchEvent`), then viem extras. |
| 0:50–0:57 | Hands-on: run it | `nvm use && npm install`, `npm run dev`, paste your Lesson 9 address, approve and pledge, watch the total move. |
| 0:57–1:00 | Recap + take-home | |
## Talking points

- **The app never holds keys.** It asks the wallet to sign. `writeContract`
  triggers the MetaMask prompt; the user approves. This is the trust boundary.
- **RPC and `window.ethereum`.** Everything the page does is a JSON-RPC call, as with `cast` and `anvil`. The wallet injects `window.ethereum` (EIP-1193: one `request({ method, params })`). It is `undefined` with no wallet installed, so handle that. Any site can reach it, but it can do little without the user approving in the pop-up.
- **Two clients, one split.** `publicClient.readContract` for `view` (free),
  `walletClient.writeContract` for state changes (a transaction). Same read/write
  distinction they've seen since Remix.
- **The ABI is the contract's type.** `as const` lets viem infer exact function
  names, argument types, and return types — real end-to-end type safety from
  Solidity to the UI. Point out this is the artifact `forge build` produced.
- **Units.** The goal is in the token's smallest unit, not wei. Read `decimals` from the token (USDC-like tokens use 6, many use 18) and never hardcode it: `parseUnits(input, decimals)` to send, `formatUnits(x, decimals)` to display. The decimals trap from Lesson 8, again. Take the token address from the escrow rather than pasting it.
- **Two transactions per pledge.** The token needs `approve(escrow, amount)` (sent to the **token**), then the escrow pulls with `transferFrom` inside `pledge(amount)`. Read `allowance` first (a free read) and skip `approve` if it already covers the amount. Wait for the approve receipt (nonce, and the pledge would revert otherwise). If the user rejects the second pop-up, the allowance stays set: show the error.
- **`getContract`.** Bind address, ABI and clients once and call `escrow.read.goal()`, `escrow.write.pledge([amount], { account })`, `escrow.watchEvent.Pledged(...)`. It is sugar over the same JSON-RPC calls; the `as const` ABI is what makes names, arguments and return types type-checked. Build the token contract after reading `token()`, since its address is only known at runtime.
- **Viem extras.** A test client for anvil (`impersonateAccount` ~ `vm.prank`, `increaseTime` ~ `vm.warp`), `simulateContract`, `privateKeyToAccount` / `mnemonicToAccount` for backend scripts, and [Wagmi](https://wagmi.sh) for React when building a nicer site.
- **Events close the loop.** `watchContractEvent` on `Pledged` is exactly why we
  marked `backer` as `indexed` in Lesson 5 — the app can filter and react.
- **Confirmation UX.** `waitForTransactionReceipt` is the "pending → confirmed"
  moment; surface it so users aren't left guessing.

## The code

A ready-to-run Vite app in [`code/`](./code/):

- [`index.html`](./code/index.html) — the minimal UI.
- [`src/clients.ts`](./code/src/clients.ts) — public + wallet clients.
- [`src/escrowAbi.ts`](./code/src/escrowAbi.ts) — the ABI + the deployed address
  (paste yours from Lesson 9).
- [`src/main.ts`](./code/src/main.ts) — read, connect, write, and watch events.

```bash
cd code
npm install
npm run dev
```

Then paste your verified Sepolia address into `escrowAbi.ts`.

## Mental model (also in slides)

```mermaid
flowchart LR
  UI[Your page] -->|read: view calls| PUB[Public client → RPC]
  UI -->|write: sign + send| WAL[Wallet client → MetaMask]
  WAL --> CH[(Contract on Sepolia)]
  PUB --> CH
  CH --> PUB
  PUB -->|watch: events / logs| UI
```

## Hands-on

Run the app, paste your Lesson 9 address, connect MetaMask (Sepolia), approve and
pledge a small amount in the wallet, and watch the total update after
confirmation — and via the live event handler. Check MetaMask is on Sepolia
first. Stuck for more than five minutes: pair up.

## Take-home

Show "your pledge" using the `pledges(address)` getter for the connected
account. Stretch: render a live feed of recent `Pledged` events (`getLogs` or the
watcher, keeping the last N). Bring a screenshot or a link to Lesson 11.

## Common pitfalls

- Wrong network in MetaMask (must be Sepolia to match the contract).
- Forgetting to paste the real deployed address into `escrowAbi.ts`.
- Sending a human number instead of token units — use `parseUnits(value, decimals)`.
- Hardcoding `decimals`, or calling `pledge` without `approve` (the pledge reverts); `approve` goes to the token, not the escrow.
- Not waiting for the `approve` receipt before sending `pledge`.
- Forgetting `as const` on the ABI, so viem infers `unknown`.
- No wallet installed: `window.ethereum` is `undefined`.
- A flaky public RPC — suggest attendees use their own RPC URL for reliability.

## Success check

A browser app where an attendee connects their wallet and changes on-chain state
through the UI. **Everyone has now shipped a dApp end-to-end.**
