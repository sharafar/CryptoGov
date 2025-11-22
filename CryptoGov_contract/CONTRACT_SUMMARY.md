# CryptoGov Smart Contract

## Overview
A token-weighted governance protocol for DeFi and blockchain networks enabling community-driven parameter decisions and protocol evolution voting on the Stacks blockchain.

## Key Features

### 1. Governance Token (gov-token)
- Fungible token that represents voting power
- Token holders can participate in governance decisions
- Voting power is proportional to token holdings

### 2. Proposal System
- **Create Proposals**: Requires minimum 1,000,000 tokens (1 token with 6 decimals)
- **Proposal Duration**: ~10 days (1440 blocks)
- **Quorum Requirement**: 20% of total supply must vote
- **Pass Threshold**: 51% of votes must be in favor

### 3. Voting Mechanism
- Token-weighted voting (1 token = 1 vote)
- One vote per address per proposal
- Votes are final and cannot be changed
- Voting power is based on balance at time of vote

### 4. Proposal Lifecycle
1. **Active**: Proposal is open for voting
2. **Passed**: Quorum reached and majority voted in favor
3. **Rejected**: Did not meet quorum or majority
4. **Executed**: Passed proposal has been executed

## Public Functions

### Token Management
- `mint(amount, recipient)` - Mint governance tokens (owner only)
- `transfer(amount, sender, recipient)` - Transfer governance tokens

### Governance
- `create-proposal(title, description, parameter-key, parameter-value)` - Create a new proposal
- `vote(proposal-id, vote-for)` - Vote on an active proposal
- `finalize-proposal(proposal-id)` - Finalize voting after period ends
- `execute-proposal(proposal-id)` - Execute a passed proposal
- `set-parameter(key, value)` - Set protocol parameters (owner only)

## Read-Only Functions
- `get-balance(account)` - Get token balance
- `get-total-supply()` - Get total token supply
- `get-proposal(proposal-id)` - Get proposal details
- `get-vote(proposal-id, voter)` - Get vote details
- `get-proposal-count()` - Get total number of proposals
- `get-parameter(key)` - Get protocol parameter value
- `check-quorum(proposal-id)` - Check if quorum reached
- `is-winning(proposal-id)` - Check if proposal is winning
- `get-voting-power(account)` - Get voting power of address

## Protocol Parameters
The contract supports dynamic protocol parameters that can be changed through governance:
- `min-stake` - Minimum stake requirement
- `reward-rate` - Reward rate percentage
- `cooldown-period` - Cooldown period in blocks

## Error Codes
- `u100` - Owner only operation
- `u101` - Proposal not found
- `u102` - Already voted on this proposal
- `u103` - Proposal expired
- `u104` - Proposal not active
- `u105` - Insufficient tokens
- `u106` - Proposal not passed
- `u107` - Proposal already executed
- `u108` - Invalid parameter
- `u109` - Unauthorized

## Security Features
- Owner-only minting to prevent unauthorized token creation
- One vote per address to prevent double voting
- Time-locked proposals with defined voting periods
- Quorum requirements to ensure broad participation
- Separation of proposal finalization and execution

## Compilation Status
✅ Contract compiles successfully with Clarinet
✅ Clarity version 3
✅ No compilation errors

## Next Steps
1. Write comprehensive unit tests
2. Deploy to testnet for testing
3. Conduct security audit
4. Deploy to mainnet

---
Generated for CryptoGov v1.0.0
