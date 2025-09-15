# FilmCraft DAO - Decentralized Film Production Platform
A comprehensive decentralized autonomous organization (DAO) built on the Stacks blockchain that enables collaborative film production through democratic governance, crowdfunding, and profit sharing.

##  Overview
FilmCraft DAO revolutionizes film production by creating a decentralized platform where creators can propose film projects, community members can vote on proposals, investors can fund approved projects, and profits are distributed transparently among stakeholders.

##  Key Features
###  Democratic Governance
- **Weighted Voting System**: Voting power based on investment amount and membership tier
- **Project Approval Process**: Community votes on film project proposals
- **Transparent Decision Making**: All votes and decisions recorded on-chain

###  Tiered Membership System
- **4-Tier Structure**: Enhanced benefits and voting power for higher tiers
- **Tier 1**: 1 STX minimum investment
- **Tier 2**: 5 STX minimum investment  
- **Tier 3**: 10 STX minimum investment
- **Tier 4**: 25 STX minimum investment

###  Project Lifecycle Management
- **Proposal Submission**: Creators submit detailed project proposals
- **Community Voting**: Democratic approval process
- **Crowdfunding**: Transparent funding mechanism
- **Production Tracking**: Status updates throughout production
- **Profit Distribution**: Automated revenue sharing

###  Profit Sharing
- **Creator Profits**: Project creators receive majority share
- **DAO Treasury**: Configurable percentage goes to DAO treasury
- **Investor Returns**: Proportional profit sharing based on investment
- **Transparent Distribution**: All profit sharing recorded on-chain

##  Architecture
### Smart Contract Structure

```
FilmCraft DAO Contract
├── Membership Management
│   ├── Registration System
│   ├── Tier Upgrades
│   └── Voting Power Calculation
├── Project Proposal System
│   ├── Submission Process
│   ├── Validation & Sanitization
│   └── Status Management
├── Democratic Voting System
│   ├── Weighted Voting
│   ├── Vote Recording
│   └── Result Processing
├── Investment & Funding
│   ├── Crowdfunding Mechanism
│   ├── Investment Tracking
│   └── Funding Goals
├── Profit Distribution
│   ├── Revenue Splitting
│   ├── Proportional Shares
│   └── Claim System
└── Administrative Functions
    ├── Fee Management
    ├── Treasury Operations
    └── Emergency Controls
```

##  Getting Started
### Prerequisites

- Stacks wallet (Hiro Wallet recommended)
- STX tokens for membership and investments
- Basic understanding of blockchain transactions

### Deployment

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/filmcraft-dao
   cd filmcraft-dao
   ```

2. **Install Clarinet (Stacks development tool)**
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf https://sh.clarinet.io | sh
   ```

3. **Test the contract**
   ```bash
   clarinet test
   ```

4. **Deploy to testnet**
   ```bash
   clarinet deploy --testnet
   ```

##  Usage Guide
### For Community Members

#### 1. Join the DAO
```clarity
;; Register as a new member
(contract-call? .filmcraft-dao register-new-dao-membership)
```

#### 2. Upgrade Membership Tier
```clarity
;; Invest additional STX to upgrade tier
(contract-call? .filmcraft-dao upgrade-membership-tier-investment u5000000) ;; 5 STX
```

#### 3. Vote on Proposals
```clarity
;; Cast weighted vote on project proposal
(contract-call? .filmcraft-dao cast-weighted-project-vote u1 true) ;; Project ID 1, approval vote
```

### For Film Creators
#### 1. Submit Project Proposal
```clarity
;; Submit comprehensive film project proposal
(contract-call? .filmcraft-dao submit-comprehensive-film-project-proposal 
  "My Film Title"
  "Detailed project description..."
  u50000000    ;; 50 STX funding goal
  u2000)       ;; 20% DAO profit share
```

#### 2. Track Project Status
```clarity
;; Check project information
(contract-call? .filmcraft-dao get-film-project-information u1)
```

### For Investors
#### 1. Invest in Approved Projects
```clarity
;; Make strategic investment
(contract-call? .filmcraft-dao make-strategic-project-investment u1 u10000000) ;; 10 STX
```

#### 2. Claim Profit Share
```clarity
;; Claim proportional profits
(contract-call? .filmcraft-dao claim-proportional-investor-profit-share u1)
```

##  Data Structures
### Member Profile
```clarity
{
  registration-block-height: uint,
  current-voting-power-weight: uint,
  total-supported-projects-count: uint,
  cumulative-investment-amount: uint,
  membership-tier-level: uint
}
```

### Project Information
```clarity
{
  project-title-name: (string-ascii 100),
  comprehensive-project-description: (string-ascii 500),
  project-creator-principal: principal,
  funding-target-goal-amount: uint,
  current-raised-funding-amount: uint,
  proposal-voting-deadline-block: uint,
  total-approval-votes-count: uint,
  total-rejection-votes-count: uint,
  project-current-status: (string-ascii 25),
  project-creation-block-height: uint,
  dao-profit-sharing-percentage: uint
}
```

##  Configuration
### System Constants
- **Minimum Investment**: 1 microSTX
- **Voting Power Divisor**: 100,000 (1 voting power per 0.1 STX)
- **Standard Voting Period**: 1 week (~1,008 blocks)
- **Maximum Profit Share**: 100% (10,000 basis points)

### Membership Fees
- **Registration Fee**: 1 STX (configurable by deployer)
- **Proposal Deposit**: 0.5 STX (configurable by deployer)

##  Security Features
### Input Validation
- **Sanitized Storage**: User inputs are validated and safe constants stored
- **Length Validation**: Title and description length limits enforced
- **Amount Validation**: Investment amounts must meet minimum requirements
- **Principal Validation**: Recipient addresses validated before transfers

### Access Control
- **Member-only Functions**: Voting and investment restricted to members
- **Creator Permissions**: Project management limited to creators
- **Admin Functions**: Critical operations restricted to deployer

### Economic Security
- **Deposit Requirements**: Proposal deposits prevent spam
- **Funding Limits**: Investments cannot exceed project goals
- **Profit Validation**: Revenue distribution mathematically verified

##  Read-Only Functions
### Member Information
```clarity
(get-dao-member-profile principal)           ;; Get member details
(check-dao-membership-status principal)      ;; Check if user is member
(get-total-dao-members-count)               ;; Total registered members
```

### Project Information
```clarity
(get-film-project-information uint)          ;; Get project details
(get-project-funding-progress-percentage uint) ;; Funding progress
(is-voting-period-active uint)               ;; Check if voting active
```

### Investment & Voting
```clarity
(get-project-investment-details uint principal)  ;; Investment records
(get-member-voting-record uint principal)        ;; Voting history
(get-project-profit-distribution-info uint)      ;; Profit distribution
```

### System Information
```clarity
(get-dao-treasury-current-balance)          ;; Treasury balance
(get-current-membership-fee-amount)         ;; Current fees
(get-voting-period-duration)               ;; Voting period length
```

##  Project Lifecycle

```
1. Proposal Submission
   ├── Creator submits project details
   ├── Deposit required (0.5 STX)
   └── Status: "awaiting-approval"

2. Community Voting
   ├── Members vote with weighted power
   ├── Voting period: ~1 week
   └── Decision: Approval or Rejection

3. Funding Phase (if approved)
   ├── Status: "funding-active"
   ├── Community investments accepted
   └── Goal reached: "fully-funded"

4. Production
   ├── Creator manages production
   └── Status: "production-complete"

5. Profit Distribution
   ├── Revenue submitted by creator
   ├── DAO treasury percentage allocated
   └── Investor profits distributed proportionally
```

##  Economic Model
### Profit Distribution Formula
```
Total Revenue → Split into:
├── DAO Treasury (10-50% configurable)
│   ├── Treasury Reserve (5% default)
│   └── Investor Pool (remaining)
└── Creator Share (remaining revenue)
```

### Voting Power Calculation
```
Voting Power = (Investment Amount / 100,000) × (1 + Membership Tier)
```

### Investment Returns
```
Investor Share = (Individual Investment / Total Project Funding) × Investor Pool
```

##  Error Codes
| Code | Error | Description |
|------|-------|-------------|
| u100 | ERR-UNAUTHORIZED-ACCESS | Insufficient permissions |
| u101 | ERR-RESOURCE-NOT-FOUND | Project/member not found |
| u102 | ERR-INSUFFICIENT-PERMISSIONS | Inadequate voting power |
| u103 | ERR-INADEQUATE-BALANCE | Insufficient STX balance |
| u104 | ERR-DUPLICATE-VOTE-ATTEMPT | Already voted on project |
| u105 | ERR-VOTING-PERIOD-EXPIRED | Voting deadline passed |
| u106 | ERR-INVALID-AMOUNT-PROVIDED | Invalid amount specified |
| u107 | ERR-PROJECT-STATUS-INVALID | Wrong project status |
| u108 | ERR-INCORRECT-PROJECT-PHASE | Invalid operation for phase |
| u109 | ERR-MEMBERSHIP-ALREADY-EXISTS | Already registered |
| u110 | ERR-MEMBERSHIP-REQUIRED | Must be DAO member |
| u111 | ERR-FUNDING-TARGET-EXCEEDED | Investment exceeds goal |
| u112 | ERR-PROFIT-CALCULATION-FAILED | Revenue calculation error |
| u113 | ERR-INVALID-INPUT-DATA | Invalid input provided |