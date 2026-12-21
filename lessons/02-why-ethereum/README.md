# Lesson 2 — Why Ethereum, and the mental model

**Duration:** ~60 min
**Mode:** theory-forward + one hands-on moment
**Practice:** everyone leaves with a funded testnet wallet.

## Objective

Give developers the conceptual foundation *before* any tooling. By the end they can explain what a blockchain is in terms they already know (a replicated state machine with economic finality), and they each hold a wallet with test ETH.

## Learning outcomes

Attendees can:

- Describe accounts vs contracts, transactions, blocks, and gas.
- Name the fields a transaction carries and explain what the nonce protects against.
- Distinguish a transaction (signed, from an EOA) from a message (contract-to-contract), and explain atomicity and revert.
- Walk through the life of a transaction: sign, broadcast, execute and include, confirm.
- Explain the EVM as a shared "world computer" and why computation costs money.
- Situate Ethereum relative to Bitcoin and traditional backends.
- Safely operate a browser wallet and read a block explorer.

## Concept-before-tool

The only tool today is **MetaMask**, introduced at the end once the concepts (accounts, transactions, gas) are in place.

## Timing
| Time    | Segment | Notes |
| ------- | ------- | ----- |
| 0:00–0:05 | Framing + recap | "You already know state machines and databases. A blockchain is a *replicated* one that strangers agree on without a central authority." State, transition, replication, consensus. |
| 0:05–0:20 | Core concepts | Accounts (EOA vs contract; the deployer is not the owner). The transaction as a state-transition request: signed tx, mempool (public), validators, EVM, world state, block, chain. |
| 0:20–0:35 | The EVM, gas & trade-offs | Deterministic EVM, EVM internals preview (code, stack, memory, storage), the "shared computer", gas preview (reads cheap, writes expensive), immutability & finality. |
| 0:35–0:40 | Where Ethereum fits | vs Bitcoin (programmable state), vs a normal backend (trust, immutability, cost, openness). Honest trade-offs. |
| 0:40–0:48 | Back to some details: transactions | Fields a tx carries (`to`, `value`, `data`, gas fields, `nonce`, `v,r,s`), nonce, gas amount vs price, transaction vs message, atomicity, life of a transaction. |
| 0:48–0:58 | Hands-on: wallet + send | Install MetaMask, save seed phrase safely, add Sepolia, hit a faucet, find your address on the explorer. Then send test ETH to a neighbour and find the tx. |
| 0:58–1:00 | Recap + take-home | "What did you actually pay for?" |
## Talking points

- **Replicated state machine.** State = balances + contract storage. A transaction is a signed state-transition request. Every node re-executes it and must agree on the result — that agreement is consensus.
- **Determinism.** The EVM must produce the same result on every node, so there is no random, no wall-clock, no network I/O inside a contract.
- **Gas.** Computation and storage are metered and paid for in ETH. This both prevents infinite loops and prices scarce shared resources. Foreshadow: "this is why we obsess over storage writes later."
- **Accounts.** EOA = controlled by a private key; contract account = controlled by its code. Both have an address and a balance. Deploying a contract gives the deployer *no implicit right* to its balance.
- **The mempool is public.** Everyone sees your tx before it lands in a block (→ Lesson 7). Private mempools exist, with a trust trade-off.
- **The EVM is a "shared computer".** One machine, many operators; shared state is the hard disk; anyone can submit a job by paying gas; no owner, no off switch. The catch: everyone re-runs your code, and everyone can find your bug. EVM versions (Shanghai, Cancun, Pectra) add opcodes. Internals (code, stack, memory, storage) are only previewed here (→ Lesson 12).
- **Transaction fields.** `to` (empty = deploy), `value` (wei), `data` (calldata), gas fields, `nonce`, and the `v, r, s` signature. Fields are RLP-encoded, `keccak256`-hashed, and that hash is signed; the tx hash on Etherscan is `keccak256(RLP(tx))`.
- **Nonce.** A per-EOA counter gives strict order, replay protection, and no gaps (nonce 7 sits stuck until 6 arrives). Scripts firing several txs must manage the nonce explicitly.
- **Gas amount vs gas price.** The gas amount is fixed by the work done; the price is set by the market. Cost = gas × price, capped by `gasLimit`. Out of gas reverts the tx and the gas spent is *not* refunded (DoS protection).
- **Transaction vs message.** Only a signed transaction from an EOA starts execution. Messages are contract-to-contract calls during execution: never signed, never in the mempool. Hence `tx.origin` ≠ `msg.sender` (never use `tx.origin` for auth → Lesson 7).
- **Atomicity.** A tx is all-or-nothing: a revert, including from an inner call, rolls back all state except the gas spent.
- **Immutability & finality.** Deployed code and past transactions don't change. This is the source of both the power and the danger (→ Lesson 7).
- **Honest trade-offs.** Slow, expensive, public by default. Worth it only when you need trust-minimization, censorship-resistance, or shared open state.

## Diagram (also in slides)

```mermaid
flowchart LR
  U[User / EOA] -- signs --> STX[Signed tx]
  STX -- sends into --> M[(Mempool)]
  M -- broadcast to --> V[Validators]
  V -- selected one executes --> VM[EVM]
  VM -- saves outcome in --> S[(World state)]
  S -- included in --> B[Block]
  B -- broadcast to --> C[(Chain, replicated)]
```

## Hands-on

1. Install MetaMask, create a **fresh** wallet, write the seed phrase on paper (never share it, not even with the instructor).
2. Add the Sepolia test network.
3. Request test ETH from a Sepolia faucet (share a currently-working faucet URL on the day — faucets rotate).
4. Find your own address on [Sepolia Etherscan](https://sepolia.etherscan.io/).
5. Send test ETH to a neighbour and find the transaction on the explorer (gas used, gas price, fee).

## Take-home

Send a small amount of test ETH to a neighbor, then find that transaction on the block explorer. Note the gas used and the block number. Come back able to answer: *what did you actually pay for?*

## Common pitfalls

- Reusing a real wallet — insist on a fresh one.
- Faucet rate limits — have a backup faucet and a pre-funded instructor wallet to top people up.
- Confusing the account address with a transaction hash on the explorer.

## Success check

Every attendee can point to their own funded address on the explorer.
