// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title BackerBadge — an ERC-721 (NFT) preview
/// @notice A collectible badge for campaign backers. Same standards idea as
///         ERC-20, but each token is unique (a distinct id + owner).
/// @dev Take-home target: wire this into the campaign so backers can mint one.
contract BackerBadge is ERC721, Ownable {
    uint256 private _nextId;

    constructor() ERC721("Backer Badge", "BADGE") Ownable(msg.sender) {}

    /// @notice Mint the next badge to `to`. Returns the new token id.
    function mint(address to) external onlyOwner returns (uint256 id) {
        id = _nextId++;
        _safeMint(to, id);
    }
}
