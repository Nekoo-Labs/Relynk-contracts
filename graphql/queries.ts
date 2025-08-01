// Relynk Smart Contract GraphQL Queries - TypeScript
// Compatible with Apollo Client, urql, and other GraphQL clients

import { gql } from '@apollo/client';

// =============================================================================
// TYPE DEFINITIONS
// =============================================================================

export interface Profile {
  id: string;
  owner: string;
  username: string;
  ipfsHash: string;
  timestamp: string;
  blockNumber: string;
  transactionHash: string;
}

export interface PaymentProcessed {
  id: string;
  linkId: string;
  payer: string;
  creator: string;
  linkType: number;
  amount: string;
  token: string;
  timestamp: string;
  blockNumber: string;
  transactionHash: string;
}

export interface DonationProcessed {
  id: string;
  linkId: string;
  donor: string;
  creator: string;
  amount: string;
  platformFee: string;
  token: string;
  message: string;
  timestamp: string;
  blockNumber: string;
  transactionHash: string;
}

export interface ContentPurchased {
  id: string;
  linkId: string;
  buyer: string;
  creator: string;
  amount: string;
  token: string;
  timestamp: string;
  blockNumber: string;
  transactionHash: string;
}

export interface EarningsWithdrawn {
  id: string;
  creator: string;
  totalAmount: string;
  creatorAmount: string;
  platformFee: string;
  token: string;
  timestamp: string;
  blockNumber: string;
  transactionHash: string;
}

// =============================================================================
// PROFILE REGISTRY QUERIES
// =============================================================================

export const GET_PROFILE_BY_USERNAME = gql`
  query GetProfileByUsername($username: String!) {
    profileCreateds(where: { username: $username }) {
      id
      owner
      username
      ipfsHash
      timestamp
      blockNumber
      transactionHash
    }
  }
`;

export const GET_PROFILE_BY_OWNER = gql`
  query GetProfileByOwner($owner: Bytes!) {
    profileCreateds(where: { owner: $owner }) {
      id
      owner
      username
      ipfsHash
      timestamp
      blockNumber
      transactionHash
    }
  }
`;

export const GET_ALL_PROFILES = gql`
  query GetAllProfiles(
    $first: Int = 10
    $skip: Int = 0
    $orderBy: ProfileCreated_orderBy = timestamp
    $orderDirection: OrderDirection = desc
  ) {
    profileCreateds(
      first: $first
      skip: $skip
      orderBy: $orderBy
      orderDirection: $orderDirection
    ) {
      id
      owner
      username
      ipfsHash
      timestamp
      blockNumber
      transactionHash
    }
  }
`;

export const GET_EARNINGS_WITHDRAWALS = gql`
  query GetEarningsWithdrawals($creator: Bytes!, $token: Bytes) {
    earningsWithdrawns(
      where: { 
        creator: $creator
        token: $token
      }
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      creator
      totalAmount
      creatorAmount
      platformFee
      token
      timestamp
      blockNumber
      transactionHash
    }
  }
`;

// =============================================================================
// RELYNK PROCESSOR QUERIES
// =============================================================================

export const GET_PAYMENT_PROCESSED = gql`
  query GetPaymentProcessed($linkId: String, $payer: Bytes, $creator: Bytes) {
    paymentProcesseds(
      where: {
        linkId: $linkId
        payer: $payer
        creator: $creator
      }
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      linkId
      payer
      creator
      linkType
      amount
      token
      timestamp
      blockNumber
      transactionHash
    }
  }
`;

export const GET_DONATION_PROCESSED = gql`
  query GetDonationProcessed($linkId: String, $donor: Bytes, $creator: Bytes) {
    donationProcesseds(
      where: {
        linkId: $linkId
        donor: $donor
        creator: $creator
      }
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      linkId
      donor
      creator
      amount
      platformFee
      token
      message
      timestamp
      blockNumber
      transactionHash
    }
  }
`;

export const GET_CONTENT_PURCHASED = gql`
  query GetContentPurchased($linkId: String, $buyer: Bytes, $creator: Bytes) {
    contentPurchaseds(
      where: {
        linkId: $linkId
        buyer: $buyer
        creator: $creator
      }
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      linkId
      buyer
      creator
      amount
      token
      timestamp
      blockNumber
      transactionHash
    }
  }
`;

export const GET_PRODUCT_PURCHASED = gql`
  query GetProductPurchased($linkId: String, $buyer: Bytes, $creator: Bytes) {
    productPurchaseds(
      where: {
        linkId: $linkId
        buyer: $buyer
        creator: $creator
      }
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      linkId
      buyer
      creator
      amount
      token
      timestamp
      blockNumber
      transactionHash
    }
  }
`;

// =============================================================================
// COMBINED QUERIES
// =============================================================================

export const GET_CREATOR_DASHBOARD = gql`
  query GetCreatorDashboard($creator: Bytes!) {
    profile: profileCreateds(where: { owner: $creator }) {
      id
      owner
      username
      ipfsHash
      timestamp
    }
    
    paymentsReceived: paymentProcesseds(
      where: { creator: $creator }
      first: 10
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      linkId
      payer
      amount
      token
      timestamp
      transactionHash
    }
    
    donationsReceived: donationProcesseds(
      where: { creator: $creator }
      first: 10
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      linkId
      donor
      amount
      message
      token
      timestamp
      transactionHash
    }
    
    contentSales: contentPurchaseds(
      where: { creator: $creator }
      first: 10
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      linkId
      buyer
      amount
      token
      timestamp
      transactionHash
    }
    
    withdrawals: earningsWithdrawns(
      where: { creator: $creator }
      first: 10
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      totalAmount
      creatorAmount
      platformFee
      token
      timestamp
      transactionHash
    }
  }
`;

export const GET_USER_ACTIVITY = gql`
  query GetUserActivity($user: Bytes!) {
    paymentsMade: paymentProcesseds(
      where: { payer: $user }
      first: 20
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      linkId
      creator
      amount
      token
      timestamp
      transactionHash
    }
    
    donationsMade: donationProcesseds(
      where: { donor: $user }
      first: 20
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      linkId
      creator
      amount
      message
      token
      timestamp
      transactionHash
    }
    
    contentPurchased: contentPurchaseds(
      where: { buyer: $user }
      first: 20
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      linkId
      creator
      amount
      token
      timestamp
      transactionHash
    }
    
    productsPurchased: productPurchaseds(
      where: { buyer: $user }
      first: 20
      orderBy: timestamp
      orderDirection: desc
    ) {
      id
      linkId
      creator
      amount
      token
      timestamp
      transactionHash
    }
  }
`;

export const GET_LINK_ACTIVITY = gql`
  query GetLinkActivity($linkId: String!) {
    payments: paymentProcesseds(
      where: { linkId: $linkId }
      orderBy: timestamp
      orderDirection: asc
    ) {
      id
      payer
      creator
      amount
      token
      timestamp
      transactionHash
    }
    
    donations: donationProcesseds(
      where: { linkId: $linkId }
      orderBy: timestamp
      orderDirection: asc
    ) {
      id
      donor
      creator
      amount
      message
      token
      timestamp
      transactionHash
    }
    
    contentPurchases: contentPurchaseds(
      where: { linkId: $linkId }
      orderBy: timestamp
      orderDirection: asc
    ) {
      id
      buyer
      creator
      amount
      token
      timestamp
      transactionHash
    }
    
    productPurchases: productPurchaseds(
      where: { linkId: $linkId }
      orderBy: timestamp
      orderDirection: asc
    ) {
      id
      buyer
      creator
      amount
      token
      timestamp
      transactionHash
    }
  }
`;

// =============================================================================
// ANALYTICS QUERIES
// =============================================================================

export const GET_PLATFORM_STATS = gql`
  query GetPlatformStats($fromTimestamp: BigInt!, $toTimestamp: BigInt!) {
    payments: paymentProcesseds(
      where: {
        timestamp_gte: $fromTimestamp
        timestamp_lte: $toTimestamp
      }
    ) {
      id
      amount
      token
    }
    
    donations: donationProcesseds(
      where: {
        timestamp_gte: $fromTimestamp
        timestamp_lte: $toTimestamp
      }
    ) {
      id
      amount
      token
    }
    
    contentSales: contentPurchaseds(
      where: {
        timestamp_gte: $fromTimestamp
        timestamp_lte: $toTimestamp
      }
    ) {
      id
      amount
      token
    }
    
    newProfiles: profileCreateds(
      where: {
        timestamp_gte: $fromTimestamp
        timestamp_lte: $toTimestamp
      }
    ) {
      id
      owner
      username
    }
  }
`;

export const GET_TOKEN_STATS = gql`
  query GetTokenStats($token: Bytes!, $fromTimestamp: BigInt!) {
    payments: paymentProcesseds(
      where: {
        token: $token
        timestamp_gte: $fromTimestamp
      }
    ) {
      amount
      timestamp
    }
    
    donations: donationProcesseds(
      where: {
        token: $token
        timestamp_gte: $fromTimestamp
      }
    ) {
      amount
      timestamp
    }
    
    contentSales: contentPurchaseds(
      where: {
        token: $token
        timestamp_gte: $fromTimestamp
      }
    ) {
      amount
      timestamp
    }
    
    withdrawals: earningsWithdrawns(
      where: {
        token: $token
        timestamp_gte: $fromTimestamp
      }
    ) {
      totalAmount
      platformFee
      timestamp
    }
  }
`;

// =============================================================================
// HELPER FUNCTIONS
// =============================================================================

export const formatTimestamp = (timestamp: string): Date => {
  return new Date(parseInt(timestamp) * 1000);
};

export const formatAmount = (amount: string, decimals: number = 18): string => {
  const value = BigInt(amount);
  const divisor = BigInt(10 ** decimals);
  const quotient = value / divisor;
  const remainder = value % divisor;
  
  if (remainder === 0n) {
    return quotient.toString();
  }
  
  const remainderStr = remainder.toString().padStart(decimals, '0');
  const trimmedRemainder = remainderStr.replace(/0+$/, '');
  
  return `${quotient}.${trimmedRemainder}`;
};

export const getTokenDecimals = (tokenAddress: string): number => {
  // Map of known token addresses to their decimals
  const tokenDecimals: { [key: string]: number } = {
    // Add your deployed token addresses here
    // '0x...': 6, // USDC
    // '0x...': 6, // USDT
    // '0x...': 2, // IDRX
  };
  
  return tokenDecimals[tokenAddress.toLowerCase()] || 18;
};

export const calculateTotalVolume = (
  transactions: Array<{ amount: string; token: string }>
): { [token: string]: string } => {
  const volumes: { [token: string]: bigint } = {};
  
  transactions.forEach(({ amount, token }) => {
    if (!volumes[token]) {
      volumes[token] = 0n;
    }
    volumes[token] += BigInt(amount);
  });
  
  const result: { [token: string]: string } = {};
  Object.entries(volumes).forEach(([token, volume]) => {
    const decimals = getTokenDecimals(token);
    result[token] = formatAmount(volume.toString(), decimals);
  });
  
  return result;
};
