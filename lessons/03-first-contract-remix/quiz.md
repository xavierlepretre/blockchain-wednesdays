# Lesson 3 — Your first smart contract in Remix: quiz

5 multiple choice questions covering the compile → deploy → interact loop, the `Counter` contract, read vs write, deployment and invocation transactions, and payable functions.

Pick the single best answer for each question. Answers and explanations are at the bottom.

---

## Questions

**1. In the `Counter` contract, why does declaring `uint256 public number;` need no extra getter function?**

- A. Remix adds a getter in the UI, not in the contract
- B. The `public` keyword makes the compiler auto-generate a getter
- C. All state variables are readable only through `current()`
- D. The `pragma` line generates it

**2. What does marking a function `view` promise, and what does it allow?**

- A. It promises no state change, so it can be called for free without a transaction
- B. It promises to be callable only by the deployer
- C. It promises lower gas than any other function
- D. It promises the function runs on the Remix VM only

**3. What distinguishes a deployment transaction from a regular function call transaction?**

- A. It has a selector but no arguments
- B. It must be sent from a contract address
- C. It has no recipient and carries the bytecode, including the constructor
- D. It does not cost gas

**4. A constructor sets the initial value of `number`. What happens to the constructor code?**

- A. It is stored on-chain and runs on every call
- B. It runs once during the deploy transaction, then is discarded and not stored
- C. It runs only when `increment()` is first called
- D. It is stored but can only be called by the owner

**5. You attach ETH to a transaction calling a function that is not `payable`, then you add `payable` and retry. What should you understand about the ETH sent?**

- A. It goes back to the deployer automatically
- B. The contract instance gets its own balance, and the deployer has no right to it unless the code allows it
- C. It is burned immediately
- D. It stays in the sender's account until the next block

---

## Answer key

1. **B** — `public` on a state variable auto-generates a getter, so no boilerplate is needed.
2. **A** — `view` promises no state change, so it is a read call: no transaction, no gas cost.
3. **C** — A transaction without a recipient is a deployment. It carries the bytecode (with the constructor), and the returned address is where the contract lives. It still costs gas.
4. **B** — Constructor code is executed immediately in the deploy transaction, then discarded. The rest of the code is extracted and stored. Two instances can therefore share identical bytecode.
5. **B** — Without `payable` the call is rejected. With it, the instance holds its own balance. It is not yours, and deploying it gives you no right to the funds unless you coded that in. Effectively, it is lost forever.
