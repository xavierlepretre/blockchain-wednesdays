---
routerMode: hash
theme: default
title: "Lesson 7 — Security"
info: |
  In-person Ethereum & Solidity course.
  Lesson 7: exploit a real re-entrancy bug, then fix it. The priority lesson.
class: text-center
transition: slide-left
mdc: true
---

# Security

### We break a contract on purpose, then fix it

Lesson 7 · Ethereum & Solidity for developers

---

## The stakes

- Code is **immutable** — no patch after deploy.
- State is **public** — attackers read everything.
- Value is **at stake** — the bug pays.

Today is the most important lesson. We *exploit*, then *defend*.

---
layout: section
---

# 1. Not your server

Your server instincts, and where they break

<!--
- We know how to build backends. Good. Now forget half of it.
- Every topic: the assumption you carry over, then where it breaks.
- Re-entrancy comes after this. It only makes sense once you see the environment is hostile.
-->

---

# Server vs EVM

Assumptions to unlearn

<v-clicks>

- **Patch on Friday** — ~~hotfix~~ → code is immutable 🙃
- **CPU is a flat fee** — ~~free~~ → every opcode costs gas ⛽
- **Database is cheap** — ~~cheap~~ → storage is the priciest thing you own
- **Rollback is free** — ~~free~~ → a revert undoes state, not the gas bill
- **Secrets stay on the server** — ~~secret~~ → everything is public
- **Callers are trusted** — ~~trusted~~ → anyone calls anything, contracts included

</v-clicks>

<v-click>

Which one bites first?

</v-click>

<!--
- Quick map of the next ten minutes. One line per assumption.
- [click] x6 Read each pair. Let the room react to the strikethrough.
- [click] Ask: "Which one bites first?" Take a few answers. Come back to this at the take-home.
-->

---

# Immutable

No hotfix

<v-clicks>

- **No patch** — deployed bytecode never changes
- **No rollback** — there is no "restore from backup"
- **No redeploy over it** — a new version is a new address
- **Bug found?** — you migrate users and funds, if you still can
- **Upgrades are a design choice** — proxy pattern (→ Lesson 11)

</v-clicks>

<v-click>

Upgradeable = someone holds the keys. Do you trust them?

</v-click>

<!--
- On a server, a bug is a bad afternoon. Here the bug is the product, forever.
- [click] x5 Walk the list.
- [click:4] Lesson 11 shows proxies at a high level. Not today.
- [click] Upgradeable contracts exist, but they are a trade-off: you get fixes, you also get an admin who can change the rules.
- Ask: "Would you deposit into a contract its owner can swap overnight?"
-->

---

# Gas replaces your CPU limit

Cost per opcode, paid by the **caller**

```solidity
// Fine on a server. On-chain?
for (uint256 i = 0; i < items.length; i++) {
    total += items[i];   // cost grows with items.length
}
```

<v-clicks>

- **Per opcode** — each step has a price
- **You pay nothing** — the caller does
- **Block gas limit** — hard cap on work per [block](https://etherscan.io/block/26455327)
- **Data grows → work grows** — until the call no longer fits
- $\mathcal{O}(n)$ — who controls how data grows → DoS

</v-clicks>

<!--
- Back in Lesson 2 we said gas meters computation. Now we see what it does to your code.
- A server loop over a million rows is slow. An on-chain loop over a million rows is impossible.
- [click] x4 Walk the list.
- [click:3] Ask: "Who pays if this loop gets too long?" The next caller. Nobody can call it any more, including you.
- [click] You open yourself to DoS attack.
-->

---

# Failure mode: unbounded loop

Gas-based denial of service

````md magic-move
```solidity
mapping(address => uint256) public pledges;

function refund() external {
    uint256 amount = pledges[msg.sender];
    pledges[msg.sender] = 0;
    (bool ok,) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
```solidity
mapping(address => uint256) public pledges;
address[] public backers;

function refund() external {
    uint256 amount = pledges[msg.sender];
    pledges[msg.sender] = 0;
    (bool ok,) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
```solidity
mapping(address => uint256) public pledges;
address[] public backers;                  // grows forever

function refundAll() external {
    for (uint256 i = 0; i < backers.length; i++) {
        address backer = backers[i];
        uint256 amount = pledges[backer];
        pledges[backer] = 0;
        (bool ok, ) = backer.call{value: amount}("");
        require(ok, SendFailed(backer));
    }
}
```
```solidity
mapping(address => uint256) public pledges;
address[] public backers;

function refundAll() external {
    for (uint256 i = 0; i < backers.length; i++) {
        address backer = backers[i];
        uint256 amount = pledges[backer];
        pledges[backer] = 0;
        (bool ok, ) = backer.call{value: amount}("");
        require(ok, SendFailed(backer));        // one bad receiver blocks all
    }
}
```
```solidity
mapping(address => uint256) public pledges;

function refund() external {
    uint256 amount = pledges[msg.sender];
    pledges[msg.sender] = 0;
    (bool ok,) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
````

<v-clicks at="2">

- **Attacker pads the array** — 1 wei from 10,000 addresses
- **One reverting receiver** — the whole loop reverts
- **Fix: pull over push** — each backer calls `refund()` themselves

</v-clicks>

<!--
- [click:2] Looks reasonable, right? Loop over backers, pay everyone back.
- The array is public input. Anyone can grow it for the price of gas.
- [click] One backer is a contract that reverts in `receive`. Nobody gets refunded.
- [click] Our `Escrow.refund()` already does it the right way: per-user, bounded work.
- Show of hands: who wrote a "process all items" cron job? Here it becomes an attack surface.
-->

---

# Storage is the database

32-byte slots, and each write is expensive

<v-clicks>

- **`storage`** — persists on-chain. First write to a slot ≈ **20k gas** ⛽
- **`memory`** — lives for one call. Cheap
- **stack**  — lives for one call. Cheaper
- **`calldata`** — read-only input. Cheapest
- **`uint8` ≠ cheaper** — a slot is 32 bytes anyway. Packing is what saves gas

</v-clicks>

<v-click>

Why is the first `pledge()` pricier than the second?

</v-click>

<!--
- Think of `storage` as a database where you pay per write, and the price is high.
- [click] x4 Walk the list.
- [click] Pay per write / read and expansion.
- [click] Pay per action
- [click:2] Storage: whole 32 bytes slot
- [click] Answer: first pledge writes a fresh slot, zero to non-zero. Second one overwrites. Look at the gas report from Lesson 6.
- Opcode view of `SSTORE` is in the bonus Lesson 12 (→ Lesson 12).
- Rule of thumb: keep big or growing data off-chain, put a hash or an event on-chain.
-->

---

# Deterministic by design

Every node must reach the same answer

<v-clicks>

- **No threads** — one transaction at a time
- **No wall clock** — only `block.timestamp`, picked by the block proposer within limits
- **No randomness** — `block.prevrandao` can be biased. Not safe for money
- **No `Math.random()`** — real randomness comes from an oracle

</v-clicks>

<v-click>

Seconds of slack on the `deadline`: fine. Deciding a lottery: not fine.

</v-click>

<!--
- Thousands of nodes replay your transaction, now and in the future. They must all land on the same state. So nothing non-deterministic.
- [click] x4 Walk the list.
- [click] Our `Escrow` uses `block.timestamp` for the deadline. A few seconds of drift changes nothing. A lottery winner decided by it is a bug.
- There is also `block.number`.
- [click] If someone asks: Chainlink VRF is the usual answer for randomness. Name it, move on.
-->

---

# Nobody calls you

No cron, no background jobs, no outbound HTTP

<v-clicks>

- **A contract runs only inside a transaction**
- **Deadline passes** — nothing happens by itself
- **Someone must call** — a user, a keeper bot, or anyone with an incentive
- **No network access** — a contract cannot fetch a price. An oracle pushes it in (→ Lesson 11)

</v-clicks>

<v-click>

Who calls `sendToBeneficiary()` once the goal is reached? Why would they?

</v-click>

<!--
- On a server you schedule a job. Here there is no scheduler.
- [click] x4 Walk the list.
- [click:4] Ask the room. Answer: the beneficiary has the incentive, so it works. Design every "someone should call this" with a reason to do it.
- Keeper networks exist for the cases without a natural caller.
-->

---

# Reverts

Atomic, not free

```solidity
pledges[msg.sender] = 0;        // undone if we revert
require(ok, SendFailed(msg.sender)); // gas spent to get here: gone
```

<v-clicks>

- **State** — all changes in the transaction are undone
- **Gas** — you pay for the work done up to the revert, unused gas comes back
- **Database transaction** — rollback costs nothing. Not here
- **Fail fast** — put cheap checks first, so a bad call costs less

</v-clicks>

<!--
- Same atomicity as a SQL transaction. Different bill.
- [click] x4 Walk the list.
- Revert in a nested call bubbles up, unless the caller uses `try/catch` or a low-level `call` (→ see Low-level calls).
- Link back to Lesson 6: `expectRevert` tests the revert path. Gas is still spent on the way.
-->

---

# Everything is public

`private` is a lie

```solidity
contract Vault {
    uint256 private secret = 1234;   // slot 0
}
```

```bash
cast storage $VAULT 0 --rpc-url http://localhost:8545
# 0x00000000000000000000000000000000000000000000000000000000000004d2   <- 1234 in hex, padded to 32 bytes
```

<v-clicks depth="2">

- **`private`** — other contracts can't read it. Anyone reading storage can
- **No passwords, no hidden seeds, no secret answers** on-chain
  - Need *API key*? — `msg.sender` is authority
- **Need hide-then-reveal?** — commit a hash first, reveal later

</v-clicks>

<!--
- Say it plainly: `private` means "not accessible from Solidity code in other contracts". That's all.
- Demo cue: deploy `Vault` on anvil, run `cast storage`. Show 0x4d2 is 1234. Takes thirty seconds.
- [click] x3 Walk the list.
- Ask: "Who stores an API key in a smart contract?" Nobody. Good.
- Same point as "State is public" on the stakes slide, now with proof.
-->

---

# No trusted network

Hostile callers

<v-clicks depth="2">

- **Any address** can call any `external` or `public` function
  - For real: can send any call data.
- **The caller can be a contract** — with its own code (→ next section)
- **No firewall, no API gateway, no internal network**
- **Access control lives in the contract** — or nowhere
- **Pending transactions are public** — others can see, and reorder them 👀

</v-clicks>

<v-click>

Front-running: flagged now, named again in "Other classes to know".

</v-click>

<!--
- On a server you hide behind a VPC and an auth layer. Here the contract is the whole perimeter.
- [click] x5 Walk the list.
- Mempool is a teaser only. One sentence: your transaction sits in public view before it lands, and bots watch it.
- Prepares the room for re-entrancy: the "someone else's code runs" idea.
-->

---

# Hard ceilings

How much fits

<v-clicks>

- **Contract size** — 24 KB of bytecode ([EIP-170](https://eips.ethereum.org/EIPS/eip-170))
- **Block gas limit** — caps work per block. Check the current value on [Etherscan](https://etherscan.io/chart/gaslimit)
- **Too big?** — split into contracts and libraries, or diamond pattern.

</v-clicks>

<!--
- Two walls you can hit. Code size and gas per block.
- [click] x3 Walk the list.
- Check before the lesson that no newer EIP changed the code size limit.
- Limits are rarely the first bug. Good to know they exist.
-->

---
layout: section
---

# 2. Solidity gotchas

Small language, sharp edges

<!--
- Language-level traps. Each one is small. Each one has cost real money.
-->

---

# Integer maths

No floats

```solidity
uint256 fee = amount * 25 / 1000;   // 2.5%, multiply first ✅
uint256 bad = amount / 1000 * 25;   // truncates early ❌
```

<v-clicks>

- **Division truncates** — `5 / 2 == 2`
- **Multiply before divide** — or scale with fixed-point (`1e18`)
- **Since v0.8** — overflow reverts
- **`unchecked { }` and casts wrap silently** — `uint8(300)` gives `44`

</v-clicks>

<!--
- No `float`, no `decimal`. Everything is an integer, and money is in wei.
- Predict: `amount = 40` wei. Which line gives 1, which gives 0? Shout it. (40*25/1000 = 1, 40/1000*25 = 0.)
- [click] x4 Walk the list.
- Overflow used to wrap silently before 0.8 and that caused real exploits. Still happens inside `unchecked` and with downcasts.
-->

---

# Failure mode: missing means zero

Default values

```solidity
mapping(address => uint256) public pledges;

pledges[stranger];   // 0, not an error
```

<v-clicks>

- **Unknown key** — returns `0`, `false` or [`address(0)`](https://etherscan.io/address/0x0000000000000000000000000000000000000000)
- **"Never pledged" == "pledged zero"** — indistinguishable
- **Need existence?** — add an explicit flag
- **Forgot to set `owner`?** — it is `address(0)`

</v-clicks>

<v-click>

What if `goal == 0`?

</v-click>

<!--
- On a server, a missing row gives you `null` or a 404. Here you get a value that looks valid.
- [click] x4 Walk the list.
- [click] Same question as in Lesson 5. Let them answer again, now with the default-value lens.
-->

---

# `msg.sender` vs `tx.origin`

Who is asking?

```solidity
require(tx.origin == owner);    // ❌ the wallet that signed the whole chain
require(msg.sender == owner);   // ✅ whoever called *this* function
```

```mermaid
sequenceDiagram
  participant O as Owner
  participant E as Evil contract
  participant W as Your wallet contract
  O->>E: claimAirdrop() (phishing)
  E->>W: withdraw()
  Note over W: tx.origin = Owner, check passes
  Note over W: msg.sender = Evil, check fails
```

<!--
- `tx.origin` is the externally owned account at the start of the chain. `msg.sender` is the direct caller.
- The owner clicks a "free airdrop". It calls your contract. With `tx.origin` the check passes.
- Rule: authorise with `msg.sender`. Almost never use `tx.origin`.
-->

---

# Your balance is not yours

Forced ETH

```solidity
uint256 amount = address(this).balance;   // Escrow.sendToBeneficiary()
require(goal <= amount, GoalNotReached(amount, goal));
```

<v-clicks>

- **A contract can reject ETH** — non-payable, reverting `receive`
- **But not forced ETH** — `selfdestruct` sends it regardless 🙅‍♂️
- **`address(this).balance` ≠ sum of pledges**
- **Attacker tops up** — "goal reached" with no real pledges
- **Fix** — account in your own variable (`totalPledged`), not the balance

</v-clicks>

<!--
- Look at our own `sendToBeneficiary()`. It reads the raw balance. Spot the problem?
- [click] x5 Walk the list.
- Since Cancun `selfdestruct` no longer deletes most contracts, but it still force-sends ETH. Block rewards can also land on an address.
- Ask: "What does this break in our Escrow?" Answer: the goal check, and any invariant `balance == totalPledged`.
-->

---

# Low-level calls

`call` and `delegatecall`

```solidity
(bool ok, ) = target.call{value: x}("");   // failure does not revert
require(ok, SendFailed(target));           // you must check it

target.delegatecall(data);   // target's CODE, YOUR storage
```

<v-clicks>

- **`call`** — returns `false` on failure. Unchecked = silent failure
- **`delegatecall`** — runs their code against your storage
- **Basis of proxies** (→ Lesson 11)
- **Never** `delegatecall` into an address you don't control

</v-clicks>

<!--
- You've seen `call` in `Escrow`. The `require(ok, ...)` is not decoration.
- [click] x4 Walk the list.
- `delegatecall` is the sharpest tool in the box. Proxies use it on purpose. Anywhere else, treat it as a red flag.
-->

---

# Storage layout

Order matters

````md magic-move
```solidity
contract A { uint256 a; }            // slot 0
```
```solidity
contract A { uint256 a; }            // slot 0
contract B is A { uint256 b; }       // slot 1
```
````

<div v-if="$clicks > 1">

````md magic-move
[click]
```bash
forge inspect Escrow storage-layout   # slots, offsets, types
```
```bash
forge inspect Escrow storage-layout   # slots, offsets, types
```
```bash
forge inspect Escrow storage-layout   # slots, offsets, types

╭--------------+-----------------------------+------+--------+-------+-----------------------╮
| Name         | Type                        | Slot | Offset | Bytes | Contract              |
+============================================================================================+
| beneficiary  | address                     | 0    | 0      | 20    | src/Escrow.sol:Escrow |
|--------------+-----------------------------+------+--------+-------+-----------------------|
| pledges      | mapping(address => uint256) | 1    | 0      | 32    | src/Escrow.sol:Escrow |
|--------------+-----------------------------+------+--------+-------+-----------------------|
| totalPledged | uint256                     | 2    | 0      | 32    | src/Escrow.sol:Escrow |
╰--------------+-----------------------------+------+--------+-------+-----------------------╯
```
````

</div>

<v-clicks at="1">

- **Slots follow declaration order** — parents first
- **Reorder or insert a variable** — every later slot shifts
- **Harmless on a fresh deploy**
- **Fatal on an upgrade** — new code reads old data in the wrong slots
- **Where is `goal`?**

</v-clicks>

<!--
- Not a day-one problem. It becomes the problem the moment you use proxies.
- [click] x4 Walk the list.
- Demo cue: run `forge inspect Escrow storage-layout` and find `pledges` and `totalPledged`.
- Same layout view connects to `cast storage` from earlier.
-->

---

# Break `Escrow` live

Ten minutes, three ways

<v-clicks depth="2">

1. **Loop** — add `backers` and `refundAll()`. Test with 10,000 pledgers. Watch the gas ⛽
2. **Rounding** — 2.5% fee on 40 wei, both ways. Predict first 🤔

</v-clicks>

<v-click>

Predict before we run it.

</v-click>

<!--
- Hands-on moment. Everyone follows along on their local anvil and `forge test`.
- [click] 1: add the loop. Run `forge test --gas-report -vvv`. Show it climbing, then failing at high counts.
- [click] 3: fee function with both orders. 40 wei gives 1 or 0.
- [click] Before each run, ask the room to predict. Keep it quick.
- If time runs short, drop step 3 and say it in words.
-->

---

# Peek in `Escrow` storage

````md magic-move
```bash
forge create src/Escrow.sol:Escrow \
    --private-key $senderPriK --broadcast \
    --constructor-args 1000000000000000000 1895172942
```
```bash
forge create src/Escrow.sol:Escrow \
    --private-key $senderPriK --broadcast \
    --constructor-args 1000000000000000000 1895172942
export instanceAddr=0x5FbDB2315678afecb367f032d93F642f64180aa3
```
```bash
export instanceAddr=0x5FbDB2315678afecb367f032d93F642f64180aa3
cast storage $instanceAddr 0
```
```bash
cast storage $instanceAddr 0

0x000000000000000000000000f39fd6e51aad88f6f4ce6ab8827279cfffb92266
```
```bash
cast storage $instanceAddr 0
cast send $instanceAddr "pledge()" \
  --value 0.01ether \
  --private-key $senderPriK```
```
```bash
cast send $instanceAddr "pledge()" \
  --value 0.01ether \
  --private-key $senderPriK

logs                 [{"address":"0x5fbdb2315678afecb367f032d93f642f64180aa3",
"topics":["0x2726ce6e3b7987cbbb10c5a55b44725526c540fbba590cfc20afab691fa45edf",
"0x000000000000000000000000f39fd6e51aad88f6f4ce6ab8827279cfffb92266"],
"data":"0x000000000000000000000000000000000000000000000000002386f26fc10000"
```
```bash
cast send $instanceAddr "pledge()" \
  --value 0.01ether \
  --private-key $senderPriK
cast index address $senderAddr 1
```
```bash
cast index address $senderAddr 1

0xa3c1274aadd82e4d12c8004c33fb244ca686dad4fcc8957fc5668588c11d9502
```
```bash
cast index address $senderAddr 1
cast storage $instanceAddr 0xa3c1274aadd82e4d12c8004c33fb244ca686dad4fcc8957fc5668588c11d9502
```
```bash
cast storage $instanceAddr 0xa3c1274aadd82e4d12c8004c33fb244ca686dad4fcc8957fc5668588c11d9502

0x000000000000000000000000000000000000000000000000002386f26fc10000
```
````

<v-clicks at="1" depth="2">

- `mapping(address => uint256) private pledges;`
- Redeploy, read the `private` value with `cast storage` 👀
  - `cast index address $senderAddr 1`.

</v-clicks>

---

# The classic: re-entrancy

The bug that drained The DAO (2016) and still bites today.

Cause: an external call hands control to *someone else* **before** you finish
updating your own state.

---

# Spot the bug

```solidity
function refund() external {
    uint256 amount = balances[msg.sender];
    require(amount > 0, "nothing to refund");

    (bool ok, ) = msg.sender.call{value: amount}(""); // ❌ call first
    require(ok, "transfer failed");

    balances[msg.sender] = 0;                          // ❌ update last
}
```

The `call` runs the caller's code — *before* the balance is zeroed.

---

# The attack loop

```mermaid
sequenceDiagram
  participant A as Attacker
  participant E as VulnerableEscrow
  A->>E: refund()
  E->>A: send ETH (call)
  Note over A: receive() fires
  A->>E: refund() again (balance still > 0!)
  E->>A: send ETH again
  Note over A,E: repeat until escrow is empty
```

---

# Prove it with a test

```solidity
function test_Attack_Drains_Vulnerable() public {
    // two honest backers deposit 10 ETH total
    // attacker seeds 1 ETH, re-enters
    assertEq(address(escrow).balance, 0);        // drained
    assertGt(address(attacker).balance, 1 ether); // profit
}
```

Green test = working exploit. Run it live.

---

# Fix 1 — Checks-Effects-Interactions

```solidity
function refund() external {
    uint256 amount = balances[msg.sender]; // Checks
    require(amount > 0, "nothing to refund");

    balances[msg.sender] = 0;              // ✅ Effects (BEFORE the call)

    (bool ok, ) = msg.sender.call{value: amount}(""); // Interactions
    require(ok, "transfer failed");
}
```

Re-entering now sees a zero balance. Attack dies.

---

# Fix 2 — a guard (defense in depth)

```solidity
import {ReentrancyGuard} from
  "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract SafeEscrow is ReentrancyGuard {
    function refund() external nonReentrant { ... }
}
```

<v-clicks depth="2">

- Found [here](https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts/utils/ReentrancyGuard.sol).
- Same attack now **reverts**. Prefer audited libraries over hand-rolled locks.
- Note the storage location [`StorageSlot`](https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts/utils/StorageSlot.sol):
  ```solidity
  // keccak256(abi.encode(uint256(keccak256("openzeppelin.storage.ReentrancyGuard")) - 1)) & ~bytes32(uint256(0xff))
  bytes32 private constant REENTRANCY_GUARD_STORAGE =
      0x9b779b17422d0df92223018b32b4d1fa46e071723d6817e2486d003becc55f00;
  ```

</v-clicks>

<!--
- Storage location: way to avoid overwrite.
-->

---

# Other classes to know

- **Access control** — who can call what? (`onlyOwner`, roles)
- **Unchecked external calls** — always handle the returned `bool`.
- **Pull over push** — let users *withdraw*, don't loop paying them out.
- **Oracle / price manipulation**, front-running — name them, flag for later.

---

# Events are your logs

Cheap, write-only, off-chain

```solidity
emit Pledged(msg.sender, msg.value);   // instead of pushing to an array
```

<v-clicks>

- **Cheaper than storage** — a log costs a fraction of a slot write
- **Contracts can't read them** — off-chain code can
- **Need a list of backers?** — emit an event, index it off-chain (→ Lesson 10)

</v-clicks>

<!--
- Remember the `backers` array that broke us? The fix for history is an event.
- [click] x3 Walk the list.
- Frontends and indexers read events. The contract never needs to.
-->

---

# Design for failure

Assume something will go wrong

<v-clicks>

- **Pause switch** — stop deposits when something smells. Who holds it? (OpenZeppelin `Pausable`)
- **Limits** — cap per-transaction or per-day withdrawals
- **Pull over push** — users withdraw, you don't loop
- **Reuse audited code** — OpenZeppelin before your own
- **Tests and audits cost more than features** — budget for them

</v-clicks>

<!--
- None of these stop a bug. They shrink the damage when one gets through.
- [click] x5 Walk the list.
- A pause switch is a power. Say who has it, and say it out loud to your users.
-->

---

# Habits that prevent most of this

- Checks-Effects-Interactions, always.
- Use **OpenZeppelin**; don't roll your own crypto or guards.
- Test the **revert paths** (Lesson 6).
- Get an **audit** before real value. Tools: `slither`, `forge` invariants.

---
layout: center
hide: true
---

# Take-home: honeypot challenge

A contract that *looks* safe and *looks* like free money.

Find the trap before you'd send ETH.
Write the test that proves it.

(Hint: read every external call and ask "who runs next?")

Then answer: **which of your server-side assumptions failed first, and why?**

Bring both to **Lesson 8 — Token standards**.
