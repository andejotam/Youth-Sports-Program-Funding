# 🏀 FundChain: Youth Sports Program Funding ⚽

> A community-governed smart contract platform for collecting and distributing funds to youth sports programs

[![Clarity](https://img.shields.io/badge/Clarity-v3-blue.svg)](https://clarity-lang.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Clarinet](https://img.shields.io/badge/Clarinet-Ready-orange.svg)](https://github.com/hirosystems/clarinet)

## 🎯 Overview

FundChain is a decentralized funding platform built on the Stacks blockchain that enables communities to:
- 💰 **Donate STX** to youth sports programs
- 🗳️ **Vote democratically** on funding proposals
- 📊 **Track transparent** fund distribution
- 🏆 **Support local** youth athletics

## ✨ Key Features

### 🏪 Program Management
- Register youth sports programs with metadata
- Track donation history and total funding received
- Program admin controls for organizers
- Deactivation capabilities for inactive programs

### 💸 Donation System
- Minimum donation threshold (1 STX = 1,000,000 μSTX)
- Automatic donation tracking per donor and program
- Real-time funding pool management
- Donor statistics and contribution history

### 🗳️ Community Governance
- Proposal-based funding requests
- Weighted voting based on donation history
- Configurable quorum and approval thresholds
- 144-block voting periods (≈24 hours)
- Transparent on-chain voting records

### 🔐 Security & Controls
- Contract owner emergency controls
- Pause/unpause functionality
- Emergency fund withdrawal
- Program authorization management

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) (for testing)
- Stacks wallet for interaction

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/Youth-Sports-Program-Funding.git
cd Youth-Sports-Program-Funding

# Install dependencies
npm install

# Check contract compilation
clarinet check

# Run tests
npm test
```

## 📋 Usage Guide

### 1. 🏅 Register a Sports Program

```clarity
;; Register a new youth sports program
(contract-call? .FundChain register-program "BasketballTeam" "Local youth basketball team")
```

### 2. 💰 Make a Donation

```clarity
;; Donate 5 STX to program ID 1
(contract-call? .FundChain donate u1 u5000000)
```

### 3. 📝 Create Funding Proposal

```clarity
;; Create a proposal requesting 2 STX for program ID 1
(contract-call? .FundChain create-funding-proposal u1 u2000000 "Equipment purchase for new season")
```

### 4. 🗳️ Vote on Proposals

```clarity
;; Vote in favor of proposal ID 1
(contract-call? .FundChain vote-on-proposal u1 true)

;; Vote against proposal ID 1
(contract-call? .FundChain vote-on-proposal u1 false)
```

### 5. ✅ Execute Approved Proposals

```clarity
;; Execute proposal ID 1 (after voting period ends and approval criteria met)
(contract-call? .FundChain execute-proposal u1)
```

## 📖 Contract Functions

### Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-program(uint)` | Get program details by ID |
| `get-proposal(uint)` | Get proposal details by ID |
| `get-donation(principal, uint)` | Get donation details for donor/program |
| `get-donor-stats(principal)` | Get donor's total statistics |
| `get-contract-stats()` | Get overall contract statistics |
| `get-vote(uint, principal)` | Get vote details for proposal/voter |

### Public Functions

| Function | Description | Access |
|----------|-------------|--------|
| `register-program()` | Register new sports program | Anyone |
| `donate()` | Donate STX to a program | Anyone |
| `create-funding-proposal()` | Create funding request proposal | Program admins |
| `vote-on-proposal()` | Vote on active proposals | Donors |
| `execute-proposal()` | Execute approved proposals | Anyone |
| `pause-contract()` | Pause contract operations | Owner only |
| `unpause-contract()` | Resume contract operations | Owner only |
| `emergency-withdraw()` | Emergency fund withdrawal | Owner only |
| `deactivate-program()` | Deactivate a program | Program admin/Owner |

## ⚖️ Governance Parameters

| Parameter | Value | Description |
|-----------|-------|-------------|
| MIN_DONATION | 1,000,000 μSTX | Minimum donation amount (1 STX) |
| VOTING_PERIOD | 144 blocks | Duration of voting period (≈24 hours) |
| MIN_QUORUM | 10 | Minimum voters required for proposal |
| APPROVAL_THRESHOLD | 60% | Minimum approval rate for execution |

## 🏗️ Contract Architecture

### Data Structures
- **programs**: Program metadata and statistics
- **donations**: Individual donation records
- **donor-totals**: Aggregated donor statistics
- **proposals**: Funding proposal details
- **votes**: Individual vote records
- **program-admins**: Program authorization mapping

### Voting Power Calculation
```
voting_power = total_donated + 1,000,000 μSTX (base weight)
```

### Proposal Approval Criteria
1. ✅ Voting period must be complete
2. ✅ Minimum quorum reached (10+ voters)
3. ✅ Approval threshold met (60%+ support)
4. ✅ Sufficient funds available
5. ✅ Contract not paused

## 🧪 Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test -- --testNamePattern="FundChain"

# Check contract syntax
clarinet check

# Console testing
clarinet console
```

## 🔍 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 1001 | ERR_UNAUTHORIZED | Unauthorized access attempt |
| 1002 | ERR_PROGRAM_NOT_FOUND | Program does not exist |
| 1003 | ERR_INSUFFICIENT_FUNDS | Insufficient contract funds |
| 1004 | ERR_INVALID_AMOUNT | Invalid amount parameter |
| 1005 | ERR_PROPOSAL_NOT_FOUND | Proposal does not exist |
| 1006 | ERR_VOTING_ENDED | Voting period has ended |
| 1007 | ERR_ALREADY_VOTED | User has already voted |
| 1008 | ERR_PROPOSAL_NOT_PASSED | Proposal did not meet criteria |
| 1009 | ERR_CONTRACT_PAUSED | Contract is paused |
| 1010 | ERR_PROGRAM_EXISTS | Program already exists |
| 1011 | ERR_INVALID_THRESHOLD | Invalid threshold parameter |

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Built with [Clarity](https://clarity-lang.org/) smart contract language
- Powered by [Stacks](https://stacks.co/) blockchain
- Development tools by [Hiro](https://hiro.so/)

## 📞 Support

Have questions or need help? 
- 📧 Email: support@fundchain.dev
- 💬 Discord: [FundChain Community](https://discord.gg/fundchain)
- 🐛 Issues: [GitHub Issues](https://github.com/yourusername/Youth-Sports-Program-Funding/issues)

---

**Made with ❤️ for youth sports communities**

