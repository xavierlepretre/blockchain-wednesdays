# Prerequisites & Setup

Complete this **before Lesson 3**. Lessons 1–2 run entirely in the browser, but
setting up early means you won't lose class time to installation.

> If any step fails and you can't fix it before class, use the
> **[GitHub Codespaces fallback](#fallback-github-codespaces)** so one broken
> laptop doesn't stall the room.

## 1. A browser wallet (needed from Lesson 1)

Install [MetaMask](https://metamask.io/) as a browser extension.

- Create a new wallet. **Write your seed phrase on paper.** Never type it into a
  website, never commit it, never share it.
- Use a **fresh wallet for this course only** — do not use a wallet that holds
  real funds.
- Add the **Sepolia** test network (recent MetaMask shows test networks under
  the network dropdown → "Show test networks").
- Get test ETH from a Sepolia faucet (we'll point to a working one in Lesson 1;
  faucets change often).

## 2. Node.js (needed from Lesson 3, required for slides & front-end)

Install the current LTS of [Node.js](https://nodejs.org/) (v20+).

```bash
node --version   # should print v20.x or later
npm --version
```

## 3. Foundry (needed from Lesson 3)

Foundry is the contract toolchain: `forge` (build/test), `cast` (CLI calls),
`anvil` (local chain).

### macOS / Linux

```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

### Windows

Use **WSL2** (Ubuntu) and follow the macOS / Linux steps inside it.

### Verify

```bash
forge --version
cast --version
anvil --version
```

## 4. A code editor

[VS Code](https://code.visualstudio.com/) with these extensions:

- **Solidity** (Juan Blanco or Nomic Foundation)
- Your usual TypeScript setup (for the Lesson 9 front-end)

## Fallback: GitHub Codespaces

If local setup fails, open the course repo in a
[GitHub Codespace](https://github.com/features/codespaces). A devcontainer with
Node.js and Foundry pre-installed lets you follow every lesson in the browser.

## Self-check before Lesson 3

- [ ] MetaMask installed, Sepolia added, test ETH received
- [ ] `node --version` prints v20+
- [ ] `forge --version` works
- [ ] `anvil` starts and prints a list of dev accounts (Ctrl-C to stop)
