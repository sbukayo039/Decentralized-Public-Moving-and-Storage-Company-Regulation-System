# Decentralized Public Moving and Storage Company Regulation System

A comprehensive blockchain-based regulatory framework for moving and storage companies built on the Stacks blockchain using Clarity smart contracts.

## Overview

This system provides transparent, immutable, and decentralized regulation of moving and storage companies through five interconnected smart contracts:

1. **Moving Company Licensing Contract** - Issues and manages permits for household goods movers
2. **Storage Facility Inspection Contract** - Conducts safety and security inspections of self-storage facilities
3. **Consumer Protection Compliance Contract** - Ensures fair business practices and pricing disclosure
4. **Damage Claim Processing Contract** - Manages claims for damaged or lost household goods
5. **Interstate Moving Coordination Contract** - Coordinates with federal regulators for long-distance moves

## Key Features

### Moving Company Licensing
- Digital permit issuance and renewal
- Insurance requirement tracking
- License status verification
- Automated compliance monitoring

### Storage Facility Inspection
- Scheduled safety inspections
- Security compliance verification
- Facility rating system
- Inspection history tracking

### Consumer Protection
- Fair pricing disclosure requirements
- Business practice compliance monitoring
- Consumer complaint tracking
- Regulatory violation management

### Damage Claims Processing
- Streamlined claim submission
- Automated claim validation
- Settlement tracking
- Dispute resolution framework

### Interstate Coordination
- Federal compliance integration
- Cross-state permit validation
- Regulatory data sharing
- Unified oversight system

## Contract Architecture

Each contract operates independently while maintaining data consistency through standardized interfaces. The system uses principal-based access control to ensure only authorized regulators can perform administrative functions.

### Data Structures

- **Companies**: Registration details, license status, insurance information
- **Inspections**: Facility assessments, safety ratings, compliance status
- **Claims**: Damage reports, settlement amounts, resolution status
- **Permits**: License types, expiration dates, renewal requirements

### Access Control

- **Regulators**: Full administrative access to all contracts
- **Companies**: Limited access to their own data and public functions
- **Consumers**: Read access to public company information and claim submission

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Installation

\`\`\`bash
git clone <repository-url>
cd moving-storage-regulation
npm install
\`\`\`

### Testing

\`\`\`bash
npm test
\`\`\`

### Deployment

\`\`\`bash
clarinet deploy
\`\`\`

## Usage Examples

### Register a Moving Company

\`\`\`clarity
(contract-call? .moving-company-licensing register-company
"ABC Moving Co"
"123 Main St"
u1000000 ;; Insurance amount
"INS-12345") ;; Insurance policy number
\`\`\`

### Schedule Storage Facility Inspection

\`\`\`clarity
(contract-call? .storage-facility-inspection schedule-inspection
'SP1ABC...COMPANY
"Storage Unit Complex A"
u1640995200) ;; Timestamp
\`\`\`

### File Damage Claim

\`\`\`clarity
(contract-call? .damage-claim-processing file-claim
'SP1ABC...COMPANY
"Damaged furniture during move"
u50000) ;; Claim amount in micro-STX
\`\`\`

## Regulatory Compliance

This system ensures compliance with:
- Federal Motor Carrier Safety Administration (FMCSA) regulations
- State moving company licensing requirements
- Consumer protection laws
- Insurance and bonding requirements
- Safety and security standards for storage facilities

## Security Features

- Multi-signature regulatory approval
- Immutable audit trails
- Cryptographic proof of compliance
- Automated violation detection
- Transparent dispute resolution

## Contributing

Please read our contributing guidelines and submit pull requests for any improvements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
