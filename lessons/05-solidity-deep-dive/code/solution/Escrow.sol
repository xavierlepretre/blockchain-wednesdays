// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title Escrow — the running example (solution)
/// @notice A simple crowdfunding escrow. Backers deposit ETH toward a goal.
///         The owner can withdraw only once the goal is reached.
/// @dev Intentionally NOT yet hardened. We attack and fix it in Lesson 6.
contract Escrow {
    // --- State ---------------------------------------------------------------

    address public immutable owner;
    uint256 public immutable goal;

    /// @notice How much each backer has pledged, in wei.
    mapping(address => uint256) public pledges;

    /// @notice Total pledged across all backers.
    uint256 public totalPledged;

    // --- Events --------------------------------------------------------------

    /// @notice Emitted on every successful pledge. `indexed` makes `backer`
    ///         filterable by off-chain apps (→ Lesson 9).
    event Pledged(address indexed backer, uint256 amount);

    /// @notice Emitted when the owner withdraws the raised funds.
    event Withdrawn(address indexed to, uint256 amount);

    // --- Errors --------------------------------------------------------------
    // Custom errors are cheaper than require-strings and self-documenting.

    error ZeroPledge();
    error NotOwner();
    error GoalNotReached(uint256 pledged, uint256 goal);

    // --- Modifiers -----------------------------------------------------------

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    // --- Constructor ---------------------------------------------------------

    constructor(uint256 _goal) {
        owner = msg.sender;
        goal = _goal;
    }

    // --- Functions -----------------------------------------------------------

    /// @notice Back the campaign with ETH. `payable` lets it receive value.
    function pledge() external payable {
        if (msg.value == 0) revert ZeroPledge();

        pledges[msg.sender] += msg.value;
        totalPledged += msg.value;

        emit Pledged(msg.sender, msg.value);
    }

    /// @notice Owner withdraws all funds once the goal is reached.
    /// @dev NOTE: naive on purpose. Lesson 6 revisits the withdrawal pattern.
    function withdraw() external onlyOwner {
        if (totalPledged < goal) revert GoalNotReached(totalPledged, goal);

        uint256 amount = address(this).balance;
        (bool ok, ) = owner.call{value: amount}("");
        require(ok, "Escrow: transfer failed");

        emit Withdrawn(owner, amount);
    }
}
