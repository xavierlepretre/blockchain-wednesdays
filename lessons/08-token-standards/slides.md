---
theme: default
title: "Lesson 7 — Token standards (ERC-20 / ERC-721)"
info: |
  In-person Ethereum & Solidity course.
  Lesson 7: why standards enable composability; build an ERC-20 and preview an NFT.
class: text-center
transition: slide-left
mdc: true
---

# Token standards

### ERC-20 & ERC-721 — the power of a shared interface

Lesson 7 · Ethereum & Solidity for developers

---

## Why standards?

A **standard** is a shared interface everyone agrees to implement.

- Every wallet, exchange, and dApp already speaks ERC-20.
- Your token works everywhere **on day one** — no integrations to beg for.
- Composability: contracts plug into each other like Lego.

---

## ERC-20 is just an interface

```solidity
function totalSupply() external view returns (uint256);
function balanceOf(address) external view returns (uint256);
function transfer(address to, uint256 amount) external returns (bool);
function approve(address spender, uint256 amount) external returns (bool);
function transferFrom(address from, address to, uint256 amount) external returns (bool);
```

Implement these correctly → the whole ecosystem accepts you.

---

## Don't roll your own

You *could* implement all of that by hand.

You shouldn't. Subtle bugs (approve races, return-value quirks) have burned
projects for years.

Inherit the **audited** OpenZeppelin implementation. (Recall Lesson 6.)

---

## Our token in ~15 lines

```solidity
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract CampaignToken is ERC20, Ownable {
    uint256 public immutable cap;

    constructor(uint256 cap_)
        ERC20("Campaign Token", "CMP") Ownable(msg.sender) { cap = cap_; }

    function mint(address to, uint256 amount) external onlyOwner {
        require(totalSupply() + amount <= cap, "cap");
        _mint(to, amount);
    }
}
```

We only add **policy**: a cap and owner-only minting.

---

## Deploy & poke it

```bash
forge install OpenZeppelin/openzeppelin-contracts
# deploy to anvil, then:
cast send <TOKEN> "mint(address,uint256)" <ADDR> 1000e18 --private-key <KEY> ...
cast call <TOKEN> "balanceOf(address)(uint256)" <ADDR> ...
cast call <TOKEN> "symbol()(string)" ...
```

Import the token address into MetaMask — the wallet just *knows* it.

---

## Approve / transferFrom

```mermaid
sequenceDiagram
  participant U as User
  participant T as Token
  participant D as DApp / spender
  U->>T: approve(D, 100)
  U->>D: "please pull my tokens"
  D->>T: transferFrom(U, D, 100)
  T-->>D: ok (allowance permitting)
```

The pattern behind every DEX swap and staking deposit.

---

## ERC-721: unique instead of fungible

```solidity
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract BackerBadge is ERC721, Ownable {
    uint256 private _nextId;
    constructor() ERC721("Backer Badge", "BADGE") Ownable(msg.sender) {}
    function mint(address to) external onlyOwner returns (uint256 id) {
        id = _nextId++;
        _safeMint(to, id);
    }
}
```

Same standards idea; each token is a distinct id + owner.

---
layout: center
---

## Take-home

Deploy `CampaignToken` to Sepolia, mint yourself some,
and **import it into MetaMask**.

Stretch: mint a `BackerBadge` NFT and view it in your wallet.

Next lesson: deploy scripts, verification, and key safety.
