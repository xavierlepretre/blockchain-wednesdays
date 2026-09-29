// The ABI is the contract's interface — the same JSON `forge build` wrote to
// `out/Escrow.sol/Escrow.json` (the "abi" field). `as const` lets viem infer
// exact types for function names, args, and return values.
export const escrowAbi = [
  {
    type: "function",
    name: "goal",
    stateMutability: "view",
    inputs: [],
    outputs: [{ name: "", type: "uint256" }],
  },
  {
    type: "function",
    name: "totalPledged",
    stateMutability: "view",
    inputs: [],
    outputs: [{ name: "", type: "uint256" }],
  },
  {
    type: "function",
    name: "pledges",
    stateMutability: "view",
    inputs: [{ name: "", type: "address" }],
    outputs: [{ name: "", type: "uint256" }],
  },
  {
    type: "function",
    name: "pledge",
    stateMutability: "payable",
    inputs: [],
    outputs: [],
  },
  {
    type: "event",
    name: "Pledged",
    inputs: [
      { name: "backer", type: "address", indexed: true },
      { name: "amount", type: "uint256", indexed: false },
    ],
  },
] as const;

// Paste the address you deployed & verified in Lesson 8.
export const ESCROW_ADDRESS = "0xYourDeployedEscrowAddressHere" as const;
