---
layout: section
---

# 8. UTXO vs Account models

How state is stored

---

# The statement: *Alice has 1 Coin*

How do we encode this?

<v-clicks depth="3">

- A blockchain: a replicated state machine.
- How is the state stored?
- Blockchains split along [2 models](https://www.alchemy.com/docs/utxo-vs-account-models):
  - Unspent transaction output model, aka **UTXO**:
    - Closest analogy: the bank note.
    - Bitcoin, Litecoin, Dogecoin, Corda, Cardano.
    - Let's expand your horizon.
  - **Account** model:
    - Closest analogy: the bank account.
    - Ethereum, Solana, Ripple
    - You will deal with it a lot.

</v-clicks>

<!--
- [click]
- [click]
-->

---

# UTXO - Anatomy

```mermaid
graph LR
  subgraph UTXO
    S[Statement]
    UM[Unlock mechanism]
  end
```

<v-clicks depth="2">

- If a bank note: *This is 1 dollar* // *Unlocked by bearer*.
  - Here bank note is not destroyed.
- If Bitcoin: *This is 1* // *Unlocked by Alice signing this hash*.
  - Here unspent output becomes spent, aka is destroyed.
- If Corda: *Alice accepts selling to Bob her share 0x1234 of 0x5678 for at least 4321 of token 0x90ab* // *Unlocked by Alice signing this hash and the transaction satisfies the smart contract governing the transitions of sale-acceptance-states*.
  - Here unspent output becomes spent, aka is destroyed.

</v-clicks>

<!--
- We cover UTXO to expand your horizon.
-->

---

# UTXO - Transaction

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

<v-clicks>

- The protocol ensures that $sumSpent \overset{?}{=} sumCreated$.
- Note the absence of blocks for explaining.
- The fee is the crumb that was purposely omitted by the transaction creator.

</v-clicks>

<!--
- A 0.5 BTC bank note
- And a 0.3 BTC bank note
- [click:3] Now let's look at when put this in blocks.
-->

---

# UTXO - Transaction when put into blocks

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
        TX -->|Output 1| UTXO3["UTXO 3: 0.6 BTC<br/>Signable by Bob"]
        TX -->|Output 2| UTXO4["UTXO 4: 0.19 BTC<br/>Signable by Alice"]
        Th[Thin air] -->|Fee| Fee["UTXO 5: 0.01 BTC<br/>Signable by Miner"]
    end

    style UTXO1 fill:#f9f,stroke:#333,stroke-width:2px
    style UTXO2 fill:#f9f,stroke:#333,stroke-width:2px
    style UTXO3 fill:#bbf,stroke:#333,stroke-width:2px
    style UTXO4 fill:#bbf,stroke:#333,stroke-width:2px
    style Fee fill:#ddd,stroke:#333,stroke-dasharray: 5 5
    style TX fill:#f96,stroke:#333,stroke-width:2px
```

<v-clicks depth="2">

- The unspent output may even come from the same block.
- Notice the miner fee.
- Notice only Alice signed both inputs.
  - 2 signatures, same _"address"_.
  - Not always like this.
  - Mixing addresses -> tracking, deanonymising.

</v-clicks>

---

# UTXO - Mixer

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

<v-clicks>

- Who's who? 😷. Anonymiser.
- Difficulty: signature coordination and collection from separate parties.

</v-clicks>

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
Allows requesting signature from recipient, to avoid dumping onto unsuspecting victims.<br/>
Note how the states state facts.

<!--
- Sometimes receiving something toxic can be bad, or be a tax event.
- That's why we have accept states.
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

<!--
- Fact: allowed to spend, stored account-like.
-->

---

## Account model - Transaction

<v-clicks depth="2">

- Contains:
  - From: Alice
  - To: Token 0x01 smart contract
  - CallData: 'please send 1 token to Bob'
  - Signature: by Alice
- Notice:
  - No mention of Alice's balance.
  - An *ask* to action, no assured outcome.

</v-clicks>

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

<v-clicks>

- Notice how state is changed during the transaction.
- The smart contract code decides what changes.
- The EVM itself has inputs and outputs.

</v-clicks>