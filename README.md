
## Overview

MeritNFT is a Clarity smart contract system that represents academic milestones as non-fungible tokens (NFTs). The system allows educational institutions, instructors, and authorized entities to mint achievement-based NFTs to students who reach specific academic milestones.

## Features

- **NFT Minting**: Mint unique NFTs representing academic achievements
- **Metadata Management**: Store detailed achievement information including title, description, achievement type, and date
- **Transfer System**: Allow NFT transfers between principals
- **Achievement Types**: Support multiple categories (academic excellence, course completion, research, leadership, extracurricular)
- **Authority Control**: Contract owner can manage authorized minters
- **Query Functions**: Comprehensive read-only functions to retrieve NFT and user data
- **Burn Mechanism**: Allow NFT owners to burn their tokens if needed

## Contract Structure

### Data Storage
- **NFT Registry**: Maps token IDs to owner principals
- **Metadata Storage**: Stores achievement details for each NFT
- **User Achievements**: Tracks all NFTs owned by each user
- **Authorized Minters**: List of principals allowed to mint NFTs
- **Token Counter**: Maintains unique token IDs

### Achievement Types
1. Academic Excellence
2. Course Completion
3. Research Contribution
4. Leadership
5. Extracurricular Achievement

## Functions

### Public Functions
- `mint-merit-nft`: Mint a new achievement NFT
- `transfer-nft`: Transfer NFT ownership
- `burn-nft`: Permanently burn an NFT
- `add-authorized-minter`: Add new authorized minter (owner only)
- `remove-authorized-minter`: Remove authorized minter (owner only)
- `update-contract-owner`: Transfer contract ownership

### Read-Only Functions
- `get-owner`: Get NFT owner
- `get-nft-metadata`: Get achievement details
- `get-user-nfts`: Get all NFTs owned by a user
- `get-total-supply`: Get total NFTs minted
- `is-authorized-minter`: Check if principal can mint
- `get-contract-owner`: Get current contract owner
- `get-last-token-id`: Get the most recent token ID

## Usage

### For Contract Owners
```clarity
;; Add an authorized minter (e.g., university registrar)
(contract-call? .merit-nft add-authorized-minter 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### For Authorized Minters
```clarity
;; Mint an achievement NFT
(contract-call? .merit-nft mint-merit-nft 
  'SP1234... 
  "Dean's List Q1 2024" 
  "Achieved 4.0 GPA in Fall Semester" 
  "academic-excellence" 
  u1704067200)
```

### For NFT Owners
```clarity
;; Transfer NFT to another user
(contract-call? .merit-nft transfer-nft u1 'SP5678...)

;; Burn NFT
(contract-call? .merit-nft burn-nft u1)
```

## Development

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- Node.js and npm

### Setup
```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Open console for interactive testing
clarinet console
```

## Security Considerations

- Only authorized minters can create new NFTs
- Only NFT owners can transfer or burn their tokens
- Contract owner has exclusive rights to manage authorized minters
- All state changes emit clear error messages for debugging

## Error Codes

- `u100`: Unauthorized action
- `u101`: NFT not found
- `u102`: Not NFT owner
- `u103`: Invalid recipient
- `u104`: Minter already authorized
- `u105`: Minter not found
- `u106`: Invalid achievement type

## License

MIT License

## Author

Built with Clarinet for Stacks blockchain
