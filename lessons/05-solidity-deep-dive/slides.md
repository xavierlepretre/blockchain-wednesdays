---
theme: default
title: "Lesson 5 — Solidity deep dive"
info: |
  In-person Ethereum & Solidity course.
  Lesson 5: mappings, events, modifiers, errors, and the ether model —
  building the running example.
class: text-center
transition: slide-left
mdc: true
---

# Solidity deep dive

### Building the running example: a crowdfunding Escrow

Lesson 5 · Ethereum & Solidity for developers

---

## Today's problem

As a project:

> - Someone, the owner, creates a crowdfunding goal for their benefit.
> - Backers pledge ETH toward a goal.
> - The owner can withdraw **only** once the goal is reached.
> - More constraints?

We'll meet each Solidity feature as the answer to a question this raises.

Start now to think about which extra constraints are necessary.

<!--
- What goes into the smart contract. What goes off-chain, with what link perhaps? A hash?
-->

---

## New empty project

Have Forge scaffold an empty project:

````md magic-move
```bash
forge init escrow --empty

Initializing...
...
    Initialized forge project

```
```bash
forge init escrow --empty
touch escrow/src/Escrow.sol
```
````

<div v-click="1">

We start work in `escrow/src/Escrow.sol`.

</div>

---

## The basic elements of the contract

The simple stuff:

````md magic-move
```solidity
// Escrow.sol
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.34;

contract Escrow {
    constructor() {
    }
}
```
```solidity
contract Escrow {
    constructor() {
    }
}
```
```solidity
contract Escrow {
    uint256 public goal; // How do we set it?

    constructor() {
    }
}
```
```solidity
contract Escrow {
    uint256 public goal;

    constructor(uint256 _goal) {
        goal = _goal;
    }
}
```
````

- We start with the frame. Remix is a good tool today for quick compilation errors.

<div v-click="1">

- There is a funding goal, that's a number. Where does it go?
  - <span v-if="$nav.clicks >= 2"> `public` means anyone can read it, **not** modify it.</span>
  - <span v-if="$nav.clicks >= 2"> Remember too: there is no private storage anyway.</span>

</div>
<div v-click="3">

- The owner sets it at construction.

</div>
<div v-click="4">

> Any comment about this goal and its lifecycle?

</div>

<!--
- Will the goal change?
-->

---

## The goal does not change

How do we express that? Choice:

| Feature | read/write | `constant` | `immutable` |
| --- | --- | --- | --- |
| Value assignment | assigned at deployment-time | hardcoded at compile-time | dynamically assigned at deployment-time |
| How EVM stores it | in storage | in bytecode | in bytecode |
| Gas efficiency | expensive | cheap | cheap |
| Use cases | modifiable | fixed math values | values unique to instance |

Our pick:

````md magic-move
```solidity
    uint256 public ???? goal;
```
```solidity
    uint256 public immutable goal;
```
````

---

## The smart contract's account and balance

Who controls what.

- The smart contract instance has an address and a balance.
- ETH sent to this address, gets credited to it.

<div v-click="1">

- The code is the only arbiter of what happens to this balance. Just as it is for storage.

</div>
<div v-click="2">

- The deployer / owner of the smart contract controls the code, not the balance.

</div>
<div v-click="3">

- Deployed code is immutable, so think now.

</div>
<div v-click="4">

```mermaid
flowchart LR
  B1[Backer A] -->|Sends ETH pledge| P[contract<br/>balance]
  B3[Backer X] -->|Sends ETH pledge| P
  O[Deployer] --> |Sends<br/>retrieve<br/>command|P
  P --> |Sends ETH| O
```

</div>

---

## Retrieving the ETH pledged

Warning: we are moving ETH, this is where we need to be careful and think adversarially.

````md magic-move
```solidity
contract Escrow {
    function withdraw() public { // Basic function declaration
    }
}
```
```solidity
function withdraw() public {
}
```
```solidity
function withdraw() public {
    uint256 amount = address(this).balance;
}
```
```solidity
function withdraw() public {
    uint256 amount = address(this).balance;
    (bool ok, ) = msg.sender.call{value: amount}("");
}
```
```solidity
function withdraw() public {
    uint256 amount = address(this).balance;
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, "Escrow: withdraw failed");
}
```
````

- Yes, yes, we have not thought about sending ETH to the escrow yet.

<div v-click="1">

- What and how much do we withdraw?

</div>
<div v-click="2">

- Because we collected ETH, the base token, the balance is what we use.
- To whom do we send it?

</div>
<div v-click="3">

- To the function caller, right? After all, only the sender will call this function, right?? 
- `.call` sends data bytes to the address, here `""`. With optional params like `value`.

</div>
<div v-click="4">

- Also, as a good habit, we confirm that it went as expected.
- `require` reverts the transaction when not satisfied.

</div>
<div class="mt-4 text-amber-400">
<div v-click="5">

- This `withdraw` is not only incomplete, but it is also **deliberately naive**. We attack and fix it in Lesson 7.

</div>
</div>

<!--
- Adversarially: anyone can call this function.
- `.call` sends all remaining gas minus the necessary for returning the function.
-->

---

## Define an idiomatic error

Strings can be expensive. We can pass structured data in errors.

````md magic-move
```solidity
contract Escrow {
    function withdraw() public {
        uint256 amount = address(this).balance;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "Escrow: withdraw failed");
    }
}
```
```solidity
error SendFailed(address recipient);

contract Escrow {
    function withdraw() public {
        uint256 amount = address(this).balance;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "Escrow: withdraw failed");
    }
}
```
```solidity
error SendFailed(address recipient);

contract Escrow {
    function withdraw() public {
        uint256 amount = address(this).balance;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, SendFailed(msg.sender));
    }
}
```
````

<div v-click="1">

- Define a custom error. Byte result is same as a function.
- Nested in the contract or not.

</div>
<div v-click="2">

- Use the custom error.

</div>

---

## We said *once the goal is reached*

We need another requirement:

````md magic-move
```solidity
function withdraw() public {
    uint256 amount = address(this).balance;
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
```solidity
error GoalNotReached(uint256 amount, uint256 goal);

function withdraw() public {
    uint256 amount = address(this).balance;
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
```solidity
error GoalNotReached(uint256 amount, uint256 goal);

function withdraw() public {
    uint256 amount = address(this).balance;
    require(goal <= amount, GoalNotReached(amount, goal));
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
````

<div v-click="2">

- If the goal is not reached, the transaction reverts.

</div>
<div v-click="3">

- Do we want to withdraw only `goal`, or `amount`? Pros and cons.

</div>
<div v-click="4">

- Premature optimisation: save `goal` into memory. Why?

</div>
<div v-click="5">

- What important restriction have we forgot?

</div>

---

## Only the owner should be able to withdraw

How to go about it? How do we define an owner? Who is the owner?

<div v-click="1">

````md magic-move
```solidity
```
```solidity
contract Escrow {
    uint256 public immutable goal;

    constructor(uint256 _goal) {
        goal = _goal;
    }
}
```
```solidity
contract Escrow {
    uint256 public immutable goal;
    address public immutable owner;

    constructor(uint256 _goal) {
        goal = _goal;
    }
}
```
```solidity
contract Escrow {
    uint256 public immutable goal;
    address public immutable owner;

    constructor(uint256 _goal, address _owner) {
        goal = _goal;
        owner = _owner;
    }
}
```
```solidity
contract Escrow {
    uint256 public immutable goal;
    address public immutable owner;

    constructor(uint256 _goal) {
        goal = _goal;
        owner = msg.sender;
    }
}
```
````

</div>
<div v-click="2">

- We need to know the owner to check on `withdraw`. In the *future*.
  - Deploy transaction != withdraw transaction.

</div>
<div v-click="3">

- Any problem with passing the `owner` in the constructor?

</div>
<div v-click="4">

- `msg.sender` is more idiomatic, avoids errors.
  - What is this `msg`?
  - <span v-if="$nav.clicks >= 5"> Who is `msg.sender` in case of a nested transaction?</span>

</div>
<div v-click="5"></div>

<!--
- Talk about `msg` and `block`.
-->

---

## With that, enforce owner withdrawal

When withdrawing.

````md magic-move
```solidity
function withdraw() public {
    uint256 amount = address(this).balance;
    require(goal <= amount, GoalNotReached(amount, goal));
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
```solidity
error NotOwner(address owner);

function withdraw() public {
    require(msg.sender == owner, NotOwner(owner));
    uint256 amount = address(this).balance;
    require(goal <= amount, GoalNotReached(amount, goal));
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
```solidity
error NotOwner(address owner);

modifier onlyOwner() {
    require(msg.sender == owner, NotOwner(owner));
    _; // The rest of the other modifiers and the function call
}

function withdraw() public {
    require(msg.sender == owner, NotOwner(owner));
    uint256 amount = address(this).balance;
    require(goal <= amount, GoalNotReached(amount, goal));
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
```solidity
error NotOwner(address owner);

modifier onlyOwner() {
    require(msg.sender == owner, NotOwner(owner));
    _; // The rest of the other modifiers and the function call
}

function withdraw() public onlyOwner {
    uint256 amount = address(this).balance;
    require(goal <= amount, GoalNotReached(amount, goal));
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
````

<div v-click="1">

- At the start, so that it is gated.
- Such prerequisite is a regular occurence.

</div>
<div v-click="2">

- We can define a `modifier`.

</div>
<div v-click="3">

- And use it.

</div>

---

## Time to make it possible to deposit funds

Multiple deposits, first idea.

````md magic-move
```solidity
contract Escrow {
}
```
```solidity
contract Escrow {
    receive() external payable {
    }
}
```
```solidity
contract Escrow {
    receive() external payable {
    }
    fallback() external {
    }
}
```
```solidity
contract Escrow {
    receive() external payable {
    }
}
```
````

<div v-click="1">

- A donor sends ETH directly to the smart contract address. Use the default functions.

</div>
<div v-click="2">

- Remember the function selector? No, or an unknown, selector -> `fallback` or `receive`.
- Pros and cons?

</div>
<div v-click="3">

- What are the failure modes of the contract?
- How to mitigate?

</div>

<!--
- Failure: Goal not reached.
- Failure: nobody withdraws after goal reached.
-->

---

## Genius idea, or bad idea?

Last donor past the goal, executes the send:

````md magic-move
```solidity
contract Escrow {
    receive() external payable {
    }
}
```
```solidity
contract Escrow {
    receive() external payable {
        uint256 amount = address(this).balance;
        if (goal <= amount) {
            (bool ok, ) = msg.sender.call{value: amount}("");
            require(ok, SendFailed(msg.sender));
        }
    }
}
```
```solidity
contract Escrow {
    receive() external payable {
        uint256 amount = address(this).balance;
        if (goal <= amount) {
            (bool ok, ) = owner.call{value: amount}("");
            require(ok, SendFailed(msg.sender));
        }
    }
}
```
```solidity
contract Escrow {
//    receive() external payable {
//    }
}
```
````

<div v-click="1">

- Balance updated before invoking `receive`, good.
- Any problem with this code?

</div>
<div v-click="2">

- `owner`, not `msg.sender` obviously.
  - In this invocation, `msg.sender` is the donor, not the owner.
- Pros and cons?

</div>
<div v-click="3">

- Let's do it right.

</div>

---

## Track a balance per user → mapping

Failure mode: goal not reached, or withdraw not executed.

````md magic-move
```solidity
contract Escrow {
    uint256 public immutable goal;
    address public immutable owner;
    // Map each donor to their pledge
}
```
```solidity
contract Escrow {
    uint256 public immutable goal;
    address public immutable owner;
    mapping(address => uint256) public pledges;
}
```
````

<div v-click="1">

- A mapping is a per-key storage slot. No initialisation.
- `public` → free getter: as if `pledges(donorAddress) returns(uint256)`.

</div>
<div v-click="2">

- [Storage location](https://docs.soliditylang.org/en/latest/internals/layout_in_storage.html#mappings-and-dynamic-arrays): deterministic, with hash.

</div>

---

## Receive ETH → payable

We receive and keep track.

````md magic-move
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;
}
```
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;

    function pledge() external payable {
        // TODO
    }
}
```
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;
 
    function pledge() external payable {
        pledges[msg.sender] = msg.value;
    }
}
```
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;

    function pledge() external payable {
        pledges[msg.sender] += msg.value;
    }
}
```
````

<div v-click="1">

- `payable` = allowed to receive value

</div>
<div v-click="2">

- `msg.value` = wei sent · `msg.sender` = the caller. Any future problem?

</div>
<div v-click="3">

- Need to make sure it works when it's called multiple times. Or gate it with a `require`.
  - Also, Solidity checks for `uint` [overflow](https://docs.soliditylang.org/en/latest/080-breaking-changes.html#silent-changes-of-the-semantics).

</div>

<!--
- Touch on why `payable` was invented.
-->

---

## How does my app know? → events

Something that informs the outside world of interesting junctures.

````md magic-move
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;

    function pledge() external payable {
        pledges[msg.sender] += msg.value;
    }
}
```
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;
    event Pledged(address backer, uint256 amount);

    function pledge() external payable {
        pledges[msg.sender] += msg.value;
    }
}
```
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;
    event Pledged(address backer, uint256 amount);

    function pledge() external payable {
        pledges[msg.sender] += msg.value;
        emit Pledged(msg.sender, msg.value);
    }
}
```
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;
    event Pledged(address indexed backer, uint256 amount);

    function pledge() external payable {
        pledges[msg.sender] += msg.value;
        emit Pledged(msg.sender, msg.value);
    }
}
```
````

- Contracts can't push to a UI. Apps **read logs**. Log entries appear in the transaction receipt.

<div v-click="2">

- Where is **my** `Pledged` event? Reading the logs of many blocks is time-consuming.

</div>
<div v-click="3">

- `indexed` fields become **filterable** topics. → Bloom filter.
- This is the hook for our front-end. (→ Lesson 10)
- Even more performant: off-chain indexing.

</div>

---

## Emit a pledge of 0?

This pollutes the logs. Design decision. Fix?

````md magic-move
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;
    event Pledged(address indexed backer, uint256 amount);

    function pledge() external payable {
        pledges[msg.sender] += msg.value;
        emit Pledged(msg.sender, msg.value);
    }
}
```
```solidity
error ZeroPledge();

contract Escrow {
    mapping(address => uint256) public pledges;
    event Pledged(address indexed backer, uint256 amount);

    function pledge() external payable {
        require(0 < msg.value, ZeroPledge());
        pledges[msg.sender] += msg.value;
        emit Pledged(msg.sender, msg.value);
    }
}
```
````

<div v-click="1">

* Gate with a `require`.

</div>

---

## How much total has been pledged?

We have the contract's balance.

````md magic-move
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;

    function pledge() external payable {
        require(0 < msg.value, ZeroPledge());
        pledges[msg.sender] += msg.value;
        emit Pledged(msg.sender, msg.value);
    }
}
```
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;

    function pledge() external payable {
        require(0 < msg.value, ZeroPledge());
        pledges[msg.sender] += msg.value;
        emit Pledged(msg.sender, msg.value);
    }

    function totalPledged() view external returns (uint256) {
        // Loop through pledges?
    }
}
```
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;
    address[] public donors;

    function pledge() external payable {
        require(0 < msg.value, ZeroPledge());
        pledges[msg.sender] += msg.value;
        donors.push(msg.sender); // Pushing twice?
        emit Pledged(msg.sender, msg.value);
    }

    function totalPledged() view external returns (uint256) {
        uint256 total = 0;
        for (uint i = 0; i < donors.length; i++) {
            total += pledges[donors[i]];
        }
        return total;
    }
}
```
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;
    uint256 public totalPledged;

    function pledge() external payable {
        require(0 < msg.value, ZeroPledge());
        pledges[msg.sender] += msg.value;
        totalPledged += msg.value;
        emit Pledged(msg.sender, msg.value);
    }
}
```
````

- The contract's balance can increase by other means: self-destruct, and sending pre-deploy.

<div v-click="2">

- Cannot loop through a mapping. Should loop through an array only when you know what you are doing. Why not here? -> $O(n)$.

</div>
<div v-click="3">

- We keep a running number. Usual pattern. $O(1)$ as much as possible.
- Should we modify `withdraw` with `msg.sender.call{value: totalPledged}("")`?

</div>

---

## Design decision - go above goal?

Here we do not add more.

````md magic-move
```solidity
contract Escrow {
    mapping(address => uint256) public pledges;
    uint256 public totalPledged;

    function pledge() external payable {
        require(0 < msg.value, ZeroPledge());
        pledges[msg.sender] += msg.value;
        totalPledged += msg.value;
        emit Pledged(msg.sender, msg.value);
    }
}
```
```solidity
error GoalReached();

contract Escrow {
    mapping(address => uint256) public pledges;
    uint256 public totalPledged;

    function pledge() external payable {
        require(0 < msg.value, ZeroPledge());
        require(totalPledged < goal, GoalReached());
        pledges[msg.sender] += msg.value;
        totalPledged += msg.value;
        emit Pledged(msg.sender, msg.value);
    }
}
```
````

<div v-click="1">

- Here we let the last donor get past the goal. Pros and cons?

</div>
<div v-click="2">

- If we do not want to go above, we need a mechanism to return the change.
  - Send back immediately? Or keep track of it for withdrawal?

</div>

---

## What if the owner never withdraws?

It is bad practice to have deadlocked situations.

````md magic-move
```solidity
contract Escrow {
    ...
    uint256 public totalPledged;

    constructor(uint256 _goal) {
        goal = _goal;
        owner = msg.sender;
    }

    function pledge() external payable {
        require(0 < msg.value, ZeroPledge());
        require(totalPledged < goal, GoalReached());
        pledges[msg.sender] += msg.value;
        totalPledged += msg.value;
        emit Pledged(msg.sender, msg.value);
    }
}
```
```solidity
contract Escrow {
    ...
    uint256 public totalPledged;
    uint256 public immutable deadline;

    constructor(uint256 _goal, uint256 _deadline) {
        goal = _goal;
        owner = msg.sender;
        deadline = _deadline;
    }

    function pledge() external payable {
        require(0 < msg.value, ZeroPledge());
        require(totalPledged < goal, GoalReached());
        pledges[msg.sender] += msg.value;
        totalPledged += msg.value;
        emit Pledged(msg.sender, msg.value);
    }
}
```
```solidity
error DeadlinePassed();

contract Escrow {
    uint256 public immutable deadline;

    constructor(uint256 _goal, uint256 _deadline) {
        ...
        deadline = _deadline;
    }

    function pledge() external payable {
        require(0 < msg.value, ZeroPledge());
        require(totalPledged < goal, GoalReached());
        require(block.timestamp <= deadline, DeadlinePassed());
        pledges[msg.sender] += msg.value;
        totalPledged += msg.value;
        emit Pledged(msg.sender, msg.value);
    }
}
```
````

<div v-if="$nav.clicks === 0">

- What mechanism?

</div>
<div v-click="1">

- Time-based. Which time? Pros and cons?

</div>
<div v-click="2">

- When using `<=` or `<`, think about conflict with the withdraw.

</div>

<!--
- Talk about block number as a deadline.
-->

---

## Design decision - allow withdraw after deadline?

<span v-if="$nav.clicks === 0">If yes:</span><span v-if="$nav.clicks === 1">If no:</span>

````md magic-move
```solidity
function withdraw() public onlyOwner {
    uint256 amount = address(this).balance;
    require(goal <= amount, GoalNotReached(amount, goal));
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
```solidity
function withdraw() public onlyOwner {
    uint256 amount = address(this).balance;
    require(goal <= amount, GoalNotReached(amount, goal));
    require(block.timestamp <= deadline, DeadlinePassed());
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
````

<div v-click="1">

- Race conditions? Pros and cons?
- Better with 2 deadlines?

</div>

---

## Refund mechanism

For when the deadline has passed.

````md magic-move
```solidity
function refund() external {
    // TODO
}
```
```solidity
function refund() external { // Naïve and bad
    uint256 amount = pledges[msg.sender];
}
```
```solidity
function refund() external { // Naïve and bad
    uint256 amount = pledges[msg.sender];
    require(0 < amount, ZeroPledge());
}
```
```solidity
function refund() external { // Naïve and bad
    uint256 amount = pledges[msg.sender];
    require(0 < amount, ZeroPledge());
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
```solidity
function refund() external { // Naïve and bad
    uint256 amount = pledges[msg.sender];
    require(0 < amount, ZeroPledge());
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
    pledges[msg.sender] = 0;
    totalPledged -= amount;
}
```
```solidity
function refund() external {
    uint256 amount = pledges[msg.sender];
    require(0 < amount, ZeroPledge());
    pledges[msg.sender] = 0;
    totalPledged -= amount;
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
```solidity
function refund() external {
    // Checks
    uint256 amount = pledges[msg.sender];
    require(0 < amount, ZeroPledge());
    // Effects
    pledges[msg.sender] = 0;
    totalPledged -= amount;
    // Interactions
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
```solidity
function refund() external {
    uint256 amount = pledges[msg.sender];
    require(0 < amount, ZeroPledge());
    pledges[msg.sender] = 0;
    totalPledged -= amount;
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
}
```
```solidity
event Refunded(address indexed donor, uint256 amount);

function refund() external {
    uint256 amount = pledges[msg.sender];
    require(0 < amount, ZeroPledge());
    pledges[msg.sender] = 0;
    totalPledged -= amount;
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
    emit Refunded(msg.sender, amount);
}
```
```solidity
error DeadlineNotPassed();
event Refunded(address indexed donor, uint256 amount);

function refund() external {
    uint256 amount = pledges[msg.sender];
    require(0 < amount, ZeroPledge());
    require(deadline < block.timestamp, DeadlineNotPassed());
    pledges[msg.sender] = 0;
    totalPledged -= amount;
    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, SendFailed(msg.sender));
    emit Refunded(msg.sender, amount);
}
```
````

<div v-if="$nav.clicks === 0">

- Exercise time!

```mermaid
flowchart LR
  B1[Backer A] -->|Sends ETH pledge| P[contract<br/>balance]
  B3[Backer X] -->|Sends ETH pledge| P
  P --> |Refunds ETH| B1
  P --> |Refunds ETH| B3
```

</div>
<div v-if="$nav.clicks === 1">

- How much to refund?

</div>
<div v-if="$nav.clicks === 1 || $nav.clicks === 2">

- Accept `0`?

</div>
<div v-if="$nav.clicks === 2">

- Better reject `0`.

</div>
<div v-if="$nav.clicks === 3">

- Send it.

</div>
<div v-if="$nav.clicks === 4">

- Adjust storage.

<div class="mt-4 text-amber-400">

- Reentrancy attack! See lesson 7.

</div>
</div>
<div v-click="5">

- Fixed.

</div>
<div v-click="6">

- Design pattern: **Checks / Effects / Interactions**.

</div>
<div v-click="8">

- Notify too.

</div>
<div v-if="$nav.clicks === 8">

- Anything missing?

</div>
<div v-click="9">

- Prevent in and out at will.

</div>

---

## The state model

```mermaid
flowchart LR
  B1[Backer A] -->|pledge| P[pledges<br/>mapping]
  B2[Backer B] -->|pledge| P
  P --> TP[totalPledged]
  TP -->|>= goal?| W{withdraw}
  W -->|onlyOwner<br/>+<br/>goal met| O[owner gets<br/>balance]
  TP -->|>= deadline?| R{refund}
  R -->|pledge<br/>refunded| B[each backer]
```

---
layout: center
---

## Take-home

1. Add a *withdrawn* event. Make sure only the history of events can inform on the current state.

1. After a withdraw, the pledge values are still up but are misleading. What can be done about that? Reflect on keeping the smart contract's state always understandable from a snapshot.

1. Add an `onlyOwner`-guarded `setGoalReachedMessage(string)` + a public message string.
  Small, but it drills **modifiers** and **storage**.
  Keep it — we test it next lesson.

1. Bonus: Add a function that transfers the pledge attribution to another donor address.