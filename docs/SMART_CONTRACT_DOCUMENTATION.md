# Relynk Smart Contract Documentation

## Overview

Relynk is a decentralized payment link system that allows users to create and process various types of payment links off-chain with on-chain execution. The system supports multiple tokens and provides flexible payment options.

## Contract Architecture

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Next.js App   │    │ RelynkProcessor  │    │ ProfileRegistry │
│  (Off-chain)    │    │   (On-chain)     │    │   (On-chain)    │
├─────────────────┤    ├──────────────────┤    ├─────────────────┤
│ • Create links  │───▶│ • Process        │───▶│ • Manage        │
│ • Generate sigs │    │   payments       │    │   profiles      │
│ • IPFS storage  │    │ • Validate sigs  │    │ • Handle        │
│                 │    │ • Multi-token    │    │   withdrawals   │
└─────────────────┘    └──────────────────┘    └─────────────────┘
```

## Core Contracts

### 1. RelynkProcessor.sol
**Main payment processing contract**

**Address**: `[Deployed Address]`

**Purpose**: Handles all payment link processing with cryptographic signature validation.

### 2. ProfileRegistry.sol
**Profile and earnings management contract**

**Address**: `[Deployed Address]`

**Purpose**: Manages user profiles, earnings tracking, and withdrawal functionality.

### 3. MockTokens.sol
**Test token contracts**

**Addresses**:
- MockUSDC: `[Deployed Address]`
- MockUSDT: `[Deployed Address]`
- MockIDRX: `[Deployed Address]`

**Purpose**: ERC20 tokens for testing and demonstration.

## Supported Tokens

| Token | Symbol | Decimals | Description |
|-------|--------|----------|-------------|
| USD Coin | USDC | 6 | Stablecoin pegged to USD |
| Tether USD | USDT | 6 | Stablecoin pegged to USD |
| Indonesian Rupiah X | IDRX | 2 | Indonesian Rupiah token |

## Link Types and Behaviors

| Link Type | Amount Type | Usage Type | Reusable | Description |
|-----------|-------------|------------|----------|-------------|
| **PAYMENT** | Fixed/Dynamic | ONE_TIME/REUSABLE | User Choice | General payments |
| **DONATION** | Always Dynamic | Always REUSABLE | Yes | Charitable donations |
| **CONTENT** | Fixed | Always REUSABLE | Yes | Digital content purchases |
| **PRODUCT** | Fixed | Always REUSABLE | Yes | Physical/digital products |

## Data Structures

### LinkData Struct
```solidity
struct LinkData {
    string linkId;          // Unique identifier
    address creator;        // Creator's wallet address
    LinkType linkType;      // PAYMENT, DONATION, CONTENT, PRODUCT
    AmountType amountType;  // FIXED or DYNAMIC
    UsageType usageType;    // ONE_TIME or REUSABLE
    uint256 amount;         // Amount in token units
    address token;          // Token contract address
    uint256 expires;        // Expiration timestamp
    string metadata;        // IPFS hash or metadata
    uint256 nonce;          // Unique nonce for replay protection
}
```

### Profile Struct
```solidity
struct Profile {
    address owner;          // Profile owner address
    string ipfsHash;        // IPFS hash for metadata
    uint256 createdAt;      // Creation timestamp
    uint256 updatedAt;      // Last update timestamp
}
```

## Key Functions

### RelynkProcessor Functions

#### processPayment()
```solidity
function processPayment(
    LinkData calldata linkData,
    bytes calldata signature,
    string calldata message,
    uint256 customAmount
) external nonReentrant
```
**Purpose**: Process general payments
**Parameters**:
- `linkData`: Payment link data
- `signature`: Creator's cryptographic signature
- `message`: Optional message from payer
- `customAmount`: Amount for dynamic payments (ignored for fixed)

#### processDonation()
```solidity
function processDonation(
    LinkData calldata linkData,
    bytes calldata signature,
    string calldata message,
    uint256 customAmount
) external nonReentrant
```
**Purpose**: Process donations (always dynamic amount)
**Parameters**:
- `linkData`: Donation link data
- `signature`: Creator's cryptographic signature
- `message`: Message from donor
- `customAmount`: Donation amount (required, ignores linkData.amount)

#### purchaseContent()
```solidity
function purchaseContent(
    LinkData calldata linkData,
    bytes calldata signature
) external nonReentrant
```
**Purpose**: Purchase digital content (always reusable)
**Parameters**:
- `linkData`: Content link data
- `signature`: Creator's cryptographic signature

#### purchaseProduct()
```solidity
function purchaseProduct(
    LinkData calldata linkData,
    bytes calldata signature
) external nonReentrant
```
**Purpose**: Purchase products (always reusable)
**Parameters**:
- `linkData`: Product link data
- `signature`: Creator's cryptographic signature

### ProfileRegistry Functions

#### createProfile()
```solidity
function createProfile(
    string calldata username,
    string calldata ipfsHash
) external
```
**Purpose**: Create a user profile
**Parameters**:
- `username`: Unique username (3-20 chars, alphanumeric + hyphens)
- `ipfsHash`: IPFS hash containing profile metadata

#### withdrawEarnings()
```solidity
function withdrawEarnings(
    address token,
    uint256 amount
) external nonReentrant
```
**Purpose**: Withdraw earnings with platform fee deduction
**Parameters**:
- `token`: Token contract address
- `amount`: Amount to withdraw

#### getCreatorEarnings()
```solidity
function getCreatorEarnings(
    address creator,
    address token
) external view returns (
    uint256 totalEarned,
    uint256 totalWithdrawn,
    uint256 availableToWithdraw
)
```
**Purpose**: Get creator's earnings for a specific token
**Parameters**:
- `creator`: Creator's address
- `token`: Token contract address

## Events

### RelynkProcessor Events

#### PaymentProcessed
```solidity
event PaymentProcessed(
    string indexed linkId,
    address indexed payer,
    address indexed creator,
    LinkType linkType,
    uint256 amount,
    address token,
    uint256 timestamp
);
```

#### DonationProcessed
```solidity
event DonationProcessed(
    string indexed linkId,
    address indexed donor,
    address indexed creator,
    uint256 amount,
    uint256 platformFee,
    address token,
    string message,
    uint256 timestamp
);
```

#### ContentPurchased
```solidity
event ContentPurchased(
    string indexed linkId,
    address indexed buyer,
    address indexed creator,
    uint256 amount,
    address token,
    uint256 timestamp
);
```

#### ProductPurchased
```solidity
event ProductPurchased(
    string indexed linkId,
    address indexed buyer,
    address indexed creator,
    uint256 amount,
    address token,
    uint256 timestamp
);
```

### ProfileRegistry Events

#### ProfileCreated
```solidity
event ProfileCreated(
    address indexed owner,
    string indexed username,
    string ipfsHash,
    uint256 timestamp
);
```

#### EarningsWithdrawn
```solidity
event EarningsWithdrawn(
    address indexed creator,
    uint256 totalAmount,
    uint256 creatorAmount,
    uint256 platformFee,
    address token
);
```

## Error Codes

### RelynkProcessor Errors

| Error | Description |
|-------|-------------|
| `RelynkProcessor__InvalidSignature()` | Invalid creator signature |
| `RelynkProcessor__LinkExpired()` | Link has expired |
| `RelynkProcessor__LinkAlreadyUsed()` | One-time link already used |
| `RelynkProcessor__InvalidAmount()` | Invalid amount (zero or negative) |
| `RelynkProcessor__TokenNotSupported()` | Token not in supported list |
| `RelynkProcessor__NotPaymentLink()` | Wrong link type for payment |
| `RelynkProcessor__NotDonationLink()` | Wrong link type for donation |
| `RelynkProcessor__NotContentLink()` | Wrong link type for content |
| `RelynkProcessor__NotProductLink()` | Wrong link type for product |

### ProfileRegistry Errors

| Error | Description |
|-------|-------------|
| `ProfileRegistry__UsernameTooShort()` | Username less than 3 characters |
| `ProfileRegistry__UsernameTooLong()` | Username more than 20 characters |
| `ProfileRegistry__UsernameAlreadyTaken()` | Username already exists |
| `ProfileRegistry__InvalidUsernameFormat()` | Invalid characters or format |
| `ProfileRegistry__NoProfileFound()` | Profile doesn't exist |
| `ProfileRegistry__InsufficientPlatformFee()` | Insufficient balance for withdrawal |
| `ProfileRegistry__TokenNotSupported()` | Token not supported |
| `ProfileRegistry__UnauthorizedProcessor()` | Caller not authorized |

## Frontend Integration Guide

### 1. Creating Payment Links (Off-chain)

```javascript
// Example: Create a payment link
const linkData = {
    linkId: "payment-shoes-123",
    creator: "0x...", // Creator's wallet address
    linkType: 0, // PAYMENT
    amountType: 0, // FIXED
    usageType: 0, // ONE_TIME
    amount: "100000000", // 100 USDC (6 decimals)
    token: "0x...", // USDC contract address
    expires: Math.floor(Date.now() / 1000) + 3600, // 1 hour from now
    metadata: "QmPaymentMetadata123", // IPFS hash
    nonce: 12345
};

// Hash the link data
const linkHash = ethers.utils.keccak256(
    ethers.utils.defaultAbiCoder.encode(
        ["string", "address", "uint8", "uint8", "uint8", "uint256", "address", "uint256", "string", "uint256"],
        [linkData.linkId, linkData.creator, linkData.linkType, linkData.amountType,
         linkData.usageType, linkData.amount, linkData.token, linkData.expires,
         linkData.metadata, linkData.nonce]
    )
);

// Sign the hash
const signature = await signer.signMessage(ethers.utils.arrayify(linkHash));
```

### 2. Processing Payments (On-chain)

```javascript
// Example: Process a payment
const relynkProcessor = new ethers.Contract(RELYNK_PROCESSOR_ADDRESS, abi, signer);

// Approve token transfer first
const token = new ethers.Contract(TOKEN_ADDRESS, erc20Abi, signer);
await token.approve(RELYNK_PROCESSOR_ADDRESS, amount);

// Process payment
await relynkProcessor.processPayment(
    linkData,
    signature,
    "Payment for shoes",
    0 // customAmount (ignored for fixed payments)
);
```

### 3. Creating Profiles

```javascript
// Example: Create a profile
const profileRegistry = new ethers.Contract(PROFILE_REGISTRY_ADDRESS, abi, signer);

await profileRegistry.createProfile(
    "myusername",
    "QmProfileMetadataHash"
);
```

### 4. Withdrawing Earnings

```javascript
// Example: Withdraw earnings
await profileRegistry.withdrawEarnings(
    TOKEN_ADDRESS, // Token to withdraw
    "50000000" // 50 USDC (6 decimals)
);
```

### 5. Checking Earnings

```javascript
// Example: Check earnings
const earnings = await profileRegistry.getCreatorEarnings(
    CREATOR_ADDRESS,
    TOKEN_ADDRESS
);

console.log("Total Earned:", earnings.totalEarned.toString());
console.log("Total Withdrawn:", earnings.totalWithdrawn.toString());
console.log("Available:", earnings.availableToWithdraw.toString());
```

## Testing on Blockchain Explorer

### 1. Contract Verification

Ensure contracts are verified on the blockchain explorer with the following constructor parameters:

**RelynkProcessor**:
- `_defaultPlatformFeePercent`: 250 (2.5%)
- `_feeRecipient`: Fee recipient address
- `_supportedTokens`: Array of token addresses
- `_profileRegistry`: ProfileRegistry contract address

**ProfileRegistry**:
- `_defaultPlatformFeePercent`: 250 (2.5%)
- `_feeRecipient`: Fee recipient address
- `_supportedTokens`: Array of token addresses

### 2. Reading Contract State

**Check if token is supported**:
```
Function: supportedTokens
Input: [TOKEN_ADDRESS]
Output: true/false
```

**Check profile exists**:
```
Function: usernameExists
Input: "username"
Output: true/false
```

**Check link usage**:
```
Function: usedLinks
Input: "link-id"
Output: true/false
```

### 3. Common Test Scenarios

#### Scenario 1: One-time Payment Link
1. Create link with `usageType = 0` (ONE_TIME)
2. Process payment once ✅
3. Try to process again ❌ (should fail with LinkAlreadyUsed)

#### Scenario 2: Reusable Payment Link
1. Create link with `usageType = 1` (REUSABLE)
2. Process payment once ✅
3. Process payment again ✅ (should succeed)

#### Scenario 3: Dynamic Donation
1. Create donation link with any `amountType`
2. Call `processDonation` with custom amount ✅
3. Amount from link is ignored, custom amount is used

#### Scenario 4: Content Purchase
1. Create content link
2. Purchase content once ✅
3. Purchase same content again ✅ (always reusable)

#### Scenario 5: Multi-token Withdrawal
1. Earn USDC and USDT
2. Check earnings for each token separately
3. Withdraw each token separately
4. Verify platform fees deducted correctly

## Platform Fees

- **Default Platform Fee**: 2.5% (250 basis points)
- **Custom Fee Range**: 1-5% (100-500 basis points)
- **Fee Application**: Only on withdrawal, not on each transaction
- **Fee Calculation**: `platformFee = (amount * feePercent) / 10000`

## Security Considerations

1. **Signature Validation**: All links must be cryptographically signed by the creator
2. **Replay Protection**: Each link has a unique nonce to prevent replay attacks
3. **Expiration**: Links have expiration timestamps for time-bound validity
4. **Access Control**: Only authorized processors can record earnings
5. **Reentrancy Protection**: All state-changing functions use `nonReentrant` modifier

## Gas Optimization

- **Custom Errors**: Used throughout for gas-efficient error handling
- **Batch Operations**: Multiple earnings can be tracked per user per token
- **Minimal Storage**: Only essential data stored on-chain, metadata on IPFS

## IPFS Integration

### Profile Metadata Structure
```json
{
    "name": "User Display Name",
    "bio": "User biography",
    "avatar": "ipfs://QmAvatarHash",
    "social": {
        "twitter": "@username",
        "github": "username",
        "website": "https://example.com"
    }
}
```

### Link Metadata Structure
```json
{
    "title": "Payment for Shoes",
    "description": "High-quality running shoes",
    "image": "ipfs://QmImageHash",
    "category": "footwear",
    "tags": ["shoes", "running", "sports"]
}
```

## Deployment Addresses

**Testnet Deployment** (Update with actual addresses):
- RelynkProcessor: `0x...`
- ProfileRegistry: `0x...`
- MockUSDC: `0x...`
- MockUSDT: `0x...`
- MockIDRX: `0x...`

**Mainnet Deployment** (Update with actual addresses):
- RelynkProcessor: `0x...`
- ProfileRegistry: `0x...`
- USDC: `0xA0b86a33E6441E6C7D3E4C7C5C6C7D3E4C7C5C6C` (Example)
- USDT: `0xdAC17F958D2ee523a2206206994597C13D831ec7` (Example)

## Support and Resources

- **GitHub Repository**: [Repository URL]
- **Documentation**: [Documentation URL]
- **Discord/Telegram**: [Community Links]
- **Bug Reports**: [Issue Tracker URL]

---

*This documentation is maintained by the Relynk development team. For technical support or questions, please refer to the community channels or create an issue in the GitHub repository.*
