# Relynk Smart Contracts

Smart contracts for Relynk - a Web3-native alternative to Linktree, Gumroad, and similar creator tools.

## Overview

Relynk enables creators to:
- Create personalized profile pages with custom usernames
- Share payment links and donation pages
- Publish gated content (articles, photos, premium posts)
- Own their data, payments, and interactions with no middlemen

## Architecture

The system uses a hybrid approach:
- **Onchain**: Profile creation, payments, content access control
- **Offchain**: Profile metadata (IPFS), content creation, frontend

## Contracts

### ProfileRegistry.sol
Manages user profiles and username registration:
- Username registration with validation
- Profile metadata stored on IPFS
- Profile ownership and transfers
- Platform fee collection

### PaymentProcessor.sol
Handles payments and donations:
- Payment link creation
- ETH and ERC20 token support (USDC, IDRX)
- Platform fee collection
- Donation functionality

### ContentGate.sol
Manages gated content access:
- Content creation with pricing
- Access control after payment
- Support for articles, photos, premium posts
- Encrypted content storage on IPFS

### MockTokens.sol
Mock ERC20 tokens for testing:
- MockUSDC (6 decimals)
- MockIDRX (18 decimals)
- Faucet functions for testing

## Deployment

### Local Testing
```bash
# Clone and install dependencies
forge install

# Compile contracts
forge build

# Run tests
forge test

# Run tests with gas reports
forge test --gas-report
```

### Deploy to Lisk L2
```bash
# Set environment variables
export PRIVATE_KEY=your_private_key
export LISK_RPC_URL=https://rpc.api.lisk.com

# Deploy to Lisk Mainnet
forge script script/DeployRelynk.s.sol --rpc-url $LISK_RPC_URL --private-key $PRIVATE_KEY --broadcast

# Deploy to Lisk Sepolia (Testnet)
forge script script/DeployRelynk.s.sol --rpc-url https://rpc.sepolia-api.lisk.com --private-key $PRIVATE_KEY --broadcast
```

## Configuration

### Platform Fees
- Profile creation: 0.001 ETH
- Payment/content platform fee: 2.5%

### Supported Tokens
- ETH (native)
- USDC (mock for testing)
- IDRX (mock for testing)

## Usage Examples

### Create a Profile
```solidity
// Pay platform fee and register username
profileRegistry.createProfile{value: 0.001 ether}(
    "augment",
    "QmProfileMetadataHash"
);
```

### Create Payment Link
```solidity
// Create a payment link for 10 USDC
paymentProcessor.createPaymentLink(
    "my-service",
    10 * 10**6, // 10 USDC
    usdcAddress,
    "My Service",
    "Professional consultation"
);
```

### Create Gated Content
```solidity
// Create premium article for 0.1 ETH
contentGate.createContent(
    "premium-article-1",
    0.1 ether,
    address(0), // ETH payment
    ContentGate.ContentType.ARTICLE,
    "QmEncryptedContentHash",
    "Premium Trading Strategy",
    "Exclusive content for subscribers"
);
```

### Make Payment
```solidity
// Pay for a service
paymentProcessor.makePayment{value: 0.1 ether}(
    "my-service",
    "Thank you for the great service!"
);
```

## Testing

The test suite covers:
- Profile registration and validation
- Payment processing (ETH and ERC20)
- Content gating and access control
- Donation functionality
- Invalid input handling

## Security Features

- ReentrancyGuard on all payment functions
- Input validation and access controls
- Platform fee limits (max 10%)
- Safe token transfers using OpenZeppelin

## Frontend Integration

Contracts emit events for easy frontend integration:
- `ProfileCreated` - New profile registration
- `PaymentMade` - Payment completed
- `ContentPurchased` - Content access granted
- `DonationMade` - Donation received

## License

MIT License
