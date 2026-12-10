# Distributed_Digital_Transactions_CA2

# UrbanMove Taxi — Distributed Digital Transactions (CA2)

**Student Number:** 2026810  
**Module:** Distributed Digital Transactions  
**Institution:** CCT College Dublin  
**Repository:** [2026810/Distributed_Digital_Transactions_CA2](https://github.com/2026810/Distributed_Digital_Transactions_CA2)

---

## 1. Project Overview

**UrbanMove Taxi** is a decentralized ride-hailing smart contract built in Solidity (`^0.8.0`) and deployed on a local Ethereum test blockchain using **Ganache**, **MetaMask**, and **Remix IDE**. The contract manages the complete lifecycle of a taxi ride—from fare escrow upon request to driver registration, ride acceptance, trip execution, and automated ETH settlement upon completion—accompanied by a Python (`web3.py`) verification script.

---

## 2. Repository Structure

```text
Distributed_Digital_Transactions_CA2/
├── Contracts/
│   └── UrbanMoveTaxi.sol       # Solidity smart contract implementing ride-hailing logic
├── Scripts/
│   ├── abi.json                # Compiled contract Application Binary Interface (ABI)
│   ├── interact.py             # Python (web3.py) script to verify contract state on Ganache
│   └── run.sh                  # Automated shell execution script
├── Screenshots/
│   ├── 01_compilation.png      # Remix IDE compilation evidence
│   ├── 02_deployment.png       # Contract deployment via MetaMask to Ganache
│   ├── 03_ride_lifecycle.png   # End-to-end ride state transitions in Remix
│   ├── 04_ganache_transactions.png # Ganache block & transaction ledger verification
│   ├── 05_python_interaction.png   # Terminal output from interact.py / run.sh
│   └── 06_github_repo.png      # Final GitHub repository structure
└── README.md                   # Project documentation and setup guide
