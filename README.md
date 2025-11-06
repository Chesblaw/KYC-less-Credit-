# KYC-less-Credit-
### On-Chain Reputation Lending Protocol

A decentralized credit layer that empowers users to access **fair, undercollateralized loans without traditional KYC**, leveraging **on-chain reputation** built from wallet behavior, transaction history, and DeFi participation.  

By combining **smart contracts**, **off-chain analysis**, **zero-knowledge proofs (ZKPs)**, and **decentralized governance**, the protocol introduces a new era of **privacy-preserving and trust-based lending** for Web3 users.

---

##  Real Pain Point

Access to DeFi loans today often requires **overcollateralization**, excluding users who lack large capital reserves.  
At the same time, **KYC requirements** alienate privacy-focused users and those in underbanked regions.  

There’s a growing need for **on-chain reputation systems** that replace centralized identity checks with **wallet-based trust scores**, enabling DeFi lending that’s both **permissionless** and **credit-aware**.

---

## Description

**KYC-less Credit** introduces a **Reputation-Based Credit Protocol** that evaluates users’ on-chain behavior and generates a **non-custodial credit score**.  
This score determines **Loan-to-Value (LTV)** ratios and access to lending pools, **reducing collateral requirements** for trusted participants — all without revealing sensitive identity data.

---

## ✨ Key Features

-  **Non-Custodial Reputation Scoring**  
  Built from wallet behavior: transaction frequency, DeFi participation, and repayment performance.

-  **Dynamic Borrow/Lend Pools**  
  Smart contracts automatically adjust **LTV ratios** and interest rates based on user reputation scores.

-  **Privacy-Preserving Proofs (ZK-SNARKs)**  
  Zero-knowledge proofs (via Circom) ensure reputation verification without exposing raw user data.

-  **Reputation-Weighted DAO Governance**  
  DAO members determine scoring logic, collateral parameters, and risk factors.

-  **Decentralized Data Storage**  
  User proof data and metadata stored on **IPFS** for censorship resistance and transparency.

-  **Security & Auditing Layer**  
  Built with **OpenZeppelin Security** patterns and **Defender** automation for contract monitoring and upgrades.

---

##  Tech Stack

| Layer | Technologies |
|-------|---------------|
| **Smart Contracts** | Solidity, Hardhat, OpenZeppelin |
| **Frontend** | Next.js, Tailwind CSS, shadcn/ui |
| **ZK Layer** | Circom (ZK-SNARK circuits) |
| **Storage** | IPFS (for decentralized, anonymized proofs) |
| **Governance** | DAO framework (ERC-20 + Snapshot integration) |
| **Security** | Audit-ready contract design |

---

##  Project Structure
```
├── contracts/ # Solidity smart contracts
│ ├── CreditScore.sol # Reputation scoring contract
│ ├── LendingPool.sol # Lending logic
│ ├── GovernanceDAO.sol # DAO governance
│ └── interfaces/ # Shared interfaces
│
├── circuits/ # Circom ZK-SNARK circuits
│ ├── score.circom
│ └── proof.circom
│
├── scripts/ # Hardhat deployment & verification
│ ├── deploy.js
│
├── frontend/ # Next.js frontend app
│ ├── app/ 
│ │ ├── dashboard/ # User dashboard
│ │ ├── borrow/ # Borrowing flow
│ │ ├── lend/ # Lending pools
│ │ ├── reputation/ # Reputation score visualization
│ │ ├── governance/ # DAO governance interface
│ │ └── layout.tsx
│ ├── components/ # Reusable UI (shadcn/ui)
│ ├── hooks/ # Wallet and score logic
│ ├── lib/ # API clients, utils, config
│ ├── public/ # Static assets
│ ├── constants/ # App constants
│ ├── next.config.js
│ └── tailwind.config.js
│
├── test/ # Hardhat & ZK tests
│ ├── credit.test.js
│ ├── pool.test.js
│ └── proof.test.js
│
├── .env.example 
├── hardhat.config.js 
├── package.json
├── tsconfig.json
└── README.md
```

---
