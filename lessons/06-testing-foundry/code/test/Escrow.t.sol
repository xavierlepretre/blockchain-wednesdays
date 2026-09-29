// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Escrow} from "../src/Escrow.sol";

/// @title Escrow tests
/// @notice Demonstrates forge test basics and the core vm cheatcodes.
/// @dev Run with:  forge test -vvv        (add --gas-report for gas)
contract EscrowTest is Test {
    Escrow internal escrow;

    // Named test actors. `makeAddr` gives a deterministic labelled address.
    address internal owner = makeAddr("owner");
    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");

    uint256 internal constant GOAL = 10 ether;

    /// @notice Runs before every test. Fresh contract each time → isolation.
    function setUp() public {
        // Deploy as `owner` so msg.sender in the constructor is `owner`.
        vm.prank(owner);
        escrow = new Escrow(GOAL);
    }

    // --- Happy path ----------------------------------------------------------

    function test_Pledge_RecordsDeposit() public {
        vm.deal(alice, 1 ether); // give alice some ETH
        vm.prank(alice);
        escrow.pledge{value: 1 ether}();

        assertEq(escrow.pledges(alice), 1 ether);
        assertEq(escrow.totalPledged(), 1 ether);
    }

    function test_Pledge_EmitsEvent() public {
        vm.deal(alice, 1 ether);

        // Expect the exact event on the next call.
        vm.expectEmit(true, false, false, true, address(escrow));
        emit Escrow.Pledged(alice, 1 ether);

        vm.prank(alice);
        escrow.pledge{value: 1 ether}();
    }

    function test_Withdraw_TransfersToOwner_WhenGoalReached() public {
        // Fund the goal from two backers.
        vm.deal(alice, 6 ether);
        vm.deal(bob, 4 ether);
        vm.prank(alice);
        escrow.pledge{value: 6 ether}();
        vm.prank(bob);
        escrow.pledge{value: 4 ether}();

        uint256 before = owner.balance;
        vm.prank(owner);
        escrow.withdraw();

        assertEq(owner.balance, before + GOAL);
        assertEq(address(escrow).balance, 0);
    }

    // --- Reverts (the important half) ----------------------------------------

    function test_Pledge_Reverts_OnZeroValue() public {
        vm.prank(alice);
        vm.expectRevert(Escrow.ZeroPledge.selector);
        escrow.pledge{value: 0}();
    }

    function test_Withdraw_Reverts_WhenNotOwner() public {
        vm.prank(alice);
        vm.expectRevert(Escrow.NotOwner.selector);
        escrow.withdraw();
    }

    function test_Withdraw_Reverts_WhenGoalNotReached() public {
        vm.deal(alice, 1 ether);
        vm.prank(alice);
        escrow.pledge{value: 1 ether}();

        vm.prank(owner);
        // Custom error carries data — match it precisely.
        vm.expectRevert(
            abi.encodeWithSelector(Escrow.GoalNotReached.selector, 1 ether, GOAL)
        );
        escrow.withdraw();
    }

    // --- Fuzzing (stretch) ---------------------------------------------------

    /// @notice `amount` is randomised by the fuzzer across many runs.
    function testFuzz_Pledge_AccumulatesTotal(uint96 amount) public {
        vm.assume(amount > 0);
        vm.deal(alice, amount);

        vm.prank(alice);
        escrow.pledge{value: amount}();

        assertEq(escrow.totalPledged(), amount);
        assertEq(escrow.pledges(alice), amount);
    }
}
