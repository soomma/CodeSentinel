# CodeSentinel Protocol

**Decentralized Code Quality Assessment & Certification System**

CodeSentinel is a revolutionary blockchain-based protocol that establishes trust and quality assurance in software development through decentralized peer review. By leveraging economic incentives and reputation systems, it creates a trustless environment for evaluating code artifacts and certifying their quality.

## Overview

CodeSentinel transforms traditional code review into a decentralized protocol where:
- **Developers** register their code artifacts for community assessment
- **Sentinels** (qualified reviewers) stake collateral to provide quality assessments
- **Certification tiers** are automatically assigned based on consensus quality ratings
- **Reputation systems** ensure high-quality evaluations through economic incentives

## Architecture

### Core Components

1. **Artifact Registry**: Stores code packages with metadata and quality metrics
2. **Sentinel Network**: Qualified reviewers with staked collateral
3. **Assessment Engine**: Weighted scoring system based on sentinel reputation
4. **Certification Framework**: Multi-tier quality certification (Silver/Gold/Platinum)

### Key Features

- **Stake-based Governance**: Minimum 500 STX stake required to become a sentinel
- **Weighted Assessments**: Higher reputation sentinels carry more weight
- **Anti-gaming Mechanisms**: Prevents duplicate assessments and manipulation
- **Tiered Certification**: Automatic quality tier assignment
- **Reputation Tracking**: Dynamic sentinel reputation based on assessment accuracy

## Contract Functions

### For Developers

**`register-artifact(identifier, version-tag)`**
Submit a code artifact for community assessment
- Returns unique artifact index
- Tracks submission timestamp and creator

**`get-artifact-certification-status(artifact-index)`**
Check the current certification status of your artifact
- Returns tier level, quality score, and assessment count

### For Sentinels (Reviewers)

**`deposit-sentinel-collateral(amount)`**
Stake STX tokens to become a qualified reviewer
- Minimum stake: 500 STX
- Higher stakes unlock increased assessment weight

**`submit-assessment(artifact-index, quality-rating, technical-notes)`**
Submit quality assessment for a code artifact
- Quality rating: 0-10 scale
- Weighted based on sentinel reputation
- Prevents duplicate assessments

**`withdraw-collateral(amount)`**
Withdraw staked tokens (must maintain minimum stake)

### Read-Only Functions

- `get-artifact-details(artifact-index)`: Retrieve artifact information
- `get-assessment-details(assessment-index)`: View specific assessment
- `get-sentinel-status(sentinel)`: Check sentinel collateral and reputation
- `get-protocol-stats()`: Overall protocol metrics
- `check-assessment-eligibility(sentinel, artifact-index)`: Verify assessment eligibility

## Certification Tiers

| Tier | Quality Score | Min Assessments | Description |
|------|---------------|-----------------|-------------|
| **Platinum** | ≥8/10 | 5+ | Exceptional quality, production-ready |
| **Gold** | ≥6/10 | 3+ | High quality, well-reviewed |
| **Silver** | ≥4/10 | 2+ | Acceptable quality, basic validation |
| **Unrated** | <4/10 | <2 | Insufficient reviews or quality |

## Getting Started

### Deploy the Contract

```bash
# Using Clarinet
clarinet deploy

# Or deploy directly to testnet/mainnet
stx deploy_contract codesentinel codesentinel.clar
```

### Register Your First Artifact

```javascript
// Submit your code package
const artifactIndex = await callContractFunction({
  contractAddress: 'ST1234...CODESENTINEL',
  contractName: 'codesentinel',
  functionName: 'register-artifact',
  functionArgs: [
    stringAsciiCV('my-awesome-library'),
    stringAsciiCV('v1.2.0')
  ]
});
```

### Become a Sentinel

```javascript
// Stake 1000 STX to become a sentinel
await callContractFunction({
  contractAddress: 'ST1234...CODESENTINEL',
  contractName: 'codesentinel',
  functionName: 'deposit-sentinel-collateral',
  functionArgs: [uintCV(1000)]
});
```

## Security Features

- **Economic Security**: Collateral requirements prevent malicious behavior
- **Duplicate Prevention**: Built-in mechanisms prevent double-assessments
- **Reputation System**: Dynamic weighting based on historical accuracy
- **Tier Validation**: Multi-factor certification requirements

## Development

### Prerequisites
- Clarinet CLI
- Stacks wallet
- Node.js (for integration testing)

### Testing
```bash
clarinet test
clarinet check
```

### Integration
The protocol is designed to integrate with existing development workflows through:
- CI/CD pipeline integration
- Package registry plugins
- IDE extensions
- Automated quality gates

## Use Cases

1. **Open Source Projects**: Community-driven quality assurance
2. **Enterprise Software**: Internal code review standardization  
3. **Package Registries**: Quality scoring for dependencies
4. **Audit Services**: Decentralized security assessments
5. **Developer Reputation**: Building verifiable expertise profiles

## Error Codes

- `u100`: Artifact not found
- `u101`: Access denied / unauthorized
- `u102`: Duplicate assessment attempt
- `u103`: Insufficient collateral
- `u104`: Invalid score range (must be 0-10)
- `u105`: Minimum stake requirement not met

## Contributing

We welcome contributions to enhance the CodeSentinel protocol:

1. Fork the repository
2. Create feature branch
3. Commit changes
4. Push to branch
5. Open Pull Request
