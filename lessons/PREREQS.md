# Prerequisites & Setup

Setup is now split per lesson, so you only install what each lesson needs, when
you need it. Complete everything **before Lesson 3** — Lessons 1–2 run entirely
in the browser, but setting up early means you won't lose class time to
installation.

## What to set up, and when

| When | What | Where |
| ---- | ---- | ----- |
| Before Lesson 1 | Browser wallet (MetaMask + Sepolia + test ETH) | [`01-why-ethereum/PREREQS.md`](./01-why-ethereum/PREREQS.md) |
| Before Lesson 3 | Node.js, Foundry, code editor (+ Codespaces fallback) | [`03-foundry-local/PREREQS.md`](./03-foundry-local/PREREQS.md) |

> If any step fails and you can't fix it before class, use the
> **[GitHub Codespaces fallback](./03-foundry-local/PREREQS.md#fallback-github-codespaces)**
> so one broken laptop doesn't stall the room.

## Full self-check before Lesson 3

- [ ] MetaMask installed, Sepolia added, test ETH received
- [ ] `node --version` prints v20+
- [ ] `forge --version` works
- [ ] `anvil` starts and prints a list of dev accounts (Ctrl-C to stop)
