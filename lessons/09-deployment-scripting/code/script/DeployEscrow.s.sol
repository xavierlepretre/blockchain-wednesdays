// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import {Escrow} from "../src/Escrow.sol";

/// @title DeployEscrow — a repeatable deployment script
/// @notice Deploys the Escrow with a configurable goal, from a key held in the
///         environment (never hard-coded, never committed).
/// @dev Dry run (local):
///        anvil
///        forge script script/DeployEscrow.s.sol --rpc-url http://127.0.0.1:8545
///
///      Real deploy + verify (Sepolia):
///        forge script script/DeployEscrow.s.sol \
///          --rpc-url $SEPOLIA_RPC_URL \
///          --account deployer \        # a keystore account, not a raw key
///          --broadcast \
///          --verify --etherscan-api-key $ETHERSCAN_API_KEY
contract DeployEscrow is Script {
    function run() external returns (Escrow escrow) {
        // Constructor arg comes from the environment, with a sane default.
        uint256 goal = vm.envOr("ESCROW_GOAL", uint256(10 ether));

        // Everything between start/stop is broadcast as real transactions
        // (when --broadcast is set) signed by the chosen account.
        vm.startBroadcast();
        escrow = new Escrow(goal);
        vm.stopBroadcast();

        console2.log("Escrow deployed at:", address(escrow));
        console2.log("Goal (wei):", goal);
    }
}
