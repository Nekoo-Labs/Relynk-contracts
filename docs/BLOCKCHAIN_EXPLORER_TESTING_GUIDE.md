# Blockchain Explorer Testing Guide

## Overview

This guide provides step-by-step instructions for testing Relynk smart contracts directly through blockchain explorers like Etherscan, Polygonscan, or similar platforms.

## Prerequisites

1. **Wallet Setup**: MetaMask or similar wallet connected to the test network
2. **Test Tokens**: Sufficient test tokens (USDC, USDT, IDRX) for testing
3. **Contract Addresses**: Verified contract addresses on the blockchain explorer

## Contract Addresses

**Testnet Deployment** (Replace with actual addresses):
- RelynkProcessor: `0x1234567890123456789012345678901234567890`
- ProfileRegistry: `0x2345678901234567890123456789012345678901`
- MockUSDC: `0x3456789012345678901234567890123456789012`
- MockUSDT: `0x4567890123456789012345678901234567890123`
- MockIDRX: `0x5678901234567890123456789012345678901234`

## Testing Scenarios

### Scenario 1: Profile Creation

**Objective**: Create a user profile

**Steps**:
1. Navigate to ProfileRegistry contract on blockchain explorer
2. Go to "Write Contract" tab
3. Connect your wallet
4. Find `createProfile` function
5. Enter parameters:
   - `username`: "testuser123"
   - `ipfsHash`: "QmTestProfileHash123"
6. Click "Write" and confirm transaction

**Expected Result**:
- Transaction succeeds
- `ProfileCreated` event emitted
- Profile can be queried using `getProfile`

**Verification**:
- Call `getProfile("testuser123")` in "Read Contract" tab
- Should return your wallet address and IPFS hash

### Scenario 2: Token Approval

**Objective**: Approve tokens for spending by RelynkProcessor

**Steps**:
1. Navigate to MockUSDC contract
2. Go to "Write Contract" tab
3. Find `approve` function
4. Enter parameters:
   - `spender`: RelynkProcessor contract address
   - `amount`: "1000000000" (1000 USDC with 6 decimals)
5. Click "Write" and confirm transaction

**Expected Result**:
- Transaction succeeds
- Allowance set for RelynkProcessor

**Verification**:
- Call `allowance(yourAddress, relynkProcessorAddress)` in "Read Contract" tab
- Should return approved amount

### Scenario 3: One-Time Payment Link

**Objective**: Test one-time payment link functionality

**Prerequisites**: 
- Profile created
- Tokens approved
- Valid signature generated off-chain

**Link Data Example**:
```
linkId: "onetime-payment-123"
creator: 0x... (your address)
linkType: 0 (PAYMENT)
amountType: 0 (FIXED)
usageType: 0 (ONE_TIME)
amount: 100000000 (100 USDC)
token: 0x... (USDC address)
expires: 1735689600 (future timestamp)
metadata: "QmPaymentMeta123"
nonce: 12345
```

**Steps**:
1. Navigate to RelynkProcessor contract
2. Go to "Write Contract" tab
3. Find `processPayment` function
4. Enter parameters:
   - `linkData`: [linkId, creator, 0, 0, 0, amount, token, expires, metadata, nonce]
   - `signature`: "0x..." (generated signature)
   - `message`: "Test payment"
   - `customAmount`: 0 (ignored for fixed)
5. Click "Write" and confirm transaction

**Expected Result**:
- First payment succeeds
- `PaymentProcessed` event emitted
- Link marked as used

**Verification**:
- Call `usedLinks("onetime-payment-123")` - should return `true`
- Try same payment again - should fail with `LinkAlreadyUsed`

### Scenario 4: Reusable Payment Link

**Objective**: Test reusable payment link functionality

**Link Data**: Same as above but with `usageType: 1` (REUSABLE)

**Steps**:
1. Process payment once (same steps as Scenario 3)
2. Process payment again with same link data

**Expected Result**:
- Both payments succeed
- Two `PaymentProcessed` events emitted
- Link NOT marked as used

**Verification**:
- Call `usedLinks("reusable-payment-123")` - should return `false`
- Check creator earnings increased by 2x payment amount

### Scenario 5: Dynamic Donation

**Objective**: Test dynamic donation functionality

**Link Data**:
```
linkId: "donation-123"
creator: 0x... (your address)
linkType: 1 (DONATION)
amountType: 0 (ignored - always dynamic)
usageType: 1 (always reusable)
amount: 50000000 (suggested 50 USDC - ignored)
token: 0x... (USDC address)
expires: 1735689600
metadata: "QmDonationMeta123"
nonce: 54321
```

**Steps**:
1. Navigate to RelynkProcessor contract
2. Find `processDonation` function
3. Enter parameters:
   - `linkData`: [linkId, creator, 1, 0, 1, amount, token, expires, metadata, nonce]
   - `signature`: "0x..." (generated signature)
   - `message`: "Great work!"
   - `customAmount`: 75000000 (75 USDC - different from link amount)
5. Click "Write" and confirm transaction

**Expected Result**:
- Transaction succeeds
- `DonationProcessed` event emitted
- Creator receives 75 USDC (custom amount), not 50 USDC (link amount)

**Verification**:
- Check creator earnings - should show 75 USDC increase

### Scenario 6: Content Purchase

**Objective**: Test content purchase (always reusable)

**Link Data**:
```
linkId: "content-article-123"
creator: 0x... (your address)
linkType: 2 (CONTENT)
amountType: 0 (FIXED)
usageType: 1 (always reusable)
amount: 25000000 (25 USDC)
token: 0x... (USDC address)
expires: 1735689600
metadata: "QmContentMeta123"
nonce: 98765
```

**Steps**:
1. Navigate to RelynkProcessor contract
2. Find `purchaseContent` function
3. Enter parameters:
   - `linkData`: [linkId, creator, 2, 0, 1, amount, token, expires, metadata, nonce]
   - `signature`: "0x..." (generated signature)
4. Click "Write" and confirm transaction
5. Repeat purchase with different wallet

**Expected Result**:
- Both purchases succeed
- Two `ContentPurchased` events emitted
- Link never marked as used

**Verification**:
- Call `usedLinks("content-article-123")` - should return `false`
- Creator earnings increased by 2x content price

### Scenario 7: Multi-Token Earnings

**Objective**: Test earnings in multiple tokens

**Steps**:
1. Process payments in USDC (follow previous scenarios)
2. Process payments in USDT (change token address in link data)
3. Process payments in IDRX (change token address in link data)

**Verification**:
- Call `getCreatorEarnings(creatorAddress, usdcAddress)`
- Call `getCreatorEarnings(creatorAddress, usdtAddress)`
- Call `getCreatorEarnings(creatorAddress, idrxAddress)`
- Each should show separate earnings

### Scenario 8: Withdrawal with Platform Fees

**Objective**: Test withdrawal functionality with fee deduction

**Prerequisites**: Creator has earnings from previous tests

**Steps**:
1. Navigate to ProfileRegistry contract
2. Find `withdrawEarnings` function
3. Enter parameters:
   - `token`: USDC contract address
   - `amount`: 100000000 (100 USDC)
4. Click "Write" and confirm transaction

**Expected Result**:
- Transaction succeeds
- Creator receives ~97.5 USDC (100 - 2.5% fee)
- Fee recipient receives ~2.5 USDC
- `EarningsWithdrawn` event emitted

**Verification**:
- Check creator's USDC balance increased
- Check fee recipient's USDC balance increased
- Call `getCreatorEarnings` - available amount decreased

### Scenario 9: Custom Platform Fee

**Objective**: Test custom platform fee configuration

**Steps**:
1. Navigate to ProfileRegistry contract
2. Find `setProfileFeeConfig` function
3. Enter parameters:
   - `useCustomFees`: true
   - `platformFeePercent`: 500 (5%)
4. Click "Write" and confirm transaction
5. Perform withdrawal (Scenario 8)

**Expected Result**:
- Withdrawal uses 5% fee instead of default 2.5%
- Creator receives ~95 USDC (100 - 5% fee)
- Fee recipient receives ~5 USDC

## Common Testing Patterns

### Reading Contract State

**Check Token Support**:
```
Contract: RelynkProcessor
Function: supportedTokens
Input: [TOKEN_ADDRESS]
Expected: true
```

**Check Profile Exists**:
```
Contract: ProfileRegistry
Function: usernameExists
Input: "testuser123"
Expected: true (after profile creation)
```

**Check Link Usage**:
```
Contract: RelynkProcessor
Function: usedLinks
Input: "onetime-payment-123"
Expected: true (after one-time payment)
```

**Check Earnings**:
```
Contract: ProfileRegistry
Function: getCreatorEarnings
Input: [CREATOR_ADDRESS, TOKEN_ADDRESS]
Expected: [totalEarned, totalWithdrawn, availableToWithdraw]
```

### Event Verification

After each transaction, check the "Logs" tab for emitted events:

**PaymentProcessed Event**:
- `linkId`: Should match input
- `payer`: Should be your address
- `creator`: Should be creator address
- `amount`: Should match payment amount

**ProfileCreated Event**:
- `owner`: Should be your address
- `username`: Should match input
- `timestamp`: Should be recent

### Error Testing

**Test Invalid Signature**:
1. Use correct link data but wrong signature
2. Should fail with `InvalidSignature` error

**Test Expired Link**:
1. Use link data with past expiration timestamp
2. Should fail with `LinkExpired` error

**Test Insufficient Balance**:
1. Try payment without sufficient token balance
2. Should fail with ERC20 transfer error

**Test Unauthorized Access**:
1. Try calling `recordEarnings` directly
2. Should fail with `UnauthorizedProcessor` error

## Troubleshooting

### Common Issues

**Transaction Fails with "Execution Reverted"**:
- Check error message in transaction details
- Verify all parameters are correct
- Ensure sufficient gas limit

**Invalid Signature Error**:
- Verify signature was generated correctly
- Check that all link data fields match exactly
- Ensure correct private key was used for signing

**Token Transfer Fails**:
- Check token balance
- Verify approval amount is sufficient
- Confirm token contract address is correct

**Link Already Used Error**:
- Verify link is set as REUSABLE if multiple uses intended
- Check `usedLinks` mapping to confirm status

### Gas Estimation

Typical gas usage for common operations:
- Profile creation: ~150,000 gas
- Payment processing: ~180,000 gas
- Donation processing: ~160,000 gas
- Content purchase: ~150,000 gas
- Withdrawal: ~100,000 gas

### Best Practices

1. **Always verify contract addresses** before interacting
2. **Start with small amounts** for initial testing
3. **Check event logs** to confirm expected behavior
4. **Use testnet first** before mainnet deployment
5. **Keep track of nonces** to avoid replay issues
6. **Monitor gas prices** for cost-effective testing

## Advanced Testing

### Signature Generation (Off-chain)

For testing purposes, you can generate signatures using tools like:
- Ethers.js in browser console
- Hardhat scripts
- Custom testing applications

Example signature generation:
```javascript
const linkHash = ethers.utils.keccak256(
    ethers.utils.defaultAbiCoder.encode(
        ["string", "address", "uint8", "uint8", "uint8", "uint256", "address", "uint256", "string", "uint256"],
        [linkId, creator, linkType, amountType, usageType, amount, token, expires, metadata, nonce]
    )
);

const signature = await signer.signMessage(ethers.utils.arrayify(linkHash));
```

### Batch Testing

For comprehensive testing:
1. Create multiple profiles
2. Test all link types
3. Test all token types
4. Test edge cases (expiration, limits)
5. Test error conditions
6. Verify gas usage patterns

This guide provides a comprehensive framework for testing all Relynk smart contract functionality through blockchain explorers.
