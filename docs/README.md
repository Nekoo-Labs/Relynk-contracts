# Relynk Smart Contract Documentation

## 📋 Table of Contents

1. [Overview](#overview)
2. [Quick Start](#quick-start)
3. [Documentation Index](#documentation-index)
4. [Contract Architecture](#contract-architecture)
5. [Key Features](#key-features)
6. [Testing](#testing)
7. [Deployment](#deployment)
8. [Security](#security)
9. [Support](#support)

## 🌟 Overview

Relynk is a decentralized payment link system that enables users to create and process various types of payment links with on-chain execution. The system supports multiple tokens, flexible payment options, and comprehensive earnings management.

### Core Capabilities

- **Payment Links**: One-time or reusable payment links
- **Donations**: Always dynamic amount donations
- **Content Sales**: Digital content purchases (always reusable)
- **Product Sales**: Physical/digital product sales (always reusable)
- **Multi-Token Support**: USDC, USDT, IDRX, and extensible to other ERC20 tokens
- **Profile Management**: User profiles with earnings tracking
- **Platform Fees**: Configurable platform fees with custom options

## 🚀 Quick Start

### For Developers

```bash
# Clone and setup
git clone <repository-url>
cd relynk-contract
forge install

# Run tests
forge test

# Deploy to testnet
forge script script/DeployRelynk.s.sol --rpc-url sepolia --broadcast
```

### For Frontend Integration

```typescript
import { useRelynkProcessor, useProfileRegistry } from './hooks/useContracts';

// Create payment link
const linkData = createLinkData({
  linkId: "payment-123",
  creator: creatorAddress,
  linkType: LinkType.PAYMENT,
  usageType: UsageType.ONE_TIME,
  amount: "100000000", // 100 USDC
  // ... other parameters
});

// Process payment
await processPayment(linkData, signature, "Payment message", 0);
```

### For Blockchain Explorer Testing

1. Navigate to deployed contract on blockchain explorer
2. Connect your wallet
3. Use "Write Contract" tab to interact with functions
4. Monitor events in transaction logs

## 📚 Documentation Index

### Core Documentation

| Document | Description | Audience |
|----------|-------------|----------|
| [**Smart Contract Documentation**](./SMART_CONTRACT_DOCUMENTATION.md) | Complete overview of contracts, functions, and events | All users |
| [**API Reference**](./API_REFERENCE.md) | Detailed technical API documentation | Developers |
| [**Frontend Integration Guide**](./FRONTEND_INTEGRATION_GUIDE.md) | React/Next.js integration examples | Frontend developers |
| [**Blockchain Explorer Testing Guide**](./BLOCKCHAIN_EXPLORER_TESTING_GUIDE.md) | Step-by-step testing instructions | Testers, QA |
| [**Deployment Guide**](./DEPLOYMENT_GUIDE.md) | Network deployment instructions | DevOps, deployers |

### Quick Reference

- **Contract Addresses**: See deployment guide for network-specific addresses
- **Supported Tokens**: USDC (6 decimals), USDT (6 decimals), IDRX (2 decimals)
- **Platform Fee**: Default 2.5%, customizable 1-5%
- **Gas Estimates**: 150k-200k gas for most operations

## 🏗️ Contract Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Relynk Ecosystem                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────────┐    ┌──────────────────┐               │
│  │   Next.js App   │    │ RelynkProcessor  │               │
│  │  (Off-chain)    │───▶│   (On-chain)     │               │
│  │                 │    │                  │               │
│  │ • Create links  │    │ • Process        │               │
│  │ • Generate sigs │    │   payments       │               │
│  │ • IPFS storage  │    │ • Validate sigs  │               │
│  │ • User interface│    │ • Multi-token    │               │
│  └─────────────────┘    │   support        │               │
│                         └──────────────────┘               │
│                                   │                        │
│                                   ▼                        │
│                         ┌──────────────────┐               │
│                         │ ProfileRegistry  │               │
│                         │   (On-chain)     │               │
│                         │                  │               │
│                         │ • Manage         │               │
│                         │   profiles       │               │
│                         │ • Track earnings │               │
│                         │ • Handle         │               │
│                         │   withdrawals    │               │
│                         │ • Platform fees  │               │
│                         └──────────────────┘               │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### Contract Relationships

- **RelynkProcessor**: Main payment processing contract
- **ProfileRegistry**: Profile and earnings management
- **Mock Tokens**: Test ERC20 tokens (USDC, USDT, IDRX)

## ✨ Key Features

### Link Types and Behaviors

| Link Type | Amount Type | Usage Type | Reusable | Description |
|-----------|-------------|------------|----------|-------------|
| **PAYMENT** | Fixed/Dynamic | ONE_TIME/REUSABLE | User Choice | General payments |
| **DONATION** | Always Dynamic | Always REUSABLE | Yes | Charitable donations |
| **CONTENT** | Fixed | Always REUSABLE | Yes | Digital content purchases |
| **PRODUCT** | Fixed | Always REUSABLE | Yes | Physical/digital products |

### Multi-Token Support

- **USDC**: 6 decimals, widely supported stablecoin
- **USDT**: 6 decimals, popular stablecoin
- **IDRX**: 2 decimals, Indonesian Rupiah token
- **Extensible**: Easy to add new ERC20 tokens

### Security Features

- **Cryptographic Signatures**: All links must be signed by creator
- **Replay Protection**: Unique nonces prevent replay attacks
- **Expiration**: Time-bound link validity
- **Access Control**: Role-based permissions
- **Reentrancy Protection**: Guards against reentrancy attacks

## 🧪 Testing

### Run All Tests

```bash
forge test
```

### Run Specific Test Suite

```bash
forge test --match-contract RelynkTest
forge test --match-contract ProfileRegistryTest
forge test --match-contract RelynkProcessorTest
```

### Test Coverage

```bash
forge coverage
```

### Test Results Summary

- ✅ **22 tests passing** (including comprehensive new features)
- ✅ **Multi-token support** tested
- ✅ **One-time vs reusable** links tested
- ✅ **Dynamic donations** tested
- ✅ **Content/product reusability** tested

## 🚀 Deployment

### Testnet Deployment

```bash
# Sepolia
forge script script/DeployRelynk.s.sol --rpc-url sepolia --broadcast --verify

# Polygon Mumbai
forge script script/DeployRelynk.s.sol --rpc-url mumbai --broadcast --verify

# BSC Testnet
forge script script/DeployRelynk.s.sol --rpc-url bsc_testnet --broadcast --verify
```

### Mainnet Deployment

⚠️ **Ensure thorough testing before mainnet deployment**

```bash
# Ethereum Mainnet
forge script script/DeployRelynk.s.sol --rpc-url ethereum --broadcast --verify

# Polygon Mainnet
forge script script/DeployRelynk.s.sol --rpc-url polygon --broadcast --verify
```

### Post-Deployment Checklist

- [ ] Contract verification completed
- [ ] Basic functionality tested
- [ ] Access controls configured
- [ ] Frontend configuration updated
- [ ] Monitoring setup
- [ ] Documentation updated with addresses

## 🔒 Security

### Security Measures

1. **Signature Validation**: All payment links require valid creator signatures
2. **Replay Protection**: Unique nonces prevent transaction replay
3. **Access Control**: Role-based permissions for sensitive functions
4. **Reentrancy Guards**: Protection against reentrancy attacks
5. **Input Validation**: Comprehensive parameter validation
6. **Custom Errors**: Gas-efficient error handling

### Audit Recommendations

- [ ] Professional security audit before mainnet
- [ ] Formal verification of critical functions
- [ ] Bug bounty program
- [ ] Regular security reviews
- [ ] Incident response plan

### Best Practices

- Use multi-sig wallets for admin functions
- Implement emergency pause mechanisms
- Regular monitoring and alerting
- Keep dependencies updated
- Follow principle of least privilege

## 📞 Support

### Getting Help

- **Documentation**: Start with the documentation index above
- **GitHub Issues**: Report bugs and feature requests
- **Community**: Join Discord/Telegram for discussions
- **Security**: Contact security team for vulnerabilities

### Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

### Development Workflow

```bash
# Setup development environment
git clone <repository-url>
cd relynk-contract
forge install

# Make changes
# Add tests
forge test

# Submit PR
```

## 📄 License

This project is licensed under the MIT License. See LICENSE file for details.

## 🔄 Version History

- **v1.0.0**: Initial release with basic payment processing
- **v1.1.0**: Added multi-token support and enhanced features
- **v1.2.0**: Added one-time vs reusable links, dynamic donations
- **Current**: Full feature set with comprehensive testing

---

## 📋 Quick Reference Card

### Contract Functions

```solidity
// RelynkProcessor
processPayment(linkData, signature, message, customAmount)
processDonation(linkData, signature, message, customAmount)
purchaseContent(linkData, signature)
purchaseProduct(linkData, signature)

// ProfileRegistry
createProfile(username, ipfsHash)
withdrawEarnings(token, amount)
getCreatorEarnings(creator, token)
```

### Link Data Structure

```solidity
struct LinkData {
    string linkId;          // Unique identifier
    address creator;        // Creator's address
    LinkType linkType;      // PAYMENT, DONATION, CONTENT, PRODUCT
    AmountType amountType;  // FIXED, DYNAMIC
    UsageType usageType;    // ONE_TIME, REUSABLE
    uint256 amount;         // Amount in token units
    address token;          // Token contract address
    uint256 expires;        // Expiration timestamp
    string metadata;        // IPFS hash or metadata
    uint256 nonce;          // Unique nonce
}
```

### Error Codes

- `InvalidSignature()`: Invalid creator signature
- `LinkExpired()`: Link has expired
- `LinkAlreadyUsed()`: One-time link already used
- `InvalidAmount()`: Invalid amount specified
- `TokenNotSupported()`: Token not in supported list

---

*For detailed information on any topic, refer to the specific documentation files listed in the Documentation Index above.*
