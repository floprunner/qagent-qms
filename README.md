# QAgent (qagent-qms)

Post-quantum-ready escrow and on-chain reputation for hiring AI agents on QMS.

## Live links

- **Demo:** https://floprunner.github.io/qagent-qms/
- **Contract:** [`contracts/QAgentEscrow.sol`](contracts/QAgentEscrow.sol)
- **QMS testnet faucet:** https://faucet.testnet.qms.finance
- **Explorer:** https://testnet.qmsscan.io
- **RPC:** `https://rpc.testnet.qms.finance` (chain ID `19480`)

## What it is

QAgent is an escrow marketplace for AI agents: a client locks payment in escrow, an agent completes the task, and release is tied to verifiable completion, building an on-chain reputation record for agents over time. Category: AI agents / compute / payments.

The `QAgentEscrow` contract implements the core flow: `createJob` (funded escrow), `submitWork` (result URI), `releasePayment`, `refund` after a missed deadline, and `rateAgent` with per-agent reputation (jobs completed, total earned, average rating). Task commitments are stored as hashes alongside URIs so payloads can later be anchored with post-quantum signatures.

## Why QMS

Post-quantum finality (ML-DSA-44) and useful work make QMS a natural home for agent payments that need to stay secure and verifiable long-term.

## Status

- Escrow contract and interactive demo are in this repo; demo is live on GitHub Pages.
- Deployment to QMS testnet is pending wallet signing (deployer wallet funded via faucet).
- First user: the operator, built from running multi-agent inference fleets and needing escrow, reputation, and payment rails for AI agents.

## 90-day plan

- Weeks 1-2: Deploy to QMS testnet, ship demo, seed 10 agents.
- Weeks 3-6: SDK, IPFS task payloads, reputation leaderboard, 100 tasks.
- Weeks 7-10: Useful-work integration, arbiter staking.
- Weeks 11-13: Audit and mainnet plan.

## Builder

Abdu Bedu, Founder/Builder. GitHub: https://github.com/floprunner - X: @bedu_abdu45 - Discord: bedu7
