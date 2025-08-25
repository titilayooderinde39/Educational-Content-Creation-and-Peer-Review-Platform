# Educational Content Creation and Peer Review Platform

A decentralized platform built on Stacks blockchain using Clarity smart contracts for managing educational content creation, peer review, and royalty distribution.

## System Architecture

The platform consists of five interconnected smart contracts:

### 1. Content Creator Registry (`content-creator-registry.clar`)
- Manages creator verification and expertise validation
- Tracks creator credentials and specializations
- Handles creator reputation scoring

### 2. Peer Review System (`peer-review-system.clar`)
- Coordinates peer review processes
- Manages reviewer assignments and qualifications
- Tracks review quality and completion rates

### 3. Usage Tracker (`usage-tracker.clar`)
- Monitors content usage and engagement metrics
- Tracks access patterns and user interactions
- Provides analytics for royalty calculations

### 4. Royalty Distributor (`royalty-distributor.clar`)
- Calculates and distributes royalties to creators and reviewers
- Manages payment schedules and distribution rules
- Handles revenue sharing between stakeholders

### 5. Translation Manager (`translation-manager.clar`)
- Manages content localization and translation workflows
- Tracks translation quality and accessibility compliance
- Coordinates multilingual content delivery

## Key Features

- **Decentralized Verification**: Creator credentials stored on-chain with cryptographic proof
- **Quality Assurance**: Multi-stage peer review with reputation-based scoring
- **Fair Compensation**: Automated royalty distribution based on usage metrics
- **Global Accessibility**: Translation management with accessibility compliance
- **Transparent Governance**: All operations recorded on blockchain for transparency

## Data Flow

1. Creators register and verify their expertise
2. Content is submitted and assigned to qualified peer reviewers
3. Reviews are completed and quality scores are calculated
4. Approved content is published and usage is tracked
5. Royalties are automatically distributed based on usage metrics
6. Translation requests are managed and quality assured

## Getting Started

1. Install dependencies: `npm install`
2. Run tests: `npm test`
3. Deploy contracts using Clarinet: `clarinet deploy`

## Testing

The platform includes comprehensive tests using Vitest covering:
- Contract deployment and initialization
- Creator registration and verification
- Peer review workflows
- Usage tracking and analytics
- Royalty calculation and distribution
- Translation management

## Security Considerations

- All functions include proper access controls
- Input validation prevents malicious data
- State changes are atomic and consistent
- Emergency pause functionality for critical issues
