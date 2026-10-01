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

> Backers pledge ETH toward a goal.
> The owner can withdraw **only** once the goal is reached.

We'll meet each Solidity feature as the answer to a question this raises.

---

## "Track a balance per user?" → mapping

```solidity
mapping(address => uint256) public pledges;
uint256 public totalPledged;
```

- A mapping is a per-key storage slot.
- No length, no iteration — model around that.
- `public` → free getter.

---

## "Fixed config?" → immutable

```solidity
address public immutable owner;
uint256 public immutable goal;

constructor(uint256 _goal) {
    owner = msg.sender;
    goal  = _goal;
}
```

Set once in the constructor, then fixed and cheap to read.

---

## "Receive ETH?" → payable

```solidity
function pledge() external payable {
    if (msg.value == 0) revert ZeroPledge();
    pledges[msg.sender] += msg.value;
    totalPledged        += msg.value;
    emit Pledged(msg.sender, msg.value);
}
```

- `payable` = allowed to receive value
- `msg.value` = wei sent · `msg.sender` = the caller

---

## "How does my app know?" → events

```solidity
event Pledged(address indexed backer, uint256 amount);
```

- Contracts can't push to a UI. Apps **read logs**.
- `indexed` fields become **filterable** topics.

This is the hook for our front-end. (→ Lesson 10)

---

## "Restrict callers?" → modifiers + custom errors

```solidity
error NotOwner();

modifier onlyOwner() {
    if (msg.sender != owner) revert NotOwner();
    _;
}
```

Custom errors are cheaper than `require("long string")` and self-documenting.

---

## Sending ETH out

```solidity
function withdraw() external onlyOwner {
    if (totalPledged < goal) revert GoalNotReached(totalPledged, goal);
    uint256 amount = address(this).balance;
    (bool ok, ) = owner.call{value: amount}("");
    require(ok, "Escrow: transfer failed");
    emit Withdrawn(owner, amount);
}
```

<div class="mt-4 text-amber-400">

This `withdraw` is **deliberately naive**. We attack and fix it in Lesson 7.

</div>

---

## The state model

```mermaid
flowchart TD
  B1[Backer A] -->|pledge| P[pledges mapping]
  B2[Backer B] -->|pledge| P
  P --> TP[totalPledged]
  TP -->|>= goal?| W{withdraw}
  W -->|onlyOwner + goal met| O[owner gets balance]
```

---
layout: center
---

## Take-home

Add an `onlyOwner`-guarded
`setGoalReachedMessage(string)` + a public message string.

Small, but it drills **modifiers** and **storage**.
Keep it — we test it next lesson.
