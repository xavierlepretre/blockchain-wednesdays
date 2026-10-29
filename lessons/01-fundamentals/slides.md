---
theme: default
title: "Lesson 1 — Blockchain fundamentals: the building blocks"
info: |
  In-person Ethereum & Solidity course.
  Lesson 1: the cryptographic and networking primitives a blockchain is built from
  — hashes, keys, signatures, Merkle trees, and the P2P protocol.
class: text-center
transition: slide-left
mdc: true
---

# Blockchain fundamentals

### The building blocks, before the buzzwords

Lesson 1 · Ethereum & Solidity for developers

---

# Why this lesson exists

<v-click>

Before we touch Ethereum, we assemble the primitives a blockchain is made of.

</v-click>
<v-click>

- **Hash functions** — tamper-evident fingerprints

</v-click>
<v-click>

- **Public-key cryptography** — identity without a central registrar

</v-click>
<v-click>

- **Digital signatures** — approve documents, authenticate without revealing the secret key

</v-click>
<v-click>

- **Merkle trees** — prove one item belongs to a huge set, cheaply

</v-click>
<v-click>

- **RLP** - deterministic encoding for Ethereum

</v-click>
<v-click>

- **P2P networking** — no server, no single point of failure

</v-click>
<v-click>

A blockchain is not one invention. It is these old, well-understood pieces combined in a new way.

</v-click>

<!--
- The invention of blockchain did not happen out of thin air.
- It is the result of a multitude of inventions that were combined together into a new form.
- Knowing them will help you intuit instead of second-guess.
- [click] These inventions happened over the years, decades even, and here is the important subset.
- You know functions.
- You have seen them for a long time.
- [click] Hash functions are a particular set of functions.
- They allow you prove, for instance, that 2 copies are identical.
- All without disclosing the potentially-large or confidential content.
- [click] Then, we have cryptography.
- You already have some concepts about it, for instance when you use HTTPS.
- Here we will be looking into some detail as to how it is used for signatures.
- And in effect act as a proto identity.
- [click] With this cryptography, we can then use it to sign documents.
- This means that we put our stamp of approval on them.
- And in particular, if this document is a transaction, i.e. a call to action, then this action is understood to be approved, endorsed.
- [click] We will also look at a specific use of hash functions.
- Where we create a tree all linked by hash.
- Which will be useful to prove belonging.
- [click] Then we will look at something a little bit close to the metal.
- That is: how do we encode something in a deterministic way so that different machines can reproduce the same things now and forever.
- [click] We will have a quick look at peer-to-peer networking which relies on no central authority.
- [click] So there you have it a blockchain is a combination of previous inventions.
-->

---
clicks: 7
---

# The one-sentence definition

A blockchain is an **append-only, replicated log**, shaped as a giant hash-graph, that strangers agree on **without a central authority**.

<v-clicks>

Each of today's primitives answers one question that definition raises:

</v-clicks>
<v-clicks>

| Question | Primitive |
| -------- | --------- |
| How do we detect tampering? | <span v-if="$clicks >= 3">**Hashes**</span> |
| How do we know who did what? | <span v-if="$clicks >= 4">**Keys + signatures**</span> |
| How do encode identical content? | <span v-if="$clicks >= 5">**RLP**</span> |
| How do we prove membership cheaply? | <span v-if="$clicks >= 6">**Merkle trees**</span> |
| How does the log spread with no server? | <span v-if="$clicks >= 7">**P2P protocol**</span> |

</v-clicks>

<!--
- Append-only log means that we only add to it. Never modify or delete.
- A hash graph means that all data is pointed at by its hash. No auto-incrementing `account_id`.
- The network reaches its state by consensus.
- There is no central authority that you trust and that tells you what the state is.
- [click] We can review what we will learn.
- Shout the answer.
-->

---
src: ./slides-hash.md
---

---
src: ./slides-keys.md
---

---
src: ./slides-tx.md
---

---
src: ./slides-merkle.md
---

---
src: ./slides-rlp.md
---

---
src: ./slides-p2p.md
---

---
src: ./slides-cons.md
---

---
layout: section
---

# 8. UTXO / Account model

How state is stored

---

## The statement: *Alice has 1 Coin*

A blockchain is a replicated state machine.<br/>
How is the state stored? Blockchains split along [2 models](https://www.alchemy.com/docs/utxo-vs-account-models):

- Unspent transaction output model, aka UTXO. Closest analogy: the bank note.
  - Bitcoin, Litecoin, Dogecoin, Corda, Cardano.
  - Let's expand your horizon.
- Account model. Closest analogy: the bank account.
  - Ethereum, Solana, Ripple
  - You will deal with it a lot.

---

## UTXO - Anatomy

```mermaid
graph LR
  subgraph UTXO
    S[Statement]
    UM[Unlock mechanism]
  end
```

<div v-click="1">

- If a bank note: *This is 1 dollar* // *Unlocked by bearer*.
  - Here bank note is not destroyed.

</div>
<div v-click="2">

- If Bitcoin: *This is 1* // *Unlocked by Alice signing this hash*.
  - Here unspent output becomes spent, aka is destroyed.

</div>
<div v-click="3">

- If Corda: *Alice accepts selling to Bob her share 0x1234 of 0x5678 for at least 4321 of token 0x90ab* // *Unlocked by Alice signing this hash and the transaction satisfies the smart contract governing the transitions of sale-acceptance-states*.
  - Here unspent output becomes spent, aka is destroyed.

</div>

---

## UTXO - Transaction

Alice sends 0.6 BTC to Bob

```mermaid
---
config:
  flowchart:
    nodeSpacing: 10
---
graph LR
  UTXO1["UTXO 1: 0.5 BTC<br/>Signed by Alice"] 
  UTXO2["UTXO 2: 0.3 BTC<br/>Signed by Alice"]
  TX["Bitcoin Tx"]
        
  %% Inputs
  UTXO1 -->|Spent as Input 0| TX
  UTXO2 -->|Spent as Input 1| TX
  %% Outputs
  TX -->|Output 0| UTXO3["UTXO 3: 0.6 BTC<br/>Signable by Bob"]
  TX -->|Output 1| UTXO4["UTXO 4: 0.19 BTC<br/>Signable by Alice"]
  TX -.->|Missing difference| Fee["What happens here?<br>0.01 BTC"]
   
  style UTXO1 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO2 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO3 fill:#bbf,stroke:#333,stroke-width:2px
  style UTXO4 fill:#bbf,stroke:#333,stroke-width:2px
  style Fee fill:#ddd,stroke:#333,stroke-dasharray: 5 5
  style TX fill:#f96,stroke:#333,stroke-width:2px
```

The protocol ensures that $sumSpent = sumCreated$<br/>
<span v-click="1">
Note the absence of blocks.<br/>
</span>
<span v-click="2">
The fee is the crumb that was purposely omitted by the transaction creator.
</span>

---

## UTXO - Transaction when put into blocks

```mermaid
---
config:
  flowchart:
    nodeSpacing: 20
---
graph LR
    subgraph "Block X < N"
        UTXO1["UTXO 1: 0.5 BTC<br/>Signable by Alice"] 
    end

    subgraph "Block Y < N"
        UTXO2["UTXO 2: 0.3 BTC<br/>Signable by Alice"]
    end

    subgraph Block N 
        TX["Bitcoin Transaction<br>(Total: 0.8 BTC)"]
        
        %% Inputs
        S01["UTXO 1's<br/>Alice Signature"] -->|Input 1| TX
        UTXO1 -->|Spent by<br/>Signature| S01
        S02["UTXO 2's<br/>Alice Signature"] -->|Input 2| TX
        UTXO2 -->|Spent by<br/>Signature| S02
        
        %% Outputs
        TX -->|Output 0| UTXO3["UTXO 3: 0.6 BTC<br/>Signable by Bob"]
        TX -->|Output 1| UTXO4["UTXO 4: 0.19 BTC<br/>Signable by Alice"]
        Th[Thin air] -->|Fee| Fee["UTXO 5: 0.01 BTC<br/>Signable by Miner"]
    end

    style UTXO1 fill:#f9f,stroke:#333,stroke-width:2px
    style UTXO2 fill:#f9f,stroke:#333,stroke-width:2px
    style UTXO3 fill:#bbf,stroke:#333,stroke-width:2px
    style UTXO4 fill:#bbf,stroke:#333,stroke-width:2px
    style Fee fill:#ddd,stroke:#333,stroke-dasharray: 5 5
    style TX fill:#f96,stroke:#333,stroke-width:2px
```

The unspent output may even come from the same block.<br/>
Notice only Alice signed both inputs.

---

## UTXO - Mixer

```mermaid
---
config:
  flowchart:
    nodeSpacing: 20
    rankSpacing: 20
---
graph LR
  UTXO1["0.5 BTC Signed by Alice1"] 
  UTXO2["0.5 BTC Signed by Bob1"]
  UTXO3["0.5 BTC Signed by Carol1"]
  TX["Bitcoin Tx"]
        
  %% Inputs
  UTXO1 --> TX
  UTXO2 --> TX
  UTXO3 --> TX
  %% Outputs
  TX --> UTXO4["0.495 BTC Signable by Alice2"]
  TX --> UTXO5["0.495 BTC Signable by Bob2"]
  TX --> UTXO6["0.495 BTC Signable by Carol2"]
   
  style UTXO1 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO2 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO3 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO4 fill:#bbf,stroke:#333,stroke-width:2px
  style UTXO5 fill:#bbf,stroke:#333,stroke-width:2px
  style UTXO6 fill:#bbf,stroke:#333,stroke-width:2px
  style TX fill:#f96,stroke:#333,stroke-width:2px
```

Who's who? 😷<br/>
It needs coordination to collect signatures from separate parties.

---

## UTXO - Corda example, Alice & Bob trade

```mermaid
---
config:
  flowchart:
    nodeSpacing: 10
    rankSpacing: 40
---
graph LR
  UTXO1["Ali accepts to sell<br/>share 0x01 of 0x02<br/>for 400 tokens of 0x03"] 
  UTXO2["Ali owns share 0x01 of 0x02"]
  UTXO3["Bob owns 500 tokens 0x03"]
  UTXO4["Bob accepts to buy<br/>share 0x01 of 0x02<br/>for 400 tokens of 0x03"] 
  TX["Corda Tx"]
        
  %% Inputs
  UTXO1 --> TX
  UTXO2 --> TX
  UTXO3 --> TX
  UTXO4 --> TX
  %% Outputs
  TX --> UTXO5["Ali owns<br/>400 tokens 0x03"]
  TX --> UTXO6["Bob owns<br/>share 0x01 of 0x02"]
  TX --> UTXO7["Bob owns<br/>100 tokens 0x03"]
   
  style UTXO1 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO2 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO3 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO4 fill:#f9f,stroke:#333,stroke-width:2px
  style UTXO5 fill:#bbf,stroke:#333,stroke-width:2px
  style UTXO6 fill:#bbf,stroke:#333,stroke-width:2px
  style UTXO7 fill:#bbf,stroke:#333,stroke-width:2px
  style TX fill:#f96,stroke:#333,stroke-width:2px
```

Coordination is operated by *flows*. The *accept* state is created by hand, and consumed in automation.<br/>
Allows requesting signature from recipient, to avoid dumping onto unsuspecting victims.

<!--
- Sometimes receiving something toxic can be bad, or be a tax event.
-->

---

## Account model - Anatomy

- ETH balance
  | Owner | ETH balance |
  | -------- | --------- |
  | Alice | 1 |
  | Bob | 2 |

<div v-if="$nav.clicks == 1">

- 0x01 Token
  | Owner | 0x01 balance |
  | -------- | --------- |
  | Alice | 1.2 |
  | Bob | 1 |

</div>
<div v-click="2">

- Accepts to let *spender* spend 0x01 Token
  | Owner | Spender | 0x01 allowance |
  | -------- | --------- | --------- |
  | Alice | Carol | 10 |
  | Bob | Dave | 100 |

</div>

---

## Account model - Transaction

Contains:

- From: Alice
- To: Token 0x01 smart contract
- CallData: 'please send 1 token to Bob'
- Signature: by Alice

<div v-click="1">

Notice:

- No mention of Alice's balance.
- An *ask*, no assured outcome.

</div>

---

## Account model - Transaction when put into 1 block

```mermaid
---
config:
  flowchart:
    nodeSpacing: 20
---
graph LR
  STATEIN["State before Tx:
  - Alice has 2 tokens
  - Bob has 1 token"] 
  STATEOUT["State after Tx:
  - Alice has 1 token
  - Bob has 2 tokens"] 
  BALIN["ETH balances before Tx:
  - Alice has 0.5 ETH"]

  subgraph TX[Ethereum Tx]
    DATAIN["Alice: please send 1 token to Bob"]
  end

  subgraph EVM
    SC["Token 0x01<br/>smart contract
    - Check balance
    - do + & -"]
  end

  %% Inputs
  STATEIN -->|Input state| EVM
  DATAIN -->|Input data| SC
  EVM -->|Output state| STATEOUT
  EVM -->|Emission| RECEIPT["Receipt, log"]
  EVM -.->|Compute<br/>metered| GAS["Gas calculation"]
  BALIN --->|Input state| GAS
  GAS -->|Output state| BALOUT

  BALOUT["ETH balances after Tx:
  - Alice has 0.4 ETH
  - Miner has 0.1 ETH"]
   
  style DATAIN fill:#f9f,stroke:#333,stroke-width:2px
  style TX fill:#f96,stroke:#333,stroke-width:2px
```

- Notice how state is changed during the transaction.
- The smart contract code decides what changes.
- The EVM itself has inputs and outputs.

---
layout: section
---

# 9. Transaction fees

Free as speech, not as beer

---

## Running computers, writing to disk, using the network

Constraints:

- Hundreds of computers running identical operations.
- To increase participation, *regular* computers should be able to run.

Outcome:

- Enforce limit on capacity, loosely called **blockspace**.
  - Bitcoin: block size
  - Ethereum: [gas limit](https://ycharts.com/indicators/ethereum_average_gas_limit)
- What is constrained can be priced. Auctioned even: ⚖️
  - How much does a user want their tx to be in the next block, really?
  - How much does a validator want to collect the fee on a given tx?
- Bitcoin let's a tx add a crumb that the miner can collect.

<!--
- What counts as regular is subjective.
-->

---

## Gas

Ethereum separates:

- Computation effort: `gas` / `totalGas`
- Price per unit of effort: `gasPrice` / gas per wei/ETH

Computation [effort](https://ethereum.org/developers/docs/evm/opcodes/):

- `ADD`: `3`, `MUL`: `5`, `PUSH`: `2` or `3`
- `MSTORE`: `(new_mem_size_words ^ 2 // 512) + (3 * new_mem_size_words) - Cmem(old_state)`
- `KECCAK256`: `30 + 6 * data_size_words + mem_expansion_cost`
- `SSTORE`: more than `2_300`, up to `20_000`. But also has gas refund. 🙃

---

## Gas reflections

- You pay for what you use.
- Caller decides max gas ready to consume.
- Stops runaway loops when caller's max gas is expended.
- A single price for a combo of disk, cpu, memory → it is as much an art as a science.

---

## Gas price reflections

- Caller decides max gas price to pay.
- Protocol defines floor price. If congestion, price ↗️, if free space, price ↘️.
  - Floor price is burned: macro incentive to slow usage when congestion.
- Gas priority fee is collected by validator: incentive to get ahead of others.

Attack vector:

- On some tx, you may lose if another tx executes before yours. Think automated exchange.
  - Your tx on mempool, attacker sends interstitial tx with higher priority fee.

---
layout: center
---

## Take-home

Pick any file on your machine.

1. Hash it with `sha256sum` (or `shasum -a 256`).
2. Change one character and hash it again. Watch the avalanche.
3. Ask yourself: *if a block header commits to a Merkle root, why can't anyone quietly edit an old transaction?*
4. Search for the zoo of consensuses.

Bring your answer to **Lesson 2 — Why Ethereum**.
