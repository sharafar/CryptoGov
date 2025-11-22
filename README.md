# CryptoGov

A token-weighted governance protocol for DeFi and blockchain networks enabling community-driven parameter decisions and protocol evolution voting.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions Documentation](#contract-functions-documentation)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [Error Codes](#error-codes)
- [License](#license)

## Overview

CryptoGov is a decentralized governance smart contract built on the Stacks blockchain using Clarity. It implements a democratic voting mechanism where governance token holders can create, vote on, and execute proposals to modify protocol parameters. The system ensures fair representation through token-weighted voting, quorum requirements, and time-locked voting periods.

## Features

### Governance Token System
- **Native Fungible Token**: Built-in governance token (gov-token) that represents voting power
- **Token Management**: Secure minting and transfer functionality
- **Proportional Voting**: Voting power directly proportional to token holdings (1 token = 1 vote)

### Proposal Management
- **Community Proposals**: Any token holder with sufficient tokens can create governance proposals
- **Minimum Threshold**: 1,000,000 tokens required to create a proposal (prevents spam)
- **Flexible Parameters**: Proposals can modify any protocol parameter through on-chain voting
- **Rich Metadata**: Support for proposal titles (100 chars) and descriptions (500 chars UTF-8)

### Democratic Voting Process
- **Token-Weighted Voting**: Voting power based on token balance at time of vote
- **One Vote Per Address**: Each address can vote once per proposal
- **Immutable Votes**: Votes cannot be changed once cast
- **Transparent Results**: All votes are publicly visible on-chain

### Security & Governance
- **Time-Locked Voting**: 1,440 block voting period (approximately 10 days)
- **Quorum Requirements**: 20% of total token supply must participate
- **Super Majority**: 51% approval threshold for proposals to pass
- **Multi-Stage Process**: Separate finalization and execution steps for safety

### Protocol Parameters
The following parameters can be modified through governance:
- `min-stake`: Minimum stake requirement for protocol participation
- `reward-rate`: Protocol reward distribution rate
- `cooldown-period`: Time delay for certain protocol operations

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Smart Contract Language**: Clarity 3
- **Contract Type**: Governance and Token Management

### Governance Parameters
- **Proposal Duration**: 1,440 blocks (~10 days with 10-minute block times)
- **Minimum Proposal Tokens**: 1,000,000 (1 token with 6 decimals)
- **Quorum Percentage**: 20% of total supply
- **Pass Threshold**: 51% of votes in favor
- **Token Decimals**: 6

### Proposal States
1. **Active (status: 1)**: Proposal is open for voting
2. **Passed (status: 2)**: Quorum reached and majority voted in favor
3. **Rejected (status: 3)**: Failed to meet quorum or majority requirements
4. **Executed (status: 4)**: Passed proposal has been executed on-chain

### Data Structures

#### Proposal
```clarity
{
  proposer: principal,
  title: (string-ascii 100),
  description: (string-utf8 500),
  votes-for: uint,
  votes-against: uint,
  start-block: uint,
  end-block: uint,
  status: uint,
  executed: bool,
  parameter-key: (string-ascii 50),
  parameter-value: uint
}
```

#### Vote
```clarity
{
  vote-amount: uint,
  vote-for: bool
}
```

## Installation

### Prerequisites
- Node.js (v16 or higher)
- Clarinet (latest version)
- npm or yarn package manager

### Setup Instructions

1. **Clone the Repository**
```bash
git clone <repository-url>
cd CryptoGov
```

2. **Install Dependencies**
```bash
cd CryptoGov_contract
npm install
```

3. **Verify Installation**
```bash
clarinet --version
```

### Development Environment

The project includes the following development tools:
- **Clarinet SDK**: v3.6.0 - Stacks smart contract development framework
- **Vitest**: v3.2.4 - Testing framework
- **Stacks Transactions**: v7.2.0 - Transaction building library

### Project Structure
```
CryptoGov/
├── CryptoGov_contract/
│   ├── contracts/
│   │   └── CryptoGov.clar       # Main governance contract
│   ├── tests/                    # Test files
│   ├── package.json              # Node dependencies
│   ├── tsconfig.json             # TypeScript configuration
│   └── CONTRACT_SUMMARY.md       # Contract summary
└── README.md                     # This file
```

## Usage Examples

### 1. Minting Governance Tokens

Only the contract owner can mint initial governance tokens.

```clarity
;; Mint 10 tokens (10,000,000 with 6 decimals) to a recipient
(contract-call? .CryptoGov mint u10000000 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### 2. Transferring Tokens

Token holders can transfer their governance tokens to other addresses.

```clarity
;; Transfer 5 tokens to another address
(contract-call? .CryptoGov transfer
  u5000000
  tx-sender
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

### 3. Creating a Proposal

Create a governance proposal to change a protocol parameter.

```clarity
;; Propose to change the reward rate to 10%
(contract-call? .CryptoGov create-proposal
  "Increase Reward Rate"
  "This proposal increases the protocol reward rate from 5% to 10% to incentivize more participation"
  "reward-rate"
  u10)
```

### 4. Voting on a Proposal

Vote on an active proposal using your token balance.

```clarity
;; Vote in favor of proposal #1
(contract-call? .CryptoGov vote u1 true)

;; Vote against proposal #2
(contract-call? .CryptoGov vote u2 false)
```

### 5. Finalizing a Proposal

After the voting period ends, finalize the proposal to determine the outcome.

```clarity
;; Finalize proposal #1 after voting period
(contract-call? .CryptoGov finalize-proposal u1)
```

### 6. Executing a Passed Proposal

Execute a proposal that has been finalized and passed.

```clarity
;; Execute proposal #1 to apply parameter changes
(contract-call? .CryptoGov execute-proposal u1)
```

### 7. Querying Information

```clarity
;; Get token balance
(contract-call? .CryptoGov get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get proposal details
(contract-call? .CryptoGov get-proposal u1)

;; Check if quorum is reached
(contract-call? .CryptoGov check-quorum u1)

;; Check if proposal is winning
(contract-call? .CryptoGov is-winning u1)

;; Get total supply
(contract-call? .CryptoGov get-total-supply)

;; Get voting power
(contract-call? .CryptoGov get-voting-power 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get protocol parameter
(contract-call? .CryptoGov get-parameter "reward-rate")
```

## Contract Functions Documentation

### Public Functions

#### Token Management

**`mint`**
```clarity
(define-public (mint (amount uint) (recipient principal)))
```
Mints new governance tokens to a recipient address.
- **Access**: Contract owner only
- **Parameters**:
  - `amount`: Number of tokens to mint (in micro-units)
  - `recipient`: Principal address to receive tokens
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-invalid-parameter`

**`transfer`**
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal)))
```
Transfers governance tokens between addresses.
- **Access**: Sender must be tx-sender
- **Parameters**:
  - `amount`: Number of tokens to transfer
  - `sender`: Address sending tokens
  - `recipient`: Address receiving tokens
- **Returns**: `(ok true)` on success
- **Errors**: `err-unauthorized`, `err-insufficient-tokens`

#### Governance Functions

**`create-proposal`**
```clarity
(define-public (create-proposal
  (title (string-ascii 100))
  (description (string-utf8 500))
  (parameter-key (string-ascii 50))
  (parameter-value uint)))
```
Creates a new governance proposal.
- **Access**: Any address with minimum tokens
- **Parameters**:
  - `title`: Proposal title (max 100 ASCII characters)
  - `description`: Proposal description (max 500 UTF-8 characters)
  - `parameter-key`: Protocol parameter to modify
  - `parameter-value`: New value for the parameter
- **Returns**: `(ok proposal-id)` with new proposal ID
- **Errors**: `err-insufficient-tokens`, `err-invalid-parameter`

**`vote`**
```clarity
(define-public (vote (proposal-id uint) (vote-for bool)))
```
Casts a vote on an active proposal.
- **Access**: Any token holder
- **Parameters**:
  - `proposal-id`: ID of the proposal to vote on
  - `vote-for`: true for yes, false for no
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-found`, `err-already-voted`, `err-insufficient-tokens`, `err-proposal-not-active`, `err-proposal-expired`

**`finalize-proposal`**
```clarity
(define-public (finalize-proposal (proposal-id uint)))
```
Finalizes a proposal after the voting period ends.
- **Access**: Anyone can finalize after voting period
- **Parameters**:
  - `proposal-id`: ID of the proposal to finalize
- **Returns**: `(ok bool)` indicating if proposal passed
- **Errors**: `err-not-found`, `err-proposal-not-active`, `err-proposal-expired`

**`execute-proposal`**
```clarity
(define-public (execute-proposal (proposal-id uint)))
```
Executes a passed proposal to update protocol parameters.
- **Access**: Anyone can execute a passed proposal
- **Parameters**:
  - `proposal-id`: ID of the proposal to execute
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-found`, `err-proposal-not-passed`, `err-already-executed`

**`set-parameter`**
```clarity
(define-public (set-parameter (key (string-ascii 50)) (value uint)))
```
Directly sets a protocol parameter (owner only, for initialization).
- **Access**: Contract owner only
- **Parameters**:
  - `key`: Parameter name
  - `value`: Parameter value
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

### Read-Only Functions

**`get-balance`**
```clarity
(define-read-only (get-balance (account principal)))
```
Returns the token balance for an account.
- **Returns**: uint balance

**`get-total-supply`**
```clarity
(define-read-only (get-total-supply))
```
Returns the total token supply.
- **Returns**: `(ok uint)` total supply

**`get-proposal`**
```clarity
(define-read-only (get-proposal (proposal-id uint)))
```
Returns complete proposal details.
- **Returns**: `(optional proposal-data)` or none

**`get-vote`**
```clarity
(define-read-only (get-vote (proposal-id uint) (voter principal)))
```
Returns vote details for a specific voter on a proposal.
- **Returns**: `(optional vote-data)` or none

**`get-proposal-count`**
```clarity
(define-read-only (get-proposal-count))
```
Returns the total number of proposals created.
- **Returns**: `(ok uint)` proposal count

**`get-parameter`**
```clarity
(define-read-only (get-parameter (key (string-ascii 50))))
```
Returns the value of a protocol parameter.
- **Returns**: `(optional parameter-data)` or none

**`check-quorum`**
```clarity
(define-read-only (check-quorum (proposal-id uint)))
```
Checks if a proposal has reached the required quorum.
- **Returns**: `(ok bool)` true if quorum reached
- **Errors**: `err-not-found`

**`is-winning`**
```clarity
(define-read-only (is-winning (proposal-id uint)))
```
Checks if a proposal currently has enough votes to pass.
- **Returns**: `(ok bool)` true if winning
- **Errors**: `err-not-found`

**`get-voting-power`**
```clarity
(define-read-only (get-voting-power (account principal)))
```
Returns the voting power (token balance) of an account.
- **Returns**: `(ok uint)` voting power

## Deployment Guide

### Testing

Run the test suite before deployment:

```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Watch mode for development
npm run test:watch
```

### Testnet Deployment

1. **Configure Clarinet for Testnet**

Edit `Clarinet.toml` to add testnet configuration:

```toml
[network.testnet]
stacks_node_rpc_address = "https://stacks-node-api.testnet.stacks.co"
deployment_fee_rate = 10
```

2. **Deploy to Testnet**

```bash
clarinet deployments apply --network testnet
```

3. **Verify Deployment**

Check the deployment on the Stacks Explorer:
```
https://explorer.stacks.co/txid/[transaction-id]?chain=testnet
```

### Mainnet Deployment

1. **Complete Security Audit**

Before mainnet deployment:
- Conduct thorough security audit
- Review all test results
- Verify all governance parameters
- Test all edge cases on testnet

2. **Configure Mainnet Settings**

```toml
[network.mainnet]
stacks_node_rpc_address = "https://stacks-node-api.mainnet.stacks.co"
deployment_fee_rate = 10
```

3. **Deploy to Mainnet**

```bash
clarinet deployments apply --network mainnet
```

4. **Post-Deployment Steps**

- Mint initial token supply
- Initialize protocol parameters
- Transfer ownership if necessary
- Announce contract address to community
- Set up monitoring and alerts

### Initial Setup After Deployment

```clarity
;; 1. Initialize protocol parameters
(contract-call? .CryptoGov set-parameter "min-stake" u1000000)
(contract-call? .CryptoGov set-parameter "reward-rate" u5)
(contract-call? .CryptoGov set-parameter "cooldown-period" u144)

;; 2. Mint initial token distribution
(contract-call? .CryptoGov mint u1000000000 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; 3. Distribute tokens to community members
;; (Execute multiple transfers as needed)
```

## Security Notes

### Access Control
- **Owner Privileges**: Only the contract owner can mint tokens and directly set parameters
- **Proposal Creation**: Requires minimum token holdings to prevent spam attacks
- **Vote Authentication**: Votes must come from token holders with positive balances
- **Execution Safety**: Proposals must pass all checks before execution

### Voting Security
- **No Double Voting**: Each address can only vote once per proposal
- **Immutable Votes**: Votes cannot be changed after casting
- **Snapshot Voting**: Vote weight determined by balance at time of vote
- **Time Locks**: Fixed voting periods prevent premature finalization

### Governance Safeguards
- **Quorum Requirements**: 20% participation prevents low-turnout manipulation
- **Super Majority**: 51% threshold ensures broad consensus
- **Separate Finalization**: Two-step finalization and execution process
- **Parameter Validation**: All inputs validated before processing

### Known Considerations

1. **Vote Weight Timing**: Voting power is based on token balance at the time of voting, not at proposal creation or finalization. Users can acquire tokens after proposal creation to vote.

2. **No Vote Delegation**: The current implementation does not support delegated voting. Token holders must vote directly.

3. **Token Liquidity During Voting**: Tokens can be transferred after voting, as there is no token lock-up mechanism during active proposals.

4. **Proposal Spam Prevention**: The 1,000,000 token minimum requirement helps prevent proposal spam but may need adjustment based on token distribution.

5. **Block Time Assumptions**: The 10-day voting period assumes ~10 minute block times. Actual duration may vary based on network conditions.

6. **Parameter Update Scope**: Only uint-type parameters can be modified through proposals. Complex updates may require contract upgrades.

### Best Practices

- **Test Thoroughly**: Always test on testnet before mainnet deployment
- **Audit Smart Contracts**: Conduct professional security audits
- **Monitor Proposals**: Actively monitor governance proposals and voting
- **Token Distribution**: Ensure fair initial token distribution
- **Community Communication**: Maintain clear communication channels for governance discussions
- **Emergency Procedures**: Have contingency plans for critical issues
- **Parameter Changes**: Document all parameter changes through governance
- **Regular Reviews**: Periodically review governance parameters for optimization

### Audit Recommendations

Before production use, consider auditing:
- Token minting and transfer logic
- Voting weight calculations
- Quorum and threshold computations
- Proposal state transitions
- Access control mechanisms
- Integer overflow/underflow protection (handled by Clarity)
- Reentrancy protection (not applicable in Clarity)

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Proposal not found |
| u102 | err-already-voted | Address has already voted on this proposal |
| u103 | err-proposal-expired | Proposal voting period has expired |
| u104 | err-proposal-not-active | Proposal is not in active state |
| u105 | err-insufficient-tokens | Insufficient token balance |
| u106 | err-proposal-not-passed | Proposal has not passed |
| u107 | err-already-executed | Proposal has already been executed |
| u108 | err-invalid-parameter | Invalid parameter provided |
| u109 | err-unauthorized | Unauthorized operation |

## License

ISC License

## Version

**Current Version**: 1.0.0

## Contact and Support

For questions, issues, or contributions, please refer to the project repository.

---

Built with Clarity on Stacks Blockchain
