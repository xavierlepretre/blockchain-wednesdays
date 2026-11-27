// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title BackerBadge — an ERC-721 (NFT) awarded to campaign backers
/// @notice Same standards idea as ERC-20, but each token is unique (a distinct id + owner).
/// @dev The token id IS the backer's address, so one address can never be awarded two badges:
///      minting the same id twice is impossible, even after the badge has been transferred.
contract BackerBadge is ERC721, Ownable {
    error AlreadyAwarded(address backer);

    constructor() ERC721("Backer Badge", "BADGE") Ownable(msg.sender) {}

    /// @notice Award the badge to `to`. Owner-only (the owner will be the escrow).
    function mint(address to) external onlyOwner returns (uint256 id) {
        id = uint256(uint160(to));
        require(_ownerOf(id) == address(0), AlreadyAwarded(to));
        _mint(to, id);
    }
}
