# Relynk Smart Contract Deployment Guide

## Overview

This guide provides step-by-step instructions for deploying Relynk smart contracts to various blockchain networks.

## Prerequisites

1. **Node.js** (v16 or higher)
2. **Foundry** installed and configured
3. **Private key** for deployment wallet
4. **RPC URLs** for target networks
5. **Etherscan API keys** for contract verification

## Environment Setup

### 1. Install Dependencies

```bash
cd relynk-contract
forge install
```

### 2. Environment Variables

Create a `.env` file in the `relynk-contract` directory:

```bash
# Deployment
PRIVATE_KEY=0x... # Your deployment wallet private key
DEPLOYER_ADDRESS=0x... # Your deployment wallet address

# Network RPC URLs
ETHEREUM_RPC_URL=https://eth-mainnet.alchemyapi.io/v2/YOUR_KEY
POLYGON_RPC_URL=https://polygon-mainnet.alchemyapi.io/v2/YOUR_KEY
BSC_RPC_URL=https://bsc-dataseed1.binance.org
ARBITRUM_RPC_URL=https://arb1.arbitrum.io/rpc
OPTIMISM_RPC_URL=https://mainnet.optimism.io

# Testnet RPC URLs
SEPOLIA_RPC_URL=https://eth-sepolia.alchemyapi.io/v2/YOUR_KEY
MUMBAI_RPC_URL=https://polygon-mumbai.alchemyapi.io/v2/YOUR_KEY
BSC_TESTNET_RPC_URL=https://data-seed-prebsc-1-s1.binance.org:8545

# Etherscan API Keys
ETHERSCAN_API_KEY=YOUR_ETHERSCAN_API_KEY
POLYGONSCAN_API_KEY=YOUR_POLYGONSCAN_API_KEY
BSCSCAN_API_KEY=YOUR_BSCSCAN_API_KEY
ARBISCAN_API_KEY=YOUR_ARBISCAN_API_KEY
OPTIMISTIC_ETHERSCAN_API_KEY=YOUR_OPTIMISTIC_ETHERSCAN_API_KEY
```

### 3. Foundry Configuration

Update `foundry.toml`:

```toml
[profile.default]
src = "src"
out = "out"
libs = ["lib"]
solc_version = "0.8.24"
optimizer = true
optimizer_runs = 200
via_ir = true

[rpc_endpoints]
ethereum = "${ETHEREUM_RPC_URL}"
polygon = "${POLYGON_RPC_URL}"
bsc = "${BSC_RPC_URL}"
arbitrum = "${ARBITRUM_RPC_URL}"
optimism = "${OPTIMISM_RPC_URL}"
sepolia = "${SEPOLIA_RPC_URL}"
mumbai = "${MUMBAI_RPC_URL}"
bsc_testnet = "${BSC_TESTNET_RPC_URL}"

[etherscan]
ethereum = { key = "${ETHERSCAN_API_KEY}" }
polygon = { key = "${POLYGONSCAN_API_KEY}" }
bsc = { key = "${BSCSCAN_API_KEY}" }
arbitrum = { key = "${ARBISCAN_API_KEY}" }
optimism = { key = "${OPTIMISTIC_ETHERSCAN_API_KEY}" }
sepolia = { key = "${ETHERSCAN_API_KEY}" }
mumbai = { key = "${POLYGONSCAN_API_KEY}" }
bsc_testnet = { key = "${BSCSCAN_API_KEY}" }
```

## Deployment Process

### 1. Compile Contracts

```bash
forge build
```

### 2. Run Tests

```bash
forge test
```

### 3. Deploy to Testnet

#### Sepolia Testnet

```bash
forge script script/DeployRelynk.s.sol \
  --rpc-url sepolia \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

#### Polygon Mumbai Testnet

```bash
forge script script/DeployRelynk.s.sol \
  --rpc-url mumbai \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify \
  --etherscan-api-key $POLYGONSCAN_API_KEY
```

#### BSC Testnet

```bash
forge script script/DeployRelynk.s.sol \
  --rpc-url bsc_testnet \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify \
  --etherscan-api-key $BSCSCAN_API_KEY
```

### 4. Deploy to Mainnet

⚠️ **Warning**: Ensure thorough testing on testnets before mainnet deployment.

#### Ethereum Mainnet

```bash
forge script script/DeployRelynk.s.sol \
  --rpc-url ethereum \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

#### Polygon Mainnet

```bash
forge script script/DeployRelynk.s.sol \
  --rpc-url polygon \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify \
  --etherscan-api-key $POLYGONSCAN_API_KEY
```

## Post-Deployment Steps

### 1. Verify Deployment

After deployment, verify that all contracts are properly deployed and verified:

```bash
# Check contract addresses from deployment logs
# Verify on blockchain explorer
# Test basic functionality
```

### 2. Configure Supported Tokens

For mainnet deployments, update the deployment script to use real token addresses:

```solidity
// Update DeployRelynk.s.sol for mainnet
address[] memory supportedTokens = new address[](3);
supportedTokens[0] = 0xA0b86a33E6441E6C7D3E4C7C5C6C7D3E4C7C5C6C; // USDC
supportedTokens[1] = 0xdAC17F958D2ee523a2206206994597C13D831ec7; // USDT
supportedTokens[2] = 0x...; // IDRX (if available)
```

### 3. Set Up Access Control

```bash
# Authorize RelynkProcessor in ProfileRegistry
cast send $PROFILE_REGISTRY_ADDRESS \
  "setAuthorizedProcessor(address,bool)" \
  $RELYNK_PROCESSOR_ADDRESS \
  true \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY
```

### 4. Update Frontend Configuration

Update your frontend configuration with deployed addresses:

```typescript
// contracts/config.ts
export const CONTRACTS = {
  RelynkProcessor: {
    address: "0x...", // Deployed RelynkProcessor address
    abi: RelynkProcessorABI
  },
  ProfileRegistry: {
    address: "0x...", // Deployed ProfileRegistry address
    abi: ProfileRegistryABI
  },
  tokens: {
    USDC: {
      address: "0x...", // USDC address on target network
      decimals: 6,
      symbol: "USDC"
    },
    USDT: {
      address: "0x...", // USDT address on target network
      decimals: 6,
      symbol: "USDT"
    }
  }
};
```

## Network-Specific Considerations

### Ethereum Mainnet
- **Gas Costs**: High gas fees, optimize for gas efficiency
- **Token Addresses**: Use official USDC/USDT addresses
- **Security**: Maximum security requirements

### Polygon
- **Gas Costs**: Low gas fees, good for frequent transactions
- **Token Addresses**: Use Polygon-native USDC/USDT
- **Bridge**: Consider token bridging from Ethereum

### BSC (Binance Smart Chain)
- **Gas Costs**: Very low gas fees
- **Token Addresses**: Use BSC-native stablecoins
- **Centralization**: Consider BSC's centralized nature

### Arbitrum
- **Gas Costs**: Lower than Ethereum mainnet
- **Token Addresses**: Use Arbitrum-bridged tokens
- **L2 Benefits**: Faster transactions, lower costs

### Optimism
- **Gas Costs**: Lower than Ethereum mainnet
- **Token Addresses**: Use Optimism-bridged tokens
- **L2 Benefits**: Faster transactions, lower costs

## Security Checklist

### Pre-Deployment
- [ ] All tests passing
- [ ] Code reviewed and audited
- [ ] Deployment script tested on testnet
- [ ] Private keys secured
- [ ] Multi-sig setup for critical functions

### Post-Deployment
- [ ] Contract verification completed
- [ ] Basic functionality tested
- [ ] Access controls configured
- [ ] Emergency procedures documented
- [ ] Monitoring setup

## Monitoring and Maintenance

### 1. Set Up Monitoring

```typescript
// monitoring/events.ts
import { ethers } from 'ethers';

const provider = new ethers.providers.JsonRpcProvider(RPC_URL);
const relynkProcessor = new ethers.Contract(
  RELYNK_PROCESSOR_ADDRESS,
  RELYNK_PROCESSOR_ABI,
  provider
);

// Monitor payment events
relynkProcessor.on('PaymentProcessed', (linkId, payer, creator, linkType, amount, token, timestamp) => {
  console.log('Payment processed:', {
    linkId,
    payer,
    creator,
    amount: amount.toString(),
    token,
    timestamp: new Date(timestamp * 1000)
  });
});

// Monitor errors
relynkProcessor.on('error', (error) => {
  console.error('Contract error:', error);
});
```

### 2. Regular Maintenance

- Monitor gas usage and optimize if needed
- Update supported tokens as required
- Review and update platform fees
- Monitor for security issues
- Keep dependencies updated

## Troubleshooting

### Common Deployment Issues

**Insufficient Gas**:
```bash
# Increase gas limit
--gas-limit 3000000
```

**Nonce Issues**:
```bash
# Reset nonce
cast nonce $DEPLOYER_ADDRESS --rpc-url $RPC_URL
```

**Verification Failures**:
```bash
# Manual verification
forge verify-contract \
  $CONTRACT_ADDRESS \
  src/RelynkProcessor.sol:RelynkProcessor \
  --etherscan-api-key $ETHERSCAN_API_KEY \
  --constructor-args $(cast abi-encode "constructor(uint256,address,address[],address)" 250 $FEE_RECIPIENT [$USDC_ADDRESS] $PROFILE_REGISTRY_ADDRESS)
```

### Emergency Procedures

**Pause Functionality**:
- Implement emergency pause if critical issues found
- Use multi-sig for emergency actions
- Document incident response procedures

**Upgrade Path**:
- Deploy new contracts if upgrades needed
- Migrate data if necessary
- Coordinate with frontend team for updates

## Cost Estimation

### Deployment Costs (Approximate)

| Network | ProfileRegistry | RelynkProcessor | Total |
|---------|----------------|-----------------|-------|
| Ethereum | ~$200-500 | ~$300-700 | ~$500-1200 |
| Polygon | ~$1-5 | ~$2-8 | ~$3-13 |
| BSC | ~$2-10 | ~$3-15 | ~$5-25 |
| Arbitrum | ~$20-50 | ~$30-80 | ~$50-130 |
| Optimism | ~$20-50 | ~$30-80 | ~$50-130 |

*Costs vary based on network congestion and gas prices*

### Ongoing Costs

- Transaction fees for users
- Contract interaction costs
- Monitoring and maintenance
- Security audits and updates

## Support and Resources

- **Documentation**: Refer to other docs in this folder
- **Community**: Join Discord/Telegram for support
- **Issues**: Report bugs on GitHub
- **Security**: Contact security team for vulnerabilities

---

*This deployment guide should be updated as the project evolves and new networks are supported.*
