// SPDX-License-Identifier: MIT
pragma solidity ^0.8.34;

import {Test} from "forge-std/Test.sol";
import {BadgeEscrow} from "./BadgeEscrow.sol";
import {BackerBadge} from "./BackerBadge.sol";
import {CampaignToken} from "./CampaignToken.sol";

contract BadgeEscrowTest is Test {
    BadgeEscrow internal escrow;
    BackerBadge internal badge;
    CampaignToken internal token;

    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");
    address internal carol = makeAddr("carol");

    uint256 internal constant GOAL = 1_000e18;
    uint256 internal constant DEADLINE = 1_900_000_000;

    function setUp() public {
        token = new CampaignToken(1_000_000e18);
        badge = new BackerBadge();
        escrow = new BadgeEscrow(token, badge, GOAL, DEADLINE);
        badge.transferOwnership(address(escrow));

        address[3] memory users = [alice, bob, carol];
        for (uint256 i; i < users.length; i++) {
            token.mint(users[i], 2_000e18);
            vm.prank(users[i]);
            token.approve(address(escrow), type(uint256).max);
        }
    }

    function test_ClaimBadge_AwardsOneBadge() public {
        vm.prank(alice);
        escrow.pledge(GOAL);

        vm.prank(alice);
        uint256 id = escrow.claimBadge();

        assertEq(badge.ownerOf(id), alice);
        assertEq(badge.balanceOf(alice), 1);
    }

    function test_ClaimBadge_Reverts_WhenGoalNotReached() public {
        vm.prank(alice);
        escrow.pledge(GOAL - 1);

        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(BadgeEscrow.GoalNotYetReached.selector, alice));
        escrow.claimBadge();
    }

    function test_ClaimBadge_Reverts_ForNonBacker() public {
        vm.prank(alice);
        escrow.pledge(GOAL);

        vm.prank(carol);
        vm.expectRevert(abi.encodeWithSelector(BadgeEscrow.NotABacker.selector, carol));
        escrow.claimBadge();
    }

    function test_ClaimBadge_Reverts_OnSecondClaim() public {
        vm.prank(alice);
        escrow.pledge(GOAL);
        vm.prank(alice);
        escrow.claimBadge();

        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(BackerBadge.AlreadyAwarded.selector, alice));
        escrow.claimBadge();
    }

    /// Transferring the badge away does not let the backer claim a new one.
    function test_ClaimBadge_Reverts_AfterTransferringBadge() public {
        vm.prank(alice);
        escrow.pledge(GOAL);
        vm.prank(alice);
        uint256 id = escrow.claimBadge();
        vm.prank(alice);
        badge.transferFrom(alice, bob, id);

        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(BackerBadge.AlreadyAwarded.selector, alice));
        escrow.claimBadge();
    }

    function test_Badge_CannotBeMintedDirectly() public {
        vm.prank(alice);
        vm.expectRevert();
        badge.mint(alice);
    }
}
