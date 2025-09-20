# SustainabilityVote

A collective decision-making system for environmental responsibility and green practices built on the Stacks blockchain using Clarity smart contracts.

## Description

SustainabilityVote enables stakeholders to propose and vote on sustainability initiatives, track environmental commitments, and manage green practice implementations through a decentralized governance system. The platform promotes transparent decision-making for environmental responsibility within organizations and communities.

## Features

- **Voter Registration**: Stakeholders can register to participate in the governance system
- **Proposal Creation**: Create detailed sustainability proposals with categories and voting deadlines
- **Democratic Voting**: Transparent voting mechanism with for/against options
- **Proposal Finalization**: Automatic status updates based on voting results
- **Commitment Tracking**: Convert passed proposals into actionable sustainability commitments
- **Reputation System**: Track voter participation and build reputation scores
- **Status Management**: Monitor and update the progress of sustainability commitments

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Key Constants

- **Minimum Votes Required**: 10 votes for a proposal to pass
- **Proposal Status**: Active (1), Passed (2), Rejected (3)
- **Initial Reputation Score**: 100 points for new voters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SustainabilityVote
```

2. Navigate to the contract directory:
```bash
cd SustainabilityVote_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Register as a Voter

```clarity
(contract-call? .SustainabilityVote register-voter)
```

### Create a Sustainability Proposal

```clarity
(contract-call? .SustainabilityVote create-proposal
  "Reduce Office Energy Consumption"
  "Implement LED lighting and smart thermostats to reduce energy usage by 30%"
  u144  ;; Voting duration in blocks (approximately 1 day)
  "energy-efficiency"
)
```

### Vote on a Proposal

```clarity
;; Vote in favor
(contract-call? .SustainabilityVote vote-on-proposal u1 true)

;; Vote against
(contract-call? .SustainabilityVote vote-on-proposal u1 false)
```

### Finalize a Proposal

```clarity
(contract-call? .SustainabilityVote finalize-proposal u1)
```

### Create a Commitment from Passed Proposal

```clarity
(contract-call? .SustainabilityVote create-commitment-from-proposal
  u1
  "Install LED lighting in all office spaces by Q2 2024"
  u1000000  ;; Target completion block height
)
```

## Contract Functions Documentation

### Public Functions

#### `register-voter()`
Registers the transaction sender as a voter in the sustainability governance system.
- **Returns**: `(response bool uint)` - Success or error code
- **Access**: Public

#### `create-proposal(title, description, voting-duration, category)`
Creates a new sustainability proposal.
- **Parameters**:
  - `title`: (string-ascii 100) - Proposal title
  - `description`: (string-ascii 500) - Detailed description
  - `voting-duration`: uint - Duration in blocks
  - `category`: (string-ascii 50) - Proposal category
- **Returns**: `(response uint uint)` - Proposal ID or error
- **Requirements**: Caller must be registered voter

#### `vote-on-proposal(proposal-id, vote-for)`
Cast a vote on an active proposal.
- **Parameters**:
  - `proposal-id`: uint - ID of the proposal
  - `vote-for`: bool - true for support, false for opposition
- **Returns**: `(response bool uint)` - Success or error code
- **Requirements**: Voter must be registered, proposal must be active, voter cannot vote twice

#### `finalize-proposal(proposal-id)`
Finalizes a proposal after voting period ends.
- **Parameters**:
  - `proposal-id`: uint - ID of the proposal
- **Returns**: `(response uint uint)` - Final status or error
- **Requirements**: Voting deadline must have passed

#### `create-commitment-from-proposal(proposal-id, commitment-text, target-date)`
Creates a sustainability commitment from a passed proposal.
- **Parameters**:
  - `proposal-id`: uint - ID of passed proposal
  - `commitment-text`: (string-ascii 200) - Commitment description
  - `target-date`: uint - Target completion block height
- **Returns**: `(response uint uint)` - Commitment ID or error

#### `update-commitment-status(commitment-id, new-status)`
Updates the status of a sustainability commitment.
- **Parameters**:
  - `commitment-id`: uint - ID of the commitment
  - `new-status`: (string-ascii 20) - New status (e.g., "completed", "in-progress")
- **Returns**: `(response bool uint)` - Success or error
- **Requirements**: Only responsible party can update

### Read-Only Functions

#### `get-proposal(proposal-id)`
Retrieves proposal details by ID.

#### `get-voter-info(voter)`
Gets voter registration information and statistics.

#### `get-vote(proposal-id, voter)`
Retrieves specific vote information.

#### `get-commitment(commitment-id)`
Gets sustainability commitment details.

#### `get-proposal-count()`
Returns total number of proposals created.

#### `get-voter-count()`
Returns total number of registered voters.

#### `get-commitment-count()`
Returns total number of commitments created.

#### `check-proposal-eligibility(proposal-id)`
Checks if a proposal meets requirements to pass.

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .SustainabilityVote register-voter)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -t testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Review security configurations
3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -t mainnet
```

## Security Notes

### Access Controls
- Only registered voters can create proposals and vote
- Only proposal creators and responsible parties can update commitments
- Contract owner is set at deployment time

### Voting Security
- Double voting prevention through vote tracking map
- Time-based voting deadlines prevent manipulation
- Minimum vote threshold prevents low-participation decisions

### Data Integrity
- All proposal and commitment data is immutable once created
- Vote records are permanent and transparent
- Reputation scores incentivize continued participation

### Error Handling
The contract implements comprehensive error codes:
- `u100`: Unauthorized access
- `u101`: Proposal not found
- `u102`: Already voted
- `u103`: Voting period ended
- `u104`: Invalid proposal
- `u105`: Insufficient votes

## Testing

Run the test suite:
```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Watch mode for development
npm run test:watch
```

## License

This project is licensed under the ISC License.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## Support

For questions and support, please open an issue in the repository or contact the development team.