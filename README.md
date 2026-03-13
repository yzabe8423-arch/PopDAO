
PopDAO is a revolutionary blockchain-based census system that enables real-time demographic governance through a decentralized autonomous organization. Citizens can register their demographic information, participate in governance decisions, and contribute to a transparent, immutable population database.

## Key Features

### 🏛️ Democratic Governance
- **Citizen Registration**: Secure registration with demographic information
- **Proposal System**: Create and vote on demographic and governance proposals
- **Weighted Voting**: Age-based voting power distribution
- **Treasury Management**: Community-controlled funds

### 📊 Real-time Demographics
- **Population Tracking**: Live population statistics
- **Age Group Analysis**: Categorized demographic insights
- **Location Statistics**: Geographic distribution tracking
- **Occupation Data**: Professional demographic analysis

### 🔐 Security & Privacy
- **Decentralized Storage**: All data stored on blockchain
- **Transparent Governance**: All votes and proposals are public
- **Immutable Records**: Census data cannot be tampered with
- **Access Control**: Role-based permissions

## Architecture

### Smart Contract: `census-dao.clar`

#### Data Structures
- **Citizens Map**: Stores citizen demographic and voting information
- **Governance Proposals**: Tracks all community proposals
- **Vote Records**: Individual voting history
- **Demographics Stats**: Real-time population analytics

#### Core Functions

**Citizen Management:**
- `register-citizen`: Register with demographic info (requires 1 STX fee)
- `update-citizen-info`: Update personal information
- `deactivate-citizenship`: Remove from active population

**Governance:**
- `create-proposal`: Submit governance proposals
- `vote-on-proposal`: Participate in community decisions
- `execute-proposal`: Implement approved proposals

**Analytics:**
- `get-total-population`: Current population count
- `get-age-group-count`: Statistics by age demographics
- `get-location-count`: Geographic distribution data
- `get-occupation-count`: Professional demographic data

## Installation & Setup

### Prerequisites
- [Clarinet CLI](https://docs.hiro.so/clarinet)
- [Node.js](https://nodejs.org/) (for testing)
- Stacks wallet for interactions

### Quick Start

```bash
# Clone and setup
git clone <repository-url>
cd PopDAO

# Install dependencies
npm install

# Run contract checks
clarinet check

# Run tests
npm test

# Deploy to testnet
clarinet deploy --testnet
```

## Usage Examples

### Citizen Registration
```clarity
;; Register as a citizen (costs 1 STX)
(contract-call? .census-dao register-citizen 
  u28 
  \"New York\" 
  \"Software Engineer\")\n```

### Creating Proposals
```clarity
;; Create a governance proposal
(contract-call? .census-dao create-proposal 
  \"Update Registration Fee\"
  \"Proposal to reduce registration fee to 0.5 STX to increase participation\"
  \"governance\")\n```

### Voting
```clarity
;; Vote on proposal #1 (vote for = true, against = false)
(contract-call? .census-dao vote-on-proposal u1 true)\n```

### Checking Demographics
```clarity
;; Get total population
(contract-call? .census-dao get-total-population)

;; Get young adult population
(contract-call? .census-dao get-age-group-count \"young-adult\")

;; Get New York population
(contract-call? .census-dao get-location-count \"New York\")
```

## Voting System

### Voting Power Distribution
- **Young Adults (18-25)**: 1x voting power
- **Working Age (26-65)**: 2x voting power  
- **Seniors (65+)**: 1x voting power

### Proposal Types
1. **Demographic**: Changes to census collection methods
2. **Governance**: Changes to voting rules and procedures
3. **Treasury**: Fund allocation and spending decisions

## Economic Model

### Registration Fees
- **Initial Fee**: 1 STX per citizen registration
- **Treasury Funding**: All fees go to community treasury
- **Governance Control**: Fee adjustments require community vote

### Treasury Usage
- Development funding
- Community initiatives
- Infrastructure maintenance
- Incentive programs

## Security Considerations

- **Sybil Resistance**: Registration fees deter fake accounts
- **Data Validation**: Age and location constraints
- **Access Controls**: Admin functions restricted to contract owner
- **Voting Integrity**: One vote per citizen per proposal

## Development Roadmap

### Phase 1 (Current)
- ✅ Core census functionality
- ✅ Basic governance system
- ✅ Demographic analytics

### Phase 2 (Future)
- [ ] Identity verification integration
- [ ] Cross-chain compatibility  
- [ ] Advanced analytics dashboard
- [ ] Mobile application

### Phase 3 (Future)
- [ ] AI-powered demographic insights
- [ ] Governance automation
- [ ] International expansion
- [ ] Privacy-preserving features

## Contributing

We welcome contributions! Please see our contributing guidelines:

1. Fork the repository
2. Create a feature branch
3. Implement your changes
4. Add comprehensive tests
5. Submit a pull request

## Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test census-dao.test.ts

# Generate coverage report
npm run test:coverage
```

## Configuration

### Clarinet.toml Settings
The project is configured for Stacks mainnet and testnet deployment with proper contract dependencies.

### Environment Variables
- `STACKS_NETWORK`: Network selection (testnet/mainnet)
- `CONTRACT_ADDRESS`: Deployed contract address
- `WALLET_SEED`: Development wallet seed phrase

## API Reference

### Read-Only Functions
- `get-citizen-info(principal)` → Citizen data
- `get-total-population()` → Population count
- `get-proposal(uint)` → Proposal details
- `get-treasury-balance()` → Current treasury

### Public Functions
- `register-citizen(age, location, occupation)` → Registration
- `create-proposal(title, description, type)` → Proposal creation
- `vote-on-proposal(id, vote)` → Voting participation

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Community

- **Discord**: [Join our community](https://discord.gg/popdao)
- **Twitter**: [@PopDAO_Official](https://twitter.com/popdao_official)
- **Website**: [https://popdao.org](https://popdao.org)

## Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Clarinet development team
- Open-source community contributors

---

**Built with ❤️ for transparent governance and demographic representation**