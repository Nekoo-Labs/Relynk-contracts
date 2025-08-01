# Frontend Integration Guide

## Overview

This guide provides comprehensive examples for integrating Relynk smart contracts with your Next.js frontend application.

## Installation

```bash
npm install ethers @rainbow-me/rainbowkit wagmi viem
```

## Contract Setup

### Contract Addresses and ABIs

```typescript
// contracts/config.ts
export const CONTRACTS = {
  RelynkProcessor: {
    address: "0x...", // Replace with deployed address
    abi: RelynkProcessorABI
  },
  ProfileRegistry: {
    address: "0x...", // Replace with deployed address  
    abi: ProfileRegistryABI
  },
  tokens: {
    USDC: {
      address: "0x...",
      decimals: 6,
      symbol: "USDC"
    },
    USDT: {
      address: "0x...",
      decimals: 6,
      symbol: "USDT"
    },
    IDRX: {
      address: "0x...",
      decimals: 2,
      symbol: "IDRX"
    }
  }
};
```

### Contract Instances

```typescript
// hooks/useContracts.ts
import { useContract, useProvider, useSigner } from 'wagmi';
import { CONTRACTS } from '../contracts/config';

export function useRelynkProcessor() {
  const { data: signer } = useSigner();
  
  return useContract({
    address: CONTRACTS.RelynkProcessor.address,
    abi: CONTRACTS.RelynkProcessor.abi,
    signerOrProvider: signer
  });
}

export function useProfileRegistry() {
  const { data: signer } = useSigner();
  
  return useContract({
    address: CONTRACTS.ProfileRegistry.address,
    abi: CONTRACTS.ProfileRegistry.abi,
    signerOrProvider: signer
  });
}
```

## Core Functions

### 1. Profile Management

```typescript
// hooks/useProfile.ts
import { useState } from 'react';
import { useProfileRegistry } from './useContracts';

export function useProfile() {
  const profileRegistry = useProfileRegistry();
  const [loading, setLoading] = useState(false);

  const createProfile = async (username: string, ipfsHash: string) => {
    if (!profileRegistry) throw new Error('Contract not available');
    
    setLoading(true);
    try {
      const tx = await profileRegistry.createProfile(username, ipfsHash);
      await tx.wait();
      return tx;
    } finally {
      setLoading(false);
    }
  };

  const getProfile = async (username: string) => {
    if (!profileRegistry) return null;
    
    try {
      const profile = await profileRegistry.getProfile(username);
      return {
        owner: profile.owner,
        ipfsHash: profile.ipfsHash,
        createdAt: profile.createdAt.toNumber(),
        updatedAt: profile.updatedAt.toNumber()
      };
    } catch (error) {
      return null;
    }
  };

  const checkUsernameAvailable = async (username: string) => {
    if (!profileRegistry) return false;
    return await profileRegistry.isUsernameAvailable(username);
  };

  return {
    createProfile,
    getProfile,
    checkUsernameAvailable,
    loading
  };
}
```

### 2. Link Creation (Off-chain)

```typescript
// utils/linkCreation.ts
import { ethers } from 'ethers';

export enum LinkType {
  PAYMENT = 0,
  DONATION = 1,
  CONTENT = 2,
  PRODUCT = 3
}

export enum AmountType {
  FIXED = 0,
  DYNAMIC = 1
}

export enum UsageType {
  ONE_TIME = 0,
  REUSABLE = 1
}

export interface LinkData {
  linkId: string;
  creator: string;
  linkType: LinkType;
  amountType: AmountType;
  usageType: UsageType;
  amount: string;
  token: string;
  expires: number;
  metadata: string;
  nonce: number;
}

export function createLinkData(params: {
  linkId: string;
  creator: string;
  linkType: LinkType;
  amountType: AmountType;
  usageType: UsageType;
  amount: string;
  token: string;
  expiresInHours: number;
  metadata: string;
}): LinkData {
  return {
    ...params,
    expires: Math.floor(Date.now() / 1000) + (params.expiresInHours * 3600),
    nonce: Math.floor(Math.random() * 1000000)
  };
}

export function hashLinkData(linkData: LinkData): string {
  return ethers.utils.keccak256(
    ethers.utils.defaultAbiCoder.encode(
      [
        "string", "address", "uint8", "uint8", "uint8", 
        "uint256", "address", "uint256", "string", "uint256"
      ],
      [
        linkData.linkId,
        linkData.creator,
        linkData.linkType,
        linkData.amountType,
        linkData.usageType,
        linkData.amount,
        linkData.token,
        linkData.expires,
        linkData.metadata,
        linkData.nonce
      ]
    )
  );
}

export async function signLinkData(
  linkData: LinkData, 
  signer: ethers.Signer
): Promise<string> {
  const hash = hashLinkData(linkData);
  return await signer.signMessage(ethers.utils.arrayify(hash));
}
```

### 3. Payment Processing

```typescript
// hooks/usePayments.ts
import { useState } from 'react';
import { useRelynkProcessor } from './useContracts';
import { LinkData } from '../utils/linkCreation';
import { parseUnits } from 'ethers/lib/utils';

export function usePayments() {
  const relynkProcessor = useRelynkProcessor();
  const [loading, setLoading] = useState(false);

  const processPayment = async (
    linkData: LinkData,
    signature: string,
    message: string,
    customAmount?: string
  ) => {
    if (!relynkProcessor) throw new Error('Contract not available');
    
    setLoading(true);
    try {
      const tx = await relynkProcessor.processPayment(
        linkData,
        signature,
        message,
        customAmount || "0"
      );
      await tx.wait();
      return tx;
    } finally {
      setLoading(false);
    }
  };

  const processDonation = async (
    linkData: LinkData,
    signature: string,
    message: string,
    donationAmount: string
  ) => {
    if (!relynkProcessor) throw new Error('Contract not available');
    
    setLoading(true);
    try {
      const tx = await relynkProcessor.processDonation(
        linkData,
        signature,
        message,
        donationAmount
      );
      await tx.wait();
      return tx;
    } finally {
      setLoading(false);
    }
  };

  const purchaseContent = async (
    linkData: LinkData,
    signature: string
  ) => {
    if (!relynkProcessor) throw new Error('Contract not available');
    
    setLoading(true);
    try {
      const tx = await relynkProcessor.purchaseContent(linkData, signature);
      await tx.wait();
      return tx;
    } finally {
      setLoading(false);
    }
  };

  const purchaseProduct = async (
    linkData: LinkData,
    signature: string
  ) => {
    if (!relynkProcessor) throw new Error('Contract not available');
    
    setLoading(true);
    try {
      const tx = await relynkProcessor.purchaseProduct(linkData, signature);
      await tx.wait();
      return tx;
    } finally {
      setLoading(false);
    }
  };

  return {
    processPayment,
    processDonation,
    purchaseContent,
    purchaseProduct,
    loading
  };
}
```

### 4. Token Management

```typescript
// hooks/useTokens.ts
import { useState } from 'react';
import { useContract, useSigner } from 'wagmi';
import { ERC20_ABI } from '../contracts/abis';
import { CONTRACTS } from '../contracts/config';

export function useTokens() {
  const { data: signer } = useSigner();
  const [loading, setLoading] = useState(false);

  const getTokenContract = (tokenAddress: string) => {
    return useContract({
      address: tokenAddress,
      abi: ERC20_ABI,
      signerOrProvider: signer
    });
  };

  const approveToken = async (
    tokenAddress: string,
    spenderAddress: string,
    amount: string
  ) => {
    const tokenContract = getTokenContract(tokenAddress);
    if (!tokenContract) throw new Error('Token contract not available');
    
    setLoading(true);
    try {
      const tx = await tokenContract.approve(spenderAddress, amount);
      await tx.wait();
      return tx;
    } finally {
      setLoading(false);
    }
  };

  const getTokenBalance = async (
    tokenAddress: string,
    userAddress: string
  ) => {
    const tokenContract = getTokenContract(tokenAddress);
    if (!tokenContract) return "0";
    
    try {
      const balance = await tokenContract.balanceOf(userAddress);
      return balance.toString();
    } catch (error) {
      return "0";
    }
  };

  const getAllowance = async (
    tokenAddress: string,
    ownerAddress: string,
    spenderAddress: string
  ) => {
    const tokenContract = getTokenContract(tokenAddress);
    if (!tokenContract) return "0";
    
    try {
      const allowance = await tokenContract.allowance(ownerAddress, spenderAddress);
      return allowance.toString();
    } catch (error) {
      return "0";
    }
  };

  return {
    approveToken,
    getTokenBalance,
    getAllowance,
    loading
  };
}
```

### 5. Earnings Management

```typescript
// hooks/useEarnings.ts
import { useState } from 'react';
import { useProfileRegistry } from './useContracts';

export function useEarnings() {
  const profileRegistry = useProfileRegistry();
  const [loading, setLoading] = useState(false);

  const getEarnings = async (creatorAddress: string, tokenAddress: string) => {
    if (!profileRegistry) return null;
    
    try {
      const earnings = await profileRegistry.getCreatorEarnings(
        creatorAddress,
        tokenAddress
      );
      return {
        totalEarned: earnings.totalEarned.toString(),
        totalWithdrawn: earnings.totalWithdrawn.toString(),
        availableToWithdraw: earnings.availableToWithdraw.toString()
      };
    } catch (error) {
      return null;
    }
  };

  const withdrawEarnings = async (tokenAddress: string, amount: string) => {
    if (!profileRegistry) throw new Error('Contract not available');
    
    setLoading(true);
    try {
      const tx = await profileRegistry.withdrawEarnings(tokenAddress, amount);
      await tx.wait();
      return tx;
    } finally {
      setLoading(false);
    }
  };

  const setCustomFee = async (useCustomFees: boolean, feePercent: number) => {
    if (!profileRegistry) throw new Error('Contract not available');
    
    setLoading(true);
    try {
      const tx = await profileRegistry.setProfileFeeConfig(
        useCustomFees,
        feePercent * 100 // Convert percentage to basis points
      );
      await tx.wait();
      return tx;
    } finally {
      setLoading(false);
    }
  };

  return {
    getEarnings,
    withdrawEarnings,
    setCustomFee,
    loading
  };
}
```

## React Components

### 1. Payment Link Creator

```tsx
// components/PaymentLinkCreator.tsx
import React, { useState } from 'react';
import { useSigner } from 'wagmi';
import { 
  createLinkData, 
  signLinkData, 
  LinkType, 
  AmountType, 
  UsageType 
} from '../utils/linkCreation';
import { CONTRACTS } from '../contracts/config';

export function PaymentLinkCreator() {
  const { data: signer } = useSigner();
  const [formData, setFormData] = useState({
    title: '',
    description: '',
    amount: '',
    token: CONTRACTS.tokens.USDC.address,
    linkType: LinkType.PAYMENT,
    amountType: AmountType.FIXED,
    usageType: UsageType.ONE_TIME,
    expiresInHours: 24
  });
  const [loading, setLoading] = useState(false);
  const [generatedLink, setGeneratedLink] = useState<string | null>(null);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!signer) return;

    setLoading(true);
    try {
      const linkId = `payment-${Date.now()}`;
      const creatorAddress = await signer.getAddress();
      
      const linkData = createLinkData({
        linkId,
        creator: creatorAddress,
        linkType: formData.linkType,
        amountType: formData.amountType,
        usageType: formData.usageType,
        amount: parseUnits(formData.amount, 6).toString(), // Assuming 6 decimals
        token: formData.token,
        expiresInHours: formData.expiresInHours,
        metadata: JSON.stringify({
          title: formData.title,
          description: formData.description
        })
      });

      const signature = await signLinkData(linkData, signer);
      
      // Store link data and signature (in your database/IPFS)
      const linkUrl = `${window.location.origin}/pay/${linkId}`;
      setGeneratedLink(linkUrl);
      
    } catch (error) {
      console.error('Error creating link:', error);
    } finally {
      setLoading(false);
    }
  };

  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      <div>
        <label className="block text-sm font-medium">Title</label>
        <input
          type="text"
          value={formData.title}
          onChange={(e) => setFormData({...formData, title: e.target.value})}
          className="mt-1 block w-full border rounded-md px-3 py-2"
          required
        />
      </div>

      <div>
        <label className="block text-sm font-medium">Amount</label>
        <input
          type="number"
          step="0.01"
          value={formData.amount}
          onChange={(e) => setFormData({...formData, amount: e.target.value})}
          className="mt-1 block w-full border rounded-md px-3 py-2"
          required
        />
      </div>

      <div>
        <label className="block text-sm font-medium">Token</label>
        <select
          value={formData.token}
          onChange={(e) => setFormData({...formData, token: e.target.value})}
          className="mt-1 block w-full border rounded-md px-3 py-2"
        >
          <option value={CONTRACTS.tokens.USDC.address}>USDC</option>
          <option value={CONTRACTS.tokens.USDT.address}>USDT</option>
          <option value={CONTRACTS.tokens.IDRX.address}>IDRX</option>
        </select>
      </div>

      <div>
        <label className="block text-sm font-medium">Usage Type</label>
        <select
          value={formData.usageType}
          onChange={(e) => setFormData({...formData, usageType: Number(e.target.value)})}
          className="mt-1 block w-full border rounded-md px-3 py-2"
        >
          <option value={UsageType.ONE_TIME}>One-time use</option>
          <option value={UsageType.REUSABLE}>Reusable</option>
        </select>
      </div>

      <button
        type="submit"
        disabled={loading}
        className="w-full bg-blue-600 text-white py-2 px-4 rounded-md hover:bg-blue-700 disabled:opacity-50"
      >
        {loading ? 'Creating...' : 'Create Payment Link'}
      </button>

      {generatedLink && (
        <div className="mt-4 p-4 bg-green-50 border border-green-200 rounded-md">
          <p className="text-sm font-medium text-green-800">Link created successfully!</p>
          <p className="text-sm text-green-600 break-all">{generatedLink}</p>
        </div>
      )}
    </form>
  );
}
```

### 2. Payment Processor

```tsx
// components/PaymentProcessor.tsx
import React, { useState, useEffect } from 'react';
import { useAccount } from 'wagmi';
import { usePayments } from '../hooks/usePayments';
import { useTokens } from '../hooks/useTokens';
import { LinkData } from '../utils/linkCreation';
import { formatUnits, parseUnits } from 'ethers/lib/utils';

interface PaymentProcessorProps {
  linkData: LinkData;
  signature: string;
}

export function PaymentProcessor({ linkData, signature }: PaymentProcessorProps) {
  const { address } = useAccount();
  const { processPayment, loading: paymentLoading } = usePayments();
  const { approveToken, getTokenBalance, getAllowance, loading: tokenLoading } = useTokens();
  
  const [customAmount, setCustomAmount] = useState('');
  const [message, setMessage] = useState('');
  const [needsApproval, setNeedsApproval] = useState(false);
  const [balance, setBalance] = useState('0');

  useEffect(() => {
    if (address && linkData.token) {
      checkBalanceAndApproval();
    }
  }, [address, linkData.token]);

  const checkBalanceAndApproval = async () => {
    if (!address) return;

    const userBalance = await getTokenBalance(linkData.token, address);
    setBalance(userBalance);

    const allowance = await getAllowance(
      linkData.token,
      address,
      CONTRACTS.RelynkProcessor.address
    );

    const requiredAmount = linkData.amountType === 0 
      ? linkData.amount 
      : parseUnits(customAmount || '0', 6).toString();

    setNeedsApproval(BigNumber.from(allowance).lt(requiredAmount));
  };

  const handleApprove = async () => {
    const amount = linkData.amountType === 0 
      ? linkData.amount 
      : parseUnits(customAmount, 6).toString();

    await approveToken(
      linkData.token,
      CONTRACTS.RelynkProcessor.address,
      amount
    );
    
    setNeedsApproval(false);
  };

  const handlePayment = async () => {
    const amount = linkData.amountType === 1 
      ? parseUnits(customAmount, 6).toString() 
      : '0';

    await processPayment(linkData, signature, message, amount);
  };

  const displayAmount = linkData.amountType === 0 
    ? formatUnits(linkData.amount, 6)
    : customAmount;

  return (
    <div className="max-w-md mx-auto bg-white rounded-lg shadow-md p-6">
      <h2 className="text-xl font-bold mb-4">Payment Details</h2>
      
      <div className="space-y-4">
        <div>
          <label className="block text-sm font-medium">Amount</label>
          {linkData.amountType === 0 ? (
            <p className="text-lg font-semibold">{displayAmount} USDC</p>
          ) : (
            <input
              type="number"
              step="0.01"
              value={customAmount}
              onChange={(e) => setCustomAmount(e.target.value)}
              placeholder="Enter amount"
              className="mt-1 block w-full border rounded-md px-3 py-2"
              required
            />
          )}
        </div>

        <div>
          <label className="block text-sm font-medium">Message (optional)</label>
          <textarea
            value={message}
            onChange={(e) => setMessage(e.target.value)}
            placeholder="Add a message..."
            className="mt-1 block w-full border rounded-md px-3 py-2"
            rows={3}
          />
        </div>

        <div className="text-sm text-gray-600">
          <p>Your balance: {formatUnits(balance, 6)} USDC</p>
        </div>

        {needsApproval ? (
          <button
            onClick={handleApprove}
            disabled={tokenLoading}
            className="w-full bg-yellow-600 text-white py-2 px-4 rounded-md hover:bg-yellow-700 disabled:opacity-50"
          >
            {tokenLoading ? 'Approving...' : 'Approve Token'}
          </button>
        ) : (
          <button
            onClick={handlePayment}
            disabled={paymentLoading || !displayAmount}
            className="w-full bg-blue-600 text-white py-2 px-4 rounded-md hover:bg-blue-700 disabled:opacity-50"
          >
            {paymentLoading ? 'Processing...' : 'Pay Now'}
          </button>
        )}
      </div>
    </div>
  );
}
```

This frontend integration guide provides a complete foundation for building a Relynk-powered application with React and Next.js.
