---
theme: default
title: "Lesson 5 — Testing with Foundry"
info: |
  In-person Ethereum & Solidity course.
  Lesson 5: forge test, cheatcodes, reverts, gas, and a taste of fuzzing.
class: text-center
transition: slide-left
mdc: true
---

# Testing with Foundry

### Because on-chain bugs are forever

Lesson 5 · Ethereum & Solidity for developers

---

## Why testing matters *more* here

- **Immutable** — you can't hotfix deployed code.
- **Adversarial** — someone is paid to break it.
- **Real money** — the bug has a bounty on it.

Tests are how you find it *before* it's on-chain.

---

## Tests are contracts too

```solidity
import {Test} from "forge-std/Test.sol";
import {Escrow} from "../src/Escrow.sol";

contract EscrowTest is Test {
    Escrow escrow;
    address owner = makeAddr("owner");

    function setUp() public {
        vm.prank(owner);
        escrow = new Escrow(10 ether); // fresh before EVERY test
    }
}
```

---

## The `vm` cheat panel

Things impossible on a real chain:

- `vm.prank(addr)` — be someone else for the next call
- `vm.deal(addr, amount)` — hand out ETH
- `vm.expectRevert(...)` — assert a failure
- `vm.expectEmit(...)` — assert an event

---

## Happy path

```solidity
function test_Pledge_RecordsDeposit() public {
    vm.deal(alice, 1 ether);
    vm.prank(alice);
    escrow.pledge{value: 1 ether}();

    assertEq(escrow.pledges(alice), 1 ether);
    assertEq(escrow.totalPledged(), 1 ether);
}
```

---

## Reverts are half the spec

```solidity
function test_Withdraw_Reverts_WhenNotOwner() public {
    vm.prank(alice);
    vm.expectRevert(Escrow.NotOwner.selector);
    escrow.withdraw();
}
```

Custom error **with data**? Match it precisely:

```solidity
vm.expectRevert(
  abi.encodeWithSelector(Escrow.GoalNotReached.selector, 1 ether, 10 ether)
);
```

---

## What are we testing?

```mermaid
flowchart TD
  S[setUp: fresh Escrow as owner] --> H[pledge records + emits]
  S --> W[withdraw at goal pays owner]
  S --> R1[revert: zero pledge]
  S --> R2[revert: not owner]
  S --> R3[revert: before goal]
  S --> F[fuzz: totals accumulate]
```

---

## Gas & fuzzing

```bash
forge test --gas-report      # storage writes dominate (recall Lesson 1)
```

```solidity
function testFuzz_Pledge(uint96 amount) public {
    vm.assume(amount > 0);
    vm.deal(alice, amount);
    vm.prank(alice);
    escrow.pledge{value: amount}();
    assertEq(escrow.totalPledged(), amount);
}
```

Hundreds of random inputs, automatically.

---
layout: center
---

## Take-home

Full coverage of your `Escrow`,
including last lesson's `setGoalReachedMessage`.

Add one test that **fails if the goal check is removed.**

Next lesson: we break it on purpose.
