# QuantumCode

A Stacks blockchain smart contract for tokenizing quantum computing algorithms and quantum circuit designs as high-value intellectual property (IP). QuantumCode implements a non-fungible token (NFT) standard that enables ownership, transfer, and licensing of quantum computing IP on the blockchain.

## Overview

QuantumCode provides a decentralized registry for quantum computing innovations, allowing researchers, developers, and institutions to:

- Mint unique NFTs representing quantum algorithms and circuit designs
- Establish provable ownership and authenticity of quantum IP
- Implement flexible licensing models with configurable royalties
- Verify the legitimacy of quantum IP through authorized verifiers
- Track ownership history and transfer of quantum computing assets
- Preserve algorithm integrity through cryptographic hashing

## Features

### Core Functionality

- **NFT-based IP Tokenization**: Each quantum algorithm or circuit design is represented as a unique, non-fungible token compliant with SIP-009 standards
- **Comprehensive Metadata Storage**: Store detailed information including name, description, IP type, algorithm hash, documentation URI, complexity level, and qubit requirements
- **Dual IP Type Support**: Separate categorization for quantum algorithms and quantum circuit designs
- **Cryptographic Verification**: Store SHA-256 hashes of algorithms/circuits for integrity verification
- **Licensing Framework**: Built-in support for exclusive, non-exclusive, and open-source licensing models
- **Royalty Management**: Configurable royalty percentages (in basis points) for secondary transfers
- **Verification System**: Authorized verifier mechanism to validate quantum IP authenticity
- **Ownership History Tracking**: Transparent record of token transfer history
- **Registry Pause Control**: Emergency pause functionality for administrative control

### Security Features

- Owner-only administrative functions
- Authorized verifier system for IP validation
- Input validation for all metadata fields
- Prevention of double verification
- Transfer authentication checks
- Registry pause mechanism for emergency situations

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity
- **Version**: 3
- **Token Standard**: SIP-009 (NFT)

### Data Structures

#### Quantum IP Metadata
- **name**: string-ascii (max 100 characters) - Human-readable name
- **description**: string-utf8 (max 500 characters) - Detailed description
- **ip-type**: string-ascii (50 characters) - "algorithm" or "circuit"
- **algorithm-hash**: buff 32 - SHA-256 hash for verification
- **uri**: string-ascii (256 characters) - Link to detailed documentation
- **creator**: principal - Original creator's address
- **created-at**: uint - Block height at creation
- **complexity-level**: uint - Scale from 1 to 10
- **qubit-count**: uint - Number of qubits required
- **verified**: bool - Verification status

#### License Information
- **license-type**: string-ascii (50 characters) - License model
- **royalty-percentage**: uint - Percentage in basis points (100 = 1%)
- **terms-uri**: string-ascii (256 characters) - Link to license terms

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-token-owner | Caller is not the token owner |
| u102 | err-token-exists | Token ID already exists |
| u103 | err-token-not-found | Token ID does not exist |
| u104 | err-invalid-metadata | Invalid metadata parameters |
| u105 | err-transfer-failed | Token transfer failed |
| u106 | err-not-verified | Token is not verified |
| u107 | err-already-verified | Token is already verified |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v14 or higher (for testing)
- [Stacks Wallet](https://www.hiro.so/wallet) (for deployment and interaction)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd QuantumCode
```

2. Navigate to the contract directory:
```bash
cd QuantumCode_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Minting a Quantum IP Token

```clarity
;; Mint a quantum algorithm NFT
(contract-call? .QuantumCode mint-quantum-ip
  "Shor's Algorithm Implementation"
  u"Optimized implementation of Shor's factoring algorithm for RSA-2048"
  "algorithm"
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  "https://quantum-docs.example.com/shors-algorithm"
  u8                    ;; Complexity level (1-10)
  u4096                 ;; Qubit count
  "exclusive"           ;; License type
  u500                  ;; 5% royalty (500 basis points)
  "https://quantum-docs.example.com/license-terms")
```

### Transferring a Token

```clarity
;; Transfer token ID 1 from sender to recipient
(contract-call? .QuantumCode transfer
  u1
  tx-sender
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Verifying Quantum IP

```clarity
;; Verify token ID 1 (must be called by authorized verifier)
(contract-call? .QuantumCode verify-quantum-ip u1)
```

### Querying Metadata

```clarity
;; Get metadata for token ID 1
(contract-call? .QuantumCode get-quantum-ip-metadata u1)

;; Get license information
(contract-call? .QuantumCode get-license-info u1)

;; Get IP specifications
(contract-call? .QuantumCode get-ip-specs u1)

;; Check verification status
(contract-call? .QuantumCode is-verified u1)
```

## Contract Functions Documentation

### Public Functions

#### mint-quantum-ip
Mints a new quantum IP token with associated metadata and licensing information.

**Parameters:**
- `name` (string-ascii 100): Name of the quantum IP
- `description` (string-utf8 500): Detailed description
- `ip-type` (string-ascii 50): Must be "algorithm" or "circuit"
- `algorithm-hash` (buff 32): Cryptographic hash of the IP
- `uri` (string-ascii 256): URI to documentation
- `complexity-level` (uint): Integer from 1 to 10
- `qubit-count` (uint): Number of qubits required (must be > 0)
- `license-type` (string-ascii 50): Type of license
- `royalty-percentage` (uint): Royalty in basis points (max 10000 = 100%)
- `terms-uri` (string-ascii 256): URI to license terms

**Returns:** `(response uint uint)` - Token ID on success

**Validations:**
- Registry must not be paused
- Name and description must be non-empty
- IP type must be "algorithm" or "circuit"
- Complexity level must be between 1 and 10
- Qubit count must be greater than 0
- Royalty percentage must not exceed 10000

#### transfer
Transfers ownership of a quantum IP token.

**Parameters:**
- `token-id` (uint): ID of the token to transfer
- `sender` (principal): Current owner address
- `recipient` (principal): New owner address

**Returns:** `(response bool uint)`

**Validations:**
- Caller must be the sender
- Sender must be the current token owner

#### verify-quantum-ip
Marks a quantum IP token as verified. Can only be called by authorized verifiers.

**Parameters:**
- `token-id` (uint): ID of the token to verify

**Returns:** `(response bool uint)`

**Validations:**
- Caller must be an authorized verifier
- Token must not be already verified

#### update-token-uri
Updates the URI for a token's documentation. Can only be called by token owner.

**Parameters:**
- `token-id` (uint): ID of the token
- `new-uri` (string-ascii 256): New URI

**Returns:** `(response bool uint)`

**Validations:**
- Caller must be the token owner

#### add-verifier
Adds an authorized verifier. Can only be called by contract owner.

**Parameters:**
- `verifier` (principal): Address to authorize

**Returns:** `(response bool uint)`

#### remove-verifier
Removes an authorized verifier. Can only be called by contract owner.

**Parameters:**
- `verifier` (principal): Address to deauthorize

**Returns:** `(response bool uint)`

#### set-registry-paused
Pauses or unpauses the registry. Can only be called by contract owner.

**Parameters:**
- `paused` (bool): True to pause, false to unpause

**Returns:** `(response bool uint)`

#### burn
Burns (destroys) a token. Can only be called by token owner.

**Parameters:**
- `token-id` (uint): ID of the token to burn

**Returns:** `(response bool uint)`

### Read-Only Functions

#### get-last-token-id
Returns the ID of the most recently minted token.

**Returns:** `(response uint uint)`

#### get-owner
Returns the owner of a specific token.

**Parameters:**
- `token-id` (uint): Token ID to query

**Returns:** `(response (optional principal) uint)`

#### get-token-uri
Returns the URI for a token's documentation.

**Parameters:**
- `token-id` (uint): Token ID to query

**Returns:** `(response (optional string-ascii) uint)`

#### get-quantum-ip-metadata
Returns complete metadata for a quantum IP token.

**Parameters:**
- `token-id` (uint): Token ID to query

**Returns:** `(response (optional {...}) uint)`

#### get-license-info
Returns licensing information for a token.

**Parameters:**
- `token-id` (uint): Token ID to query

**Returns:** `(response (optional {...}) uint)`

#### is-verifier
Checks if a principal is an authorized verifier.

**Parameters:**
- `verifier` (principal): Address to check

**Returns:** `(response bool uint)`

#### is-registry-paused
Checks if the registry is currently paused.

**Returns:** `(response bool uint)`

#### get-ownership-history-count
Returns the number of times a token has been transferred.

**Parameters:**
- `token-id` (uint): Token ID to query

**Returns:** `(response uint uint)`

#### get-ip-creator
Returns the original creator of a quantum IP token.

**Parameters:**
- `token-id` (uint): Token ID to query

**Returns:** `(response principal uint)`

#### is-verified
Checks if a token has been verified.

**Parameters:**
- `token-id` (uint): Token ID to query

**Returns:** `(response bool uint)`

#### get-algorithm-hash
Returns the cryptographic hash of the algorithm/circuit.

**Parameters:**
- `token-id` (uint): Token ID to query

**Returns:** `(response buff uint)`

#### get-ip-specs
Returns technical specifications (complexity, qubit count, type).

**Parameters:**
- `token-id` (uint): Token ID to query

**Returns:** `(response {...} uint)`

#### SIP-009 Functions
- `get-balance`: Returns balance for an account (always u0 for NFTs)
- `get-total-supply`: Returns total number of tokens minted
- `get-decimals`: Returns decimals (always u0 for NFTs)
- `get-name`: Returns "QuantumCode IP"
- `get-symbol`: Returns "QCIP"

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks wallet and ensure you have testnet STX tokens

2. Update the `settings/Testnet.toml` file with your deployment parameters

3. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure you have sufficient STX tokens for deployment fees

2. Update the `settings/Mainnet.toml` file with production parameters

3. Review and audit the contract thoroughly

4. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Post-Deployment Steps

1. **Add Authorized Verifiers**: Call `add-verifier` to authorize trusted entities who can verify quantum IP

2. **Configure Frontend**: Update your frontend application with the deployed contract address

3. **Monitor Contract**: Set up monitoring for contract events and transactions

4. **Document Contract Address**: Keep a secure record of the deployed contract principal

## Security Considerations

### Best Practices

1. **Algorithm Hash Verification**: Always verify the algorithm hash before accepting quantum IP. Store the algorithm/circuit securely off-chain and compare hashes.

2. **Authorized Verifiers**: Only grant verifier privileges to trusted quantum computing experts or institutions with proven expertise.

3. **License Terms**: Store complete license terms at the specified URI. The on-chain `terms-uri` should point to immutable documentation.

4. **Royalty Calculation**: Royalty percentages are stored but not automatically enforced. Implement off-chain or secondary contract logic for royalty distribution.

5. **Metadata Immutability**: Most metadata fields are immutable after minting. Only the URI can be updated by the token owner.

6. **Registry Pause**: The pause mechanism is for emergency situations only. Use responsibly to avoid disrupting legitimate users.

### Known Limitations

- **No Built-in Royalty Enforcement**: The contract stores royalty percentages but does not automatically enforce payment on transfers. This requires additional smart contract or off-chain logic.

- **URI Mutability**: Token owners can update URIs, which could potentially point to different documentation. Consider implementing additional verification mechanisms.

- **Off-chain Data Dependency**: The contract relies on off-chain storage for algorithm details and documentation. Ensure these resources remain available and immutable.

- **Verification Trust Model**: The verification system relies on authorized verifiers. Choose verifiers carefully and consider implementing multi-verifier requirements for high-value IP.

### Audit Status

This contract has not been formally audited. Users should:
- Conduct their own security review
- Consider a professional audit before mainnet deployment
- Start with small-value transactions
- Monitor for unexpected behavior

## License

This project's code is provided for review and use. Please refer to the LICENSE file for specific terms and conditions.

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Ensure all tests pass
4. Submit a pull request with a clear description

## Support and Contact

For questions, issues, or collaboration opportunities:

- Open an issue in the repository
- Review existing documentation in the `/docs` folder
- Check the Clarity language documentation: https://docs.stacks.co/clarity

## Acknowledgments

Built on the Stacks blockchain using the Clarity smart contract language. Special thanks to the quantum computing and blockchain communities for inspiration and support.
